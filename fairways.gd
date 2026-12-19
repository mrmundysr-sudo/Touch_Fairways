extends Node2D
const Round = preload("res://round.gd")
const GolferLook = preload("res://avatar/look.gd")
const GolferSetup = preload("res://avatar/setup.gd")
const GolferButton := Rect2(236, 186, 72, 28)
const ArcadeScores = preload("res://arcade_scores.gd")
const WeatherInk = preload("res://weather_ink.gd")
const ShotFx = preload("res://shot_fx.gd")
const Heart = preload("res://heartbeat.gd")
const HeartbeatHole := 8 # Gale Bluff only; hole indices start at zero.
const CameraFX = preload("res://camera_fx.gd")
const OnlineUI = preload("res://touchshare/online_ui.gd")
const HemlockFork = preload("res://hemlock_fork.gd")
const HemlockPlate = preload("res://art/hemlock-fork.webp")
const QuarryShelf = preload("res://quarry_shelf.gd")
const QuarryPlate = preload("res://art/quarry-shelf.webp")
const AlderCrossing = preload("res://alder_crossing.gd")
const AlderPlate = preload("res://art/alder-crossing.webp")
const CopperRidge = preload("res://copper_ridge.gd")
const CopperPlate = preload("res://art/copper-ridge.webp")
const PortraitCourseMap := Rect2(402, 0, 481, 560)
const IllustratedHoles := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17]
const PinewaterIsle = preload("res://pinewater_isle.gd")
const PinewaterPlate = preload("res://art/pinewater-isle.webp")
const CedarRun = preload("res://cedar_run.gd")
const CedarPlate = preload("res://art/cedar-run.webp")
const SwitchbackShelf = preload("res://switchback_shelf.gd")
const SwitchbackPlate = preload("res://art/switchback-shelf.webp")
const FinalCarry = preload("res://final_carry.gd")
const FinalCarryPlate = preload("res://art/final-carry.webp")
const CatchBasin = preload("res://catch_basin.gd")
const BasinPlate = preload("res://art/catch-basin.webp")
const NeedleGate = preload("res://needle_gate.gd")
const NeedlePlate = preload("res://art/needle-gate.webp")
const DownlookRidge = preload("res://downlook_ridge.gd")
const DownlookPlate = preload("res://art/downlook-ridge.webp")
const SandstoneDivide = preload("res://sandstone_divide.gd")
const SandstonePlate = preload("res://art/sandstone-divide.webp")
const OpenWater = preload("res://open_water.gd")
const OpenWaterPlate = preload("res://art/open-water.webp")
const Stonebridge = preload("res://stonebridge_crossing.gd")
const StonebridgePlate = preload("res://art/stonebridge-crossing.webp")
const CraterShelf = preload("res://crater_shelf.gd")
const CraterPlate = preload("res://art/crater-shelf.webp")
const LandscapeCourseMap := Rect2(402, 99.625, 481, 360.75)
const GaleBluff = preload("res://gale_bluff.gd")
const GalePlate = preload("res://art/gale-bluff.webp")
const BunkerShot = preload("res://art/bunker-shot-view.png")
const GreenShot = preload("res://art/green-shot-view.png")
const MirrorPond = preload("res://mirror_pond.gd")
const MirrorPlate = preload("res://art/mirror-pond.webp")
const ScoreEagle = preload("res://art/EAGLE.png")
const ScoreBirdie = preload("res://art/BIRDIE.png")
const ScoreOn1 = preload("res://art/ON1.png")
const PineBend = preload("res://pine_bend.gd")
const PinePlate = preload("res://art/pine-bend.webp")
const Screen := Vector2(960, 560)
const ArtScale := Screen / PineBend.ART_SIZE
const CourseArtwork := Rect2(561, 0, 1111, 941)
const ShotArtwork := Rect2(31, 348, 505, 297)
const IllustratedMap := Rect2(CourseArtwork.position * ArtScale, CourseArtwork.size * ArtScale)
const IllustratedShot := Rect2(17, 185, 292, 202)
const IllustratedInk := Color("#191a17")
const IllustratedPaper := Color("#f6e6c3")
const IllustratedEdge := Color("#9b8c70")
const IllustratedClub := Rect2(17, 431, 140, 50)
const IllustratedSwing := Rect2(165, 431, 144, 50)
const IllustratedMeter := Rect2(20, 402, 283, 17)
const AimGuide := Color("#f3b65c")
const AimGrabRadius := 26.0
const AimGrabRadiusGreen := 36.0
const ArcadeEntry := Rect2(518, 438, 192, 48)
const ArcadeBoardButton := Rect2(720, 438, 184, 48)
const ArcadeBoardClose := Rect2(757, 438, 130, 46)
const ArcadeSave := Rect2(763, 391, 124, 46)
const ArcadeExit := Rect2(555, 391, 125, 46)
const ArcadeOrigin := Vector2(566, 229)
const IllustratedSound := Rect2(225, 20, 81, 24)
const InkCourse = preload("res://ink_course.gd")
const MapArt := Rect2(509,106,403,389)
const Ink := Color("#141719")
const Paper := Color("#f2f0e9")
const Mint := Color("#b5d968")
const Light := Color("#b0b5b5")
const Yellow := Color("#bddb6b")
const Pool := Color("#24282a")
const Track := Rect2(498,74,426,456)
const View := Rect2(37,222,433,169)
const SwingButton := Rect2(248,448,222,51)
const ClubButton := Rect2(37,448,195,51)
const SoundButton := Rect2(796,34,128,24)
const Meter := Rect2(37,413,433,18)
const Scale := Vector2(1.60,0.82)
const WorldOrigin := Vector2(711,105)
var g = Round.new()
var golfer_look := GolferLook.new()
var golfer_setup := GolferSetup.new()
var shot_view_lie := ""
var online
var font: Font = ThemeDB.fallback_font
var stage := Node2D.new()
var painted_hole := -1
var course_texture: ImageTexture
var clock := 0.0
var score_graphic: Texture2D
var score_graphic_until := 0.0
var score_graphic_start := 0.0
var footsteps := AudioStreamPlayer.new()
var sfx_pool: Array[AudioStreamPlayer] = []
var sfx_cursor := 0
var storm_audio := AudioStreamPlayer.new()
var ambient_ink := WeatherInk.new()
var shot_fx := ShotFx.new()
var heartbeat := Heart.new()
var camera_fx := CameraFX.new()
var camera_layer := CanvasLayer.new()
var popup_layer := CanvasLayer.new()
var popup_canvas := Node2D.new()
var last_camera_contact := ""
var rim_tick_at := -100.0
var heartbeat_suspended := false
var heartbeat_unfocused := false
var heartbeat_green_chain := false
var sounds := {}
var capture_at := -1.0
var capture_path := ""
var save_paused := false
var aim_pointer := -2
var aim_grab_start := Vector2.ZERO
var aim_grab_offset := Vector2.ZERO
var aim_dragging := false
var green_zoom := 1.0
var green_focus := Vector2.ZERO
var green_zoom_target := 1.0
var green_focus_target := Vector2.ZERO
var green_zoom_mult := 1.0
var _pinch_touches := {}
var _pinch_start_dist := 0.0
var _pinch_start_mult := 1.0
var arcade := ArcadeScores.new()
var arcade_solo := true
var arcade_mode := ""
var arcade_posted := false
var arcade_feedback := ""
var arcade_letters := [0, 0, 0]

func _ready() -> void:
	golfer_setup.look = golfer_look
	add_child(golfer_look)
	add_child(golfer_setup)
	g.contact.connect(golfer_look.watch)
	g.changed.connect(golfer_look.reset_view)
	golfer_setup.feedback_changed.connect(_set_feedback)
	golfer_setup.camera_changed.connect(_set_camera_fx)
	golfer_setup.camera_preview_requested.connect(_preview_camera_fx)
	camera_layer.layer = 11
	add_child(camera_layer)
	camera_layer.add_child(camera_fx)
	camera_fx.shot_view = IllustratedShot.grow(-2.0)
	camera_fx.react_now.connect(golfer_look.react)
	popup_layer.layer = 20
	add_child(popup_layer)
	popup_canvas.z_index = 100
	popup_layer.add_child(popup_canvas)
	popup_canvas.draw.connect(_draw_score_graphic)
	add_child(heartbeat)
	heartbeat.tap_haptic.connect(_haptic)
	stage.z_index = -1
	add_child(stage)
	stage.draw.connect(_scenery)
	add_child(footsteps)
	footsteps.volume_db = -10.0
	sfx_pool.append(footsteps)
	for _i in range(3):
		var p := AudioStreamPlayer.new()
		p.volume_db = -10.0
		add_child(p)
		sfx_pool.append(p)
	add_child(storm_audio)
	storm_audio.volume_db = -21.0
	storm_audio.stream = _tone(52, 1.50, 0.22)
	sounds = {
		"driver": _golf_strike(780.0, 0.11, 0.62, 0.28),
		"iron": _golf_strike(610.0, 0.095, 0.56, 0.20),
		"wedge": _golf_strike(480.0, 0.085, 0.42, 0.32),
		"strike": _golf_strike(680.0, 0.095, 0.58, 0.22),
		"miss": _rich_tone(185.0, 0.13, 0.36, 0.18, 0.24),
		"putt": _putt_tap(),
		"land": _impact(132.0, 0.11, 0.48),
		"bunker": _sand_thud(),
		"water": _water_splash(),
		"tree": _impact(118.0, 0.14, 0.58),
		"stone": _impact(265.0, 0.10, 0.72),
		"cup": CameraFX.cup_rattle(),
		"birdie": _chime([523.25, 659.25, 783.99], 0.42),
		"eagle": _chime([523.25, 659.25, 783.99, 1046.5], 0.58),
		"celebrate": _chime([587.33, 739.99, 880.0, 1174.66], 0.56),
		"lip": _rich_tone(540.0, 0.085, 0.22, 0.32, 0.18),
		"putt_rest": _rich_tone(165.0, 0.10, 0.08, 0.25, 0.0),
		"ui_tick": _rich_tone(640.0, 0.035, 0.04, 0.15, 0.08),
	}
	g.changed.connect(func():
		camera_fx.cancel()
		camera_fx.shot_view = (IllustratedShot if g.hole_index in IllustratedHoles else View).grow(-2.0)
		heartbeat_green_chain = false
		heartbeat.reset()
		green_zoom_mult = 1.0
		_refresh_green_view(true)
		_refresh_shot_view()
		stage.queue_redraw()
		shot_fx.clear())
	g.landscape_effect.connect(func(kind: StringName, at: Vector2): shot_fx.impact(kind, at, clock))
	g.contact.connect(_shot_contact_feedback)
	g.contact.connect(func():
		if online != null: online.notify_contact())
	g.event.connect(func(e):
		var had_heartbeat := heartbeat.active_reason != 0
		var continue_on_landing: bool = e == "land" and heartbeat.after_contact \
			and (heartbeat_green_chain or (heartbeat.active_reason == Heart.GALE and g.surface(g.ball) == "Green"))
		if not continue_on_landing and e in ["land","water","tree","stone","lip","cup","putt_rest"]:
			heartbeat_green_chain = false
			heartbeat.stop()
		if e == "lip":
			rim_tick_at = clock
			_haptic(14, 0.40)
		elif e == "cup":
			_haptic(24, 0.72)
		elif e == "land" and g.surface(g.ball) == "Bunker":
			_play("bunker")
			_haptic(16, 0.35)
		elif e in ["tree", "stone", "water"]:
			_haptic(24, 0.50)
		if e != "putt_rest" or had_heartbeat:
			if e == "cup":
				_play("cup")
				if g.shot_outcome in [&"ace", &"eagle"]:
					_play("eagle")
				elif g.shot_outcome == &"birdie":
					_play("birdie")
				elif g.shot_outcome == &"chip_in":
					_play("celebrate")
			elif not (e == "land" and g.surface(g.ball) == "Bunker"):
				_play(e)
		if e == "cup" and g.state == Round.ROUND_DONE and (online == null or not online.has_match()):
			_save_best())
	var cfg := ConfigFile.new()
	if cfg.load("user://fairways.cfg") == OK:
		g.best = int(cfg.get_value("prefs","best_%d" % Round.HOLES.size(),0))
		g.muted = bool(cfg.get_value("prefs","muted",false))
		heartbeat.enabled = bool(cfg.get_value("prefs","heartbeat_effects",true))
		heartbeat.vibrating = bool(cfg.get_value("prefs","vibration",true))
		camera_fx.enabled = bool(cfg.get_value("prefs","camera_effects",true))
	golfer_setup.camera_on = camera_fx.enabled
	golfer_setup.heartbeat_on = heartbeat.enabled
	golfer_setup.vibration_on = heartbeat.vibrating
	arcade.read()
	# Headless tests start with the historical wind table unless they opt in.
	if DisplayServer.get_name() != "headless" or "--weather-test" in OS.get_cmdline_user_args():
		g.enable_weather(randi())
	g.begin()
	online = OnlineUI.new()
	online.game = self
	add_child(online)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture="):
			capture_path = arg.trim_prefix("--capture=")
			capture_at = 0.9


