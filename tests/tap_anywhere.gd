extends SceneTree
const R = preload("res://round.gd")
const Game = preload("res://main.tscn")

func _initialize() -> void:
	verify.call_deferred()

func press(game, at: Vector2) -> void:
	for down in [true,false]:
		var event := InputEventScreenTouch.new()
		event.pressed = down
		event.position = at
		game._input(event)

func verify() -> void:
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	var r = game.g
	var control := Vector2(238,450)
	var left := Vector2(265,32)
	for hole in R.HOLES.size():
		r.begin(hole)
		var start: Vector2 = r.ball
		var point: Vector2 = game.map_bounds().get_center() + Vector2(45,-65)
		press(game, point)
		assert(r.state == R.AIM and game._aim_visible())
		var grab: Vector2 = game.aim_circle()
		game._pointer_down(grab,0)
		game._drag_aim(grab+Vector2(12,12))
		var aim: Vector2 = r.aim
		var yards: float = r.aim_yards
		assert(yards > 0.0)
		for timing_taps in [0,1,2]:
			press(game,control)
			assert(r.state == R.ARMED and not game._aim_visible())
			for i in timing_taps:
				r.step(0.4 * R.POWER_SWEEP)
				press(game,point)
			press(game,control)
			assert(r.state == R.AIM and game._aim_visible())
			assert(r.aim == aim and r.aim_yards == yards and r.strokes == 0 and r.ball == start)
		press(game,control)
		press(game,left)
		press(game,Vector2(330,20)) # Online button, not a swing tap.
		press(game,Vector2(960,559))
		assert(r.state == R.ARMED)
		press(game,point)
		assert(r.state == R.METER)
		press(game,left)
		assert(r.state == R.METER)
		r.step(R.POWER_SWEEP * 0.6)
		press(game,point)
		assert(r.state == R.STRIKE_READY and r.ball == start and r.strokes == 0)
		press(game,left)
		assert(r.state == R.STRIKE_READY and r.aim == aim)
		r.step(R.RETURN_SWEEP * 0.6)
		press(game,point)
		assert(r.state == R.FLIGHT and r.strokes == 1)
		press(game,point)
		assert(r.strokes == 1)
		r.begin(hole)
		r.club = 3
		press(game,control)
		press(game,point)
		assert(r.state == R.METER and r.strokes == 0)
		r.step(R.POWER_SWEEP * 0.5)
		press(game,Vector2(87,450))
		assert(r.state == R.METER and r.strokes == 0)
		press(game,point)
		assert(r.state == R.ROLL and r.strokes == 1 and r.club == 3)
	game.free()
	print("Six holes: drag to aim, arm and hide circle, cancel and restore aim, course-only three-tap swing and two-tap putt passed.")
	quit()
