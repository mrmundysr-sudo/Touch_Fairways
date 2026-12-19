extends Node2D

const BodyMaterial = preload("res://avatar/skin.gdshader")
const FaceMaterial = preload("res://avatar/portrait.gdshader")
const PoseSize := Vector2(200, 260)
const ProfileFile := "user://fairways-golfers.cfg"
const PortraitArea := Rect2(20, 187, 286, 198)
const BodySpot := Vector2(94, 207)
const BodyScale := 0.661
var body := Node2D.new()
var club_layer := Node2D.new()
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
const FACE_GRADE_VERSION := 2
var base_neck := Vector3(0.68,0.54,0.40)
var neck_cache := {}
var face_photo: Texture2D
var reaction_faces := {}
var fallback_lift := 0.0
var custom := false
var view_mode := 0 # Address/swing, watching, outcome.
var expression := 0
var frame := 0
var tilt := 0.0
var body_image: Texture2D
var club_image: Texture2D
var mat_body := ShaderMaterial.new()
var mat_face := ShaderMaterial.new()
var portraits := {}
var avatar_clock := 0.0
var outcome_time := 0.0
var big_reaction := false

func _ready() -> void:
	# The parent draws the existing shot background. This child draws only within its inset.
	add_child(club_layer)
	add_child(body)
	add_child(portrait)
	body.draw.connect(_draw_pose)
	club_layer.draw.connect(_draw_club)
	mat_body.shader = BodyMaterial
	mat_face.shader = FaceMaterial
	body.material = mat_body
	club_layer.material = mat_body
	portrait.material = mat_face
	portrait.visible = false
	portrait.centered = true
	portrait.position = PortraitArea.get_center()
	prefs.load(ProfileFile)
	choose(str(prefs.get_value("selection", "golfer", "male")))

static func face_path(which: String) -> String:
	return "user://fairways-face-%s.png" % ("female" if which == "female" else "male")

static func slot_name(slot: int) -> String:
	return "pleased" if slot == 1 else "disappointed" if slot == -1 else "watching"

func portrait_path(slot: int) -> String:
	return face_path(gender) if slot == 0 else "user://fairways-face-%s-%s.png" % [gender,slot_name(slot)]

func frame_path(slot: int) -> String:
	return "user://fairways-frame-%s-%s.jpg" % [gender,slot_name(slot)]

func fit_for(slot: int) -> Vector3:
	return prefs.get_value(gender,slot_name(slot)+"_fit",Vector3(1.0,0.5,0.5))

func slot_texture(slot: int) -> Texture2D:
	return face_photo if slot == 0 else reaction_faces.get(slot,{}).get("photo") as Texture2D

func settings_for(slot: int) -> Vector2:
	if slot == 0:
		return Vector2(face_light,face_warmth)
	var data: Dictionary = reaction_faces.get(slot,{})
	return Vector2(data.get("light",0.0),data.get("warmth",0.0))

func tune_slot(slot: int, values: Vector2) -> void:
	if slot == 0:
		face_light = values.x
		face_warmth = values.y
	elif reaction_faces.has(slot):
		reaction_faces[slot]["light"] = values.x
		reaction_faces[slot]["warmth"] = values.y

func assign_slot(slot: int, image: Image) -> void:
	var texture := ImageTexture.create_from_image(image)
	var pivot := sample_skin(image,false)
	if slot == 0:
		face_photo = texture
		face_pivot = pivot
		custom = true
	else:
		reaction_faces[slot] = {"photo":texture,"pivot":pivot,"light":0.0,"warmth":0.0}

func clear_slot(slot: int) -> void:
	if slot == 0:
		face_photo = null
		custom = false
	else:
		reaction_faces.erase(slot)

func _photo_for_expression(level: int) -> Texture2D:
	if not custom or face_photo == null:
		return null
	var photo := slot_texture(level)
	return photo if photo != null else face_photo

func _fallback_expression(level: int) -> float:
	return float(level) if level != 0 and custom and face_photo != null and slot_texture(level) == null else 0.0

func choose(which: String) -> void:
	gender = "female" if which == "female" else "male"
	preset = "deep" if prefs.get_value(gender, "preset", "classic") == "deep" else "classic"
	shade = clampf(float(prefs.get_value(gender, "shade", 0.0)), -0.58, 0.54)
	skin_warmth = clampf(float(prefs.get_value(gender,"skin_warmth",0.0)),-1.0,1.0)
	face_light = clampf(float(prefs.get_value(gender,"face_light",0.0)),-0.64,0.70)
	face_warmth = clampf(float(prefs.get_value(gender,"face_warmth",0.0)),-1.0,1.0)
	face_target = prefs.get_value(gender,"face_target",Vector3.ZERO) if int(prefs.get_value(gender,"face_grade_version",0)) >= FACE_GRADE_VERSION else Vector3.ZERO
	custom = bool(prefs.get_value(gender, "custom", false))
	face_photo = null
	if FileAccess.file_exists(face_path(gender)):
		var image := Image.load_from_file(face_path(gender))
		if image != null and not image.is_empty():
			face_photo = ImageTexture.create_from_image(image)
			face_pivot = sample_skin(image, false)
	reaction_faces.clear()
	for slot in [1,-1]:
		var path := portrait_path(slot)
		if not FileAccess.file_exists(path):
			continue
		var image := Image.load_from_file(path)
		if image == null or image.is_empty():
			continue
		assign_slot(slot,image)
		var key := slot_name(slot)
		tune_slot(slot,Vector2(clampf(float(prefs.get_value(gender,key+"_light",0.0)),-0.64,0.70),
			clampf(float(prefs.get_value(gender,key+"_warmth",0.0)),-1.0,1.0)))
	custom = custom and face_photo != null
	refresh()

