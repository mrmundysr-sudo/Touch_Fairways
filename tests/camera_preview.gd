extends SceneTree
const Game = preload("res://main.tscn")

func _initialize() -> void:
	verify.call_deferred()

func tap(pos: Vector2) -> void:
	for down in [true,false]:
		var e := InputEventScreenTouch.new()
		e.index = 0
		e.position = pos
		e.pressed = down
		root.push_input(e,true)

func setup_button(setup, starts_with: String) -> Button:
	for btn: Button in setup.review_buttons:
		if btn.text.begins_with(starts_with): return btn
	return null

func verify() -> void:
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	var setup = game.golfer_setup
	game.g.muted = true
	setup.open()
	await process_frame
	await process_frame
	var btn := setup_button(setup,"Test Camera")
	assert(btn != null and btn.get_global_rect().end.x <= 912)
	var fx = game.camera_fx
	assert(fx.get_parent().layer > setup.layer)
	tap(btn.get_global_rect().get_center())
	assert(fx.remaining > 0.0 and not fx.player.playing)
	assert(fx.preview_rect == setup.tone_preview[0].get_global_rect())
	assert(setup.flash.text.contains("Sound on"))
	assert(game.g.strokes == 0 and game.g.state == game.Round.AIM)
	var toggle := setup_button(setup,"Camera Effects: On")
	tap(toggle.get_global_rect().get_center())
	await process_frame
	await process_frame
	assert(not fx.enabled and fx.remaining == 0.0)
	tap(setup_button(setup,"Test Camera").get_global_rect().get_center())
	assert(fx.remaining == 0.0 and setup.flash.text.contains("Turn Camera Effects on"))
	tap(setup_button(setup,"Camera Effects: Off").get_global_rect().get_center())
	await process_frame
	await process_frame
	fx.tick(0.4,true)
	game.g.muted = false
	tap(setup_button(setup,"Test Camera").get_global_rect().get_center())
	assert(fx.remaining > 0.0 and setup.flash.text == "Test flash and shutter.")
	if DisplayServer.get_name() != "headless":
		assert(fx.player.playing)
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("user://test-camera.png") == OK)
	print("Test Camera touch controls, visible preview bounds, mute, shutter, off toggle and no strokes passed.")
	quit()