func _process(dt: float) -> void:
	clock += dt
	if camera_fx.preview_rect.has_area() and not golfer_setup.visible:
		camera_fx.cancel()
	camera_fx.tick(minf(dt,0.05),not g.muted)
	var prior: int = g.state
	g.step(minf(dt,0.05))
	if prior in [Round.FLIGHT, Round.ROLL] and g.state in [Round.AIM, Round.HOLED, Round.ROUND_DONE]:
		# Eligibility is a fact about the first shot, not the audio player's
		# state. Focus changes and online turn handoffs must not erase the lie.
		heartbeat_green_chain = g.state == Round.AIM and g.hole_index == HeartbeatHole \
			and g.strokes == 1 and not g.shot_penalty and g.surface(g.ball) == "Green"
		if heartbeat_green_chain and heartbeat.enabled:
			if heartbeat.active_reason == Heart.GALE and heartbeat.after_contact:
				heartbeat.handoff_to_putt("%d:%d" % [g.hole_index,Heart.RECORD])
			else:
				heartbeat.reset()
		else:
			heartbeat.stop()
		_present_shot_result(g.shot_outcome)
	_tick_heartbeat(minf(dt,0.05))
	golfer_look.step(dt)
	_refresh_green_view(false, minf(dt, 0.05))
	_refresh_shot_view()
	if ambient_ink.tick(self, minf(dt, 0.05)) and not g.muted:
		storm_audio.play()
	if online != null: online.update(dt)
	queue_redraw()
	popup_canvas.queue_redraw()
	if capture_at > 0.0 and clock > capture_at:
		capture_at = -1.0
		_capture()

func _camera_available() -> bool:
	return camera_fx.enabled and not heartbeat_suspended and not heartbeat_unfocused

func _present_shot_result(outcome: StringName) -> void:
	if outcome in [&"ace",&"eagle",&"birdie"]:
		var graphic: Texture2D = ScoreOn1 if outcome == &"ace" else ScoreEagle if outcome == &"eagle" else ScoreBirdie
		score_graphic = graphic
		score_graphic_start = clock
		score_graphic_until = clock + 2.15
		_haptic(34, 0.85)
		popup_canvas.queue_redraw()
	if outcome in [&"ace",&"eagle"]:
		if _camera_available():
			camera_fx.result(&"celebration",outcome,0.27)
		else:
			golfer_look.react(outcome)
		return
	var near: StringName = g.camera_near_miss()
	if near != &"":
		g.message = "LIP-OUT" if near == &"lip" else "JUST SHORT"
		if _camera_available():
			camera_fx.result(&"near_miss",&"near_miss",maxf(0.05,0.10-(clock-rim_tick_at)) if near == &"lip" else 0.065)
		else:
			golfer_look.react(&"near_miss")
		return
	golfer_look.react(outcome)

func _capture() -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(capture_path)
	get_tree().quit()


func _tone(hz: float, duration: float, grit: float) -> AudioStreamWAV:
	return _rich_tone(hz, duration, grit, 0.0, 0.0)

func _rich_tone(hz: float, duration: float, grit: float, body: float = 0.35, click: float = 0.0) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(hz * 17.0 + duration * 1000.0)
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var data := PackedByteArray()
	var count := int(duration * wave.mix_rate)
	data.resize(count * 2)
	for i in count:
		var t := float(i) / wave.mix_rate
		var env := minf(1.0, t * 280.0) * pow(maxf(0.0, 1.0 - t / duration), 1.85)
		var fundamental := sin(TAU * hz * t * (1.0 - 0.18 * t / duration))
		var overtone := sin(TAU * hz * 2.07 * t) * body
		var noise := rng.randf_range(-1.0, 1.0) * grit
		var click_env := exp(-t * 90.0) if click > 0.0 else 0.0
		var sample_value := (0.55 * fundamental + overtone + noise + click * click_env * rng.randf_range(-1.0, 1.0)) * env
		data.encode_s16(i * 2, int(clampf(sample_value, -1.0, 1.0) * 30000.0))
	wave.data = data
	return wave

func _impact(hz: float, duration: float, thump: float = 0.6) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(hz * 31.0)
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var data := PackedByteArray()
	var count := int(duration * wave.mix_rate)
	data.resize(count * 2)
	for i in count:
		var t := float(i) / wave.mix_rate
		var env := smoothstep(0.0, 0.008, t) * pow(maxf(0.0, 1.0 - t / duration), 2.1)
		var body := sin(TAU * hz * t * (1.0 - 0.4 * t)) * thump
		var crack := exp(-t * 55.0) * rng.randf_range(-0.7, 0.7)
		var sample_value := (body + crack) * env
		data.encode_s16(i * 2, int(clampf(sample_value, -1.0, 1.0) * 28000.0))
	wave.data = data
	return wave
func _golf_strike(hz: float, duration: float, thump: float, crisp: float) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(hz * 29.0)
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var count := int(duration * wave.mix_rate)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var t := float(i) / wave.mix_rate
		var env := smoothstep(0.0, 0.003, t) * pow(maxf(0.0, 1.0 - t / duration), 2.3)
		var body := sin(TAU * hz * t * (1.0 - 0.35 * t)) * thump
		var ping := sin(TAU * (hz * 2.42) * t) * crisp * exp(-t * 48.0)
		var snap := rng.randf_range(-0.55, 0.55) * exp(-t * 85.0)
		var val := (body + ping + snap) * env
		data.encode_s16(i * 2, roundi(clampf(val, -1.0, 1.0) * 24500.0))
	wave.data = data
	return wave

func _putt_tap() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 419
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var duration := 0.055
	var count := int(duration * wave.mix_rate)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var t := float(i) / wave.mix_rate
		var env := smoothstep(0.0, 0.002, t) * exp(-t * 72.0)
		var wood := sin(TAU * 340.0 * t) * 0.52 + sin(TAU * 890.0 * t) * 0.24
		var click := rng.randf_range(-0.22, 0.22) * exp(-t * 140.0)
		data.encode_s16(i * 2, roundi(clampf((wood + click) * env, -1.0, 1.0) * 21000.0))
	wave.data = data
	return wave

func _sand_thud() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 701
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var duration := 0.17
	var count := int(duration * wave.mix_rate)
	var data := PackedByteArray()
	data.resize(count * 2)
	var prev := 0.0
	for i in count:
		var t := float(i) / wave.mix_rate
		var env := smoothstep(0.0, 0.012, t) * pow(maxf(0.0, 1.0 - t / duration), 1.9)
		var raw := rng.randf_range(-1.0, 1.0)
		prev = lerpf(prev, raw, 0.28)
		var low := sin(TAU * 92.0 * t) * 0.35 * exp(-t * 28.0)
		data.encode_s16(i * 2, roundi(clampf((prev * 0.75 + low) * env, -1.0, 1.0) * 22000.0))
	wave.data = data
	return wave

func _water_splash() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 907
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var duration := 0.34
	var count := int(duration * wave.mix_rate)
	var data := PackedByteArray()
	data.resize(count * 2)
	var lp := 0.0
	for i in count:
		var t := float(i) / wave.mix_rate
		var env := smoothstep(0.0, 0.014, t) * pow(maxf(0.0, 1.0 - t / duration), 1.6)
		var raw := rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, raw, 0.16 + 0.22 * exp(-t * 9.0))
		var plop := sin(TAU * lerpf(210.0, 420.0, minf(1.0, t * 7.0)) * t) * 0.32 * exp(-t * 18.0)
		data.encode_s16(i * 2, roundi(clampf((lp * 0.78 + plop) * env, -1.0, 1.0) * 22500.0))
	wave.data = data
	return wave

func _chime(notes: Array, duration: float) -> AudioStreamWAV:
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var count := int(duration * wave.mix_rate)
	var data := PackedByteArray()
	data.resize(count * 2)
	var spacing := 0.075
	for i in count:
		var t := float(i) / wave.mix_rate
		var sum := 0.0
		for idx in notes.size():
			var local_t := t - float(idx) * spacing
			if local_t < 0.0:
				continue
			var hz: float = notes[idx]
			var env := smoothstep(0.0, 0.008, local_t) * exp(-local_t * 5.8)
			sum += (sin(TAU * hz * local_t) * 0.65 + sin(TAU * hz * 2.0 * local_t) * 0.18) * env
		var tail := pow(maxf(0.0, 1.0 - t / duration), 0.75)
		data.encode_s16(i * 2, roundi(clampf(sum * 0.42 * tail, -1.0, 1.0) * 24000.0))
	wave.data = data
	return wave

