extends SceneTree

const R = preload("res://round.gd")
const Game = preload("res://main.tscn")

class TestRound extends "res://round.gd":
	var test_wind := Vector2.ZERO
	func wind() -> Vector2:
		return test_wind
	func elevation_feet(_p: Vector2) -> float:
		return 0.0
	func tree_canopy(_p: Vector2) -> Vector2:
		return Vector2.ZERO

func _initialize() -> void:
	verify.call_deferred()

func press(game, arm := false) -> void:
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.index = 0
	touch.position = Vector2(234,455) if arm else game.map_bounds().get_center()
	game._input(touch)

func shot(dir: Vector2, miss_offset: float, breeze: Vector2) -> TestRound:
	var r := TestRound.new()
	r.begin()
	r.aim = dir
	r.test_wind = breeze
	r.swing_button()
	r.step(R.POWER_SWEEP * 0.75)
	r.swing_button()
	r.step((0.75 - miss_offset) * R.RETURN_SWEEP)
	r.swing_button()
	return r

func verify() -> void:
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	var r = game.g
	var start: Vector2 = r.ball
	var impact := [0]
	r.contact.connect(func(): impact[0] += 1)
	press(game,true)
	assert(r.state == R.ARMED and r.strokes == 0)
	press(game)
	assert(r.state == R.METER and is_zero_approx(r.meter()) and r.ball == start and r.strokes == 0)
	r.step(0.68 * R.POWER_SWEEP)
	press(game)
	assert(r.state == R.STRIKE_READY and is_equal_approx(r.power,0.68) and is_equal_approx(r.contact_offset(),0.68))
	assert(r.ball == start and r.strokes == 0 and impact[0] == 0)
	r.step(0.68 * R.RETURN_SWEEP)
	assert(is_zero_approx(r.contact_offset()) and r.ball == start and r.strokes == 0)
	press(game)
	assert(r.state == R.FLIGHT and r.strokes == 1 and impact[0] == 1 and is_equal_approx(r.power,0.68))
	press(game)
	assert(r.strokes == 1 and impact[0] == 1)
	r.step(0.1)
	assert(r.ball != start)
	r.begin()
	r.club = 3
	press(game,true)
	assert(r.state == R.ARMED and r.strokes == 0)
	press(game)
	assert(r.state == R.METER and r.strokes == 0)
	r.step(0.5)
	press(game)
	assert(r.state == R.ROLL and r.strokes == 1 and impact[0] == 2 and r.curve == Vector2.ZERO)
	assert(r.landing == r.shot_start)
	r.begin()
	press(game,true)
	press(game)
	r.step(0.6)
	press(game)
	r.step(90.0)
	assert(r.state == R.STRIKE_READY and r.strokes == 0 and r.ball == start)
	r.cancel_swing()
	assert(r.state == R.AIM and r.strokes == 0)
	for dir in [Vector2.UP, Vector2.DOWN, Vector2.RIGHT, Vector2(-1, -1).normalized()]:
		var side := Vector2(-dir.y,dir.x)
		var straight := shot(dir, 0.0, Vector2.ZERO)
		var window := shot(dir, R.CONTACT_WINDOW * 0.9, Vector2.ZERO)
		var early := shot(dir, 0.12, Vector2.ZERO)
		var earlier := shot(dir, 0.22, Vector2.ZERO)
		var late := shot(dir, -0.15, Vector2.ZERO)
		assert(absf((straight.landing - straight.ball).dot(side)) < 0.001 and window.curve == Vector2.ZERO)
		assert(early.curve.dot(side) > 0.0 and earlier.curve.length() > early.curve.length() and late.curve.dot(side) < 0.0)
		early.step(early.duration / 2.0)
		assert(is_equal_approx((early.ball - early.shot_start).dot(side), early.curve.length() * 0.25))
		var head := shot(dir,0.0,-dir*9)
		var tail := shot(dir,0.0,dir*9)
		var cross := shot(dir,0.0,side*9)
		assert(head.carry_last < straight.carry_last and tail.carry_last > straight.carry_last)
		assert(is_equal_approx((cross.landing - straight.landing).dot(side),9.0*(0.44+0.65*0.75)))
		var combined := shot(dir,0.12,side*9)
		assert(is_equal_approx((combined.landing - cross.landing).dot(side),early.curve.length()))
	game.free()
	print("Three-tap touchscreen dispatch, exactly one impact, direction-relative curve, wind, cancellation and two-tap putting passed.")
	quit()
