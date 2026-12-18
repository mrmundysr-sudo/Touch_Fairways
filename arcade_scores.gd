extends RefCounted
## A local score table. Round keys distinguish hole sets as well as length;
## old preferences are stored separately and are not migrated or rewritten.
const PATH := "user://fairways-arcade.cfg"
const LIMIT := 10
var boards := {}
var path := PATH

func read() -> void:
	boards.clear()
	var cfg := ConfigFile.new()
	if cfg.load(path) != OK:
		return
	for key in cfg.get_section_keys("boards"):
		var rows = cfg.get_value("boards", key, [])
		if not rows is Array:
			continue
		var valid: Array = []
		for row in rows:
			if row is Dictionary and row.get("strokes") is int and row.get("par") is int and valid_initials(str(row.get("initials", ""))):
				if row.strokes > 0 and row.par > 0:
					valid.append(row)
		valid.sort_custom(func(a, b): return a.strokes < b.strokes or (a.strokes == b.strokes and int(a.get("order", 0)) < int(b.get("order", 0))))
		boards[key] = valid.slice(0, LIMIT)

static func valid_initials(initials: String) -> bool:
	if initials.length() != 3:
		return false
	for i in 3:
		var letter := initials.unicode_at(i)
		if letter < 65 or letter > 90:
			return false
	return true

func rows(key: String) -> Array:
	return boards.get(key, [])

func qualifies(key: String, strokes: int) -> bool:
	var board := rows(key)
	return strokes > 0 and (board.size() < LIMIT or strokes < board.back().strokes)

func post(key: String, initials: String, strokes: int, par: int) -> Error:
	if not qualifies(key, strokes) or not valid_initials(initials) or par < 1:
		return ERR_INVALID_PARAMETER
	var previous := rows(key)
	var board := previous.duplicate()
	var order := 0
	for row in board:
		order = maxi(order, int(row.get("order", 0)))
	var at := board.size()
	for i in board.size():
		if strokes < board[i].strokes:
			at = i
			break
	board.insert(at, {"initials": initials, "strokes": strokes, "par": par, "order": order + 1})
	boards[key] = board.slice(0, LIMIT)
	var cfg := ConfigFile.new()
	for existing_key in boards:
		cfg.set_value("boards", existing_key, boards[existing_key])
	var temporary := path + ".tmp"
	var result := cfg.save(temporary)
	if result == OK:
		result = DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(path))
	if result != OK:
		boards[key] = previous
	return result
