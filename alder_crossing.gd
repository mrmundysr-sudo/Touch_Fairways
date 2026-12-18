extends RefCounted

const SIZE := Vector2(1161, 1354)
const TEE := Vector2(585, 145)
const CUP := Vector2(267, 1168)
const PIXELS_PER_YARD := 3.3478

var green := PackedVector2Array([
	Vector2(71, 1198), Vector2(84, 1167), Vector2(150, 1125), Vector2(247, 1091),
	Vector2(337, 1082), Vector2(412, 1102), Vector2(448, 1134), Vector2(447, 1162),
	Vector2(415, 1199), Vector2(355, 1229), Vector2(266, 1250), Vector2(171, 1256),
	Vector2(106, 1239)])
var upper_sand := PackedVector2Array([
	Vector2(69, 1089), Vector2(84, 1070), Vector2(120, 1051), Vector2(136, 1036),
	Vector2(174, 1022), Vector2(218, 1018), Vector2(249, 1002), Vector2(287, 1000),
	Vector2(321, 1010), Vector2(338, 1028), Vector2(331, 1042), Vector2(305, 1055),
	Vector2(250, 1062), Vector2(211, 1077), Vector2(183, 1098), Vector2(134, 1111),
	Vector2(94, 1109)])
var lower_sand := PackedVector2Array([
	Vector2(451, 1213), Vector2(461, 1200), Vector2(482, 1188), Vector2(515, 1180),
	Vector2(525, 1160), Vector2(544, 1150), Vector2(579, 1145), Vector2(610, 1152),
	Vector2(622, 1167), Vector2(612, 1181), Vector2(581, 1193), Vector2(570, 1214),
	Vector2(536, 1229), Vector2(486, 1236), Vector2(460, 1227)])
var water := PackedVector2Array([
	Vector2(57, 656), Vector2(174, 665), Vector2(310, 686), Vector2(452, 675),
	Vector2(505, 677), Vector2(605, 693), Vector2(790, 676), Vector2(990, 672),
	Vector2(1096, 673), Vector2(1096, 692), Vector2(984, 697), Vector2(790, 698),
	Vector2(600, 713), Vector2(497, 697), Vector2(322, 711), Vector2(161, 691),
	Vector2(57, 677)])
var cliff := PackedVector2Array([
	Vector2(56, 477), Vector2(145, 474), Vector2(326, 498), Vector2(460, 499),
	Vector2(589, 512), Vector2(722, 500), Vector2(881, 500), Vector2(1005, 471),
	Vector2(1097, 475), Vector2(1096, 673), Vector2(990, 672), Vector2(790, 676),
	Vector2(605, 693), Vector2(505, 677), Vector2(452, 675), Vector2(310, 686),
	Vector2(174, 665), Vector2(57, 656)])
var tee_fairway := PackedVector2Array([
	Vector2(548, 121), Vector2(620, 121), Vector2(630, 160), Vector2(685, 183),
	Vector2(765, 214), Vector2(842, 252), Vector2(863, 295), Vector2(929, 331),
	Vector2(981, 368), Vector2(985, 393), Vector2(930, 428), Vector2(863, 474),
	Vector2(681, 488), Vector2(514, 478), Vector2(388, 478), Vector2(310, 457),
	Vector2(229, 421), Vector2(159, 391), Vector2(145, 370), Vector2(185, 334),
	Vector2(215, 300), Vector2(210, 276), Vector2(249, 242), Vector2(326, 207),
	Vector2(463, 179), Vector2(540, 154)])
var lower_fairway := PackedVector2Array([
	Vector2(350, 776), Vector2(422, 741), Vector2(530, 713), Vector2(643, 724),
	Vector2(759, 711), Vector2(884, 721), Vector2(950, 750), Vector2(972, 777),
	Vector2(950, 802), Vector2(867, 831), Vector2(801, 871), Vector2(803, 904),
	Vector2(850, 933), Vector2(829, 982), Vector2(778, 1022), Vector2(683, 1050),
	Vector2(649, 1082), Vector2(695, 1116), Vector2(742, 1149), Vector2(750, 1182),
	Vector2(714, 1227), Vector2(646, 1260), Vector2(537, 1274), Vector2(356, 1290),
	Vector2(207, 1288), Vector2(107, 1267), Vector2(53, 1233), Vector2(39, 1199),
	Vector2(53, 1140), Vector2(37, 1104), Vector2(63, 1064), Vector2(133, 1024),
	Vector2(188, 1003), Vector2(180, 978), Vector2(154, 952), Vector2(173, 924),
	Vector2(227, 891), Vector2(301, 861), Vector2(337, 828), Vector2(304, 809)])
var playable := PackedVector2Array([
	Vector2(73, 464), Vector2(99, 287), Vector2(220, 136), Vector2(447, 105),
	Vector2(669, 102), Vector2(875, 151), Vector2(1067, 330), Vector2(1094, 477),
	Vector2(1094, 711), Vector2(1068, 932), Vector2(937, 1124), Vector2(780, 1298),
	Vector2(503, 1340), Vector2(211, 1328), Vector2(12, 1263), Vector2(9, 1092),
	Vector2(31, 876), Vector2(40, 689)])

static func art_to_world(point: Vector2) -> Vector2:
	return (point - TEE) / PIXELS_PER_YARD

static func world_to_art(point: Vector2) -> Vector2:
	return TEE + point * PIXELS_PER_YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, water):
		return "Water"
	if Geometry2D.is_point_in_polygon(at, cliff):
		return "Out of bounds"
	if Geometry2D.is_point_in_polygon(at, green):
		return "Green"
	if Geometry2D.is_point_in_polygon(at, upper_sand) or Geometry2D.is_point_in_polygon(at, lower_sand):
		return "Bunker"
	if Geometry2D.is_point_in_polygon(at, tee_fairway) or Geometry2D.is_point_in_polygon(at, lower_fairway):
		return "Fairway"
	return "Rough" if Geometry2D.is_point_in_polygon(at, playable) else "Out of bounds"


## Traced stand footprints from the approved course illustration.
const TreeTrace = preload("res://course_terrain_trace.gd")
const TREE_STANDS := [[Vector2(117,399),Vector2(50,84),63.0],
	[Vector2(202,227),Vector2(52,76),60.0],
	[Vector2(315,202),Vector2(46,49),51.0],
	[Vector2(757,202),Vector2(56,56),62.0],
	[Vector2(887,272),Vector2(55,74),58.0],
	[Vector2(1032,424),Vector2(49,88),65.0],
	[Vector2(94,934),Vector2(56,87),65.0],
	[Vector2(158,850),Vector2(52,60),56.0],
	[Vector2(952,1070),Vector2(64,73),68.0],
	[Vector2(1096,1147),Vector2(45,87),67.0]]

func tree_canopy(point: Vector2) -> Vector2:
	return TreeTrace.canopy_at(world_to_art(point), TREE_STANDS)

func low_lane(point: Vector2) -> bool:
	var at := world_to_art(point)
	return Rect2(168, 862, 27, 38).has_point(at)
