extends SceneTree
const R = preload("res://round.gd")
const Cedar = preload("res://cedar_run.gd")

func _initialize() -> void:
	verify.call_deferred()

func shot(origin: Vector2, target: Vector2, power: float):
	var r := R.new()
	r.begin(7)
	r.ball = Cedar.art_to_world(origin)
	r.club = 0
	r.set_aim(Cedar.art_to_world(target))
	r.launch(power)
	for i in 360:
		if r.state not in [R.FLIGHT,R.ROLL]:
			return r
		r.step(1.0/60.0)
	assert(false,"Cedar test shot did not settle")
	return r

func verify() -> void:
	# Stock 0.1.18 reached the tee-side tree and stopped with 332 yd left
	# on this exact default line. Now both fairway-facing options get away.
	var down_line = shot(Cedar.TEE,Cedar.CUP,1.0)
	assert(not down_line.shot_tree_hit and down_line.strokes == 1)
	assert(down_line.surface(down_line.ball) == "Fairway" and down_line.distance() < 100)
	var layup = shot(Cedar.TEE,Vector2(440,660),0.78)
	assert(not layup.shot_tree_hit and layup.strokes == 1)
	assert(layup.surface(layup.ball) == "Fairway")
	var into_woods = shot(Cedar.TEE,Vector2(190,720),0.78)
	assert(into_woods.shot_tree_hit and into_woods.surface(into_woods.ball) == "Rough")
	var below_tee = shot(Vector2(335,1155),Vector2(325,550),0.80)
	assert(below_tee.shot_tree_hit and below_tee.surface(below_tee.ball) == "Rough")
	print("Cedar Run: reproduced default tee line now clears; planned fairway layup clears; shots toward woods/from below tee still hit.")
	quit()
