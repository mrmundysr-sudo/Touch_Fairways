extends RefCounted
## Traced from the approved 1448 x 1086 course art.
const SIZE := Vector2(1448, 1086)
const TEE := Vector2(700, 989)
const CUP := Vector2(729, 91)
const LANDING := Vector2(1100, 725)
const PIXELS_PER_YARD := 2.32
const Ground = preload("res://course_terrain_trace.gd")

var near_fairway := PackedVector2Array([
	Vector2(310,775),Vector2(347,720),Vector2(356,657),Vector2(351,603),
	Vector2(365,549),Vector2(395,498),Vector2(435,451),Vector2(430,424),
	Vector2(396,394),Vector2(441,389),Vector2(530,402),Vector2(633,393),
	Vector2(715,394),Vector2(729,425),Vector2(734,459),Vector2(713,496),
	Vector2(674,534),Vector2(671,562),Vector2(697,601),Vector2(724,647),
	Vector2(763,684),Vector2(811,705),Vector2(868,711),Vector2(952,690),
	Vector2(1041,665),Vector2(1117,626),Vector2(1187,568),Vector2(1240,507),
	Vector2(1259,464),Vector2(1247,426),Vector2(1214,393),Vector2(1161,358),
	Vector2(1119,318),Vector2(1090,277),Vector2(1050,249),Vector2(977,215),
	Vector2(899,194),Vector2(822,166),Vector2(748,148),Vector2(691,143),
	Vector2(619,135),Vector2(584,118),Vector2(558,91),Vector2(598,70),
	Vector2(667,62),Vector2(756,64),Vector2(823,69),Vector2(889,85),
	Vector2(894,105),Vector2(853,126),Vector2(832,141),Vector2(880,156),
	Vector2(978,179),Vector2(1069,200),Vector2(1124,225),Vector2(1150,256),
	Vector2(1171,279),Vector2(1232,299),Vector2(1300,331),Vector2(1353,368),
	Vector2(1398,407),Vector2(1423,453),Vector2(1425,509),Vector2(1410,571),
	Vector2(1380,623),Vector2(1334,672),Vector2(1289,714),Vector2(1200,755),
	Vector2(1114,791),Vector2(1023,836),Vector2(939,871),Vector2(884,914),
	Vector2(795,923),Vector2(705,921),Vector2(600,917),Vector2(482,915),
	Vector2(458,883),Vector2(418,852),Vector2(378,821),Vector2(329,804)])
var tee_pad := PackedVector2Array([
	Vector2(444,1040),Vector2(460,986),Vector2(487,937),Vector2(537,922),
	Vector2(633,920),Vector2(730,922),Vector2(833,925),Vector2(892,937),
	Vector2(916,974),Vector2(935,1034),Vector2(900,1047),Vector2(809,1055),
	Vector2(689,1059),Vector2(550,1058)])
var green := PackedVector2Array([
	Vector2(624,92),Vector2(645,80),Vector2(698,72),Vector2(753,71),
	Vector2(797,78),Vector2(827,90),Vector2(817,103),Vector2(781,112),
	Vector2(728,116),Vector2(675,111),Vector2(641,105)])
var bunker := PackedVector2Array([
	Vector2(605,445),Vector2(624,432),Vector2(660,424),Vector2(692,422),
	Vector2(718,428),Vector2(726,435),Vector2(702,445),Vector2(678,455),
	Vector2(648,459),Vector2(624,454)])

static func art_to_world(point: Vector2) -> Vector2:
	return (point - TEE) / PIXELS_PER_YARD

static func world_to_art(point: Vector2) -> Vector2:
	return TEE + point * PIXELS_PER_YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, green):
		return "Green"
	if Geometry2D.is_point_in_polygon(at, bunker):
		return "Bunker"
	if Geometry2D.is_point_in_polygon(at, tee_pad) or Geometry2D.is_point_in_polygon(at, near_fairway):
		return "Fairway"
	return "Rough" if Ground.edge_distance(at, near_fairway) < 35.0 else "Out of bounds"

func elevation_feet(point: Vector2) -> float:
	return 10.0 + 29.0 * (1.0 - smoothstep(105.0, 910.0, world_to_art(point).y))

func blocks_flight(point: Vector2, clearance_feet: float) -> bool:
	var at := world_to_art(point)
	# Stone arch roughly centered over the fairway throat.
	# Opening is lower in the middle; stone blocks above the opening and outside the span.
	if at.y < 480.0 or at.y > 680.0 or at.x < 280.0 or at.x > 980.0:
		return false
	var mid_x := 620.0
	var half_span := 210.0
	var dx := absf(at.x - mid_x) / half_span
	if dx > 1.0:
		# Outside the arch span — solid rock if high enough
		return clearance_feet > 40.0 and clearance_feet < 140.0
	# Inside the arch: opening height is highest in the center
	var opening_height := 95.0 * (1.0 - dx * dx)
	var rock_top := 150.0
	# Block if the ball is above the opening (hitting stone) but below the top of the rock
	return clearance_feet > opening_height and clearance_feet < rock_top

static func rock_occludes_view(from: Vector2) -> bool:
	# True when the ball is past the arch and looking back toward the tee side
	var at := world_to_art(from)
	return at.y < 520.0
