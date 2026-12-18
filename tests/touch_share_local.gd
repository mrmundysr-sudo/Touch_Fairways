extends SceneTree
## Offline match proof: real encrypted frames and retry/ACK/settlement code,
## attached to in-memory transports rather than production relay rooms.
const R = preload("res://round.gd")
const M = preload("res://touchshare/fairways_match.gd")
const Shot = preload("res://touchshare/fairways_shot.gd")
var finished := [0,0]

class MemoryTransport extends TSTransport:
	var peer: MemoryTransport
	var last_frame := PackedByteArray()
	func open() -> void:
		_set_connected(true)
	func close() -> void:
		_set_connected(false)
	func send_frame(frame: PackedByteArray) -> bool:
		if not connected or not is_instance_valid(peer) or not peer.connected:
			return false
		last_frame = frame.duplicate()
		peer._deliver.call_deferred(last_frame)
		return true

func _initialize() -> void:
	verify.call_deferred()

func wait_until(probe: Callable) -> bool:
	for i in 24:
		if probe.call():
			return true
		await process_frame
	return bool(probe.call())

func make_player(side: int) -> Node:
	var p := M.new()
	p.side = side
	p.starting = true
	p.game = R.new()
	p.game.begin()
	p.game.contact.connect(p.mark_contact)
	p.weather_seed = 26531
	root.add_child(p)
	p.room = TSRoom.new(M.GAME, Shot.COURSE_VERSION)
	p.room.state = "connected"
	p.add_child(p.room)
	p.session = TSSession.new()
	p.session.configure("isolated fairways test key".sha256_buffer(), side)
	p.session.frame_delivered.connect(p._receive)
	p.session.acked.connect(func(id, _rtt, _kind):
		if id == p._sent_id:
			p._sent_id = 0
			p._sent_body.clear())
	p.finished.connect(func(): finished[side] += 1)
	p.add_child(p.session)
	return p

func wire_validation() -> void:
	var conditions := PackedByteArray([3, 71, 98, 128])
	for hole in R.HOLES.size():
		var body := Shot.pack(249, hole, Shot.GUEST_NEXT, Vector2(-81.25,135.0), 3, conditions)
		var shot := Shot.unpack(body)
		assert(body.size() == 14 and shot.hole == hole and shot.serial == 249)
		assert(shot.ball == Vector2(-81.25,135.0) and shot.conditions == conditions and shot.strokes == 3)
		body[9] = Shot.COURSE_VERSION - 1
		assert(Shot.unpack(body).is_empty())
		body[9] = Shot.COURSE_VERSION
		body[2] = R.HOLES.size()
		assert(Shot.unpack(body).is_empty())

func verify() -> void:
	wire_validation()
	var host = make_player(0)
	var guest = make_player(1)
	var players := [host,guest]
	var wire := [MemoryTransport.new(), MemoryTransport.new()]
	wire[0].peer = wire[1]
	wire[1].peer = wire[0]
	for i in 2:
		players[i].session.add_transport(wire[i])
	guest._guest_hello()
	assert(await wait_until(func(): return host.active and guest.active), "encrypted course v2 handshake")
	for hole in R.HOLES.size():
		assert(host.game.hole_index == hole and guest.game.hole_index == hole)
		assert(host.turn == guest.turn and host._conditions() == guest._conditions())
		for _turn in 2:
			var a = players[host.turn]
			var b = players[1-host.turn]
			var previous: int = a.serial
			assert(a.can_shoot() and not b.can_shoot())
			assert(a.game.conditions_packet() == b.game.conditions_packet())
			# Fixture lies beside the cup so this tests scoring, sequencing, and
			# reconnect reliably regardless of how flight trajectories are tuned.
			a.game.ball = a.game.cup() + Vector2(0.0,0.5)
			a.game.club = 3
			a.game.set_aim(a.game.cup())
			a.game.launch(0.055)
			for _frame in 360:
				if a.game.state in [R.HOLED,R.ROUND_DONE]:
					break
				a.game.step(1.0/60.0)
			assert(a.game.state in [R.HOLED,R.ROUND_DONE], "fixture putt failed on hole %d" % hole)
			var disconnect: bool = hole == R.HOLES.size() - 2 and _turn == 0
			if disconnect:
				wire[0].close()
				wire[1].close()
			a.update(0.01)
			var sent_body: PackedByteArray = a._sent_body.duplicate()
			assert(sent_body.size() == Shot.SIZE and sent_body[2] == hole)
			if disconnect:
				assert(b.serial == previous and a.session.pending() == 1)
				wire[1-a.side].open()
				wire[a.side].open()
			assert(await wait_until(func(): return b.serial == previous + 1 and a.session.pending() == 0), "stroke ACK on hole %d" % hole)
			assert(a.serial == b.serial and b.remote_strokes == 1 and b.other_ball.distance_to(a.game.cup()) < 0.05)
			b._accept_shot(sent_body) # A second delivery cannot add a stroke.
			assert(b.serial == previous+1 and b.remote_strokes == 1)
		assert(host.local_done and guest.local_done and host.remote_done and guest.remote_done)
		host.update(1.4)
		guest.update(1.4)
	assert(host.game.scores.size() == R.HOLES.size() and guest.game.scores.size() == R.HOLES.size())
	assert(host.remote_scores == guest.game.scores and guest.remote_scores == host.game.scores)
	assert(host.serial == R.HOLES.size()*2 and finished == [1,1])
	print("Touch Share local: ", R.HOLES.size(), " holes, ", host.serial, " exactly-once settlements; old version/invalid hole rejected, ACK reconnect, matching scorecards.")
	host.free()
	guest.free()
	quit()
