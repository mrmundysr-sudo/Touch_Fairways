extends RefCounted
## Shared artwork-authored terrain helpers. Tree footprints are ground-plane
## ellipses, not the height of branches drawn against the paper sky.

static func canopy_at(at: Vector2, stands: Array, excluded := -1) -> Vector2:
	var best := Vector2.ZERO
	for index in stands.size():
		if index == excluded:
			continue
		var stand: Array = stands[index]
		var delta: Vector2 = (at - stand[0]) / stand[1]
		var radius := delta.length()
		if radius >= 1.0:
			continue
		var density := 1.0 - radius * radius
		var candidate := Vector2(float(stand[2]), density)
		if candidate.y > best.y:
			best = candidate
	return best

static func edge_distance(at: Vector2, region: PackedVector2Array) -> float:
	var nearest := INF
	for i in region.size():
		var edge := Geometry2D.get_closest_point_to_segment(at, region[i], region[(i + 1) % region.size()])
		nearest = minf(nearest, at.distance_to(edge))
	return nearest
