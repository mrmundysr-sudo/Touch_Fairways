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
	assert(r.state in [R.FLIGHT,R.ROLL] and game.heartbeat.pulse == 0.0)

func settle(game, taps: Array) -> void:
	var before := taps.size()
	for i in 360:
		if game.g.state not in [R.FLIGHT,R.ROLL]:
			assert(not game.heartbeat.after_contact and game.heartbeat.active_reason == 0)
			return
		game._process(1.0/60.0)
		assert(game.heartbeat.pulse == 0.0 and taps.size() == before)
	assert(false,"shot did not settle")

func near_record(game) -> void:
	var r = game.g
	r.begin(8)
	r.scores.assign([4,3,5,4,3,4,3,4])
	r.best = 35
	r.strokes = 2
	r.ball = r.cup() + Vector2(0,4)
	r._set_defaults()
	assert(r.surface(r.ball) == "Green" and r.club == 3)

func verify() -> void:
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	var r = game.g
	var heart = game.heartbeat
	var taps := []
	heart.tap_haptic.connect(func(t: int, strength: float): taps.append(Vector2(t,strength)))
	var outcome_audio := []
	r.event.connect(func(key: String):
		if key in ["land","water","cup","lip","putt_rest"]:
			assert(heart.active_reason == 0 and heart.pulse == 0.0)
			outcome_audio.append(key))
	r.muted = true
	r.begin(8)
	r.club = 0
	var crosswind: Vector2 = r.wind()
	var compensated: Vector2 = r.cup() - crosswind * 1.09
	r.set_aim(compensated)
	frames(game,0.53)
	assert(heart.active_reason == Heart.GALE and taps.size() == 2 and not heart.player.playing)
	assert(taps[0].x == 26 and taps[1].x == 20)
	assert(is_equal_approx(taps[0].y,1.0) and is_equal_approx(taps[1].y,1.0))
	r.set_aim(Gale.art_to_world(Vector2(142,625)))
	game._process(0.01)
	assert(heart.active_reason == 0 and heart.pulse == 0.0)
	r.set_aim(compensated)
	frames(game,0.55)
	assert(heart.active_reason == 0,"same hole/club should not repeatedly cue")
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
	assert(heart.active_reason == 0 and heart.pulse == 0.0)
	r.begin(8)
	frames(game,0.55)
	game.notification(NOTIFICATION_APPLICATION_PAUSED)
	assert(heart.active_reason == 0)
	game.notification(NOTIFICATION_APPLICATION_RESUMED)
	for power: float in [1.0,0.80]:
		r.begin(8)
		r.club = 0
		r.set_aim(compensated)
		frames(game,0.50)
		swing(game,power)
		assert(heart.after_contact and heart.active_reason == Heart.GALE)
		assert(is_equal_approx(db_to_linear(heart.player.volume_db+35.0),12.0))
		settle(game,taps)
		if power == 1.0:
			assert(outcome_audio.has("land") and r.surface(r.landing) == "Green")
		else:
			assert(outcome_audio.back() == "water" and r.ball == r.hole()["tee"] and r.strokes == 2)
	near_record(game)
	frames(game,0.55)
	assert(game._heartbeat_reason() == Heart.RECORD and heart.active_reason == Heart.RECORD)
	var power_to_cup: float = r.advice()
	swing(game,power_to_cup)
	assert(heart.after_contact and heart.active_reason == Heart.RECORD)
	settle(game,taps)
	assert(r.state == R.ROUND_DONE and outcome_audio.back() == "cup" and r.best == 33)
	near_record(game)
	r.best = 33
	assert(game._heartbeat_reason() == 0,"ties must not cue")
	r.best = 35
	r.ball = r.cup() + Vector2(0,9)
	r._set_defaults()
	var prior := taps.size()
	game._set_feedback(true,false)
	frames(game,0.55)
	assert(heart.active_reason == Heart.RECORD and taps.size() == prior)
	swing(game,0.09)
	assert(heart.after_contact and heart.active_reason == Heart.RECORD)
	settle(game,taps)
	assert(r.state == R.AIM and r.best == 35 and outcome_audio.back() == "putt_rest")
	game._set_feedback(false,false)
	near_record(game)
	frames(game,0.8)
	assert(heart.active_reason == 0)
	game.free()
	game = Game.instantiate()
	root.add_child(game)
	assert(not game.heartbeat.enabled and not game.heartbeat.vibrating)
	print("Heartbeat: Gale green/splash, safe layup, cancel/pause, record putt make/miss/tie, pair/mute/vibration and saved toggle passed.")
	quit()
