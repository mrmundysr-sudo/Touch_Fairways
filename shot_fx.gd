extends RefCounted
## Draw only within the course viewport; feedback never alters game state.
const IVORY := Color("#f6e6c3")
const COPPER := Color("#d68e63")
const WATER := Color("#83c8ee")
const CREAM := Color("#f2dec3")
var kind: StringName
var impact_world := Vector2.ZERO
var impact_time := -100.0

func impact(type: StringName, where: Vector2, now: float) -> void:
	kind = type
	impact_world = where
	impact_time = now

func clear() -> void:
	impact_time = -100.0

func trail(game: Node2D, bounds: Rect2) -> void:
	var g = game.g
	if g.state not in [g.FLIGHT, g.ROLL]:
		return
	var airborne: bool = g.state == g.FLIGHT
	var tint := COPPER if g.shot_contact in [&"hook", &"slice"] else IVORY
	var tip: Vector2 = g.ball
	var start: Vector2 = g.roll_start
	var travel: float = g.flight_progress() if airborne else 0.0
	for i in range(1, 23):
		var progress := float(i) / 23.0
		var p: Vector2
		if airborne:
			var sample: Vector3 = g.sample_flight(travel * progress)
			p = game.world(Vector2(sample.x,sample.y)) - Vector2(0, minf(34, sample.z * 0.84))
		else:
			p = game.world(start.lerp(tip, progress))
		if bounds.grow(-5).has_point(p):
			game.draw_circle(p, 0.65 + 1.1 * progress, Color(tint, lerpf(0.13, 0.8, progress)))

func draw_impact(game: Node2D, bounds: Rect2) -> void:
	var dt: float = game.clock - impact_time
	var longer := kind in [&"ace", &"chip_in", &"eagle", &"birdie"]
	var duration := 1.1 if longer else 0.80
	if dt < 0 or dt >= duration:
		return
	var p: Vector2 = game.world(impact_world)
	if not bounds.grow(-22).has_point(p):
		return
	var u := dt / duration
	var fade: float = smoothstep(1.0, 0.33, u)
	if kind == &"water":
		for j in 2:
			_etch_ring(game, bounds, p, 3 + 14 * u + j * 3.0, fade * (0.82 - j * 0.25), WATER)
		for i in 8:
			var side := (-1.0 if i % 2 else 1.0)
			var dest := p + Vector2(side * u * (4 + i * 1.5), -sin(u * PI) * (6 + i * 2))
			game.draw_line(dest, dest + Vector2(side * 2.0, 2.5), Color(WATER, fade * 0.84), 1.35, true)
	elif kind == &"bunker":
		for i in 8:
			var d := Vector2(cos(i * 2.4) * (3 + u * 12), -absf(sin(i * 2.4) * u * 14) - 2)
			game.draw_arc(p + d, 1.5 + u * 3.2, 3.1, 5.8, 8, Color(CREAM, fade * 0.80), 1.4, true)
			game.draw_line(p + d, p + d + Vector2(2.0, -1.6), Color(CREAM.darkened(0.26), fade), 0.8, true)
	elif kind == &"tree":
		for i in 9:
			var direction := Vector2(cos(i*2.39), sin(i*2.39))
			var offset := direction * (3 + 15*u) + Vector2(0,7*u*u)
			game.draw_line(p+offset, p+offset+direction*3.8, Color(Color("#bed08d"),fade*0.84),1.3,true)
	elif longer:
		for i in 12:
			var dir := Vector2.RIGHT.rotated(i * TAU / 12.0)
			var start := p + dir * (8 + u * 10)
			var end := p + dir * (14 + u * 16)
			if bounds.has_point(start) and bounds.has_point(end):
				game.draw_line(start, end, Color(IVORY, fade), 1.6 if i % 3 == 0 else 0.9, true)

func _etch_ring(game: Node2D, bounds: Rect2, p: Vector2, radius: float, alpha: float, tint: Color) -> void:
	for i in 20:
		var a := i * TAU / 20.0
		var b := (i + 0.76) * TAU / 20.0
		var q := p + Vector2(cos(a), sin(a) * 0.55) * radius
		var r := p + Vector2(cos(b), sin(b) * 0.55) * radius
		if bounds.has_point(q) and bounds.has_point(r) and game.g.surface(game.screen_to_world(q)) == "Water" and game.g.surface(game.screen_to_world(r)) == "Water":
			game.draw_line(q, r, Color(tint, alpha), 1.3, true)
