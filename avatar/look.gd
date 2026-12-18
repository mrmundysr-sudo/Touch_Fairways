extends Node2D

const BodyMaterial = preload("res://avatar/skin.gdshader")
const FaceMaterial = preload("res://avatar/portrait.gdshader")
const PoseSize := Vector2(200, 260)
const ProfileFile := "user://fairways-golfers.cfg"
const PortraitArea := Rect2(20, 187, 286, 198)
const BodySpot := Vector2(94, 207)
const BodyScale := 0.661
var body := Node2D.new()
var portrait := Sprite2D.new()
var prefs := ConfigFile.new()
var gender := "male"
var preset := "classic"
var shade := 0.0
var skin_warmth := 0.0
var face_light := 0.0
var face_warmth := 0.0
var face_pivot := Vector3(0.48,0.38,0.31)
var face_target := Vector3.ZERO
var base_neck := Vector3(0.68,0.54,0.40)
var neck_cache := {}
var face_photo: Texture2D
var custom := false
var view_mode := 0 # Address/swing, watching, outcome.
var expression := 0
var frame := 0
var tilt := 0.0
var body_image: Texture2D
var mat_body := ShaderMaterial.new()
var mat_face := ShaderMaterial.new()
var portraits := {}
var avatar_clock := 0.0
var outcome_time := 0.0
var big_reaction := false

func _ready() -> void:
	# The parent draws the existing shot background. This child draws only within its inset.
	add_child(body)
	add_child(portrait)
	body.draw.connect(_draw_pose)
	mat_body.shader = BodyMaterial
	mat_face.shader = FaceMaterial
	body.material = mat_body
	portrait.material = mat_face
	portrait.visible = false
	portrait.centered = true
	portrait.position = PortraitArea.get_center()
	prefs.load(ProfileFile)
	choose(str(prefs.get_value("selection", "golfer", "male")))

static func face_path(which: String) -> String:
	return "user://fairways-face-%s.png" % ("female" if which == "female" else "male")

func choose(which: String) -> void:
	gender = "female" if which == "female" else "male"
	preset = "deep" if prefs.get_value(gender, "preset", "classic") == "deep" else "classic"
	shade = clampf(float(prefs.get_value(gender, "shade", 0.0)), -0.58, 0.54)
	skin_warmth = clampf(float(prefs.get_value(gender,"skin_warmth",0.0)),-1.0,1.0)
	face_light = clampf(float(prefs.get_value(gender,"face_light",0.0)),-0.64,0.70)
	face_warmth = clampf(float(prefs.get_value(gender,"face_warmth",0.0)),-1.0,1.0)
	face_target = prefs.get_value(gender,"face_target",Vector3.ZERO)
	custom = bool(prefs.get_value(gender, "custom", false))
	face_photo = null
	if custom and FileAccess.file_exists(face_path(gender)):
		var image := Image.load_from_file(face_path(gender))
		if image != null and not image.is_empty():
			face_photo = ImageTexture.create_from_image(image)
			face_pivot = sample_skin(image, false)
	custom = custom and face_photo != null
	refresh()

func refresh() -> void:
	body_image = load("res://art/avatars/%s-body.webp" % gender)
	mat_body.set_shader_parameter("skin_mask", load("res://art/avatars/%s-body-skin.webp" % gender))
	portraits = _assets(gender, preset)
	var key := gender + preset
	if not neck_cache.has(key):
		var art: Texture2D = portraits["premade"]
		neck_cache[key] = sample_skin(art.get_image(), true)
	base_neck = neck_cache[key]
	portrait.texture = portraits["premade"]
	portrait.scale = PortraitArea.size / portrait.texture.get_size()
	if custom and face_target == Vector3.ZERO:
		match_face_to_skin()
	apply_colours()
	body.queue_redraw()

func apply_colours() -> void:
	mat_body.set_shader_parameter("shade", maxf(-0.78,shade - (0.26 if preset == "deep" else 0.0)))
	mat_body.set_shader_parameter("warmth",skin_warmth)
	_update_face(mat_face, portraits, face_photo if custom else null, expression)

func match_face_to_skin(reset_fine_tuning: bool = true) -> void:
	face_target = _temperature(_tone(base_neck,shade),skin_warmth)
	if reset_fine_tuning:
		face_light = 0.0
		face_warmth = 0.0

static func _tone(c: Vector3, amount: float) -> Vector3:
	return c*(1.0+amount) if amount < 0.0 else c+(Vector3.ONE-c)*amount

static func _temperature(c: Vector3, amount: float) -> Vector3:
	return (c + Vector3(0.16,0.036,-0.145) * amount * (4.0*c*(Vector3.ONE-c))).clamp(Vector3.ZERO,Vector3.ONE)

static func sample_skin(image: Image, neck: bool) -> Vector3:
	# Use diffuse neck, cheeks and forehead. Trim extreme shadows and highlights.
	var samples: Array[Vector3] = []
	var boxes: Array = [Rect2(0.475,0.785,0.090,0.085)] if neck else [
		Rect2(0.22,0.47,0.20,0.17),Rect2(0.60,0.47,0.18,0.17),Rect2(0.36,0.21,0.29,0.12)]
	for box: Rect2 in boxes:
		for y in 8:
			for x in 8:
				var uv := box.position + box.size * Vector2((x+0.5)/8.0,(y+0.5)/8.0)
				var pixel := image.get_pixel(clampi(int(uv.x*image.get_width()),0,image.get_width()-1),clampi(int(uv.y*image.get_height()),0,image.get_height()-1))
				samples.append(Vector3(pixel.r,pixel.g,pixel.b))
	var lum := Vector3(0.27,0.62,0.11)
	samples.sort_custom(func(a: Vector3,b: Vector3): return a.dot(lum)<b.dot(lum))
	var c := Vector3.ZERO
	@warning_ignore("integer_division")
	var first := samples.size()/4
	var last := samples.size()-first
	for i in range(first,last):
		c += samples[i]
	return (c / float(last-first)).clamp(Vector3.ONE*0.045,Vector3.ONE*0.95)