func _play(key: String) -> void:
	if not g.muted and sounds.has(key) and DisplayServer.get_name() != "headless":
		var player: AudioStreamPlayer = sfx_pool[sfx_cursor]
		sfx_cursor = (sfx_cursor + 1) % sfx_pool.size()
		player.stream = sounds[key]
		player.play()

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			_quiet_camera()
			heartbeat_suspended = true
			heartbeat.reset()
		NOTIFICATION_APPLICATION_RESUMED:
			_live_window_active()
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			_quiet_camera()
			heartbeat_unfocused = true
			heartbeat.reset()
		NOTIFICATION_APPLICATION_FOCUS_IN:
			_live_window_active()
		NOTIFICATION_PAUSED:
			_quiet_camera()
			heartbeat.stop()
		NOTIFICATION_EXIT_TREE:
			camera_fx.cancel()
			heartbeat.stop()

func _live_window_active() -> void:
	# Mobile window and application notifications can arrive separately.
	# Foreground resume or an actual screen touch clears both old flags.
	heartbeat_suspended = false
	heartbeat_unfocused = false

func _set_feedback(heartbeat_on: bool, vibration_on: bool) -> void:
	heartbeat.enabled = heartbeat_on
	heartbeat.vibrating = vibration_on
	if not heartbeat_on:
		heartbeat.stop()
	_prefs()

func _preview_camera_fx(bounds: Rect2) -> void:
	if camera_fx.preview(bounds,not g.muted):
		var note := "Flash only: turn Sound on for the shutter." if g.muted else "Test flash and shutter."
		golfer_setup._error(note + ((" Last shot: " + last_camera_contact + ".") if not last_camera_contact.is_empty() else ""))

func _set_camera_fx(enabled: bool) -> void:
	camera_fx.enabled = enabled
	if not enabled:
		_quiet_camera()
	_prefs()

func _quiet_camera() -> void:
	var deferred_reaction := camera_fx.pending_reaction
	camera_fx.cancel()
	if deferred_reaction != &"":
		golfer_look.react(deferred_reaction)

func _haptic(duration_ms: int, strength: float = 0.5) -> void:
	if heartbeat.vibrating and (OS.has_feature("android") or OS.has_feature("ios")):
		var amp := clampf(strength if strength > 0.0 else 0.55, 0.15, 0.95)
		Input.vibrate_handheld(clampi(duration_ms, 8, 75), amp)

func _heartbeat_reason() -> int:
	if g.hole_index != HeartbeatHole:
		return 0
	if heartbeat_green_chain and g.strokes == 1 and g.surface(g.ball) == "Green":
		return Heart.RECORD # The putting intensity follows a first-shot green.
	if g.strokes == 0 and g.ball.distance_to(g.hole()["tee"]) <= 1.5:
		return Heart.GALE
	return 0

func _tick_heartbeat(dt: float) -> void:
	# The relay rejects new shots immediately after contact. The already
	# accepted shot remains ours until it settles; do not cut its effects.
	var waiting_online: bool = online != null and (online.view.visible or \
		(not heartbeat.after_contact and not online.can_shoot()))
	if heartbeat_suspended or heartbeat_unfocused or golfer_setup.visible or waiting_online:
		heartbeat.reset()
		return
	var reason := 0
	if g.state == Round.AIM or _swing_active():
		reason = _heartbeat_reason() if heartbeat.enabled else 0
	elif not heartbeat.after_contact:
		heartbeat.stop()
		return
	var linger: bool = (heartbeat.active_reason == Heart.GALE and (g.state == Round.FLIGHT \
		or (g.state == Round.ROLL and g.surface(g.landing) == "Green"))) \
		or (heartbeat.active_reason == Heart.RECORD and heartbeat_green_chain and g.state in [Round.FLIGHT,Round.ROLL])
	heartbeat.tick(dt,"%d:%d" % [g.hole_index,Heart.RECORD if heartbeat_green_chain else Heart.GALE],reason,_swing_active(),not g.muted,linger)

func _shot_contact_feedback() -> void:
	rim_tick_at = -100.0
	var opportunity: StringName = g.camera_opportunity()
	var camera_ready := _camera_available()
	var flashed := camera_fx.contact(opportunity if camera_ready else &"",not g.muted)
	last_camera_contact = "flash sent" if flashed else ("camera off" if not camera_fx.enabled else \
		("game not in foreground" if not camera_ready else ("outside the cue range" if opportunity == &"" else "flash cooldown")))
	var had_heartbeat := heartbeat.contact()
	match g.shot_contact:
		&"pure":
			var club_sfx := "driver" if g.shot_club == 0 else "iron" if g.shot_club == 1 else "wedge"
			_play(club_sfx)
			if not had_heartbeat:
				_haptic(20, 0.65)
		&"putt":
			_play("putt")
			if not had_heartbeat:
				_haptic(10, 0.25)
		_:
			_play("miss")
			if not had_heartbeat:
				_haptic(24, 0.48)

func _save_best() -> void:
	var total := 0
	for s: int in g.scores:
		total += s
	if g.best == 0 or total < g.best:
		g.best = total
	_prefs()

func _prefs() -> void:
	var cfg := ConfigFile.new()
	cfg.load("user://fairways.cfg")
	cfg.set_value("prefs","best_%d" % Round.HOLES.size(),g.best)
	cfg.set_value("prefs","muted",g.muted)
	cfg.set_value("prefs","heartbeat_effects",heartbeat.enabled)
	cfg.set_value("prefs","vibration",heartbeat.vibrating)
	cfg.set_value("prefs","camera_effects",camera_fx.enabled)
	cfg.save("user://fairways.cfg")

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and not event.canceled \
		and Rect2(Vector2.ZERO,Screen).has_point(event.position):
		_live_window_active()
	if golfer_setup.visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled:
			_pinch_touches[event.index] = event.position
			if _pinch_touches.size() == 2 and _on_green_zoom_active():
				aim_pointer = -2
				aim_dragging = false
				var pts := _pinch_touches.values()
				_pinch_start_dist = maxf(20.0, (pts[0] as Vector2).distance_to(pts[1] as Vector2))
				_pinch_start_mult = green_zoom_mult
			elif event.index == 0:
				_pointer_down(event.position, 0)
		else:
			_pinch_touches.erase(event.index)
			if aim_pointer == event.index:
				aim_pointer = -2
				aim_dragging = false
	elif event is InputEventScreenDrag:
		if _pinch_touches.has(event.index):
			_pinch_touches[event.index] = event.position
		if _pinch_touches.size() == 2 and _on_green_zoom_active() and _pinch_start_dist > 0.0:
			var pts := _pinch_touches.values()
			var d: float = (pts[0] as Vector2).distance_to(pts[1] as Vector2)
			_set_green_zoom_mult(_pinch_start_mult * (d / _pinch_start_dist))
		elif aim_pointer == event.index:
			_drag_aim(event.position)
	elif event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_pointer_down(event.position, -1)
			elif aim_pointer == -1:
				aim_pointer = -2
				aim_dragging = false
		elif event.pressed and _on_green_zoom_active() and map_bounds().has_point(event.position):
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_adjust_green_zoom(0.20)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_adjust_green_zoom(-0.20)
	elif event is InputEventMouseMotion and aim_pointer == -1:
		_drag_aim(event.position)
	elif event is InputEventKey and event.pressed and not event.echo:
		if online != null and online.view.visible: return
		match event.keycode:
			KEY_SPACE, KEY_ENTER: _swing_control()
			KEY_C: g.cycle_club()
			KEY_LEFT: g.rotate_aim(-0.065)
			KEY_RIGHT: g.rotate_aim(0.065)
			KEY_ESCAPE:
				heartbeat.stop()
				g.cancel_swing()

func aim_circle() -> Vector2:
	var bounds := (map_bounds() if g.hole_index in IllustratedHoles else Track).grow(-12)
	var position := world(g.ball + g.aim * g.aim_distance())
	return position.clamp(bounds.position, bounds.end)

func _aim_visible() -> bool:
	return g.state == Round.AIM

func _swing_active() -> bool:
	return g.state in [Round.ARMED, Round.METER, Round.STRIKE_READY]

func _on_green_zoom_active() -> bool:
	return green_zoom > 1.01 and g.state == Round.AIM and g.surface(g.ball) == "Green"

func _zoom_rects() -> Dictionary:
	var map := map_bounds()
	var right_x := map.end.x - 10.0
	var y := map.position.y + 10.0
	return {
		"plus": Rect2(right_x - 30.0, y, 30.0, 28.0),
		"label": Rect2(right_x - 80.0, y, 48.0, 28.0),
		"minus": Rect2(right_x - 112.0, y, 30.0, 28.0),
	}

func _set_green_zoom_mult(mult: float) -> void:
	green_zoom_mult = clampf(mult, 0.72, 2.40)
	_refresh_green_view(false, 0.0)

func _adjust_green_zoom(delta: float) -> void:
	_set_green_zoom_mult(green_zoom_mult + delta)
	_play("ui_tick")
	_haptic(8, 0.20)

func _pointer_down(at: Vector2, pointer: int) -> void:
	if online != null and online.input_blocked(at): return
	if _on_green_zoom_active():
		var zr := _zoom_rects()
		if (zr["plus"] as Rect2).has_point(at):
			_adjust_green_zoom(0.28)
			return
		if (zr["minus"] as Rect2).has_point(at):
			_adjust_green_zoom(-0.28)
			return
		if (zr["label"] as Rect2).has_point(at):
			var next_mult := 1.55 if green_zoom_mult < 1.35 else (2.15 if green_zoom_mult < 1.95 else 1.0)
			_set_green_zoom_mult(next_mult)
			_play("ui_tick")
			_haptic(8, 0.20)
			return
	var grab_r := AimGrabRadiusGreen if green_zoom > 1.01 else AimGrabRadius
	if _aim_visible() and at.distance_to(aim_circle()) <= grab_r:
		aim_pointer = pointer
		aim_grab_start = at
		aim_grab_offset = aim_circle() - at
		aim_dragging = false
		return
	tap(at)

func _drag_aim(at: Vector2) -> void:
	if g.state != Round.AIM:
		aim_pointer = -2
		aim_dragging = false
		return
	var threshold := 1.2 if green_zoom > 1.01 else 3.5
	if not aim_dragging and at.distance_to(aim_grab_start) < threshold:
		return
	aim_dragging = true
	var bounds := (map_bounds() if g.hole_index in IllustratedHoles else Track).grow(-12)
	var target := (at + aim_grab_offset).clamp(bounds.position, bounds.end)
	g.set_aim(screen_to_world(target))

func _swing_control() -> void:
	if g.state == Round.AIM:
		golfer_look.reset_view()
	aim_pointer = -2
	if _swing_active():
		g.cancel_swing()
		# Returning to Aim keeps the same qualifying target, including its beat phase.
		_tick_heartbeat(0.0)
		return
	if online != null and online.intercept_swing(): return
	if g.state == Round.ROUND_DONE:
		arcade_mode = ""
		arcade_posted = false
		arcade_feedback = ""
	if g.state == Round.AIM:
		g.arm_swing()
		_tick_heartbeat(0.0)
	else:
		g.swing_button()

