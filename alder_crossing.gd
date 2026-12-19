extends RefCounted

const SIZE := Vector2(1805.9, 871.0)
const TEE := Vector2(729.6, 116.3)
const CUP := Vector2(333.0, 936.8)
const PIXELS_PER_YARD := 3.3478

var green := PackedVector2Array([
	Vector2(88.6, 960.9), Vector2(104.8, 936.0), Vector2(187.1, 902.3), Vector2(308.1, 875.1),
	Vector2(420.3, 867.8), Vector2(513.8, 883.9), Vector2(558.7, 909.5), Vector2(557.5, 932.0),
	Vector2(517.6, 961.7), Vector2(442.8, 985.7), Vector2(331.8, 1002.6), Vector2(213.3, 1007.4),
	Vector2(132.2, 993.8)])
var upper_sand := PackedVector2Array([
	Vector2(86.1, 873.5), Vector2(104.8, 858.2), Vector2(149.7, 843.0), Vector2(169.6, 830.9),
	Vector2(217.0, 819.7), Vector2(271.9, 816.5), Vector2(310.6, 803.7), Vector2(357.9, 802.1),
	Vector2(400.4, 810.1), Vector2(421.6, 824.5), Vector2(412.8, 835.8), Vector2(380.4, 846.2),
	Vector2(311.8, 851.8), Vector2(263.2, 863.8), Vector2(228.2, 880.7), Vector2(167.1, 891.1),
	Vector2(117.2, 889.5)])
var lower_sand := PackedVector2Array([
	Vector2(562.5, 972.9), Vector2(575.0, 962.5), Vector2(601.2, 952.9), Vector2(642.3, 946.4),
	Vector2(654.8, 930.4), Vector2(678.5, 922.4), Vector2(722.1, 918.4), Vector2(760.8, 924.0),
	Vector2(775.8, 936.0), Vector2(763.3, 947.2), Vector2(724.6, 956.9), Vector2(710.9, 973.7),
	Vector2(668.5, 985.7), Vector2(606.1, 991.4), Vector2(573.7, 984.1)])
var water := PackedVector2Array([
	Vector2(71.1, 526.2), Vector2(217.0, 533.4), Vector2(386.6, 550.2), Vector2(563.7, 541.4),
	Vector2(629.8, 543.0), Vector2(754.6, 555.8), Vector2(985.3, 542.2), Vector2(1234.7, 539.0),
	Vector2(1366.9, 539.8), Vector2(1366.9, 555.0), Vector2(1227.2, 559.0), Vector2(985.3, 559.8),
	Vector2(748.3, 571.9), Vector2(619.9, 559.0), Vector2(401.6, 570.3), Vector2(200.8, 554.2),
	Vector2(71.1, 543.0)])
var cliff := PackedVector2Array([
	Vector2(69.8, 382.6), Vector2(180.8, 380.2), Vector2(406.6, 399.4), Vector2(573.7, 400.2),
	Vector2(734.6, 410.7), Vector2(900.5, 401.0), Vector2(1098.8, 401.0), Vector2(1253.4, 377.8),
	Vector2(1368.2, 381.0), Vector2(1366.9, 539.8), Vector2(1234.7, 539.0), Vector2(985.3, 542.2),
	Vector2(754.6, 555.8), Vector2(629.8, 543.0), Vector2(563.7, 541.4), Vector2(386.6, 550.2),
	Vector2(217.0, 533.4), Vector2(71.1, 526.2)])
var tee_fairway := PackedVector2Array([
	Vector2(683.5, 97.1), Vector2(773.3, 97.1), Vector2(785.7, 128.3), Vector2(854.3, 146.8),
	Vector2(954.1, 171.6), Vector2(1050.1, 202.1), Vector2(1076.3, 236.6), Vector2(1158.6, 265.5),
	Vector2(1223.5, 295.2), Vector2(1228.5, 315.2), Vector2(1159.9, 343.3), Vector2(1076.3, 380.2),
	Vector2(849.3, 391.4), Vector2(641.1, 383.4), Vector2(483.9, 383.4), Vector2(386.6, 366.5),
	Vector2(285.6, 337.7), Vector2(198.3, 313.6), Vector2(180.8, 296.8), Vector2(230.7, 267.9),
	Vector2(268.1, 240.6), Vector2(261.9, 221.4), Vector2(310.6, 194.1), Vector2(406.6, 166.0),
	Vector2(577.5, 143.6), Vector2(673.5, 123.5)])
