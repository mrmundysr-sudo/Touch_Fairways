extends SceneTree
const Game = preload("res://main.tscn")
const R = preload("res://round.gd")
const Gale = preload("res://gale_bluff.gd")
const Heart = preload("res://heartbeat.gd")

func _initialize() -> void:
	verify.call_deferred()

func frames(game, seconds: float) -> void:
	for i in roundi(seconds*60.0):
		game._process(1.0/60.0)

func swing(game, power: float) -> void:
	var r = game.g
	var at: Vector2 = game.map_bounds().get_center()
	game.tap(game.IllustratedSwing.get_center())
	assert(r.state == R.ARMED)
	game.tap(at)
	assert(r.state == R.METER)
	frames(game,R.POWER_SWEEP*power)
	r.meter_time = R.POWER_SWEEP*power
	game.tap(at)
	if r.club != 3:
		assert(r.state == R.STRIKE_READY)
		frames(game,R.RETURN_SWEEP*power)
		r.meter_time = R.RETURN_SWEEP*power
		game.tap(at)
	assert(r.state in [R.FLIGHT,R.ROLL] and game.heartbeat.after_contact)

func settle(game, expect_chain := false) -> void:
	for i in 360:
		if game.g.state not in [R.FLIGHT,R.ROLL]:
			assert(not game.heartbeat.after_contact)
			assert(game.heartbeat.active_reason == (Heart.RECORD if expect_chain else 0))
			assert(game.heartbeat_green_chain == expect_chain)
			return
		if expect_chain:
			assert(game.heartbeat.active_reason == Heart.GALE and game.heartbeat.after_contact)
		game._process(1.0/60.0)
	assert(false,"shot did not settle")

