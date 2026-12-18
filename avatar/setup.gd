extends CanvasLayer
signal mirror_changed(compact: bool)
const InkImage = preload("res://avatar/ink.gd")
const CropMaterial = preload("res://avatar/crop_preview.gdshader")
const DEFAULT_ZOOM := 1.0
const MIN_ZOOM := 0.72
const MAX_ZOOM := 4.0
const CropGuide = preload("res://art/avatars/example-0.webp")
const InkGuide = preload("res://art/avatars/example-1.webp")
const ResultGuide = preload("res://art/avatars/example-2.webp")
var look
var tray: PanelContainer
var content: VBoxContainer
var photo: Image
var last_crop: Image
var pending_ink: Image
var ink_texture: Texture2D
var crop_preview: TextureRect
var crop_mat: ShaderMaterial
var crop_guides: Control
var source_texture: Texture2D
var touch_sliders: Array[HSlider] = []
var slider_touch := -1
var active_slider: HSlider
var crop_sliders: Array[HSlider] = []
var photo_touches := {}
var mouse_panning := false
var tone_preview: Array[TextureRect] = []
var flash: Label
var state := "look"
var media
var temp_photo_allowed := false
var zoom := DEFAULT_ZOOM
var shift_x := 0.5
var shift_y := 0.5
var initial_golfer := "male"
var initial_shade := 0.0
var initial_preset := "classic"
var initial_custom := false
var mirror_compact := false

func _ready() -> void:
	layer = 10
	var bg := ColorRect.new()
	bg.color = Color("#111411e8")
	bg.position = Vector2.ZERO
	bg.size = Vector2(960,560)
	add_child(bg)
	tray = PanelContainer.new()
	tray.position = Vector2(48,24)
	tray.size = Vector2(864,512)
	tray.add_theme_stylebox_override("panel", _style(Color("#242722"), Color("#bdaa81"), 16, 16))
	add_child(tray)
	content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 9)
	tray.add_child(content)
	if Engine.has_singleton("FairwaysMedia"):
		media = Engine.get_singleton("FairwaysMedia")
		media.connect("selfie_ready", _on_camera_result)
		media.connect("media_error", _error)
	visible = false

func _style(bg: Color, line: Color, radius: int, padding: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = line
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.content_margin_left = padding
	box.content_margin_right = padding
	box.content_margin_top = padding
	box.content_margin_bottom = padding
	return box

func label(words: String, size: int = 17) -> Label:
	var l := Label.new()
	l.text = words
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color("#f4ead2"))
	return l

func button(words: String, f: Callable, parent: Control) -> Button:
	var b := Button.new()
	b.text = words
	b.custom_minimum_size.y = 42
	b.add_theme_font_size_override("font_size", 17)
	b.add_theme_stylebox_override("normal", _style(Color("#31392c"),Color("#b1bc89"),7,9))
	b.add_theme_stylebox_override("hover", _style(Color("#414d38"),Color("#dae0ad"),7,9))
	b.add_theme_stylebox_override("pressed", _style(Color("#4e593e"),Color("#f0e6bf"),7,9))
	b.pressed.connect(f)
	parent.add_child(b)
	return b

func _row(parent: Control = content) -> HBoxContainer:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 10)
	parent.add_child(r)
	return r

func _heading(title: String, explain: String) -> void:
	_reset_gestures()
	touch_sliders.clear()
	crop_sliders.clear()
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()
	content.add_child(label(title, 25))
	content.add_child(label(explain, 15))
	flash = label("", 13)
	flash.custom_minimum_size.y = 20
	content.add_child(flash)

func _error(msg: String) -> void:
	if visible and is_instance_valid(flash):
		flash.text = msg

func open() -> void:
	initial_golfer = look.gender
	initial_shade = look.shade
	initial_preset = look.preset
	initial_custom = look.custom
	visible = true
	show_look()

