extends RefCounted
## World units are yards. Drawing and input projections are kept in the scene.
signal contact
signal event(name: String)
signal changed

const HOLES: Array[Dictionary] = [
	{"name":"Pine Bend","par":4,"tee":Vector2(-10,433),"cup":Vector2(16,58),"wind":Vector2(5,0),
	"route":[Vector3(13,43,23),Vector3(20,105,36),Vector3(34,172,31),Vector3(-17,251,36),Vector3(-32,325,38),Vector3(-10,433,31),Vector3(-10,449,27)],
	"water":[Vector4(82,239,28,65)], "sand":[Vector4(-59,267,11,21),Vector4(43,78,9,18)]},
	{"name":"Mirror Pond","par":3,"tee":Vector2(-11,292),"cup":Vector2(8,119),"wind":Vector2(-7,-2),
	"route":[Vector3(8,101,26),Vector3(5,130,34),Vector3(9,166,27),Vector3(-18,220,28),Vector3(-11,292,27),Vector3(-11,310,26)],
	"water":[Vector4(-3,202,52,35),Vector4(77,299,36,100)], "sand":[Vector4(42,141,10,16),Vector4(-24,111,10,10)]},
	{"name":"Copper Ridge","par":5,"tee":Vector2(26,466),"cup":Vector2(-37,41),"wind":Vector2(9,3),
	"route":[Vector3(-36,27,23),Vector3(-39,94,32),Vector3(-20,176,25),Vector3(24,230,32),Vector3(47,308,32),Vector3(39,384,33),Vector3(26,474,28)],
	"water":[Vector4(-53,311,32,60),Vector4(90,106,24,58)],"sand":[Vector4(10,165,12,17),Vector4(70,265,10,24),Vector4(-63,62,9,13)]}
]
const CLUBS: Array[Dictionary] = [
	{"name":"Driver","range":250.0,"lift":39.0,"roll":0.115},
	{"name":"Iron","range":180.0,"lift":47.0,"roll":0.065},
	{"name":"Wedge","range":90.0,"lift":39.0,"roll":0.035},
	{"name":"Putter","range":34.0,"lift":0.0,"roll":0.0}
]
enum { AIM, METER, SWING, FLIGHT, ROLL, HOLED, ROUND_DONE }
const MAX_STROKES := 12
var hole_index := 0
var state := AIM
var ball := Vector2.ZERO
var aim := Vector2.UP
var club := 0
var strokes := 0
var scores: Array[int] = []
var message := ""
var meter_time := 0.0
var power := 0.0
var swing_time := 0.0
var shot_time := 0.0
var duration := 1.0
var height := 0.0
var shot_start := Vector2.ZERO
var landing := Vector2.ZERO
var finish := Vector2.ZERO
var roll_start := Vector2.ZERO
var carry_last := 0.0
var best := 0
var last_picked_up := false
var muted := false

func hole() -> Dictionary:
	return HOLES[hole_index]

func cup() -> Vector2:
	return hole()["cup"]

func wind() -> Vector2:
	return hole()["wind"]

func distance() -> float:
	return ball.distance_to(cup())

func begin(index: int = 0) -> void:
	hole_index = index
	ball = hole()["tee"]
	strokes = 0
	state = AIM
	shot_start = ball
	height = 0.0
	message = "Tap the course to aim. Tap SWING to start."
	_set_defaults()
	changed.emit()

func new_round() -> void:
	scores.clear()
	begin()

func next_hole() -> void:
	if state == ROUND_DONE:
		new_round()
	elif state == HOLED:
		begin(hole_index + 1)

func _set_defaults() -> void:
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

func advice() -> float:
	return clampf(distance() / maxf(1.0,club_range() * (1.0 + float(CLUBS[club]["roll"]))), 0.08, 1.0)

func meter() -> float:
	return 1.0 - absf(fmod(meter_time / 0.93,2.0) - 1.0)

func swing_button() -> void:
	match state:
		AIM:
			meter_time = 0.0
			state = METER
			message = "Tap LOCK POWER as the bar reaches the marker."
		METER:
			launch(maxf(0.055,meter()))
		HOLED, ROUND_DONE:
			next_hole()

func launch(level: float) -> void:
	if state != AIM and state != METER:
		return
	power = clampf(level,0.055,1.0)
	strokes += 1
	var reach := club_range() * power
	var wind_drift := wind() * (0.44 + 0.65 * power) if club != 3 else Vector2.ZERO
	shot_start = ball
	landing = shot_start + aim * reach + wind_drift if club != 3 else shot_start
	finish = shot_start + aim * reach if club == 3 else landing + aim * reach * float(CLUBS[club]["roll"])
	carry_last = shot_start.distance_to(landing)
	swing_time = 0.0
	shot_time = 0.0
	duration = 0.62 + 0.85 * power
	state = SWING
	message = "Putting…" if club == 3 else "Shot away!"

func step(dt: float) -> void:
	match state:
		METER:
			meter_time += dt
		SWING:
			swing_time += dt
			if swing_time >= 0.39:
				contact.emit()
				state = ROLL if club == 3 else FLIGHT
				roll_start = shot_start
		FLIGHT:
			swing_time += dt
			shot_time += dt
			var u := minf(shot_time/duration,1.0)
			ball = shot_start.lerp(landing,u)
			height = sin(u*PI)*float(CLUBS[club]["lift"])*power
			if u >= 1:
				height = 0.0
				if _penalty():
					return
				var kind := surface(ball)
				if kind == "Bunker":
					finish = landing.lerp(finish,0.12)
				elif kind == "Rough":
					finish = landing.lerp(finish,0.45)
				elif kind == "Green":
					finish = landing.lerp(finish,0.66)
				roll_start = ball
				state = ROLL
				shot_time = 0.0
				event.emit("land")
		ROLL:
			swing_time += dt
			shot_time += dt
			var old := ball
			var u := minf(shot_time / (0.42 + 0.70*power),1.0)
			var decel := 1.0-pow(1.0-u,2.0)
			ball = roll_start.lerp(finish,decel)
			if _penalty():
				return
			var closest := Geometry2D.get_closest_point_to_segment(cup(),old,ball)
			var cup_speed := old.distance_to(ball) / maxf(dt,0.001)
			var radius := 2.7 if club == 3 else 1.3
			if closest.distance_to(cup()) < radius and cup_speed < (45.0 if club == 3 else 17.0):
				ball = cup()
				_score()
			elif u >= 1:
				_recover("%s lie. Tap the map to aim." % surface(ball))

func _penalty() -> bool:
	var kind := surface(ball)
	if kind != "Water" and kind != "Out of bounds":
		return false
	ball = shot_start
	strokes += 1
	event.emit("water")
	_recover("%s. +1 stroke; back to your last lie." % kind)
	return true

func _recover(note: String) -> void:
	if strokes >= MAX_STROKES:
		_score(true)
		return
	state = AIM
	message = note
	_set_defaults()

func _score(pickup: bool = false) -> void:
	last_picked_up = pickup
	scores.append(strokes)
	message = "Stroke limit reached" if pickup else "In the cup!"
	state = ROUND_DONE if hole_index == HOLES.size()-1 else HOLED
	event.emit("cup")