var lower_fairway := PackedVector2Array([
	Vector2(436.5, 622.4), Vector2(526.3, 594.3), Vector2(661.0, 571.9), Vector2(802.0, 580.7),
	Vector2(946.6, 570.3), Vector2(1102.5, 578.3), Vector2(1184.8, 601.6), Vector2(1212.3, 623.2),
	Vector2(1184.8, 643.3), Vector2(1081.3, 666.5), Vector2(999.0, 698.6), Vector2(1001.5, 725.1),
	Vector2(1060.1, 748.3), Vector2(1033.9, 787.6), Vector2(970.3, 819.7), Vector2(851.8, 842.2),
	Vector2(809.4, 867.8), Vector2(866.8, 895.1), Vector2(925.4, 921.6), Vector2(935.4, 948.0),
	Vector2(890.5, 984.1), Vector2(805.7, 1010.6), Vector2(669.7, 1021.8), Vector2(444.0, 1034.7),
	Vector2(258.2, 1033.1), Vector2(133.5, 1016.2), Vector2(66.1, 988.9), Vector2(48.6, 961.7),
	Vector2(66.1, 914.4), Vector2(46.1, 885.5), Vector2(78.6, 853.4), Vector2(165.9, 821.3),
	Vector2(234.5, 804.5), Vector2(224.5, 784.4), Vector2(192.1, 763.6), Vector2(215.8, 741.1),
	Vector2(283.1, 714.6), Vector2(375.4, 690.6), Vector2(420.3, 664.1), Vector2(379.1, 648.9)])
var playable := PackedVector2Array([
	Vector2(91.0, 372.2), Vector2(123.5, 230.2), Vector2(274.4, 109.1), Vector2(557.5, 84.2),
	Vector2(834.4, 81.8), Vector2(1091.3, 121.1), Vector2(1330.8, 264.7), Vector2(1364.4, 382.6),
	Vector2(1364.4, 570.3), Vector2(1332.0, 747.5), Vector2(1168.6, 901.5), Vector2(972.8, 1041.1),
	Vector2(627.3, 1074.8), Vector2(263.2, 1065.1), Vector2(15.0, 1013.0), Vector2(11.2, 875.9),
	Vector2(38.7, 702.6), Vector2(49.9, 552.6)])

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
const TREE_STANDS := [[Vector2(145.9, 320.0),Vector2(62.4, 67.4),63.0],
	[Vector2(251.9, 182.1),Vector2(64.9, 61.0),60.0],
	[Vector2(392.9, 162.0),Vector2(57.4, 39.3),51.0],
	[Vector2(944.1, 162.0),Vector2(69.8, 44.9),62.0],
	[Vector2(1106.3, 218.2),Vector2(68.6, 59.4),58.0],
	[Vector2(1287.1, 340.1),Vector2(61.1, 70.6),65.0],
	[Vector2(117.2, 749.1),Vector2(69.8, 69.8),65.0],
	[Vector2(197.1, 681.8),Vector2(64.9, 48.1),56.0],
	[Vector2(1187.3, 858.2),Vector2(79.8, 58.6),68.0],
	[Vector2(1366.9, 920.0),Vector2(56.1, 69.8),67.0]]

func tree_canopy(point: Vector2) -> Vector2:
	return TreeTrace.canopy_at(world_to_art(point), TREE_STANDS)

func low_lane(point: Vector2) -> bool:
	var at := world_to_art(point)
	return Rect2(168, 862, 27, 38).has_point(at)
