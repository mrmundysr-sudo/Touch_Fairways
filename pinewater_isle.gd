extends RefCounted

const SIZE := Vector2(1805.9, 871.0)
const TEE := Vector2(733.4, 202.9)
const CUP := Vector2(727.1, 735.5)
const PIXELS_PER_YARD := 4.0737

var shore := PackedVector2Array([
	Vector2(0.0, 388.2), Vector2(119.7, 377.8), Vector2(180.8, 362.5), Vector2(305.6, 341.7),
	Vector2(436.5, 327.2), Vector2(553.8, 304.0), Vector2(652.3, 292.8), Vector2(752.1, 287.9),
	Vector2(891.7, 292.8), Vector2(965.3, 303.2), Vector2(1058.9, 318.4), Vector2(1172.4, 339.3),
	Vector2(1285.9, 358.5), Vector2(1448.0, 369.8), Vector2(1448.0, 0.0), Vector2(0, 0)])
var island := PackedVector2Array([
	Vector2(131.0, 832.5), Vector2(157.1, 787.6), Vector2(207.0, 741.9), Vector2(268.1, 717.0),
	Vector2(375.4, 686.6), Vector2(491.4, 672.1), Vector2(596.2, 655.3), Vector2(686.0, 632.0),
	Vector2(784.5, 620.0), Vector2(910.5, 613.6), Vector2(1011.5, 623.2), Vector2(1080.1, 641.7),
	Vector2(1139.9, 660.9), Vector2(1177.4, 688.2), Vector2(1197.3, 727.5), Vector2(1204.8, 760.4),
	Vector2(1167.4, 805.3), Vector2(1117.5, 847.0), Vector2(1024.0, 880.7), Vector2(914.2, 910.3),
	Vector2(782.0, 929.6), Vector2(632.3, 938.4), Vector2(498.9, 938.4), Vector2(360.4, 927.2),
	Vector2(238.2, 895.9), Vector2(164.6, 858.2)])
var green := PackedVector2Array([
	Vector2(357.9, 783.6), Vector2(362.9, 761.2), Vector2(389.1, 741.1), Vector2(451.5, 715.4),
	Vector2(522.6, 697.0), Vector2(614.9, 677.7), Vector2(683.5, 656.1), Vector2(754.6, 642.5),
	Vector2(858.1, 636.8), Vector2(929.2, 640.9), Vector2(991.5, 656.9), Vector2(1037.7, 678.5),
	Vector2(1056.4, 701.8), Vector2(1053.9, 726.7), Vector2(1030.2, 750.7), Vector2(984.0, 776.4),
	Vector2(941.6, 787.6), Vector2(864.3, 798.9), Vector2(809.4, 818.9), Vector2(749.6, 838.2),
	Vector2(690.9, 848.6), Vector2(617.4, 850.2), Vector2(531.3, 842.2), Vector2(455.2, 830.9),
	Vector2(397.9, 817.3), Vector2(369.2, 802.1)])
var left_sand := PackedVector2Array([
	Vector2(249.4, 764.4), Vector2(264.4, 745.1), Vector2(300.6, 726.7), Vector2(334.2, 711.4),
	Vector2(375.4, 703.4), Vector2(409.1, 702.6), Vector2(414.1, 708.2), Vector2(386.6, 721.1),
	Vector2(349.2, 734.7), Vector2(328.0, 752.3), Vector2(311.8, 766.0), Vector2(283.1, 775.6),
	Vector2(263.2, 774.0)])
var right_sand := PackedVector2Array([
	Vector2(824.4, 826.9), Vector2(841.9, 815.7), Vector2(878.0, 808.5), Vector2(927.9, 806.9),
	Vector2(957.9, 800.5), Vector2(976.6, 786.0), Vector2(984.0, 767.6), Vector2(1009.0, 758.0),
	Vector2(1046.4, 756.4), Vector2(1073.8, 764.4), Vector2(1091.3, 776.4), Vector2(1086.3, 788.4),
	Vector2(1062.6, 804.5), Vector2(1033.9, 817.3), Vector2(1000.3, 824.5), Vector2(944.1, 831.7),
	Vector2(908.0, 835.8), Vector2(875.5, 843.0), Vector2(844.4, 842.2), Vector2(829.4, 836.6)])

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
const TREES := [[Vector2(116.0, 304.0),Vector2(47.4, 39.3),59.0],
	[Vector2(215.8, 229.4),Vector2(48.6, 34.5),52.0],
	[Vector2(437.8, 223.8),Vector2(48.6, 38.5),66.0],
	[Vector2(1001.5, 226.2),Vector2(53.6, 36.9),57.0],
	[Vector2(1239.7, 272.7),Vector2(53.6, 37.7),57.0],
	[Vector2(291.8, 794.0),Vector2(44.9, 36.1),52.0],
	[Vector2(1037.7, 631.2),Vector2(37.4, 26.5),30.0],
	[Vector2(1127.5, 668.9),Vector2(46.1, 34.5),47.0]]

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
