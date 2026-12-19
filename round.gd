extends RefCounted
## World units are yards. Drawing and input projections are kept in the scene.
const SwitchbackShelf = preload("res://switchback_shelf.gd")
const FinalCarry = preload("res://final_carry.gd")
const CatchBasin = preload("res://catch_basin.gd")
const NeedleGate = preload("res://needle_gate.gd")
const DownlookRidge = preload("res://downlook_ridge.gd")
const SandstoneDivide = preload("res://sandstone_divide.gd")
const OpenWater = preload("res://open_water.gd")
const Stonebridge = preload("res://stonebridge_crossing.gd")
const CraterShelf = preload("res://crater_shelf.gd")
const GaleBluff = preload("res://gale_bluff.gd")
const CedarRun = preload("res://cedar_run.gd")
const PinewaterIsle = preload("res://pinewater_isle.gd")
const HemlockFork = preload("res://hemlock_fork.gd")
const QuarryShelf = preload("res://quarry_shelf.gd")
const AlderCrossing = preload("res://alder_crossing.gd")
const CopperRidge = preload("res://copper_ridge.gd")
const MirrorPond = preload("res://mirror_pond.gd")
const PineBend = preload("res://pine_bend.gd")
const GreenContours = preload("res://green_contours.gd")
const WeatherState = preload("res://weather_conditions.gd")

signal contact
signal event(name: String)
signal changed
signal settled
signal landscape_effect(kind: StringName, position: Vector2)

