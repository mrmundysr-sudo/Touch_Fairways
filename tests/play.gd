extends SceneTree
const R = preload("res://round.gd")

func _initialize() -> void:
	var r = R.new()
	r.begin()
	assert(r.surface(r.ball) == "Fairway")
	r.set_aim(r.ball+Vector2.RIGHT*10)
	r.launch(1)
	_settle(r)
	assert(r.strokes == 2 and r.ball == r.hole()["tee"] and r.message.contains("+1 stroke"))
	r.begin()
	r.aim = Vector2.UP
	r.swing_button()
	for _i in 44: r.step(1.0/60)
	assert(r.state == R.METER and r.meter() > 0.65)
	r.swing_button()
	assert(r.state == R.STRIKE_READY and r.strokes == 0)
	r.step(r.locked_cursor * R.RETURN_SWEEP)
	r.swing_button()
	assert(r.state == R.FLIGHT and r.strokes == 1)
	_settle(r)
	assert(r.state == R.AIM)
	r.new_round()
	var stroke_record := []
	for hole in range(R.HOLES.size()):
		assert(r.hole_index == hole and r.state == R.AIM)
		for _turn in range(10):
			if r.state != R.AIM: break
			var choice := _best_shot(r)
			r.club = choice[0]
			r.aim = choice[1]
			r.launch(choice[2])
			_settle(r)
		assert(r.state == (R.ROUND_DONE if hole==2 else R.HOLED))
		stroke_record.append(r.strokes)
		if hole<2: r.swing_button()
	assert(r.scores.size()==3)
	r.next_hole()
	assert(r.hole_index==0 and r.strokes==0 and r.scores.is_empty())
	print("Full 3-hole round played from the tees in ",stroke_record," strokes; aiming, contact, meter, penalty and replay passed.")
	quit()

func _settle(r) -> void:
	for _i in range(360):
		if r.state in [R.AIM,R.HOLED,R.ROUND_DONE]: return
		r.step(1.0/60)
	assert(false,"shot never settled")

func _best_shot(r) -> Array:
	var goal: Vector2 = r.cup() - r.ball
	var best := INF
	var choice := []
	var options: Array = [3] if goal.length()<23 else [0,1,2,3]
	for c in options:
		for offset in [-0.70,-0.48,-0.27,-0.13,-0.06,-0.03,0.0,0.03,0.06,0.13,0.27,0.48,0.70]:
			var angle: Vector2 = goal.normalized().rotated(offset)
			var sim = R.new()
			sim.begin(r.hole_index)
			sim.ball=r.ball
			sim.club=c
			sim.aim=angle
			var target: float = sim.advice()
			for power in [0.11,0.24,0.41,0.60,0.76,0.92,1.0,target*0.89,target,target*1.10]:
				sim.ball=r.ball
				sim.state=R.AIM
				sim.strokes=0
				sim.club=c
				sim.aim=angle
				sim.launch(power)
				_settle(sim)
				if sim.state != R.AIM:
					return [c,angle,power]
				var score: float = sim.distance() + (30.0 if sim.strokes>1 else 0.0) + (7.0 if sim.surface(sim.ball)=="Bunker" else 0.0)
				if score < best:
					best=score
					choice=[c,angle,power]
	return choice
