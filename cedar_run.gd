extends RefCounted

const SIZE := Vector2(1805.9, 871.0)
const TEE := Vector2(417.8, 938.4)
const CUP := Vector2(435.3, 130.7)
const PIXELS_PER_YARD := 2.75917

var green := PackedVector2Array([
	Vector2(275.6, 128.3), Vector2(299.3, 113.9), Vector2(349.2, 101.1), Vector2(405.3, 93.0),
	Vector2(468.9, 93.0), Vector2(535.0, 101.1), Vector2(584.9, 113.9), Vector2(612.4, 130.7),
	Vector2(609.9, 145.2), Vector2(584.9, 156.4), Vector2(536.3, 166.8), Vector2(468.9, 170.8),
	Vector2(404.1, 169.2), Vector2(341.7, 160.4), Vector2(299.3, 148.4)])
var green_sand := PackedVector2Array([
	Vector2(579.9, 100.3), Vector2(596.2, 93.8), Vector2(622.4, 91.4), Vector2(647.3, 97.9),
	Vector2(663.5, 105.1), Vector2(692.2, 105.9), Vector2(719.6, 111.5), Vector2(738.3, 122.7),
	Vector2(742.1, 129.9), Vector2(723.4, 138.8), Vector2(688.5, 144.4), Vector2(656.0, 142.0),
	Vector2(636.1, 133.9), Vector2(623.6, 120.3), Vector2(601.2, 110.7)])
var long_sand := PackedVector2Array([
	Vector2(505.1, 326.4), Vector2(525.1, 316.8), Vector2(560.0, 312.0), Vector2(583.7, 313.6),
	Vector2(614.9, 327.2), Vector2(672.2, 332.9), Vector2(702.2, 341.7), Vector2(717.1, 356.9),
	Vector2(723.4, 372.2), Vector2(740.8, 379.4), Vector2(772.0, 385.0), Vector2(793.2, 393.0),
	Vector2(806.9, 412.3), Vector2(835.6, 422.7), Vector2(881.8, 433.1), Vector2(921.7, 450.8),
	Vector2(942.9, 468.4), Vector2(954.1, 484.4), Vector2(949.1, 493.3), Vector2(969.1, 504.5),
	Vector2(1011.5, 514.1), Vector2(1053.9, 531.8), Vector2(1080.1, 548.6), Vector2(1095.0, 563.1),
	Vector2(1087.6, 571.9), Vector2(1056.4, 576.7), Vector2(1024.0, 573.5), Vector2(982.8, 565.5),
	Vector2(924.2, 548.6), Vector2(890.5, 534.2), Vector2(859.3, 509.3), Vector2(830.6, 493.3),
	Vector2(790.7, 479.6), Vector2(733.4, 466.0), Vector2(704.7, 447.6), Vector2(676.0, 434.7),
	Vector2(638.6, 424.3), Vector2(609.9, 408.3), Vector2(594.9, 392.2), Vector2(594.9, 373.8),
	Vector2(583.7, 360.1), Vector2(545.0, 349.7), Vector2(517.6, 340.1)])
var tee_pad := PackedVector2Array([
	Vector2(279.4, 913.6), Vector2(325.5, 904.7), Vector2(497.6, 900.7), Vector2(516.3, 911.1),
	Vector2(558.7, 960.1), Vector2(522.6, 968.9), Vector2(334.2, 976.9), Vector2(309.3, 967.3)])
