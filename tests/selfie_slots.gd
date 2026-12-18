extends SceneTree
const Game = preload("res://main.tscn")
const R = preload("res://round.gd")
const Look = preload("res://avatar/look.gd")
const Pond = preload("res://mirror_pond.gd")
const Example = preload("res://art/avatars/example-0.webp")

func _initialize() -> void:
	verify.call_deferred()

func new_game() -> Node:
	var game := Game.instantiate()
	root.add_child(game)
	game.set_process(false)
	game.g.muted = true
	return game

func shot(game: Node, good: bool, matching: Texture2D, stored: bool) -> void:
	var r = game.g
	var look = game.golfer_look
	r.begin(0 if good else 1)
	r.apply_conditions(PackedByteArray([0,0,0,0]))
	var destination: Vector2
	if good:
		r.ball=r.cup()+Vector2(0,4)
		r.club=3
		destination=r.cup()
	else:
		r.club=0
		destination=Pond.art_to_world(Vector2(560,700))
	r.set_aim(destination)
	var power: float = r.advice() if good else (destination-r.ball).length()/r.club_range()
	r.launch(power)
	assert(look.view_mode==1 and look.expression==0)
	assert(look.mat_face.get_shader_parameter("selfie")==look.face_photo)
	assert(look.mat_face.get_shader_parameter("reaction")==0.0)
	assert(look.mat_face.get_shader_parameter("head_lift")==0.0)
	for i in 145:
		game._process(1.0/60.0)
		if look.view_mode==2:
			break
	assert(look.view_mode==2 and look.expression==(1 if good else -1),String(r.shot_outcome))
	assert(look.mat_face.get_shader_parameter("selfie")==matching)
	game._process(0.11)
	var lift: float = look.mat_face.get_shader_parameter("head_lift")
	assert(look.mat_face.get_shader_parameter("reaction")==0.0)
	assert(is_zero_approx(lift) if stored else (lift>0.0 if good else lift<0.0))

func stage(game: Node, slot: int, crop: Vector3, filter: Color) -> void:
	var s = game.golfer_setup
	s._set_slot(slot)
	s.photo = Example.get_image()
	s.photo.convert(Image.FORMAT_RGB8)
	for y in s.photo.get_height():
		for x in s.photo.get_width():
			s.photo.set_pixel(x,y,s.photo.get_pixel(x,y)*filter)
	s.zoom=crop.x
	s.shift_x=crop.y
	s.shift_y=crop.z
	s._make_ink()

func verify() -> void:
	# Start with exactly the format shipped before the optional slots existed.
	assert(Example.get_image().save_png(Look.face_path("male"))==OK)
	var prefs:=ConfigFile.new()
	prefs.set_value("selection","golfer","male")
	prefs.set_value("male","custom",true)
	prefs.set_value("male","face_light",0.13)
	assert(prefs.save(Look.ProfileFile)==OK)
	var game:=new_game()
	var look=game.golfer_look
	var s=game.golfer_setup
	assert(look.custom and look.face_photo!=null and look.reaction_faces.is_empty())
	assert(is_equal_approx(look.face_light,0.13))
	var original_hash:=FileAccess.get_sha256(Look.face_path("male"))
	shot(game,true,look.face_photo,false)
	shot(game,false,look.face_photo,false)
	s.open()
	stage(game,1,Vector3(1.23,0.43,0.57),Color(1.0,0.85,0.7))
	var pleased: Texture2D = look.slot_texture(1)
	assert(s.tone_preview[0].material.get_shader_parameter("selfie")==look.face_photo)
	assert(s.tone_preview[1].material.get_shader_parameter("selfie")==pleased)
	assert(s.tone_preview[2].material.get_shader_parameter("selfie")==look.face_photo)
	look.tune_slot(1,Vector2(0.11,-0.19))
	s._save()
	assert(not s.visible and FileAccess.get_sha256(Look.face_path("male"))==original_hash)
	game.free()

	game=new_game()
	look=game.golfer_look
	s=game.golfer_setup
	assert(look.reaction_faces.size()==1 and FileAccess.file_exists(look.frame_path(1)))
	assert(look.settings_for(1).is_equal_approx(Vector2(0.11,-0.19)))
	assert(look.fit_for(1).is_equal_approx(Vector3(1.23,0.43,0.57)))
	shot(game,true,look.slot_texture(1),true)
	shot(game,false,look.face_photo,false)
	var first_pleased:=FileAccess.get_sha256(look.portrait_path(1))
	s.open()
	stage(game,-1,Vector3(1.42,0.65,0.40),Color(0.58,0.75,0.95))
	s._save()
	assert(not s.visible and FileAccess.get_sha256(look.portrait_path(1))==first_pleased)
	game.free()

	game=new_game()
	look=game.golfer_look
	s=game.golfer_setup
	assert(look.reaction_faces.size()==2)
	shot(game,true,look.slot_texture(1),true)
	shot(game,false,look.slot_texture(-1),true)
	assert(FileAccess.get_sha256(look.portrait_path(-1))!=first_pleased)
	var disappointed_hash:=FileAccess.get_sha256(look.portrait_path(-1))
	s.open()
	s._set_slot(1)
	s._adjust_saved_crop()
	assert(s.state=="crop" and is_equal_approx(s.zoom,1.23))
	s.zoom=1.54
	s._make_ink()
	s._save()
	assert(FileAccess.get_sha256(look.portrait_path(1))!=first_pleased)
	assert(FileAccess.get_sha256(look.portrait_path(-1))==disappointed_hash)
	assert(FileAccess.get_sha256(Look.face_path("male"))==original_hash)
	s.open()
	s._set_slot(1)
	look.clear_slot(1)
	s.edits[1]={}
	s._save()
	assert(not FileAccess.file_exists(look.frame_path(1)) and FileAccess.file_exists(look.frame_path(-1)))
	game.free()

	game=new_game()
	assert(game.golfer_look.reaction_faces.size()==1)
	shot(game,true,game.golfer_look.face_photo,false)
	shot(game,false,game.golfer_look.slot_texture(-1),true)
	game.free()
	print("One, two and three selfies: old Watching migrated, exact slot at contact/settlement, fallbacks, independent tone/recrop/remove, and restart passed.")
	quit()
