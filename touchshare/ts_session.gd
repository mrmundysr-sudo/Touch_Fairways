class_name TSSession
extends Node
## Transport-independent reliable layer. Owns numbering, de-duplication, acknowledgement, retransmission and transport choice.
##
## Guarantees to the game layer: every authenticated frame is delivered at most once (per window), whichever transports carried
## it, in whatever order; unacknowledged frames are resent (also on a different transport after a switch). Because frames are
## also idempotent at the game level (a move names its ply), a duplicate that slips through, for example after the app was
## restarted, cannot change the game.
##
## Choosing: the first usable transport in priority order carries new frames. A transport that is disconnected, de-authorised,
## too slow (smoothed RTT above max_rtt_ms) or repeatedly unacknowledged is skipped for a cool-off period.

signal frame_delivered(type: int, flags: int, body: PackedByteArray, seq: int)
signal plain_received(sub: int, body: PackedByteArray)
signal acked(seq: int, rtt_ms: float, transport_kind: String)
signal transport_changed(kind: String)
signal gave_up(seq: int)

const DEDUP_WINDOW := 62
var key := PackedByteArray()
var dir := 0                         ## my direction: 0 host, 1 guest
var transports: Array = []
var active: TSTransport
var max_rtt_ms := 2500.0
var rto_ms := [1500, 4000, 10000, 30000, 60000]
var test_clock := 0                  ## tests can drive time (ms); 0 = real clock

var auth_failures := 0               ## frames dropped for a bad MAC / malformed (a stranger, corruption)
var tx_seq := 0
var rx_max := 0
var rx_mask := 0                     ## bit i set = seq (rx_max - i) was delivered
var _outbox := {}                    ## seq -> {frame, first_ms, last_ms, tries, via: kind}
var _timer := 0.0

func _now() -> int:
	return test_clock if test_clock > 0 else Time.get_ticks_msec()

func configure(secret: PackedByteArray, my_dir: int) -> void:
	key = secret; dir = my_dir

func add_transport(t: TSTransport) -> void:
	transports.append(t)
	transports.sort_custom(func(a, b): return a.priority < b.priority)
	add_child(t)
	t.bytes_received.connect(func(f): _on_frame(f, t))
	t.status_changed.connect(func(_c): _reselect(false))
	t.open()
	_reselect(false)

func remove_transport(t: TSTransport) -> void:
	transports.erase(t); t.close(); t.queue_free(); _reselect(false)

func _usable() -> Array:
	var out := []
	var now := _now()
	for t in transports:
		if t.is_usable(now, max_rtt_ms): out.append(t)
	return out

func _reselect(force_resend: bool) -> void:
	var u := _usable()
	var best: TSTransport = u[0] if u.size() > 0 else null
	if best != active:
		active = best
		transport_changed.emit(best.kind if best else "")
		if best != null: force_resend = true
	if force_resend and active != null: _resend_all()

## Persisted so a restarted app keeps numbering and its de-duplication window.
func state() -> Dictionary:
	return {"tx": tx_seq, "rx": rx_max, "mask": str(rx_mask)}

## `bump`: after a restart the last few frames sent may not have been saved; skipping ahead guarantees a counter value is never reused
## (the encryption nonce is derived from it).
func restore(s: Dictionary, bump: int = 64) -> void:
	tx_seq = int(s.get("tx", 0)) + bump; rx_max = int(s.get("rx", 0)); rx_mask = int(str(s.get("mask", "0")))

# ------------------------------------------------------------------ sending
func send(type: int, flags: int, body: PackedByteArray) -> int:
	tx_seq += 1
	var f := TSCodec.pack(type, flags, tx_seq, body, key, dir)
	var now := _now()
	_outbox[tx_seq] = {"frame": f, "first_ms": now, "last_ms": now, "tries": 0, "via": ""}
	_transmit(tx_seq)
	return tx_seq

## Handshake frames are unnumbered and unacknowledged, so they go out on every connected transport (duplicates are harmless).
func send_plain(sub: int, body: PackedByteArray) -> void:
	var f := TSCodec.pack_plain(sub, body)
	for t in transports:
		if t.available() and t.connected: _raw_send(t, f)

func _any_connected() -> TSTransport:
	for t in transports:
		if t.available() and t.connected: return t
	return null

func _raw_send(t: TSTransport, f: PackedByteArray) -> bool:
	var ok := t.send_frame(f)
	if ok: t.tx_frames += 1; t.tx_payload += f.size()
	return ok

func _transmit(seq: int) -> void:
	var e = _outbox.get(seq)
	if e == null or active == null: return
	e["tries"] += 1; e["last_ms"] = _now(); e["via"] = active.kind
	_raw_send(active, e["frame"])

func _resend_all() -> void:
	for seq in _outbox.keys(): _transmit(seq)

func pending() -> int:
	return _outbox.size()

# ------------------------------------------------------------------ receiving
func _on_frame(f: PackedByteArray, via: TSTransport) -> void:
	var d := TSCodec.unpack(f, key, 1 - dir)
	if d.is_empty():
		auth_failures += 1; return
	if d["type"] == TSCodec.T_PLAIN:
		plain_received.emit(d["sub"], d["body"]); return
	if d["type"] == TSCodec.T_ACK:
		_on_ack(int(d["seq"]), via); return
	var seq: int = d["seq"]
	var fresh := _mark_seen(seq)
	_send_ack(seq, via)                          # always acknowledge, even duplicates: the sender may have missed our ack
	if fresh: frame_delivered.emit(d["type"], d["flags"], d["body"], seq)

func _mark_seen(seq: int) -> bool:
	if seq <= 0: return false
	if seq > rx_max:
		var shift := seq - rx_max
		rx_mask = ((rx_mask << shift) | 1) & ((1 << DEDUP_WINDOW) - 1) if shift < DEDUP_WINDOW else 1
		rx_max = seq
		return true
	var back := rx_max - seq
	if back >= DEDUP_WINDOW: return false        # older than the window: treat as already seen
	if (rx_mask >> back) & 1 == 1: return false
	rx_mask |= (1 << back)
	return true

func _send_ack(seq: int, via: TSTransport) -> void:
	var t := via if via.connected else active
	if t == null: return
	_raw_send(t, TSCodec.pack_ack(seq, key, dir))

func _on_ack(seq: int, via: TSTransport) -> void:
	var e = _outbox.get(seq)
	if e == null: return
	var rtt := float(_now() - int(e["first_ms"]))
	_outbox.erase(seq)
	via.note_rtt(rtt)
	acked.emit(seq, rtt, via.kind)

# ------------------------------------------------------------------ retransmission and health
func _process(dt: float) -> void:
	_timer += dt
	if _timer < 0.25: return
	_timer = 0.0
	tick(_now())

func tick(now: int) -> void:
	for seq in _outbox.keys():
		var e: Dictionary = _outbox[seq]
		var idx: int = mini(int(e["tries"]) - 1, rto_ms.size() - 1)
		if int(e["tries"]) > rto_ms.size() + 1:
			_outbox.erase(seq); gave_up.emit(seq); continue
		if now - int(e["last_ms"]) >= rto_ms[maxi(idx, 0)]:
			var carrier := _transport_named(str(e["via"]))
			if carrier != null: carrier.note_unacked()
			if carrier != null and carrier.fail_streak >= 3: carrier.degraded_until_ms = now + 60000
			_reselect(false)                      # a degraded carrier is skipped; resends below use the new choice
			_transmit(seq)

func _transport_named(k: String) -> TSTransport:
	for t in transports:
		if t.kind == k: return t
	return null

func reconsider() -> void:
	_reselect(false)
