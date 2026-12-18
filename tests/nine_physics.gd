extends SceneTree
const R = preload("res://round.gd")
const Gale = preload("res://gale_bluff.gd")

class Fixture extends "res://round.gd":
	var grade := 0.0
	var hazard_x := INF
	var woods := false
	var lane := false
	var canopy_feet := 35.0
	var good_lie := "Fairway"
	var tier := 1
	func wind() -> Vector2:
		return Vector2.ZERO
	func elevation_feet(p: Vector2) -> float:
		return p.x * grade
	func surface(p: Vector2) -> String:
		return "Water" if p.x >= hazard_x else good_lie
	func rough_depth(_p: Vector2) -> int:
		return tier
	func tree_canopy(p: Vector2) -> Vector2:
		return Vector2(canopy_feet,0.8) if woods and absf(p.x-68.0)<4.0 else Vector2.ZERO
	func _low_lane(_p: Vector2) -> bool:
		return lane

func _initialize() -> void:
	verify.call_deferred()

func prepare(g: Fixture, club_index: int = 0) -> void:
	g.begin()
	g.ball = Vector2.ZERO
	g.club = club_index
	g.set_aim(Vector2(120,0))

func resolve(g) -> void:
	for i in 300:
		if g.state != R.ROLL and g.state != R.FLIGHT:
			return
		g.step(1.0/60)
	assert(false,"shot did not finish")

func verify() -> void:
	var g := Fixture.new()
	prepare(g)
	var neutral: float = g.advice()
	g.launch(1.0)
	assert(is_equal_approx(g.carry_last,250.0))
	var original_roll: float = g.finish.distance_to(g.landing)
	for slope: float in [-0.12,0.12]:
		g.grade = slope
		prepare(g)
		assert(is_equal_approx(neutral,g.advice()))
		g.launch(1.0)
		assert((g.carry_last-250.0) * slope < 0.0)
		assert(absf((g.carry_last-250.0)+g.elevation_feet(g.landing)/3.0)<0.3)
		if slope < 0.0:
			assert(g.finish.distance_to(g.landing) < original_roll)
	g.grade = 0.0
	for i in 3:
		g.good_lie = "Rough"
		g.tier = i
		prepare(g)
		assert(is_equal_approx(g.advice(),neutral))
		g.launch(0.4)
		assert(is_equal_approx(g.carry_last,100.0 * (1.0-R.ROUGH_CARRY[i])))
		assert(g.lie_label().contains("−%d%%" % roundi(R.ROUGH_CARRY[i]*100.0)))
		g.good_lie = "Bunker"
		prepare(g)
		g.bunker_burial = i
		g.launch(0.4)
		assert(is_equal_approx(g.carry_last,100.0 * (1.0-R.BUNKER_CARRY[i])))
		assert(g.lie_label().contains("−%d%%" % roundi(R.BUNKER_CARRY[i]*100.0)))
	g.good_lie = "Bunker"
	for i in 3:
		prepare(g)
		g.launch([0.30,0.60,0.96][i])
		resolve(g)
		assert(g.bunker_burial==i and g.surface(g.ball)=="Bunker")
	g.good_lie = "Fairway"
	g.hazard_x = 98.0
	prepare(g)
	g.launch(0.40)
	while g.state == R.FLIGHT:
		g.step(1.0/60)
	assert(g.state==R.AIM and g.ball==Vector2.ZERO and g.strokes==2 and g.shot_outcome==&"water")
	g.hazard_x = INF
	g.woods = true
	g.canopy_feet = 79.0
	prepare(g)
	var events := [0]
	g.event.connect(func(event_name: String):
		if event_name == "tree":
			events[0] += 1)
	g.launch(0.48)
	resolve(g)
	assert(g.shot_tree_hit and g.ball.x < 85.0 and events[0]==1 and "TREE HIT" in g.message)
	prepare(g)
	g.launch(1.0)
	resolve(g)
	assert(not g.shot_tree_hit and g.ball.x > 250.0 and events[0]==1)
	g.canopy_feet = 62.0
	prepare(g)
	g.launch(0.52)
	resolve(g)
	assert(g.shot_tree_hit and g.ball.x>85.0 and g.ball.x<127.0 and events[0]==2)
	g.lane = true
	g.canopy_feet = 80.0
	prepare(g)
	g.launch(0.28)
	resolve(g)
	assert(not g.shot_tree_hit and g.ball.x>=69.9, "punch at %s hit=%s" % [g.ball,g.shot_tree_hit])
	var gale := R.new()
	gale.begin(8)
	gale.club = 0
	var straight := gale.ball.direction_to(gale.cup())
	var drift := gale.wind() * 1.09
	gale.aim = (straight * 280.0 - drift).normalized()
	gale.launch(1.0)
	assert(gale.surface(gale.landing) == "Green","Gale driver lands "+str(gale.landing)+" "+gale.surface(gale.landing))
	resolve(gale)
	assert(gale.strokes==1 and not gale.shot_tree_hit)
	gale.begin(8)
	gale.club = 0
	gale.aim = (straight * 220.0 - gale.wind()).normalized()
	gale.launch(0.80)
	assert(gale.surface(gale.landing)=="Water")
	resolve(gale)
	assert(gale.strokes==2 and gale.ball==Vector2.ZERO and gale.shot_outcome==&"water")
	gale.begin(8)
	gale.club = 1
	var lay_power := 0.46
	gale.aim = (Gale.art_to_world(Vector2(142,625)) - gale.wind() * (0.44 + 0.65*lay_power)).normalized()
	gale.launch(lay_power)
	resolve(gale)
	assert(gale.strokes == 1 and gale.surface(gale.ball) == "Fairway" and Gale.world_to_art(gale.ball).x < 220.0)
	gale.club = 0
	var approach_power := 0.84
	gale.aim = (gale.cup() - gale.ball - gale.wind() * (0.44 + 0.65*approach_power)).normalized()
	gale.launch(approach_power)
	resolve(gale)
	assert(gale.strokes == 2 and gale.surface(gale.ball) == "Green")
	var copper := R.new()
	copper.begin(2)
	copper.club = 0
	copper.rotate_aim(-0.77)
	copper.launch(0.48)
	resolve(copper)
	assert(copper.shot_tree_hit and copper.strokes==1 and "TREE HIT" in copper.message)
	copper.begin(2)
	copper.club = 0
	copper.rotate_aim(-0.77)
	copper.launch(1.0)
	resolve(copper)
	assert(not copper.shot_tree_hit and copper.carry_last>230.0)
	var island := R.new()
	island.begin(6)
	island.club=1
	island.launch(0.63)
	resolve(island)
	assert(island.strokes==2 and island.ball==Vector2.ZERO and island.shot_outcome==&"water")
	print("Actual courses: compensated Gale drive landed on green, left shore makes a viable two-shot route, short Gale/Pinewater shots splash back to tee, and partial/full copper drives hit/clear the same tree cluster.")
	print("Physics fixtures: flat marker, terrain-aware carry and rollout, six lie penalties, burial depth, touchdown splash, tree solid/glance/clear/punch passed.")
	quit()
