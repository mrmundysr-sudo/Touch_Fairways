extends RefCounted
## Numbered, idempotent match payload. Quantized i16 coordinates (1/32 yard).
const Round = preload("res://round.gd")
const COURSE_VERSION := 2 # Nine-hole routes and new flight/lie rules.
const SIZE := 14
const PENALTY := 1
const HOLED := 2
const GUEST_NEXT := 4
const PICKUP := 8

static func pack(serial: int, hole: int, flags: int, ball: Vector2, strokes: int, conditions: PackedByteArray) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(SIZE)
	out.encode_u16(0, serial)
	out[2] = hole
	out[3] = flags
	out.encode_s16(4, roundi(ball.x * 32.0))
	out.encode_s16(6, roundi(ball.y * 32.0))
	out[8] = strokes
	out[9] = COURSE_VERSION
	for i in 4: out[10 + i] = conditions[i]
	return out

static func unpack(body: PackedByteArray) -> Dictionary:
	if body.size() != SIZE or body[9] != COURSE_VERSION or body[2] >= Round.HOLES.size() or body[3] > 15:
		return {}
	if body[8] < 1 or body[8] > 13 or body[10] > 3 or body[11] > 100:
		return {}
	return {"serial":body.decode_u16(0), "hole":body[2], "flags":body[3],
		"ball":Vector2(body.decode_s16(4), body.decode_s16(6)) / 32.0,
		"strokes":body[8], "conditions":body.slice(10)}
