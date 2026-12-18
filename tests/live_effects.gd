extends SceneTree
const Game = preload("res://main.tscn")
const R = preload("res://round.gd")
const Heart = preload("res://heartbeat.gd")

class MatchGate extends RefCounted:
	# Match Game marks contact immediately, which locks new shot input.
	var busy := false
	var view := Control.new()
	func _init() -> void:
		view.hide()
	func can_shoot() -> bool: return not busy
	func input_blocked(_at: Vector2) -> bool: return false
	func intercept_swing() -> bool: return not can_shoot()
	func notify_contact() -> void: busy = true
	func update(_dt: float) -> void: pass
	func has_match() -> bool: return true

func _initialize() -> void:
	verify.call_deferred()

func frames(game, seconds: float) -> void:
	for i in ceili(seconds*60.0):
		game._process(1.0/60.0)

func tap(game, point: Vector2) -> void:
	for down in [true,false]:
		var e := InputEventScreenTouch.new()
		e.index = 0
		e.pressed = down
		e.position = point
		game._input(e)

func verify() -> void:
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	var r = game.g
	r.muted = true
	r.begin(8)
	var flashes := []
	game.camera_fx.flashed.connect(func(k: StringName): flashes.append(k))
	var target: Vector2 = r.cup()-r.wind()*1.09
	r.set_aim(target)
	r.aim = r.aim.rotated(0.015)
	# Preview bypassed these live-effect flags and so could work while live
	# shots were quiet. Simulate stale Android foreground notifications.
	game.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	game.notification(NOTIFICATION_APPLICATION_PAUSED)
	frames(game,0.55)
	assert(game.heartbeat.active_reason == 0 and not game._camera_available())
	tap(game,game.map_bounds().position + Vector2(30,120))
	frames(game,0.55)
	assert(game._camera_available() and game.heartbeat.active_reason == Heart.GALE)
	game.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	game.notification(NOTIFICATION_APPLICATION_RESUMED)
	frames(game,0.55)
	assert(game._camera_available() and game.heartbeat.active_reason == Heart.GALE)
	var live_online = game.online
	var gate := MatchGate.new()
	game.online = gate
	tap(game,game.IllustratedSwing.get_center())
	var course: Vector2 = game.map_bounds().get_center()
	tap(game,course)
	frames(game,R.POWER_SWEEP)
	r.meter_time = R.POWER_SWEEP
	tap(game,course)
	frames(game,R.RETURN_SWEEP)
	r.meter_time = R.RETURN_SWEEP
	tap(game,course)
	assert(gate.busy and game.heartbeat.after_contact and game.heartbeat.active_reason == Heart.GALE)
	assert(flashes == [&"chance"] and game.last_camera_contact == "flash sent")
	frames(game,0.55)
	assert(r.state == R.FLIGHT and gate.busy)
	assert(game.heartbeat.after_contact and game.heartbeat.active_reason == Heart.GALE,
		"waiting on the online turn must not cut the accepted drive's effects")
	for i in 220:
		if r.state == R.AIM: break
		game._process(1.0/60.0)
	assert(r.surface(r.ball) == "Green" and r.strokes == 1 and game.heartbeat_green_chain)
	gate.busy = false
	frames(game,0.50)
	assert(game.heartbeat.active_reason == Heart.RECORD)
	r.set_aim(r.cup())
	tap(game,game.IllustratedSwing.get_center())
	tap(game,course)
	var power: float = r.advice()
	frames(game,R.POWER_SWEEP*power)
	r.meter_time = R.POWER_SWEEP*power
	tap(game,course)
	assert(gate.busy and game.heartbeat.active_reason == Heart.RECORD and flashes == [&"chance",&"chance"])
	frames(game,1.6)
	assert(r.shot_outcome == &"eagle" and game.heartbeat.active_reason == 0)
	assert(flashes == [&"chance",&"chance",&"celebration"])
	gate.view.free()
	game.online = live_online
	# Regression: a temporary interruption can stop the presentation while
	# the first drive is already in flight. The on-green lie still wins.
	r.begin(8)
	r.club = 0
	r.set_aim(r.cup()-r.wind()*1.09)
	r.aim = r.aim.rotated(0.015)
	frames(game,0.55)
	r.launch(1.0)
	frames(game,0.4)
	assert(r.state == R.FLIGHT)
	game.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(game.heartbeat.active_reason == 0)
	game.notification(NOTIFICATION_APPLICATION_RESUMED)
	for i in 220:
		if r.state == R.AIM: break
		game._process(1.0/60.0)
	assert(r.surface(r.ball) == "Green" and r.strokes == 1 and game.heartbeat_green_chain,
		"an interrupted heartbeat must not invalidate a first-shot green")
	frames(game,0.55)
	assert(game.heartbeat.active_reason == Heart.RECORD)
	var begin_phase: float = game.heartbeat.phase
	r.set_aim(r.ball + r.ball.direction_to(r.cup()).rotated(0.9)*9)
	game._process(0.01)
	assert(game.heartbeat.active_reason == Heart.RECORD and not is_equal_approx(begin_phase,game.heartbeat.phase))
	print("Live effects: paused app is quiet; touch or resume restores live camera and heartbeat; relay lock preserves an accepted drive and eagle putt.")
	quit()