func _close() -> void:
	look.choose(initial_golfer)
	look.shade = initial_shade
	look.preset = initial_preset
	look.custom = initial_custom and look.face_photo != null
	look.refresh()
	_dismiss()

func _dismiss() -> void:
	_reset_gestures()
	if is_instance_valid(crop_preview):
		crop_preview.texture = null
	source_texture = null
	photo = null
	last_crop = null
	pending_ink = null
	ink_texture = null
	tone_preview.clear()
	temp_photo_allowed = false
	visible = false

func _save() -> void:
	var old = look.face_photo
	var old_custom: bool = look.custom
	if pending_ink != null:
		look.face_photo = ink_texture
		look.custom = true
	if look.save_options(pending_ink):
		look.refresh()
		_dismiss()
	else:
		look.face_photo = old
		look.custom = old_custom
		_error("Could not save the golfer on this device.")

func _select_golfer(which: String) -> void:
	pending_ink = null
	ink_texture = null
	look.choose(which)
	show_look()

func _select_style(style: String) -> void:
	if look.preset == style:
		return
	look.preset = style
	look.refresh()
	if pending_ink != null or (look.custom and look.face_photo != null):
		# The selected skin preset is the starting palette. Any manual selfie
		# brightness and warmth remain offsets rather than replacing that base.
		look.match_face_to_skin(false)
		look.apply_colours()
	show_look()

func _premade() -> void:
	pending_ink = null
	ink_texture = null
	look.custom = false
	_render_previews()

func _forget() -> void:
	var confirm := ConfirmationDialog.new()
	confirm.title = "Remove the saved face?"
	confirm.dialog_text = "This deletes the inked portrait for this golfer from this device."
	add_child(confirm)
	confirm.confirmed.connect(func():
		look.remove_selfie()
		initial_custom = false
		_premade())
	confirm.close_requested.connect(confirm.queue_free)
	confirm.canceled.connect(confirm.queue_free)
	confirm.confirmed.connect(confirm.queue_free)
	confirm.popup_centered()

func show_look() -> void:
	state = "look"
	_heading("Golfer setup", "Pick a golfer and preview their three reactions. The illustrated face is the default.")
	var choices := _row()
	button(("✓  " if look.gender == "male" else "") + "Male golfer", _select_golfer.bind("male"), choices)
	button(("✓  " if look.gender == "female" else "") + "Female golfer", _select_golfer.bind("female"), choices)
	button(("✓  " if look.preset == "classic" else "") + "Classic portrait", _select_style.bind("classic"), choices)
	button(("✓  " if look.preset == "deep" else "") + "Deep-tone portrait", _select_style.bind("deep"), choices)
	button("Use premade face", _premade, choices)
	_build_previews(108)
	_add_tone()
	var controls := _row()
	button("Take selfie", _take, controls)
	button("Import photo", _import, controls)
	if FileAccess.file_exists(look.face_path(look.gender)):
		button("Delete saved face", _forget, controls)
	button("Cancel", _close, controls)
	button("Save golfer", _save, controls)
	var art_row := _row()
	button("Mirror Pond art: " + ("Compact" if mirror_compact else "Original"), _toggle_art, art_row)
	art_row.add_child(label("Use the same course view to compare detail at gameplay size.",13))

func _toggle_art() -> void:
	mirror_compact = not mirror_compact
	mirror_changed.emit(mirror_compact)
	show_look()

func _build_previews(height: int) -> void:
	tone_preview.clear()
	var previews := _row()
	for name in ["Watching", "Pleased", "Disappointed"]:
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		previews.add_child(col)
		var t := _picture(null, Vector2(224,height))
		col.add_child(t)
		col.add_child(label(name,16))
		tone_preview.append(t)
	_render_previews()

func _render_previews() -> void:
	for i in tone_preview.size():
		if is_instance_valid(tone_preview[i]):
			look.preview(tone_preview[i], [0,1,-1][i], ink_texture)

