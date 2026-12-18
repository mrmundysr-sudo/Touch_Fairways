extends RefCounted

const SIZE := Vector2(1161, 1354)
const TEE := Vector2(526, 1301)
const CUP := Vector2(949, 132)
const PIXELS_PER_YARD := 3.1874

var green := PackedVector2Array([
	Vector2(839, 131), Vector2(851, 112), Vector2(886, 93), Vector2(932, 84),
	Vector2(980, 85), Vector2(1024, 95), Vector2(1049, 111), Vector2(1058, 126),
	Vector2(1043, 142), Vector2(1022, 163), Vector2(982, 178), Vector2(936, 182),
	Vector2(887, 177), Vector2(851, 159)])
var sand_left := PackedVector2Array([
	Vector2(764, 160), Vector2(779, 150), Vector2(793, 137), Vector2(811, 132),
	Vector2(824, 135), Vector2(831, 143), Vector2(824, 153), Vector2(830, 162),
	Vector2(848, 169), Vector2(859, 180), Vector2(849, 190), Vector2(829, 196),
	Vector2(803, 195), Vector2(789, 188), Vector2(787, 177), Vector2(769, 175)])
var sand_right := PackedVector2Array([
	Vector2(976, 195), Vector2(985, 185), Vector2(1005, 177), Vector2(1031, 174),
	Vector2(1041, 166), Vector2(1042, 155), Vector2(1054, 146), Vector2(1071, 142),
	Vector2(1087, 144), Vector2(1100, 151), Vector2(1102, 158), Vector2(1091, 168),
	Vector2(1075, 177), Vector2(1072, 193), Vector2(1055, 203), Vector2(1027, 210),
	Vector2(997, 210), Vector2(982, 205)])
var water := PackedVector2Array([
	Vector2(846, 607), Vector2(859, 584), Vector2(886, 564), Vector2(924, 543),
	Vector2(961, 528), Vector2(995, 521), Vector2(1029, 520), Vector2(1047, 535),
	Vector2(1062, 564), Vector2(1065, 591), Vector2(1042, 613), Vector2(1017, 633),
	Vector2(990, 647), Vector2(979, 675), Vector2(956, 693), Vector2(929, 709),
	Vector2(901, 702), Vector2(869, 687), Vector2(848, 676), Vector2(842, 661),
	Vector2(854, 642), Vector2(878, 633), Vector2(857, 626)])
var island := PackedVector2Array([
	Vector2(352, 482), Vector2(371, 435), Vector2(408, 394), Vector2(459, 359),
	Vector2(524, 332), Vector2(597, 315), Vector2(665, 307), Vector2(719, 314),
	Vector2(746, 342), Vector2(765, 387), Vector2(782, 438), Vector2(781, 487),
	Vector2(759, 535), Vector2(722, 583), Vector2(695, 635), Vector2(668, 679),
	Vector2(627, 713), Vector2(582, 745), Vector2(550, 759), Vector2(514, 748),
	Vector2(468, 713), Vector2(424, 665), Vector2(385, 609), Vector2(363, 552),
	Vector2(349, 511)])