const HOLES: Array[Dictionary] = [
	{"name":"Pine Bend","par":4,"tee":(PineBend.TEE - PineBend.ORIGIN) / PineBend.YARD,"cup":(PineBend.CUP - PineBend.ORIGIN) / PineBend.YARD,"wind":Vector2(5,0),
	"route":[Vector3(13,43,23),Vector3(20,105,36),Vector3(34,172,31),Vector3(-17,251,36),Vector3(-32,325,38),Vector3(-10,433,31),Vector3(-10,449,27)],
	"water":[Vector4(82,239,28,65)], "sand":[Vector4(-59,267,11,21),Vector4(43,78,9,18)]},
	{"name":"Mirror Pond","par":3,"tee":Vector2.ZERO,"cup":(MirrorPond.CUP - MirrorPond.TEE) / MirrorPond.PIXELS_PER_YARD,"wind":Vector2(-7,-2),
	"route":[Vector3(8,101,26),Vector3(5,130,34),Vector3(9,166,27),Vector3(-18,220,28),Vector3(-11,292,27),Vector3(-11,310,26)],
	"water":[Vector4(-3,202,52,35),Vector4(77,299,36,100)], "sand":[Vector4(42,141,10,16),Vector4(-24,111,10,10)]},
	{"name":"Copper Ridge","par":5,"tee":Vector2.ZERO,"cup":(CopperRidge.CUP - CopperRidge.TEE) / CopperRidge.PIXELS_PER_YARD,"wind":Vector2(9,3),
	"route":[Vector3(-36,27,23),Vector3(-39,94,32),Vector3(-20,176,25),Vector3(24,230,32),Vector3(47,308,32),Vector3(39,384,33),Vector3(26,474,28)],
	"water":[Vector4(-53,311,32,60),Vector4(90,106,24,58)],"sand":[Vector4(10,165,12,17),Vector4(70,265,10,24),Vector4(-63,62,9,13)]},
	{"name":"Alder Crossing","par":4,"tee":Vector2.ZERO,
	"cup":(AlderCrossing.CUP - AlderCrossing.TEE) / AlderCrossing.PIXELS_PER_YARD,"wind":Vector2(-4,2)},
	{"name":"Quarry Shelf","par":3,"tee":Vector2.ZERO,
	"cup":(QuarryShelf.CUP - QuarryShelf.TEE) / QuarryShelf.PIXELS_PER_YARD,"wind":Vector2(2,-3)},
	{"name":"Hemlock Fork","par":4,"tee":Vector2.ZERO,
	"cup":(HemlockFork.CUP - HemlockFork.TEE) / HemlockFork.PIXELS_PER_YARD,"wind":Vector2(5,1)},
	{"name":"Pinewater Isle","par":3,"tee":Vector2.ZERO,
	"cup":(PinewaterIsle.CUP - PinewaterIsle.TEE) / PinewaterIsle.PIXELS_PER_YARD,"wind":Vector2(6,1)},
	{"name":"Cedar Run","par":4,"tee":Vector2.ZERO,
	"cup":(CedarRun.CUP - CedarRun.TEE) / CedarRun.PIXELS_PER_YARD,"wind":Vector2(-3,-2)},
	{"name":"Gale Bluff","par":4,"tee":Vector2.ZERO,
	"cup":(GaleBluff.CUP - GaleBluff.TEE) / GaleBluff.PIXELS_PER_YARD,"wind":Vector2(15,-14)},
	{"name":"Crater Shelf","par":4,"tee":Vector2.ZERO,
	"cup":(CraterShelf.CUP - CraterShelf.TEE) / CraterShelf.PIXELS_PER_YARD,"wind":Vector2(4,-2)},
	{"name":"Stonebridge Crossing","par":4,"tee":Vector2.ZERO,
	"cup":(Stonebridge.CUP - Stonebridge.TEE) / Stonebridge.PIXELS_PER_YARD,"wind":Vector2(2,-1)},
	{"name":"Open Water","par":3,"tee":Vector2.ZERO,
	"cup":(OpenWater.CUP - OpenWater.TEE) / OpenWater.PIXELS_PER_YARD,"wind":Vector2(2,-2)},
	{"name":"Sandstone Divide","par":5,"tee":Vector2.ZERO,
	"cup":(SandstoneDivide.CUP - SandstoneDivide.TEE) / SandstoneDivide.PIXELS_PER_YARD,"wind":Vector2(-3,1)},
	{"name":"Downlook Ridge","par":4,"tee":Vector2.ZERO,
	"cup":(DownlookRidge.CUP - DownlookRidge.TEE) / DownlookRidge.PIXELS_PER_YARD,"wind":Vector2(-2,3)},
	{"name":"Needle Gate","par":4,"tee":Vector2.ZERO,
	"cup":(NeedleGate.CUP - NeedleGate.TEE) / NeedleGate.PIXELS_PER_YARD,"wind":Vector2(1,-1)},
	{"name":"Catch Basin","par":3,"tee":Vector2.ZERO,
	"cup":(CatchBasin.CUP - CatchBasin.TEE) / CatchBasin.PIXELS_PER_YARD,"wind":Vector2(-2,1)},
	{"name":"Switchback Shelf","par":5,"tee":Vector2.ZERO,
	"cup":(SwitchbackShelf.CUP - SwitchbackShelf.TEE) / SwitchbackShelf.PIXELS_PER_YARD,"wind":Vector2(3,-2)},
	{"name":"Final Carry","par":5,"tee":Vector2.ZERO,
	"cup":(FinalCarry.CUP - FinalCarry.TEE) / FinalCarry.PIXELS_PER_YARD,"wind":Vector2(9,-6)}
]
const CLUBS: Array[Dictionary] = [
	{"name":"Driver","range":250.0,"lift":39.0,"roll":0.115},
	{"name":"Iron","range":180.0,"lift":47.0,"roll":0.065},
	{"name":"Wedge","range":90.0,"lift":39.0,"roll":0.035},
	{"name":"Putter","range":34.0,"lift":0.0,"roll":0.0}
]
enum { AIM, METER, STRIKE_READY, FLIGHT, ROLL, HOLED, ROUND_DONE, ARMED }
const MAX_STROKES := 12
const NEAR_MISS_YARDS := 0.18
const PUTT_CUP_RADIUS := 0.65
const PUTT_LIP_RADIUS := 1.05
const PUTT_MAX_CAPTURE_SPEED := 7.2
const PUTT_FRICTION := 4.8
const PUTT_SLOPE_GRAVITY := 2.45
const POWER_SWEEP := 0.93
const RETURN_SWEEP := 0.72
const CONTACT_WINDOW := 0.042
const MISS_RANGE := 0.25
const CONTACT_TIME := 0.39
var pinewater_isle := PinewaterIsle.new()
var cedar_run := CedarRun.new()
var switchback_shelf := SwitchbackShelf.new()
var final_carry := FinalCarry.new()
var catch_basin := CatchBasin.new()
var needle_gate := NeedleGate.new()
var downlook_ridge := DownlookRidge.new()
var sandstone_divide := SandstoneDivide.new()
var open_water := OpenWater.new()
var stonebridge := Stonebridge.new()
var crater_shelf := CraterShelf.new()
var gale_bluff := GaleBluff.new()
var pine_bend := PineBend.new()
var mirror_pond := MirrorPond.new()
var copper_ridge := CopperRidge.new()
var alder_crossing := AlderCrossing.new()
var quarry_shelf := QuarryShelf.new()
var hemlock_fork := HemlockFork.new()
var hole_index := 0
var state := AIM
var ball := Vector2.ZERO
var aim := Vector2.UP
var aim_yards := 0.0
var club := 0
var strokes := 0
var scores: Array[int] = []
var message := ""
var meter_time := 0.0
var power := 0.0
var locked_cursor := 0.0
var curve := Vector2.ZERO
var swing_time := 0.0
var shot_time := 0.0
var duration := 1.0
var height := 0.0
var shot_start := Vector2.ZERO
var landing := Vector2.ZERO
var finish := Vector2.ZERO
var roll_start := Vector2.ZERO
var putt_lateral := Vector2.ZERO
var putt_duration_scale := 1.0
var putt_vel := Vector2.ZERO
var putt_sim_time := 0.0
var _lip_deflected := false
var carry_last := 0.0
var best := 0
var last_picked_up := false
var round_picked_up := false
var muted := false
var weather := WeatherState.new()
var shot_contact: StringName = &""
var shot_outcome: StringName = &""
var shot_club := 0
var shot_penalty := false
var shot_conditions := PackedByteArray()
var _bunker_effect_shown := false
var _heard_lip := false
var _near_fast_lip := false
const BUNKER_CARRY := [0.10, 0.20, 0.30]
const ROUGH_CARRY := [0.05, 0.10, 0.20]
var bunker_burial := 0
var shot_tree_hit := false
var _arrival_drop := 0.0
var _apex_feet := 0.0
var _start_feet := 0.0
var _planned_feet := 0.0
var _planned_landing := Vector2.ZERO
var _stone_contact := false
var _tree_u := 2.0
var _tree_point := Vector2.ZERO
var _tree_height := 0.0
var _tree_end_u := 1.0

