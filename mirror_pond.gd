extends RefCounted

const SIZE := Vector2(1805.9, 871.0)
const TEE := Vector2(717.1, 904.7)
const CUP := Vector2(688.5, 259.1)
const PIXELS_PER_YARD := 4.6283

var water := PackedVector2Array([
	Vector2(339.2, 392.2), Vector2(414.1, 370.6), Vector2(536.3, 357.7), Vector2(830.6, 355.3),
	Vector2(949.1, 346.5), Vector2(1087.6, 347.3), Vector2(1055.1, 379.4), Vector2(1130.0, 400.2),
	Vector2(1250.9, 419.5), Vector2(1269.7, 427.5), Vector2(1198.6, 454.8), Vector2(1132.5, 501.3),
	Vector2(1203.5, 521.3), Vector2(1449.2, 552.6), Vector2(1449.2, 641.7), Vector2(1371.9, 697.0),
	Vector2(1282.1, 713.0), Vector2(1238.5, 740.3), Vector2(1143.7, 758.8), Vector2(1076.3, 773.2),
	Vector2(976.6, 794.8), Vector2(833.1, 791.6), Vector2(688.5, 786.8), Vector2(619.9, 770.8),
	Vector2(565.0, 753.9), Vector2(483.9, 734.7), Vector2(410.3, 711.4), Vector2(345.5, 673.7),
	Vector2(278.1, 631.2), Vector2(253.2, 600.7), Vector2(258.2, 571.9), Vector2(219.5, 536.6),
	Vector2(189.6, 517.3), Vector2(183.3, 488.5), Vector2(220.8, 462.8), Vector2(270.6, 448.4),
	Vector2(354.2, 423.5), Vector2(361.7, 411.5)])
var green := PackedVector2Array([
	Vector2(440.3, 261.5), Vector2(464.0, 243.0), Vector2(532.6, 225.4), Vector2(637.3, 217.4),
	Vector2(740.8, 217.4), Vector2(855.6, 230.2), Vector2(914.2, 247.0), Vector2(922.9, 263.9),
	Vector2(893.0, 281.5), Vector2(813.2, 297.6), Vector2(717.1, 304.8), Vector2(586.2, 303.2),
	Vector2(491.4, 290.3), Vector2(447.7, 276.7)])
var sand_left := PackedVector2Array([
	Vector2(321.8, 237.4), Vector2(345.5, 227.0), Vector2(371.7, 226.2), Vector2(406.6, 215.0),
	Vector2(446.5, 215.8), Vector2(472.7, 227.0), Vector2(459.0, 238.2), Vector2(429.0, 241.4),
	Vector2(406.6, 251.8), Vector2(366.7, 253.5), Vector2(335.5, 248.6)])
var sand_right := PackedVector2Array([
	Vector2(886.8, 284.7), Vector2(919.2, 274.3), Vector2(961.6, 267.9), Vector2(946.6, 251.0),
	Vector2(969.1, 237.4), Vector2(1014.0, 239.0), Vector2(1051.4, 254.3), Vector2(1081.3, 256.7),
	Vector2(1103.8, 267.9), Vector2(1107.5, 276.7), Vector2(1076.3, 290.3), Vector2(1025.2, 292.8),
	Vector2(985.3, 304.0), Vector2(934.2, 304.8), Vector2(903.0, 299.2)])
var bailout := PackedVector2Array([
	Vector2(436.5, 275.9), Vector2(456.5, 293.6), Vector2(520.1, 306.4), Vector2(446.5, 326.4),
	Vector2(308.1, 364.9), Vector2(240.7, 405.8), Vector2(174.6, 442.7), Vector2(140.9, 476.4),
	Vector2(149.7, 503.7), Vector2(209.5, 563.9), Vector2(239.5, 612.0), Vector2(294.3, 664.1),
	Vector2(377.9, 707.4), Vector2(470.2, 741.9), Vector2(434.0, 758.0), Vector2(346.7, 741.9),
	Vector2(265.7, 709.8), Vector2(189.6, 667.3), Vector2(144.7, 611.2), Vector2(113.5, 552.6),
	Vector2(66.1, 511.7), Vector2(23.7, 487.7), Vector2(23.7, 455.6), Vector2(57.4, 427.5),
	Vector2(135.9, 391.4), Vector2(222.0, 354.5), Vector2(306.8, 320.0), Vector2(387.9, 304.0)])
var playable := PackedVector2Array([
	Vector2(253.2, 237.4), Vector2(464.0, 198.9), Vector2(773.3, 182.9), Vector2(1081.3, 210.9),
	Vector2(1233.5, 243.0), Vector2(1158.6, 320.8), Vector2(1419.3, 482.8), Vector2(1428.0, 688.2),
	Vector2(1178.6, 801.3), Vector2(974.1, 869.4), Vector2(1037.7, 940.0), Vector2(999.0, 1029.1),
	Vector2(815.7, 1057.9), Vector2(473.9, 1045.9), Vector2(409.1, 945.6), Vector2(353.0, 843.0),
	Vector2(227.0, 766.0), Vector2(135.9, 705.0), Vector2(81.1, 604.0), Vector2(0.0, 506.9),
	Vector2(0.0, 418.7), Vector2(137.2, 357.7), Vector2(180.8, 282.3)])

static func art_to_world(point: Vector2) -> Vector2:
	return (point - TEE) / PIXELS_PER_YARD

static func world_to_art(point: Vector2) -> Vector2:
	return TEE + point * PIXELS_PER_YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, water):
		return "Water"
	if Geometry2D.is_point_in_polygon(at, green):
		return "Green"
	if Geometry2D.is_point_in_polygon(at, sand_left) or Geometry2D.is_point_in_polygon(at, sand_right):
		return "Bunker"
	if Rect2(467, 1059, 223, 141).has_point(at) or Geometry2D.is_point_in_polygon(at, bailout):
		return "Fairway"
	return "Rough" if Geometry2D.is_point_in_polygon(at, playable) else "Out of bounds"


## Traced stand footprints from the approved course illustration.
const TreeTrace = preload("res://course_terrain_trace.gd")
const TREE_STANDS := [[Vector2(104.8, 378.6),Vector2(78.6, 82.6),66.0],
	[Vector2(199.6, 294.4),Vector2(46.1, 46.5),44.0],
	[Vector2(325.5, 174.9),Vector2(68.6, 39.3),58.0],
	[Vector2(1137.4, 210.1),Vector2(72.3, 52.9),59.0],
	[Vector2(1298.3, 393.0),Vector2(51.1, 52.9),57.0],
	[Vector2(1401.9, 399.4),Vector2(63.6, 58.6),65.0],
	[Vector2(1312.1, 640.1),Vector2(52.4, 54.5),54.0],
	[Vector2(101.0, 849.4),Vector2(78.6, 49.7),55.0],
	[Vector2(198.3, 920.0),Vector2(74.8, 62.6),55.0]]

func tree_canopy(point: Vector2) -> Vector2:
	return TreeTrace.canopy_at(world_to_art(point), TREE_STANDS)

func low_lane(point: Vector2) -> bool:
	var at := world_to_art(point)
	return Rect2(148, 411, 31, 45).has_point(at)
