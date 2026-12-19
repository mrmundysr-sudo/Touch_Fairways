extends RefCounted

const SIZE := Vector2(1805.9, 871.0)
const TEE := Vector2(656.0, 1043.5)
const CUP := Vector2(1183.6, 105.9)
const PIXELS_PER_YARD := 3.1874

var green := PackedVector2Array([
	Vector2(1046.4, 105.1), Vector2(1061.4, 89.8), Vector2(1105.0, 74.6), Vector2(1162.4, 67.4),
	Vector2(1222.3, 68.2), Vector2(1277.1, 76.2), Vector2(1308.3, 89.0), Vector2(1319.5, 101.1),
	Vector2(1300.8, 113.9), Vector2(1274.6, 130.7), Vector2(1224.8, 142.8), Vector2(1167.4, 146.0),
	Vector2(1106.3, 142.0), Vector2(1061.4, 127.5)])
var sand_left := PackedVector2Array([
	Vector2(952.9, 128.3), Vector2(971.6, 120.3), Vector2(989.0, 109.9), Vector2(1011.5, 105.9),
	Vector2(1027.7, 108.3), Vector2(1036.4, 114.7), Vector2(1027.7, 122.7), Vector2(1035.2, 129.9),
	Vector2(1057.6, 135.5), Vector2(1071.3, 144.4), Vector2(1058.9, 152.4), Vector2(1033.9, 157.2),
	Vector2(1001.5, 156.4), Vector2(984.0, 150.8), Vector2(981.5, 142.0), Vector2(959.1, 140.4)])
var sand_right := PackedVector2Array([
	Vector2(1217.3, 156.4), Vector2(1228.5, 148.4), Vector2(1253.4, 142.0), Vector2(1285.9, 139.6),
	Vector2(1298.3, 133.1), Vector2(1299.6, 124.3), Vector2(1314.5, 117.1), Vector2(1335.8, 113.9),
	Vector2(1355.7, 115.5), Vector2(1371.9, 121.1), Vector2(1374.4, 126.7), Vector2(1360.7, 134.7),
	Vector2(1340.7, 142.0), Vector2(1337.0, 154.8), Vector2(1315.8, 162.8), Vector2(1280.9, 168.4),
	Vector2(1243.5, 168.4), Vector2(1224.8, 164.4)])
var water := PackedVector2Array([
	Vector2(1055.1, 486.9), Vector2(1071.3, 468.4), Vector2(1105.0, 452.4), Vector2(1152.4, 435.5),
	Vector2(1198.6, 423.5), Vector2(1241.0, 417.9), Vector2(1283.4, 417.1), Vector2(1305.8, 429.1),
	Vector2(1324.5, 452.4), Vector2(1328.3, 474.0), Vector2(1299.6, 491.7), Vector2(1268.4, 507.7),
	Vector2(1234.7, 518.9), Vector2(1221.0, 541.4), Vector2(1192.3, 555.8), Vector2(1158.6, 568.7),
	Vector2(1123.7, 563.1), Vector2(1083.8, 551.0), Vector2(1057.6, 542.2), Vector2(1050.1, 530.2),
	Vector2(1065.1, 514.9), Vector2(1095.0, 507.7), Vector2(1068.9, 502.1)])
var island := PackedVector2Array([
	Vector2(439.0, 386.6), Vector2(462.7, 348.9), Vector2(508.9, 316.0), Vector2(572.5, 287.9),
	Vector2(653.5, 266.3), Vector2(744.6, 252.7), Vector2(829.4, 246.2), Vector2(896.7, 251.8),
	Vector2(930.4, 274.3), Vector2(954.1, 310.4), Vector2(975.3, 351.3), Vector2(974.1, 390.6),
	Vector2(946.6, 429.1), Vector2(900.5, 467.6), Vector2(866.8, 509.3), Vector2(833.1, 544.6),
	Vector2(782.0, 571.9), Vector2(725.9, 597.5), Vector2(686.0, 608.8), Vector2(641.1, 599.9),
	Vector2(583.7, 571.9), Vector2(528.8, 533.4), Vector2(480.2, 488.5), Vector2(452.7, 442.7),
	Vector2(435.3, 409.9)])