func hole() -> Dictionary:
	return HOLES[hole_index]

func cup() -> Vector2:
	return hole()["cup"]

func wind() -> Vector2:
	return Vector2(weather.wind_mph)

func enable_weather(seed_value: int) -> void:
	weather.enable(seed_value)

func conditions_packet() -> PackedByteArray:
	return weather.packet()

func apply_conditions(packet: PackedByteArray) -> bool:
	if state not in [AIM, ARMED, HOLED, ROUND_DONE]:
		return false
	return weather.apply(packet)

func clear_shared_conditions() -> void:
	weather.shared = false
	_begin_weather()

static func shared_conditions(seed_value: int, index: int, sequence: int) -> PackedByteArray:
	if index < 0 or index >= HOLES.size() or sequence < 0:
		return PackedByteArray()
	var packet := WeatherState.scheduled(seed_value, index, sequence, HOLES[index]["wind"])
	# The cliff hole always opens with a strong crosswind, including an online round.
	if index == 8:
		var breeze: Vector2 = HOLES[index]["wind"]
		packet.encode_s8(2, roundi(breeze.x))
		packet.encode_s8(3, roundi(breeze.y))
	return packet

func _begin_weather() -> void:
	weather.begin_hole(hole_index, hole()["wind"])
	if hole_index == 8 and not weather.shared:
		weather.wind_mph = Vector2i(hole()["wind"])

func wet_putt_factor() -> float:
	return 1.0 - 0.22 * (weather.wetness / 100.0)

func wet_roll_factor() -> float:
	return 1.0 - 0.49 * (weather.wetness / 100.0)

func distance() -> float:
	return ball.distance_to(cup())

func begin(index: int = 0) -> void:
	hole_index = index
	_begin_weather()
	shot_contact = &""
	shot_outcome = &""
	shot_conditions = PackedByteArray()
	shot_penalty = false
	bunker_burial = 0
	shot_tree_hit = false
	ball = hole()["tee"]
	strokes = 0
	state = AIM
	shot_start = ball
	height = 0.0
	message = "Drag the aim circle. Tap SWING to arm."
	_set_defaults()
	changed.emit()

func new_round() -> void:
	scores.clear()
	round_picked_up = false
	begin()

func next_hole() -> void:
	if state == ROUND_DONE:
		new_round()
	elif state == HOLED:
		begin(hole_index + 1)

func _set_defaults() -> void:
	aim_yards = 0.0
	aim = (cup() - ball).normalized()
	if strokes == 0 and ball == hole()["tee"]:
		var landing_target := Vector2.ZERO
		match hole_index:
			9: landing_target = CraterShelf.art_to_world(CraterShelf.LANDING)
			10: landing_target = Stonebridge.art_to_world(Stonebridge.LANDING)
			11: landing_target = OpenWater.art_to_world(OpenWater.LANDING)
			12: landing_target = SandstoneDivide.art_to_world(SandstoneDivide.LANDING)
			13: landing_target = DownlookRidge.art_to_world(DownlookRidge.LANDING)
			14: landing_target = NeedleGate.art_to_world(NeedleGate.LANDING)
			16: landing_target = SwitchbackShelf.art_to_world(SwitchbackShelf.LANDING)
			17: landing_target = FinalCarry.art_to_world(FinalCarry.LANDING)
		if landing_target != Vector2.ZERO:
			aim = (landing_target - ball).normalized()
			aim_yards = ball.distance_to(landing_target)
			club = 1 if hole_index == 11 else 0
			return
	var d := distance()
	if d <= 24.0 and surface(ball) == "Green":
		club = 3
	elif d <= 85.0 or surface(ball) == "Bunker":
		club = 2
	elif d <= 170.0:
		club = 1
	else:
		club = 0

func set_aim(point: Vector2) -> void:
	var min_dist := 0.35 if surface(ball) == "Green" or club == 3 else 1.0
	if state == AIM and ball.distance_to(point) > min_dist:
		aim = (point - ball).normalized()
		aim_yards = ball.distance_to(point)

func rotate_aim(amount: float) -> void:
	if state == AIM:
		aim = aim.rotated(amount)

func cycle_club() -> void:
	if state == AIM:
		club = (club + 1) % CLUBS.size()

func corridor(y: float) -> Vector2:
	var route: Array = hole()["route"]
	if y < route.front().y or y > route.back().y:
		return Vector2(0,-1)
	for i in range(1,route.size()):
		var a: Vector3 = route[i-1]
		var b: Vector3 = route[i]
		if y <= b.y:
			var u := smoothstep(0.0,1.0,inverse_lerp(a.y,b.y,y))
			return Vector2(lerpf(a.x,b.x,u),lerpf(a.z,b.z,u))
	return Vector2.ZERO

