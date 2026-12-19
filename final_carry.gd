extends RefCounted
## Terrain traced from the approved 1448 x 1086 closing hole illustration.
const SIZE := Vector2(1448, 1086)
const TEE := Vector2(159, 895)
const CUP := Vector2(1304, 121)
const LANDING := Vector2(495, 526)
const PIXELS_PER_YARD := 2.6
const Ground = preload("res://course_terrain_trace.gd")

var tee_pad := PackedVector2Array([
	Vector2(37,947),Vector2(55,923),Vector2(100,890),Vector2(145,859),
	Vector2(190,833),Vector2(220,830),Vector2(259,837),Vector2(270,852),
	Vector2(251,877),Vector2(210,906),Vector2(165,938),Vector2(123,959),
	Vector2(88,969),Vector2(49,960)])
var shelf := PackedVector2Array([
	Vector2(293,553),Vector2(307,529),Vector2(325,506),Vector2(342,480),
	Vector2(375,456),Vector2(428,442),Vector2(469,422),Vector2(524,405),
	Vector2(591,401),Vector2(650,390),Vector2(712,373),Vector2(750,351),
	Vector2(797,332),Vector2(849,323),Vector2(895,318),Vector2(932,306),
	Vector2(968,285),Vector2(996,259),Vector2(1015,244),Vector2(1041,236),
	Vector2(1064,236),Vector2(1083,245),Vector2(1078,260),Vector2(1054,281),
	Vector2(1023,303),Vector2(994,326),Vector2(978,348),Vector2(974,370),
	Vector2(943,391),Vector2(900,412),Vector2(854,430),Vector2(810,454),
	Vector2(775,482),Vector2(726,514),Vector2(682,545),Vector2(628,571),
	Vector2(580,587),Vector2(533,605),Vector2(488,615),Vector2(443,613),
	Vector2(386,603),Vector2(339,589),Vector2(304,571)])
var upper_shelf := PackedVector2Array([
	Vector2(1130,153),Vector2(1147,130),Vector2(1173,110),Vector2(1211,94),
	Vector2(1248,82),Vector2(1298,78),Vector2(1347,79),Vector2(1383,88),
	Vector2(1402,101),Vector2(1405,117),Vector2(1384,134),Vector2(1356,149),
	Vector2(1336,162),Vector2(1312,154),Vector2(1285,150),Vector2(1259,155),
	Vector2(1235,163),Vector2(1204,176),Vector2(1171,184),Vector2(1144,177),Vector2(1133,167)])
var green := PackedVector2Array([
	Vector2(1243,122),Vector2(1254,112),Vector2(1278,103),Vector2(1305,101),
	Vector2(1333,102),Vector2(1353,110),Vector2(1364,120),Vector2(1357,130),
	Vector2(1338,138),Vector2(1311,143),Vector2(1285,142),Vector2(1260,135)])
var bunker := PackedVector2Array([
	Vector2(1150,162),Vector2(1161,151),Vector2(1178,148),Vector2(1174,140),
	Vector2(1188,132),Vector2(1211,127),Vector2(1232,130),Vector2(1236,137),
	Vector2(1220,146),Vector2(1211,156),Vector2(1198,167),Vector2(1176,173),Vector2(1158,170)])
var river := PackedVector2Array([
	Vector2(942,114),Vector2(983,126),Vector2(1026,143),Vector2(1065,146),
	Vector2(1099,133),Vector2(1135,112),Vector2(1194,97),Vector2(1229,111),
	Vector2(1276,151),Vector2(1323,169),Vector2(1288,201),Vector2(1256,248),
	Vector2(1249,302),Vector2(1230,354),Vector2(1212,406),Vector2(1198,454),
	Vector2(1202,486),Vector2(1231,503),Vector2(1196,561),Vector2(1178,627),
	Vector2(1156,694),Vector2(1120,760),Vector2(1057,815),Vector2(977,862),
	Vector2(929,917),Vector2(895,983),Vector2(868,1086),Vector2(518,1086),
	Vector2(476,1043),Vector2(421,994),Vector2(362,954),Vector2(324,902),
	Vector2(300,849),Vector2(261,809),Vector2(184,811),Vector2(119,831),
	Vector2(70,814),Vector2(22,774),Vector2(0,727),Vector2(50,663),Vector2(159,609),
	Vector2(245,598),Vector2(200,665),Vector2(203,711),Vector2(257,759),
	Vector2(341,806),Vector2(396,863),Vector2(454,932),Vector2(526,957),
	Vector2(603,936),Vector2(683,892),Vector2(763,835),Vector2(846,781),
	Vector2(936,726),Vector2(1005,668),Vector2(1054,599),Vector2(1065,517),
	Vector2(1082,421),Vector2(1094,336),Vector2(1090,263),Vector2(1069,231),
	Vector2(1004,240),Vector2(944,272),Vector2(871,301),Vector2(854,279),
	Vector2(898,242),Vector2(937,223),Vector2(953,194),Vector2(946,157)])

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
	if Geometry2D.is_point_in_polygon(at, tee_pad) or Geometry2D.is_point_in_polygon(at, shelf) or Geometry2D.is_point_in_polygon(at, upper_shelf):
		return "Fairway"
	if Geometry2D.is_point_in_polygon(at, river):
		return "Water"
	if minf(Ground.edge_distance(at, shelf), Ground.edge_distance(at, upper_shelf)) < 8.0:
		return "Rough"
	return "Out of bounds"

func elevation_feet(point: Vector2) -> float:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, tee_pad):
		return 132.0
	if Geometry2D.is_point_in_polygon(at, upper_shelf):
		return 181.0
	if Geometry2D.is_point_in_polygon(at, shelf):
		return 145.0 + 21.0 * smoothstep(670.0, 1050.0, at.x)
	return 0.0 if Geometry2D.is_point_in_polygon(at, river) else 105.0
