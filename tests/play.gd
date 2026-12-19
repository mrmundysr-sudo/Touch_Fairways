extends SceneTree
const R = preload("res://round.gd")
const Needle = preload("res://needle_gate.gd")
const Game = preload("res://main.tscn")

func _initialize() -> void:
	verify.call_deferred()

func tap(game, point: Vector2) -> void:
	var touch := InputEventScreenTouch.new()
	touch.position = point
	touch.pressed = true
	game._input(touch)
	touch.pressed = false
	game._input(touch)

func verify() -> void:
	_verify_needle_gate()
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	var r = game.g
	r.muted = true
	r.begin()
	assert(r.surface(r.ball) == "Fairway")
	r.set_aim(r.ball+Vector2.RIGHT*10)
	r.launch(1)
	_settle(r)
	assert(r.strokes == 2 and r.ball == r.hole()["tee"] and r.message.contains("+1 stroke"))
	r.begin()
	r.aim = Vector2.UP
	r.swing_button()
	for _i in 44: r.step(1.0/60)
	assert(r.state == R.METER and r.meter() > 0.65)
	r.swing_button()
	assert(r.state == R.STRIKE_READY and r.strokes == 0)
	r.step(r.locked_cursor * R.RETURN_SWEEP)
	r.swing_button()
	assert(r.state == R.FLIGHT and r.strokes == 1)
	_settle(r)
	assert(r.state == R.AIM)
	r.new_round()
	var stroke_record := []
	for hole in range(R.HOLES.size()):
		assert(r.hole_index == hole and r.state == R.AIM)
		for _turn in range(10):
			if r.state != R.AIM: break
			var choice := _best_shot(r)
			r.club = choice[0]
			r.aim = choice[1]
			var before: int = r.strokes
			tap(game, game.IllustratedSwing.get_center())
			assert(r.state == R.ARMED)
			tap(game, Vector2(420, 265))
			assert(r.state == R.METER)
			r.step(R.POWER_SWEEP * choice[2])
			tap(game, Vector2(420, 265))
			if r.club != 3:
				assert(r.state == R.STRIKE_READY and r.strokes == before)
				r.step(r.locked_cursor * R.RETURN_SWEEP)
				tap(game, Vector2(420, 265))
			assert(r.strokes == before + 1)
			_settle(r)
		assert(r.state == (R.ROUND_DONE if hole == R.HOLES.size() - 1 else R.HOLED), "Hole %d ended in state %d after %d strokes: %s" % [hole+1,r.state,r.strokes,r.message])
		assert(not r.last_picked_up,"Hole %d reached the limit" % (hole+1))
		stroke_record.append(r.strokes)
		if hole < R.HOLES.size() - 1: tap(game, game.IllustratedSwing.get_center())
	assert(r.scores.size() == R.HOLES.size())
	assert(r.scores == stroke_record)
	if not OS.has_feature("headless") and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var args := OS.get_cmdline_user_args()
		if not args.is_empty():
			assert(root.get_texture().get_image().save_png(args[0]) == OK)
	tap(game, game.IllustratedSwing.get_center())
	assert(r.hole()["name"] == "Pine Bend")
	assert(r.hole_index==0 and r.strokes==0 and r.scores.is_empty())
	print("Full round played from the tees in ",stroke_record," strokes; aiming, contact, meter, penalty and replay passed.")
	game.free()
	quit()

func _verify_needle_gate() -> void:
	var r := R.new()
	var gate_index := 14
	var through := Needle.art_to_world(Vector2(515, 570))
	r.begin(gate_index)
	r.set_aim(through)
	r.launch(0.81)
	_settle(r)
	assert(r.strokes == 1 and r.surface(r.ball) == "Fairway")
	assert(Needle.world_to_art(r.ball).y < 550.0)
	r.begin(gate_index)
	r.set_aim(through)
	r.launch(1.0)
	_settle(r)
	assert(r.strokes == 1 and r.message.begins_with("STONE HIT"))
	assert(Needle.world_to_art(r.ball).y > 620.0)
	r.begin(gate_index)
	r.launch(r.advice())
	_settle(r)
	assert(r.strokes == 1 and r.surface(r.ball) == "Fairway")
	assert(Needle.world_to_art(r.ball).x > 1015.0)

func _settle(r) -> void:
	for _i in range(360):
		if r.state in [R.AIM,R.HOLED,R.ROUND_DONE]: return
		r.step(1.0/60)
	assert(false,"shot never settled")

func _best_shot(r) -> Array:
	var goal: Vector2 = r.cup() - r.ball
	var best := INF
	var choice := []
	var options: Array = [3] if goal.length()<23 else [0,1,2,3]
	for c in options:
		for offset in [-0.70,-0.48,-0.27,-0.13,-0.06,-0.03,0.0,0.03,0.06,0.13,0.27,0.48,0.70]:
			var angle: Vector2 = goal.normalized().rotated(offset)
			var sim = R.new()
			sim.begin(r.hole_index)
			sim.ball=r.ball
			sim.club=c
			sim.aim=angle
			var target: float = sim.advice()
			for power in [0.11,0.24,0.41,0.60,0.76,0.92,1.0,target*0.89,target,target*1.10]:
				sim.ball=r.ball
				sim.bunker_burial=r.bunker_burial
				sim.state=R.AIM
				sim.strokes=0
				sim.club=c
				sim.aim=angle
				sim.launch(power)
				_settle(sim)
				if sim.state != R.AIM:
					return [c,angle,power]
				var score: float = sim.distance() + (30.0 if sim.strokes>1 else 0.0) + (7.0 if sim.surface(sim.ball)=="Bunker" else 0.0)
				if score < best:
					best=score
					choice=[c,angle,power]
	return choice
