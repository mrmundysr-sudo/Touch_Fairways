extends SceneTree
const Game = preload("res://main.tscn")
const Look = preload("res://avatar/look.gd")
const Example = preload("res://art/avatars/example-0.webp")

func _initialize() -> void:
	verify.call_deferred()

func tap(at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = at
	e.pressed = down
	root.push_input(e,true)

func set_slider(s: HSlider, fraction: float) -> void:
	var r := s.get_global_rect()
	var point := Vector2(r.position.x+7.0+fraction*(r.size.x-14.0),r.get_center().y)
	tap(point,true)
	tap(point,false)

func verify() -> void:
	assert(not Input.emulate_mouse_from_touch)
	var sample := Example.get_image()
	sample.convert(Image.FORMAT_RGB8)
	for y in sample.get_height():
		for x in sample.get_width():
			var c := sample.get_pixel(x,y)
			var q := c.get_luminance()
			sample.set_pixel(x,y,Color(q*0.36,q*0.41,q*0.54))
	assert(sample.save_png(Look.face_path("male")) == OK)
	var prefs := ConfigFile.new()
	prefs.set_value("selection","golfer","male")
	prefs.set_value("male","custom",true)
	prefs.set_value("male","shade",0.18)
	prefs.set_value("male","face_grade_version",1)
	prefs.set_value("male","face_light",0.07)
	prefs.set_value("male","face_warmth",-0.16)
	prefs.set_value("male","face_target",Vector3(0.19,0.20,0.23))
	assert(prefs.save(Look.ProfileFile)==OK)
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	var look = game.golfer_look
	var setup = game.golfer_setup
	assert(look.custom and look.face_photo != null and is_equal_approx(look.shade,0.18))
	var source: Vector3 = look.face_pivot
	var target: Vector3 = look.face_target
	assert(target.x > source.x + 0.2 and target.x > target.z)
	assert(is_equal_approx(look.face_light,0.07) and is_equal_approx(look.face_warmth,-0.16))
	assert(look.mat_face.get_shader_parameter("face_target") == target)
	setup.open()
	for i in 3:
		await process_frame
	assert(setup.touch_sliders.size()==4)
	var f1 := float(look.shade)
	var f2 := float(look.skin_warmth)
	set_slider(setup.touch_sliders[2],0.81)
	set_slider(setup.touch_sliders[3],0.80)
	assert(look.face_light > 0.37 and look.face_warmth > 0.52)
	assert(is_equal_approx(f1,look.shade) and is_equal_approx(f2,look.skin_warmth))
	var fl := float(look.face_light)
	var fw := float(look.face_warmth)
	set_slider(setup.touch_sliders[0],0.30)
	set_slider(setup.touch_sliders[1],0.75)
	assert(look.shade < -0.18 and look.skin_warmth > 0.43)
	assert(is_equal_approx(fl,look.face_light) and is_equal_approx(fw,look.face_warmth))
	assert(look.mat_body.get_shader_parameter("warmth") > 0.43)
	assert(look.mat_face.get_shader_parameter("warmth") > 0.43)
	assert(look.mat_face.get_shader_parameter("face_warmth") > 0.52)
	setup._save()
	assert(int(look.prefs.get_value("male","face_grade_version")) == Look.FACE_GRADE_VERSION)
	look.choose("male")
	assert(look.custom and is_equal_approx(look.face_light,fl) and is_equal_approx(look.face_warmth,fw))
	assert(look.shade < -0.18 and look.skin_warmth > 0.43)
	setup.open()
	var classic_neck: Vector3 = look.base_neck
	setup._select_style("deep")
	var deep_target: Vector3 = look.face_target
	assert(look.preset == "deep" and look.base_neck.x < classic_neck.x - 0.08)
	assert(deep_target.x < target.x - 0.16)
	assert(is_equal_approx(look.face_light,fl) and is_equal_approx(look.face_warmth,fw))
	for view in setup.tone_preview:
		assert(view.material.get_shader_parameter("face_target") == deep_target)
	setup._select_style("classic")
	assert(look.face_target.x > deep_target.x + 0.08 and is_equal_approx(look.face_light,fl))
	setup._auto_match()
	assert(look.face_light == 0.0 and look.face_warmth == 0.0 and look.face_target != target)
	assert(look.shade < -0.18 and look.skin_warmth > 0.43)
	if DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().is_empty():
		await process_frame
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0]) == OK)
	game.free()
	print("Existing dim selfie auto-matched; both presets, all four touch controls and saved settings passed.")
	quit()