static func _assets(which: String, style: String) -> Dictionary:
	var data := {}
	var path := "res://art/avatars/%s-%s-" % [which,style]
	for k in ["premade","overlay","opening","skin"]:
		data[k] = load(path + k + ".webp")
	var bounds := Vector4(399,145,319,371) if which == "female" else Vector4(386,136,334,397)
	if style == "deep":
		bounds = Vector4(405,145,320,371) if which == "female" else Vector4(389,133,330,398)
	data["bounds"] = bounds / Vector4(1084,724,1084,724)
	return data

func save_options(image: Image = null) -> bool:
	if image != null and image.save_png(face_path(gender)) != OK:
		return false
	prefs.set_value("selection", "golfer", gender)
	prefs.set_value(gender, "shade", shade)
	prefs.set_value(gender,"skin_warmth",skin_warmth)
	prefs.set_value(gender,"face_light",face_light)
	prefs.set_value(gender,"face_warmth",face_warmth)
	prefs.set_value(gender,"face_target",face_target)
	prefs.set_value(gender, "preset", preset)
	prefs.set_value(gender, "custom", custom)
	return prefs.save(ProfileFile) == OK

func remove_selfie() -> void:
	face_target = Vector3.ZERO
	face_light = 0.0
	face_warmth = 0.0
	var path := face_path(gender)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	custom = false
	face_photo = null
	save_options()
	refresh()

func _update_face(mat: ShaderMaterial, assets: Dictionary, photo: Texture2D, reaction_index: int) -> void:
	mat.set_shader_parameter("skin_mask", assets["skin"])
	mat.set_shader_parameter("overlay", assets["overlay"])
	mat.set_shader_parameter("opening", assets["opening"])
	mat.set_shader_parameter("face_bounds", assets["bounds"])
	mat.set_shader_parameter("selfie", photo if photo != null else assets["premade"])
	mat.set_shader_parameter("custom", photo != null)
	mat.set_shader_parameter("shade", shade)
	mat.set_shader_parameter("warmth", skin_warmth)
	mat.set_shader_parameter("face_light",face_light)
	mat.set_shader_parameter("face_warmth",face_warmth)
	mat.set_shader_parameter("face_pivot",face_pivot)
	mat.set_shader_parameter("face_target",face_target if face_target != Vector3.ZERO else _temperature(_tone(base_neck,shade),skin_warmth))
	mat.set_shader_parameter("reaction", float(reaction_index))

func preview(target: TextureRect, level: int, pending: Texture2D = null) -> void:
	target.texture = portraits["premade"]
	var material_for_preview := target.material as ShaderMaterial
	if material_for_preview == null:
		material_for_preview = ShaderMaterial.new()
		material_for_preview.shader = FaceMaterial
		target.material = material_for_preview
	_update_face(material_for_preview, portraits, pending if pending != null else face_photo if custom else null, level)

func reset_view() -> void:
	view_mode = 0
	expression = 0
	outcome_time = 0.0
	big_reaction = false
	portrait.visible = false
	body.visible = true

func watch() -> void:
	view_mode = 1
	avatar_clock = 0.0
	expression = 0
	mat_face.set_shader_parameter("reaction", 0.0)
	body.visible = false
	portrait.visible = true

func react(outcome: StringName) -> void:
	if view_mode != 1:
		return
	if outcome in [&"ace", &"eagle", &"chip_in", &"holed", &"close", &"green"]:
		expression = 1
	elif outcome in [&"water", &"out_of_bounds", &"bunker", &"pickup"]:
		expression = -1
	else:
		expression = 0
	view_mode = 2
	big_reaction = outcome in [&"ace", &"eagle", &"chip_in"]
	outcome_time = 1.08 if big_reaction else 0.85
	mat_face.set_shader_parameter("reaction", float(expression))

func step(dt: float) -> void:
	if view_mode == 0:
		return
	avatar_clock += dt
	# Keep the photo framed; expression movement is restricted to the opening.
	portrait.position = PortraitArea.get_center()
	portrait.scale = (PortraitArea.size / portrait.texture.get_size()) * 1.024
	portrait.rotation = 0.005 * sin(avatar_clock * 3.3) + expression * 0.004 * sin(minf(avatar_clock, 1.4) * 4.0)
	if view_mode in [2,3]:
		outcome_time -= dt
		if outcome_time <= 0.0:
			if view_mode == 2 and big_reaction:
				view_mode = 3
				outcome_time = 0.70
				portrait.visible = false
				body.visible = true
				pose(5, 0.0)
			else:
				reset_view()

func pose(which: int, rotation: float) -> void:
	if (view_mode != 3 or which == 5) and (frame != which or not is_equal_approx(tilt, rotation)):
		frame = which
		tilt = rotation
		body.queue_redraw()

func _draw_pose() -> void:
	if body_image == null:
		return
	var source := Rect2(Vector2(frame % 4, floori(frame / 4.0)) * PoseSize, PoseSize)
	# Rotate the backswing around the soles, never around the texture corner.
	var anchor := Vector2(65, 239) * BodyScale
	body.draw_set_transform(BodySpot + anchor, tilt)
	body.draw_texture_rect_region(body_image, Rect2(-anchor, PoseSize * BodyScale), source)
	body.draw_set_transform(Vector2.ZERO)
