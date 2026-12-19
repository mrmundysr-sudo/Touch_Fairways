extends RefCounted

const SIZE := Vector2(1805.9, 871.0)
const TEE := Vector2(647.3, 1015.4)
const CUP := Vector2(405.3, 132.3)
const PIXELS_PER_YARD := 2.6

var green := PackedVector2Array([
	Vector2(311.8, 129.9), Vector2(335.5, 114.7), Vector2(374.2, 106.7), Vector2(424.0, 106.7),
	Vector2(468.9, 114.7), Vector2(495.1, 125.9), Vector2(496.4, 140.4), Vector2(470.2, 150.8),
	Vector2(429.0, 156.4), Vector2(381.6, 156.4), Vector2(338.0, 148.4), Vector2(315.5, 138.8)])
var sand := [
	PackedVector2Array([Vector2(482.7, 108.3), Vector2(498.9, 99.5), Vector2(531.3, 100.3),
		Vector2(548.8, 107.5), Vector2(578.7, 113.1), Vector2(579.9, 121.1), Vector2(562.5, 127.5),
		Vector2(540.0, 125.1), Vector2(521.3, 115.5), Vector2(502.6, 113.1)]),
	PackedVector2Array([Vector2(243.2, 166.0), Vector2(259.4, 156.4), Vector2(295.6, 150.8),
		Vector2(325.5, 156.4), Vector2(333.0, 167.6), Vector2(377.9, 174.9), Vector2(400.4, 186.1),
		Vector2(386.6, 194.9), Vector2(350.5, 199.7), Vector2(313.0, 199.7), Vector2(293.1, 190.9),
		Vector2(290.6, 179.7), Vector2(256.9, 176.5)]),
	PackedVector2Array([Vector2(924.2, 466.0), Vector2(946.6, 451.6), Vector2(1002.7, 440.3),
		Vector2(1027.7, 433.9), Vector2(1025.2, 420.3), Vector2(1046.4, 409.9), Vector2(1076.3, 406.6),
		Vector2(1102.5, 413.1), Vector2(1118.7, 427.5), Vector2(1106.3, 441.9), Vector2(1067.6, 450.0),
		Vector2(1050.1, 466.8), Vector2(1031.4, 479.6), Vector2(995.3, 486.9), Vector2(956.6, 484.4),
		Vector2(930.4, 477.2)])
]
var pool := PackedVector2Array([
	Vector2(109.8, 627.2), Vector2(170.9, 618.4), Vector2(217.0, 607.2), Vector2(245.7, 590.3),
	Vector2(308.1, 586.3), Vector2(336.7, 594.3), Vector2(338.0, 604.0), Vector2(315.5, 616.8),
	Vector2(276.9, 629.6), Vector2(260.7, 650.5), Vector2(220.8, 648.1), Vector2(185.8, 653.7),
	Vector2(152.2, 641.7), Vector2(122.2, 638.4)])
var creek := Geometry2D.offset_polyline(PackedVector2Array([
	Vector2(42.4, 203.7), Vector2(20.0, 218.2), Vector2(24.9, 235.8), Vector2(76.1, 263.9),
	Vector2(38.7, 295.2), Vector2(51.1, 313.6), Vector2(153.4, 351.3), Vector2(179.6, 372.2),
	Vector2(112.2, 417.9), Vector2(129.7, 435.5), Vector2(168.4, 456.4), Vector2(145.9, 473.2),
	Vector2(71.1, 499.7), Vector2(39.9, 532.6), Vector2(62.4, 550.2), Vector2(124.7, 581.5),
	Vector2(109.8, 609.6), Vector2(123.5, 630.4), Vector2(182.1, 667.3), Vector2(187.1, 676.9),
	Vector2(163.4, 697.8), Vector2(209.5, 714.6), Vector2(248.2, 733.9), Vector2(193.3, 763.6)]),
	8.0, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)