func refresh() -> void:
	body_image = load("res://art/avatars/%s-golfer.webp" % gender)
	club_image = load("res://art/avatars/%s-club.webp" % gender)
	mat_body.set_shader_parameter("skin_mask", load("res://art/avatars/%s-body-skin.webp" % gender))
	portraits = _assets(gender, preset)
	var key := gender + preset
	if not neck_cache.has(key):
		var art: Texture2D = portraits["premade"]
		var opening_texture: Texture2D = portraits["opening"]
		neck_cache[key] = sample_reference(art.get_image(), opening_texture.get_image(), portraits["bounds"])
	base_neck = neck_cache[key]
	portrait.texture = portraits["premade"]
	portrait.scale = PortraitArea.size / portrait.texture.get_size()
	if custom and face_target == Vector3.ZERO:
		# Upgrade the match in memory without overwriting or resetting manual offsets.
		match_face_to_skin(false)
	apply_colours()
	body.queue_redraw()
	club_layer.queue_redraw()

func apply_colours() -> void:
	mat_body.set_shader_parameter("shade", maxf(-0.78,shade - (0.26 if preset == "deep" else 0.0)))
	mat_body.set_shader_parameter("warmth",skin_warmth)
	_update_face(mat_face, portraits, _photo_for_expression(expression), expression)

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

static func sample_reference(art: Image, opening: Image, bounds: Vector4) -> Vector3:
	var neck := sample_skin(art, true)
	var ears := Vector3.ZERO
	var count := 0
	var lum := Vector3(0.27,0.62,0.11)
	for side in [-1,1]:
		var x_edge := bounds.x if side < 0 else bounds.x+bounds.z
		for row in 14:
			for col in 12:
				var uv := Vector2(x_edge + side*(0.002 + col*0.0024), bounds.y+bounds.w*(0.32+row*0.014))
				var at := Vector2i(uv*Vector2(art.get_size())).clamp(Vector2i.ZERO,art.get_size()-Vector2i.ONE)
				if opening.get_pixel(at.x,at.y).r > 0.15:
					continue
				var c := art.get_pixel(at.x,at.y)
				var rgb := Vector3(c.r,c.g,c.b)
				# Exclude hair, deep edge shadows and the pale ink-drawn backdrop.
				var warm := rgb.x-rgb.z
				var light_delta := rgb.dot(lum)-neck.dot(lum)
				if warm < (neck.x-neck.z)*0.65 or light_delta < -0.15 or light_delta > 0.12:
					continue
				ears += rgb
				count += 1
	return neck.lerp(ears/float(count),0.23) if count >= 8 else neck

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
	prefs.set_value(gender,"face_grade_version",FACE_GRADE_VERSION)
	prefs.set_value(gender, "preset", preset)
	prefs.set_value(gender, "custom", custom)
	for slot in [1,-1]:
		var adjustment := settings_for(slot)
		prefs.set_value(gender,slot_name(slot)+"_light",adjustment.x)
		prefs.set_value(gender,slot_name(slot)+"_warmth",adjustment.y)
	return prefs.save(ProfileFile) == OK

func write_slots(edits: Dictionary) -> bool:
	# Stage complete files before replacing any usable crop. Godot's user path
	# is app-private on Android, and the app disallows Android cloud backup.
	var staged := {}
	for slot: int in edits:
		var edit: Dictionary = edits[slot]
		if edit.is_empty():
			continue
		var ink: Image = edit["ink"]
		var source: Image = edit["source"]
		var photo_path := portrait_path(slot)
		var raw_path := frame_path(slot)
		if ink.save_png(photo_path+".stage") != OK or source.save_jpg(raw_path+".stage",0.92) != OK:
			DirAccess.remove_absolute(photo_path+".stage")
			DirAccess.remove_absolute(raw_path+".stage")
			for path: String in staged:
				DirAccess.remove_absolute(path+".stage")
			return false
		staged[photo_path] = true
		staged[raw_path] = true
	for path: String in staged:
		if DirAccess.rename_absolute(path+".stage",path) != OK:
			return false
	for slot: int in edits:
		var key := slot_name(slot)+"_fit"
		if edits[slot].is_empty():
			for path in [portrait_path(slot),frame_path(slot)]:
				if FileAccess.file_exists(path) and DirAccess.remove_absolute(path) != OK:
					return false
			if prefs.has_section_key(gender,key):
				prefs.erase_section_key(gender,key)
		else:
			prefs.set_value(gender,key,edits[slot]["fit"])
	return save_options()


