extends RefCounted
## Manually traced from the approved 1161 x 1354 Gale Bluff course plate.
## The projection is expressed in art pixels; the simulation receives yards.
const SIZE := Vector2(1805.9, 871.0)
const TEE := Vector2(202.0, 128.3)
const CUP := Vector2(1159.9, 802.1)
const PIXELS_PER_YARD := 3.9524
const TEE_PAD := Rect2(114, 139, 101, 39)
const Ground = preload("res://course_terrain_trace.gd")

var green := PackedVector2Array([
	Vector2(984.0, 783.6),Vector2(1011.5, 764.4),Vector2(1058.9, 750.7),Vector2(1117.5, 741.1),
	Vector2(1179.9, 740.3),Vector2(1247.2, 746.7),Vector2(1292.1, 760.4),Vector2(1322.0, 774.8),
	Vector2(1338.2, 790.0),Vector2(1329.5, 807.7),Vector2(1294.6, 823.7),Vector2(1247.2, 836.6),
	Vector2(1188.6, 849.4),Vector2(1117.5, 860.6),Vector2(1052.6, 866.2),Vector2(1007.7, 863.0),
	Vector2(975.3, 851.8),Vector2(967.8, 834.2),Vector2(974.1, 814.9)])
var sand := PackedVector2Array([
	Vector2(1173.6, 721.1),Vector2(1186.1, 712.2),Vector2(1216.0, 705.8),Vector2(1239.7, 704.2),
	Vector2(1268.4, 709.8),Vector2(1287.1, 716.2),Vector2(1319.5, 719.5),Vector2(1337.0, 726.7),
	Vector2(1340.7, 735.5),Vector2(1330.8, 746.7),Vector2(1314.5, 753.9),Vector2(1289.6, 753.1),
	Vector2(1262.2, 744.3),Vector2(1217.3, 737.1),Vector2(1186.1, 734.7),Vector2(1169.9, 729.1)])
var fairway := PackedVector2Array([
	Vector2(108.5, 369.0),Vector2(132.2, 351.3),Vector2(192.1, 336.9),Vector2(243.2, 329.6),
	Vector2(291.8, 326.4),Vector2(344.2, 335.3),Vector2(386.6, 351.3),Vector2(405.3, 375.4),
	Vector2(390.4, 397.8),Vector2(354.2, 416.3),Vector2(314.3, 429.9),Vector2(294.3, 450.8),
	Vector2(296.8, 474.8),Vector2(311.8, 492.5),Vector2(291.8, 517.3),Vector2(264.4, 537.4),
	Vector2(260.7, 569.5),Vector2(285.6, 595.1),Vector2(334.2, 624.8),Vector2(351.7, 642.5),
	Vector2(359.2, 672.9),Vector2(377.9, 704.2),Vector2(415.3, 731.5),Vector2(473.9, 758.8),
	Vector2(508.9, 782.0),Vector2(535.0, 808.5),Vector2(576.2, 832.5),Vector2(656.0, 851.0),
	Vector2(739.6, 859.0),Vector2(824.4, 860.6),Vector2(893.0, 847.0),Vector2(939.1, 822.9),
	Vector2(959.1, 776.4),Vector2(1009.0, 752.3),Vector2(1100.0, 735.5),Vector2(1154.9, 725.9),
	Vector2(1197.3, 734.7),Vector2(1282.1, 752.3),Vector2(1332.0, 764.4),Vector2(1352.0, 793.2),
	Vector2(1340.7, 822.9),Vector2(1305.8, 846.2),Vector2(1258.4, 859.0),Vector2(1208.5, 866.2),
	Vector2(1157.4, 879.1),Vector2(1093.8, 893.5),Vector2(1012.7, 901.5),Vector2(956.6, 913.6),
	Vector2(876.8, 940.0),Vector2(804.4, 953.7),Vector2(715.9, 959.3),Vector2(624.8, 956.9),
	Vector2(533.8, 948.0),Vector2(460.2, 934.4),Vector2(389.1, 911.1),Vector2(338.0, 881.5),
	Vector2(281.9, 855.0),Vector2(218.3, 823.7),Vector2(170.9, 786.8),Vector2(132.2, 742.7),
	Vector2(122.2, 707.4),Vector2(101.0, 676.9),Vector2(79.8, 644.9),Vector2(71.1, 617.6),
	Vector2(84.8, 587.9),Vector2(83.6, 567.9),Vector2(64.9, 545.4),Vector2(43.7, 524.6),
	Vector2(44.9, 497.3),Vector2(73.6, 467.6),Vector2(109.8, 443.5),Vector2(133.5, 418.7),
	Vector2(129.7, 401.8),Vector2(113.5, 388.2)])