func tap(point: Vector2) -> void:
	if g.state == Round.ROUND_DONE and _arcade_tap(point):
		return
	var illustrated: bool = g.hole_index in IllustratedHoles
	var swing := IllustratedSwing if illustrated else SwingButton
	if _swing_active():
		if swing.grow(2).has_point(point):
			_swing_control()  # AIM returns to drag-to-aim without a stroke.
		elif (map_bounds() if illustrated else Track).has_point(point):
			if online == null or (not online.input_blocked(point) and online.can_shoot()):
				g.swing_button()
		return
	var sound := IllustratedSound if illustrated else SoundButton.grow(5)
	var club := IllustratedClub if illustrated else ClubButton
	if g.state == Round.AIM and golfer_look.view_mode == 0 and GolferButton.has_point(point):
		aim_pointer = -2
		heartbeat.stop()
		_quiet_camera()
		golfer_setup.open()
	elif sound.grow(2).has_point(point):
		g.muted = not g.muted
		if g.muted:
			heartbeat.player.stop()
		_prefs()
	elif swing.grow(2).has_point(point):
		_swing_control()
	elif club.has_point(point):
		g.cycle_club()
		_play("ui_tick")
		_haptic(8, 0.20)

func _refresh_green_view(immediate: bool = true, dt: float = 0.0) -> void:
	var old_zoom := green_zoom
	var old_focus := green_focus
	var moving: bool = g.state in [Round.FLIGHT, Round.ROLL]
	var settled: bool = g.state in [Round.AIM, Round.ARMED, Round.METER, Round.STRIKE_READY]
	var lie: Vector2 = g.shot_start if moving else g.ball
	if (settled or (moving and g.club == 3)) and g.surface(lie) == "Green":
		var map := map_bounds()
		var pin := _base_world(g.cup())
		var player := _base_world(lie)
		var span := (player - pin).abs()
		var base_zoom := clampf(minf(map.size.x / (span.x + 68.0), map.size.y / (span.y + 68.0)), 1.35, 3.4)
		green_zoom_target = clampf(base_zoom * green_zoom_mult, 1.35, 5.2)
		var edge := map.size / (2.0 * green_zoom_target)
		green_focus_target = pin.lerp(player, 0.5).clamp(map.position + edge, map.end - edge)
	else:
		green_zoom_target = 1.0
		green_focus_target = Vector2.ZERO
		green_zoom_mult = 1.0
	if immediate or dt <= 0.0 or (moving and g.club == 3):
		if moving and g.club == 3 and old_zoom > 1.0:
			# Keep camera steady while watching the putt roll.
			pass
		else:
			green_zoom = green_zoom_target
			green_focus = green_focus_target
	else:
		var blend := clampf(dt * 11.0, 0.0, 1.0)
		if green_zoom <= 1.01 and green_zoom_target > 1.01:
			green_focus = green_focus_target
		green_zoom = lerpf(green_zoom, green_zoom_target, blend)
		if green_zoom_target <= 1.01:
			if absf(green_zoom - 1.0) < 0.01:
				green_zoom = 1.0
				green_focus = Vector2.ZERO
		else:
			green_focus = green_focus.lerp(green_focus_target, blend)
	if not is_equal_approx(old_zoom, green_zoom) or not old_focus.is_equal_approx(green_focus):
		stage.queue_redraw()

func _refresh_shot_view() -> void:
	var lie: String = g.surface(g.shot_start if g.state in [Round.FLIGHT, Round.ROLL] else g.ball)
	if shot_view_lie != lie:
		shot_view_lie = lie
		stage.queue_redraw()

func _shot_background() -> Texture2D:
	match shot_view_lie:
		"Bunker": return BunkerShot
		"Green": return GreenShot
	return PinePlate

func world(p: Vector2) -> Vector2:
	var pos := _base_world(p)
	return map_bounds().get_center() + (pos - green_focus) * green_zoom if green_zoom > 1.0 else pos

func screen_to_world(point: Vector2) -> Vector2:
	var pos := green_focus + (point - map_bounds().get_center()) / green_zoom if green_zoom > 1.0 else point
	return _base_screen_to_world(pos)

func _base_world(p: Vector2) -> Vector2:
	if g.hole_index == 0:
		return PineBend.world_to_art(p) * ArtScale
	if g.hole_index == 1:
		return PortraitCourseMap.position + MirrorPond.world_to_art(p) * PortraitCourseMap.size / MirrorPond.SIZE
	if g.hole_index == 2:
		return PortraitCourseMap.position + CopperRidge.world_to_art(p) * PortraitCourseMap.size / CopperRidge.SIZE
	if g.hole_index == 3:
		return PortraitCourseMap.position + AlderCrossing.world_to_art(p) * PortraitCourseMap.size / AlderCrossing.SIZE
	if g.hole_index == 4:
		return PortraitCourseMap.position + QuarryShelf.world_to_art(p) * PortraitCourseMap.size / QuarryShelf.SIZE
	if g.hole_index == 5:
		return PortraitCourseMap.position + HemlockFork.world_to_art(p) * PortraitCourseMap.size / HemlockFork.SIZE
	if g.hole_index == 6:
		return PortraitCourseMap.position + PinewaterIsle.world_to_art(p) * PortraitCourseMap.size / PinewaterIsle.SIZE
	if g.hole_index == 7:
		return PortraitCourseMap.position + CedarRun.world_to_art(p) * PortraitCourseMap.size / CedarRun.SIZE
	if g.hole_index == 8:
		return PortraitCourseMap.position + GaleBluff.world_to_art(p) * PortraitCourseMap.size / GaleBluff.SIZE
	if g.hole_index == 9:
		return LandscapeCourseMap.position + CraterShelf.world_to_art(p) * LandscapeCourseMap.size / CraterShelf.SIZE
	if g.hole_index == 10:
		return LandscapeCourseMap.position + Stonebridge.world_to_art(p) * LandscapeCourseMap.size / Stonebridge.SIZE
	if g.hole_index == 11:
		return LandscapeCourseMap.position + OpenWater.world_to_art(p) * LandscapeCourseMap.size / OpenWater.SIZE
	if g.hole_index == 12:
		return LandscapeCourseMap.position + SandstoneDivide.world_to_art(p) * LandscapeCourseMap.size / SandstoneDivide.SIZE
	if g.hole_index == 13:
		return LandscapeCourseMap.position + DownlookRidge.world_to_art(p) * LandscapeCourseMap.size / DownlookRidge.SIZE
	if g.hole_index == 14:
		return LandscapeCourseMap.position + NeedleGate.world_to_art(p) * LandscapeCourseMap.size / NeedleGate.SIZE
	if g.hole_index == 15:
		return LandscapeCourseMap.position + CatchBasin.world_to_art(p) * LandscapeCourseMap.size / CatchBasin.SIZE
	if g.hole_index == 16:
		return LandscapeCourseMap.position + SwitchbackShelf.world_to_art(p) * LandscapeCourseMap.size / SwitchbackShelf.SIZE
	if g.hole_index == 17:
		return LandscapeCourseMap.position + FinalCarry.world_to_art(p) * LandscapeCourseMap.size / FinalCarry.SIZE
	return WorldOrigin + p * Scale

func _base_screen_to_world(point: Vector2) -> Vector2:
	if g.hole_index == 0:
		return PineBend.art_to_world(point / ArtScale)
	if g.hole_index == 1:
		return MirrorPond.art_to_world((point - PortraitCourseMap.position) * MirrorPond.SIZE / PortraitCourseMap.size)
	if g.hole_index == 2:
		return CopperRidge.art_to_world((point - PortraitCourseMap.position) * CopperRidge.SIZE / PortraitCourseMap.size)
	if g.hole_index == 3:
		return AlderCrossing.art_to_world((point - PortraitCourseMap.position) * AlderCrossing.SIZE / PortraitCourseMap.size)
	if g.hole_index == 4:
		return QuarryShelf.art_to_world((point - PortraitCourseMap.position) * QuarryShelf.SIZE / PortraitCourseMap.size)
	if g.hole_index == 5:
		return HemlockFork.art_to_world((point - PortraitCourseMap.position) * HemlockFork.SIZE / PortraitCourseMap.size)
	if g.hole_index == 6:
		return PinewaterIsle.art_to_world((point - PortraitCourseMap.position) * PinewaterIsle.SIZE / PortraitCourseMap.size)
	if g.hole_index == 7:
		return CedarRun.art_to_world((point - PortraitCourseMap.position) * CedarRun.SIZE / PortraitCourseMap.size)
	if g.hole_index == 8:
		return GaleBluff.art_to_world((point - PortraitCourseMap.position) * GaleBluff.SIZE / PortraitCourseMap.size)
	if g.hole_index == 9:
		return CraterShelf.art_to_world((point - LandscapeCourseMap.position) * CraterShelf.SIZE / LandscapeCourseMap.size)
	if g.hole_index == 10:
		return Stonebridge.art_to_world((point - LandscapeCourseMap.position) * Stonebridge.SIZE / LandscapeCourseMap.size)
	if g.hole_index == 11:
		return OpenWater.art_to_world((point - LandscapeCourseMap.position) * OpenWater.SIZE / LandscapeCourseMap.size)
	if g.hole_index == 12:
		return SandstoneDivide.art_to_world((point - LandscapeCourseMap.position) * SandstoneDivide.SIZE / LandscapeCourseMap.size)
	if g.hole_index == 13:
		return DownlookRidge.art_to_world((point - LandscapeCourseMap.position) * DownlookRidge.SIZE / LandscapeCourseMap.size)
	if g.hole_index == 14:
		return NeedleGate.art_to_world((point - LandscapeCourseMap.position) * NeedleGate.SIZE / LandscapeCourseMap.size)
	if g.hole_index == 15:
		return CatchBasin.art_to_world((point - LandscapeCourseMap.position) * CatchBasin.SIZE / LandscapeCourseMap.size)
	if g.hole_index == 16:
		return SwitchbackShelf.art_to_world((point - LandscapeCourseMap.position) * SwitchbackShelf.SIZE / LandscapeCourseMap.size)
	if g.hole_index == 17:
		return FinalCarry.art_to_world((point - LandscapeCourseMap.position) * FinalCarry.SIZE / LandscapeCourseMap.size)
	return (point - WorldOrigin) / Scale

func map_bounds() -> Rect2:
	if g.hole_index >= 9:
		return LandscapeCourseMap
	return PortraitCourseMap if g.hole_index != 0 else IllustratedMap

func text(where: Vector2, s: String, size: int, tint: Color = Paper) -> void:
	draw_string(font,where,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)

func right(where: Vector2,s: String,size: int,tint: Color = Paper) -> void:
	text(where-Vector2(font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x,0),s,size,tint)

func panel(n: CanvasItem, r: Rect2, fill: Color, edge: Color, cr: int = 12) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(cr)
	n.draw_style_box(style,r)

func framed(n: CanvasItem, r: Rect2, fill: Color) -> void:
	panel(n,r,fill,Color("#4a4e4d"))