static func in_ellipse(p: Vector2, e: Vector4) -> bool:
	return Vector2((p.x-e.x)/e.z,(p.y-e.y)/e.w).length_squared() < 1.0

func surface(p: Vector2) -> String:
	var course := _course_terrain()
	if course != null:
		return course.surface(p)
	if absf(p.x)>123.0 or p.y<13.0 or p.y>485.0:
		return "Out of bounds"
	for shape: Vector4 in hole()["water"]:
		if in_ellipse(p,shape):
			return "Water"
	for shape: Vector4 in hole()["sand"]:
		if in_ellipse(p,shape):
			return "Bunker"
	var pin := cup()
	if in_ellipse(p,Vector4(pin.x,pin.y,23,22)):
		return "Green"
	var strip := corridor(p.y)
	return "Fairway" if strip.y>0 and absf(p.x-strip.x)<strip.y else "Rough"

## Older courses have intentionally modest grade, with pronounced grades on
## the drawn bluff and quarry. World points are yards; heights are feet.
func elevation_feet(p: Vector2) -> float:
	var course := _course_terrain()
	if course != null and course.has_method("elevation_feet"):
		return course.elevation_feet(p)
	var tee: Vector2 = hole()["tee"]
	var run := cup() - tee
	var along := clampf((p - tee).dot(run) / run.length_squared(), 0.0, 1.0)
	match hole_index:
		0: return -9.0 * sin(along * PI)
		1: return 11.0 * smoothstep(0.70, 0.98, along)
		2: return 16.0 * along + 12.0 * smoothstep(0.72, 0.95, along)
		3: return 61.0 * (1.0 - smoothstep(0.03, 0.28, along)) + 7.0 * along
		4: return 17.0 * along + 14.0 * smoothstep(0.72, 1.0, along)
		5: return -11.0 * sin(along * PI) + 7.0 * along
	return 0.0

func elevation_to(target: Vector2) -> float:
	return elevation_feet(target) - elevation_feet(ball)

func rough_depth(p: Vector2) -> int:
	var course := _course_terrain()
	if course != null and course.has_method("rough_depth"):
		return clampi(course.rough_depth(p),0,2)
	if tree_canopy(p).x > 0.0:
		return 2
	# The short first cut is represented by proximity to visible mown terrain.
	for dir in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:
		if surface(p + dir * 5.0) in ["Fairway","Green"]:
			return 0
	return 1

func carry_penalty(p: Vector2 = ball) -> float:
	match surface(p):
		"Bunker": return BUNKER_CARRY[clampi(bunker_burial,0,2)]
		"Rough": return ROUGH_CARRY[rough_depth(p)]
	return 0.0

func lie_label() -> String:
	var lie := surface(ball)
	match lie:
		"Bunker":
			return "BUNKER · %s · −%d%% CARRY" % [["CLEAN","PARTLY BURIED","BURIED"][bunker_burial], roundi(carry_penalty()*100.0)]
		"Rough":
			return "ROUGH · %s · −%d%% CARRY" % [["LIGHT","REGULAR","DEEP"][rough_depth(ball)], roundi(carry_penalty()*100.0)]
	return lie.to_upper()

func _course_terrain() -> RefCounted:
	match hole_index:
		0: return pine_bend
		1: return mirror_pond
		2: return copper_ridge
		3: return alder_crossing
		4: return quarry_shelf
		5: return hemlock_fork
		6: return pinewater_isle
		7: return cedar_run
		8: return gale_bluff
		9: return crater_shelf
		10: return stonebridge
		11: return open_water
		12: return sandstone_divide
		13: return downlook_ridge
		14: return needle_gate
		15: return catch_basin
		16: return switchback_shelf
		17: return final_carry
	return null

func tree_canopy(p: Vector2) -> Vector2:
	var course := _course_terrain()
	if course != null and course.has_method("tree_canopy"):
		return course.tree_canopy(p)
	return Vector2.ZERO

func _low_lane(p: Vector2) -> bool:
	var course := _course_terrain()
	return course != null and course.has_method("low_lane") and course.low_lane(p)

func _flight_point(u: float) -> Vector2:
	return shot_start.lerp(_planned_landing - curve,u) + curve * u * u

func _flight_altitude(u: float) -> float:
	return lerpf(_start_feet,_planned_feet,u) + sin(u*PI)*_apex_feet

func flight_progress() -> float:
	return clampf(shot_time / maxf(0.001,duration*_tree_end_u),0.0,1.0)

## Normalized air path for simulation and drawing alike, after a possible
## deflection. XY uses course yards; Z is local height above ground in yards.
func sample_flight(progress: float) -> Vector3:
	var u := clampf(progress,0.0,1.0) * _tree_end_u
	var p := _flight_point(u)
	var altitude := _flight_altitude(u)
	if u >= _tree_u:
		var branch := clampf(inverse_lerp(_tree_u,_tree_end_u,u),0.0,1.0)
		p = _tree_point.lerp(landing,branch)
		altitude = lerpf(elevation_feet(_tree_point)+_tree_height,elevation_feet(landing),branch)
	return Vector3(p.x,p.y,maxf(0.0,altitude-elevation_feet(p))/3.0)

