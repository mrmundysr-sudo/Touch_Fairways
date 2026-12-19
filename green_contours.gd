extends RefCounted
## Coordinates are yards, +X screen-right / +Y screen-down. Each field is
## the local downhill gradient used for BOTH green-read slope indicators
## and putting physics so what you read on the green is what the ball breaks.
static func downhill(index: int, from_pin: Vector2) -> Vector2:
	match index:
		0:
			# Pine Bend: steady left-to-right fall with gentle crown near back edge.
			return Vector2(0.56, -0.08) + from_pin * 0.008
		1:
			# Mirror Pond: slopes right and toward the water front-right.
			return Vector2(0.72, 0.44) + from_pin * 0.005
		2:
			# Copper Ridge: upper tier sheds sharply toward the step 5 yd above the cup.
			var step := exp(-pow((from_pin.y + 5.0) / 3.5, 2.0))
			return Vector2(-0.24, 0.14 + 1.05 * step)
		3:
			# Alder Crossing: right-to-left break tilting toward the front apron.
			return Vector2(-0.44, 0.50) + from_pin * 0.005
		4:
			# Quarry Shelf: pronounced shelf tilting left and forward.
			return Vector2(-0.62, 0.24) + from_pin * 0.010
		5:
			# Hemlock Fork: back-to-front crown breaking right and away from pin.
			return Vector2(0.36, -0.52) + from_pin * 0.008
		6:
			# Pinewater Isle: island crown falling off left and front.
			return Vector2(-0.38, 0.42) + from_pin * 0.008
		7:
			# Cedar Run: gentle S-tilt breaking right and slightly up-slope.
			return Vector2(0.46, -0.26) + from_pin * 0.007
		8:
			# Gale Bluff: coastal tilt breaking right and forward.
			return Vector2(0.48, 0.34) + from_pin * 0.006
		9:
			# Crater Shelf: subtle bowl rim feeding toward the front-left hollow.
			var rim := exp(-pow((from_pin.x - 4.0) / 5.0, 2.0))
			return Vector2(-0.42 - 0.32 * rim, 0.34) + from_pin * 0.006
		10:
			# Stonebridge Crossing: spine ridge falling left-front to right-back.
			return Vector2(0.54, 0.30) + Vector2(from_pin.y * 0.012, -from_pin.x * 0.008)
		11:
			# Open Water: exposed peninsula green shedding right toward the bay.
			return Vector2(0.64, -0.22) + from_pin * 0.009
		12:
			# Sandstone Divide: two-tier desert shelf with a mid-green ridge.
			var ridge := exp(-pow((from_pin.y + 3.0) / 3.8, 2.0))
			return Vector2(-0.34, 0.20 + 0.68 * ridge)
		13:
			# Downlook Ridge: steady downhill front-to-back fall with right break.
			return Vector2(0.40, 0.56) + from_pin * 0.005
		14:
			# Needle Gate: narrow canyon green tilting right-to-left.
			return Vector2(-0.58, 0.18) + from_pin * 0.008
		15:
			# Catch Basin: natural amphitheater bowl gathering toward the basin floor.
			var from_floor := from_pin + Vector2(10.9, 4.0)
			return (-from_floor * 0.026).limit_length(1.15)
		16:
			# Switchback Shelf: terraced ledge breaking left and slightly back.
			var ledge := exp(-pow((from_pin.x + 3.5) / 4.2, 2.0))
			return Vector2(-0.46 - 0.30 * ledge, -0.30) + from_pin * 0.006
		17:
			# Final Carry: championship closer with a firm right-and-front break.
			return Vector2(0.58, 0.40) + from_pin * 0.008
	return Vector2.ZERO

static func grade_percent(slope: Vector2) -> float:
	return slope.length() * 3.8
