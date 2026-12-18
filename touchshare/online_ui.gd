extends Control
const Match = preload("res://touchshare/fairways_match.gd")
const BUTTON_RECT := Rect2(325, 9, 72, 36)
var game
var match_game
var view: Panel
var main_button: Button
var status_text: Label
var match_status: Label
var invite_input: LineEdit
var qr: TextureRect
var invite_text := ""
var pending_link := ""
var bridge
var _poll_media := 0.0
var _rendered_invite := ""

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	# Separate screen-sized UI wrapper, never consumes the target circle or meter.
	main_button = Button.new()
	main_button.text = "Online"
	main_button.position = BUTTON_RECT.position
	main_button.size = BUTTON_RECT.size
	main_button.pressed.connect(_open)
	add_child(main_button)
	match_status = Label.new()
	match_status.position = Vector2(326, 47)
	match_status.custom_minimum_size = Vector2(66, 0)
	match_status.add_theme_font_size_override("font_size", 11)
	add_child(match_status)
	view = Panel.new()
	view.position = Vector2(360, 55)
	view.size = Vector2(550, 450)
	var ink := StyleBoxFlat.new()
	ink.bg_color = Color("#22231e")
	ink.border_color = Color("#a89a74")
	ink.set_border_width_all(2)
	ink.set_corner_radius_all(12)
	view.add_theme_stylebox_override("panel", ink)
	add_child(view)
	var title := Label.new()
	title.text = "Touch Share · Two-player stroke play"
	title.position = Vector2(20, 15)
	title.add_theme_font_size_override("font_size", 24)
	view.add_child(title)
	status_text = Label.new()
	status_text.position = Vector2(20, 55)
	status_text.size = Vector2(500, 53)
	status_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	view.add_child(status_text)
	_button("Invite Player", Vector2(20, 104), Vector2(157, 42), _host)
	_button("Scan to Join", Vector2(194, 104), Vector2(157, 42), _scan)
	_button("Read Screenshot", Vector2(365, 104), Vector2(163, 42), _read_screenshot)
	invite_input = LineEdit.new()
	invite_input.size = Vector2(389, 42)
	invite_input.position = Vector2(20, 155)
	invite_input.placeholder_text = "Paste a full invite link"
	invite_input.text_submitted.connect(func(_t): _join())
	view.add_child(invite_input)
	_button("Join Link", Vector2(424, 155), Vector2(104, 42), _join)
	_button("Copy Link", Vector2(20, 221), Vector2(168, 41), _copy)
	_button("Share Invite", Vector2(20, 274), Vector2(168, 41), _share)
	qr = TextureRect.new()
	qr.position = Vector2(303, 207)
	qr.size = Vector2(222, 222)
	qr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	qr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	qr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	view.add_child(qr)
	_button("Leave Match", Vector2(20, 382), Vector2(125, 46), _leave)
	_button("Back to Golf", Vector2(156, 382), Vector2(128, 46), func(): view.hide())
	view.hide()
	if Engine.has_singleton("FairwaysMedia"):
		bridge = Engine.get_singleton("FairwaysMedia")
		bridge.connect("qr_read", func(link: String): _incoming(link))
		bridge.connect("media_error", func(message: String):
			if view.visible: status_text.text = message)

func _button(title: String, at: Vector2, extent: Vector2, cb: Callable) -> void:
	var b := Button.new()
	b.text = title
	b.position = at
	b.size = extent
	b.pressed.connect(cb)
	view.add_child(b)

func _open() -> void:
	if game.g.state in [game.Round.AIM, game.Round.HOLED, game.Round.ROUND_DONE]:
		view.show()
		_update()

func _update() -> void:
	if not is_instance_valid(match_game):
		status_text.text = "Invite a friend or join with their private QR or link."
		match_status.text = ""
		return
	status_text.text = match_game.status
	match_status.text = ("Your shot\nOpp %d" if match_game.turn == match_game.side and not match_game.local_done else "Opponent\n%d strokes") % match_game.remote_strokes if match_game.active else "Waiting"
	if match_game.active and match_game.room.state in ["reconnecting", "expired"]:
		match_status.text = "Rejoin…" if match_game.room.state == "reconnecting" else "Expired"
	elif match_game.active and game.g.state == game.Round.ROUND_DONE and match_game.local_done and match_game.remote_done:
		var score := _scores()
		match_status.text = "%s\n%d · %d" % [score.label, score.mine, score.peer]
		status_text.text = "%s · You %d, opponent %d" % [score.label, score.mine, score.peer]
	invite_text = match_game.invite()
	if invite_text != "" and invite_text != _rendered_invite and bridge != null:
		var path: String = bridge.make_qr(invite_text)
		if path != "":
			var img := Image.load_from_file(path)
			if not img.is_empty():
				qr.texture = ImageTexture.create_from_image(img)
				_rendered_invite = invite_text