var fairway := PackedVector2Array([
	Vector2(223.2, 141.2), Vector2(233.2, 120.3), Vector2(301.8, 100.3), Vector2(399.1, 93.8),
	Vector2(501.4, 105.9), Vector2(545.0, 143.6), Vector2(562.5, 165.2), Vector2(636.1, 186.1),
	Vector2(772.0, 213.4), Vector2(914.2, 229.4), Vector2(1006.5, 254.3), Vector2(1071.3, 294.4),
	Vector2(1101.3, 329.6), Vector2(1106.3, 366.5), Vector2(1075.1, 395.4), Vector2(1021.5, 413.1),
	Vector2(1002.7, 439.5), Vector2(930.4, 464.4), Vector2(891.7, 510.1), Vector2(824.4, 553.4),
	Vector2(789.5, 595.9), Vector2(792.0, 625.6), Vector2(829.4, 666.5), Vector2(849.3, 706.6),
	Vector2(840.6, 741.9), Vector2(808.2, 779.6), Vector2(754.6, 817.3), Vector2(745.8, 853.4),
	Vector2(769.5, 874.3), Vector2(730.9, 918.4), Vector2(708.4, 964.9), Vector2(719.6, 1046.7),
	Vector2(697.2, 1065.1), Vector2(594.9, 1065.1), Vector2(566.2, 1053.9), Vector2(566.2, 956.1),
	Vector2(578.7, 896.7), Vector2(560.0, 859.0), Vector2(516.3, 835.0), Vector2(440.3, 821.3),
	Vector2(377.9, 783.6), Vector2(306.8, 744.3), Vector2(276.9, 699.4), Vector2(271.9, 652.9),
	Vector2(291.8, 631.2), Vector2(348.0, 608.0), Vector2(343.0, 579.9), Vector2(346.7, 547.8),
	Vector2(401.6, 509.3), Vector2(497.6, 486.9), Vector2(601.2, 474.0), Vector2(661.0, 445.1),
	Vector2(747.1, 425.9), Vector2(793.2, 404.2), Vector2(808.2, 369.0), Vector2(794.5, 331.3),
	Vector2(755.8, 301.6), Vector2(692.2, 273.5), Vector2(607.4, 254.3), Vector2(508.9, 245.4),
	Vector2(437.8, 225.4), Vector2(390.4, 194.1), Vector2(333.0, 178.1), Vector2(270.6, 176.5)])
var playable := PackedVector2Array([
	Vector2(0.0, 81.8), Vector2(637.3, 65.8), Vector2(794.5, 155.6), Vector2(1036.4, 212.5),
	Vector2(1222.3, 285.5), Vector2(1194.8, 395.4), Vector2(1107.5, 472.4), Vector2(977.8, 619.2),
	Vector2(1004.0, 723.5), Vector2(970.3, 889.5), Vector2(890.5, 1023.4), Vector2(839.4, 1086.0),
	Vector2(430.3, 1086.0), Vector2(300.6, 970.5), Vector2(164.6, 835.0), Vector2(0.0, 776.4)])

static func art_to_world(point: Vector2) -> Vector2:
	return (point - TEE) / PIXELS_PER_YARD

static func world_to_art(point: Vector2) -> Vector2:
	return TEE + point * PIXELS_PER_YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, pool):
		return "Water"
	for water: PackedVector2Array in creek:
		if Geometry2D.is_point_in_polygon(at, water):
			return "Water"
	for bunker: PackedVector2Array in sand:
		if Geometry2D.is_point_in_polygon(at, bunker):
			return "Bunker"
	if Geometry2D.is_point_in_polygon(at, green):
		return "Green"
	if Geometry2D.is_point_in_polygon(at, fairway):
		return "Fairway"
	return "Rough" if Geometry2D.is_point_in_polygon(at, playable) else "Out of bounds"


## Traced stand footprints from the approved course illustration.
const TreeTrace = preload("res://course_terrain_trace.gd")
const TREE_STANDS := [[Vector2(140.9, 322.4),Vector2(71.1, 61.0),61.0],
	[Vector2(382.9, 379.4),Vector2(68.6, 73.0),68.0],
	[Vector2(674.7, 404.2),Vector2(71.1, 68.2),59.0],
	[Vector2(212.0, 521.3),Vector2(69.8, 64.2),60.0],
	[Vector2(318.0, 775.6),Vector2(61.1, 57.7),53.0],
	[Vector2(386.6, 886.3),Vector2(66.1, 58.6),57.0],
	[Vector2(185.8, 915.2),Vector2(61.1, 64.2),57.0],
	[Vector2(869.3, 859.0),Vector2(66.1, 48.9),58.0],
	[Vector2(962.8, 665.7),Vector2(64.9, 73.8),62.0],
	[Vector2(1244.7, 355.3),Vector2(79.8, 58.6),64.0],
	[Vector2(747.1, 167.6),Vector2(64.9, 40.1),54.0],
	[Vector2(465.2, 91.4),Vector2(72.3, 40.1),55.0]]

func tree_canopy(point: Vector2) -> Vector2:
	return TreeTrace.canopy_at(world_to_art(point), TREE_STANDS)

func low_lane(point: Vector2) -> bool:
	var at := world_to_art(point)
	return Rect2(297, 521, 28, 32).has_point(at)
