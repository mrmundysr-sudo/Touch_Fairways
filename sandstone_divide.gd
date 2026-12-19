extends RefCounted
## Terrain traced in pixels from the approved 1448 x 1086 illustration.
const SIZE := Vector2(1448, 1086)
const TEE := Vector2(729, 977)
const CUP := Vector2(851, 109)
const LANDING := Vector2(510, 610)
const PIXELS_PER_YARD := 1.85
const Ground = preload("res://course_terrain_trace.gd")

const TEE_RADII := Vector2(265, 59)
var short_grass := PackedVector2Array([
	Vector2(240,789),Vector2(271,750),Vector2(379,709),Vector2(451,670),
	Vector2(443,642),Vector2(388,612),Vector2(343,577),Vector2(293,523),
	Vector2(247,473),Vector2(191,429),Vector2(168,377),Vector2(176,337),
	Vector2(226,298),Vector2(307,269),Vector2(385,245),Vector2(419,212),
	Vector2(456,190),Vector2(528,166),Vector2(611,141),Vector2(647,126),
	Vector2(630,106),Vector2(666,83),Vector2(741,69),Vector2(863,64),
	Vector2(954,71),Vector2(1002,91),Vector2(1019,113),Vector2(1022,136),
	Vector2(1041,145),Vector2(1001,173),Vector2(984,200),Vector2(1007,241),
	Vector2(1051,268),Vector2(1074,301),Vector2(1055,335),Vector2(1051,374),
	Vector2(1094,406),Vector2(1075,441),Vector2(1054,485),Vector2(1043,527),
	Vector2(1061,546),Vector2(1029,581),Vector2(997,610),Vector2(961,647),
	Vector2(955,677),Vector2(994,706),Vector2(1076,741),Vector2(1135,779),
	Vector2(1133,816),Vector2(1092,853),Vector2(1020,887),Vector2(951,908),
	Vector2(875,916),Vector2(751,907),Vector2(626,914),Vector2(497,920),
	Vector2(420,915),Vector2(354,898),Vector2(293,867),Vector2(260,833)])
var ridge := PackedVector2Array([
	Vector2(506,387),Vector2(535,350),Vector2(584,315),Vector2(620,285),
	Vector2(638,246),Vector2(668,218),Vector2(721,185),Vector2(788,158),
	Vector2(837,152),Vector2(863,144),Vector2(907,155),Vector2(929,170),
	Vector2(936,190),Vector2(931,224),Vector2(941,252),Vector2(969,288),
	Vector2(981,329),Vector2(974,371),Vector2(961,413),Vector2(960,467),
	Vector2(940,507),Vector2(907,541),Vector2(860,572),Vector2(814,598),
	Vector2(779,610),Vector2(734,601),Vector2(677,583),Vector2(629,565),
	Vector2(598,530),Vector2(574,490),Vector2(545,459),Vector2(518,429)])
var green := PackedVector2Array([
	Vector2(651,105),Vector2(679,88),Vector2(740,75),Vector2(827,69),
	Vector2(913,72),Vector2(969,82),Vector2(995,97),Vector2(1000,111),
	Vector2(983,124),Vector2(942,133),Vector2(861,139),Vector2(771,139),
	Vector2(695,132),Vector2(662,121)])
var side_bunker := PackedVector2Array([
	Vector2(1070,321),Vector2(1081,301),Vector2(1108,286),Vector2(1135,288),
	Vector2(1142,304),Vector2(1124,328),Vector2(1132,347),Vector2(1167,362),
	Vector2(1183,382),Vector2(1184,403),Vector2(1171,421),Vector2(1145,444),
	Vector2(1126,469),Vector2(1116,503),Vector2(1096,524),Vector2(1072,532),
	Vector2(1053,528),Vector2(1049,510),Vector2(1064,481),Vector2(1077,443),
	Vector2(1097,407),Vector2(1095,383),Vector2(1068,364),Vector2(1057,345)])
var upper_bunker := PackedVector2Array([
	Vector2(568,96),Vector2(580,86),Vector2(608,80),Vector2(624,70),
	Vector2(643,70),Vector2(665,79),Vector2(676,85),Vector2(650,95),
	Vector2(628,104),Vector2(598,108),Vector2(578,105)])

static func art_to_world(point: Vector2) -> Vector2:
	return (point - TEE) / PIXELS_PER_YARD

static func world_to_art(point: Vector2) -> Vector2:
	return TEE + point * PIXELS_PER_YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, green):
		return "Green"
	if Geometry2D.is_point_in_polygon(at, side_bunker) or Geometry2D.is_point_in_polygon(at, upper_bunker):
		return "Bunker"
	if Geometry2D.is_point_in_polygon(at, ridge):
		return "Rough" if Ground.edge_distance(at, ridge) < 23.0 else "Out of bounds"
	if ((at - TEE) / TEE_RADII).length_squared() <= 1.0 or Geometry2D.is_point_in_polygon(at, short_grass):
		return "Fairway"
	return "Rough" if Ground.edge_distance(at, short_grass) < 46.0 else "Out of bounds"

func elevation_feet(point: Vector2) -> float:
	var at := world_to_art(point)
	var grade := 57.0 * (1.0 - smoothstep(110.0, 930.0, at.y))
	if Geometry2D.is_point_in_polygon(at, ridge):
		grade += minf(75.0, Ground.edge_distance(at, ridge) * 1.3)
	return grade

func rough_depth(point: Vector2) -> int:
	var at := world_to_art(point)
	return 2 if Geometry2D.is_point_in_polygon(at, ridge) else 1