func _add_tone() -> void:
	var skin := _row()
	var skin_label := label("Golfer skin",16)
	skin_label.custom_minimum_size.x = 91
	skin.add_child(skin_label)
	_slider(skin, "Darker", "Lighter", -0.58, 0.54, look.shade, func(value):
		look.shade = value
		look.apply_colours()
		_render_previews())
	_slider(skin, "Cooler", "Warmer", -1.0, 1.0, look.skin_warmth, func(value):
		look.skin_warmth = value
		look.apply_colours()
		_render_previews())
	if pending_ink != null or (look.custom and look.face_photo != null):
		var face := _row()
		var face_label := label("Selfie",16)
		face_label.custom_minimum_size.x = 91
		face.add_child(face_label)
		_slider(face, "Darker", "Lighter", -0.64, 0.70, look.face_light, func(value):
			look.face_light = value
			look.apply_colours()
			_render_previews())
		_slider(face, "Cooler", "Warmer", -1.0, 1.0, look.face_warmth, func(value):
			look.face_warmth = value
			look.apply_colours()
			_render_previews())
		button("Match selfie to skin", _auto_match, face)

func _auto_match() -> void:
	look.match_face_to_skin()
	look.apply_colours()
	if state == "preview":
		_show_ink_preview()
	else:
		show_look()
	_error("Matched. Fine-tune the selfie and golfer separately.")

func _slider(row: HBoxContainer, left: String, right: String, low: float, high: float, val: float, update: Callable) -> HSlider:
	row.add_child(label(left,14))
	var s := HSlider.new()
	s.min_value = low
	s.max_value = high
	s.step = (high-low)/100.0
	s.value = val
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.custom_minimum_size = Vector2(78,42)
	touch_sliders.append(s)
	s.value_changed.connect(update)
	row.add_child(s)
	row.add_child(label(right,14))
	return s

