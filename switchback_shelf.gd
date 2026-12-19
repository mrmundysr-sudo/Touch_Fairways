extends RefCounted
## Terrain traced from the approved 1448 x 1086 course plate.
const SIZE := Vector2(1448, 1086)
const TEE := Vector2(236, 118)
const CUP := Vector2(957, 818)
const LANDING := Vector2(625, 237)
const PIXELS_PER_YARD := 2.05
const Ground = preload("res://course_terrain_trace.gd")

var fairway := PackedVector2Array([
	Vector2(167,115),Vector2(198,104),Vector2(256,101),Vector2(301,114),
	Vector2(340,134),Vector2(413,155),Vector2(499,181),Vector2(582,200),
	Vector2(679,222),Vector2(784,245),Vector2(879,264),Vector2(952,271),
	Vector2(1007,266),Vector2(1059,275),Vector2(1113,288),Vector2(1195,291),
	Vector2(1261,294),Vector2(1325,309),Vector2(1349,334),Vector2(1366,352),
	Vector2(1339,371),Vector2(1280,382),Vector2(1202,390),Vector2(1131,400),
	Vector2(1060,425),Vector2(981,449),Vector2(897,469),Vector2(808,488),
	Vector2(720,509),Vector2(632,533),Vector2(544,555),Vector2(468,567),
	Vector2(405,577),Vector2(372,592),Vector2(377,615),Vector2(430,635),
	Vector2(509,653),Vector2(595,676),Vector2(672,703),Vector2(750,725),
	Vector2(824,730),Vector2(914,718),Vector2(995,717),Vector2(1084,738),
	Vector2(1158,765),Vector2(1197,800),Vector2(1207,843),Vector2(1181,884),
	Vector2(1144,921),Vector2(1063,949),Vector2(973,960),Vector2(894,963),
	Vector2(806,952),Vector2(722,929),Vector2(650,914),Vector2(587,887),
	Vector2(532,861),Vector2(476,834),Vector2(482,808),Vector2(530,782),
	Vector2(470,770),Vector2(400,748),Vector2(327,732),Vector2(281,706),
	Vector2(213,690),Vector2(159,665),Vector2(112,640),Vector2(93,607),
	Vector2(106,576),Vector2(156,544),Vector2(235,522),Vector2(319,512),
	Vector2(410,500),Vector2(495,477),Vector2(592,453),Vector2(682,435),
	Vector2(772,418),Vector2(865,403),Vector2(943,400),Vector2(971,394),
	Vector2(917,387),Vector2(856,390),Vector2(800,374),Vector2(755,353),
	Vector2(783,344),Vector2(823,339),Vector2(823,329),Vector2(783,314),
	Vector2(717,296),Vector2(645,272),Vector2(568,252),Vector2(481,229),
	Vector2(407,207),Vector2(336,184),Vector2(289,156),Vector2(226,137),Vector2(185,127)])
var green := PackedVector2Array([
	Vector2(604,813),Vector2(630,788),Vector2(686,767),Vector2(755,752),
	Vector2(830,740),Vector2(920,731),Vector2(1009,737),Vector2(1087,758),
	Vector2(1135,783),Vector2(1151,808),Vector2(1134,835),Vector2(1121,861),
	Vector2(1089,879),Vector2(1033,891),Vector2(978,882),Vector2(916,884),
	Vector2(854,889),Vector2(815,879),Vector2(778,854),Vector2(714,851),
	Vector2(654,845),Vector2(618,833)])
var bunker := PackedVector2Array([
	Vector2(714,879),Vector2(733,864),Vector2(764,862),Vector2(796,874),
	Vector2(825,890),Vector2(862,899),Vector2(909,896),Vector2(957,887),
	Vector2(986,893),Vector2(1005,908),Vector2(977,921),Vector2(931,927),
	Vector2(881,935),Vector2(837,932),Vector2(794,921),Vector2(763,905),Vector2(736,897)])
var falls := PackedVector2Array([
	Vector2(1324,326),Vector2(1402,339),Vector2(1412,373),Vector2(1386,416),
	Vector2(1385,467),Vector2(1346,499),Vector2(1341,560),Vector2(1305,610),
	Vector2(1280,670),Vector2(1270,718),Vector2(1324,758),Vector2(1360,821),
	Vector2(1398,887),Vector2(1380,945),Vector2(1348,1001),Vector2(1288,1086),
	Vector2(1118,1086),Vector2(1201,1030),Vector2(1254,975),Vector2(1286,926),
	Vector2(1293,884),Vector2(1259,852),Vector2(1262,802),Vector2(1258,767),
	Vector2(1221,738),Vector2(1188,700),Vector2(1198,649),Vector2(1230,621),
	Vector2(1261,594),Vector2(1279,555),Vector2(1258,536),Vector2(1278,492),
	Vector2(1324,461),Vector2(1336,419),Vector2(1337,382),Vector2(1372,370)])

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
	if Geometry2D.is_point_in_polygon(at, fairway):
		return "Fairway"
	if Geometry2D.is_point_in_polygon(at, falls):
		return "Water"
	return "Rough" if Ground.edge_distance(at, fairway) < 20.0 else "Out of bounds"

func elevation_feet(point: Vector2) -> float:
	var y := world_to_art(point).y
	return 25.0 + 55.0 * (1.0 - smoothstep(650.0, 807.0, y)) + 52.0 * (1.0 - smoothstep(340.0, 570.0, y)) + 31.0 * (1.0 - smoothstep(118.0, 280.0, y))
