class_name TSRelayWsTransport
extends TSTransport
## Touch Share relay over one WebSocket. Frames are binary and opaque to the relay. The relay hibernates between frames, so an idle
## game costs nothing: no polling, no heartbeat traffic beyond one tiny keep-alive (keepalive_s; 0 = off).
## The relay announces whether the other player's socket is open with the text frames "p1" / "p0".

signal peer_presence(online: bool)

var url := ""                    ## wss://host/v2/rooms/CODE/ws   (http(s):// is converted)
var key := ""
var keepalive_s := 50.0
var peer_online := false
var _ws: WebSocketPeer
var _wanted := false
var _retry_in := 0.0
var _backoff := 1.0
var _since_ping := 0.0
var _connects := 0

func _init(room_url: String = "", room_key: String = "") -> void:
	kind = "relay_ws"; priority = 20; cost = 1
	url = room_url.replace("https://", "wss://").replace("http://", "ws://"); key = room_key

func available() -> bool:
	return url != "" and key != ""

## A frame sent while the other player's socket is closed would be dropped by the relay, so this transport only carries traffic
## while the peer is present; otherwise the HTTP mailbox (which stores for up to 10 minutes) is used.
func is_usable(now_ms: int, max_rtt_ms: float = 2500.0) -> bool:
	return peer_online and super.is_usable(now_ms, max_rtt_ms)

func open() -> void:
	_wanted = true
	if _ws == null: _connect()

func close() -> void:
	_wanted = false
	if _ws != null: _ws.close(1000, "bye")

func _connect() -> void:
	_ws = WebSocketPeer.new()
	_ws.supported_protocols = PackedStringArray(["ts2", "k." + key])
	_ws.inbound_buffer_size = 16384; _ws.outbound_buffer_size = 16384
	var err := _ws.connect_to_url(url)
	requests += 1; _connects += 1
	_since_ping = 0.0
	if err != OK:
		_ws = null; _schedule_retry()

func _schedule_retry() -> void:
	_retry_in = _backoff; _backoff = minf(_backoff * 2.0, 30.0)

func send_frame(f: PackedByteArray) -> bool:
	if _ws == null or _ws.get_ready_state() != WebSocketPeer.STATE_OPEN: return false
	return _ws.send(f, WebSocketPeer.WRITE_MODE_BINARY) == OK

func _process(dt: float) -> void:
	if _ws == null:
		if _wanted and available():
			_retry_in -= dt
			if _retry_in <= 0.0: _connect()
		return
	_ws.poll()
	match _ws.get_ready_state():
		WebSocketPeer.STATE_OPEN:
			if not connected: _backoff = 1.0
			_set_connected(true)
			while _ws.get_available_packet_count() > 0:
				var p := _ws.get_packet()
				var is_text := _ws.was_string_packet()      # describes the packet just read
				if is_text:
					var s := p.get_string_from_utf8()
					if s == "p1" or s == "p0":
						peer_online = s == "p1"; peer_presence.emit(peer_online); status_changed.emit(connected)
				else:
					_deliver(p)
			if keepalive_s > 0.0:
				_since_ping += dt
				if _since_ping >= keepalive_s: _since_ping = 0.0; _ws.send_text("ping")
		WebSocketPeer.STATE_CLOSED:
			var code := _ws.get_close_code()
			_ws = null; peer_online = false
			_set_connected(false)
			if code == 4000: _wanted = false         # replaced by a newer connection of ours
			elif _wanted: _schedule_retry()
