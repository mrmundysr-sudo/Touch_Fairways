extends RefCounted
## Manually traced from the approved 1161 x 1354 Gale Bluff course plate.
## The projection is expressed in art pixels; the simulation receives yards.
const SIZE := Vector2(1161, 1354)
const TEE := Vector2(162, 160)
const CUP := Vector2(930, 1000)
const PIXELS_PER_YARD := 3.9524
const TEE_PAD := Rect2(114, 139, 101, 39)
const Ground = preload("res://course_terrain_trace.gd")

var green := PackedVector2Array([
	Vector2(789,977),Vector2(811,953),Vector2(849,936),Vector2(896,924),
	Vector2(946,923),Vector2(1000,931),Vector2(1036,948),Vector2(1060,966),
	Vector2(1073,985),Vector2(1066,1007),Vector2(1038,1027),Vector2(1000,1043),
	Vector2(953,1059),Vector2(896,1073),Vector2(844,1080),Vector2(808,1076),
	Vector2(782,1062),Vector2(776,1040),Vector2(781,1016)])
var sand := PackedVector2Array([
	Vector2(941,899),Vector2(951,888),Vector2(975,880),Vector2(994,878),
	Vector2(1017,885),Vector2(1032,893),Vector2(1058,897),Vector2(1072,906),
	Vector2(1075,917),Vector2(1067,931),Vector2(1054,940),Vector2(1034,939),
	Vector2(1012,928),Vector2(976,919),Vector2(951,916),Vector2(938,909)])
var fairway := PackedVector2Array([
	Vector2(87,460),Vector2(106,438),Vector2(154,420),Vector2(195,411),
	Vector2(234,407),Vector2(276,418),Vector2(310,438),Vector2(325,468),
	Vector2(313,496),Vector2(284,519),Vector2(252,536),Vector2(236,562),
	Vector2(238,592),Vector2(250,614),Vector2(234,645),Vector2(212,670),
	Vector2(209,710),Vector2(229,742),Vector2(268,779),Vector2(282,801),
	Vector2(288,839),Vector2(303,878),Vector2(333,912),Vector2(380,946),
	Vector2(408,975),Vector2(429,1008),Vector2(462,1038),Vector2(526,1061),
	Vector2(593,1071),Vector2(661,1073),Vector2(716,1056),Vector2(753,1026),
	Vector2(769,968),Vector2(809,938),Vector2(882,917),Vector2(926,905),
	Vector2(960,916),Vector2(1028,938),Vector2(1068,953),Vector2(1084,989),
	Vector2(1075,1026),Vector2(1047,1055),Vector2(1009,1071),Vector2(969,1080),
	Vector2(928,1096),Vector2(877,1114),Vector2(812,1124),Vector2(767,1139),
	Vector2(703,1172),Vector2(645,1189),Vector2(574,1196),Vector2(501,1193),
	Vector2(428,1182),Vector2(369,1165),Vector2(312,1136),Vector2(271,1099),
	Vector2(226,1066),Vector2(175,1027),Vector2(137,981),Vector2(106,926),
	Vector2(98,882),Vector2(81,844),Vector2(64,804),Vector2(57,770),
	Vector2(68,733),Vector2(67,708),Vector2(52,680),Vector2(35,654),
	Vector2(36,620),Vector2(59,583),Vector2(88,553),Vector2(107,522),
	Vector2(104,501),Vector2(91,484)])
var lake := PackedVector2Array([
	Vector2(606,373),Vector2(637,374),Vector2(658,366),Vector2(699,363),
	Vector2(747,365),Vector2(799,372),Vector2(832,382),Vector2(874,399),
	Vector2(907,407),Vector2(880,426),Vector2(932,439),Vector2(988,447),
	Vector2(1008,453),Vector2(964,473),Vector2(909,494),Vector2(865,511),
	Vector2(839,531),Vector2(806,543),Vector2(864,554),Vector2(905,570),
	Vector2(961,586),Vector2(1028,608),Vector2(1100,629),Vector2(1161,655),
	Vector2(1161,908),Vector2(1101,887),Vector2(1065,870),Vector2(1019,851),
	Vector2(979,850),Vector2(935,863),Vector2(896,887),Vector2(859,905),
	Vector2(808,923),Vector2(770,945),Vector2(736,972),Vector2(747,986),
	Vector2(733,1003),Vector2(718,1022),Vector2(693,1042),Vector2(661,1057),
	Vector2(617,1066),Vector2(566,1062),Vector2(516,1053),Vector2(478,1038),
	Vector2(446,1018),Vector2(436,1002),Vector2(447,987),Vector2(426,979),
	Vector2(430,963),Vector2(395,950),Vector2(362,931),Vector2(331,899),
	Vector2(312,878),Vector2(302,853),Vector2(307,831),Vector2(322,824),
	Vector2(303,807),Vector2(311,791),Vector2(290,788),Vector2(307,774),
	Vector2(272,763),Vector2(249,746),Vector2(230,724),Vector2(219,701),
	Vector2(226,676),Vector2(240,665),Vector2(264,652),Vector2(252,637),
	Vector2(291,638),Vector2(266,620),Vector2(273,591),Vector2(315,579),
	Vector2(285,566),Vector2(326,544),Vector2(366,539),Vector2(396,527),
	Vector2(427,516),Vector2(451,509),Vector2(485,500),Vector2(539,493),
	Vector2(553,483),Vector2(547,474),Vector2(589,470),Vector2(626,460),
	Vector2(651,446),Vector2(671,439),Vector2(709,430),Vector2(691,415),
	Vector2(650,405),Vector2(638,392)])
