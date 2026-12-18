extends RefCounted
## Weather here is game state, not particles. Only callers at shot/hole
## boundaries may mutate it. The packet is the canonical shared snapshot.
enum { CLEAR, BREEZY, DRIZZLE, STORM }
const NAMES := ["Clear", "Breezy", "Drizzle", "Passing storm"]
const RAIN := [0.0, 0.0, 0.43, 0.86]
const CLOUD := [0.0, 0.025, 0.11, 0.23]
const MAX_WIND := 35
var kind := CLEAR
var wetness := 0
var wind_mph := Vector2i.ZERO
var randomized := false
var shared := false
var _rng := RandomNumberGenerator.new()
var _round_started := false

func enable(seed_value: int) -> void:
	randomized = true
	_rng.seed = seed_value
	_round_started = false

func begin_hole(index: int, base: Vector2) -> void:
	if shared:
		return
	if not randomized:
		wind_mph = Vector2i(base)
		return
	if not _round_started or index == 0:
		kind = _rng.randi_range(CLEAR, STORM)
		wetness = maxi(_wet_floor(kind), wetness - 16) if _round_started else _wet_floor(kind)
		_round_started = true
	elif _rng.randf() < (0.74 if kind == STORM else 0.35):
		kind = _next_kind(kind, _rng)
		wetness = maxi(_wet_floor(kind), wetness - 14)
	else:
		wetness = maxi(_wet_floor(kind), wetness - 6)
	wind_mph = _wind_for(kind, base, _rng)

func advance_shot() -> void:
	if shared or not randomized:
		return
	if kind >= DRIZZLE:
		wetness = mini(100, wetness + (5 if kind == DRIZZLE else 11))
	else:
		wetness = maxi(0, wetness - (9 if kind == BREEZY else 6))
	wind_mph.x = clampi(wind_mph.x + _rng.randi_range(-1, 1), -MAX_WIND, MAX_WIND)
	wind_mph.y = clampi(wind_mph.y + _rng.randi_range(-1, 1), -MAX_WIND, MAX_WIND)

func packet() -> PackedByteArray:
	return _pack(kind, wetness, wind_mph)

func apply(data: PackedByteArray) -> bool:
	if not valid(data):
		return false
	kind = data[0]
	wetness = data[1]
	wind_mph = Vector2i(data.decode_s8(2), data.decode_s8(3))
	shared = true
	return true

static func valid(data: PackedByteArray) -> bool:
	return data.size() == 4 and data[0] < NAMES.size() and data[1] <= 100 and absi(data.decode_s8(2)) <= MAX_WIND and absi(data.decode_s8(3)) <= MAX_WIND

static func _pack(k: int, wet: int, breeze: Vector2i) -> PackedByteArray:
	var data := PackedByteArray([k, wet, 0, 0])
	data.encode_s8(2, breeze.x)
	data.encode_s8(3, breeze.y)
	return data

static func _wet_floor(k: int) -> int:
	match k:
		DRIZZLE: return 31
		STORM: return 65
	return 0

static func _next_kind(prior: int, rng: RandomNumberGenerator) -> int:
	# A passing storm generally eases into showers or clears, rather than
	# instantly generating another severe weather event.
	if prior == STORM:
		return [DRIZZLE, DRIZZLE, BREEZY, CLEAR][rng.randi_range(0, 3)]
	return rng.randi_range(CLEAR, STORM)

static func _wind_for(k: int, base: Vector2, rng: RandomNumberGenerator) -> Vector2i:
	var scale_factor: float = [0.55, 1.19, 0.85, 1.53][k]
	var gust := base.rotated(rng.randf_range(-0.40, 0.40)) * scale_factor
	gust += Vector2(rng.randf_range(-1.3, 1.3), rng.randf_range(-1.3, 1.3))
	return Vector2i(clampi(roundi(gust.x), -MAX_WIND, MAX_WIND), clampi(roundi(gust.y), -MAX_WIND, MAX_WIND))

static func scheduled(seed_value: int, hole: int, sequence: int, base: Vector2) -> PackedByteArray:
	# Use an explicitly integer mixer instead of putting shared weather on
	# either peer's clock or depending on their local RNG history.
	var state := _mix(seed_value ^ 0x1d8a707b)
	var mode := state % 4
	var wet := _wet_floor(mode)
	for i in range(1, hole + 1):
		state = _mix(state + i * 181)
		if state % 100 < (74 if mode == STORM else 35):
			mode = [DRIZZLE, DRIZZLE, BREEZY, CLEAR][(state >> 11) % 4] if mode == STORM else (state >> 11) % 4
		wet = maxi(_wet_floor(mode), wet - 14)
	if mode >= DRIZZLE:
		wet = mini(100, wet + maxi(0, sequence) / 2)
	else:
		wet = maxi(0, wet - maxi(0, sequence) / 3)
	var jitter := _mix(state ^ (sequence / 2 + 1531))
	var multiplier: int = [55, 119, 85, 153][mode]
	var x := clampi(roundi(base.x * multiplier / 100.0) + (jitter % 3) - 1, -MAX_WIND, MAX_WIND)
	var y := clampi(roundi(base.y * multiplier / 100.0) + ((jitter >> 7) % 3) - 1, -MAX_WIND, MAX_WIND)
	return _pack(mode, wet, Vector2i(x, y))

static func _mix(value: int) -> int:
	var x := value & 0x7fffffff
	x = ((x ^ (x >> 16)) * 1103515245) & 0x7fffffff
	return x ^ (x >> 13)
