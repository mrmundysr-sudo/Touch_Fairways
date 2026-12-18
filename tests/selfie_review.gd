extends SceneTree
const Game = preload("res://main.tscn")
const Look = preload("res://avatar/look.gd")
const Example = preload("res://art/avatars/example-0.webp")

func _initialize() -> void:
	verify.call_deferred()

func touch(position: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = 4
	event.position = position
	event.pressed = pressed
	root.push_input(event,true)

func tap(position: Vector2) -> void:
	touch(position,true)
	touch(position,false)

func settle() -> void:
	await process_frame
	await process_frame

func verify() -> void:
	var game := Game.instantiate()
	root.add_child(game)
	var s = game.golfer_setup
	var look = game.golfer_look
	for slot: int in [0,1,-1]:
		# Use the public setup flow to stage three separate captures.
		if slot == 0:
			s.open()
		else:
			s._set_slot(slot)
		s.photo = Example.get_image()
		s.shift_x = 0.5 + slot * 0.1
		s._make_ink()
	await settle()
	assert(s.slot == -1)
	var checks := {0: Vector2(0.36,0.0),1: Vector2(-0.33,0.0),-1: Vector2(0.13,0.0)}
	for i in [0,1,2]:
		var slot: int = [0,1,-1][i]
		var center: Vector2 = s.tone_preview[i].get_global_rect().get_center()
		tap(center)
		await settle()
		assert(s.slot == slot and s.state == "preview" and s.edits.size() == 3)
		var slider: HSlider = s.touch_sliders[2]
		var area := slider.get_global_rect()
		var fraction: float = (checks[slot].x - slider.min_value) / (slider.max_value - slider.min_value)
		tap(Vector2(area.position.x + 7.0 + (area.size.x - 14.0)*fraction,area.get_center().y))
		assert(absf(look.settings_for(slot).x-checks[slot].x)<0.02)
	assert(look.settings_for(0).x > 0.3 and look.settings_for(1).x < -0.3)
	var crop: Button
	var keep: Button
	for b: Button in s.review_buttons:
		if b.text == "Adjust crop":
			crop = b
		elif b.text == "✓  Keep all":
			keep = b
	assert(crop != null and keep != null)
	assert(s.tray.get_global_rect().end.x <= 960 and s.tray.get_global_rect().end.y <= 560)
	var review_image := root.get_texture().get_image()
	if review_image != null:
		assert(review_image.save_png("user://portrait-review.png") == OK)
	tap(crop.get_global_rect().get_center())
	await settle()
	assert(s.state == "crop" and s.slot == -1 and is_equal_approx(s.shift_x,0.4))
	s._show_ink_preview()
	await settle()
	assert(not FileAccess.file_exists(look.portrait_path(0)))
	for b: Button in s.review_buttons:
		if b.text == "✓  Keep all":
			tap(b.get_global_rect().get_center())
			break
	assert(not s.visible)
	game.free()
	game = Game.instantiate()
	root.add_child(game)
	look = game.golfer_look
	for slot: int in [0,1,-1]:
		assert(look.slot_texture(slot) != null)
		assert(absf(look.settings_for(slot).x-checks[slot].x)<0.02)
	print("Portrait taps, independent touch sliders, crop selection and one-tap save/reopen passed.")
	quit()