func _picture(texture: Texture2D, extent: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture = texture
	t.custom_minimum_size = extent
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

func _take() -> void:
	if media != null:
		temp_photo_allowed = true
		media.take_selfie()
	else:
		_error("A camera is not connected. Import a selfie to continue.")

func _import() -> void:
	if media != null:
		temp_photo_allowed = true
		media.pick_selfie()
		return
	var d := FileDialog.new()
	d.access = FileDialog.ACCESS_FILESYSTEM
	d.use_native_dialog = true
	d.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	d.filters = PackedStringArray(["*.jpg,*.jpeg,*.png,*.webp;Photos;image/jpeg,image/png,image/webp"])
	d.file_selected.connect(func(path): load_photo(path); d.queue_free())
	d.canceled.connect(d.queue_free)
	add_child(d)
	d.popup_centered_ratio(0.74)

func _on_camera_result(path: String) -> void:
	if visible and temp_photo_allowed:
		load_photo(path)
	if media != null and media.has_method("discard_selfie"):
		media.discard_selfie(path)
	temp_photo_allowed = false

func load_photo(path: String) -> void:
	# The native bridge bounds image decoding before returning an app-private file.
	var candidate := Image.load_from_file(path)
	if candidate == null or candidate.is_empty():
		_error("This photo could not be read. Try JPG, PNG, or WebP.")
		return
	var side := maxi(candidate.get_height(), candidate.get_width())
	if side > 1400:
		var factor := 1400.0 / side
		candidate.resize(maxi(1,roundi(candidate.get_width()*factor)), maxi(1,roundi(candidate.get_height()*factor)), Image.INTERPOLATE_LANCZOS)
	photo = candidate
	zoom = DEFAULT_ZOOM
	shift_x = 0.50
	shift_y = 0.50
	show_crop()

func show_crop() -> void:
	state = "crop"
	_heading("Frame your selfie", "Fit both eyes, both cheeks and the full chin inside the square. Leave a little room above the brows.")
	var row := _row()
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 255
	row.add_child(left)
	crop_preview = _picture(null,Vector2(226,226))
	crop_preview.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	crop_preview.stretch_mode = TextureRect.STRETCH_SCALE
	crop_preview.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	crop_mat = ShaderMaterial.new()
	crop_mat.shader = CropMaterial
	crop_preview.material = crop_mat
	source_texture = ImageTexture.create_from_image(photo)
	crop_preview.texture = source_texture
	left.add_child(crop_preview)
	crop_guides = Control.new()
	crop_guides.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	crop_guides.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crop_preview.add_child(crop_guides)
	crop_guides.draw.connect(_guides)
	left.add_child(label("Drag to position · Pinch to zoom",14))
	left.add_child(label("Brush hair away from eyes and brows.",12))
	for i in range(3):
		var col := VBoxContainer.new()
		row.add_child(col)
		col.add_child(_picture([CropGuide, ResultGuide, InkGuide][i], Vector2(176,175)))
		col.add_child(label(["Framing example","Example result","Ink treatment"][i],15))
	var tools := _row()
	crop_sliders.append(_slider(tools, "Zoom −", "+", MIN_ZOOM, MAX_ZOOM, zoom, func(value): _zoom_at(value, Vector2(0.5,0.5), Vector2(0.5,0.5))))
	crop_sliders.append(_slider(tools, "Left", "Right", 0.0, 1.0, shift_x, func(value): shift_x = value; _crop_update()))
	crop_sliders.append(_slider(tools, "Up", "Down", 0.0, 1.0, shift_y, func(value): shift_y = value; _crop_update()))
	var actions := _row()
	button("Back", show_look, actions)
	button("Reset crop", _reset_crop, actions)
	button("Preview all three expressions", _make_ink, actions)
	_crop_update()

func _guides() -> void:
	var edge := minf(crop_preview.size.x,crop_preview.size.y)
	var ar := Rect2((crop_preview.size - Vector2(edge,edge))*0.5,Vector2(edge,edge))
	var tint := Color("#dfe99cdc")
	crop_guides.draw_rect(ar.grow(-2),tint,false,1.5)
	for x in [0.34,0.66]:
		crop_guides.draw_circle(ar.position + ar.size * Vector2(x,0.37),4.0,tint,false,1.4,true)
	crop_guides.draw_line(ar.position + ar.size * Vector2(0.30,0.91),ar.position + ar.size * Vector2(0.70,0.91),tint,1.4,true)

func _crop_update() -> void:
	if photo == null or not is_instance_valid(crop_preview):
		return
	var dimensions := Vector2(photo.get_size())
	var r := InkImage.region(dimensions,zoom,Vector2(shift_x,shift_y))
	crop_mat.set_shader_parameter("crop_uv", Vector4(r.position.x / dimensions.x, r.position.y / dimensions.y, r.size.x / dimensions.x, r.size.y / dimensions.y))
	if crop_sliders.size() == 3:
		crop_sliders[0].set_value_no_signal(zoom)
		crop_sliders[1].set_value_no_signal(shift_x)
		crop_sliders[2].set_value_no_signal(shift_y)
	crop_guides.queue_redraw()

func _reset_gestures() -> void:
	active_slider = null
	slider_touch = -1
	photo_touches.clear()
	mouse_panning = false

func _reset_crop() -> void:
	zoom = DEFAULT_ZOOM
	shift_x = 0.50
	shift_y = 0.50
	_crop_update()

func _zoom_at(next_zoom: float, old_anchor: Vector2, new_anchor: Vector2) -> void:
	var dimensions := Vector2(photo.get_size())
	var before := InkImage.region(dimensions,zoom,Vector2(shift_x,shift_y))
	var anchor := before.position + before.size * old_anchor
	zoom = clampf(next_zoom, MIN_ZOOM, MAX_ZOOM)
	var square := InkImage.side(dimensions,zoom)
	var crop_center := anchor + (Vector2(0.5,0.5) - new_anchor) * square
	var normalized := InkImage.alignment(dimensions,square,crop_center)
	shift_x = normalized.x
	shift_y = normalized.y
	_crop_update()

func _pan_photo(delta: Vector2) -> void:
	var extent := crop_preview.get_global_rect().size
	_zoom_at(zoom, Vector2(0.5,0.5), Vector2(0.5,0.5) + delta / extent)

func _can_crop() -> bool:
	return state == "crop" and photo != null and is_instance_valid(crop_preview)

func _adjust_slider(s: HSlider, touch_position: Vector2) -> void:
	var bounds := s.get_global_rect()
	var thumb := 7.0
	var fraction := clampf((touch_position.x - bounds.position.x - thumb) / maxf(1.0,bounds.size.x - thumb * 2.0),0.0,1.0)
	s.value = lerpf(s.min_value,s.max_value,fraction)

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		if not event.pressed or event.canceled:
			if event.index == slider_touch:
				_reset_gestures()
				get_viewport().set_input_as_handled()
			elif photo_touches.erase(event.index):
				get_viewport().set_input_as_handled()
			return
		if slider_touch == -1 and photo_touches.is_empty():
			for slider in touch_sliders:
				if is_instance_valid(slider) and slider.get_global_rect().has_point(event.position):
					active_slider = slider
					slider_touch = event.index
					slider.grab_focus()
					_adjust_slider(slider,event.position)
					get_viewport().set_input_as_handled()
					return
		if slider_touch == -1 and photo_touches.size() < 2 and _can_crop() and crop_preview.get_global_rect().has_point(event.position):
			photo_touches[event.index] = event.position
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		if event.index == slider_touch and is_instance_valid(active_slider):
			_adjust_slider(active_slider,event.position)
			get_viewport().set_input_as_handled()
		elif _can_crop() and photo_touches.has(event.index):
			var previous: Vector2 = photo_touches[event.index]
			photo_touches[event.index] = event.position
			if photo_touches.size() == 1:
				_pan_photo(event.position - previous)
			else:
				var keys: Array = photo_touches.keys()
				var other: Vector2 = photo_touches[keys[1] if keys[0] == event.index else keys[0]]
				var bounds := crop_preview.get_global_rect()
				var before_center := ((previous + other) * 0.5 - bounds.position) / bounds.size
				var after_center: Vector2 = ((event.position + other) * 0.5 - bounds.position) / bounds.size
				var ratio: float = maxf(12.0,event.position.distance_to(other)) / maxf(12.0,previous.distance_to(other))
				_zoom_at(zoom * ratio,before_center,after_center)
			get_viewport().set_input_as_handled()
	elif _can_crop() and event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION:
		var bounds := crop_preview.get_global_rect()
		if event.button_index == MOUSE_BUTTON_LEFT and (mouse_panning or bounds.has_point(event.position)):
			mouse_panning = event.pressed and bounds.has_point(event.position)
			get_viewport().set_input_as_handled()
		elif event.pressed and bounds.has_point(event.position) and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var anchor: Vector2 = (event.position - bounds.position) / bounds.size
			_zoom_at(zoom * (1.12 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.12),anchor,anchor)
			get_viewport().set_input_as_handled()
	elif _can_crop() and event is InputEventMouseMotion and mouse_panning and event.device != InputEvent.DEVICE_ID_EMULATION:
		_pan_photo(event.relative)
		get_viewport().set_input_as_handled()

func _make_ink() -> void:
	if photo == null:
		return
	last_crop = InkImage.crop(photo,zoom,shift_x,shift_y)
	pending_ink = InkImage.render(last_crop)
	ink_texture = ImageTexture.create_from_image(pending_ink)
	look.face_pivot = look.sample_skin(pending_ink,false)
	look.match_face_to_skin()
	_show_ink_preview()

func _show_ink_preview() -> void:
	state = "preview"
	_heading("Preview your inked golfer", "Check your three expressions. Adjust the selfie and golfer’s skin separately.")
	_build_previews(146)
	_add_tone()
	var actions := _row()
	button("Adjust crop", show_crop, actions)
	button("Cancel", _close, actions)
	button("Save golfer", _save, actions)