var fairway := PackedVector2Array([
	Vector2(629.8, 1072.4), Vector2(621.1, 1023.4), Vector2(596.2, 972.1), Vector2(572.5, 905.5),
	Vector2(542.5, 839.8), Vector2(522.6, 782.8), Vector2(495.1, 734.7), Vector2(441.5, 692.2),
	Vector2(381.6, 647.3), Vector2(326.8, 593.5), Vector2(279.4, 540.6), Vector2(254.4, 501.3),
	Vector2(207.0, 460.4), Vector2(177.1, 428.3), Vector2(170.9, 401.0), Vector2(184.6, 360.9),
	Vector2(220.8, 327.2), Vector2(281.9, 286.3), Vector2(360.4, 250.2), Vector2(439.0, 225.4),
	Vector2(516.3, 211.7), Vector2(592.4, 204.5), Vector2(692.2, 203.7), Vector2(795.7, 200.5),
	Vector2(894.2, 195.7), Vector2(966.6, 183.7), Vector2(1017.7, 166.8), Vector2(1047.6, 146.8),
	Vector2(1053.9, 133.9), Vector2(1038.9, 110.7), Vector2(1061.4, 85.8), Vector2(1126.2, 63.4),
	Vector2(1229.7, 62.6), Vector2(1298.3, 75.4), Vector2(1333.3, 97.9), Vector2(1318.3, 121.9),
	Vector2(1280.9, 140.4), Vector2(1227.2, 146.8), Vector2(1202.3, 166.0), Vector2(1187.3, 194.1),
	Vector2(1139.9, 215.8), Vector2(1070.1, 236.6), Vector2(1020.2, 254.3), Vector2(1006.5, 271.1),
	Vector2(1026.4, 303.2), Vector2(1057.6, 337.7), Vector2(1082.6, 370.6), Vector2(1081.3, 404.2),
	Vector2(1056.4, 445.9), Vector2(1016.5, 485.3), Vector2(994.0, 514.9), Vector2(985.3, 551.8),
	Vector2(955.4, 589.5), Vector2(904.2, 622.4), Vector2(844.4, 665.7), Vector2(802.0, 709.0),
	Vector2(770.8, 762.8), Vector2(760.8, 820.5), Vector2(744.6, 866.2), Vector2(717.1, 921.6),
	Vector2(703.4, 978.5), Vector2(688.5, 1025.0), Vector2(690.9, 1070.8)])
var playable := PackedVector2Array([
	Vector2(112.2, 391.4), Vector2(133.5, 284.7), Vector2(305.6, 216.6), Vector2(517.6, 164.4),
	Vector2(787.0, 165.2), Vector2(911.7, 125.9), Vector2(1005.2, 73.8), Vector2(1102.5, 44.1),
	Vector2(1283.4, 46.5), Vector2(1396.9, 93.8), Vector2(1403.1, 179.7), Vector2(1193.6, 246.2),
	Vector2(1173.6, 328.0), Vector2(1381.9, 389.0), Vector2(1391.9, 557.4), Vector2(1217.3, 636.8),
	Vector2(970.3, 672.1), Vector2(840.6, 766.0), Vector2(813.2, 916.0), Vector2(743.3, 1081.2),
	Vector2(584.9, 1081.2), Vector2(511.4, 948.8), Vector2(454.0, 803.7), Vector2(278.1, 672.1),
	Vector2(170.9, 551.0)])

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
const TREE_STANDS := [[Vector2(132.2, 405.0),Vector2(61.1, 66.6),65.0],
	[Vector2(248.2, 254.3),Vector2(68.6, 64.2),63.0],
	[Vector2(127.2, 758.8),Vector2(74.8, 81.8),69.0],
	[Vector2(244.5, 926.4),Vector2(81.1, 65.0),64.0],
	[Vector2(589.9, 450.8),Vector2(57.4, 61.0),64.0],
	[Vector2(710.9, 441.1),Vector2(48.6, 61.0),68.0],
	[Vector2(782.0, 402.6),Vector2(56.1, 57.7),64.0],
	[Vector2(682.2, 486.9),Vector2(69.8, 52.9),65.0],
	[Vector2(864.3, 889.5),Vector2(46.1, 49.7),63.0],
	[Vector2(990.3, 865.4),Vector2(68.6, 57.7),66.0],
	[Vector2(1242.2, 903.9),Vector2(73.6, 61.8),65.0],
	[Vector2(1298.3, 723.5),Vector2(83.6, 66.6),66.0],
	[Vector2(1349.5, 409.1),Vector2(64.9, 61.8),63.0],
	[Vector2(972.8, 178.9),Vector2(71.1, 48.9),59.0],
	[Vector2(573.7, 162.8),Vector2(69.8, 57.7),60.0]]

func tree_canopy(point: Vector2) -> Vector2:
	return TreeTrace.canopy_at(world_to_art(point), TREE_STANDS)

func low_lane(point: Vector2) -> bool:
	var at := world_to_art(point)
	return Rect2(510, 600, 26, 32).has_point(at) or Rect2(695, 1047, 28, 43).has_point(at)
