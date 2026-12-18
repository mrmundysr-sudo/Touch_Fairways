extends CanvasLayer
signal mirror_changed(compact: bool)
const InkImage = preload("res://avatar/ink.gd")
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
var tone_preview: Array[TextureRect] = []
var flash: Label
var state := "look"
var media
var temp_photo_allowed := false
var zoom := 1.25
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
	look.preset = style
	look.refresh()
	_render_previews()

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
	button("Classic portrait", _select_style.bind("classic"), choices)
	button("Deep-tone portrait", _select_style.bind("deep"), choices)
	button("Use premade face", _premade, choices)
	_build_previews(143)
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
	var row := _row()
	row.add_child(label("Skin tone",16))
	_slider(row, "Deeper", "Lighter", -0.42, 0.38, look.shade, func(value):
		look.shade = value
		look.refresh()
		_render_previews())

func _slider(row: HBoxContainer, left: String, right: String, low: float, high: float, val: float, update: Callable) -> void:
	row.add_child(label(left,14))
	var s := HSlider.new()
	s.min_value = low
	s.max_value = high
	s.step = (high-low)/100.0
	s.value = val
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.custom_minimum_size = Vector2(78,30)
	s.value_changed.connect(update)
	row.add_child(s)
	row.add_child(label(right,14))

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
	zoom = 1.25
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
	left.add_child(crop_preview)
	crop_preview.draw.connect(_guides)
	left.add_child(label("Brush hair away from eyes and brows.",13))
	for i in range(3):
		var col := VBoxContainer.new()
		row.add_child(col)
		col.add_child(_picture([CropGuide, ResultGuide, InkGuide][i], Vector2(176,175)))
		col.add_child(label(["Framing example","Example result","Ink treatment"][i],15))
	var tools := _row()
	_slider(tools, "Zoom", "+", 1.0, 4.0, zoom, func(value): zoom = value; _crop_update())
	_slider(tools, "Left", "Right", 0.0, 1.0, shift_x, func(value): shift_x = value; _crop_update())
	_slider(tools, "Up", "Down", 0.0, 1.0, shift_y, func(value): shift_y = value; _crop_update())
	var actions := _row()
	button("Back", show_look, actions)
	button("Preview all three expressions", _make_ink, actions)
	_crop_update()

func _guides() -> void:
	var edge := minf(crop_preview.size.x,crop_preview.size.y)
	var ar := Rect2((crop_preview.size - Vector2(edge,edge))*0.5,Vector2(edge,edge))
	var tint := Color("#dfe99cdc")
	crop_preview.draw_rect(ar.grow(-2),tint,false,1.5)
	for x in [0.34,0.66]:
		crop_preview.draw_circle(ar.position + ar.size * Vector2(x,0.37),4.0,tint,false,1.4,true)
	crop_preview.draw_line(ar.position + ar.size * Vector2(0.30,0.91),ar.position + ar.size * Vector2(0.70,0.91),tint,1.4,true)

func _crop_update() -> void:
	if photo == null:
		return
	last_crop = InkImage.crop(photo,zoom,shift_x,shift_y)
	crop_preview.texture = ImageTexture.create_from_image(last_crop)
	crop_preview.queue_redraw()

func _make_ink() -> void:
	if last_crop == null:
		return
	look.shade = InkImage.suggested_tone(last_crop)
	look.refresh()
	pending_ink = InkImage.render(last_crop)
	ink_texture = ImageTexture.create_from_image(pending_ink)
	state = "preview"
	_heading("Preview your inked golfer", "Check the same face in all three expressions. Adjust the suggested skin tone if needed.")
	_build_previews(180)
	_add_tone()
	var actions := _row()
	button("Adjust crop", show_crop, actions)
	button("Cancel", _close, actions)
	button("Save golfer", _save, actions)
