extends SceneTree
const R = preload("res://round.gd")
const M = preload("res://touchshare/fairways_match.gd")
const Codec = preload("res://touchshare/fairways_shot.gd")
var host
var guest

func _initialize() -> void:
	verify.call_deferred()

func wait_until(probe: Callable, timeout: float = 17.0) -> bool:
	var end := Time.get_ticks_msec() + int(timeout * 1000.0)
	while Time.get_ticks_msec() < end:
		if probe.call(): return true
		await create_timer(0.03).timeout
	return bool(probe.call())

func verify() -> void:
	var argv := OS.get_cmdline_user_args()
	var local := not argv.is_empty()
	var server := argv[0] if local else TSConfig.DEFAULT_RELAY_URL
	host = M.new()
	guest = M.new()
	for player in [host, guest]:
		player.game = R.new()
		player.server = server
		player.use_websocket = not local
		player.poll_wait = 3 if local else 18
		root.add_child(player)
		player.game.contact.connect(player.mark_contact)
		player.game.begin()
	assert(await host.host(), host.status)
	var invite: String = host.invite()
	assert(invite.begins_with("touchfairways://j/touch-fairways/"))
	assert(await guest.join(invite), guest.status)
	assert(await wait_until(func(): return host.active and guest.active), "handshake")
	if not local:
		assert(await wait_until(func(): return host.ws.peer_online and guest.ws.peer_online), "WSS handshake")
	var reconnect_done := false
	while true:
		var previous: int = host.serial
		assert(host.serial == guest.serial)
		var a = host if host.turn == 0 else guest
		var b = guest if a == host else host
		if a.local_done and b.local_done:
			if a.game.hole_index == R.HOLES.size() - 1: break
			a.update(2.0)
			b.update(2.0)
			continue
		assert(await wait_until(func(): return a.can_shoot()), a.status)
		assert(not b.can_shoot())
		var choice := best_shot(a.game)
		a.game.club = choice[0]
		a.game.set_aim(a.game.ball + choice[1] * 25.0)
		a.game.arm_swing()
		a.game.swing_button()
		a.game.step(R.POWER_SWEEP * choice[2])
		a.game.swing_button()
		if a.game.club != 3:
			assert(a.game.state == R.STRIKE_READY)
			a.game.step(a.game.locked_cursor * R.RETURN_SWEEP)
			a.game.swing_button()
		settle(a.game)
		if previous == 4 and not local:
			# Drop B's socket before sending. A uses the HTTP mailbox, and B recovers.
			b.ws.close()
			assert(await wait_until(func(): return not a.ws.peer_online), "peer never disconnected")
		a.update(0.01)
		var transmitted: PackedByteArray = a._sent_body
		if previous == 4 and not local:
			assert(await wait_until(func(): return b.serial == previous + 1), "mailbox failed")
			b.ws.open()
			assert(await wait_until(func(): return a.ws.peer_online and b.ws.peer_online), "WSS reconnect")
			reconnect_done = true
		assert(await wait_until(func(): return b.serial == previous + 1), str(b.status) + " after " + str(previous))
		assert(b.other_ball.distance_to(a.game.ball) < 0.05)
		assert(b.remote_strokes == a.game.strokes)
		assert(a._conditions() == b._conditions())
		# Deliver the exact payload again (as could happen when a late retry is numbered again).
		b._accept_shot(transmitted)
		assert(b.serial == previous + 1 and b.remote_strokes == a.game.strokes)
		if a.local_done and a.remote_done: assert(b.local_done and b.remote_done)
	assert(host.game.scores.size() == R.HOLES.size() and guest.game.scores.size() == R.HOLES.size())
	assert(host.remote_scores == guest.game.scores and guest.remote_scores == host.game.scores)
	assert(await wait_until(func(): return host.session.pending() == 0 and guest.session.pending() == 0))
	print("Touch Share Fairways ", R.HOLES.size(), "-hole match: ", host.game.scores, " vs ", guest.game.scores, "; ", host.serial, " settled shots; ", Codec.SIZE, " bytes/settlement; WSS reconnect ", reconnect_done)
	print("Touch Share measurements (sealed frames before HTTP/WS/TLS): host=", host.traffic(), " guest=", guest.traffic())
	host.leave()
	guest.leave()
	await process_frame
	quit()

func settle(r) -> void:
	for _i in 360:
		if r.state in [R.AIM,R.HOLED,R.ROUND_DONE]: return
		r.step(1.0/60.0)
	assert(false, "shot never settled")
func best_shot(r) -> Array:
	var goal: Vector2 = r.cup() - r.ball
	var best := INF
	var choice := []
	var options: Array = [3] if goal.length()<23 else [0,1,2,3]
	for c in options:
		for offset in [-0.70,-0.48,-0.27,-0.13,-0.06,-0.03,0.0,0.03,0.06,0.13,0.27,0.48,0.70]:
			var angle: Vector2 = goal.normalized().rotated(offset)
			var sim = R.new()
			sim.begin(r.hole_index)
			if sim.has_method("apply_conditions"): sim.apply_conditions(r.conditions_packet())
			sim.ball=r.ball
			sim.club=c
			sim.aim=angle
			var target: float = sim.advice()
			for power in [0.11,0.24,0.41,0.60,0.76,0.92,1.0,target*0.89,target,target*1.10]:
				sim.ball=r.ball
				sim.state=R.AIM
				sim.strokes=0
				sim.club=c
				sim.aim=angle
				sim.launch(power)
				settle(sim)
				if sim.state != R.AIM:
					return [c,angle,power]
				var score: float = sim.distance() + (30.0 if sim.strokes>1 else 0.0) + (7.0 if sim.surface(sim.ball)=="Bunker" else 0.0)
				if score < best:
					best=score
					choice=[c,angle,power]
	return choice
