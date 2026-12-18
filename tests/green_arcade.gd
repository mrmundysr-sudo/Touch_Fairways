extends SceneTree
const R = preload("res://round.gd")
const Scene = preload("res://main.tscn")
const Scores = preload("res://arcade_scores.gd")

func _initialize() -> void:
	verify.call_deferred()

func touch(game, at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = pressed
	game._input(event)

func press(game, at: Vector2) -> void:
	touch(game, at, true)
	touch(game, at, false)

func verify() -> void:
	var game := Scene.instantiate()
	root.add_child(game)
	game.set_process(false)
	var r = game.g
	for i in R.HOLES.size():
		r.begin(i)
		assert(is_equal_approx(game.green_zoom, 1.0))
		r.ball = r.cup() + Vector2(0, 6)
		assert(r.surface(r.ball) == "Green")
		r._set_defaults()
		game._refresh_green_view()
		assert(game.green_zoom >= 1.35)
		assert(game.map_bounds().has_point(game.world(r.ball)) and game.map_bounds().has_point(game.world(r.cup())))
		var end: Vector2 = r.ball + Vector2(7, -4)
		assert(game.screen_to_world(game.world(end)).distance_to(end) < 0.005)
		var at: Vector2 = game.aim_circle()
		touch(game, at, true)
		var drag := InputEventScreenDrag.new()
		drag.position = game.world(end)
		game._input(drag)
		touch(game, drag.position, false)
		assert(r.aim.distance_to(Vector2(7, -4).normalized()) < 0.005)
		var tee_focus: Vector2 = game.green_focus
		var guide: float = r.advice()
		press(game, game.IllustratedSwing.get_center())
		press(game, game.map_bounds().get_center())
		assert(r.state == R.METER)
		r.step(guide * R.POWER_SWEEP)
		press(game, game.map_bounds().get_center())
		assert(r.state == R.ROLL and r.strokes == 1)
		r.step(0.09)
		game._refresh_green_view()
		assert(tee_focus.is_equal_approx(game.green_focus))
		assert(r.curve == Vector2.ZERO)
	assert(r.green_downhill(r.cup()) != R.GreenContours.downhill(2, Vector2.ZERO))
	assert(R.GreenContours.downhill(2, Vector2(0, -5)).y > R.GreenContours.downhill(2, Vector2(0, -11)).y * 2.5)

	r.begin()
	r.ball = r.cup() + Vector2(0, 7)
	r.club = 3
	r.aim = r.green_downhill(r.ball).normalized()
	var downhill: float = r.putt_reach()
	r.aim = -r.aim
	assert(downhill > r.putt_reach() * 1.15)
	var origin: Vector2 = r.ball
	r.aim = Vector2.UP
	r.launch(0.35)
	var soft: float = r.putt_lateral.length() / r.finish.distance_to(origin)
	r.state = R.AIM
	r.ball = origin
	r.launch(0.95)
	var firm: float = r.putt_lateral.length() / r.finish.distance_to(origin)
	assert(soft > firm and soft > 0.04)

	game.arcade.path = "user://fairways-arcade-test-%s.cfg" % Time.get_ticks_usec()
	r.scores.assign([3, 2, 4, 3, 2, 3, 2, 3, 4])
	r.state = R.ROUND_DONE
	game.arcade_solo = false
	assert(not game._arcade_eligible())
	game.arcade_solo = true
	r.round_picked_up = true
	assert(not game._arcade_eligible())
	r.round_picked_up = false
	assert(game._arcade_eligible())
	press(game, game.ArcadeEntry.get_center())
	assert(game.arcade_mode == "initials")
	press(game, game._letter_rect(0, 0).get_center())
	press(game, game._letter_rect(2, 2).get_center())
	press(game, game.ArcadeSave.get_center())
	assert(game.arcade_mode == "board" and game.arcade_posted and not game._arcade_eligible())
	var board_key: String = game._arcade_key()
	var recreated := Scores.new()
	recreated.path = game.arcade.path
	recreated.read()
	assert(recreated.rows(board_key).size() == 1)
	assert(recreated.rows(board_key)[0].initials == "BAZ" and recreated.rows(board_key)[0].strokes == 26)
	assert(recreated.rows(board_key)[0].par == 34 and recreated.rows("1_pine_bend").is_empty())
	assert(recreated.post("1_pine_bend", "ZZZ", 4, 4) == OK)
	assert(recreated.post(board_key, "ZAP", 15, 34) == OK)
	assert(recreated.post(board_key, "MAX", 15, 34) == OK)
	assert(recreated.rows(board_key)[0].initials == "ZAP" and recreated.rows(board_key)[1].initials == "MAX")
	assert(recreated.post(board_key, "xx2", 1, 34) == ERR_INVALID_PARAMETER)
	recreated.read()
	assert(recreated.rows(board_key).size() == 3 and recreated.rows("1_pine_bend").size() == 1)
	press(game, game.IllustratedSwing.get_center())
	assert(r.state == R.AIM and r.hole_index == 0 and not game.arcade_posted and game.arcade_mode.is_empty())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.arcade.path))
	game.free()
	print("Nine green close-ups, reversible drag, two-tap putts, break/pace/tiers, solo initials, score ranking, persistence and Play Again verified.")
	quit()
