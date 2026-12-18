extends RefCounted
const SIZE := 320

static func crop(photo: Image, zoom: float, x: float, y: float) -> Image:
	var side := maxi(1, roundi(mini(photo.get_width(), photo.get_height()) / maxf(0.5,zoom)))
	side = mini(side, mini(photo.get_width(), photo.get_height()))
	var pos := Vector2i(roundi((photo.get_width() - side) * x), roundi((photo.get_height() - side) * y))
	var part := photo.get_region(Rect2i(pos, Vector2i(side, side)))
	part.resize(SIZE, SIZE, Image.INTERPOLATE_LANCZOS)
	return part

static func suggested_tone(part: Image) -> float:
	var luma := 0.0
	var counter := 0
	for y in range(113, 195, 7):
		for x in range(75, 245, 8):
			var c := part.get_pixel(x, y)
			if c.r > c.g * 1.04 and c.g > c.b * 0.96:
				luma += c.get_luminance()
				counter += 1
	return clampf((luma / maxf(counter, 1.0) - 0.66) * 0.62, -0.35, 0.27) if counter > 0 else 0.0

static func _lum(p: Image, x: int, y: int) -> float:
	return p.get_pixel(clampi(x,0,SIZE-1), clampi(y,0,SIZE-1)).get_luminance()

static func render(part: Image) -> Image:
	var result := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGB8)
	for y in SIZE:
		for x in SIZE:
			var f := Vector2((x + 0.5) / SIZE, (y + 0.5) / SIZE)
			var dx := absf(f.x - 0.50)
			# Warp the crop to the aperture. This holds eye and chin positions so
			# the mask can cover scalp/background without cropping a beard.
			var src := Vector2(0.50 + (f.x - 0.50) * 0.83, 0.055 + f.y * 0.88)
			var xx := clampi(roundi(src.x * SIZE),0,SIZE-1)
			var yy := clampi(roundi(src.y * SIZE),0,SIZE-1)
			var orig := part.get_pixel(xx,yy)
			var l := orig.get_luminance()
			var edge := absf(_lum(part,xx+2,yy) - _lum(part,xx-2,yy)) + absf(_lum(part,xx,yy+2) - _lum(part,xx,yy-2))
			var tone := lerpf(l, floorf(l * 18.0) / 18.0, 0.42)
			tone -= minf(edge * 0.50, 0.22)
			if tone < 0.62 and posmod(x+y*2,7) == 0:
				tone -= (0.62 - tone) * 0.16
			if tone < 0.43 and posmod(x*2-y,9) == 0:
				tone -= (0.47 - tone) * 0.16
			var sepia := Color(tone * 1.08 + 0.06,tone * 0.92 + 0.04,tone * 0.77 + 0.05)
			# The opening in the approved overlay supplies the exact jaw and hairline.
			# Soften edge colors where the portrait aperture overlaps the face.
			var edge_amount := smoothstep(0.35,0.50,dx) * 0.18
			var neutral := Color(l * 1.02 + 0.055,l * 0.91 + 0.03,l * 0.80 + 0.022)
			result.set_pixel(x,y,sepia.lerp(neutral,edge_amount).lerp(orig,0.19).clamp())
	return result
