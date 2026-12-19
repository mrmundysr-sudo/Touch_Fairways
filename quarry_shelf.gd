extends RefCounted

const SIZE := Vector2(1805.9, 871.0)
const TEE := Vector2(200.8, 948.0)
const CUP := Vector2(1002.7, 276.7)
const PIXELS_PER_YARD := 6.944

var green := PackedVector2Array([
	Vector2(783.2, 287.1), Vector2(816.9, 266.3), Vector2(896.7, 245.4), Vector2(986.5, 232.6),
	Vector2(1090.1, 225.4), Vector2(1167.4, 235.0), Vector2(1203.5, 248.6), Vector2(1221.0, 266.3),
	Vector2(1199.8, 278.3), Vector2(1149.9, 290.3), Vector2(1108.8, 307.2), Vector2(1031.4, 322.4),
	Vector2(924.2, 329.6), Vector2(855.6, 319.2), Vector2(805.7, 307.2)])
var left_sand := PackedVector2Array([
	Vector2(690.9, 251.8), Vector2(710.9, 237.4), Vector2(739.6, 233.4), Vector2(763.3, 223.8),
	Vector2(803.2, 226.2), Vector2(836.9, 235.8), Vector2(838.1, 245.4), Vector2(803.2, 250.2),
	Vector2(785.7, 259.9), Vector2(744.6, 263.9), Vector2(713.4, 263.1)])
var right_sand := PackedVector2Array([
	Vector2(977.8, 351.3), Vector2(991.5, 338.5), Vector2(1028.9, 329.6), Vector2(1090.1, 318.4),
	Vector2(1146.2, 300.0), Vector2(1186.1, 282.3), Vector2(1223.5, 283.1), Vector2(1253.4, 293.6),
	Vector2(1264.7, 310.4), Vector2(1257.2, 325.6), Vector2(1224.8, 343.3), Vector2(1173.6, 355.3),
	Vector2(1106.3, 364.1), Vector2(1040.2, 365.7), Vector2(1000.3, 361.7)])
var fairway := PackedVector2Array([
	Vector2(73.6, 988.9), Vector2(131.0, 923.2), Vector2(190.8, 867.8), Vector2(227.0, 815.7),
	Vector2(240.7, 765.2), Vector2(301.8, 700.2), Vector2(415.3, 644.1), Vector2(481.4, 595.1),
	Vector2(516.3, 538.2), Vector2(481.4, 506.9), Vector2(436.5, 482.0), Vector2(459.0, 444.3),
	Vector2(527.6, 417.9), Vector2(470.2, 384.2), Vector2(420.3, 360.9), Vector2(512.6, 326.4),
	Vector2(597.4, 311.2), Vector2(687.2, 284.7), Vector2(823.2, 263.9), Vector2(926.7, 231.0),
	Vector2(1135.0, 215.8), Vector2(1259.7, 239.8), Vector2(1273.4, 268.7), Vector2(1273.4, 336.9),
	Vector2(1173.6, 365.7), Vector2(1024.0, 387.4), Vector2(828.1, 396.2), Vector2(758.3, 439.5),
	Vector2(893.0, 466.0), Vector2(889.3, 493.3), Vector2(802.0, 533.4), Vector2(707.2, 587.1),
	Vector2(693.4, 625.6), Vector2(604.9, 680.2), Vector2(511.4, 721.9), Vector2(488.9, 778.0),
	Vector2(411.6, 823.7), Vector2(370.4, 873.5), Vector2(311.8, 923.2), Vector2(255.7, 993.8),
	Vector2(188.3, 1004.2)])
var playable := PackedVector2Array([
	Vector2(17.5, 1001.0), Vector2(39.9, 838.2), Vector2(132.2, 683.4), Vector2(183.3, 538.2),
	Vector2(268.1, 397.0), Vector2(417.8, 324.8), Vector2(572.5, 261.5), Vector2(686.0, 206.1),
	Vector2(854.3, 202.1), Vector2(986.5, 213.4), Vector2(1209.8, 205.3), Vector2(1317.0, 231.8),
	Vector2(1338.2, 294.4), Vector2(1270.9, 354.5), Vector2(1202.3, 389.0), Vector2(1096.3, 433.9),
	Vector2(1027.7, 519.7), Vector2(919.2, 598.3), Vector2(873.0, 707.4), Vector2(820.7, 788.4),
	Vector2(642.3, 878.3), Vector2(491.4, 970.5), Vector2(367.9, 1040.3), Vector2(91.0, 1037.1)])

static func art_to_world(point: Vector2) -> Vector2:
	return (point - TEE) / PIXELS_PER_YARD

static func world_to_art(point: Vector2) -> Vector2:
	return TEE + point * PIXELS_PER_YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, left_sand) or Geometry2D.is_point_in_polygon(at, right_sand):
		return "Bunker"
	if Geometry2D.is_point_in_polygon(at, green):
		return "Green"
	if Geometry2D.is_point_in_polygon(at, fairway):
		return "Fairway"
	return "Rough" if Geometry2D.is_point_in_polygon(at, playable) else "Out of bounds"


## Traced stand footprints from the approved course illustration.
const TreeTrace = preload("res://course_terrain_trace.gd")
const TREE_STANDS := [[Vector2(119.7, 654.5),Vector2(59.9, 70.6),65.0],
	[Vector2(208.3, 589.5),Vector2(68.6, 70.6),66.0],
	[Vector2(245.7, 352.9),Vector2(47.4, 57.7),58.0],
	[Vector2(396.6, 319.2),Vector2(66.1, 66.6),63.0],
	[Vector2(819.4, 234.2),Vector2(66.1, 56.1),53.0],
	[Vector2(1147.4, 217.4),Vector2(64.9, 49.7),56.0],
	[Vector2(1330.8, 281.5),Vector2(74.8, 51.3),57.0],
	[Vector2(977.8, 1021.8),Vector2(81.1, 46.5),55.0],
	[Vector2(1072.6, 1016.2),Vector2(72.3, 58.6),53.0]]

func tree_canopy(point: Vector2) -> Vector2:
	return TreeTrace.canopy_at(world_to_art(point), TREE_STANDS)

func low_lane(point: Vector2) -> bool:
	var at := world_to_art(point)
	return Rect2(190, 686, 24, 39).has_point(at)
