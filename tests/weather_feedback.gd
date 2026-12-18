extends SceneTree
const R = preload("res://round.gd")
const W = preload("res://weather_conditions.gd")
const Game = preload("res://main.tscn")
const Pond = preload("res://mirror_pond.gd")

func _initialize() -> void:
	verify.call_deferred()

func _press(game, at: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = true
	game._input(event)
	event.pressed = false
	game._input(event)

func _shot(game, destination: Vector2, miss := 0.0) -> void:
	var r = game.g
	r.club = 0
	r.set_aim(destination)
	var power: float = (destination - r.ball).length() / r.club_range()
	_press(game, game.IllustratedSwing.get_center())
	assert(r.state == R.ARMED and r.shot_conditions.is_empty())
	_press(game, Vector2(783, 335))
	assert(r.state == R.METER and r.shot_conditions == r.conditions_packet())
	var meters: PackedByteArray = r.conditions_packet()
	assert(not r.apply_conditions(PackedByteArray([0, 0, 0, 0])))
	r.step(R.POWER_SWEEP * power)
	_press(game, Vector2(783, 335))
	assert(r.state == R.STRIKE_READY)
	r.step((r.locked_cursor - miss) * R.RETURN_SWEEP)
	_press(game, Vector2(783, 335))
	assert(r.state == R.FLIGHT and r.shot_conditions == meters)

func _settle(r) -> void:
	for i in range(360):
		r.step(1.0/60.0)
		if r.state in [R.AIM, R.ROUND_DONE, R.HOLED]:
			return
	assert(false, "Shot did not settle")

func verify() -> void:
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	var r = game.g
	r.muted = true
	var varieties := {}
	for seed_value in 60:
		var model := R.new()
		model.enable_weather(seed_value)
		model.begin()
		varieties[model.weather.kind] = true
		assert(W.valid(model.conditions_packet()))
		var shared: PackedByteArray = R.shared_conditions(seed_value, 4, 62)
		assert(shared == R.shared_conditions(seed_value, 4, 62) and W.valid(shared))
	assert(varieties.size() == 4)
	assert(not W.valid(PackedByteArray([4, 0, 0, 0])))
	assert(not W.valid(PackedByteArray([1, 101, 0, 0])))
	assert(not W.valid(PackedByteArray([1, 0, 61, 0])))
	var wet := R.new()
	wet.enable_weather(32)
	wet.weather.kind = W.CLEAR
	wet.weather.wetness = 90
	wet.weather.advance_shot()
	assert(wet.weather.wetness == 84 and wet.wet_putt_factor() < 1.0)
	wet.weather.kind = W.STORM
	wet.weather.advance_shot()
	assert(wet.weather.wetness == 95 and wet.wet_roll_factor() < wet.wet_putt_factor())

	var effects := []
	var outcomes := []
	r.landscape_effect.connect(func(kind: StringName, at: Vector2): effects.append([kind, at]))
	var settled_callback := func(): outcomes.append([r.shot_outcome, r.shot_contact])
	r.settled.connect(settled_callback)
	r.begin(1)
	var storm := PackedByteArray([W.STORM, 92, 0, 0])
	assert(r.apply_conditions(storm) and r.conditions_packet() == storm)
	_shot(game, Pond.art_to_world(Vector2(560,700)))
	assert(r.shot_contact == &"pure" and r.shot_outcome == &"" and r.message == "PURE")
	_settle(r)
	assert(r.shot_penalty and r.strokes == 2 and r.message.begins_with("Water · +1 stroke"))
	assert(effects.size() == 1 and effects[0][0] == &"water" and r.surface(effects[0][1]) == "Water")
	assert(outcomes == [[&"water", &"pure"]] and r.conditions_packet() == storm)
	r.begin(1)
	_shot(game, Pond.art_to_world(Vector2(304,295)))
	_settle(r)
	assert(r.shot_outcome == &"bunker" and not r.shot_penalty and effects[1][0] == &"bunker")
	r.begin(1)
	_shot(game, Pond.art_to_world(Vector2(90,570)), 0.16)
	assert(r.shot_contact == &"slice" and r.message == "SLICE RIGHT")
	r.begin(1)
	_shot(game, Pond.art_to_world(Vector2(90,570)), -0.16)
	assert(r.shot_contact == &"hook" and r.message == "HOOK LEFT")

	var landing := Pond.art_to_world(Vector2(90, 570))
	var roll_distances := []
	for moisture in [0, 100]:
		r.begin(1)
		assert(r.apply_conditions(PackedByteArray([W.CLEAR, moisture, 0, 0])))
		_shot(game, landing)
		assert(r.landing.distance_to(landing) < 0.001)
		_settle(r)
		roll_distances.append(r.ball.distance_to(landing))
	assert(roll_distances[1] < roll_distances[0] - 0.1)

	r.begin(1)
	assert(r.apply_conditions(storm))
	for i in 180:
		game.clock += 0.015
		game.ambient_ink.tick(game, 0.015)
	assert(game.ambient_ink._rain > 0.8)
	# Save a real rendered Mirror Pond frame when the harness runs with X11.
	var args := OS.get_cmdline_user_args()
	if DisplayServer.get_name() != "headless" and not args.is_empty():
		game.queue_redraw()
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(args[0]) == OK)
	print("Weather snapshots, wet rollout, mirrored shot feedback, pure splash and sand events passed.")
	r.settled.disconnect(settled_callback)
	game.free()
	quit()
