class_name TSInvite
extends RefCounted
## Invitation links and short room codes. A link carries only the game id and the room code: no server address,
## no key, no personal data. (The room code is a one-time ticket to a private room; see docs/TOUCH_SHARE.md.)
##   https://<landing page>/j.html#<game>/<CODE>      shareable web link; the page opens the app or explains installing
##   <scheme>://j/<game>/<CODE>                        direct app link (scheme registered by the game)

const ALPHABET := "23456789ABCDEFGHJKMNPQRSTUVWXYZ"
const CODE_LEN := 8

## "ABCDEFGH" -> "ABCD-EFGH"
static func format_code(code: String) -> String:
	var c := clean_code(code)
	return c.substr(0, 4) + "-" + c.substr(4) if c.length() == CODE_LEN else c

## Upper-case, drop separators and spaces, and read the letter O as zero (the code alphabet has no O).
static func clean_code(text: String) -> String:
	var out := ""
	for ch in text.to_upper():
		if ch in " \t\r\n-_.‐‑–—  ": continue
		if ch == "O": ch = "0"
		out += ch
	return out

static func valid_code(code: String) -> bool:
	var c := clean_code(code)
	if c.length() != CODE_LEN: return false
	for ch in c:
		if not ALPHABET.contains(ch): return false
	return true

## `key`: optional 16-byte link secret (22 base64url characters). It travels only inside the link the host sends to the guest, never to
## the relay (a URL fragment is not sent to servers), and is mixed into the game secret so the relay cannot read the game.
static func web_link(landing_base: String, game: String, code: String, key: String = "") -> String:
	return "%s#%s/%s%s" % [landing_base, game, clean_code(code), "/" + key if key != "" else ""]

static func app_link(scheme: String, game: String, code: String, key: String = "") -> String:
	return "%s://j/%s/%s%s" % [scheme, game, clean_code(code), "/" + key if key != "" else ""]

static func valid_key(k: String) -> bool:
	if k.length() != 22: return false
	for ch in k:
		if not (ch in "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"): return false
	return true

## Accepts a web link, an app link, or a bare code. Returns {game, code} (game "" for a bare code) or {}.
static func parse(text: String) -> Dictionary:
	var s := text.strip_edges()
	if s == "" or s.length() > 300: return {}
	var body := s
	var h := s.find("#")
	if h >= 0 and (s.begins_with("http://") or s.begins_with("https://")):
		if not s.substr(0, h).ends_with("/j.html"): return {}
		body = s.substr(h + 1)
	elif s.contains("://j/"):
		body = s.substr(s.find("://j/") + 5)
	elif s.contains("://"):
		return {}
	var parts := body.split("/", false)
	var game := ""
	var code := body
	var key := ""
	if parts.size() == 3: game = parts[0]; code = parts[1]; key = parts[2]
	elif parts.size() == 2: game = parts[0]; code = parts[1]
	elif parts.size() != 1: return {}
	if game != "" and not _valid_game(game): return {}
	if not valid_code(code): return {}
	if key != "" and not valid_key(key): return {}
	return {"game": game, "code": clean_code(code), "key": key}

static func _valid_game(g: String) -> bool:
	if g.length() < 2 or g.length() > 31: return false
	for ch in g:
		if not (ch in "abcdefghijklmnopqrstuvwxyz0123456789-"): return false
	return true