func ellipse(n: CanvasItem, at: Vector2, radius: Vector2, tint: Color, jitter: float = 0.0) -> void:
	var ring := PackedVector2Array()
	for i in range(40):
		var a := TAU*float(i)/40
		var warp := 1 + jitter*(sin(a*3+0.53)*0.6 + cos(a*5)*0.4)
		ring.append(at+Vector2(cos(a),sin(a))*radius*warp)
	n.draw_colored_polygon(ring,tint)


func _draw_needle_occlusion() -> void:
	if g.hole_index != 14 or g.strokes == 0:
		return
	if not NeedleGate.rock_occludes_view(g.ball):
		return
	# Soft dark band suggesting the rock edge partially blocking the view from beyond the arch
	var map := LandscapeCourseMap
	var band := Rect2(map.position.x + map.size.x * 0.15, map.position.y + map.size.y * 0.42, map.size.x * 0.70, 28)
	draw_rect(band, Color(0.12, 0.10, 0.08, 0.55))
	draw_line(band.position, band.position + Vector2(band.size.x, 0), Color(0.25, 0.22, 0.18, 0.7), 3.0)
# The optimized plates are fit and centered on a common canvas. Draw only the
# original image area, leaving gameplay in its existing traced coordinates.
func _fitted_plate_rect(plate: Texture2D, original: Vector2, region: Rect2) -> Rect2:
	var canvas := plate.get_size()
	var fit := minf(canvas.x / original.x, canvas.y / original.y)
	var offset := (canvas - original * fit) * 0.5
	return Rect2(offset + region.position * fit, region.size * fit)

func _draw_course_plate(plate: Texture2D, source: Rect2) -> void:
	var map := map_bounds()
	if green_zoom <= 1.0:
		stage.draw_texture_rect_region(plate, map, source)
		return
	var view := Rect2(green_focus - map.size / (2.0 * green_zoom), map.size / green_zoom)
	var crop := Rect2(source.position + (view.position - map.position) * source.size / map.size,
		view.size * source.size / map.size)
	stage.draw_texture_rect_region(plate, map, crop)

func _scenery() -> void:
	if g.hole_index in IllustratedHoles:
		stage.draw_rect(Rect2(Vector2.ZERO, Screen), IllustratedInk)
		if g.hole_index == 17:
			_draw_course_plate(FinalCarryPlate, Rect2(Vector2.ZERO, FinalCarryPlate.get_size()))
		elif g.hole_index == 16:
			_draw_course_plate(SwitchbackPlate, Rect2(Vector2.ZERO, SwitchbackPlate.get_size()))
		elif g.hole_index == 15:
			_draw_course_plate(BasinPlate, Rect2(Vector2.ZERO, BasinPlate.get_size()))
		elif g.hole_index == 14:
			_draw_course_plate(NeedlePlate, Rect2(Vector2.ZERO, NeedlePlate.get_size()))
		elif g.hole_index == 13:
			_draw_course_plate(DownlookPlate, Rect2(Vector2.ZERO, DownlookPlate.get_size()))
		elif g.hole_index == 12:
			_draw_course_plate(SandstonePlate, Rect2(Vector2.ZERO, SandstonePlate.get_size()))
		elif g.hole_index == 11:
			_draw_course_plate(OpenWaterPlate, Rect2(Vector2.ZERO, OpenWaterPlate.get_size()))
		elif g.hole_index == 10:
			_draw_course_plate(StonebridgePlate, Rect2(Vector2.ZERO, StonebridgePlate.get_size()))
		elif g.hole_index == 9:
			_draw_course_plate(CraterPlate, Rect2(Vector2.ZERO, CraterPlate.get_size()))
		elif g.hole_index == 8:
			_draw_course_plate(GalePlate, _fitted_plate_rect(GalePlate, GaleBluff.SIZE, Rect2(Vector2.ZERO, GaleBluff.SIZE)))
		elif g.hole_index == 7:
			_draw_course_plate(CedarPlate, _fitted_plate_rect(CedarPlate, CedarRun.SIZE, Rect2(Vector2.ZERO, CedarRun.SIZE)))
		elif g.hole_index == 6:
			_draw_course_plate(PinewaterPlate, _fitted_plate_rect(PinewaterPlate, PinewaterIsle.SIZE, Rect2(Vector2.ZERO, PinewaterIsle.SIZE)))
		elif g.hole_index == 5:
			_draw_course_plate(HemlockPlate, _fitted_plate_rect(HemlockPlate, HemlockFork.SIZE, Rect2(Vector2.ZERO, HemlockFork.SIZE)))
		elif g.hole_index == 4:
			_draw_course_plate(QuarryPlate, _fitted_plate_rect(QuarryPlate, QuarryShelf.SIZE, Rect2(Vector2.ZERO, QuarryShelf.SIZE)))
		elif g.hole_index == 3:
			_draw_course_plate(AlderPlate, _fitted_plate_rect(AlderPlate, AlderCrossing.SIZE, Rect2(Vector2.ZERO, AlderCrossing.SIZE)))
		elif g.hole_index == 2:
			_draw_course_plate(CopperPlate, _fitted_plate_rect(CopperPlate, CopperRidge.SIZE, Rect2(Vector2.ZERO, CopperRidge.SIZE)))
		elif g.hole_index == 1:
			_draw_course_plate(MirrorPlate, _fitted_plate_rect(MirrorPlate, MirrorPond.SIZE, Rect2(Vector2.ZERO, MirrorPond.SIZE)))
		else:
			_draw_course_plate(PinePlate, _fitted_plate_rect(PinePlate, PineBend.ART_SIZE, CourseArtwork))
		panel(stage, Rect2(5, 5, 315, 550), IllustratedInk, IllustratedEdge, 10)
		panel(stage, IllustratedShot, IllustratedInk, IllustratedEdge, 4)
		var plate := _shot_background()
		if plate == PinePlate:
			stage.draw_texture_rect_region(plate, IllustratedShot.grow(-2), _fitted_plate_rect(plate, PineBend.ART_SIZE, ShotArtwork))
		else:
			var crop := plate.get_size()
			crop.x = crop.y * (IllustratedShot.size.x - 4.0) / (IllustratedShot.size.y - 4.0)
			stage.draw_texture_rect_region(plate, IllustratedShot.grow(-2), Rect2((plate.get_size()-crop)*0.5,crop))
		return
	stage.draw_rect(Rect2(0,0,960,560),Ink)
	for j in range(28):
		stage.draw_rect(Rect2(0,j*20,960,20),Ink.lerp(Color("#25282b"),float(j)/56))
	stage.draw_rect(Rect2(23,68,914,1),Color("#484d4d"))
	framed(stage,Rect2(37,80,433,126),Color("#1f2224"))
	framed(stage,View,Color("#323636"))
	framed(stage,Track,Color("#212426"))
	if g.hole_index != painted_hole:
		course_texture = InkCourse.paint(g, MapArt, WorldOrigin, Scale)
		painted_hole = g.hole_index
	stage.draw_texture_rect(course_texture, MapArt, false)
	var rng := RandomNumberGenerator.new()
	rng.seed = 821 + g.hole_index * 841
	for y in range(125, 491, 11):
		for x in range(520, 903, 12):
			var foot := Vector2(x, y) + Vector2(rng.randf_range(-3, 3), rng.randf_range(-2, 2))
			var height := rng.randf_range(11, 25)
			if foot.y - height < MapArt.position.y or rng.randf() < 0.21:
				continue
			var can_plant := true
			for sample: Vector2 in [foot, foot + Vector2(-height * 0.4, -4),
					foot + Vector2(height * 0.4, -4), foot - Vector2(0, height)]:
				if g.surface((sample - WorldOrigin) / Scale) not in ["Rough", "Out of bounds"]:
					can_plant = false
					break
			if can_plant:
				InkCourse.pine(stage, foot, height, rng.randf_range(-2, 2), rng.randf_range(0, 0.26))


func _draw_score_graphic() -> void:
	if score_graphic == null or clock >= score_graphic_until:
		return
	var elapsed := clock - score_graphic_start
	var life := maxf(0.1, score_graphic_until - score_graphic_start)
	var t := clampf(elapsed / life, 0.0, 1.0)
	# Crisp spring pop-in then settle cleanly above all HUD and scorecard layers.
	var pop_scale := 1.0
	if t < 0.18:
		pop_scale = lerpf(0.32, 1.12, smoothstep(0.0, 0.18, t))
	elif t < 0.30:
		pop_scale = lerpf(1.12, 1.0, (t - 0.18) / 0.12)
	var fade := 1.0 if t < 0.76 else clampf(1.0 - (t - 0.76) / 0.24, 0.0, 1.0)
	var tex := score_graphic
	var base_size := Vector2(360.0, 122.0) * pop_scale
	var center := map_bounds().get_center()
	var rect := Rect2(center - base_size * 0.5, base_size)
	var backdrop := rect.grow(14.0 * pop_scale)
	panel(popup_canvas, backdrop, Color(0.07, 0.09, 0.08, 0.84 * fade), Color(0.95, 0.82, 0.48, 0.92 * fade), 18)
	popup_canvas.draw_texture_rect(tex, rect, false, Color(1.0, 1.0, 1.0, fade))

func _draw() -> void:
	_draw_needle_occlusion()

	if g.hole_index in IllustratedHoles:
		_draw_illustrated()
		_draw_course()
		if g.state in [Round.HOLED, Round.ROUND_DONE]:
			_draw_score()
		return
	text(Vector2(37,55),"TOUCH FAIRWAYS",28)
	text(Vector2(326,54),"QUICK ROUND",13,Mint)
	right(Vector2(922,55),"SOUND OFF" if g.muted else "SOUND ON",14,Light)
	text(Vector2(54,111),"HOLE %02d  /  %02d" % [g.hole_index+1,Round.HOLES.size()],14,Mint)
	text(Vector2(54,145),g.hole()["name"],27)
	text(Vector2(54,178),"PAR %d      STROKES %d" % [g.hole()["par"],g.strokes],16,Light)
	right(Vector2(453,121),"%d yd" % int(round(g.distance())),27)
	right(Vector2(453,147),g.surface(g.ball).to_upper(),13,Mint)
	right(Vector2(453,178),"WIND  %d mph" % roundi(g.wind().length()),13,Light)
	var end := Vector2(330,173) + g.wind().normalized()*14
	draw_line(Vector2(330,173),end,Mint,2,true)
	draw_circle(end,2,Mint)
	text(Vector2(519,99),"COURSE MAP",15)
	right(Vector2(906,99),"DRAG AIM CIRCLE",12,Mint)
	_draw_course()
	_draw_golfer()
	_draw_controls()
	if g.state == Round.HOLED or g.state == Round.ROUND_DONE:
		_draw_score()