var lake := PackedVector2Array([
	Vector2(755.8, 299.2),Vector2(794.5, 300.0),Vector2(820.7, 293.6),Vector2(871.8, 291.2),
	Vector2(931.7, 292.8),Vector2(996.5, 298.4),Vector2(1037.7, 306.4),Vector2(1090.1, 320.0),
	Vector2(1131.2, 326.4),Vector2(1097.5, 341.7),Vector2(1162.4, 352.1),Vector2(1232.2, 358.5),
	Vector2(1257.2, 363.3),Vector2(1202.3, 379.4),Vector2(1133.7, 396.2),Vector2(1078.8, 409.9),
	Vector2(1046.4, 425.9),Vector2(1005.2, 435.5),Vector2(1077.6, 444.3),Vector2(1128.7, 457.2),
	Vector2(1198.6, 470.0),Vector2(1282.1, 487.7),Vector2(1371.9, 504.5),Vector2(1448.0, 525.4),
	Vector2(1448.0, 728.3),Vector2(1373.2, 711.4),Vector2(1328.3, 697.8),Vector2(1270.9, 682.6),
	Vector2(1221.0, 681.8),Vector2(1166.1, 692.2),Vector2(1117.5, 711.4),Vector2(1071.3, 725.9),
	Vector2(1007.7, 740.3),Vector2(960.3, 758.0),Vector2(917.9, 779.6),Vector2(931.7, 790.8),
	Vector2(914.2, 804.5),Vector2(895.5, 819.7),Vector2(864.3, 835.8),Vector2(824.4, 847.8),
	Vector2(769.5, 855.0),Vector2(705.9, 851.8),Vector2(643.6, 844.6),Vector2(596.2, 832.5),
	Vector2(556.3, 816.5),Vector2(543.8, 803.7),Vector2(557.5, 791.6),Vector2(531.3, 785.2),
	Vector2(536.3, 772.4),Vector2(492.6, 762.0),Vector2(451.5, 746.7),Vector2(412.8, 721.1),
	Vector2(389.1, 704.2),Vector2(376.7, 684.2),Vector2(382.9, 666.5),Vector2(401.6, 660.9),
	Vector2(377.9, 647.3),Vector2(387.9, 634.4),Vector2(361.7, 632.0),Vector2(382.9, 620.8),
	Vector2(339.2, 612.0),Vector2(310.6, 598.3),Vector2(286.9, 580.7),Vector2(273.1, 562.2),
	Vector2(281.9, 542.2),Vector2(299.3, 533.4),Vector2(329.3, 522.9),Vector2(314.3, 510.9),
	Vector2(362.9, 511.7),Vector2(331.8, 497.3),Vector2(340.5, 474.0),Vector2(392.9, 464.4),
	Vector2(355.5, 454.0),Vector2(406.6, 436.3),Vector2(456.5, 432.3),Vector2(493.9, 422.7),
	Vector2(532.6, 413.9),Vector2(562.5, 408.3),Vector2(604.9, 401.0),Vector2(672.2, 395.4),
	Vector2(689.7, 387.4),Vector2(682.2, 380.2),Vector2(734.6, 377.0),Vector2(780.7, 369.0),
	Vector2(811.9, 357.7),Vector2(836.9, 352.1),Vector2(884.3, 344.9),Vector2(861.8, 332.9),
	Vector2(810.7, 324.8),Vector2(795.7, 314.4)])
