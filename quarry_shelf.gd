extends RefCounted

const SIZE := Vector2(1161, 1354)
const TEE := Vector2(161, 1182)
const CUP := Vector2(804, 345)
const PIXELS_PER_YARD := 6.944

var green := PackedVector2Array([
	Vector2(628, 358), Vector2(655, 332), Vector2(719, 306), Vector2(791, 290),
	Vector2(874, 281), Vector2(936, 293), Vector2(965, 310), Vector2(979, 332),
	Vector2(962, 347), Vector2(922, 362), Vector2(889, 383), Vector2(827, 402),
	Vector2(741, 411), Vector2(686, 398), Vector2(646, 383)])
var left_sand := PackedVector2Array([
	Vector2(554, 314), Vector2(570, 296), Vector2(593, 291), Vector2(612, 279),
	Vector2(644, 282), Vector2(671, 294), Vector2(672, 306), Vector2(644, 312),
	Vector2(630, 324), Vector2(597, 329), Vector2(572, 328)])
var right_sand := PackedVector2Array([
	Vector2(784, 438), Vector2(795, 422), Vector2(825, 411), Vector2(874, 397),
	Vector2(919, 374), Vector2(951, 352), Vector2(981, 353), Vector2(1005, 366),
	Vector2(1014, 387), Vector2(1008, 406), Vector2(982, 428), Vector2(941, 443),
	Vector2(887, 454), Vector2(834, 456), Vector2(802, 451)])
var fairway := PackedVector2Array([
	Vector2(59, 1233), Vector2(105, 1151), Vector2(153, 1082), Vector2(182, 1017),
	Vector2(193, 954), Vector2(242, 873), Vector2(333, 803), Vector2(386, 742),
	Vector2(414, 671), Vector2(386, 632), Vector2(350, 601), Vector2(368, 554),
	Vector2(423, 521), Vector2(377, 479), Vector2(337, 450), Vector2(411, 407),
	Vector2(479, 388), Vector2(551, 355), Vector2(660, 329), Vector2(743, 288),
	Vector2(910, 269), Vector2(1010, 299), Vector2(1021, 335), Vector2(1021, 420),
	Vector2(941, 456), Vector2(821, 483), Vector2(664, 494), Vector2(608, 548),
	Vector2(716, 581), Vector2(713, 615), Vector2(643, 665), Vector2(567, 732),
	Vector2(556, 780), Vector2(485, 848), Vector2(410, 900), Vector2(392, 970),
	Vector2(330, 1027), Vector2(297, 1089), Vector2(250, 1151), Vector2(205, 1239),
	Vector2(151, 1252)])
var playable := PackedVector2Array([
	Vector2(14, 1248), Vector2(32, 1045), Vector2(106, 852), Vector2(147, 671),
	Vector2(215, 495), Vector2(335, 405), Vector2(459, 326), Vector2(550, 257),
	Vector2(685, 252), Vector2(791, 266), Vector2(970, 256), Vector2(1056, 289),
	Vector2(1073, 367), Vector2(1019, 442), Vector2(964, 485), Vector2(879, 541),
	Vector2(824, 648), Vector2(737, 746), Vector2(700, 882), Vector2(658, 983),
	Vector2(515, 1095), Vector2(394, 1210), Vector2(295, 1297), Vector2(73, 1293)])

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
const TREE_STANDS := [[Vector2(96,816),Vector2(48,88),65.0],
	[Vector2(167,735),Vector2(55,88),66.0],
	[Vector2(197,440),Vector2(38,72),58.0],
	[Vector2(318,398),Vector2(53,83),63.0],
	[Vector2(657,292),Vector2(53,70),53.0],
	[Vector2(920,271),Vector2(52,62),56.0],
	[Vector2(1067,351),Vector2(60,64),57.0],
	[Vector2(784,1274),Vector2(65,58),55.0],
	[Vector2(860,1267),Vector2(58,73),53.0]]

func tree_canopy(point: Vector2) -> Vector2:
	return TreeTrace.canopy_at(world_to_art(point), TREE_STANDS)

func low_lane(point: Vector2) -> bool:
	var at := world_to_art(point)
	return Rect2(190, 686, 24, 39).has_point(at)