func verify() -> void:
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	var r = game.g
	var heart = game.heartbeat
	var taps := []
	heart.tap_haptic.connect(func(t: int, strength: float): taps.append(Vector2(t,strength)))
	var outcome_audio := []
	var green_landing := [false]
	var flashes := []
	game.camera_fx.flashed.connect(func(kind: StringName): flashes.append(kind))
	var note_event := func(key: String):
		if key == "land" and r.surface(r.ball) == "Green":
			assert(heart.active_reason == Heart.GALE and heart.after_contact)
			green_landing[0] = true
		if key in ["water","cup","lip","putt_rest"] or (key == "land" and r.surface(r.ball) != "Green"):
			assert(heart.active_reason == 0 and heart.pulse == 0.0)
		if key in ["land","water","cup","lip","putt_rest"]:
			outcome_audio.append(key)
	r.event.connect(note_event)
	r.muted = true
	for hole in range(8):
		r.begin(hole)
		frames(game,0.55)
		assert(heart.active_reason == 0 and taps.is_empty())
	r.begin(8)
	r.club = 0
	var crosswind: Vector2 = r.wind()
	var compensated: Vector2 = r.cup() - crosswind * 1.09
	# Starts before Swing, even when the very first aim is away from the green.
	r.set_aim(Gale.art_to_world(Vector2(142,625)))
	frames(game,0.53)
	assert(heart.active_reason == Heart.GALE and taps.size() == 2 and not heart.player.playing)
	assert(taps[0].x == 78 and taps[1].x == 60)
	assert(is_equal_approx(taps[0].y,1.0) and is_equal_approx(taps[1].y,1.0))
	r.set_aim(compensated)
	frames(game,0.55)
	assert(heart.active_reason == Heart.GALE)
	var press := InputEventScreenTouch.new()
	press.pressed = true
	press.position = game.aim_circle()
	game._input(press)
	assert(game.aim_pointer != -2)
	var drag := InputEventScreenDrag.new()
	drag.position = game.world(Gale.art_to_world(Vector2(142,625)))
	game._input(drag)
	assert(r.ball.distance_to(r.cup()) > 250)
	frames(game,0.7)
	assert(heart.active_reason == Heart.GALE,"the beat must not stop mid-drag")
	press.pressed = false
	press.position = drag.position
	game._input(press)
	frames(game,0.55)
	assert(heart.active_reason == Heart.GALE,"releasing anywhere while at the tee must preserve the same beat")
	r.begin(8)
	r.set_aim(compensated)
	game.tap(game.IllustratedSwing.get_center())
	assert(heart.active_reason == Heart.GALE and is_equal_approx(heart.pulse,0.96))
	assert(is_equal_approx(taps.back().y,1.0))
	frames(game,0.09)
	var beat_phase: float = heart.phase
	game.tap(game.IllustratedSwing.get_center())
	assert(r.state == R.AIM and heart.active_reason == Heart.GALE and is_equal_approx(heart.phase,beat_phase))
	frames(game,8.0)
	assert(heart.active_reason == Heart.GALE and r.strokes == 0)
	r.set_aim(Gale.art_to_world(Vector2(142,625)))
	game._process(0.01)
	assert(heart.active_reason == Heart.GALE)
	r.begin(8)
	frames(game,0.55)
	game.notification(NOTIFICATION_APPLICATION_PAUSED)
	assert(heart.active_reason == 0)
	game.notification(NOTIFICATION_APPLICATION_RESUMED)
	for power: float in [1.0,0.80]:
		r.begin(8)
		r.club = 0
		r.set_aim(compensated)
		if power == 1.0:
			r.aim = r.aim.rotated(0.015)
		frames(game,0.50)
		swing(game,power)
		assert(heart.after_contact and heart.active_reason == Heart.GALE)
		assert(is_equal_approx(db_to_linear(heart.player.volume_db+34.0),36.0))
		var before_flight := taps.size()
		frames(game,0.78)
		assert(heart.after_contact and r.state == R.FLIGHT and taps.size() > before_flight)
		settle(game,power == 1.0)
		if power == 1.0:
			assert(green_landing[0] and outcome_audio.has("land") and r.surface(r.landing) == "Green")
			assert(r.surface(r.ball) == "Green" and r.strokes == 1)
			var towards_pin: Vector2 = r.ball.direction_to(r.cup())
			r.club = 3
			r.set_aim(r.ball + towards_pin.rotated(0.85)*8.0)
			frames(game,0.8)
			assert(heart.active_reason == Heart.RECORD and game.heartbeat_green_chain)
			r.set_aim(r.cup())
			swing(game,r.advice())
			settle(game)
			assert(r.state == R.ROUND_DONE and r.strokes == 2 and r.shot_outcome == &"eagle" and outcome_audio.back() == "cup")
			frames(game,0.33)
			assert(flashes.back() == &"celebration","keep the existing eagle flash on a make in two")
		else:
			assert(outcome_audio.back() == "water" and r.ball == r.hole()["tee"] and r.strokes == 2)
	r.begin(8)
	r.set_aim(compensated)
	r.aim = r.aim.rotated(-0.03)
	frames(game,0.55)
	swing(game,1.0)
	settle(game,true)
	r.club = 3
	r.set_aim(r.ball + r.ball.direction_to(r.cup()).rotated(1.1)*12.0)
	swing(game,0.15)
	settle(game)
	assert(r.state == R.AIM and r.strokes == 2 and not game.heartbeat_green_chain)
	frames(game,0.7)
	assert(heart.active_reason == 0,"missing the first putt must end the chain")
	r.begin(8)
	r.set_aim(compensated)
	r.aim = r.aim.rotated(-0.09)
	frames(game,0.55)
	assert(heart.active_reason == Heart.GALE)
	swing(game,1.0)
	settle(game)
	assert(outcome_audio.back() == "land" and r.surface(r.landing) == "Bunker" and heart.active_reason == 0)
	r.begin(8)
	r.strokes = 2
	r.ball = r.cup() + Vector2(0,4)
	r._set_defaults()
	frames(game,0.7)
	assert(heart.active_reason == 0,"a later green arrival does not start the tee-to-green cue")
	game._set_feedback(false,false)
	r.begin(8)
	frames(game,0.8)
	assert(heart.active_reason == 0)
	r.event.disconnect(note_event)
	game.free()
	game = Game.instantiate()
	root.add_child(game)
	assert(not game.heartbeat.enabled and not game.heartbeat.vibrating)
	print("Gale Bluff only: continuous aim, real drive-to-green and second-shot make/miss, splash and dry miss, eagle camera cue, mute, pause and saved toggle passed.")
	quit()
