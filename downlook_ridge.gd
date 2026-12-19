extends RefCounted
## Artwork coordinates grow toward the foreground, including the shot direction.
const SIZE := Vector2(1448, 1086)
const TEE := Vector2(789, 71)
const CUP := Vector2(886, 838)
const LANDING := Vector2(620, 457)
const PIXELS_PER_YARD := 2.38
const Ground = preload("res://course_terrain_trace.gd")

var tee_pad := PackedVector2Array([
	Vector2(685,79),Vector2(714,65),Vector2(754,57),Vector2(812,55),
	Vector2(856,60),Vector2(880,70),Vector2(868,84),Vector2(831,94),
	Vector2(768,97),Vector2(721,93)])
var fairway := PackedVector2Array([
	Vector2(505,325),Vector2(545,304),Vector2(622,287),Vector2(690,271),
	Vector2(741,254),Vector2(753,236),Vector2(727,229),Vector2(776,210),
	Vector2(830,195),Vector2(911,184),Vector2(991,174),Vector2(1052,155),
	Vector2(1046,185),Vector2(1008,206),Vector2(964,228),Vector2(923,251),
	Vector2(890,271),Vector2(853,278),Vector2(819,308),Vector2(793,339),
	Vector2(768,358),Vector2(752,400),Vector2(723,431),Vector2(735,455),
	Vector2(789,477),Vector2(859,488),Vector2(949,503),Vector2(1043,528),
	Vector2(1121,553),Vector2(1212,592),Vector2(1291,634),Vector2(1324,662),
	Vector2(1274,680),Vector2(1193,701),Vector2(1133,717),Vector2(993,708),
	Vector2(844,700),Vector2(714,707),Vector2(531,726),Vector2(383,751),
	Vector2(220,778),Vector2(116,762),Vector2(89,738),Vector2(98,697),
	Vector2(137,654),Vector2(199,616),Vector2(267,596),Vector2(348,575),
	Vector2(394,562),Vector2(437,535),Vector2(427,514),Vector2(380,505),
	Vector2(340,488),Vector2(346,465),Vector2(386,438),Vector2(444,420),
	Vector2(502,401),Vector2(548,381),Vector2(565,359),Vector2(542,339)])
var green := PackedVector2Array([
	Vector2(107,835),Vector2(125,803),Vector2(182,774),Vector2(261,742),
	Vector2(366,714),Vector2(489,690),Vector2(616,674),Vector2(739,666),
	Vector2(863,671),Vector2(973,680),Vector2(1070,701),Vector2(1148,735),
	Vector2(1180,772),Vector2(1182,805),Vector2(1159,844),Vector2(1100,882),
	Vector2(1020,911),Vector2(923,937),Vector2(798,960),Vector2(662,977),
	Vector2(507,978),Vector2(386,967),Vector2(276,949),Vector2(195,923),
	Vector2(138,887),Vector2(111,857)])
var bunker := PackedVector2Array([
	Vector2(80,724),Vector2(94,696),Vector2(128,674),Vector2(165,659),
	Vector2(215,659),Vector2(240,651),Vector2(249,631),Vector2(275,611),
	Vector2(315,605),Vector2(365,607),Vector2(405,616),Vector2(438,631),
	Vector2(449,644),Vector2(435,653),Vector2(393,661),Vector2(349,665),
	Vector2(318,676),Vector2(294,698),Vector2(262,718),Vector2(213,735),
	Vector2(164,747),Vector2(121,751),Vector2(94,743)])
var water := PackedVector2Array([
	Vector2(1448,799),Vector2(1387,810),Vector2(1345,825),Vector2(1305,821),
	Vector2(1301,894),Vector2(1333,909),Vector2(1364,914),Vector2(1402,941),
	Vector2(1410,956),Vector2(1376,965),Vector2(1335,958),Vector2(1301,975),
	Vector2(1250,988),Vector2(1221,1024),Vector2(1222,1048),Vector2(1255,1062),
	Vector2(1277,1086),Vector2(1448,1086)])

static func art_to_world(point: Vector2) -> Vector2:
	return (point - TEE) / PIXELS_PER_YARD

static func world_to_art(point: Vector2) -> Vector2:
	return TEE + point * PIXELS_PER_YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, green):
		return "Green"
	if Geometry2D.is_point_in_polygon(at, bunker):
		return "Bunker"
	if Geometry2D.is_point_in_polygon(at, tee_pad) or Geometry2D.is_point_in_polygon(at, fairway):
		return "Fairway"
	if Geometry2D.is_point_in_polygon(at, water):
		return "Water"
	# The ravine and the exposed cliffs below the green are out of bounds.
	if at.y > 325.0 and at.y < 720.0 and Ground.edge_distance(at, fairway) < 29.0:
		return "Rough"
	return "Out of bounds"

func elevation_feet(point: Vector2) -> float:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, water):
		return 0.0
	if Geometry2D.is_point_in_polygon(at, tee_pad):
		return 96.0
	if at.y < 325.0 and not Geometry2D.is_point_in_polygon(at, fairway):
		return 24.0
	return 16.0 + 47.0 * (1.0 - smoothstep(180.0, 795.0, at.y))
