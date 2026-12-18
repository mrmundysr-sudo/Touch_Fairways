class_name TSRelayHttpTransport
extends TSTransport
## Touch Share relay over the HTTPS long-poll API (TSRoom). Slower and costlier than the WebSocket (each frame is a request,
## an idle player holds a poll open) but works through proxies that refuse WebSockets. Frames travel as base64url in {"data"}.

var room: TSRoom

func _init(r: TSRoom = null) -> void:
	kind = "relay_http"; priority = 30; cost = 1
	room = r

func available() -> bool:
	return room != null and room.code != "" and room.key != ""

func open() -> void:
	if room == null: return
	if not room.message_received.is_connected(_on_msg): room.message_received.connect(_on_msg)
	if not room.state_changed.is_connected(_on_state): room.state_changed.connect(_on_state)
	_set_connected(room.state == "connected" or room.state == "waiting")

func close() -> void:
	_set_connected(false)

func _on_state(s: String) -> void:
	_set_connected(s == "connected" or s == "waiting")

func _on_msg(data: String) -> void:
	var f := TSCodec.from_b64(data)
	if f.size() > 0: _deliver(f)

func send_frame(f: PackedByteArray) -> bool:
	if not available(): return false
	requests += 1
	room.send(TSCodec.to_b64(f))
	return true
