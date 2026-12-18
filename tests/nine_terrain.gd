extends SceneTree
const Pinewater = preload("res://pinewater_isle.gd")
const Cedar = preload("res://cedar_run.gd")
const Gale = preload("res://gale_bluff.gd")

func _initialize() -> void:
	verify.call_deferred()

func sample(course, geometry, p: Vector2, expected: String) -> void:
	var world: Vector2 = geometry.art_to_world(p)
	var actual: String = course.surface(world)
	assert(actual == expected, "%s: expected %s, got %s" % [p, expected, actual])
	assert(geometry.world_to_art(world).distance_to(p) < 0.01)

func verify() -> void:
	var pine := Pinewater.new()
	var cedar := Cedar.new()
	var gale := Gale.new()
	for pair in [[pine,Pinewater,163.0],[cedar,Cedar,365.0],[gale,Gale,288.0]]:
		sample(pair[0],pair[1],pair[1].TEE,"Fairway")
		sample(pair[0],pair[1],pair[1].CUP,"Green")
		assert(absf(pair[1].art_to_world(pair[1].CUP).length()-pair[2]) < 0.25)
	sample(pine,Pinewater,Vector2(583,700),"Water")
	sample(pine,Pinewater,Vector2(773,1021),"Bunker")
	sample(cedar,Cedar,Vector2(360,550),"Fairway")
	sample(cedar,Cedar,Vector2(635,532),"Bunker")
	sample(cedar,Cedar,Vector2(542,152),"Bunker")
	assert(cedar.elevation_feet(Cedar.art_to_world(Cedar.CUP)) > cedar.elevation_feet(Cedar.art_to_world(Vector2(360,550)))+20.0)
	sample(gale,Gale,Vector2(402,392),"Out of bounds")
	sample(gale,Gale,Vector2(142,625),"Fairway")
	sample(gale,Gale,Vector2(695,1097),"Fairway")
	sample(gale,Gale,Vector2(991,899),"Bunker")
	sample(gale,Gale,Vector2(760,815),"Water")
	var gale_line := Gale.art_to_world(Gale.CUP).normalized()
	assert(gale.surface(gale_line * 280.0) == "Green")
	assert(gale.surface(gale_line * 248.0) == "Water")
	assert(is_equal_approx(gale.elevation_feet(Vector2.ZERO) - gale.elevation_feet(Gale.art_to_world(Gale.CUP)),90.0))
	assert(gale.tree_canopy(Gale.art_to_world(Vector2(35,517))).x > 50.0)
	assert(gale.tree_canopy(gale_line*120.0) == Vector2.ZERO)
	assert(gale.low_lane(Gale.art_to_world(Vector2(52,742))))
	print("Approved geometry verified: all nine additions' tee/cup distances, terrain, Gale direct carry and short water, hills and tree footprints.")
	quit()
