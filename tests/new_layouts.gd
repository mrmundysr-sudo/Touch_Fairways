extends SceneTree
const R = preload("res://round.gd")
const Game = preload("res://main.tscn")

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	var r = game.g
	var data: Array = [
		[R.AlderCrossing, game.AlderPlate, 320, 4, [[Vector2(580, 570), "Out of bounds"], [Vector2(605, 702), "Water"], [Vector2(620, 765), "Fairway"]]],
		[R.QuarryShelf, game.QuarryPlate, 152, 3, [[Vector2(445, 445), "Fairway"], [Vector2(600, 307), "Bunker"], [Vector2(900, 420), "Bunker"]]],
		[R.HemlockFork, game.HemlockPlate, 390, 4, [[Vector2(280, 600), "Fairway"], [Vector2(790, 520), "Fairway"], [Vector2(560, 530), "Rough"], [Vector2(970, 601), "Water"]]],
	]
	for i in data.size():
		r.begin(i + 3)
		var layout: GDScript = data[i][0]
		var plate: Texture2D = data[i][1]
		assert(plate.get_size() == layout.SIZE)
		assert(r.hole()["par"] == data[i][3] and roundi(r.distance()) == data[i][2])
		assert(r.surface(r.ball) == "Fairway" and r.surface(r.cup()) == "Green")
		assert(game.world(r.cup()).y > game.world(r.ball).y if i == 0 else game.world(r.cup()).y < game.world(r.ball).y)
		for entry in data[i][4]:
			var p: Vector2 = layout.art_to_world(entry[0])
			assert(r.surface(p) == entry[1], "%s: %s should be %s but was %s" % [r.hole()["name"],entry[0],entry[1],r.surface(p)])
			assert(game.screen_to_world(game.world(p)).distance_to(p) < 0.002)
	game.free()
	print("Approved hazards, tee/cup positions, yardages and both Hemlock fairways verified.")
	quit()
