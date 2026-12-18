extends RefCounted
## World units are yards. Drawing and input projections are kept in the scene.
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
	"cup":(HemlockFork.CUP - HemlockFork.TEE) / HemlockFork.PIXELS_PER_YARD,"wind":Vector2(5,1)}
]
const CLUBS: Array[Dictionary] = [
	{"name":"Driver","range":250.0,"lift":39.0,"roll":0.115},
	{"name":"Iron","range":180.0,"lift":47.0,"roll":0.065},
	{"name":"Wedge","range":90.0,"lift":39.0,"roll":0.035},
	{"name":"Putter","range":34.0,"lift":0.0,"roll":0.0}
]
enum { AIM, METER, STRIKE_READY, FLIGHT, ROLL, HOLED, ROUND_DONE, ARMED }
const MAX_STROKES := 12
const POWER_SWEEP := 0.93
const RETURN_SWEEP := 0.72
const CONTACT_WINDOW := 0.042
const MISS_RANGE := 0.25
const CONTACT_TIME := 0.39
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
	weather.begin_hole(hole_index, hole()["wind"])

static func shared_conditions(seed_value: int, index: int, sequence: int) -> PackedByteArray:
	if index < 0 or index >= HOLES.size() or sequence < 0:
		return PackedByteArray()
	return WeatherState.scheduled(seed_value, index, sequence, HOLES[index]["wind"])

func wet_putt_factor() -> float:
	return 1.0 - 0.22 * (weather.wetness / 100.0)

func wet_roll_factor() -> float:
	return 1.0 - 0.49 * (weather.wetness / 100.0)

func distance() -> float:
	return ball.distance_to(cup())

func begin(index: int = 0) -> void:
	hole_index = index
	weather.begin_hole(index, hole()["wind"])
	shot_contact = &""
	shot_outcome = &""
	shot_conditions = PackedByteArray()
	shot_penalty = false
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
	if state == AIM and ball.distance_to(point) > 1.0:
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
	if hole_index == 0:
		return pine_bend.surface(p)
	if hole_index == 1:
		return mirror_pond.surface(p)
	if hole_index == 2:
		return copper_ridge.surface(p)
	if hole_index == 3:
		return alder_crossing.surface(p)
	if hole_index == 4:
		return quarry_shelf.surface(p)
	if hole_index == 5:
		return hemlock_fork.surface(p)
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

func club_range() -> float:
	var modifier := 1.0
	match surface(ball):
		"Rough": modifier = 0.84
		"Bunker": modifier = 0.78 if club == 2 else 0.47
	if club == 3 and surface(ball) != "Green":
		modifier *= 0.70
	return float(CLUBS[club]["range"]) * modifier

func aim_distance() -> float:
	if aim_yards > 0.0:
		return aim_yards
	return minf(distance(), club_range())

func green_downhill(at: Vector2) -> Vector2:
	return GreenContours.downhill(hole_index, at - cup())

func putt_reach() -> float:
	var multiplier := _green_putt_wet_factor()
	if surface(ball) == "Green":
		multiplier *= clampf(1.0 + green_downhill(ball).dot(aim) * 0.20, 0.74, 1.26)
	return club_range() * multiplier

func _green_putt_wet_factor() -> float:
	# Older/testing stand-alone round modules have no weather service.
	return clampf(float(call("wet_putt_factor")), 0.60, 1.0) if has_method("wet_putt_factor") else 1.0

func _prepare_putt(reach: float) -> void:
	putt_lateral = Vector2.ZERO
	putt_duration_scale = 1.0
	if club != 3:
		return
	putt_duration_scale = 1.0 + 0.8 * (1.0 - _green_putt_wet_factor())
	if surface(ball) != "Green":
		return
	var down := green_downhill(ball).lerp(green_downhill(ball + aim * reach * 0.55), 0.45)
	var side := Vector2(-aim.y, aim.x)
	# Softer rolls spend relatively longer yielding to the cross slope.
	# Strength diminishes with pace and cap prevents unnaturally sharp turns.
	var bow := clampf(down.dot(side) * reach * lerpf(0.24, 0.047, power), -4.0, 4.0)
	putt_lateral = side * bow
	putt_duration_scale *= clampf(1.0 + down.dot(aim) * 0.12, 0.85, 1.16)

func advice() -> float:
	var yards := aim_distance()
	var reach := maxf(1.0, club_range())
	if club == 3:
		return clampf(yards / maxf(1.0, putt_reach()), 0.055, 1.0)
	# Recommend clean-contact distance along the aim line. Crosswind still
	# moves the actual ball sideways; it does not move the player's target.
	var projected_wind := wind().dot(aim)
	var base_roll: float = CLUBS[club]["roll"]
	var power_hint := clampf(yards / reach, 0.055, 1.0)
	for i in range(3):
		var drift := wind() * (0.44 + 0.65 * power_hint)
		var carry := ball + aim * reach * power_hint + drift
		var roll_bonus := base_roll * roll_factor(surface(carry)) * wet_roll_factor()
		power_hint = clampf((yards - 0.44 * projected_wind) /
			maxf(1.0, reach * (1.0 + roll_bonus) + 0.65 * projected_wind), 0.055, 1.0)
	return power_hint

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
	var bounce_dir := aim if putt else (aim * reach + wind_drift + curve * 2.0).normalized()
	finish = shot_start + aim * reach if putt else landing + bounce_dir * reach * float(CLUBS[club]["roll"])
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
			var u := minf(shot_time/duration,1.0)
			ball = shot_start.lerp(landing - curve,u) + curve * u * u
			height = sin(u*PI)*float(CLUBS[club]["lift"])*power
			if u >= 1:
				height = 0.0
				if _penalty():
					return
				finish = landing.lerp(finish, roll_factor(surface(ball)) * wet_roll_factor())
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
			var old := ball
			var u := minf(shot_time / ((0.42 + 0.70*power) * putt_duration_scale),1.0)
			var decel := 1.0-pow(1.0-u,2.0)
			ball = roll_start.lerp(finish,decel) + putt_lateral * pow(decel, 1.75)
			if _penalty():
				return
			var closest := Geometry2D.get_closest_point_to_segment(cup(),old,ball)
			var cup_speed := old.distance_to(ball) / maxf(dt,0.001)
			var radius := 2.7 if club == 3 else 1.3
			if closest.distance_to(cup()) < radius and cup_speed < (45.0 if club == 3 else 17.0):
				ball = cup()
				_score()
			elif u >= 1:
				_finish_lie()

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
	var note := "%s lie. Drag the aim circle." % lie
	if yards <= 12.0:
		shot_outcome = &"close" if lie == "Green" or lie == "Fairway" else shot_outcome
		note = "%.1f yd to pin · %s" % [yards, lie]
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
	shot_outcome = &"pickup" if pickup else &"ace" if strokes == 1 else &"eagle" if strokes <= int(hole()["par"]) - 2 else &"chip_in" if chip else &"holed"
	match shot_outcome:
		&"pickup": message = "Stroke limit reached"
		&"ace": message = "HOLE IN ONE!"
		&"eagle": message = "EAGLE!"
		&"chip_in": message = "CHIP IN!"
		_: message = "In the cup!"
	state = ROUND_DONE if hole_index == HOLES.size()-1 else HOLED
	if shot_outcome in [&"ace", &"eagle", &"chip_in"]:
		landscape_effect.emit(shot_outcome, ball)
	event.emit("cup")
	_settled()