func _trace_tree_contact() -> void:
	var course := _course_terrain()
	var contextual := course != null and course.has_method("shot_canopy")
	var has_stone_arch := course == needle_gate
	var reach := shot_start.distance_to(_planned_landing)
	var segments := maxi(2, ceili(reach/1.8))
	for i in range(1,segments):
		var u := float(i) / segments
		if u * reach < 4.0:
			continue
		var p := _flight_point(u)
		var clearance := _flight_altitude(u) - elevation_feet(p)
		if has_stone_arch and needle_gate.blocks_flight(p, clearance):
			_stone_contact = true
			_tree_u = u
			_tree_point = p
			_tree_height = maxf(0.0, clearance)
			landing = p - aim * 3.0
			finish = landing
			_tree_end_u = minf(1.0, u + 0.20)
			return
		var canopy: Vector2 = course.shot_canopy(p,shot_start,aim) if contextual else tree_canopy(p)
		if canopy.x <= 0.0 or canopy.y < 0.09:
			continue
		if clearance > canopy.x or (_low_lane(p) and clearance < 11.0):
			continue
		# A top/edge brush can continue, while a dense hit under the
		# branches drops nearly underneath the collision point.
		var dense := canopy.y > 0.40
		if not dense and clearance < canopy.x * 0.80:
			continue
		var solid := dense and clearance < canopy.x * 0.72
		_tree_u = u
		_tree_point = p
		_tree_height = maxf(0.0,clearance)
		var remainder := _planned_landing - p
		var traveled := clampf(remainder.length() * 0.11,2.0,9.0) if solid else remainder.length() * 0.59
		landing = p + remainder.normalized() * minf(remainder.length(),traveled)
		_tree_end_u = minf(1.0, u + (0.19 if solid else maxf(0.20,(1.0-u)*0.75)))
		finish = landing + remainder.normalized() * (1.4 if solid else 3.6)
		return

func club_range() -> float:
	var base := float(CLUBS[club]["range"])
	if club == 3:
		# Keep putting on its own surface and break model.
		var lie := surface(ball)
		var ground_factor := 0.78 if lie == "Rough" else 0.62 if lie == "Bunker" else 1.0
		return base * ground_factor * (1.0 if lie == "Green" else 0.70)
	return base * (1.0 - carry_penalty())

func aim_distance() -> float:
	if aim_yards > 0.0:
		return aim_yards
	return minf(distance(), float(CLUBS[club]["range"]))

func green_downhill(at: Vector2) -> Vector2:
	return GreenContours.downhill(hole_index, at - cup())

func putt_reach() -> float:
	var multiplier := _green_putt_wet_factor()
	if surface(ball) == "Green":
		multiplier *= clampf(1.0 + green_downhill(ball).dot(aim) * 0.26, 0.68, 1.34)
	return club_range() * multiplier

func _green_putt_wet_factor() -> float:
	# Older/testing stand-alone round modules have no weather service.
	return clampf(float(call("wet_putt_factor")), 0.60, 1.0) if has_method("wet_putt_factor") else 1.0

func _putt_friction_at(pos: Vector2) -> float:
	var lie := surface(pos)
	var lie_mult := 1.0
	if lie == "Rough":
		lie_mult = 1.55
	elif lie == "Bunker":
		lie_mult = 2.25
	elif lie != "Green":
		lie_mult = 1.25
	return (PUTT_FRICTION / maxf(0.55, _green_putt_wet_factor())) * lie_mult

func _putt_initial_speed(pwr: float) -> float:
	var flat_dist := maxf(0.15, club_range() * pwr)
	return sqrt(2.0 * PUTT_FRICTION * flat_dist)

func _prepare_putt(reach: float) -> void:
	putt_lateral = Vector2.ZERO
	putt_duration_scale = 1.0
	putt_vel = Vector2.ZERO
	putt_sim_time = 0.0
	_lip_deflected = false
	if club != 3:
		return
	putt_duration_scale = 1.0 + 0.8 * (1.0 - _green_putt_wet_factor())
	putt_vel = aim * _putt_initial_speed(power)
	if surface(ball) != "Green":
		return
	# Preview-integrate the real 2D slope path to populate putt_lateral for
	# camera cues and break telemetry.
	var sim_pos := ball
	var sim_vel := putt_vel
	var sim_t := 0.0
	var h := 0.025
	while sim_t < 5.5 and sim_vel.length() >= 0.08:
		var down := green_downhill(sim_pos) if surface(sim_pos) == "Green" else Vector2.ZERO
		var spd := sim_vel.length()
		var slow_bias := 1.0 + 0.55 / (1.0 + spd * 0.35)
		var acc := down * PUTT_SLOPE_GRAVITY * slow_bias
		var fric := _putt_friction_at(sim_pos)
		sim_vel += acc * h
		var next_spd := sim_vel.length()
		if next_spd <= fric * h and acc.length() <= fric * 0.92:
			break
		if next_spd > 0.001:
			sim_vel -= sim_vel.normalized() * minf(next_spd, fric * h)
		sim_pos += sim_vel * h
		sim_t += h
	var side := Vector2(-aim.y, aim.x)
	var total_offset := sim_pos - ball
	putt_lateral = side * total_offset.dot(side)
	var down_start := green_downhill(ball)
	putt_duration_scale *= clampf(1.0 + down_start.dot(aim) * 0.14, 0.82, 1.22)

