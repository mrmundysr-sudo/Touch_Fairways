extends RefCounted

# Coordinates measured on the approved 1672 × 941 Pine Bend illustration.
const ART_SIZE := Vector2(1672, 941)
const ORIGIN := Vector2(1120, 17)
const YARD := Vector2(1.8125, 1.8624)
const TEE := Vector2(1059, 809)
const CUP := Vector2(1149, 125)

const GREEN := [Vector2(1031, 128), Vector2(1047, 101), Vector2(1091, 83),
	Vector2(1142, 79), Vector2(1190, 86), Vector2(1219, 105), Vector2(1225, 127),
	Vector2(1208, 147), Vector2(1165, 163), Vector2(1112, 168), Vector2(1061, 155)]
const POND := [Vector2(1255, 351), Vector2(1304, 320), Vector2(1354, 307),
	Vector2(1406, 314), Vector2(1469, 339), Vector2(1515, 376), Vector2(1500, 412),
	Vector2(1464, 441), Vector2(1434, 469), Vector2(1421, 507), Vector2(1397, 550),
	Vector2(1362, 566), Vector2(1316, 544), Vector2(1272, 522), Vector2(1238, 484),
	Vector2(1217, 447), Vector2(1222, 406), Vector2(1245, 382)]
const LOWER_SAND := [Vector2(793, 456), Vector2(826, 442), Vector2(864, 446),
	Vector2(896, 461), Vector2(912, 484), Vector2(905, 508), Vector2(878, 527),
	Vector2(849, 539), Vector2(820, 535), Vector2(792, 522), Vector2(789, 514),
	Vector2(805, 500), Vector2(824, 492), Vector2(823, 481), Vector2(803, 470)]
const UPPER_SAND := [Vector2(1193, 167), Vector2(1208, 153), Vector2(1229, 144),
	Vector2(1241, 131), Vector2(1262, 131), Vector2(1282, 144), Vector2(1282, 159),
	Vector2(1262, 177), Vector2(1237, 184), Vector2(1207, 180)]
const FAIRWAY := [Vector2(1023, 118), Vector2(1063, 89), Vector2(1149, 72),
	Vector2(1220, 88), Vector2(1295, 153), Vector2(1329, 207), Vector2(1349, 264),
	Vector2(1320, 303), Vector2(1271, 336), Vector2(1248, 375), Vector2(1216, 417),
	Vector2(1205, 454), Vector2(1217, 498), Vector2(1204, 562), Vector2(1198, 615),
	Vector2(1230, 679), Vector2(1225, 724), Vector2(1179, 773), Vector2(1164, 834),
	Vector2(1116, 860), Vector2(1039, 871), Vector2(970, 848), Vector2(945, 797),
	Vector2(930, 735), Vector2(911, 702), Vector2(880, 670), Vector2(833, 646),
	Vector2(788, 603), Vector2(772, 570), Vector2(789, 533), Vector2(786, 468),
	Vector2(798, 436), Vector2(849, 405), Vector2(911, 381), Vector2(981, 348),
	Vector2(1035, 312), Vector2(1058, 272), Vector2(1029, 232), Vector2(975, 209),
	Vector2(958, 195), Vector2(980, 155)]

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
const TREE_STANDS := [[Vector2(667,194),Vector2(58,52),69.0],
	[Vector2(697,451),Vector2(59,44),64.0],
	[Vector2(659,684),Vector2(74,50),64.0],
	[Vector2(874,353),Vector2(63,56),55.0],
	[Vector2(912,248),Vector2(50,40),48.0],
	[Vector2(1413,331),Vector2(59,44),62.0],
	[Vector2(1586,371),Vector2(66,47),66.0],
	[Vector2(1480,706),Vector2(69,54),70.0],
	[Vector2(1409,851),Vector2(58,54),65.0],
	[Vector2(1648,767),Vector2(74,56),72.0],
	[Vector2(1298,150),Vector2(51,43),48.0]]

func tree_canopy(point: Vector2) -> Vector2:
	return TreeTrace.canopy_at(world_to_art(point), TREE_STANDS)

func low_lane(point: Vector2) -> bool:
	var at := world_to_art(point)
	return Rect2(720, 435, 30, 34).has_point(at)
