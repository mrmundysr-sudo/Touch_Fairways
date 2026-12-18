extends SceneTree
const R = preload("res://round.gd")
const Pinewater = preload("res://pinewater_isle.gd")
const Cedar = preload("res://cedar_run.gd")
const Gale = preload("res://gale_bluff.gd")

func _initialize() -> void:
	verify.call_deferred()

func resolve(r) -> void:
	for i in 400:
		if r.state not in [R.FLIGHT,R.ROLL]:
			return
		r.step(1.0/90)
	assert(false,"shot did not finish")

func choose_shot(index: int, start: Vector2, destination: Vector2, allowed: String) -> Dictionary:
	var best := {"error":INF}
	var trial := R.new()
	for club in [0,1,2]:
		for step in range(27,101,2):
			var power := float(step)/100.0
			trial.begin(index)
			trial.ball = start
			trial.club = club
			var wind: Vector2 = trial.wind()
			trial.set_aim(destination - wind * (0.44 + 0.65 * power))
			var heading: Vector2 = trial.aim
			trial.launch(power)
			if trial.surface(trial.landing) != allowed:
				continue
			resolve(trial)
			if trial.state != R.AIM or trial.shot_tree_hit or trial.strokes != 1 or trial.surface(trial.ball) != allowed:
				continue
			var error := destination.distance_to(trial.ball)
			if error < best.error:
				best = {"error":error,"club":club,"power":power,"heading":heading,"ball":trial.ball}
	return best

func perform(r, shot: Dictionary, allowed: String) -> void:
	r.club = shot.club
	r.aim = shot.heading
	var strikes: int = r.strokes
	r.launch(shot.power)
	resolve(r)
	assert(r.strokes == strikes+1 and r.state == R.AIM and r.surface(r.ball) == allowed)

func verify() -> void:
	for pair in [[7,Cedar.art_to_world(Vector2(455,673))],[8,Gale.art_to_world(Vector2(142,625))]]:
		var index: int = pair[0]
		var r := R.new()
		r.begin(index)
		var first := choose_shot(index,r.ball,pair[1],"Fairway")
		assert(first.error < 9.0, "%s: safer layup must land and stop on fairway; error %s" % [r.hole().name,first.error])
		perform(r,first,"Fairway")
		var second := choose_shot(index,r.ball,r.cup(),"Green")
		assert(second.error < 16.0, "%s: second shot must reach green; error %s" % [r.hole().name,second.error])
		perform(r,second,"Green")
		print("%s left route: %s → %s, first target error %.1f yd; second finished %.1f yd from cup." % [r.hole().name,R.CLUBS[first.club].name,R.CLUBS[second.club].name,first.error,second.error])
	# Both aim at the same painted island tree. An 81% drive comes down
	# through its branches; a full drive overflies the same footprint.
	var island := R.new()
	var aim_at := Pinewater.art_to_world(Vector2(234,990))
	for power in [0.81,1.0]:
		island.begin(6)
		assert(island.apply_conditions(PackedByteArray([0,0,0,0])))
		island.club = 0
		island.set_aim(aim_at)
		island.launch(power)
		if power == 1.0:
			var crossed := false
			for i in 120:
				var sample := island.sample_flight(float(i)/120)
				var canopy := island.tree_canopy(Vector2(sample.x,sample.y))
				if canopy.x > 0.0:
					crossed = true
					assert(sample.z * 3.0 > canopy.x)
			assert(crossed,"clearance case did not cross the tree footprint")
		resolve(island)
		assert(island.shot_tree_hit == (power < 1.0))
		if power < 1.0:
			assert(island.surface(island.ball) == "Rough" and island.carry_penalty() > 0.0)
	print("Pinewater Isle: 81% driver hit the real island tree and settled in penalized rough; full driver overflew the same canopy.")
	quit()