func _draw_course() -> void:
	var illustrated: bool = g.hole_index in IllustratedHoles
	var bounds := map_bounds() if illustrated else Track
	var water: Array = [] if illustrated else g.hole()["water"]
	if g.hole_index == 0:
		for i in range(12):
			var at := world(PineBend.art_to_world(Vector2(1367 + sin(i * 3.13 + 0.4) * 70, 360 + i * 13)))
			if not bounds.grow(-12).has_point(at):
				continue
			draw_line(at, at + Vector2(8 + 3 * sin(clock * 2 + i), 0),
				Color(0.72, 0.89, 1.0, 0.09 + 0.08 * sin(clock * 1.4 + i)), 1.0, true)
	if g.hole_index == 1:
		for i in range(16):
			var at := Vector2(363 + fposmod(i * 193.4, 445), 490 + i * 29)
			var ripple := world(MirrorPond.art_to_world(at))
			if not bounds.grow(-12).has_point(ripple):
				continue
			draw_line(ripple, ripple + Vector2(7 + 4 * sin(clock * 2 + i), 0),
				Color(0.72, 0.89, 1.0, 0.10 + 0.08 * sin(clock * 1.4 + i)), 1.0, true)
	if g.hole_index == 2:
		for i in range(6):
			var at := Vector2(180 + i * 10, 768 - i * 3)
			var ripple := world(CopperRidge.art_to_world(at))
			if not bounds.grow(-12).has_point(ripple):
				continue
			draw_line(ripple, ripple + Vector2(4 + sin(clock * 2 + i) * 2, 0),
				Color(0.72, 0.89, 1.0, 0.10 + 0.08 * sin(clock * 1.4 + i)), 1.0, true)
	for shape: Vector4 in water:
		var center := world(Vector2(shape.x, shape.y))
		var radii := Vector2(shape.z, shape.w) * Scale
		for i in range(13):
			var phase := clock * 0.6 + i * 1.94
			var ripple := center + Vector2(sin(i * 2.45) * 0.48, cos(i * 1.31) * 0.77) * radii
			draw_line(ripple, ripple + Vector2(4 + sin(phase) * 3, 0),
				Color(0.67, 0.85, 1.0, 0.14 + 0.13 * sin(phase)), 1.0, true)
	ambient_ink.draw_weather(self, bounds)
	shot_fx.draw_impact(self, bounds)
	if green_zoom > 1.0:
		_draw_green_read(bounds)
	if online != null:
		var spot: Dictionary = online.other_spot()
		if not spot.is_empty() and int(spot.count) > 0:
			var other := world(spot.ball)
			if bounds.grow(-6).has_point(other): draw_arc(other, 6, 0, TAU, 20, Color("#77c6e5"), 2.0, true)
	var pin := world(g.cup())
	draw_circle(pin+Vector2(0,1),4.2,Ink)
	draw_line(pin,pin-Vector2(0,19),Paper,2,true)
	var flap := 11+sin(clock*4)*2.2
	draw_colored_polygon(PackedVector2Array([pin-Vector2(0,19),pin+Vector2(flap,-15),pin-Vector2(0,10)]),Color("#e87564"))
	var ground := world(g.ball)
	if _aim_visible():
		var ghost := aim_circle()
		var on_green_zoom := green_zoom > 1.01
		var dot_count := 30 if on_green_zoom else 26
		for i in range(1, dot_count):
			var p := ground.lerp(ghost, float(i) / float(dot_count))
			if bounds.grow(-6).has_point(p):
				draw_circle(p, 1.5 if on_green_zoom else 1.4, Color(0.98, 0.94, 0.78, 0.72) if on_green_zoom else Color(0.15, 0.23, 0.14, 0.77))
		if bounds.grow(-9).has_point(ghost):
			var ring_r := 10.5 if (on_green_zoom and aim_dragging) else (9.0 if on_green_zoom else 8.0)
			draw_circle(ghost, ring_r + 1.0, Color(0.07, 0.10, 0.08, 0.36))
			draw_arc(ghost, ring_r, 0, TAU, 36, Ink, 3.6, true)
			draw_arc(ghost, ring_r, 0, TAU, 36, AimGuide, 2.1, true)
			if on_green_zoom:
				# Precision crosshair ticks for exact green-break alignment.
				for dir in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
					draw_line(ghost + dir * (ring_r - 3.0), ghost + dir * (ring_r + 4.5), Ink, 2.6, true)
					draw_line(ghost + dir * (ring_r - 3.0), ghost + dir * (ring_r + 4.5), IllustratedPaper, 1.3, true)
				draw_circle(ghost, 1.8, AimGuide)
				if aim_dragging:
					var aim_ft: float = g.aim_distance() * 3.0
					var tag := ("%.1f ft" % aim_ft) if aim_ft < 10.0 else ("%d ft" % roundi(aim_ft))
					var tag_w := font.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 12.0
					var tag_pos := Vector2(clampf(ghost.x + 14.0, bounds.position.x + 6.0, bounds.end.x - tag_w - 6.0), clampf(ghost.y - 26.0, bounds.position.y + 44.0, bounds.end.y - 24.0))
					panel(self, Rect2(tag_pos, Vector2(tag_w, 20.0)), Color(0.08, 0.10, 0.08, 0.88), AimGuide, 5)
					text(tag_pos + Vector2(6.0, 14.0), tag, 11, IllustratedPaper)
	elif g.state == Round.FLIGHT or g.state == Round.ROLL:
		shot_fx.trail(self, bounds)
	if g.state != Round.HOLED and g.state != Round.ROUND_DONE and bounds.grow(-3).has_point(ground):
		draw_circle(ground+Vector2(0.7,0.9),2.1,Color(0.02,0.07,0.05,.55))
		var lift: float = minf(34,g.height*0.84)
		var radius: float = 2.4 if lift > 0 else 2.0
		var center := ground-Vector2(0,lift)
		draw_circle(center,radius,Paper)
		# Soft dimple pattern
		var dimple := Color(0.78,0.74,0.62,0.55)
		for offset in [Vector2(-0.7,-0.4), Vector2(0.6,-0.5), Vector2(-0.3,0.7), Vector2(0.5,0.5), Vector2(0.0,-0.1)]:
			if offset.length() < radius * 0.85:
				draw_circle(center + offset * 0.7, 0.28, dimple)
		draw_circle(center-Vector2(0.5,0.5),0.55,Color(1.0,1.0,1.0,0.75))
	if illustrated:
		return
	text(Vector2(519,518),"⦿  ball    ·    ▲  pin",13,Light)
	right(Vector2(909,518),("PUTTING" if g.club == 3 else "STROKE PLAY"),13,Light)

