extends SceneTree
const R = preload("res://round.gd")
const Game = preload("res://main.tscn")
func _initialize() -> void:
	verify.call_deferred()

func touch(game, at: Vector2, pressed: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = at
	e.pressed = pressed
	game._input(e)

func move(game, at: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.position = at
	game._input(e)

func verify() -> void:
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	var r = game.g
	for hole in R.HOLES.size():
		r.begin(hole)
		var start: Vector2 = r.ball
		var initial: Vector2 = r.aim
		var handle: Vector2 = game.aim_circle()
		var desired: Vector2 = start + initial.rotated(0.16) * 55.0
		var location: Vector2 = game.world(desired)
		touch(game, location, true)
		move(game, location + Vector2(10,20))
		touch(game, location, false)
		assert(r.aim == initial and r.aim_yards == 0.0)
		touch(game, handle, true)
		touch(game, handle, false)
		assert(r.aim == initial and r.aim_yards == 0.0)
		touch(game, handle, true)
		move(game, location)
		touch(game, location, false)
		assert(game.aim_circle().distance_to(location) < 0.01)
		assert(r.aim.dot((desired - start).normalized()) > 0.999 and is_equal_approx(r.aim_yards,55.0))
		var guide: float = r.advice()
		assert(guide > 0.055 and guide < 1.0)
		touch(game, Vector2(238,450), true)
		assert(r.state == R.ARMED)
		touch(game, location, true)
		r.step(R.POWER_SWEEP * 1.25)
		assert(is_equal_approx(r.meter(),1.0))
		touch(game, location, true)
		assert(r.state == R.STRIKE_READY and is_equal_approx(r.power,1.0))
		r.step(R.RETURN_SWEEP)
		touch(game, location, true)
		assert(r.state == R.FLIGHT and r.strokes == 1 and is_equal_approx(r.power,1.0))
		assert(r.landing.distance_to(start) > 55.0)
	r.begin(0)
	r.ball = r.cup() + Vector2(0,8)
	r.club = 3
	r.set_aim(r.ball + Vector2(0,-5))
	assert(is_equal_approx(r.advice(), 5.0 / r.club_range()))
	var target_power: float = r.advice()
	r.launch(target_power)
	assert(is_equal_approx(r.finish.distance_to(r.shot_start),5.0))
	game.free()
	print("Six holes: drag the circle only, preserve aim on taps, power guide never caps full shots; putt power matches distance.")
	quit()