func advice() -> float:
	var yards := aim_distance()
	if club == 3:
		return clampf(yards / maxf(1.0, putt_reach()), 0.055, 1.0)
	# Ideal flat, dry, clean-lie shot including nominal fairway rollout.
	# Real lie, landing surface, weather and altitude only affect the ball.
	var flat_reach := float(CLUBS[club]["range"]) * (1.0 + float(CLUBS[club]["roll"]))
	return clampf(yards / flat_reach, 0.055, 1.0)

static func roll_factor(terrain: String) -> float:
	match terrain:
		"Bunker": return 0.12
		"Rough": return 0.45
		"Green": return 0.66
		"Water", "Out of bounds": return 0.0
	return 1.0

func meter() -> float:
	return clampf(meter_time / POWER_SWEEP, 0.0, 1.0)

## Positive means the marker is still to the left of the fixed contact tick.
func contact_offset() -> float:
	return maxf(-0.24, locked_cursor - meter_time / RETURN_SWEEP)

func contact_error() -> float:
	var offset := contact_offset()
	return signf(offset) * clampf((absf(offset) - CONTACT_WINDOW) / (MISS_RANGE - CONTACT_WINDOW), 0.0, 1.0)

func cancel_swing() -> void:
	if state in [ARMED, METER, STRIKE_READY]:
		state = AIM
		shot_conditions = PackedByteArray()
		message = "Swing cancelled. Aim and try again."

func arm_swing() -> void:
	if state == AIM:
		state = ARMED
		message = "Tap the course to start."

func swing_button() -> void:
	match state:
		AIM, ARMED:
			shot_conditions = conditions_packet()
			meter_time = 0.0
			state = METER
			message = "Tap the course to putt." if club == 3 else "Tap the course to lock power."
		METER:
			if club == 3:
				launch(meter())
			else:
				locked_cursor = meter()
				power = maxf(0.055, locked_cursor)
				meter_time = 0.0
				state = STRIKE_READY
				message = "Tap the course at the white tick."
		STRIKE_READY:
			launch(power, contact_error())
		HOLED, ROUND_DONE:
			next_hole()

func launch(level: float, miss: float = 0.0) -> void:
	if state not in [AIM, METER, STRIKE_READY]:
		return
	if state == AIM or shot_conditions.is_empty():
		shot_conditions = conditions_packet()
	shot_club = club
	shot_outcome = &""
	shot_penalty = false
	_bunker_effect_shown = false
	_heard_lip = false
	_near_fast_lip = false
	shot_tree_hit = false
	_stone_contact = false
	_tree_u = 2.0
	_tree_end_u = 1.0
	_arrival_drop = 0.0
	power = clampf(level,0.055,1.0)
	strokes += 1
	var putt := club == 3
	var reach := (putt_reach() if putt else club_range()) * power
	_prepare_putt(reach)
	var wind_drift := Vector2.ZERO if putt else wind() * (0.44 + 0.65 * power)
	# World coordinates are screen-oriented (+Y down), so +90° is shot-right.
	curve = Vector2.ZERO if putt else Vector2(-aim.y, aim.x) * reach * 0.27 * clampf(miss,-1.0,1.0)
	shot_start = ball
	landing = shot_start if putt else shot_start + aim * reach + wind_drift + curve
	if not putt:
		_start_feet = elevation_feet(shot_start)
		# Use the prospective touchdown height. A bounded fixed-point blend
		# avoids oscillation when the flat landing straddles a cliff edge.
		var flat_landing := landing
		var loft_factor := lerpf(0.23, 1.0, power) * (0.90 if club == 2 else 0.96 if club == 1 else 1.0)
		for i in 4:
			var difference := _start_feet - elevation_feet(landing)
			var gain := clampf(difference / 3.0 * loft_factor, -reach*0.40, minf(40.0,reach*0.36))
			var estimate := flat_landing + aim * gain
			landing = estimate if i == 0 else landing.lerp(estimate, 0.70)
		_planned_landing = landing
		_planned_feet = elevation_feet(landing)
		_arrival_drop = _start_feet - _planned_feet
		_apex_feet = float(CLUBS[club]["lift"]) * 3.0 * power
	var bounce_dir := aim if putt else (landing - shot_start + curve).normalized()
	var slope_roll := 1.0 - clampf(_arrival_drop / 270.0,0.0,0.30)
	finish = shot_start + aim * reach if putt else landing + bounce_dir * reach * float(CLUBS[club]["roll"]) * slope_roll
	if not putt:
		_trace_tree_contact()
	carry_last = shot_start.distance_to(landing)
	swing_time = CONTACT_TIME
	shot_time = 0.0
	duration = 0.62 + 0.85 * power
	state = ROLL if putt else FLIGHT
	roll_start = shot_start
	shot_contact = &"putt" if putt else &"slice" if miss > 0.0 else &"hook" if miss < 0.0 else &"pure"
	message = "Putting…" if putt else "SLICE RIGHT" if miss > 0.0 else "HOOK LEFT" if miss < 0.0 else "PURE"
	contact.emit()

