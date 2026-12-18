extends SceneTree
const Game = preload("res://main.tscn")
const R = preload("res://round.gd")
const Fx = preload("res://camera_fx.gd")

func _initialize() -> void:
	verify.call_deferred()

func advance(game, seconds: float) -> void:
	for i in ceili(seconds*60.0):
		game._process(1.0/60.0)

func settle(game) -> void:
	for i in 360:
		if game.g.state not in [R.FLIGHT,R.ROLL]:
			return
		game._process(1.0/60.0)
	assert(false,"the shot did not settle")

func begin(game, hole: int, strokes := 0) -> void:
	game.g.begin(hole)
	game.g.strokes = strokes
	game.g.muted = true
	assert(game.g.apply_conditions(PackedByteArray([0,0,0,0])))
	advance(game,0.35)

func verify() -> void:
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	var r = game.g
	var fx = game.camera_fx
	var flashes := []
	var kinds := []
	var events := []
	var event_clock := {"cup":-1.0,"lip":-1.0}
	fx.flashed.connect(func(k: StringName):
		kinds.append(k)
		flashes.append(game.clock))
	r.event.connect(func(e: String):
		events.append(e)
		if event_clock.has(e): event_clock[e] = game.clock)
	assert(fx.shot_view == game.IllustratedShot.grow(-2.0))
	# An actual par-four ace is also under eagle score; ace naming must win.
	begin(game,8)
	r.club = 0
	# Tune the shot at clean contact with the fixed Gale crosswind.
	assert(r.apply_conditions(PackedByteArray([0,0,15,242])))
	r.set_aim(r.cup()-r.wind()*1.09)
	advance(game,0.55)
	r.launch(1.0)
	assert(kinds == [&"chance"] and game.heartbeat.after_contact)
	settle(game)
	assert(r.state == R.ROUND_DONE and r.shot_outcome == &"ace" and r.message == "HOLE-IN-ONE!")
	assert(game.heartbeat.active_reason == 0 and kinds == [&"chance"] and game.golfer_look.view_mode == 1)
	advance(game,0.31)
	assert(kinds == [&"chance",&"celebration"] and flashes[1]-event_clock.cup >= 0.26)
	assert(game.golfer_look.big_reaction and game.golfer_look.expression == 1 and not fx.player.playing)
	advance(game,0.85)
	assert(kinds.size() == 2)

	# Second stroke in a par four, ordinary putt stroke, eagle by score.
	kinds.clear()
	flashes.clear()
	begin(game,8,1)
	r.ball = r.cup()+Vector2(0,4)
	r._set_defaults()
	r.launch(r.advice())
	assert(kinds == [&"chance"])
	settle(game)
	assert(r.shot_outcome == &"eagle" and r.message == "EAGLE!")
	advance(game,0.34)
	assert(kinds == [&"chance",&"celebration"] and flashes[1]-event_clock.cup >= 0.26)

	# Both are opportunities at impact; neither is celebrated as a make.
	for spec: Array in [[4.0,0.77,&"lip"],[5.0,0.07,&"short"]]:
		kinds.clear()
		flashes.clear()
		events.clear()
		begin(game,8,2)
		r.ball = r.cup()+Vector2(0,spec[0])
		r._set_defaults()
		r.launch(spec[1])
		assert(kinds == [&"close_chance"] and flashes[0] == game.clock and r.state == R.ROLL)
		settle(game)
		assert(r.camera_near_miss() == spec[2] and kinds == [&"close_chance"])
		assert(events.has("lip") == (spec[2] == &"lip"))
		if spec[2] == &"short":
			assert(r.distance() > 2.7 and r.distance()-2.7 < R.NEAR_MISS_YARDS)
		advance(game,0.24)
		assert(kinds == [&"close_chance",&"near_miss"] and game.golfer_look.expression == -1)
		if spec[2] == &"lip": assert(flashes[1]-event_clock.lip >= 0.085)

	kinds.clear()
	begin(game,0)
	r.club = 0
	r.aim = Vector2.UP
	r.launch(0.40)
	settle(game)
	advance(game,0.5)
	assert(kinds.is_empty(),"ordinary shot must not fire")
	game._set_camera_fx(false)
	begin(game,8,1)
	r.ball = r.cup()+Vector2(0,4)
	r._set_defaults()
	r.launch(r.advice())
	settle(game)
	assert(r.shot_outcome == &"eagle" and game.golfer_look.expression == 1 and fx.pending_kind == &"")
	advance(game,0.55)
	assert(kinds.is_empty())
	game.free()
	game = Game.instantiate()
	root.add_child(game)
	assert(not game.camera_fx.enabled and not game.golfer_setup.camera_on)
	print("Camera Effects: exact ace/eagle results and cup-first ordering; real lip-out and inches-short misses, ordinary shot, mute, toggle, and heartbeat passed.")
	quit()
