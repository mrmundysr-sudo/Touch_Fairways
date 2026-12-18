class_name TSRoom
extends Node
## Touch Share room client: a private two-player room on the shared relay. Game-agnostic: it moves opaque strings
## between the two players and knows nothing about chess, moves or characters.
##
## Life cycle:   host: create() -> (friend joins) -> messages        guest: peek() -> join() -> messages
## Reliability:  the long-poll loop reconnects forever with back-off; the cursor + relay epoch make polling safe across
##               dropped responses and relay restarts; credentials() / restore() let a game resume after the app was killed.
## Privacy:      the relay only ever sees the strings you send, for at most a few minutes (see docs/TOUCH_SHARE.md).
##
## States (state_changed): idle, waiting (host, no friend yet), connected, reconnecting, closed, expired

signal state_changed(state: String)
signal peer_joined
signal message_received(data: String)
signal failed(reason: String)             ## no_such_room | incompatible | room_full | rate_limited | unavailable

var game_id := ""
var proto := 1
var server := ""
var role := ""                            ## host | guest
var code := ""
var key := ""
var epoch := ""
var cursor := 0
var state := "idle"
var peer_present := false
var poll_wait_s := 20
var request_timeout_s := 30.0
var test_mode := false
var request_count := 0                   ## HTTP requests this room object has made (create, join, poll, send, drain...)
var autopoll := true                     ## false: the owner decides when to poll (set_polling), e.g. while a WebSocket carries the traffic
var _paused := false
var _stop := false
var _polling := false
var _poll_http: HTTPRequest
var _fail_streak := 0

static func is_retryable(status: int) -> bool:
	return status == 0 or status == 429 or status >= 500

func _init(game: String = "", protocol_version: int = 1) -> void:
	game_id = game; proto = protocol_version

func _set_state(s: String) -> void:
	if s == state: return
	state = s
	state_changed.emit(s)

# ------------------------------------------------------------------ HTTP
func _req(method: int, path: String, body: Dictionary = {}, headers: Array = [], timeout: float = -1.0) -> Dictionary:
	request_count += 1
	var h := HTTPRequest.new()
	h.timeout = request_timeout_s if timeout < 0 else timeout
	add_child(h)
	if path.contains("/recv"): _poll_http = h
	var hdrs := PackedStringArray(["Content-Type: application/json"] + headers)
	var err := h.request(server.rstrip("/") + path, hdrs, method, JSON.stringify(body) if method == HTTPClient.METHOD_POST else "")
	if err != OK:
		h.queue_free(); return {"status": 0, "body": {}}
	var r = await h.request_completed
	if is_instance_valid(h): h.queue_free()
	var parsed = JSON.parse_string((r[3] as PackedByteArray).get_string_from_utf8())
	var st := int(r[1]) if r[0] == HTTPRequest.RESULT_SUCCESS else 0
	return {"status": st, "body": parsed if parsed is Dictionary else {}}

static func reason_for(status: int, body: Dictionary) -> String:
	var e := str(body.get("error", ""))
	if status == 404: return "no_such_room"
	if e in ["incompatible", "room_full"]: return e
	if status == 429: return "rate_limited"
	if status == 400 or status == 413: return "bad_request"
	return "unavailable"

# ------------------------------------------------------------------ host / guest entry points
func create(server_url: String) -> bool:
	server = server_url; role = "host"
	var r := await _req(HTTPClient.METHOD_POST, "/v2/rooms", {"game": game_id, "proto": proto})
	if r["status"] != 201:
		failed.emit(reason_for(r["status"], r["body"])); return false
	code = str(r["body"]["code"]); key = str(r["body"]["hostKey"]); epoch = str(r["body"].get("epoch", ""))
	cursor = 0
	_set_state("waiting")
	if autopoll: _poll_loop()
	return true

## Checks an invitation without taking the seat. Returns "" when joinable, else a failure reason.
func peek(server_url: String, room_code: String) -> String:
	server = server_url
	var r := await _req(HTTPClient.METHOD_GET, "/v2/rooms/%s?game=%s&proto=%d" % [room_code, game_id, proto])
	if r["status"] == 200: return ""
	return reason_for(r["status"], r["body"])

## True when the relay answers (used for the friendly "ready / can't reach" indicator).
func ping(server_url: String) -> bool:
	server = server_url
	var r := await _req(HTTPClient.METHOD_GET, "/v2/health", {}, [], 8.0)
	return r["status"] == 200 and int(r["body"].get("api", 0)) == 2

func join(server_url: String, room_code: String) -> bool:
	server = server_url; role = "guest"; code = room_code
	var r := await _req(HTTPClient.METHOD_POST, "/v2/rooms/%s/join" % code, {"game": game_id, "proto": proto})
	if r["status"] != 200:
		failed.emit(reason_for(r["status"], r["body"])); return false
	key = str(r["body"]["guestKey"]); epoch = str(r["body"].get("epoch", "")); cursor = 0
	peer_present = true
	_set_state("connected")
	if autopoll: _poll_loop()
	return true

# ------------------------------------------------------------------ resume
func credentials() -> Dictionary:
	return {"server": server, "role": role, "code": code, "key": key, "epoch": epoch, "cursor": cursor, "game": game_id, "proto": proto}