func step(dt: float) -> void:
	match state:
		METER, STRIKE_READY:
			meter_time += dt
		FLIGHT:
			swing_time += dt
			shot_time += dt
			var progress := flight_progress()
			if not shot_tree_hit and progress * _tree_end_u >= _tree_u:
				shot_tree_hit = true
				message = "STONE HIT" if _stone_contact else "TREE HIT"
				event.emit("stone" if _stone_contact else "tree")
				if not _stone_contact:
					landscape_effect.emit(&"tree", _tree_point)
			var sample := sample_flight(progress)
			ball = Vector2(sample.x,sample.y)
			height = sample.z
			if progress >= 1.0:
				ball = landing
				height = 0.0
				if _penalty():
					return
				finish = _ground_roll_end()
				roll_start = ball
				state = ROLL
				shot_time = 0.0
				if surface(ball) == "Bunker":
					_bunker_effect_shown = true
					landscape_effect.emit(&"bunker", ball)
				event.emit("land")
		ROLL:
			swing_time += dt
			shot_time += dt
			if club == 3:
				_step_putt_roll(dt)
				return
			var old := ball
			var u := minf(shot_time / ((0.42 + 0.70*power) * putt_duration_scale),1.0)
			var decel := 1.0-pow(1.0-u,2.0)
			ball = roll_start.lerp(finish,decel)
			if _penalty():
				return
			var closest := Geometry2D.get_closest_point_to_segment(cup(),old,ball)
			var cup_speed := old.distance_to(ball) / maxf(dt,0.001)
			if closest.distance_to(cup()) < 1.3 and cup_speed < 17.0:
				ball = cup()
				_score()
			elif u >= 1:
				_finish_lie()

func _step_putt_roll(dt: float) -> void:
	var remaining := dt
	var pin := cup()
	while remaining > 0.0001:
		var h := minf(remaining, 0.01)
		remaining -= h
		putt_sim_time += h
		var old := ball
		var on_green := surface(ball) == "Green"
		var down := green_downhill(ball) if on_green else Vector2.ZERO
		var spd := putt_vel.length()
		# Slower putts yield progressively more to cross-slope contours ("dying into the break").
		var slow_bias := 1.0 + 0.55 / (1.0 + spd * 0.35)
		var slope_acc := down * PUTT_SLOPE_GRAVITY * slow_bias
		var fric := _putt_friction_at(ball)
		putt_vel += slope_acc * h
		var next_spd := putt_vel.length()
		if next_spd <= fric * h and slope_acc.length() <= fric * 0.92:
			putt_vel = Vector2.ZERO
		elif next_spd > 0.0001:
			putt_vel -= putt_vel.normalized() * minf(next_spd, fric * h)
		ball += putt_vel * h
		if _penalty():
			return
		var closest := Geometry2D.get_closest_point_to_segment(pin, old, ball)
		var dist_to_cup := closest.distance_to(pin)
		var speed := putt_vel.length()
		var center_factor := clampf(1.0 - pow(dist_to_cup / PUTT_CUP_RADIUS, 2.0), 0.0, 1.0)
		var max_capture := PUTT_MAX_CAPTURE_SPEED * (0.28 + 0.72 * center_factor)
		if dist_to_cup < PUTT_CUP_RADIUS and speed <= max_capture:
			ball = pin
			putt_vel = Vector2.ZERO
			_score()
			return
		if not _heard_lip and dist_to_cup < PUTT_LIP_RADIUS:
			if dist_to_cup < PUTT_CUP_RADIUS or speed > max_capture * 0.65:
				_near_fast_lip = true
				if not _lip_deflected and speed > 0.5:
					_lip_deflected = true
					# Subtle rim kick when catching the edge or hitting too hot.
					var away := (closest - pin)
					if away.length() > 0.05:
						putt_vel = (putt_vel.normalized() + away.normalized() * 0.24).normalized() * (speed * 0.82)
					else:
						putt_vel *= 0.86
		if _near_fast_lip and not _heard_lip and ball.distance_to(pin) > PUTT_CUP_RADIUS and ball.distance_to(pin) > old.distance_to(pin):
			_heard_lip = true
			event.emit("lip")
		if putt_vel.length() < 0.06 or putt_sim_time >= 5.5:
			putt_vel = Vector2.ZERO
			if not _heard_lip:
				event.emit("putt_rest")
			_finish_lie()
			return

func _ground_roll_end() -> Vector2:
	var flat_end := landing.lerp(finish, roll_factor(surface(landing)) * wet_roll_factor())
	return catch_basin.bank_roll_end(landing, flat_end) if hole_index == 15 else flat_end

