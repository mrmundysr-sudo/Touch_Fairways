extends SceneTree

const Round = preload("res://round.gd")
const Pond = preload("res://mirror_pond.gd")
const Game = preload("res://main.tscn")
func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	var r = game.g
	r.begin(1)
	assert(roundi(r.distance()) == 174)
	assert(r.surface(r.ball) == "Fairway")
	assert(r.surface(r.cup()) == "Green")
	for sample in [[Vector2(560,700),"Water"],[Vector2(304,295),"Bunker"],[Vector2(820,345),"Bunker"],[Vector2(90,570),"Fairway"],[Vector2(480,1010),"Rough"],[Vector2(0,0),"Out of bounds"]]:
		var point := Pond.art_to_world(sample[0])
		assert(r.surface(point) == sample[1],str(sample)+": "+r.surface(point))
		assert(game.screen_to_world(game.world(point)).distance_to(point) < 0.001)
	var target: Vector2 = Pond.art_to_world(Vector2(560,700))
	game._pointer_down(game.aim_circle(), 0)
	game._drag_aim(game.world(target))
	assert(r.aim.dot(target.normalized()) > 0.999)
	game.tap(Vector2(234,455))
	assert(r.state == Round.ARMED)
	game.tap(game.world(target))
	r.step(0.56 * Round.POWER_SWEEP)
	game.tap(game.world(target))
	assert(r.state == Round.STRIKE_READY and r.strokes == 0 and r.ball == Vector2.ZERO)
	r.step(r.locked_cursor * Round.RETURN_SWEEP)
	game.tap(game.world(target))
	assert(r.state == Round.FLIGHT and r.strokes == 1)
	for i in 300:
		if r.state == Round.AIM: break
		r.step(1.0/60)
	assert(r.strokes == 2 and r.ball == Vector2.ZERO and r.message.begins_with("Water"))
	game.free()
	print("Mirror Pond: 174 yards; all terrain types, screen projection, aiming, three taps and water penalty passed.")
	quit()