func _draw_green_read(bounds: Rect2) -> void:
	var shade := Color(0.06, 0.13, 0.08, 0.62)
	for row in range(1, 15):
		for column in range(1, 13):
			var pos := bounds.position + Vector2(column * bounds.size.x / 13.0, row * bounds.size.y / 15.0)
			var at := screen_to_world(pos)
			if g.surface(at) != "Green" or at.distance_to(g.ball) < 1.8 or at.distance_to(g.cup()) < 1.8:
				continue
			var slope: Vector2 = g.green_downhill(at)
			var mag := slope.length()
			if mag < 0.06:
				continue
			var projected := world(at + slope) - pos
			if projected.length() < 0.25:
				continue
			var steep := clampf((mag - 0.20) / 0.85, 0.0, 1.0)
			var arrow_tint := Color("#b9e28c").lerp(Color("#f4b65c"), steep)
			arrow_tint.a = lerpf(0.58, 0.86, steep)
			var seg_len := clampf(7.5 + mag * 11.5, 8.0, 19.0)
			var along := projected.normalized()
			var tail := pos - along * (seg_len * 0.42)
			var tip := pos + along * (seg_len * 0.58)
			var wing := Vector2(-along.y, along.x) * 3.2
			var head_base := tip - along * 4.8
			draw_line(tail, tip, shade, 2.8, true)
			draw_line(tail, tip, arrow_tint, 1.35, true)
			draw_line(head_base + wing, tip, shade, 2.2, true)
			draw_line(head_base - wing, tip, shade, 2.2, true)
			draw_line(head_base + wing, tip, arrow_tint, 1.25, true)
			draw_line(head_base - wing, tip, arrow_tint, 1.25, true)
			# Animated downhill flow bead whose speed reflects local slope steepness.
			var flow_t := fposmod(clock * (0.45 + mag * 0.95) + float(row) * 0.19 + float(column) * 0.13, 1.0)
			var bead := tail.lerp(tip, flow_t)
			draw_circle(bead, 1.65, Color(arrow_tint.r, arrow_tint.g, arrow_tint.b, 0.85 * sin(flow_t * PI)))
	var mid_slope: Vector2 = g.green_downhill(g.ball.lerp(g.cup(), 0.5))
	var grade_pct := Round.GreenContours.grade_percent(mid_slope)
	var dist_ft: float = g.distance() * 3.0
	var dist_str := ("%.1f ft" % dist_ft) if dist_ft < 10.0 else ("%d ft" % roundi(dist_ft))
	var badge_txt := "GREEN READ · %s · %.1f%%" % [dist_str, grade_pct]
	var badge_w := maxf(212.0, font.get_string_size(badge_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 20.0)
	var badge := Rect2(bounds.position + Vector2(10, bounds.size.y - 44), Vector2(badge_w, 34))
	panel(self, badge, Color(0.08, 0.10, 0.08, 0.90), IllustratedEdge, 8)
	text(badge.position + Vector2(10, 21), badge_txt, 12, Mint)
	if _on_green_zoom_active():
		var zr := _zoom_rects()
		for key in ["minus", "label", "plus"]:
			var r: Rect2 = zr[key]
			panel(self, r, Color(0.08, 0.10, 0.08, 0.90), IllustratedEdge, 7)
			var lbl := "−" if key == "minus" else ("+" if key == "plus" else "%.1f×" % green_zoom)
			var fs := 16 if key != "label" else 12
			var tw := font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			text(Vector2(r.get_center().x - tw * 0.5, r.get_center().y + (5.5 if fs == 16 else 4.5)), lbl, fs, IllustratedPaper if key != "label" else Mint)

func _draw_illustrated() -> void:
	var dark := IllustratedInk
	var ivory := IllustratedPaper
	var edge := IllustratedEdge
	text(Vector2(18, 37), ProjectSettings.get_setting("application/config/name").to_upper(), 21, ivory)
	draw_line(Vector2(19, 52), Vector2(306, 52), edge, 1)
	draw_line(Vector2(19, 52), Vector2(107, 52), Mint, 2)
	right(Vector2(305, 36), "SOUND OFF" if g.muted else "SOUND ON", 11, ivory)
	panel(self, Rect2(16, 69, 294, 102), dark, edge)
	text(Vector2(27, 93), "HOLE %02d / %02d" % [g.hole_index + 1, Round.HOLES.size()], 14, Mint)
	text(Vector2(27, 124), g.hole()["name"], 25, ivory)
	text(Vector2(27, 153), "PAR %d   STROKES %d" % [g.hole()["par"], g.strokes], 13, ivory)
	var on_green: bool = g.surface(g.ball) == "Green" or g.club == 3
	var pin_ft: float = g.distance() * 3.0
	var pin_readout := (("%.1f ft" % pin_ft) if pin_ft < 10.0 else ("%d ft" % roundi(pin_ft))) if on_green else ("%d yd" % roundi(g.distance()))
	right(Vector2(297, 106), pin_readout, 23, ivory)
	var elevation: int = roundi(g.elevation_to(g.cup()))
	if on_green:
		var g_grade: float = Round.GreenContours.grade_percent(g.green_downhill(g.ball.lerp(g.cup(), 0.5)))
		right(Vector2(297, 129), "BREAK %.1f%%" % g_grade, 11, AimGuide if g_grade >= 2.2 else Mint)
	elif elevation != 0:
		right(Vector2(297, 129), "%s %d ft" % ["↑" if elevation > 0 else "↓", absi(elevation)], 12, Mint)
	right(Vector2(297, 153), "WIND %d mph" % roundi(g.wind().length()), 12, ivory)
	var conditions: String = Round.WeatherState.NAMES[g.weather.kind].to_upper()
	# This extra compact line is independent from the existing wind arrow.
	var turf := "WET TURF %d%%" % g.weather.wetness if g.weather.wetness > 0 else "DRY TURF"
	var lie: String = g.lie_label() if g.state not in [Round.FLIGHT,Round.ROLL] else "BALL IN PLAY"
	text(Vector2(28, 167), lie, 11, AimGuide if lie.contains("%") else Mint)
	var wind_direction: Vector2 = g.wind().normalized()
	var wind_tail := Vector2(210, 149)
	var wind_tip := wind_tail + wind_direction * 12
	draw_line(wind_tail, wind_tip, Mint, 1.5, true)
	draw_line(wind_tip, wind_tip - wind_direction.rotated(0.65) * 4, Mint, 1.5, true)
	draw_line(wind_tip, wind_tip - wind_direction.rotated(-0.65) * 4, Mint, 1.5, true)
	draw_rect(Rect2(20, 188, 92, 21), Color(0.07, 0.07, 0.06, 0.83))
	text(Vector2(26, 203), "GREEN SIDE" if shot_view_lie == "Green" else ("BUNKER" if shot_view_lie == "Bunker" else "SHOT VIEW"), 11, ivory)

	var time: float = g.swing_time if g.state in [Round.FLIGHT, Round.ROLL] else 0.0
	var frame := 0
	if time >= 0.46 and g.club != 3:
		frame = 3
	elif time >= 0.39:
		frame = 2 if g.club != 3 else 0
	elif g.club != 3 and g.state == Round.STRIKE_READY:
		frame = 2 if g.contact_offset() <= 0.065 else 1
	elif g.club != 3 and g.state == Round.METER and g.meter() >= 0.09:
		frame = 1
	var tilt := 0.0
	if frame == 1:
		tilt = lerpf(0.035, -0.04, g.meter()) if g.state == Round.METER else -0.025
	golfer_look.pose(frame, tilt)
	if golfer_look.view_mode == 0:
		if g.state == Round.AIM:
			panel(self, GolferButton.grow(-1), IllustratedInk, IllustratedEdge, 6)
			text(Vector2(246,204), "GOLFER", 12, ivory)
		var ball := Vector2(208,361)
		draw_circle(ball,4,Ink)
		draw_circle(ball,3.2,ivory)
		if shot_view_lie == "Bunker":
			var buried: int = g.bunker_burial
			if buried > 0:
				# Sand occludes the lower ball; the sprite/club never bake onto the plate.
				var sand := Color("#e6cfaa")
				draw_colored_polygon(PackedVector2Array([ball+Vector2(-5,4),ball+Vector2(-4,2-buried),ball+Vector2(0,3-2*buried),ball+Vector2(5,2-buried),ball+Vector2(6,5)]),sand)
				draw_line(ball+Vector2(-5,2-buried),ball+Vector2(4,2-buried),sand.darkened(0.19),0.7,true)

	heartbeat.paint(self,IllustratedShot.grow(-1.0))
	_draw_swing_meter(IllustratedMeter, dark, Color("#53514a"), Mint)

	panel(self, IllustratedClub, dark, edge)
	text(Vector2(32, 450), "CLUB", 11, Mint)
	text(Vector2(32, 471), Round.CLUBS[g.club]["name"], 20, ivory)
	var action := "SWING"
	match g.state:
		Round.ARMED, Round.METER, Round.STRIKE_READY: action = "AIM"
		Round.HOLED: action = "NEXT HOLE"
		Round.ROUND_DONE: action = "PLAY AGAIN"
		Round.FLIGHT, Round.ROLL: action = "IN PLAY"
	panel(self, IllustratedSwing, Color("#eed9a4") if action != "IN PLAY" else edge, ivory)
	var width := font.get_string_size(action, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	text(IllustratedSwing.get_center() + Vector2(-width / 2, 6), action, 18, Ink)
	draw_rect(Rect2(17, 485, 292, 64), dark)
	var status := TextLine.new()
	status.add_string(g.message, font, 13)
	if status.get_line_width() > 275:
		status.clear()
		status.add_string(g.message, font, 11)
	status.draw(get_canvas_item(), Vector2(24, 494), ivory)
	text(Vector2(24, 520), "%s · %s" % [conditions, turf], 10, AimGuide if g.weather.wetness else Light)
	if g.best > 0:
		right(Vector2(302, 520), "BEST %d" % g.best, 10, Light)
	if g.aim_yards > 0.0 and g.state in [Round.AIM, Round.ARMED, Round.METER]:
		var aim_delta: int = roundi(g.elevation_to(g.ball + g.aim * g.aim_distance()))
		var grade := "" if (aim_delta == 0 or on_green) else " · %s %d ft" % ["↑" if aim_delta > 0 else "↓", absi(aim_delta)]
		var aim_ft: float = g.aim_yards * 3.0
		var aim_str := (("%.1f ft" % aim_ft) if aim_ft < 10.0 else ("%d ft" % roundi(aim_ft))) if on_green else ("%d yd" % roundi(g.aim_yards))
		text(Vector2(24, 539), "AIM %s%s · REF %d%%" % [aim_str, grade, roundi(g.advice() * 100.0)], 11, AimGuide)

func _draw_golfer() -> void:
	# Procedural golfer and scenery for holes that use the original renderer.
	var putt: bool = g.club == 3
	var t: float = g.swing_time if g.state in [Round.FLIGHT, Round.ROLL] else 0.0
	var p := View.position+Vector2(3,3)
	draw_rect(Rect2(p,View.size-Vector2(6,6)),Color("#dedbd0") if not putt else Color("#b4b3a8"))
	for i in range(20):
		draw_rect(Rect2(p+Vector2(0,i*4),Vector2(View.size.x-6,4)),Color("#c5c3b9").lerp(Color("#e9e6db"),i/21.0))
	ellipse(self,p+Vector2(349,28),Vector2(16,16),Color("#f2efe5"))
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,88),p+Vector2(55,50),p+Vector2(91,66),p+Vector2(158,42),p+Vector2(229,64),p+Vector2(276,55),p+Vector2(332,77),p+Vector2(427,41),p+Vector2(427,107),p+Vector2(0,107)]),Color("#80827c"))
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,101),p+Vector2(70,80),p+Vector2(133,98),p+Vector2(185,68),p+Vector2(246,90),p+Vector2(326,71),p+Vector2(427,92),p+Vector2(427,163),p+Vector2(0,163)]),Color("#a7a89e"))
	draw_rect(Rect2(p+Vector2(0,105),Vector2(427,58)),Color("#a6bf66") if putt else Color("#c3c2b4"))
	for i in range(6):
		draw_line(p+Vector2(0,108+i*8),p+Vector2(427,103+i*8),Color(0.72,0.85,.46,.18),2)
	for i in range(18):
		var x := 9 + i * 24
		var height := 12 + 10 * absf(sin(i * 2.34))
		InkCourse.pine(self, p + Vector2(x, 105), height, sin(clock * 1.7 + i) * 1.1, 0.33)
	for i in range(175):
		var at := p + Vector2(7 + fposmod(i * 73.17, 406), 111 + fposmod(i * 13.21, 49))
		draw_line(at, at + Vector2(4, -1.6), Color(0.21, 0.22, 0.20, 0.22), 0.8, true)
	var foot := p+Vector2(151,151)
	var swing := 0.0
	if not putt and g.state == Round.METER:
		swing = -1.04 * g.meter()
	elif g.state == Round.STRIKE_READY:
		swing = -1.04 * maxf(0.0, g.contact_offset())
	elif t >= Round.CONTACT_TIME:
		swing = (0.60 if putt else 1.45) * smoothstep(Round.CONTACT_TIME, .69, t)
	var hip := foot+Vector2(0,-35)
	var shoulder := foot+Vector2(9,-68)+Vector2(sin(swing)*8,absf(swing)*-2)
	var knee_a := foot+Vector2(-9,-15)
	var knee_b := foot+Vector2(14,-16)
	var head := shoulder+Vector2(8,-16)
	var local_ball := foot+Vector2(38,-5)
	var grip := foot+Vector2(25,-38)+Vector2(sin(swing)*13,-absf(swing)*17)
	var club_head := grip+(local_ball-(foot+Vector2(25,-38))).rotated(-swing*1.72)
	ellipse(self,foot+Vector2(14,0),Vector2(41,5),Color(0.09,0.23,.12,.30))
	var trousers := Color("#555751")
	var plum := Color("#797a70")
	draw_polyline(PackedVector2Array([foot+Vector2(-15,0),knee_a,hip]),trousers,10,true)
	draw_polyline(PackedVector2Array([hip,knee_b,foot+Vector2(21,0)]),plum,10,true)
	draw_line(foot+Vector2(-19,0),foot+Vector2(-10,0),Paper,5,true)
	draw_line(foot+Vector2(18,0),foot+Vector2(27,0),Paper,5,true)
	draw_colored_polygon(PackedVector2Array([hip+Vector2(-9,5),hip+Vector2(11,3),shoulder+Vector2(10,-3),shoulder+Vector2(-9,-8)]),Color("#386994"))
	draw_line(shoulder+Vector2(-4,-5),head,Color("#aaa08e"),7,true)
	draw_circle(head,10,Color("#c8beac"))
	for i in range(7):
		var at := hip.lerp(shoulder, i / 7.0)
		draw_line(at + Vector2(-6, 1), at + Vector2(6, -3), Color(0.08, 0.14, 0.18, 0.42), 0.8, true)
	draw_rect(Rect2(head-Vector2(9,10),Vector2(19,4)),Paper)
	draw_line(head+Vector2(0,-6),head+Vector2(15,-4),Paper,3)
	draw_circle(head+Vector2(6,0),1.25,Ink)
	var elbow := shoulder+Vector2(13,14)+Vector2(swing*-8,-absf(swing)*6)
	draw_polyline(PackedVector2Array([shoulder,elbow,grip]),Color("#a79d8d"),7,true)
	draw_circle(grip,4,Paper)
	draw_line(grip,club_head,Color("#383a39"),2.5,true)
	draw_line(club_head-Vector2(2,0),club_head+Vector2(6,1),Ink,4,true)
	if t < .39:
		draw_circle(local_ball,3,Paper)
	elif t < .88:
		var flight := float(t-.39)
		draw_circle(local_ball+Vector2(flight*176,-(0.0 if putt else sin(flight*3.3)*38)),3,Paper)
	if putt:
		draw_line(p+Vector2(345,149),p+Vector2(345,102),Paper,2)
		draw_colored_polygon(PackedVector2Array([p+Vector2(345,102),p+Vector2(366,108),p+Vector2(345,115)]),Color("#e17764"))
	text(p+Vector2(11,19),"GREEN SIDE" if putt else "SHOT VIEW",13,Ink)