var tailwater := PackedVector2Array([
	Vector2(742.1, 1002.6),Vector2(787.0, 989.8),Vector2(851.8, 980.9),Vector2(904.2, 972.1),
	Vector2(947.9, 967.3),Vector2(981.5, 955.3),Vector2(1031.4, 948.8),Vector2(1102.5, 940.0),
	Vector2(1178.6, 932.0),Vector2(1224.8, 921.6),Vector2(1262.2, 900.7),Vector2(1322.0, 891.9),
	Vector2(1380.7, 872.6),Vector2(1413.1, 891.9),Vector2(1448.0, 902.3),Vector2(1448.0, 988.9),
	Vector2(1369.4, 1002.6),Vector2(1275.9, 1029.1),Vector2(1183.6, 1043.5),Vector2(1092.5, 1051.5),
	Vector2(1007.7, 1059.5),Vector2(935.4, 1057.1),Vector2(851.8, 1041.9),Vector2(787.0, 1025.0)])
var shelf := PackedVector2Array([
	Vector2(48.6, 174.0),Vector2(78.6, 142.0),Vector2(116.0, 117.9),Vector2(158.4, 104.3),
	Vector2(258.2, 100.3),Vector2(320.5, 105.1),Vector2(377.9, 121.9),Vector2(407.8, 135.5),
	Vector2(382.9, 153.2),Vector2(338.0, 169.2),Vector2(279.4, 169.2),Vector2(227.0, 183.7),
	Vector2(169.6, 179.7),Vector2(139.7, 186.9),Vector2(77.3, 193.3)])
var left_rough := PackedVector2Array([
	Vector2(0.0, 354.5),Vector2(71.1, 330.5),Vector2(165.9, 317.6),Vector2(259.4, 315.2),
	Vector2(345.5, 320.0),Vector2(407.8, 340.9),Vector2(435.3, 379.4),Vector2(419.1, 400.2),
	Vector2(369.2, 420.3),Vector2(318.0, 447.6),Vector2(340.5, 488.5),Vector2(311.8, 531.8),
	Vector2(293.1, 561.4),Vector2(319.3, 588.7),Vector2(372.9, 615.2),Vector2(409.1, 686.6),
	Vector2(441.5, 714.6),Vector2(537.5, 755.5),Vector2(558.7, 805.3),Vector2(606.1, 830.9),
	Vector2(734.6, 851.0),Vector2(821.9, 853.4),Vector2(893.0, 837.4),Vector2(925.4, 802.1),
	Vector2(945.4, 763.6),Vector2(1016.5, 736.3),Vector2(1087.6, 721.9),Vector2(1171.1, 693.0),
	Vector2(1246.0, 686.6),Vector2(1323.3, 703.4),Vector2(1389.4, 741.1),Vector2(1421.8, 805.3),
	Vector2(1357.0, 857.4),Vector2(1272.1, 879.9),Vector2(1217.3, 895.1),Vector2(1128.7, 922.4),
	Vector2(985.3, 943.2),Vector2(869.3, 976.9),Vector2(778.3, 986.5),Vector2(686.0, 986.5),
	Vector2(561.2, 981.7),Vector2(452.7, 967.3),Vector2(341.7, 937.6),Vector2(263.2, 901.5),
	Vector2(198.3, 863.0),Vector2(128.5, 829.3),Vector2(78.6, 802.9),Vector2(18.7, 780.4),
	Vector2(0.0, 777.2)])
var heavy_grass := PackedVector2Array([
	Vector2(0.0, 500.5),Vector2(29.9, 534.2),Vector2(58.6, 572.7),Vector2(52.4, 611.2),
	Vector2(67.3, 660.1),Vector2(94.8, 717.9),Vector2(132.2, 772.4),Vector2(193.3, 830.9),
	Vector2(271.9, 869.4),Vector2(355.5, 912.8),Vector2(451.5, 954.5),Vector2(490.1, 968.9),
	Vector2(460.2, 986.5),Vector2(0.0, 896.7)])
