extends RefCounted
## These effects are cosmetic and deliberately independent of multiplayer
## weather's deterministic seed. They never tint the meter/HUD or alter lie.
const Conditions = preload("res://weather_conditions.gd")
var _rng := RandomNumberGenerator.new()
var _rain := 0.0
var _cloud := 0.0
var _wind := Vector2.ZERO
var _flash_at := -100.0
var _flash_strength := 0.0
var _next_flash := 9.0
var _thunder_at := -1.0
var _next_bird := 5.0
var _bird_at := -100.0
var _bird_right := false
var _bird_y := 0.20
var _bird_count := 2

func _init() -> void:
	_rng.randomize()
	_next_bird = _rng.randf_range(4.0, 10.0)
	_next_flash = _rng.randf_range(7.0, 13.0)

func tick(game: Node2D, dt: float) -> bool:
	var now: float = game.clock
	var g = game.g
	_cloud = move_toward(_cloud, Conditions.CLOUD[g.weather.kind], dt * 0.039)
	_rain = move_toward(_rain, Conditions.RAIN[g.weather.kind], dt * 0.30)
	_wind = _wind.lerp(g.wind(), minf(dt * 2.4, 1.0))
	if g.weather.kind == Conditions.STORM and now >= _next_flash:
		_flash_at = now
		_next_flash = now + _rng.randf_range(16.0, 38.0)
		_flash_strength = 0.19 if g.state == g.AIM else 0.045
		_thunder_at = now + _rng.randf_range(1.3, 2.9)
	elif g.weather.kind != Conditions.STORM:
		_next_flash = maxf(_next_flash, now + 4.0)
	if now >= _next_bird:
		_bird_at = now
		_next_bird = now + _rng.randf_range(13.0, 35.0)
		_bird_y = _rng.randf_range(0.12, 0.4)
		_bird_right = _rng.randi_range(0, 1) == 1
		_bird_count = _rng.randi_range(1, 4)
	if _thunder_at >= 0.0 and now >= _thunder_at:
		_thunder_at = -1.0
		return true
	return false

func draw_weather(game: Node2D, bounds: Rect2) -> void:
	var now: float = game.clock
	if _cloud > 0.002:
		game.draw_rect(bounds, Color(0.09, 0.135, 0.20, _cloud))
	var since := now - _flash_at
	if since >= 0 and since < 0.26:
		var strength := minf(_flash_strength, 0.045) if game.g.state != game.g.AIM else _flash_strength
		var brightness := (1.0 - since / 0.26) * strength
		game.draw_rect(bounds, Color(0.80, 0.86, 0.98, brightness))
		if strength > 0.10 and since < 0.11:
			var upper := bounds.position + Vector2(bounds.size.x * 0.72, 0)
			var bolt := PackedVector2Array([upper, upper + Vector2(-10, 8), upper + Vector2(-3, 8), upper + Vector2(-17, 18)])
			game.draw_polyline(bolt, Color(0.94, 0.93, 0.96, brightness * 2.7), 1.5, true)
	if _rain >= 0.04:
		_draw_rain(game, bounds, now)
	_draw_birds(game, bounds, now)

func _draw_rain(game: Node2D, bounds: Rect2, now: float) -> void:
	var speed := 181.0 + 89 * _rain
	var bx := clampf(7.0 + _wind.x * 0.72, -17.0, 20.0)
	var len := 8.0 + 11.0 * _rain
	var pen := Color(0.79, 0.87, 0.96, 0.48 * _rain)
	for i in range(roundi(110 * _rain)):
		var p := bounds.position + Vector2(fposmod(i * 173.7 + now * bx * 14, bounds.size.x), fposmod(i * 67.3 + now * speed, bounds.size.y))
		var tip := p + Vector2(bx, len * (0.71 + (i % 4) * 0.11))
		if bounds.has_point(p) and bounds.has_point(tip):
			# An ink under-stroke keeps rain visible over cream rocks; the
			# blue edge reads over the dark pines without whitening the map.
			game.draw_line(p + Vector2(0.65, 0.0), tip, Color(0.12, 0.18, 0.24, 0.42 * _rain), 1.35, true)
			game.draw_line(p, tip, pen, 0.95, true)
	# Probe at current zoom rather than using a rectangular pond approximation.
	for i in 22:
		# Cache nothing camera-relative: every arc segment follows the real
		# world lie even as the green camera rescales the course.
		var p := bounds.position + Vector2(fposmod(i * 127.77 + 43, bounds.size.x), fposmod(i * 191.12 + 29, bounds.size.y))
		var phase := fposmod(now * 1.9 + i * 0.571, 1.0)
		if game.g.surface(game.screen_to_world(p)) != "Water":
			continue
		var radius := 1.0 + phase * 7.0
		for a in 8:
			var angle := a * TAU / 8.0
			var next := (a + 1) * TAU / 8.0
			var start := p + Vector2(cos(angle), 0.55 * sin(angle)) * radius
			var end := p + Vector2(cos(next), 0.55 * sin(next)) * radius
			if bounds.has_point(start) and bounds.has_point(end) and game.g.surface(game.screen_to_world(start)) == "Water" and game.g.surface(game.screen_to_world(end)) == "Water" and game.g.surface(game.screen_to_world(start.lerp(end, 0.5))) == "Water":
				game.draw_line(start, end, Color(0.75, 0.87, 0.94, (1.0 - phase) * _rain * 0.95), 0.9, true)

func _draw_birds(game: Node2D, bounds: Rect2, now: float) -> void:
	var t := (now - _bird_at) / 7.0
	if t < 0.0 or t > 1.0:
		return
	var face := 1.0 if _bird_right else -1.0
	for i in _bird_count:
		var x := lerpf(bounds.position.x - 20, bounds.end.x + 20, t if _bird_right else 1 - t) - face * i * 17
		var y := bounds.position.y + bounds.size.y * _bird_y + sin(t * 4.0 + i * 0.16) * 14 + 5 * i
		var p := Vector2(x, y)
		if not bounds.grow(-8).has_point(p):
			continue
		var wing := sin(now * 18.0 + i * 0.85) * 2.7 - 0.6
		var sil := PackedVector2Array([p + Vector2(-6, wing), p + Vector2(-3, wing * 0.6 - 1.7), p, p + Vector2(2, wing * 0.6 - 1.2), p + Vector2(5, wing)])
		game.draw_polyline(sil, Color(0.13, 0.14, 0.12, 0.76), 1.25, true)