## Presentation forecast only: sample the predicted ground path, not the aim line.
## A flash is an opportunity, never a promise that the cup will take the ball.
func camera_opportunity() -> StringName:
	if state not in [FLIGHT,ROLL]:
		return &""
	var high_score_chance := strokes == 1 or strokes <= int(hole()["par"])-2
	var nearest := INF
	if shot_club == 3:
		var prev := shot_start
		for i in range(1,13):
			var u := float(i)/12.0
			var p := shot_start.lerp(finish,u) + putt_lateral * pow(u,1.75)
			if surface(p) in ["Water","Out of bounds"]:
				break
			nearest = minf(nearest,Geometry2D.get_closest_point_to_segment(cup(),prev,p).distance_to(cup()))
			prev = p
		if high_score_chance and nearest <= 4.5:
			return &"chance"
		return &"close_chance" if nearest <= 3.1 else &""
	if _tree_u <= 1.0 or surface(landing) not in ["Green","Fairway"]:
		return &""
	var ground_end := _ground_roll_end()
	var prev := landing
	for i in range(1,7):
		var p := landing.lerp(ground_end,float(i)/6.0)
		if surface(p) in ["Water","Out of bounds"]:
			break
		nearest = minf(nearest,Geometry2D.get_closest_point_to_segment(cup(),prev,p).distance_to(cup()))
		prev = p
	if high_score_chance and nearest <= 8.0:
		return &"chance"
	return &"close_chance" if nearest <= 2.5 else &""

func camera_near_miss() -> StringName:
	if state != AIM or shot_penalty or shot_outcome in [&"pickup",&"water",&"out_of_bounds"]:
		return &""
	if _heard_lip:
		return &"lip"
	# The mobile game accepts a wider cup than its center pixel. Measure the
	# inches from that existing capture boundary, rather than shrinking it.
	var capture_radius := PUTT_CUP_RADIUS if shot_club == 3 else 1.3
	return &"short" if surface(ball) == "Green" and distance()-capture_radius <= NEAR_MISS_YARDS else &""

func _penalty() -> bool:
	var kind := surface(ball)
	if kind != "Water" and kind != "Out of bounds":
		return false
	shot_penalty = true
	shot_outcome = &"water" if kind == "Water" else &"out_of_bounds"
	if kind == "Water":
		landscape_effect.emit(&"water", ball)
	ball = shot_start
	strokes += 1
	event.emit("water")
	_recover("%s · +1 stroke. Back to your last lie." % kind)
	return true

func _finish_lie() -> void:
	var lie: String = surface(ball)
	var yards := distance()
	if lie == "Bunker" and not _bunker_effect_shown:
		landscape_effect.emit(&"bunker", ball)
	shot_outcome = StringName(lie.to_lower())
	if lie == "Bunker":
		# A putt trickling into sand sits clean. Steeper/faster arrivals
		# bury more deeply, including on wet sand.
		var load := power + maxf(_arrival_drop,0.0)/180.0 + weather.wetness/350.0
		bunker_burial = 0 if shot_club == 3 or load < 0.48 else 1 if load < 0.88 else 2
	else:
		bunker_burial = 0
	var note := "%s lie. Drag the aim circle." % lie
	if lie in ["Rough","Bunker"]:
		note = lie_label()
	if yards <= 12.0:
		shot_outcome = &"close" if lie == "Green" or lie == "Fairway" else shot_outcome
		note = ("%d ft to pin · Green" % roundi(yards * 3.0)) if lie == "Green" else ("%.1f yd to pin · %s" % [yards, lie])
	if shot_tree_hit:
		note = ("STONE HIT · " if _stone_contact else "TREE HIT · ") + (lie_label() if lie in ["Rough", "Bunker"] else lie)
	_recover(note)

func _settled() -> void:
	settled.emit()
	weather.advance_shot()

func _recover(note: String) -> void:
	if strokes >= MAX_STROKES:
		_score(true)
		return
	state = AIM
	message = note
	_set_defaults()
	_settled()

func _score(pickup: bool = false) -> void:
	last_picked_up = pickup
	round_picked_up = round_picked_up or pickup
	scores.append(strokes)
	var chip := shot_club != 3 and shot_start.distance_to(cup()) < 70.0
	shot_outcome = &"pickup" if pickup else &"ace" if strokes == 1 else &"eagle" if strokes <= int(hole()["par"]) - 2 else &"birdie" if strokes == int(hole()["par"]) - 1 else &"chip_in" if chip else &"holed"
	match shot_outcome:
		&"pickup": message = "Stroke limit reached"
		&"ace": message = "HOLE-IN-ONE!"
		&"eagle": message = "EAGLE!"
		&"birdie": message = "BIRDIE!"
		&"chip_in": message = "CHIP IN!"
		_: message = "In the cup!"
	state = ROUND_DONE if hole_index == HOLES.size()-1 else HOLED
	if shot_outcome in [&"ace", &"eagle", &"birdie", &"chip_in"]:
		landscape_effect.emit(shot_outcome, ball)
	event.emit("cup")
	_settled()
