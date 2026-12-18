extends SceneTree

const Main = preload("res://main.tscn")
const Ink = preload("res://avatar/ink.gd")
const Example = preload("res://art/avatars/example-0.webp")

func _initialize() -> void:
	run.call_deferred()

func touch(i: int, at: Vector2, down: bool, cancelled: bool = false) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i
	e.position = at
	e.pressed = down
	e.canceled = cancelled
	root.push_input(e,true)

func drag(i: int, at: Vector2, offset: Vector2 = Vector2.ZERO) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i
	e.position = at
	e.relative = offset
	root.push_input(e,true)

func run() -> void:
	assert(not Input.emulate_mouse_from_touch)
	var game := Main.instantiate()
	root.add_child(game)
	game.set_process(false)
	var setup = game.golfer_setup
	setup.open()
	setup.photo = Example.get_image()
	setup.show_crop()
	for i in 3:
		await process_frame
	var xs: HSlider = setup.crop_sliders[1]
	var xrect := xs.get_global_rect()
	var xleft := xrect.get_center() - Vector2(xrect.size.x * 0.31,0)
	var xright := xrect.get_center() + Vector2(xrect.size.x * 0.28,0)
	touch(0,xleft,true)
	assert(setup.shift_x < 0.35, "tap on slider should reposition photo")
	drag(0,xright, xright-xleft)
	touch(0,xright,false)
	assert(setup.shift_x > 0.70,"drag on slider should reposition photo")
	var ys: HSlider = setup.crop_sliders[2]
	var yrect := ys.get_global_rect()
	var ydown := yrect.get_center() + Vector2(yrect.size.x * 0.28,0)
	touch(0,ydown,true)
	touch(0,ydown,false)
	assert(setup.shift_y > 0.70,"vertical crop slider should respond")
	var zs: HSlider = setup.crop_sliders[0]
	var zrect := zs.get_global_rect()
	var zout := zrect.get_center() - Vector2(zrect.size.x * 0.48,0)
	touch(1,zout,true)
	touch(1,zout,false)
	assert(setup.zoom < 1.0,"must be able to zoom out")
	setup._reset_crop()
	var bounds: Rect2 = setup.crop_preview.get_global_rect()
	assert(is_equal_approx(bounds.size.x,bounds.size.y))
	var at := bounds.get_center()
	var delta := Vector2(14, -12)
	var before: Vector4 = setup.crop_mat.get_shader_parameter("crop_uv")
	touch(0,at,true)
	drag(0,at+delta,delta)
	touch(0,at+delta,false)
	var after: Vector4 = setup.crop_mat.get_shader_parameter("crop_uv")
	assert(after.x < before.x and after.y > before.y, "photo should follow the finger")
	assert(setup.shift_x < 0.5 and setup.shift_y > 0.5)
	assert(absf(xs.value-setup.shift_x)<0.011 and absf(ys.value-setup.shift_y)<0.011)
	setup._reset_crop()
	var left := at - Vector2(32,0)
	var right := at + Vector2(32,0)
	touch(0,left,true)
	touch(1,right,true)
	drag(0,left-Vector2(24,0))
	drag(1,right+Vector2(24,0))
	assert(setup.zoom > 1.65 and absf(zs.value-setup.zoom)<0.035)
	var previous: float = setup.shift_y
	touch(1,right+Vector2(24,0),false)
	drag(0,left+Vector2(-24,14))
	assert(setup.shift_y < previous,"drag should resume after lifting one finger")
	touch(0,left,false,true)
	assert(setup.photo_touches.is_empty(),"cancel should clear the gesture")
	setup._make_ink()
	assert(setup.pending_ink != null and setup.pending_ink.get_size() == Vector2i(320,320))
	for i in 3:
		await process_frame
	assert(setup.tone_preview.size() == 3)
	var shade: HSlider = setup.touch_sliders[0]
	var box := shade.get_global_rect()
	var target := box.position+Vector2(box.size.x-8,box.size.y*0.5)
	touch(0,target,true)
	touch(0,target,false)
	assert(game.golfer_look.shade > 0.49, "tone slider also needs Android touch")
	setup._save()
	assert(FileAccess.file_exists("user://fairways-face-%s.png" % game.golfer_look.gender))
	assert(not setup.visible and game.g.state == game.Round.AIM and game.g.strokes == 0)
	print("Touch crop passed through Godot viewport: all crop sliders, photo drag, pinch, cancel, tone slider, previews and save.")
	game.free()
	quit()