## Re-attach to a room from saved credentials (after backgrounding, a crash or a restart).
func restore(c: Dictionary) -> bool:
	if str(c.get("code", "")) == "" or str(c.get("key", "")) == "" or str(c.get("server", "")) == "": return false
	if str(c.get("game", game_id)) != game_id: return false
	server = str(c["server"]); role = str(c.get("role", "guest")); code = str(c["code"]); key = str(c["key"])
	epoch = str(c.get("epoch", "")); cursor = int(c.get("cursor", 0))
	_set_state("reconnecting" if autopoll else "waiting")
	if autopoll: _poll_loop()
	return true

# ------------------------------------------------------------------ sending
## One attempt per call; returns true when the relay accepted the message. Retries are the caller's policy.
func send_once(data: String) -> bool:
	if code == "" or key == "": return false
	var r := await _req(HTTPClient.METHOD_POST, "/v2/rooms/%s/send" % code, {"data": data}, ["X-Key: " + key], 8.0)
	if r["status"] == 200: return true
	if r["status"] == 404 or r["status"] == 403: _expired()
	return false

## Fire-and-forget with a couple of quick retries; delivery is judged by the game's own acknowledgement.
func send(data: String) -> void:
	for attempt in 3:
		if _stop: return
		if await send_once(data): return
		if state == "expired" or state == "closed": return
		await get_tree().create_timer(0.4 * (attempt + 1)).timeout

# ------------------------------------------------------------------ polling
func _poll_loop() -> void:
	if _polling: return
	_polling = true
	var backoff := 1.0
	var quick := true                       # first poll after (re)connecting returns immediately so the state is known at once
	while not _stop and is_inside_tree():
		if _paused:
			await get_tree().create_timer(0.25).timeout; continue
		var r := await _req(HTTPClient.METHOD_GET, "/v2/rooms/%s/recv?after=%d&wait=%d&epoch=%s" % [code, cursor, 0 if quick else poll_wait_s, epoch], {}, ["X-Key: " + key], poll_wait_s + 12.0)
		if _stop or not is_inside_tree(): break
		if _paused: continue
		var st: int = r["status"]
		if st == 200:
			_fail_streak = 0; backoff = 1.0; quick = false
			var b: Dictionary = r["body"]
			var ne := str(b.get("epoch", epoch))
			if ne != epoch: epoch = ne; cursor = 0          # the relay restarted: its message numbers begin again
			var present: bool = bool(b.get("peer", false))
			_set_state("connected" if (role == "guest" or present) else "waiting")
			if role == "host" and present and not peer_present: peer_joined.emit()
			peer_present = present
			for m in b.get("messages", []):
				cursor = maxi(cursor, int(m["id"]))
				message_received.emit(str(m["data"]))
			if b.get("messages", []).is_empty() and poll_wait_s <= 0:
				await get_tree().create_timer(0.2).timeout
		elif st == 404 or st == 403:
			_expired(); break
		else:
			_fail_streak += 1; quick = true
			_set_state("reconnecting")
			await get_tree().create_timer(backoff).timeout
			backoff = minf(backoff * 2.0, 15.0)
	_polling = false

func _expired() -> void:
	if state == "expired": return
	_stop = true
	_set_state("expired")
	failed.emit("no_such_room")

# ------------------------------------------------------------------ app lifecycle
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED: pause_polling()
	elif what == NOTIFICATION_APPLICATION_RESUMED: resume_polling()

## Stop polling while the app is in the background (saves battery and requests); the room stays open on the relay.
func pause_polling() -> void:
	_paused = true          # the in-flight poll is allowed to finish; its answer is ignored (the cursor has not moved, nothing is lost)

func resume_polling() -> void:
	if not _paused: return
	_paused = false
	_set_state("reconnecting")
	if not _polling and not _stop and code != "": _poll_loop()

## Start or stop the HTTP long-poll loop (only meaningful with autopoll = false).
func set_polling(on: bool) -> void:
	if on:
		_paused = false
		if not _polling and not _stop and code != "": _poll_loop()
	else:
		_paused = true

## One immediate fetch of anything waiting in our mailbox (messages sent while our socket was down), no long wait.
func drain_once() -> void:
	if code == "" or key == "" or _stop or _polling: return
	var r := await _req(HTTPClient.METHOD_GET, "/v2/rooms/%s/recv?after=%d&wait=0&epoch=%s" % [code, cursor, epoch], {}, ["X-Key: " + key], 10.0)
	if r["status"] == 404 or r["status"] == 403: _expired(); return
	if r["status"] != 200: return
	var b: Dictionary = r["body"]
	var ne := str(b.get("epoch", epoch))
	if ne != epoch: epoch = ne; cursor = 0
	for m in b.get("messages", []):
		cursor = maxi(cursor, int(m["id"]))
		message_received.emit(str(m["data"]))

## Leave without closing the room on the relay (the game can be resumed later).
func detach() -> void:
	_stop = true
	if is_instance_valid(_poll_http): _poll_http.cancel_request()
	_set_state("closed")

## Leave and delete the room (host) / free the seat (guest). Used when a game is finished or abandoned.
func close_room() -> void:
	var c := code; var k := key; var s := server
	detach()
	if c == "" or k == "" or s == "": return
	var h := HTTPRequest.new(); h.timeout = 8.0
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null: return
	tree.root.add_child(h)
	h.request_completed.connect(func(_a, _b, _c, _d): h.queue_free())
	h.request(s.rstrip("/") + "/v2/rooms/%s" % c, PackedStringArray(["X-Key: " + k]), HTTPClient.METHOD_DELETE)
