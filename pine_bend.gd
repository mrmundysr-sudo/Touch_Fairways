extends RefCounted

# Coordinates measured on the approved 1672 × 941 Pine Bend illustration.
const ART_SIZE := Vector2(1254.0, 1253.3)
const ORIGIN := Vector2(970.0, 19.6)
const YARD := Vector2(1.8125, 1.8624)
const TEE := Vector2(917.1, 933.7)
const CUP := Vector2(995.1, 144.3)

const GREEN := [Vector2(892.9, 147.7), Vector2(906.7, 116.6), Vector2(944.8, 95.8),
	Vector2(989.0, 91.2), Vector2(1030.6, 99.3), Vector2(1055.7, 121.2), Vector2(1060.9, 146.6),
	Vector2(1046.2, 169.7), Vector2(1008.9, 188.1), Vector2(963.0, 193.9), Vector2(918.9, 178.9)]
const POND := [Vector2(1086.9, 405.1), Vector2(1129.3, 369.3), Vector2(1172.6, 354.3),
	Vector2(1217.6, 362.4), Vector2(1272.2, 391.2), Vector2(1312.0, 433.9), Vector2(1299.0, 475.5),
	Vector2(1267.9, 509.0), Vector2(1241.9, 541.3), Vector2(1230.6, 585.1), Vector2(1209.8, 634.8),
	Vector2(1179.5, 653.2), Vector2(1139.7, 627.8), Vector2(1101.6, 602.4), Vector2(1072.1, 558.6),
	Vector2(1054.0, 515.9), Vector2(1058.3, 468.6), Vector2(1078.2, 440.9)]
const LOWER_SAND := [Vector2(686.8, 526.3), Vector2(715.3, 510.1), Vector2(748.2, 514.7),
	Vector2(776.0, 532.0), Vector2(789.8, 558.6), Vector2(783.8, 586.3), Vector2(760.4, 608.2),
	Vector2(735.3, 622.1), Vector2(710.1, 617.4), Vector2(685.9, 602.4), Vector2(683.3, 593.2),
	Vector2(697.2, 577.0), Vector2(713.6, 567.8), Vector2(712.7, 555.1), Vector2(695.4, 542.4)]
const UPPER_SAND := [Vector2(1033.2, 192.7), Vector2(1046.2, 176.6), Vector2(1064.3, 166.2),
	Vector2(1074.7, 151.2), Vector2(1092.9, 151.2), Vector2(1110.2, 166.2), Vector2(1110.2, 183.5),
	Vector2(1092.9, 204.3), Vector2(1071.3, 212.4), Vector2(1045.3, 207.7)]
const FAIRWAY := [Vector2(885.9, 136.2), Vector2(920.6, 102.7), Vector2(995.1, 83.1),
	Vector2(1056.6, 101.6), Vector2(1121.5, 176.6), Vector2(1151.0, 238.9), Vector2(1168.3, 304.7),
	Vector2(1143.2, 349.7), Vector2(1100.7, 387.8), Vector2(1080.8, 432.8), Vector2(1053.1, 481.3),
	Vector2(1043.6, 524.0), Vector2(1054.0, 574.7), Vector2(1042.7, 648.6), Vector2(1037.5, 709.8),
	Vector2(1065.2, 783.6), Vector2(1060.9, 835.6), Vector2(1021.0, 892.1), Vector2(1008.1, 962.5),
	Vector2(966.5, 992.5), Vector2(899.8, 1005.2), Vector2(840.0, 978.7), Vector2(818.4, 919.8),
	Vector2(805.4, 848.3), Vector2(789.0, 810.2), Vector2(762.1, 773.2), Vector2(721.4, 745.5),
	Vector2(682.4, 695.9), Vector2(668.6, 657.8), Vector2(683.3, 615.1), Vector2(680.7, 540.1),
	Vector2(691.1, 503.2), Vector2(735.3, 467.4), Vector2(789.0, 439.7), Vector2(849.6, 401.6),
	Vector2(896.3, 360.1), Vector2(916.3, 313.9), Vector2(891.1, 267.7), Vector2(844.4, 241.2),
	Vector2(829.7, 225.0), Vector2(848.7, 178.9)]

var lies := {
	"Water": PackedVector2Array(POND),
	"Bunker": PackedVector2Array(LOWER_SAND),
	"Green": PackedVector2Array(GREEN),
	"Fairway": PackedVector2Array(FAIRWAY)
}
var upper_sand := PackedVector2Array(UPPER_SAND)

static func art_to_world(point: Vector2) -> Vector2:
	return (point - ORIGIN) / YARD

static func world_to_art(point: Vector2) -> Vector2:
	return ORIGIN + point * YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, upper_sand):
		return "Bunker"
	for lie: String in lies:
		if Geometry2D.is_point_in_polygon(at, lies[lie]):
			return lie
	if not Rect2(742, 50, 640, 855).has_point(at):
		return "Out of bounds"
	return "Rough"


## Traced stand footprints from the approved course illustration.
const TreeTrace = preload("res://course_terrain_trace.gd")
const TREE_STANDS := [[Vector2(577.6, 223.9),Vector2(50.2, 60.0),69.0],
	[Vector2(603.6, 520.5),Vector2(51.1, 50.8),64.0],
	[Vector2(570.7, 789.4),Vector2(64.1, 57.7),64.0],
	[Vector2(756.9, 407.4),Vector2(54.6, 64.6),55.0],
	[Vector2(789.8, 286.2),Vector2(43.3, 46.2),48.0],
	[Vector2(1223.7, 382.0),Vector2(51.1, 50.8),62.0],
	[Vector2(1373.5, 428.2),Vector2(57.2, 54.2),66.0],
	[Vector2(1281.7, 814.8),Vector2(59.8, 62.3),70.0],
	[Vector2(1220.2, 982.1),Vector2(50.2, 62.3),65.0],
	[Vector2(1427.2, 885.2),Vector2(64.1, 64.6),72.0],
	[Vector2(1124.1, 173.1),Vector2(44.2, 49.6),48.0]]

func tree_canopy(point: Vector2) -> Vector2:
	return TreeTrace.canopy_at(world_to_art(point), TREE_STANDS)

func low_lane(point: Vector2) -> bool:
	var at := world_to_art(point)
	return Rect2(720, 435, 30, 34).has_point(at)
