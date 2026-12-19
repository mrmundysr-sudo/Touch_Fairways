extends RefCounted
## Terrain traced from the approved 1448 x 1086 plate.
const SIZE := Vector2(1448, 1086)
const TEE := Vector2(703, 1001)
const CUP := Vector2(911, 139)
const LANDING := Vector2(817, 170)
const PIXELS_PER_YARD := 5.1

var tee_pad := PackedVector2Array([
	Vector2(515,1086),Vector2(538,1014),Vector2(557,973),Vector2(586,948),
	Vector2(629,938),Vector2(720,939),Vector2(786,943),Vector2(825,956),
	Vector2(848,980),Vector2(868,1025),Vector2(883,1086)])
var green := PackedVector2Array([
	Vector2(472,237),Vector2(508,216),Vector2(567,203),Vector2(629,190),
	Vector2(685,171),Vector2(741,165),Vector2(786,151),Vector2(818,132),
	Vector2(862,119),Vector2(911,113),Vector2(956,114),Vector2(984,122),
	Vector2(986,137),Vector2(965,153),Vector2(922,170),Vector2(876,194),
	Vector2(824,212),Vector2(773,230),Vector2(716,251),Vector2(648,266),
	Vector2(575,271),Vector2(518,266),Vector2(483,254)])
var bunker := PackedVector2Array([
	Vector2(686,151),Vector2(700,144),Vector2(720,145),Vector2(727,136),
	Vector2(742,135),Vector2(750,143),Vector2(774,142),Vector2(781,150),
	Vector2(768,158),Vector2(743,163),Vector2(716,162),Vector2(694,158)])
var island := PackedVector2Array([
	Vector2(423,242),Vector2(448,221),Vector2(487,205),Vector2(551,188),
	Vector2(619,171),Vector2(659,150),Vector2(688,132),Vector2(738,114),
	Vector2(802,118),Vector2(865,106),Vector2(933,105),Vector2(988,108),
	Vector2(1036,126),Vector2(1047,153),Vector2(1063,194),Vector2(1033,210),
	Vector2(980,229),Vector2(916,247),Vector2(853,262),Vector2(779,265),
	Vector2(716,280),Vector2(638,284),Vector2(561,284),Vector2(494,273),
	Vector2(453,261)])
var lake := PackedVector2Array([
	Vector2(0,116),Vector2(159,104),Vector2(308,96),Vector2(506,86),
	Vector2(659,68),Vector2(800,54),Vector2(976,48),Vector2(1137,53),
	Vector2(1280,63),Vector2(1448,84),Vector2(1448,1055),Vector2(1354,1045),
	Vector2(1219,1059),Vector2(1109,1027),Vector2(1020,976),Vector2(911,942),
	Vector2(860,910),Vector2(810,898),Vector2(736,913),Vector2(636,912),
	Vector2(544,918),Vector2(460,956),Vector2(344,961),Vector2(299,920),
	Vector2(265,862),Vector2(186,835),Vector2(84,814),Vector2(0,802)])

static func art_to_world(point: Vector2) -> Vector2:
	return (point - TEE) / PIXELS_PER_YARD

static func world_to_art(point: Vector2) -> Vector2:
	return TEE + point * PIXELS_PER_YARD

func surface(point: Vector2) -> String:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, tee_pad):
		return "Fairway"
	if Geometry2D.is_point_in_polygon(at, bunker):
		return "Bunker"
	if Geometry2D.is_point_in_polygon(at, green):
		return "Green"
	if Geometry2D.is_point_in_polygon(at, island):
		# The rocky face on the right is outside the playable island turf.
		return "Rough" if at.x < 850.0 else "Out of bounds"
	return "Water" if Geometry2D.is_point_in_polygon(at, lake) else "Out of bounds"

func elevation_feet(point: Vector2) -> float:
	var at := world_to_art(point)
	if Geometry2D.is_point_in_polygon(at, island):
		return 14.0 + 5.0 * (1.0 - smoothstep(135.0, 260.0, at.y))
	if at.y >= 900.0:
		return 21.0 * smoothstep(900.0, 978.0, at.y)
	return 0.0
