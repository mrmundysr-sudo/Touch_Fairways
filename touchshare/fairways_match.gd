extends Node
## Two independent stroke-play lies; one authenticated settled result updates the other player.
## Outbox retry plus authoritative shot serial makes repeated wire delivery harmless.
const Round = preload("res://round.gd")
const Shot = preload("res://touchshare/fairways_shot.gd")
const GAME := "touch-fairways"
const SCHEME := "touchfairways"
const T_HELLO := 16
const T_READY := 17
const T_SHOT := 18
const T_READY_ACK := 19
signal status_changed
signal activated
signal finished
var game
var room: TSRoom
var session: TSSession
var ws: TSRelayWsTransport
var http: TSRelayHttpTransport
var server := TSConfig.DEFAULT_RELAY_URL
var use_websocket := true
var poll_wait := 18
var invite_secret := ""
var side := 0
var active := false
var starting := false
var status := ""
var turn := 0
var serial := 0
var weather_seed := 0
var local_strokes := 0
var remote_strokes := 0
var local_done := false
var remote_done := false
var other_ball := Vector2.ZERO
var remote_scores: Array[int] = []
var payload_sent := 0
var payload_received := 0
var _sent_body := PackedByteArray()
var _sent_id := 0
var _contact := false
var _progress_in := -1.0
var _hello_sent := false
var _ready_sent := false
var _retry_at := 0

func invite() -> String:
	return TSInvite.app_link(SCHEME, GAME, room.code, invite_secret) if side == 0 and is_instance_valid(room) and room.code != "" else ""

func _report(s: String) -> void:
	status = s
	status_changed.emit()

func host() -> bool:
	starting = true
	side = 0
	invite_secret = TSCodec.to_b64(Crypto.new().generate_random_bytes(16))
	_make_room()
	if not await room.create(server): return false
	_start_session()
	_report("Waiting for your friend")
	return true

func join(link: String) -> bool:
	var bits := TSInvite.parse(link)
	if bits.is_empty() or bits.game != GAME or not TSInvite.valid_key(bits.key):
		_report("Paste the full Touch Fairways invite")
		return false
	starting = true
	side = 1
	invite_secret = bits.key
	_make_room()
	if not await room.join(server, bits.code): return false
	_start_session()
	_report("Joining your friend…")
	_guest_hello()
	return true

func _make_room() -> void:
	_report("Contacting Touch Share…")
	room = TSRoom.new(GAME, Shot.COURSE_VERSION)
	room.autopoll = false
	room.poll_wait_s = poll_wait
	add_child(room)
	room.failed.connect(_room_failed)
	room.state_changed.connect(func(state):
		if state == "reconnecting": _report("Reconnecting…")
		elif state == "connected" and active: _report(_turn_text()))

func _room_failed(reason: String) -> void:
	starting = false
	match reason:
		"incompatible": _report("Different course versions. Update both games.")
		"no_such_room": _report("Invite expired or invalid")
		_: _report("Touch Share: " + reason.replace("_", " "))

func _start_session() -> void:
	# Link key never leaves the endpoints. Room ID binds derived key to this match.
	var secret := Crypto.new().hmac_digest(HashingContext.HASH_SHA256,
		TSCodec.from_b64(invite_secret), ("Touch Fairways v%d room %s" % [Shot.COURSE_VERSION, room.code]).to_utf8_buffer())
	weather_seed = secret.decode_u32(0)
	session = TSSession.new()
	add_child(session)
	session.configure(secret, side)
	session.frame_delivered.connect(_receive)
	session.transport_changed.connect(func(_kind):
		if active or starting:
			_report(_turn_text() if active and session.active else "Reconnecting…")
		if session.active and _sent_id < 0 and not _sent_body.is_empty():
			_sent_id = session.send(T_SHOT, 0, _sent_body))
	session.acked.connect(func(id, _rtt, _kind):
		if id == _sent_id:
			_sent_id = 0
			_sent_body.clear())
	session.gave_up.connect(func(id):
		if id == _sent_id:
			_sent_id = -1
			_retry_at = Time.get_ticks_msec() + 2500
		_report("Waiting to reconnect…"))
	http = TSRelayHttpTransport.new(room)
	session.add_transport(http)
	if use_websocket:
		ws = TSRelayWsTransport.new(server + "/v2/rooms/%s/ws" % room.code, room.key)
		ws.status_changed.connect(func(_connected): _prefer_websocket())
		session.add_transport(ws)
		get_tree().create_timer(2.5).timeout.connect(_prefer_websocket)
	else:
		_prefer_websocket()

func _prefer_websocket() -> void:
	if not is_instance_valid(room): return
	var both := is_instance_valid(ws) and ws.connected and ws.peer_online
	room.set_polling(not both)
	if both: room.drain_once()

func _guest_hello() -> void:
	if not _hello_sent and side == 1:
		_hello_sent = true
		session.send(T_HELLO, 0, PackedByteArray([Shot.COURSE_VERSION]))

func _start_match() -> void:
	if active: return
	active = true
	starting = false
	turn = 0
	game.new_round()
	_begin_hole()
	activated.emit()

func _begin_hole() -> void:
	turn = game.hole_index % 2
	local_done = false
	remote_done = false
	local_strokes = 0
	remote_strokes = 0
	_contact = false
	other_ball = game.hole()["tee"]
	_progress_in = -1.0
	_apply_weather()
	_report(_turn_text())