# Per stand: x, y, elliptical footprint radii and canopy height over local ground.
const TREES := [[Vector2(53.6, 164.4),Vector2(42.4, 32.9),53.0],
	[Vector2(341.7, 113.1),Vector2(32.4, 23.3),40.0],
	[Vector2(525.1, 158.0),Vector2(68.6, 32.1),43.0],
	[Vector2(613.6, 208.5),Vector2(52.4, 24.9),41.0],
	[Vector2(803.2, 219.0),Vector2(66.1, 34.5),48.0],
	[Vector2(1011.5, 247.0),Vector2(59.9, 28.1),55.0],
	[Vector2(1171.1, 270.3),Vector2(57.4, 28.9),52.0],
	[Vector2(1318.3, 367.3),Vector2(66.1, 38.5),57.0],
	[Vector2(1384.4, 689.8),Vector2(54.9, 41.7),59.0],
	[Vector2(1424.3, 843.0),Vector2(38.7, 40.9),54.0],
	[Vector2(43.7, 414.7),Vector2(44.9, 37.7),59.0],
	[Vector2(34.9, 596.7),Vector2(44.9, 36.9),41.0],
	[Vector2(66.1, 737.1),Vector2(58.6, 39.3),56.0],
	[Vector2(69.8, 930.4),Vector2(66.1, 57.7),63.0],
	[Vector2(457.7, 978.5),Vector2(56.1, 34.5),36.0]]

static func art_to_world(point: Vector2) -> Vector2:
	return (point - TEE) / PIXELS_PER_YARD

static func world_to_art(point: Vector2) -> Vector2:
	return TEE + point * PIXELS_PER_YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, green):
		return "Green"
	if Geometry2D.is_point_in_polygon(at, sand):
		return "Bunker"
	if TEE_PAD.has_point(at) or Geometry2D.is_point_in_polygon(at, fairway):
		return "Fairway"
	if Geometry2D.is_point_in_polygon(at, lake) or Geometry2D.is_point_in_polygon(at, tailwater):
		return "Water"
	return "Rough" if Geometry2D.is_point_in_polygon(at, shelf) or Geometry2D.is_point_in_polygon(at, left_rough) else "Out of bounds"

func elevation_feet(point: Vector2) -> float:
	var at := world_to_art(point)
	if TEE_PAD.has_point(at) or Geometry2D.is_point_in_polygon(at, shelf):
		return 108.0
	if Geometry2D.is_point_in_polygon(at, green):
		return 18.0 + clampf((CUP.y - at.y) * 0.02,-2.0,2.0)
	if Geometry2D.is_point_in_polygon(at, lake) or Geometry2D.is_point_in_polygon(at, tailwater):
		return 0.0
	# The fairway falls from left shore to the low peninsula. Bare bluff faces
	# stay out of bounds even though they have an elevation for flight reading.
	if at.x < 341.0 and at.y > 393.0 or at.y > 850.0:
		return 18.0 + 24.0 * (1.0 - smoothstep(410.0, 1050.0, at.y))
	return clampf(108.0 - (at.y - 180.0) * 0.315, 15.0, 108.0)

func rough_depth(point: Vector2) -> int:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, heavy_grass) or tree_canopy(point).x > 0.0:
		return 2
	return 0 if Ground.edge_distance(at, fairway) < 17.0 else 1

func tree_canopy(point: Vector2) -> Vector2:
	return Ground.canopy_at(world_to_art(point), TREES)

func low_lane(point: Vector2) -> bool:
	var at := world_to_art(point)
	# The open strip between the fairway and the mid-left trunks; not the trunks.
	return Rect2(48, 722, 27, 76).has_point(at)
