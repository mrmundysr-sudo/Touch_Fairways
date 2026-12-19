extends RefCounted

const SIZE := Vector2(1160, 1355)
const TEE := Vector2(335, 1170)
const CUP := Vector2(349, 163)
const PIXELS_PER_YARD := 2.75917

var green := PackedVector2Array([
	Vector2(221, 160), Vector2(240, 142), Vector2(280, 126), Vector2(325, 116),
	Vector2(376, 116), Vector2(429, 126), Vector2(469, 142), Vector2(491, 163),
	Vector2(489, 181), Vector2(469, 195), Vector2(430, 208), Vector2(376, 213),
	Vector2(324, 211), Vector2(274, 200), Vector2(240, 185)])
var green_sand := PackedVector2Array([
	Vector2(465, 125), Vector2(478, 117), Vector2(499, 114), Vector2(519, 122),
	Vector2(532, 131), Vector2(555, 132), Vector2(577, 139), Vector2(592, 153),
	Vector2(595, 162), Vector2(580, 173), Vector2(552, 180), Vector2(526, 177),
	Vector2(510, 167), Vector2(500, 150), Vector2(482, 138)])
var long_sand := PackedVector2Array([
	Vector2(405, 407), Vector2(421, 395), Vector2(449, 389), Vector2(468, 391),
	Vector2(493, 408), Vector2(539, 415), Vector2(563, 426), Vector2(575, 445),
	Vector2(580, 464), Vector2(594, 473), Vector2(619, 480), Vector2(636, 490),
	Vector2(647, 514), Vector2(670, 527), Vector2(707, 540), Vector2(739, 562),
	Vector2(756, 584), Vector2(765, 604), Vector2(761, 615), Vector2(777, 629),
	Vector2(811, 641), Vector2(845, 663), Vector2(866, 684), Vector2(878, 702),
	Vector2(872, 713), Vector2(847, 719), Vector2(821, 715), Vector2(788, 705),
	Vector2(741, 684), Vector2(714, 666), Vector2(689, 635), Vector2(666, 615),
	Vector2(634, 598), Vector2(588, 581), Vector2(565, 558), Vector2(542, 542),
	Vector2(512, 529), Vector2(489, 509), Vector2(477, 489), Vector2(477, 466),
	Vector2(468, 449), Vector2(437, 436), Vector2(415, 424)])
var tee_pad := PackedVector2Array([
	Vector2(224, 1139), Vector2(261, 1128), Vector2(399, 1123), Vector2(414, 1136),
	Vector2(448, 1197), Vector2(419, 1208), Vector2(268, 1218), Vector2(248, 1206)])
var fairway := PackedVector2Array([
	Vector2(113, 173), Vector2(183, 134), Vector2(238, 109), Vector2(348, 102),
	Vector2(435, 107), Vector2(500, 147), Vector2(517, 188), Vector2(469, 217),
	Vector2(423, 229), Vector2(391, 250), Vector2(370, 272), Vector2(371, 292),
	Vector2(405, 319), Vector2(472, 342), Vector2(538, 376), Vector2(606, 399),
	Vector2(679, 435), Vector2(731, 477), Vector2(804, 527), Vector2(857, 580),
	Vector2(879, 625), Vector2(922, 656), Vector2(954, 697), Vector2(985, 752),
	Vector2(980, 773), Vector2(956, 799), Vector2(948, 831), Vector2(963, 878),
	Vector2(968, 915), Vector2(995, 972), Vector2(1006, 1019), Vector2(987, 1080),
	Vector2(952, 1155), Vector2(924, 1190), Vector2(869, 1200), Vector2(809, 1190),
	Vector2(749, 1171), Vector2(691, 1149), Vector2(633, 1111), Vector2(563, 1075),
	Vector2(499, 1030), Vector2(448, 988), Vector2(405, 943), Vector2(383, 889),
	Vector2(348, 847), Vector2(317, 799), Vector2(297, 750), Vector2(280, 690),
	Vector2(254, 634), Vector2(217, 588), Vector2(174, 548), Vector2(152, 512),
	Vector2(137, 464), Vector2(130, 421), Vector2(115, 382), Vector2(113, 335),
	Vector2(135, 292), Vector2(166, 257), Vector2(163, 239), Vector2(138, 220)])
