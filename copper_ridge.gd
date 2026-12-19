extends RefCounted

const SIZE := Vector2(1161, 1354)
const TEE := Vector2(519, 1266)
const CUP := Vector2(325, 165)
const PIXELS_PER_YARD := 2.6

var green := PackedVector2Array([
	Vector2(250, 162), Vector2(269, 143), Vector2(300, 133), Vector2(340, 133),
	Vector2(376, 143), Vector2(397, 157), Vector2(398, 175), Vector2(377, 188),
	Vector2(344, 195), Vector2(306, 195), Vector2(271, 185), Vector2(253, 173)])
var sand := [
	PackedVector2Array([Vector2(387, 135), Vector2(400, 124), Vector2(426, 125),
		Vector2(440, 134), Vector2(464, 141), Vector2(465, 151), Vector2(451, 159),
		Vector2(433, 156), Vector2(418, 144), Vector2(403, 141)]),
	PackedVector2Array([Vector2(195, 207), Vector2(208, 195), Vector2(237, 188),
		Vector2(261, 195), Vector2(267, 209), Vector2(303, 218), Vector2(321, 232),
		Vector2(310, 243), Vector2(281, 249), Vector2(251, 249), Vector2(235, 238),
		Vector2(233, 224), Vector2(206, 220)]),
	PackedVector2Array([Vector2(741, 581), Vector2(759, 563), Vector2(804, 549),
		Vector2(824, 541), Vector2(822, 524), Vector2(839, 511), Vector2(863, 507),
		Vector2(884, 515), Vector2(897, 533), Vector2(887, 551), Vector2(856, 561),
		Vector2(842, 582), Vector2(827, 598), Vector2(798, 607), Vector2(767, 604),
		Vector2(746, 595)])
]
var pool := PackedVector2Array([
	Vector2(88, 782), Vector2(137, 771), Vector2(174, 757), Vector2(197, 736),
	Vector2(247, 731), Vector2(270, 741), Vector2(271, 753), Vector2(253, 769),
	Vector2(222, 785), Vector2(209, 811), Vector2(177, 808), Vector2(149, 815),
	Vector2(122, 800), Vector2(98, 796)])
var creek := Geometry2D.offset_polyline(PackedVector2Array([
	Vector2(34, 254), Vector2(16, 272), Vector2(20, 294), Vector2(61, 329),
	Vector2(31, 368), Vector2(41, 391), Vector2(123, 438), Vector2(144, 464),
	Vector2(90, 521), Vector2(104, 543), Vector2(135, 569), Vector2(117, 590),
	Vector2(57, 623), Vector2(32, 664), Vector2(50, 686), Vector2(100, 725),
	Vector2(88, 760), Vector2(99, 786), Vector2(146, 832), Vector2(150, 844),
	Vector2(131, 870), Vector2(168, 891), Vector2(199, 915), Vector2(155, 952)]),
	8.0, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)
var fairway := PackedVector2Array([
	Vector2(179, 176), Vector2(187, 150), Vector2(242, 125), Vector2(320, 117),
	Vector2(402, 132), Vector2(437, 179), Vector2(451, 206), Vector2(510, 232),
	Vector2(619, 266), Vector2(733, 286), Vector2(807, 317), Vector2(859, 367),
	Vector2(883, 411), Vector2(887, 457), Vector2(862, 493), Vector2(819, 515),
	Vector2(804, 548), Vector2(746, 579), Vector2(715, 636), Vector2(661, 690),
	Vector2(633, 743), Vector2(635, 780), Vector2(665, 831), Vector2(681, 881),
	Vector2(674, 925), Vector2(648, 972), Vector2(605, 1019), Vector2(598, 1064),
	Vector2(617, 1090), Vector2(586, 1145), Vector2(568, 1203), Vector2(577, 1305),
	Vector2(559, 1328), Vector2(477, 1328), Vector2(454, 1314), Vector2(454, 1192),
	Vector2(464, 1118), Vector2(449, 1071), Vector2(414, 1041), Vector2(353, 1024),
	Vector2(303, 977), Vector2(246, 928), Vector2(222, 872), Vector2(218, 814),
	Vector2(234, 787), Vector2(279, 758), Vector2(275, 723), Vector2(278, 683),
	Vector2(322, 635), Vector2(399, 607), Vector2(482, 591), Vector2(530, 555),
	Vector2(599, 531), Vector2(636, 504), Vector2(648, 460), Vector2(637, 413),
	Vector2(606, 376), Vector2(555, 341), Vector2(487, 317), Vector2(408, 306),
	Vector2(351, 281), Vector2(313, 242), Vector2(267, 222), Vector2(217, 220)])
var playable := PackedVector2Array([
	Vector2(0, 102), Vector2(511, 82), Vector2(637, 194), Vector2(831, 265),
	Vector2(980, 356), Vector2(958, 493), Vector2(888, 589), Vector2(784, 772),
	Vector2(805, 902), Vector2(778, 1109), Vector2(714, 1276), Vector2(673, 1354),
	Vector2(345, 1354), Vector2(241, 1210), Vector2(132, 1041), Vector2(0, 968)])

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
const TREE_STANDS := [[Vector2(113,402),Vector2(57,76),61.0],
	[Vector2(307,473),Vector2(55,91),68.0],
	[Vector2(541,504),Vector2(57,85),59.0],
	[Vector2(170,650),Vector2(56,80),60.0],
	[Vector2(255,967),Vector2(49,72),53.0],
	[Vector2(310,1105),Vector2(53,73),57.0],
	[Vector2(149,1141),Vector2(49,80),57.0],
	[Vector2(697,1071),Vector2(53,61),58.0],
	[Vector2(772,830),Vector2(52,92),62.0],
	[Vector2(998,443),Vector2(64,73),64.0],
	[Vector2(599,209),Vector2(52,50),54.0],
	[Vector2(373,114),Vector2(58,50),55.0]]

func tree_canopy(point: Vector2) -> Vector2:
	return TreeTrace.canopy_at(world_to_art(point), TREE_STANDS)

func low_lane(point: Vector2) -> bool:
	var at := world_to_art(point)
	return Rect2(297, 521, 28, 32).has_point(at)