func _update_face(mat: ShaderMaterial, assets: Dictionary, photo: Texture2D, reaction_index: int) -> void:
	mat.set_shader_parameter("skin_mask", assets["skin"])
	mat.set_shader_parameter("overlay", assets["overlay"])
	mat.set_shader_parameter("opening", assets["opening"])
	mat.set_shader_parameter("face_bounds", assets["bounds"])
	mat.set_shader_parameter("selfie", photo if photo != null else assets["premade"])
	mat.set_shader_parameter("custom", photo != null)
	mat.set_shader_parameter("shade", shade)
	mat.set_shader_parameter("warmth", skin_warmth)
	var own_slot := reaction_index if reaction_index != 0 and slot_texture(reaction_index) == photo and photo != null else 0
	var tone := settings_for(own_slot)
	mat.set_shader_parameter("face_light",tone.x)
	mat.set_shader_parameter("face_warmth",tone.y)
	mat.set_shader_parameter("face_pivot",reaction_faces[own_slot]["pivot"] if own_slot != 0 else face_pivot)
	mat.set_shader_parameter("face_target",face_target if face_target != Vector3.ZERO else _temperature(_tone(base_neck,shade),skin_warmth))
	mat.set_shader_parameter("reaction", float(reaction_index) if photo == null else 0.0)
	mat.set_shader_parameter("head_lift", _fallback_expression(reaction_index) * 0.010)

func preview(target: TextureRect, level: int) -> void:
	target.texture = portraits["premade"]
	var material_for_preview := target.material as ShaderMaterial
	if material_for_preview == null:
		material_for_preview = ShaderMaterial.new()
		material_for_preview.shader = FaceMaterial
		target.material = material_for_preview
	_update_face(material_for_preview, portraits, _photo_for_expression(level), level)

func reset_view() -> void:
	view_mode = 0
	expression = 0
	fallback_lift = 0.0
	outcome_time = 0.0
	big_reaction = false
	portrait.visible = false
	body.visible = true
	club_layer.visible = true

func watch() -> void:
	view_mode = 1
	avatar_clock = 0.0
	expression = 0
	fallback_lift = 0.0
	apply_colours()
	body.visible = false
	club_layer.visible = false
	portrait.visible = true

func react(outcome: StringName) -> void:
	if view_mode != 1:
		return
	if outcome in [&"ace", &"eagle", &"birdie", &"chip_in", &"holed", &"close", &"green"]:
		expression = 1
	elif outcome in [&"water", &"out_of_bounds", &"bunker", &"pickup", &"near_miss"]:
		expression = -1
	else:
		expression = 0
	view_mode = 2
	big_reaction = outcome in [&"ace", &"eagle", &"birdie", &"chip_in"]
	outcome_time = 1.08 if big_reaction else 0.85
	fallback_lift = _fallback_expression(expression)
	avatar_clock = 0.0
	apply_colours()
	mat_face.set_shader_parameter("head_lift",0.0)

func step(dt: float) -> void:
	if view_mode == 0:
		return
	avatar_clock += dt
	# Keep the photo framed; expression movement is restricted to the opening.
	portrait.position = PortraitArea.get_center()
	portrait.scale = (PortraitArea.size / portrait.texture.get_size()) * 1.024
	portrait.rotation = 0.005 * sin(avatar_clock * 3.3) if not custom else 0.0
	if view_mode == 2:
		mat_face.set_shader_parameter("head_lift",fallback_lift * 0.010 * smoothstep(0.0,0.19,avatar_clock))
	if view_mode in [2,3]:
		outcome_time -= dt
		if outcome_time <= 0.0:
			if view_mode == 2 and big_reaction:
				view_mode = 3
				outcome_time = 0.70
				portrait.visible = false
				body.visible = true
				club_layer.visible = true
				pose(5, 0.0)
			else:
				reset_view()

func pose(which: int, rotation: float) -> void:
	if (view_mode != 3 or which == 5) and (frame != which or not is_equal_approx(tilt, rotation)):
		frame = which
		tilt = rotation
		body.queue_redraw()
		club_layer.queue_redraw()

func _draw_pose() -> void:
	_draw_atlas(body,body_image)

func _draw_club() -> void:
	_draw_atlas(club_layer,club_image)

func _draw_atlas(layer: Node2D, atlas: Texture2D) -> void:
	if atlas == null:
		return
	var source := Rect2(Vector2(frame % 4, floori(frame / 4.0)) * PoseSize, PoseSize)
	# Rotate the backswing around the soles, never around the texture corner.
	var anchor := Vector2(65, 239) * BodyScale
	layer.draw_set_transform(BodySpot + anchor, tilt)
	layer.draw_texture_rect_region(atlas, Rect2(-anchor, PoseSize * BodyScale), source)
	layer.draw_set_transform(Vector2.ZERO)