var tailwater := PackedVector2Array([
	Vector2(595,1250),Vector2(631,1234),Vector2(683,1223),Vector2(725,1212),
	Vector2(760,1206),Vector2(787,1191),Vector2(827,1183),Vector2(884,1172),
	Vector2(945,1162),Vector2(982,1149),Vector2(1012,1123),Vector2(1060,1112),
	Vector2(1107,1088),Vector2(1133,1112),Vector2(1161,1125),Vector2(1161,1233),
	Vector2(1098,1250),Vector2(1023,1283),Vector2(949,1301),Vector2(876,1311),
	Vector2(808,1321),Vector2(750,1318),Vector2(683,1299),Vector2(631,1278)])
var shelf := PackedVector2Array([
	Vector2(39,217),Vector2(63,177),Vector2(93,147),Vector2(127,130),
	Vector2(207,125),Vector2(257,131),Vector2(303,152),Vector2(327,169),
	Vector2(307,191),Vector2(271,211),Vector2(224,211),Vector2(182,229),
	Vector2(136,224),Vector2(112,233),Vector2(62,241)])
var left_rough := PackedVector2Array([
	Vector2(0,442),Vector2(57,412),Vector2(133,396),Vector2(208,393),
	Vector2(277,399),Vector2(327,425),Vector2(349,473),Vector2(336,499),
	Vector2(296,524),Vector2(255,558),Vector2(273,609),Vector2(250,663),
	Vector2(235,700),Vector2(256,734),Vector2(299,767),Vector2(328,856),
	Vector2(354,891),Vector2(431,942),Vector2(448,1004),Vector2(486,1036),
	Vector2(589,1061),Vector2(659,1064),Vector2(716,1044),Vector2(742,1000),
	Vector2(758,952),Vector2(815,918),Vector2(872,900),Vector2(939,864),
	Vector2(999,856),Vector2(1061,877),Vector2(1114,924),Vector2(1140,1004),
	Vector2(1088,1069),Vector2(1020,1097),Vector2(976,1116),Vector2(905,1150),
	Vector2(790,1176),Vector2(697,1218),Vector2(624,1230),Vector2(550,1230),
	Vector2(450,1224),Vector2(363,1206),Vector2(274,1169),Vector2(211,1124),
	Vector2(159,1076),Vector2(103,1034),Vector2(63,1001),Vector2(15,973),
	Vector2(0,969)])
var heavy_grass := PackedVector2Array([
	Vector2(0,624),Vector2(24,666),Vector2(47,714),Vector2(42,762),
	Vector2(54,823),Vector2(76,895),Vector2(106,963),Vector2(155,1036),
	Vector2(218,1084),Vector2(285,1138),Vector2(362,1190),Vector2(393,1208),
	Vector2(369,1230),Vector2(0,1118)])
# Per stand: x, y, elliptical footprint radii and canopy height over local ground.
const TREES := [[Vector2(43,205),Vector2(34,41),53.0],
	[Vector2(274,141),Vector2(26,29),40.0],
	[Vector2(421,197),Vector2(55,40),43.0],
	[Vector2(492,260),Vector2(42,31),41.0],
	[Vector2(644,273),Vector2(53,43),48.0],
	[Vector2(811,308),Vector2(48,35),55.0],
	[Vector2(939,337),Vector2(46,36),52.0],
	[Vector2(1057,458),Vector2(53,48),57.0],
	[Vector2(1110,860),Vector2(44,52),59.0],
	[Vector2(1142,1051),Vector2(31,51),54.0],
	[Vector2(35,517),Vector2(36,47),59.0],
	[Vector2(28,744),Vector2(36,46),41.0],
	[Vector2(53,919),Vector2(47,49),56.0],
	[Vector2(56,1160),Vector2(53,72),63.0],
	[Vector2(367,1220),Vector2(45,43),36.0]]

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