func _prepare() -> bool:
	if is_instance_valid(match_game):
		status_text.text = "Leave this match before starting another."
		return false
	match_game = Match.new()
	add_child(match_game)
	match_game.game = game.g
	match_game.status_changed.connect(_update)
	match_game.activated.connect(func():
		if "arcade_solo" in game: game.arcade_solo = false
		view.hide()
		_update())
	match_game.finished.connect(func(): _update())
	return true

func _host() -> void:
	if not _prepare(): return
	var joining = match_game
	if not await joining.host() and is_instance_valid(joining) and match_game == joining:
		var note: String = joining.status
		_clean_match(false)
		status_text.text = note
	_update_if_active()

func _join() -> void:
	if not _prepare(): return
	var joining = match_game
	if not await joining.join(invite_input.text) and is_instance_valid(joining) and match_game == joining:
		var note: String = joining.status
		_clean_match(false)
		status_text.text = note
	_update_if_active()

func _update_if_active() -> void:
	if is_instance_valid(match_game): _update()

func _scan() -> void:
	if bridge != null: bridge.scan_qr()
	else: status_text.text = "Use the Android camera scanner or paste the full invite link."

func _read_screenshot() -> void:
	if bridge != null: bridge.pick_qr()
	else: status_text.text = "Use the Android screenshot picker or paste the full invite link."

func _incoming(link: String) -> void:
	if link.is_empty(): return
	var bits := TSInvite.parse(link)
	if bits.is_empty() or bits.game != Match.GAME or not TSInvite.valid_key(bits.key):
		if view.visible: status_text.text = "That QR does not contain a Touch Fairways invite."
		return
	if game.g.state not in [game.Round.AIM, game.Round.HOLED, game.Round.ROUND_DONE]:
		pending_link = link
		return
	pending_link = ""
	view.show()
	invite_input.text = link
	status_text.text = "Invite read. Tap Join Link to confirm."

func _copy() -> void:
	if invite_text == "": status_text.text = "Create a match first."; return
	DisplayServer.clipboard_set(invite_text)
	status_text.text = "Private invite link copied."

func _share() -> void:
	if invite_text == "": status_text.text = "Create a match first."; return
	if bridge != null: bridge.share_qr(invite_text)
	else: _copy()

func update(dt: float) -> void:
	if is_instance_valid(match_game): match_game.update(dt)
	_poll_media += dt
	if _poll_media >= 0.7:
		_poll_media = 0.0
		if bridge != null: _incoming(bridge.take_invite())
		if not pending_link.is_empty(): _incoming(pending_link)

func _leave() -> void:
	_clean_match(true)
	_update()

func _clean_match(restart: bool) -> void:
	if is_instance_valid(match_game): match_game.leave()
	match_game = null
	invite_text = ""
	_rendered_invite = ""
	qr.texture = null
	if restart:
		if game.g.has_method("clear_shared_conditions"): game.g.clear_shared_conditions()
		game.g.new_round()
		if "arcade_solo" in game: game.arcade_solo = true

func input_blocked(at: Vector2) -> bool:
	return view.visible or BUTTON_RECT.has_point(at)

func can_shoot() -> bool:
	return not is_instance_valid(match_game) or match_game.can_shoot()

func notify_contact() -> void:
	if is_instance_valid(match_game): match_game.mark_contact()

func has_match() -> bool:
	return is_instance_valid(match_game) and match_game.active

func intercept_swing() -> bool:
	if not has_match(): return not can_shoot()
	if game.g.state == game.Round.ROUND_DONE and match_game.local_done and match_game.remote_done:
		_clean_match(true)
		_update()
		return true
	return not can_shoot()

func other_spot() -> Dictionary:
	if not has_match(): return {}
	if match_game.remote_done: return {}
	return {"ball": match_game.other_ball, "count": match_game.remote_strokes}

func _scores() -> Dictionary:
	var mine := 0
	for strokes: int in game.g.scores: mine += strokes
	var peer := 0
	for strokes: int in match_game.remote_scores: peer += strokes
	return {"label":"Tied" if mine == peer else ("You win" if mine < peer else "Peer wins"), "mine":mine, "peer":peer}