func _receive(type: int, _flags: int, body: PackedByteArray, _relay_serial: int) -> void:
	if type == T_HELLO and side == 0 and body == PackedByteArray([Shot.COURSE_VERSION]):
		# Queue READY before activating, so a following first shot cannot overtake it.
		if not _ready_sent:
			_ready_sent = true
			session.send(T_READY, 0, body)
	elif type == T_READY and side == 1 and body == PackedByteArray([Shot.COURSE_VERSION]):
		if not active:
			session.send(T_READY_ACK, 0, body)
			_start_match()
	elif type == T_READY_ACK and side == 0 and _ready_sent and body == PackedByteArray([Shot.COURSE_VERSION]):
		_start_match()
	elif type == T_SHOT and active:
		payload_received += body.size()
		_accept_shot(body)

func _conditions() -> PackedByteArray:
	if game.has_method("apply_conditions"):
		return game.shared_conditions(weather_seed, game.hole_index, serial)
	return PackedByteArray([0, 0, int(game.wind().x) & 255, int(game.wind().y) & 255])

func _apply_weather() -> void:
	if game.has_method("apply_conditions"):
		game.apply_conditions(_conditions())

func _accept_shot(body: PackedByteArray) -> void:
	var p := Shot.unpack(body)
	if p.is_empty() or p.serial != serial + 1:
		return
	# The first shot on the following hole may arrive just before this view finishes the transition.
	if p.hole == game.hole_index + 1 and local_done and remote_done and p.hole < Round.HOLES.size():
		game.next_hole()
		_begin_hole()
	if p.hole != game.hole_index or turn == side or remote_done:
		return
	if p.conditions != _conditions():
		_report("Course conditions differ. Update both games.")
		return
	var penalty: bool = bool(p.flags & Shot.PENALTY)
	var terminal: bool = bool(p.flags & Shot.HOLED)
	var pickup: bool = bool(p.flags & Shot.PICKUP)
	var expected_turn := (1 - side) if local_done else side
	if (1 if p.flags & Shot.GUEST_NEXT else 0) != expected_turn:
		return
	if p.strokes - remote_strokes != (2 if penalty else 1) or (pickup and not terminal):
		return
	if not terminal and game.surface(p.ball) in ["Water", "Out of bounds"]:
		return
	if terminal and (not pickup and p.ball.distance_to(game.cup()) > 0.05):
		return
	serial = p.serial
	remote_strokes = p.strokes
	other_ball = p.ball
	remote_done = terminal
	turn = expected_turn
	if remote_done: remote_scores.append(remote_strokes)
	_after_shot()

func mark_contact() -> void:
	if active and turn == side: _contact = true

func update(dt: float) -> void:
	if not active: return
	if _sent_id < 0 and session.active and Time.get_ticks_msec() >= _retry_at:
		_sent_id = session.send(T_SHOT, 0, _sent_body)
	if _contact and game.state in [Round.AIM, Round.HOLED, Round.ROUND_DONE]:
		_contact = false
		if game.strokes > local_strokes:
			_send_settlement()
	if _progress_in >= 0.0:
		_progress_in -= dt
		if _progress_in <= 0.0:
			_progress_in = -1.0
			if game.hole_index < Round.HOLES.size() - 1:
				game.next_hole()
				_begin_hole()
			else:
				finished.emit()

func _send_settlement() -> void:
	var conditions := _conditions()
	var terminal: bool = game.state in [Round.HOLED, Round.ROUND_DONE]
	var penalty: bool = game.strokes - local_strokes > 1
	var flags := (Shot.PENALTY if penalty else 0) | (Shot.HOLED if terminal else 0)
	if terminal and game.last_picked_up: flags |= Shot.PICKUP
	local_done = terminal
	local_strokes = game.strokes
	turn = side if remote_done else 1 - side
	if turn == 1: flags |= Shot.GUEST_NEXT
	serial += 1
	# Keep exact 1/32-yard lie near terrain boundaries rather than rounding into water.
	var canonical: Vector2 = game.ball.snapped(Vector2.ONE / 32.0)
	if not terminal and game.surface(canonical) in ["Water", "Out of bounds"]:
		for n in [Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN, Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]:
			var trial: Vector2 = canonical + n / 32.0
			if game.surface(trial) not in ["Water", "Out of bounds"]:
				canonical = trial
				break
	if not terminal:
		game.ball = canonical
		game._set_defaults()
	_sent_body = Shot.pack(serial, game.hole_index, flags, canonical, local_strokes, conditions)
	payload_sent += _sent_body.size()
	_sent_id = session.send(T_SHOT, 0, _sent_body)
	_after_shot()

func _after_shot() -> void:
	if local_done and remote_done: _progress_in = 1.3
	else: _apply_weather()
	_report(_turn_text())

func can_shoot() -> bool:
	return not starting and (not active or (room.state != "expired" and not _contact and not local_done and turn == side and _sent_body.is_empty()))

func _turn_text() -> String:
	if local_done and remote_done:
		return "Match finished" if game.hole_index == Round.HOLES.size() - 1 else "Moving to the next hole…"
	return ("Your shot" if turn == side and not local_done else "Opponent’s shot") + (" · %d" % remote_strokes if remote_strokes > 0 else "")

func traffic() -> Dictionary:
	var tx := 0
	var rx := 0
	for carrier in session.transports:
		tx += carrier.tx_payload
		rx += carrier.rx_payload
	return {"game_tx":payload_sent, "game_rx":payload_received, "transport_tx":tx, "transport_rx":rx, "http_requests":room.request_count}

func leave() -> void:
	if is_instance_valid(room): room.close_room()
	if is_instance_valid(session):
		for carrier in session.transports: carrier.close()
	queue_free()
