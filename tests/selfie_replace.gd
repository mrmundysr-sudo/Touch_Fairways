extends SceneTree
const Game = preload("res://main.tscn")
const Example = preload("res://art/avatars/example-0.webp")
const Replacement = preload("res://art/avatars/example-1.webp")

class MediaFixture:
	extends RefCounted
	var action := ""
	func take_selfie() -> void:
		action = "camera"
	func pick_selfie() -> void:
		action = "import"

func _initialize() -> void:
	verify.call_deferred()

func settle() -> void:
	await process_frame
	await process_frame

func tap(at: Vector2) -> void:
	for down in [true,false]:
		var event := InputEventScreenTouch.new()
		event.index = 2
		event.pressed = down
		event.position = at
		root.push_input(event,true)

func find_button(parent: Node, caption: String) -> Button:
	for child: Node in parent.get_children():
		if child is Button and child.text == caption:
			return child
		var found := find_button(child,caption)
		if found != null:
			return found
	return null

func verify() -> void:
	var path := "user://replacement-fixture.png"
	assert(Replacement.get_image().save_png(path) == OK)
	var game := Game.instantiate()
	root.add_child(game)
	var s = game.golfer_setup
	var look = game.golfer_look
	s.open()
	for slot: int in [0,1,-1]:
		s._set_slot(slot)
		s.photo = Example.get_image()
		s.shift_x = 0.5 + slot * 0.1
		s._make_ink()
	s._save()
	var before := {}
	for slot: int in [0,1,-1]:
		before[slot] = FileAccess.get_sha256(look.portrait_path(slot))
	s.open()
	s._show_ink_preview()
	var media := MediaFixture.new()
	s.media = media
	await settle()
	tap(s.tone_preview[2].get_global_rect().get_center())
	await settle()
	tap(find_button(s.tray,"Take new selfie").get_global_rect().get_center())
	assert(media.action == "camera" and s.media_slot == -1)
	s._on_camera_result(path)
	await settle()
	assert(s.state == "crop" and s.slot == -1)
	find_button(s.tray,"Back").pressed.emit()
	await settle()
	assert(s.state == "preview" and s.slot == -1 and s.edits.is_empty())
	tap(s.tone_preview[1].get_global_rect().get_center())
	await settle()
	tap(find_button(s.tray,"Import photo").get_global_rect().get_center())
	assert(media.action == "import" and s.media_slot == 1)
	# Simulate an asynchronous picker result: it belongs to the original slot.
	tap(s.tone_preview[0].get_global_rect().get_center())
	await settle()
	s._on_camera_result(path)
	await settle()
	assert(s.state == "crop" and s.slot == 1)
	find_button(s.tray,"Preview all three expressions").pressed.emit()
	await settle()
	assert(s.state == "preview" and s.edits.size() == 1 and s.edits.has(1))
	assert(FileAccess.get_sha256(look.portrait_path(1)) == before[1])
	assert(s.content.get_global_rect().end.x <= 912)
	tap(find_button(s.tray,"✓  Keep all").get_global_rect().get_center())
	assert(not s.visible)
	game.free()
	game = Game.instantiate()
	root.add_child(game)
	look = game.golfer_look
	for slot: int in [0,1,-1]:
		assert((FileAccess.get_sha256(look.portrait_path(slot)) != before[slot]) == (slot == 1))
	print("Camera/import from populated preview, crop back, selected slot pinning and saving only replacement passed.")
	quit()