var fairway := PackedVector2Array([
	Vector2(140.9, 138.8), Vector2(228.2, 107.5), Vector2(296.8, 87.4), Vector2(434.0, 81.8),
	Vector2(542.5, 85.8), Vector2(623.6, 117.9), Vector2(644.8, 150.8), Vector2(584.9, 174.0),
	Vector2(527.6, 183.7), Vector2(487.7, 200.5), Vector2(461.5, 218.2), Vector2(462.7, 234.2),
	Vector2(505.1, 255.9), Vector2(588.7, 274.3), Vector2(671.0, 301.6), Vector2(755.8, 320.0),
	Vector2(846.8, 348.9), Vector2(911.7, 382.6), Vector2(1002.7, 422.7), Vector2(1068.9, 465.2),
	Vector2(1096.3, 501.3), Vector2(1149.9, 526.2), Vector2(1189.8, 559.0), Vector2(1228.5, 603.2),
	Vector2(1222.3, 620.0), Vector2(1192.3, 640.9), Vector2(1182.3, 666.5), Vector2(1201.1, 704.2),
	Vector2(1207.3, 733.9), Vector2(1241.0, 779.6), Vector2(1254.7, 817.3), Vector2(1231.0, 866.2),
	Vector2(1187.3, 926.4), Vector2(1152.4, 954.5), Vector2(1083.8, 962.5), Vector2(1009.0, 954.5),
	Vector2(934.2, 939.2), Vector2(861.8, 921.6), Vector2(789.5, 891.1), Vector2(702.2, 862.2),
	Vector2(622.4, 826.1), Vector2(558.7, 792.4), Vector2(505.1, 756.4), Vector2(477.7, 713.0),
	Vector2(434.0, 679.4), Vector2(395.4, 640.9), Vector2(370.4, 601.6), Vector2(349.2, 553.4),
	Vector2(316.8, 508.5), Vector2(270.6, 471.6), Vector2(217.0, 439.5), Vector2(189.6, 410.7),
	Vector2(170.9, 372.2), Vector2(162.1, 337.7), Vector2(143.4, 306.4), Vector2(140.9, 268.7),
	Vector2(168.4, 234.2), Vector2(207.0, 206.1), Vector2(203.3, 191.7), Vector2(172.1, 176.5)])
var playable := PackedVector2Array([
	Vector2(73.6, 141.2), Vector2(200.8, 83.4), Vector2(293.1, 66.6), Vector2(543.8, 68.2),
	Vector2(717.1, 81.8), Vector2(798.2, 139.6), Vector2(748.3, 195.7), Vector2(658.5, 233.4),
	Vector2(700.9, 277.5), Vector2(914.2, 317.6), Vector2(1086.3, 387.4), Vector2(1184.8, 462.0),
	Vector2(1312.1, 539.8), Vector2(1315.8, 636.8), Vector2(1290.9, 737.1), Vector2(1359.4, 804.5),
	Vector2(1300.8, 916.0), Vector2(1212.3, 993.8), Vector2(1073.8, 1005.0), Vector2(903.0, 994.6),
	Vector2(745.8, 989.8), Vector2(577.5, 999.4), Vector2(301.8, 1001.8), Vector2(235.7, 968.9),
	Vector2(233.2, 879.1), Vector2(330.5, 798.1), Vector2(324.3, 732.3), Vector2(237.0, 677.7),
	Vector2(177.1, 583.9), Vector2(112.2, 510.9), Vector2(102.3, 392.2), Vector2(66.1, 303.2)])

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
const TREES := [[Vector2(102.3, 443.5),Vector2(64.9, 51.3),66.0],
	[Vector2(56.1, 899.9),Vector2(71.1, 52.1),70.0],
	[Vector2(279.4, 843.0),Vector2(64.9, 43.3),50.0],
	[Vector2(386.6, 873.5),Vector2(59.9, 29.7),52.0],
	[Vector2(122.2, 157.2),Vector2(44.9, 29.7),52.0],
	[Vector2(800.7, 143.6),Vector2(52.4, 36.1),56.0],
	[Vector2(921.7, 173.2),Vector2(58.6, 38.5),58.0],
	[Vector2(1103.8, 316.0),Vector2(71.1, 43.3),62.0],
	[Vector2(1313.3, 368.1),Vector2(57.4, 36.9),58.0],
	[Vector2(1384.4, 681.0),Vector2(72.3, 43.3),67.0],
	[Vector2(1247.2, 920.8),Vector2(71.1, 54.5),64.0],
	[Vector2(1050.1, 1011.4),Vector2(52.4, 40.9),48.0]]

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
