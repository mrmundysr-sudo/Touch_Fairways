extends RefCounted
## Terrain traced from the approved 1448 x 1086 plate.
const SIZE := Vector2(1448, 1086)
const TEE := Vector2(599, 921)
const CUP := Vector2(1131, 112)
const LANDING := Vector2(610, 686)
const PIXELS_PER_YARD := 3.0
const Ground = preload("res://course_terrain_trace.gd")

var tee_pad := PackedVector2Array([
	Vector2(416,923),Vector2(442,898),Vector2(496,885),Vector2(571,880),
	Vector2(653,880),Vector2(710,894),Vector2(745,917),Vector2(735,940),
	Vector2(692,960),Vector2(624,973),Vector2(542,974),Vector2(466,962),Vector2(426,944)])
var near_bank := PackedVector2Array([
	Vector2(201,707),Vector2(206,664),Vector2(231,631),Vector2(280,607),
	Vector2(364,586),Vector2(444,577),Vector2(493,571),Vector2(513,614),
	Vector2(571,645),Vector2(667,669),Vector2(750,696),Vector2(784,725),
	Vector2(843,747),Vector2(896,780),Vector2(951,800),Vector2(965,828),
	Vector2(929,855),Vector2(859,856),Vector2(813,843),Vector2(753,851),
	Vector2(704,872),Vector2(601,875),Vector2(508,882),Vector2(451,871),
	Vector2(429,835),Vector2(390,807),Vector2(338,795),Vector2(299,759),
	Vector2(259,732)])
var far_bank := PackedVector2Array([
	Vector2(562,303),Vector2(592,275),Vector2(658,247),Vector2(740,224),
	Vector2(838,202),Vector2(903,177),Vector2(923,150),Vector2(925,126),
	Vector2(967,97),Vector2(1028,77),Vector2(1119,64),Vector2(1207,71),
	Vector2(1263,89),Vector2(1309,120),Vector2(1328,150),Vector2(1286,186),
	Vector2(1235,197),Vector2(1173,211),Vector2(1136,229),Vector2(1098,249),
	Vector2(1069,278),Vector2(1027,296),Vector2(1025,317),Vector2(1058,336),
	Vector2(1080,363),Vector2(997,361),Vector2(911,368),Vector2(816,382),
	Vector2(758,399),Vector2(698,382),Vector2(653,362),Vector2(603,338)])
var green := PackedVector2Array([
	Vector2(982,128),Vector2(995,106),Vector2(1028,89),Vector2(1085,75),
	Vector2(1151,72),Vector2(1204,77),Vector2(1239,91),Vector2(1252,106),
	Vector2(1237,123),Vector2(1207,134),Vector2(1160,146),Vector2(1106,152),
	Vector2(1043,156),Vector2(1007,148)])
var sand := PackedVector2Array([
	Vector2(1162,167),Vector2(1176,152),Vector2(1205,143),Vector2(1231,138),
	Vector2(1249,124),Vector2(1274,124),Vector2(1293,132),Vector2(1302,149),
	Vector2(1286,167),Vector2(1260,177),Vector2(1219,184),Vector2(1180,181)])
var bridge := PackedVector2Array([
	Vector2(428,539),Vector2(496,506),Vector2(607,464),Vector2(708,429),
	Vector2(815,401),Vector2(925,383),Vector2(1020,375),Vector2(1146,383),
	Vector2(1142,404),Vector2(1047,404),Vector2(951,420),Vector2(858,446),
	Vector2(766,479),Vector2(676,514),Vector2(581,543),Vector2(505,567),
	Vector2(464,557)])
var river := PackedVector2Array([
	Vector2(139,144),Vector2(238,158),Vector2(352,203),Vector2(442,251),
	Vector2(554,313),Vector2(673,372),Vector2(778,401),Vector2(944,398),
	Vector2(1119,427),Vector2(1159,499),Vector2(1242,527),Vector2(1320,567),
	Vector2(1374,608),Vector2(1448,681),Vector2(1448,941),Vector2(1370,917),
	Vector2(1240,869),Vector2(1130,816),Vector2(1060,760),Vector2(983,727),
	Vector2(882,688),Vector2(777,676),Vector2(698,647),Vector2(608,618),
	Vector2(529,571),Vector2(482,526),Vector2(408,504),Vector2(387,460),
	Vector2(331,414),Vector2(262,387),Vector2(226,339),Vector2(192,255)])
const TREES := [
	[Vector2(201,417),Vector2(53,77),49.0],
	[Vector2(375,407),Vector2(44,61),48.0],
	[Vector2(729,185),Vector2(45,37),42.0],
	[Vector2(965,826),Vector2(36,50),42.0],
	[Vector2(1106,914),Vector2(54,58),49.0],
	[Vector2(1377,368),Vector2(49,60),51.0]]

static func art_to_world(point: Vector2) -> Vector2:
	return (point - TEE) / PIXELS_PER_YARD

static func world_to_art(point: Vector2) -> Vector2:
	return TEE + point * PIXELS_PER_YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, bridge):
		return "Rough"
	if Geometry2D.is_point_in_polygon(at, green):
		return "Green"
	if Geometry2D.is_point_in_polygon(at, sand):
		return "Bunker"
	if Geometry2D.is_point_in_polygon(at, near_bank) or Geometry2D.is_point_in_polygon(at, far_bank) or Geometry2D.is_point_in_polygon(at, tee_pad):
		return "Fairway"
	if Geometry2D.is_point_in_polygon(at, river):
		return "Water"
	if minf(Ground.edge_distance(at, near_bank), Ground.edge_distance(at, far_bank)) < 28.0:
		return "Rough"
	return "Out of bounds"

func elevation_feet(point: Vector2) -> float:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, bridge):
		return 20.0 + sin(clampf(inverse_lerp(428.0, 1146.0, at.x), 0.0, 1.0) * PI) * 7.0
	if surface(point) == "Water":
		return 0.0
	if at.y > 480.0:
		return 13.0 + 17.0 * smoothstep(790.0, 915.0, at.y)
	return 17.0 + 28.0 * (1.0 - smoothstep(100.0, 390.0, at.y))

func rough_depth(point: Vector2) -> int:
	return 0 if Geometry2D.is_point_in_polygon(world_to_art(point), bridge) else 1

func tree_canopy(point: Vector2) -> Vector2:
	return Ground.canopy_at(world_to_art(point), TREES)