func _draw_swing_meter(rect: Rect2, background: Color, track: Color, cursor: Color) -> void:
	draw_rect(rect.grow(3), background)
	var slots := floori(rect.size.x / 6.0)
	for i in range(slots):
		var slot_w := rect.size.x / slots
		draw_rect(Rect2(rect.position + Vector2(i * slot_w, 0), Vector2(slot_w - 2, rect.size.y)), track)
	var y := rect.get_center().y
	if g.club == 3:
		var amount: float = g.meter() if g.state == Round.METER else g.power if g.state == Round.ROLL else 0.0
		draw_rect(Rect2(rect.position, Vector2(rect.size.x * amount, rect.size.y)), cursor.darkened(0.16))
		var target := rect.position.x + rect.size.x * float(g.advice())
		_draw_power_hint(rect, target)
		return
	var travel := rect.size.x * 0.76
	var tick := rect.position.x + travel + 1.0
	_draw_power_hint(rect, tick - travel * float(g.advice()))
	var offset := 0.0
	if g.state == Round.METER:
		offset = g.meter()
	elif g.state in [Round.STRIKE_READY, Round.FLIGHT, Round.ROLL]:
		offset = g.contact_offset() if g.state == Round.STRIKE_READY or g.meter_time > 0.0 else 0.0
	var x := tick - travel * offset
	var window := travel * Round.CONTACT_WINDOW
	draw_rect(Rect2(tick-window, rect.position.y, window*2.0, rect.size.y), cursor.darkened(0.64))
	if g.state in [Round.STRIKE_READY, Round.FLIGHT, Round.ROLL]:
		var locked: float = g.locked_cursor
		draw_rect(Rect2(tick-travel*locked-1, rect.position.y+3, 2, rect.size.y-6), cursor.darkened(0.28))
	draw_line(Vector2(tick, rect.position.y-2), Vector2(tick, rect.end.y+2), Color.WHITE, 2.5)
	draw_colored_polygon(PackedVector2Array([Vector2(x-5,y+8), Vector2(x+5,y+8), Vector2(x,y+1)]), cursor)
	draw_colored_polygon(PackedVector2Array([Vector2(x-5,y-8), Vector2(x+5,y-8), Vector2(x,y-1)]), cursor)

func _draw_power_hint(rect: Rect2, x: float) -> void:
	draw_line(Vector2(x, rect.position.y+1), Vector2(x, rect.end.y-1), AimGuide, 2.0, true)
	var point := Vector2(x, rect.position.y + 2)
	draw_colored_polygon(PackedVector2Array([point, point + Vector2(-5,-5), point + Vector2(5,-5)]), AimGuide)

func _draw_controls() -> void:
	_draw_swing_meter(Meter, Color("#252829"), Color("#454a49"), Yellow)
	panel(self,ClubButton,Pool,Color("#62675d"))
	text(ClubButton.position+Vector2(14,20),"CLUB  /  TAP TO CHANGE",11,Mint)
	text(ClubButton.position+Vector2(14,42),str(Round.CLUBS[g.club]["name"]),19)
	var enabled: bool = g.state in [Round.AIM,Round.ARMED,Round.METER,Round.STRIKE_READY,Round.HOLED,Round.ROUND_DONE]
	panel(self,SwingButton,Yellow if enabled else Color("#355351"),Color("#92ae4f") if enabled else Color("#527468"))
	var action := "SWING"
	match g.state:
		Round.ARMED, Round.METER, Round.STRIKE_READY: action = "AIM"
		Round.HOLED: action = "NEXT HOLE"
		Round.ROUND_DONE: action = "PLAY AGAIN"
		Round.FLIGHT, Round.ROLL: action = "IN PLAY"
	var sz := font.get_string_size(action,HORIZONTAL_ALIGNMENT_LEFT,-1,22)
	text(SwingButton.get_center()+Vector2(-sz.x/2,8),action,22,Ink if enabled else Mint)
	text(Vector2(37,523),g.message,14,Paper)
	if g.best > 0:
		right(Vector2(470,547),"BEST  %d STROKES" % g.best,12,Light)

func _draw_score() -> void:
	if g.state == Round.ROUND_DONE and arcade_solo and not arcade_mode.is_empty():
		_draw_arcade()
		return
	var card := Rect2(496, 86, 404, 344)
	panel(self, card, Color(0.09, 0.11, 0.11, 0.96), Color("#9bbe87"), 16)
	text(Vector2(518, 118), g.message.to_upper(), 21, Yellow)
	right(Vector2(878, 116), "SCORECARD", 12, Mint)
	draw_line(Vector2(518, 128), Vector2(878, 128), Color("#39443e"), 1.0)
	var total := 0
	var total_par := 0
	var count: int = g.scores.size()
	var row_h := 13.8 if count > 12 else 17.5
	var fs := 11 if count > 12 else 13
	for i in range(count):
		var score: int = g.scores[i]
		var h := Round.HOLES[i]
		var par: int = h["par"]
		var y := 146.0 + i * row_h
		if i % 2 == 1:
			draw_rect(Rect2(514, y - row_h + 3.0, 368, row_h), Color(1.0, 1.0, 1.0, 0.035))
		var score_tint := AimGuide if score <= par - 2 else Mint if score == par - 1 else Paper if score == par else Color("#e39582")
		text(Vector2(520, y), "%02d  %s" % [i + 1, h["name"]], fs, IllustratedPaper)
		right(Vector2(876, y), "%d  /  PAR %d" % [score, par], fs, score_tint)
		total += score
		total_par += par
	var delta := total - total_par
	draw_line(Vector2(518, 396), Vector2(878, 396), Color("#39443e"), 1.0)
	text(Vector2(520, 419), "TOTAL  %d" % total, 19, IllustratedPaper)
	right(Vector2(876, 419), "EVEN" if delta == 0 else ("%+d TO PAR" % delta), 16, Mint if delta <= 0 else AimGuide)
	if g.state == Round.ROUND_DONE and arcade_solo:
		_draw_arcade()

func _arcade_key() -> String:
	var names := PackedStringArray()
	for index in range(g.scores.size()):
		names.append(str(Round.HOLES[index].name).to_snake_case())
	return "%d_%s" % [names.size(), "_".join(names)]

func _arcade_score() -> Vector2i:
	var sum := Vector2i.ZERO
	for index in range(g.scores.size()):
		sum += Vector2i(g.scores[index], Round.HOLES[index].par)
	return sum

func _arcade_eligible() -> bool:
	return arcade_solo and not arcade_posted and not g.round_picked_up and not g.last_picked_up \
		and g.scores.size() == Round.HOLES.size() and arcade.qualifies(_arcade_key(), _arcade_score().x)

func _letter_rect(column: int, row: int) -> Rect2:
	return Rect2(ArcadeOrigin + Vector2(100 * column, 44 * row), Vector2(72, 41))

func _arcade_tap(at: Vector2) -> bool:
	if not arcade_solo:
		return false
	if arcade_mode == "board":
		if ArcadeBoardClose.has_point(at):
			arcade_mode = ""
		return not IllustratedSwing.has_point(at)
	if arcade_mode == "initials":
		if ArcadeExit.has_point(at):
			arcade_mode = ""
		elif ArcadeSave.has_point(at) and _arcade_eligible():
			var initials := ""
			for i in arcade_letters:
				initials += String.chr(65 + i)
			var score := _arcade_score()
			if arcade.post(_arcade_key(), initials, score.x, score.y) == OK:
				arcade_posted = true
				arcade_mode = "board"
				arcade_feedback = ""
			else:
				arcade_feedback = "Couldn't save. Try again."
		else:
			for column in 3:
				for row in [0, 2]:
					if _letter_rect(column, row).has_point(at):
						arcade_letters[column] = posmod(arcade_letters[column] + (1 if row == 0 else -1), 26)
		return not IllustratedSwing.has_point(at)
	if ArcadeEntry.has_point(at) and _arcade_eligible():
		arcade_mode = "initials"
		arcade_letters = [0, 0, 0]
		arcade_feedback = ""
		return true
	if ArcadeBoardButton.has_point(at):
		arcade_mode = "board"
		return true
	return false

func _arcade_button(rect: Rect2, caption: String) -> void:
	panel(self, rect, Color("#282c27"), IllustratedEdge, 8)
	var width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	text(Vector2(rect.get_center().x - width * 0.5, rect.get_center().y + 5.0), caption, 14, IllustratedPaper)

func _draw_arcade() -> void:
	if arcade_mode == "":
		if _arcade_eligible():
			_arcade_button(ArcadeEntry, "POST INITIALS")
		_arcade_button(ArcadeBoardButton, "HIGH SCORES")
		return
	panel(self, Rect2(518, 116, 386, 386), Color("#1b1e20"), Mint, 18)
	if arcade_mode == "initials":
		text(Vector2(545, 158), "ENTER INITIALS", 24, IllustratedPaper)
		text(Vector2(545, 192), "%d strokes · PAR %d" % [_arcade_score().x, _arcade_score().y], 17, Mint)
		for column in 3:
			_arcade_button(_letter_rect(column, 0), "+")
			_arcade_button(_letter_rect(column, 1), String.chr(65 + arcade_letters[column]))
			_arcade_button(_letter_rect(column, 2), "−")
		_arcade_button(ArcadeExit, "NOT NOW")
		_arcade_button(ArcadeSave, "SAVE SCORE")
		if not arcade_feedback.is_empty():
			text(Vector2(545, 474), arcade_feedback, 14, IllustratedPaper)
		return
	text(Vector2(545, 158), "ARCADE HIGH SCORES", 24, IllustratedPaper)
	text(Vector2(545, 190), "%d HOLES   ·   INITIALS   /   STROKES   /   TO PAR" % g.scores.size(), 12, Mint)
	var rows := arcade.rows(_arcade_key())
	if rows.is_empty():
		text(Vector2(545, 230), "No scores posted for this round yet.", 15, IllustratedPaper)
	for rank in rows.size():
		var row: Dictionary = rows[rank]
		var y := 218.0 + 21.0 * rank
		text(Vector2(545, y), "%02d   %s" % [rank+1, row.initials], 15, Paper)
		right(Vector2(782, y), str(row.strokes), 15, Paper)
		var delta: int = row.strokes - row.par
		right(Vector2(881, y), "EVEN" if delta == 0 else "%+d" % delta, 15, Mint)
	_arcade_button(ArcadeBoardClose, "CLOSE")
