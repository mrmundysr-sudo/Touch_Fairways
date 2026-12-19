extends SceneTree

const Game = preload("res://main.tscn")
const R = preload("res://round.gd")

func _initialize() -> void:
	verify.call_deferred()

func snapshot(name: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	var screen := root.get_texture().get_image()
	assert(screen.save_png("user://" + name + ".png") == OK)

func verify() -> void:
	var game := Game.instantiate()
	root.add_child(game)
	game.g.muted = true
	var r = game.g
	assert(R.HOLES.size() == 18)
	assert(R.HOLES[6].name == "Pinewater Isle" and R.HOLES[7].name == "Cedar Run" and R.HOLES[8].name == "Gale Bluff")
	for i in range(6,18):
		r.begin(i)
		var tee: Vector2 = r.ball
		assert(r.surface(tee) == "Fairway")
		assert(r.surface(r.cup()) == "Green")
		for p: Vector2 in [tee,r.cup()]:
			assert(game.map_bounds().has_point(game.world(p)))
			assert(game.screen_to_world(game.world(p)).distance_to(p) < 0.001)
		await snapshot("course-%d" % (i+1))
	r.begin(7)
	var bunker := Vector2.ZERO
	var found := false
	for x in range(410,875,5):
		for y in range(10,550,5):
			var p: Vector2 = game.screen_to_world(Vector2(x,y))
			if r.surface(p) == "Bunker":
				bunker = p
				found = true
				break
		if found: break
	assert(found)
	r.ball = bunker
	r.bunker_burial = 2
	r._set_defaults()
	game._process(0.0)
	assert(game._shot_background() == game.BunkerShot and r.lie_label().contains("30%"))
	await snapshot("bunker-view")
	r.ball = r.cup() + Vector2(0,4)
	assert(r.surface(r.ball) == "Green")
	r._set_defaults()
	game._process(0.0)
	assert(game.green_zoom > 1.0 and game._shot_background() == game.GreenShot)
	assert(not r.green_downhill(r.ball).is_zero_approx())
	await snapshot("green-view")
	r.set_aim(r.cup())
	r.launch(r.advice())
	assert(game.golfer_look.view_mode == 1)
	r.begin(13)
	assert(r.hole().name == "Downlook Ridge")
	assert(game.world(r.hole().tee).y < game.world(r.cup()).y)
	r.begin(17)
	assert(r.hole().name == "Final Carry")
	for score in [3,2,3,2,2,3,2,3,4,4,4,3,5,4,4,3,5,5]:
		r.scores.append(score)
	r.state = R.ROUND_DONE
	r.message = "Round complete!"
	game.arcade_solo = false
	await snapshot("eighteen-scorecard")
	game.tap(game.IllustratedSwing.get_center())
	assert(r.hole_index == 0 and r.scores.is_empty())
	print("Twelve course projections, bunker and green Shot View layers, portrait cut, eighteen-hole scorecard and Play Again passed.")
	quit()
