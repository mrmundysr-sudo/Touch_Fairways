class_name TSTransport
extends Node
## One way of moving opaque frames between two devices (local Wi-Fi, relay WebSocket, relay HTTP, Google Drive, SMS link...).
## A transport knows nothing about games, sequence numbers or duplicates: TSSession sits above and makes switching safe.
## Every transport keeps honest counters so the app can choose by measured behaviour, not by assumption.

signal bytes_received(frame: PackedByteArray)
signal status_changed(connected: bool)

var kind := "base"            ## stable name: "lan", "relay_ws", "relay_http", "drive", "sms"
var priority := 50            ## default order, lower = preferred (policy may override)
var cost := 0                 ## 0 free, 1 uses a metered/quota'd service, 2 costs the user a message
var connected := false
# ---- measured behaviour
var tx_frames := 0
var rx_frames := 0
var tx_payload := 0           ## application bytes handed to send_frame
var rx_payload := 0
var requests := 0             ## network requests made (HTTP calls / WS connects), the unit services bill by
var rtt_ms_ewma := -1.0       ## smoothed round trip, learned by TSSession from acknowledgements
var rtt_samples := 0
var fail_streak := 0          ## consecutive unacknowledged sends
var degraded_until_ms := 0

## Can this transport possibly work right now (configured, authorised, permitted)? Cheap, no network.
func available() -> bool:
	return true

## Start / stop trying to connect. Idempotent.
func open() -> void:
	pass

func close() -> void:
	pass

## Hand one frame to the network. Returns false when it was certainly not sent. True does NOT mean delivered.
func send_frame(_f: PackedByteArray) -> bool:
	return false

func _set_connected(c: bool) -> void:
	if c == connected: return
	connected = c
	status_changed.emit(c)

func _deliver(f: PackedByteArray) -> void:
	rx_frames += 1; rx_payload += f.size()
	bytes_received.emit(f)

func note_rtt(ms: float) -> void:
	rtt_samples += 1
	rtt_ms_ewma = ms if rtt_ms_ewma < 0 else rtt_ms_ewma * 0.7 + ms * 0.3
	fail_streak = 0

func note_unacked() -> void:
	fail_streak += 1

func is_usable(now_ms: int, max_rtt_ms: float = 2500.0) -> bool:
	if not available() or not connected: return false
	if now_ms < degraded_until_ms: return false
	if rtt_samples >= 3 and rtt_ms_ewma > max_rtt_ms: return false
	return fail_streak < 3

func stats() -> Dictionary:
	return {"kind": kind, "connected": connected, "tx_frames": tx_frames, "rx_frames": rx_frames, "tx_payload": tx_payload,
		"rx_payload": rx_payload, "requests": requests, "rtt_ms": rtt_ms_ewma, "samples": rtt_samples}
