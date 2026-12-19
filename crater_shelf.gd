extends RefCounted
## Terrain traced in source art pixels. World distances are in yards.
const SIZE := Vector2(1448, 1086)
const TEE := Vector2(710, 932)
const CUP := Vector2(872, 91)
const LANDING := Vector2(659, 533)
const PIXELS_PER_YARD := 2.6
const Ground = preload("res://course_terrain_trace.gd")

var tee_pad := PackedVector2Array([
	Vector2(553,940),Vector2(578,913),Vector2(629,897),Vector2(702,894),
	Vector2(772,902),Vector2(823,919),Vector2(846,944),Vector2(811,963),
	Vector2(748,977),Vector2(667,980),Vector2(600,970),Vector2(565,955)])
var fairway := PackedVector2Array([
	Vector2(288,514),Vector2(321,482),Vector2(394,449),Vector2(405,429),
	Vector2(370,410),Vector2(348,378),Vector2(361,345),Vector2(411,308),
	Vector2(492,275),Vector2(579,255),Vector2(650,221),Vector2(692,191),
	Vector2(690,175),Vector2(666,157),Vector2(685,133),Vector2(733,108),
	Vector2(801,64),Vector2(857,51),Vector2(942,47),Vector2(1005,59),
	Vector2(1047,84),Vector2(1069,115),Vector2(1046,146),Vector2(995,150),
	Vector2(923,151),Vector2(841,176),Vector2(785,211),Vector2(751,244),
	Vector2(697,283),Vector2(637,326),Vector2(599,365),Vector2(581,401),
	Vector2(604,431),Vector2(665,461),Vector2(752,492),Vector2(841,517),
	Vector2(927,541),Vector2(1016,569),Vector2(1020,591),Vector2(978,617),
	Vector2(917,643),Vector2(838,658),Vector2(763,669),Vector2(700,680),
	Vector2(634,657),Vector2(565,642),Vector2(505,615),Vector2(438,606),
	Vector2(355,575),Vector2(313,548)])
var green := PackedVector2Array([
	Vector2(759,103),Vector2(777,84),Vector2(818,68),Vector2(875,52),
	Vector2(928,52),Vector2(952,63),Vector2(957,81),Vector2(938,102),
	Vector2(907,112),Vector2(879,116),Vector2(833,122),Vector2(792,118)])
var sand := PackedVector2Array([
	Vector2(913,134),Vector2(927,117),Vector2(949,111),Vector2(955,100),
	Vector2(970,92),Vector2(996,96),Vector2(1018,108),Vector2(1031,122),
	Vector2(1023,134),Vector2(998,143),Vector2(965,149),Vector2(932,146)])
var lake := PackedVector2Array([
	Vector2(802,245),Vector2(837,214),Vector2(876,192),Vector2(918,177),
	Vector2(981,168),Vector2(1055,163),Vector2(1143,161),Vector2(1211,170),
	Vector2(1286,185),Vector2(1330,204),Vector2(1351,220),Vector2(1322,241),
	Vector2(1290,254),Vector2(1264,269),Vector2(1210,287),Vector2(1165,306),
	Vector2(1122,315),Vector2(1070,321),Vector2(1012,319),Vector2(950,306),
	Vector2(894,292),Vector2(853,276),Vector2(818,261)])
var cone := PackedVector2Array([
	Vector2(585,399),Vector2(619,350),Vector2(674,309),Vector2(725,269),
	Vector2(757,231),Vector2(799,195),Vector2(864,158),Vector2(971,151),
	Vector2(1138,147),Vector2(1303,167),Vector2(1392,200),Vector2(1448,248),
	Vector2(1448,479),Vector2(1334,495),Vector2(1207,527),Vector2(1097,542),
	Vector2(1010,531),Vector2(890,509),Vector2(781,470),Vector2(678,447)])
const TREES := [
	[Vector2(269,401),Vector2(55,58),50.0],
	[Vector2(472,231),Vector2(43,35),49.0],
	[Vector2(611,166),Vector2(47,40),52.0],
	[Vector2(1107,116),Vector2(31,33),43.0],
	[Vector2(1181,568),Vector2(57,56),48.0],
	[Vector2(336,799),Vector2(63,67),47.0]]

static func art_to_world(point: Vector2) -> Vector2:
	return (point - TEE) / PIXELS_PER_YARD

static func world_to_art(point: Vector2) -> Vector2:
	return TEE + point * PIXELS_PER_YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, lake):
		return "Water"
	if Geometry2D.is_point_in_polygon(at, green):
		return "Green"
	if Geometry2D.is_point_in_polygon(at, sand):
		return "Bunker"
	if Geometry2D.is_point_in_polygon(at, fairway) or Geometry2D.is_point_in_polygon(at, tee_pad):
		return "Fairway"
	# The bare cliff and volcanic slopes are out of bounds.
	if at.y < 652.0 and not Geometry2D.is_point_in_polygon(at, cone) and Ground.edge_distance(at, fairway) < 36.0:
		return "Rough"
	return "Out of bounds"

func elevation_feet(point: Vector2) -> float:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, lake):
		return 128.0
	if Geometry2D.is_point_in_polygon(at, cone):
		return 69.0 + 63.0 * (1.0 - smoothstep(0.0, 200.0, Ground.edge_distance(at, lake)))
	return 54.0 * (1.0 - smoothstep(678.0, 884.0, at.y)) + 20.0 * (1.0 - smoothstep(95.0, 640.0, at.y))

func rough_depth(point: Vector2) -> int:
	return 0 if Ground.edge_distance(world_to_art(point), fairway) < 15.0 else 1

func tree_canopy(point: Vector2) -> Vector2:
	return Ground.canopy_at(world_to_art(point), TREES)