var fairway := PackedVector2Array([
	Vector2(505, 1337), Vector2(498, 1276), Vector2(478, 1212), Vector2(459, 1129),
	Vector2(435, 1047), Vector2(419, 976), Vector2(397, 916), Vector2(354, 863),
	Vector2(306, 807), Vector2(262, 740), Vector2(224, 674), Vector2(204, 625),
	Vector2(166, 574), Vector2(142, 534), Vector2(137, 500), Vector2(148, 450),
	Vector2(177, 408), Vector2(226, 357), Vector2(289, 312), Vector2(352, 281),
	Vector2(414, 264), Vector2(475, 255), Vector2(555, 254), Vector2(638, 250),
	Vector2(717, 244), Vector2(775, 229), Vector2(816, 208), Vector2(840, 183),
	Vector2(845, 167), Vector2(833, 138), Vector2(851, 107), Vector2(903, 79),
	Vector2(986, 78), Vector2(1041, 94), Vector2(1069, 122), Vector2(1057, 152),
	Vector2(1027, 175), Vector2(984, 183), Vector2(964, 207), Vector2(952, 242),
	Vector2(914, 269), Vector2(858, 295), Vector2(818, 317), Vector2(807, 338),
	Vector2(823, 378), Vector2(848, 421), Vector2(868, 462), Vector2(867, 504),
	Vector2(847, 556), Vector2(815, 605), Vector2(797, 642), Vector2(790, 688),
	Vector2(766, 735), Vector2(725, 776), Vector2(677, 830), Vector2(643, 884),
	Vector2(618, 951), Vector2(610, 1023), Vector2(597, 1080), Vector2(575, 1149),
	Vector2(564, 1220), Vector2(552, 1278), Vector2(554, 1335)])
var playable := PackedVector2Array([
	Vector2(90, 488), Vector2(107, 355), Vector2(245, 270), Vector2(415, 205),
	Vector2(631, 206), Vector2(731, 157), Vector2(806, 92), Vector2(884, 55),
	Vector2(1029, 58), Vector2(1120, 117), Vector2(1125, 224), Vector2(957, 307),
	Vector2(941, 409), Vector2(1108, 485), Vector2(1116, 695), Vector2(976, 794),
	Vector2(778, 838), Vector2(674, 955), Vector2(652, 1142), Vector2(596, 1348),
	Vector2(469, 1348), Vector2(410, 1183), Vector2(364, 1002), Vector2(223, 838),
	Vector2(137, 687)])

static func art_to_world(point: Vector2) -> Vector2:
	return (point - TEE) / PIXELS_PER_YARD

static func world_to_art(point: Vector2) -> Vector2:
	return TEE + point * PIXELS_PER_YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, water):
		return "Water"
	if Geometry2D.is_point_in_polygon(at, sand_left) or Geometry2D.is_point_in_polygon(at, sand_right):
		return "Bunker"
	if Geometry2D.is_point_in_polygon(at, green):
		return "Green"
	if Geometry2D.is_point_in_polygon(at, island):
		return "Rough"
	if Geometry2D.is_point_in_polygon(at, fairway):
		return "Fairway"
	return "Rough" if Geometry2D.is_point_in_polygon(at, playable) else "Out of bounds"


## Traced stand footprints from the approved course illustration.
const TreeTrace = preload("res://course_terrain_trace.gd")
const TREE_STANDS := [[Vector2(106,505),Vector2(49,83),65.0],
	[Vector2(199,317),Vector2(55,80),63.0],
	[Vector2(102,946),Vector2(60,102),69.0],
	[Vector2(196,1155),Vector2(65,81),64.0],
	[Vector2(473,562),Vector2(46,76),64.0],
	[Vector2(570,550),Vector2(39,76),68.0],
	[Vector2(627,502),Vector2(45,72),64.0],
	[Vector2(547,607),Vector2(56,66),65.0],
	[Vector2(693,1109),Vector2(37,62),63.0],
	[Vector2(794,1079),Vector2(55,72),66.0],
	[Vector2(996,1127),Vector2(59,77),65.0],
	[Vector2(1041,902),Vector2(67,83),66.0],
	[Vector2(1082,510),Vector2(52,77),63.0],
	[Vector2(780,223),Vector2(57,61),59.0],
	[Vector2(460,203),Vector2(56,72),60.0]]

func tree_canopy(point: Vector2) -> Vector2:
	return TreeTrace.canopy_at(world_to_art(point), TREE_STANDS)

func low_lane(point: Vector2) -> bool:
	var at := world_to_art(point)
	return Rect2(510, 600, 26, 32).has_point(at) or Rect2(695, 1047, 28, 43).has_point(at)
