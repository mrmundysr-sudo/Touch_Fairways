extends RefCounted

const PALETTE := {
	"Out of bounds": Color("#777670"),
	"Rough": Color("#a4a39a"),
	"Fairway": Color("#dedcd1"),
	"Green": Color("#a6cf43"),
	"Water": Color("#246fa7"),
	"Bunker": Color("#eee5cc"),
}

static func paint(hole, bounds: Rect2, origin: Vector2, scale: Vector2) -> ImageTexture:
	# Shade each pixel from the same lie classifier used when the ball lands.
	var resolution := 2
	var pixels := Vector2i(bounds.size * resolution)
	var paper := Image.create_empty(pixels.x, pixels.y, false, Image.FORMAT_RGB8)
	var lie_names := PALETTE.keys()
	var lie_mask := PackedByteArray()
	lie_mask.resize(pixels.x * pixels.y)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4903 + hole.hole_index
	for y in range(pixels.y):
		for x in range(pixels.x):
			var pixel := Vector2(x, y) / resolution
			var world := (bounds.position + pixel - origin) / scale
			var lie: String = hole.surface(world)
			lie_mask[y * pixels.x + x] = lie_names.find(lie)
			var base: Color = PALETTE[lie]
			var grain := rng.randf_range(-0.085, 0.085)
			var contour := sin(pixel.y * 1.2 + sin(pixel.x * 0.075) * 3.0)
			paper.set_pixel(x, y, shade(base, grain + contour * 0.026))
	var paper_rect := Rect2i(Vector2i.ZERO, pixels)
	for i in range(12500):
		var start := Vector2(rng.randi_range(0, pixels.x - 1), rng.randi_range(0, pixels.y - 1))
		var lie := lie_mask[int(start.y) * pixels.x + int(start.x)]
		var slope := 0.13 if lie_names[lie] == "Water" else 0.49
		var length := rng.randi_range(4, 20)
		var strength := rng.randf_range(-0.27, 0.12)
		for dx in range(length):
			var p := Vector2i(start + Vector2(dx, -dx * slope + sin(dx * 0.22)))
			if not paper_rect.has_point(p):
				break
			if lie_mask[p.y * pixels.x + p.x] != lie:
				break
			paper.set_pixelv(p, shade(paper.get_pixelv(p), strength))
	return ImageTexture.create_from_image(paper)

static func shade(color: Color, amount: float) -> Color:
	return color.lightened(amount) if amount >= 0.0 else color.darkened(-amount)

static func pine(canvas: CanvasItem, foot: Vector2, height: float, lean: float, tone: float) -> void:
	var tip := foot + Vector2(lean, -height)
	var trunk := Color("#323531").lightened(tone)
	canvas.draw_line(foot, tip, trunk, maxf(1.0, height * 0.08), true)
	for tier in range(6):
		var depth := float(tier) / 6.0
		var joint := tip.lerp(foot, depth + 0.09)
		var reach := height * (0.10 + depth * 0.24)
		var skirt := reach * 0.58
		var left := joint + Vector2(-reach, skirt)
		var right := joint + Vector2(reach * 0.86, skirt * 0.92)
		var notch := joint + Vector2(-reach * 0.25, skirt * 0.82)
		canvas.draw_colored_polygon(PackedVector2Array([
			joint - Vector2(0, height * 0.08), left, notch, right
		]), trunk)
		for needle in range(1, 4):
			var branch := joint.lerp(left, needle * 0.23)
			canvas.draw_line(branch, branch + Vector2(-reach * 0.34, reach * 0.28),
				trunk, 0.85, true)
		canvas.draw_line(joint, joint.lerp(right, 0.76), Color("#e4e1d4"),
			0.65, true)
