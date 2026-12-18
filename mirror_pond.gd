extends RefCounted

const SIZE := Vector2(1162, 1353)
const TEE := Vector2(575, 1128)
const CUP := Vector2(552, 323)
const PIXELS_PER_YARD := 4.6283

var water := PackedVector2Array([
	Vector2(272, 489), Vector2(332, 462), Vector2(430, 446), Vector2(666, 443),
	Vector2(761, 432), Vector2(872, 433), Vector2(846, 473), Vector2(906, 499),
	Vector2(1003, 523), Vector2(1018, 533), Vector2(961, 567), Vector2(908, 625),
	Vector2(965, 650), Vector2(1162, 689), Vector2(1162, 800), Vector2(1100, 869),
	Vector2(1028, 889), Vector2(993, 923), Vector2(917, 946), Vector2(863, 964),
	Vector2(783, 991), Vector2(668, 987), Vector2(552, 981), Vector2(497, 961),
	Vector2(453, 940), Vector2(388, 916), Vector2(329, 887), Vector2(277, 840),
	Vector2(223, 787), Vector2(203, 749), Vector2(207, 713), Vector2(176, 669),
	Vector2(152, 645), Vector2(147, 609), Vector2(177, 577), Vector2(217, 559),
	Vector2(284, 528), Vector2(290, 513)])
var green := PackedVector2Array([
	Vector2(353, 326), Vector2(372, 303), Vector2(427, 281), Vector2(511, 271),
	Vector2(594, 271), Vector2(686, 287), Vector2(733, 308), Vector2(740, 329),
	Vector2(716, 351), Vector2(652, 371), Vector2(575, 380), Vector2(470, 378),
	Vector2(394, 362), Vector2(359, 345)])
var sand_left := PackedVector2Array([
	Vector2(258, 296), Vector2(277, 283), Vector2(298, 282), Vector2(326, 268),
	Vector2(358, 269), Vector2(379, 283), Vector2(368, 297), Vector2(344, 301),
	Vector2(326, 314), Vector2(294, 316), Vector2(269, 310)])
var sand_right := PackedVector2Array([
	Vector2(711, 355), Vector2(737, 342), Vector2(771, 334), Vector2(759, 313),
	Vector2(777, 296), Vector2(813, 298), Vector2(843, 317), Vector2(867, 320),
	Vector2(885, 334), Vector2(888, 345), Vector2(863, 362), Vector2(822, 365),
	Vector2(790, 379), Vector2(749, 380), Vector2(724, 373)])
var bailout := PackedVector2Array([
	Vector2(350, 344), Vector2(366, 366), Vector2(417, 382), Vector2(358, 407),
	Vector2(247, 455), Vector2(193, 506), Vector2(140, 552), Vector2(113, 594),
	Vector2(120, 628), Vector2(168, 703), Vector2(192, 763), Vector2(236, 828),
	Vector2(303, 882), Vector2(377, 925), Vector2(348, 945), Vector2(278, 925),
	Vector2(213, 885), Vector2(152, 832), Vector2(116, 762), Vector2(91, 689),
	Vector2(53, 638), Vector2(19, 608), Vector2(19, 568), Vector2(46, 533),
	Vector2(109, 488), Vector2(178, 442), Vector2(246, 399), Vector2(311, 379)])
var playable := PackedVector2Array([
	Vector2(203, 296), Vector2(372, 248), Vector2(620, 228), Vector2(867, 263),
	Vector2(989, 303), Vector2(929, 400), Vector2(1138, 602), Vector2(1145, 858),
	Vector2(945, 999), Vector2(781, 1084), Vector2(832, 1172), Vector2(801, 1283),
	Vector2(654, 1319), Vector2(380, 1304), Vector2(328, 1179), Vector2(283, 1051),
	Vector2(182, 955), Vector2(109, 879), Vector2(65, 753), Vector2(0, 632),
	Vector2(0, 522), Vector2(110, 446), Vector2(145, 352)])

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
const TREE_STANDS := [[Vector2(84,472),Vector2(63,103),66.0],
	[Vector2(160,367),Vector2(37,58),44.0],
	[Vector2(261,218),Vector2(55,49),58.0],
	[Vector2(912,262),Vector2(58,66),59.0],
	[Vector2(1041,490),Vector2(41,66),57.0],
	[Vector2(1124,498),Vector2(51,73),65.0],
	[Vector2(1052,798),Vector2(42,68),54.0],
	[Vector2(81,1059),Vector2(63,62),55.0],
	[Vector2(159,1147),Vector2(60,78),55.0]]

func tree_canopy(point: Vector2) -> Vector2:
	return TreeTrace.canopy_at(world_to_art(point), TREE_STANDS)

func low_lane(point: Vector2) -> bool:
	var at := world_to_art(point)
	return Rect2(148, 411, 31, 45).has_point(at)
