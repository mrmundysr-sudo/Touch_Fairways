extends RefCounted

const SIZE := Vector2(1161, 1354)
const TEE := Vector2(588, 253)
const CUP := Vector2(583, 917)
const PIXELS_PER_YARD := 4.0737

var shore := PackedVector2Array([
	Vector2(0, 484), Vector2(96, 471), Vector2(145, 452), Vector2(245, 426),
	Vector2(350, 408), Vector2(444, 379), Vector2(523, 365), Vector2(603, 359),
	Vector2(715, 365), Vector2(774, 378), Vector2(849, 397), Vector2(940, 423),
	Vector2(1031, 447), Vector2(1161, 461), Vector2(1161, 0), Vector2(0, 0)])
var island := PackedVector2Array([
	Vector2(105, 1038), Vector2(126, 982), Vector2(166, 925), Vector2(215, 894),
	Vector2(301, 856), Vector2(394, 838), Vector2(478, 817), Vector2(550, 788),
	Vector2(629, 773), Vector2(730, 765), Vector2(811, 777), Vector2(866, 800),
	Vector2(914, 824), Vector2(944, 858), Vector2(960, 907), Vector2(966, 948),
	Vector2(936, 1004), Vector2(896, 1056), Vector2(821, 1098), Vector2(733, 1135),
	Vector2(627, 1159), Vector2(507, 1170), Vector2(400, 1170), Vector2(289, 1156),
	Vector2(191, 1117), Vector2(132, 1070)])
var green := PackedVector2Array([
	Vector2(287, 977), Vector2(291, 949), Vector2(312, 924), Vector2(362, 892),
	Vector2(419, 869), Vector2(493, 845), Vector2(548, 818), Vector2(605, 801),
	Vector2(688, 794), Vector2(745, 799), Vector2(795, 819), Vector2(832, 846),
	Vector2(847, 875), Vector2(845, 906), Vector2(826, 936), Vector2(789, 968),
	Vector2(755, 982), Vector2(693, 996), Vector2(649, 1021), Vector2(601, 1045),
	Vector2(554, 1058), Vector2(495, 1060), Vector2(426, 1050), Vector2(365, 1036),
	Vector2(319, 1019), Vector2(296, 1000)])
var left_sand := PackedVector2Array([
	Vector2(200, 953), Vector2(212, 929), Vector2(241, 906), Vector2(268, 887),
	Vector2(301, 877), Vector2(328, 876), Vector2(332, 883), Vector2(310, 899),
	Vector2(280, 916), Vector2(263, 938), Vector2(250, 955), Vector2(227, 967),
	Vector2(211, 965)])
var right_sand := PackedVector2Array([
	Vector2(661, 1031), Vector2(675, 1017), Vector2(704, 1008), Vector2(744, 1006),
	Vector2(768, 998), Vector2(783, 980), Vector2(789, 957), Vector2(809, 945),
	Vector2(839, 943), Vector2(861, 953), Vector2(875, 968), Vector2(871, 983),
	Vector2(852, 1003), Vector2(829, 1019), Vector2(802, 1028), Vector2(757, 1037),
	Vector2(728, 1042), Vector2(702, 1051), Vector2(677, 1050), Vector2(665, 1043)])

static func art_to_world(point: Vector2) -> Vector2:
	return (point - TEE) / PIXELS_PER_YARD

static func world_to_art(point: Vector2) -> Vector2:
	return TEE + point * PIXELS_PER_YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if not Rect2(Vector2.ZERO, SIZE).has_point(at):
		return "Out of bounds"
	if Rect2(541, 238, 93, 31).has_point(at):
		return "Fairway"
	if Geometry2D.is_point_in_polygon(at, green):
		return "Green"
	if Geometry2D.is_point_in_polygon(at, left_sand) or Geometry2D.is_point_in_polygon(at, right_sand):
		return "Bunker"
	if Geometry2D.is_point_in_polygon(at, island) or Geometry2D.is_point_in_polygon(at, shore):
		return "Rough"
	return "Water"

# The painted trunks define ground footprints; the crowns height is in feet.
const Ground = preload("res://course_terrain_trace.gd")
const TREES := [[Vector2(93,379),Vector2(38,49),59.0],
	[Vector2(173,286),Vector2(39,43),52.0],
	[Vector2(351,279),Vector2(39,48),66.0],
	[Vector2(803,282),Vector2(43,46),57.0],
	[Vector2(994,340),Vector2(43,47),57.0],
	[Vector2(234,990),Vector2(36,45),52.0],
	[Vector2(832,787),Vector2(30,33),30.0],
	[Vector2(904,834),Vector2(37,43),47.0]]

func elevation_feet(point: Vector2) -> float:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, island):
		return 11.0 + clampf((917.0 - at.y) * 0.015, -3.0, 3.0)
	if Geometry2D.is_point_in_polygon(at, shore):
		return 19.0 + clampf((253.0 - at.y) * 0.06,-10.0,11.0)
	return 0.0

func rough_depth(point: Vector2) -> int:
	var at := world_to_art(point)
	if tree_canopy(point).x > 0.0:
		return 2
	return 0 if Ground.edge_distance(at, green) < 24.0 or at.distance_to(TEE) < 95.0 else 1

func tree_canopy(point: Vector2) -> Vector2:
	return Ground.canopy_at(world_to_art(point), TREES)

func low_lane(point: Vector2) -> bool:
	var at := world_to_art(point)
	return Rect2(826, 798, 42, 31).has_point(at)
