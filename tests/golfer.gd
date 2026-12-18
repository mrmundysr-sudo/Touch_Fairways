extends SceneTree
const Game = preload("res://main.tscn")
const Round = preload("res://round.gd")
const EXAMPLE = preload("res://art/avatars/example-0.webp")

func _initialize() -> void:
	run.call_deferred()

func tap(game: Node, location: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.position = location
	event.pressed = true
	game._input(event)
	event.pressed = false
	game._input(event)

func capture(name: String) -> void:
	if DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().is_empty():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0].path_join(name+".png"))

func run() -> void:
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	game.g.muted = true
	game.golfer_look.choose("female")
	assert(game.golfer_look.body_image.get_size() == Vector2(800,520))
	await capture("address")
	tap(game,game.GolferButton.get_center())
	assert(game.golfer_setup.visible)
	game.golfer_setup.photo = EXAMPLE.get_image()
	game.golfer_setup.zoom = 1.0
	game.golfer_setup.show_crop()
	await capture("crop")
	game.golfer_setup._make_ink()
	assert(game.golfer_setup.tone_preview.size() == 3 and game.golfer_setup.pending_ink.get_size() == Vector2i(320,320))
	for i in 3:
		var mat: ShaderMaterial = game.golfer_setup.tone_preview[i].material
		assert(mat.get_shader_parameter("custom"))
		assert(mat.get_shader_parameter("reaction") == 0.0)
		assert(is_equal_approx(mat.get_shader_parameter("head_lift"),[0.0,0.010,-0.010][i]))
	await capture("reactions")
	game.golfer_setup._save()
	assert(FileAccess.file_exists("user://fairways-face-female.png") and not game.golfer_setup.visible)
	game.golfer_look.choose("female")
	assert(game.golfer_look.custom and game.golfer_look.face_photo.get_width() == 320)
	var g = game.g
	tap(game, game.IllustratedSwing.get_center())
	tap(game, Vector2(450,200))
	game._process(0.01)
	assert(game.golfer_look.view_mode == 0 and g.state == Round.METER)
	g.step(Round.POWER_SWEEP * 0.67)
	tap(game, Vector2(450,200))
	g.step(g.locked_cursor * Round.RETURN_SWEEP)
	tap(game, Vector2(450,200))
	assert(game.golfer_look.view_mode == 1 and game.golfer_look.expression == 0 and g.strokes == 1)
	await capture("impact")
	for i in 300:
		game._process(1.0/60)
		if g.state == Round.AIM:
			break
	assert(game.golfer_look.view_mode == 2)
	for i in 130:
		game._process(1.0/60)
	assert(game.golfer_look.view_mode == 0)
	game.golfer_look.watch()
	game.golfer_look.react(&"water")
	assert(game.golfer_look.expression == -1)
	game.golfer_look.reset_view()
	game.golfer_look.watch()
	game.golfer_look.react(&"ace")
	assert(game.golfer_look.expression == 1 and game.golfer_look.big_reaction)
	game._set_mirror_art(true,false)
	assert(game.mirror_art.get_size() == Vector2(837,974))
	game._set_mirror_art(false,false)
	assert(game.mirror_art.get_size() == Vector2(1162,1353))
	game.free()
	print("Golfer: crop, three private previews, saved portrait, contact cut, results, Mirror Pond switch passed.")
	quit()