var playable := PackedVector2Array([
	Vector2(59, 176), Vector2(161, 104), Vector2(235, 83), Vector2(436, 85),
	Vector2(575, 102), Vector2(640, 174), Vector2(600, 244), Vector2(528, 291),
	Vector2(562, 346), Vector2(733, 396), Vector2(871, 483), Vector2(950, 576),
	Vector2(1052, 673), Vector2(1055, 794), Vector2(1035, 919), Vector2(1090, 1003),
	Vector2(1043, 1142), Vector2(972, 1239), Vector2(861, 1253), Vector2(724, 1240),
	Vector2(598, 1234), Vector2(463, 1246), Vector2(242, 1249), Vector2(189, 1208),
	Vector2(187, 1096), Vector2(265, 995), Vector2(260, 913), Vector2(190, 845),
	Vector2(142, 728), Vector2(90, 637), Vector2(82, 489), Vector2(53, 378)])

static func art_to_world(point: Vector2) -> Vector2:
	return (point - TEE) / PIXELS_PER_YARD

static func world_to_art(point: Vector2) -> Vector2:
	return TEE + point * PIXELS_PER_YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, green):
		return "Green"
	if Geometry2D.is_point_in_polygon(at, green_sand) or Geometry2D.is_point_in_polygon(at, long_sand):
		return "Bunker"
	if Geometry2D.is_point_in_polygon(at, tee_pad) or Geometry2D.is_point_in_polygon(at, fairway):
		return "Fairway"
	return "Rough" if Geometry2D.is_point_in_polygon(at, playable) else "Out of bounds"

const Ground = preload("res://course_terrain_trace.gd")
# This bush is visible just beyond the elevated tee. Only the fairway-facing
# launch corridor gets clearance; lies below the tee still hit the branches.
const TEE_SIDE_TREE := 3
const TREES := [[Vector2(82,553),Vector2(52,64),66.0],
	[Vector2(45,1122),Vector2(57,65),70.0],
	[Vector2(224,1051),Vector2(52,54),50.0],
	[Vector2(310,1089),Vector2(48,37),52.0],
	[Vector2(98,196),Vector2(36,37),52.0],
	[Vector2(642,179),Vector2(42,45),56.0],
	[Vector2(739,216),Vector2(47,48),58.0],
	[Vector2(885,394),Vector2(57,54),62.0],
	[Vector2(1053,459),Vector2(46,46),58.0],
	[Vector2(1110,849),Vector2(58,54),67.0],
	[Vector2(1000,1148),Vector2(57,68),64.0],
	[Vector2(842,1261),Vector2(42,51),48.0]]

func elevation_feet(point: Vector2) -> float:
	var at := world_to_art(point)
	var tee_rise := 24.0 * (1.0 - smoothstep(78.0, 315.0, at.distance_to(TEE)))
	var green_rise := 35.0 * (1.0 - smoothstep(110.0, 590.0, at.distance_to(CUP)))
	var right_bank := 12.0 * smoothstep(610.0, 1050.0, at.x)
	return 14.0 + tee_rise + green_rise + right_bank

func rough_depth(point: Vector2) -> int:
	var at := world_to_art(point)
	if tree_canopy(point).x > 0.0 or at.x > 925.0 or at.x < 119.0:
		return 2
	return 0 if minf(Ground.edge_distance(at, fairway), Ground.edge_distance(at, tee_pad)) < 26.0 else 1

func tree_canopy(point: Vector2) -> Vector2:
	return Ground.canopy_at(world_to_art(point), TREES)

func shot_canopy(point: Vector2, origin: Vector2, heading: Vector2) -> Vector2:
	if origin.length_squared() <= 1.0 and heading.y < -0.90 and heading.x >= -0.22 and heading.x <= 0.40:
		return Ground.canopy_at(world_to_art(point), TREES, TEE_SIDE_TREE)
	return tree_canopy(point)

func low_lane(point: Vector2) -> bool:
	var at := world_to_art(point)
	# The near-left outer limb line has a visible gap at its edge.
	return Rect2(114, 522, 30, 49).has_point(at)
