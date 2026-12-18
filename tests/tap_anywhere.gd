extends SceneTree
const R = preload("res://round.gd")
const Game = preload("res://main.tscn")
func _initialize() -> void:
	verify.call_deferred()
func press(game, at: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.pressed = true
	event.position = at
	game._input(event)
func verify() -> void:
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	var r = game.g
	for hole in 3:
		r.begin(hole)
		var start: Vector2 = r.ball
		var original_aim: Vector2 = r.aim
		var point: Vector2 = game.map_bounds().get_center() + Vector2(45, -65)
		press(game, Vector2(330, 520))
		assert(r.state == R.AIM)
		press(game, point)
		assert(r.state == R.AIM and r.aim == original_aim and r.aim_yards == 0.0)
		var aim: Vector2 = r.aim
		var club: int = r.club
		var muted: bool = r.muted
		press(game, Vector2(238,450))
		assert(r.state == R.ARMED and r.strokes == 0)
		press(game, point)
		assert(r.state == R.METER and r.strokes == 0)
		r.step(R.POWER_SWEEP * 0.6)
		press(game, point)
		assert(r.state == R.STRIKE_READY and r.ball == start and r.strokes == 0)
		assert(r.aim == aim and r.club == club)
		r.step(R.RETURN_SWEEP * 0.6)
		press(game, Vector2(265,32)) # Sound area advances strike while active.
		assert(r.state == R.FLIGHT and r.strokes == 1 and r.muted == muted)
		press(game, point)
		assert(r.strokes == 1)
		r.begin(hole)
		r.club = 3
		press(game, Vector2(238,450))
		assert(r.state == R.ARMED and r.strokes == 0)
		press(game, point)
		assert(r.state == R.METER and r.strokes == 0)
		r.step(R.POWER_SWEEP * 0.5)
		press(game, Vector2(87,450)) # Club area advances putt while active.
		assert(r.state == R.ROLL and r.strokes == 1 and r.club == 3)
	game.free()
	print("All three holes: explicit Swing arms, then start/power/strike anywhere, no extra stroke, putt anywhere passed.")
	quit()
