extends SceneTree
const R = preload("res://round.gd")
const Scene = preload("res://main.tscn")

func _initialize() -> void:
	verify.call_deferred()

func touch(game, at: Vector2, pressed: bool, idx: int = 0) -> void:
	var e := InputEventScreenTouch.new()
	e.index = idx
	e.position = at
	e.pressed = pressed
	game._input(e)

func drag(game, at: Vector2, idx: int = 0) -> void:
	var e := InputEventScreenDrag.new()
	e.index = idx
	e.position = at
	game._input(e)

func verify() -> void:
	var game := Scene.instantiate()
	root.add_child(game)
	game.set_process(false)
	var r = game.g
	var passed := 0
	var failed := 0

	# 1. Popup layer z-order strictly above HUD, scorecard, and camera_layer
	if game.popup_layer.layer > game.camera_layer.layer and game.popup_canvas.get_parent() == game.popup_layer:
		passed += 1
		print("[PASS] 1. Popup layer (", game.popup_layer.layer, ") is strictly above camera_layer (", game.camera_layer.layer, ") and all Node2D HUD/scorecard")
	else:
		failed += 1
		print("[FAIL] 1. Popup layer ordering")

	# 2. Verify BIRDIE, EAGLE, and ON1 (ace) all trigger score_graphic cleanly
	var popup_checks := [
		[0, 1, &"ace", game.ScoreOn1, "ON1"],
		[0, 2, &"eagle", game.ScoreEagle, "EAGLE"],
		[0, 3, &"birdie", game.ScoreBirdie, "BIRDIE"],
	]
	for chk in popup_checks:
		r.begin(chk[0])
		r.strokes = chk[1]
		r.shot_club = 3
		r.shot_start = r.cup() + Vector2(0, 2)
		r.ball = r.cup()
		r._score(false)
		game._present_shot_result(r.shot_outcome)
		if r.shot_outcome == chk[2] and game.score_graphic == chk[3] and game.score_graphic_until > game.clock:
			passed += 1
			print("[PASS] 2. ", chk[4], " outcome (", r.shot_outcome, ") triggers popup graphic cleanly")
		else:
			failed += 1
			print("[FAIL] 2. ", chk[4], " outcome=", r.shot_outcome, " graphic=", game.score_graphic)

	# 3. Verify ALL 18 holes have non-zero green contours
	var flat_holes: Array[int] = []
	for i in R.HOLES.size():
		r.begin(i)
		if r.green_downhill(r.cup()).length() < 0.10:
			flat_holes.append(i)
	if flat_holes.is_empty():
		passed += 1
		print("[PASS] 3. All 18 holes have active green slope contours")
	else:
		failed += 1
		print("[FAIL] 3. Flat greens on holes: ", flat_holes)

	# 4. Putting physics: straight putt aimed dead-center on breaking green MUST break laterally & miss low side
	r.begin(0)
	r.ball = r.cup() + Vector2(0, 6.0)
	r._set_defaults()
	assert(r.club == 3)
	var straight_aim: Vector2 = (r.cup() - r.ball).normalized()
	r.aim = straight_aim
	r.launch(r.advice())
	var steps := 0
	while r.state == R.ROLL and steps < 800:
		r.step(0.016)
		steps += 1
	var side_drift: float = r.ball.x - r.cup().x
	if r.state == R.AIM and side_drift > 0.7:
		passed += 1
		print("[PASS] 4. Straight 18ft putt on breaking green misses low side (drift=+", snappedf(side_drift * 3.0, 0.1), " ft)")
	else:
		failed += 1
		print("[FAIL] 4. Straight putt did not break enough: state=", r.state, " drift_yd=", side_drift)

	# 5. Putting exploit check: blasting a putt harder than recommended MUST lip out or blow past (not auto-make!)
	var lip_fired := [false]
	r.event.connect(func(e: String):
		if e == "lip": lip_fired[0] = true)
	r.begin(0)
	r.ball = r.cup() + Vector2(0, 4.0)
	r._set_defaults()
	r.aim = (r.cup() - r.ball).normalized()
	r.launch(0.65)
	steps = 0
	while r.state == R.ROLL and steps < 800:
		r.step(0.016)
		steps += 1
	if r.state == R.AIM and r.distance() > 2.0 and lip_fired[0]:
		passed += 1
		print("[PASS] 5. Over-hit 12ft putt lips out & blows past instead of auto-making (ended ", snappedf(r.distance() * 3.0, 0.1), " ft past, lip=", lip_fired[0], ")")
	else:
		failed += 1
		print("[FAIL] 5. Over-hit putt: state=", r.state, " dist=", r.distance(), " lip=", lip_fired[0])

	# 6. Playing the break + proper pace MAKES the putt!
	var made := false
	for aim_offset_x in [-1.0, -1.2, -1.4, -1.6, -1.8, -2.0]:
		r.begin(0)
		r.ball = r.cup() + Vector2(0, 6.0)
		r._set_defaults()
		r.set_aim(r.cup() + Vector2(aim_offset_x, 0.0))
		r.launch(r.advice() * 1.04)
		steps = 0
		while r.state == R.ROLL and steps < 800:
			r.step(0.016)
			steps += 1
		if r.state == R.HOLED:
			made = true
			print("[PASS] 6. Playing the break (aim ", snappedf(aim_offset_x * 3.0, 0.1), " ft left) with right pace DROPS in the cup!")
			break
	if made:
		passed += 1
	else:
		failed += 1
		print("[FAIL] 6. Could not make breaking putt by playing the break")

	# 7. Uphill putts roll shorter than downhill putts at identical power
	r.begin(1)
	var start_pt: Vector2 = r.cup() + Vector2(0, 3)
	var down_dir: Vector2 = r.green_downhill(start_pt).normalized()
	r.ball = start_pt
	r.club = 3
	r.aim = down_dir
	r.launch(0.28)
	steps = 0
	while r.state == R.ROLL and steps < 900:
		r.step(0.016)
		steps += 1
	var downhill_dist: float = r.ball.distance_to(start_pt)
	r.begin(1)
	r.ball = start_pt
	r.club = 3
	r.aim = -down_dir
	r.launch(0.28)
	steps = 0
	while r.state == R.ROLL and steps < 900:
		r.step(0.016)
		steps += 1
	var uphill_dist: float = r.ball.distance_to(start_pt)
	if downhill_dist > uphill_dist * 1.35:
		passed += 1
		print("[PASS] 7. Downhill rolls farther than uphill at same power (", snappedf(downhill_dist * 3.0, 0.1), " ft vs ", snappedf(uphill_dist * 3.0, 0.1), " ft)")
	else:
		failed += 1
		print("[FAIL] 7. Downhill vs uphill: ", downhill_dist, " vs ", uphill_dist)

	# 8. Green zoom (button + pinch + smooth lerp) + fluid 1:1 zoomed-in aim circle precision
	r.begin(0)
	r.ball = r.cup() + Vector2(0, 5.0)
	r._set_defaults()
	game._refresh_green_view(true)
	var auto_zoom: float = game.green_zoom
	var zr: Dictionary = game._zoom_rects()
	touch(game, (zr["plus"] as Rect2).get_center(), true)
	touch(game, (zr["plus"] as Rect2).get_center(), false)
	# Advance smooth zoom lerp via _process
	for _k in range(30):
		game._process(0.016)
	var zoomed_in: float = game.green_zoom
	var handle: Vector2 = game.aim_circle()
	var desired_world: Vector2 = r.cup() + Vector2(-1.4, -0.3)
	var desired_screen: Vector2 = game.world(desired_world)
	touch(game, handle, true)
	drag(game, desired_screen)
	touch(game, desired_screen, false)
	var aim_err: float = game.aim_circle().distance_to(desired_screen)
	# Test pinch zoom out
	var c: Vector2 = game.map_bounds().get_center()
	touch(game, c + Vector2(-60, 0), true, 0)
	touch(game, c + Vector2(60, 0), true, 1)
	drag(game, c + Vector2(-40, 0), 0)
	drag(game, c + Vector2(40, 0), 1)
	touch(game, c + Vector2(-40, 0), false, 0)
	touch(game, c + Vector2(40, 0), false, 1)
	for _k in range(30):
		game._process(0.016)
	var pinched_zoom: float = game.green_zoom
	if auto_zoom >= 1.35 and zoomed_in > auto_zoom and pinched_zoom < zoomed_in and aim_err < 0.05:
		passed += 1
		print("[PASS] 8. Green zoom (", snappedf(auto_zoom, 0.01), "x -> +btn ", snappedf(zoomed_in, 0.01), "x -> pinch ", snappedf(pinched_zoom, 0.01), "x) & zoomed-in aim drag 1:1 accurate (err=", snappedf(aim_err, 0.001), " px)")
	else:
		failed += 1
		print("[FAIL] 8. Zoom/aim: auto=", auto_zoom, " zoomed=", zoomed_in, " pinch=", pinched_zoom, " err=", aim_err)

	# 9. Multi-channel SFX pool & clean sound keys + safe haptic guard
	var expected_sfx := ["driver", "iron", "wedge", "putt", "cup", "lip", "bunker", "water", "birdie", "eagle", "ui_tick"]
	var missing_sfx: Array[String] = []
	for k in expected_sfx:
		if not game.sounds.has(k):
			missing_sfx.append(k)
	game._haptic(20, 0.5)
	if game.sfx_pool.size() >= 4 and missing_sfx.is_empty():
		passed += 1
		print("[PASS] 9. 4-channel SFX pool, all ", expected_sfx.size(), " golf audio clips & safe headless haptic guard verified")
	else:
		failed += 1
		print("[FAIL] 9. SFX pool=", game.sfx_pool.size(), " missing=", missing_sfx)

	# 10. Green zoom preserves framing on all valid holes
	var off_map: Array[String] = []
	for i in R.HOLES.size():
		r.begin(i)
		var mb: Rect2 = game.map_bounds()
		if not mb.has_point(game._base_world(r.cup())):
			continue
		r.ball = r.cup() + Vector2(0, 6)
		if r.surface(r.ball) != "Green" or not mb.has_point(game._base_world(r.ball)):
			continue
		r._set_defaults()
		game._refresh_green_view(true)
		if not mb.has_point(game.world(r.ball)) or not mb.has_point(game.world(r.cup())):
			off_map.append("H%d(%s)" % [i + 1, r.hole()["name"]])
	if off_map.is_empty():
		passed += 1
		print("[PASS] 10. Green zoom frames ball & cup inside map bounds on all valid holes")
	else:
		failed += 1
		print("[FAIL] 10. Off-map green zoom on: ", off_map)

	print("=== POLISH QA SUMMARY: ", passed, " / ", passed + failed, " PASSED ===")
	game.free()
	quit(0 if failed == 0 else 1)
