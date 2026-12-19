extends RefCounted
## Terrain traced from the approved 1448 x 1086 course plate.
const SIZE := Vector2(1448, 1086)
const TEE := Vector2(319, 970)
const CUP := Vector2(895, 546)
const PIXELS_PER_YARD := 4.5
const FLOOR := Vector2(846, 528)
const FLOOR_RADII := Vector2(382, 102)

var tee_pad := PackedVector2Array([
	Vector2(0,967),Vector2(53,924),Vector2(132,905),Vector2(228,897),
	Vector2(367,899),Vector2(488,910),Vector2(552,933),Vector2(543,970),
	Vector2(512,1025),Vector2(456,1060),Vector2(353,1086),Vector2(57,1086),Vector2(0,1053)])
var green := PackedVector2Array([
	Vector2(231,325),Vector2(282,306),Vector2(335,300),Vector2(367,278),
	Vector2(435,259),Vector2(514,246),Vector2(605,233),Vector2(714,214),
	Vector2(821,192),Vector2(929,186),Vector2(1037,166),Vector2(1095,159),
	Vector2(1064,203),Vector2(1037,250),Vector2(1002,284),Vector2(1083,294),
	Vector2(1196,306),Vector2(1290,331),Vector2(1368,367),Vector2(1398,405),
	Vector2(1397,447),Vector2(1372,478),Vector2(1333,482),Vector2(1292,483),
	Vector2(1269,492),Vector2(1281,515),Vector2(1267,539),Vector2(1226,560),
	Vector2(1150,583),Vector2(1056,598),Vector2(945,609),Vector2(827,614),
	Vector2(695,608),Vector2(585,592),Vector2(494,570),Vector2(442,549),
	Vector2(416,526),Vector2(414,506),Vector2(434,492),Vector2(412,476),
	Vector2(367,481),Vector2(320,491),Vector2(288,468),Vector2(257,409)])
var bunker := PackedVector2Array([
	Vector2(424,495),Vector2(386,492),Vector2(350,502),Vector2(333,519),
	Vector2(329,549),Vector2(346,580),Vector2(385,611),Vector2(454,643),
	Vector2(545,671),Vector2(651,687),Vector2(766,697),Vector2(889,700),
	Vector2(1029,690),Vector2(1149,672),Vector2(1241,644),Vector2(1302,617),
	Vector2(1344,585),Vector2(1366,553),Vector2(1368,528),Vector2(1352,512),
	Vector2(1326,500),Vector2(1298,495),Vector2(1281,497),Vector2(1293,514),
	Vector2(1284,539),Vector2(1259,559),Vector2(1210,579),Vector2(1130,602),
	Vector2(1025,620),Vector2(910,627),Vector2(795,628),Vector2(685,619),
	Vector2(580,603),Vector2(504,583),Vector2(446,561),Vector2(417,538),
	Vector2(405,517),Vector2(410,506)])
var scrub := PackedVector2Array([
	Vector2(365,651),Vector2(540,680),Vector2(731,710),Vector2(946,713),
	Vector2(1163,696),Vector2(1221,734),Vector2(1091,797),Vector2(961,823),
	Vector2(824,860),Vector2(687,891),Vector2(551,889),Vector2(420,853),
	Vector2(362,781)])

static func art_to_world(point: Vector2) -> Vector2:
	return (point - TEE) / PIXELS_PER_YARD

static func world_to_art(point: Vector2) -> Vector2:
	return TEE + point * PIXELS_PER_YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, bunker):
		return "Bunker"
	if Geometry2D.is_point_in_polygon(at, green):
		return "Green"
	if Geometry2D.is_point_in_polygon(at, tee_pad):
		return "Fairway"
	if Geometry2D.is_point_in_polygon(at, scrub):
		return "Rough"
	return "Out of bounds"

func elevation_feet(point: Vector2) -> float:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, tee_pad):
		return 18.0
	if Geometry2D.is_point_in_polygon(at, green):
		var radius := ((at - FLOOR) / FLOOR_RADII).length()
		return 9.0 + 34.0 * smoothstep(0.85, 2.8, radius)
	return 12.0

func bank_roll_end(touchdown: Vector2, flat_end: Vector2) -> Vector2:
	if surface(touchdown) != "Green":
		return flat_end
	var radius := ((world_to_art(touchdown) - FLOOR) / FLOOR_RADII).length()
	var pull := smoothstep(0.82, 2.1, radius)
	var floor := art_to_world(FLOOR)
	var toward_floor := floor - touchdown
	return flat_end.lerp(touchdown + toward_floor.limit_length(26.0), pull * 0.92)
