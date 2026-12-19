extends RefCounted
## Coordinates are yards, +X screen-right / +Y screen-down. Each field is
## the local downhill gradient used for both arrows and putting. Coefficients
## are deliberately modest to preserve the existing arcade pace.
static func downhill(index: int, from_pin: Vector2) -> Vector2:
	match index:
		0: return Vector2(0.50, -0.04) + from_pin * 0.006
		1: return Vector2(0.68, 0.42) + from_pin * 0.004
		2:
			# Upper tier sheds toward the step 5 yd above the cup. The
			# slope peaks at the step and eases on either shoulder.
			var step := exp(-pow((from_pin.y + 5.0) / 3.5, 2.0))
			return Vector2(-0.21, 0.12 + 1.0 * step)
		3: return Vector2(-0.35, 0.48) + from_pin * 0.003
		4: return Vector2(-0.52, 0.20) + from_pin * 0.009
		5: return Vector2(0.27, -0.48) + from_pin * 0.007
		6: return Vector2(-0.30,0.37) + from_pin * 0.006
		7: return Vector2(0.38,-0.22) + from_pin * 0.005
		8: return Vector2(0.36,0.26) + from_pin * 0.004
		15:
			var from_floor := from_pin + Vector2(10.9, 4.0)
			return (-from_floor * 0.022).limit_length(1.15)
	return Vector2.ZERO
