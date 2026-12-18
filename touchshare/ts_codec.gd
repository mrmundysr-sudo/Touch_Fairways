class_name TSCodec
extends RefCounted
## Touch Share Compact protocol v2 ("TSC2"): the one binary frame format every transport carries. Game-agnostic.
##
##   byte 0      type (low 6 bits, 0-63) | flags (high 2 bits, meaning defined per type by the game)
##   [varint]    seq      sender's message number, 1,2,3... (absent for ACK)
##   body        type-specific bytes (game-defined for types >= 16), ENCRYPTED: AES-256 in counter mode, counter block =
##               dir || seq || block number (so no IV travels and no (key, dir, seq) is ever reused), then MACed (encrypt-then-MAC)
##   8 bytes     MAC = HMAC-SHA256(mac key, dir || all previous bytes) truncated to 64 bits; dir = 0 host / 1 guest
## Both keys are derived from the shared secret (HMAC(secret, "ts-enc") / HMAC(secret, "ts-mac")), so a leak of one never exposes the other.
##
## ACK (type 1): byte0, varint seq-being-acknowledged, MAC.   Unauthenticated handshake frames (type 2 = PLAIN) carry no seq/MAC.
## A frame never carries what the receiver already knows or can compute: no game id (the room/session is the context),
## no sender id, no timestamp, no move history; numbers instead of names. See docs/TOUCH_SHARE.md.

const T_ACK := 1
const T_PLAIN := 2           ## unauthenticated handshake frame; body[0] = game-defined subtype
const GAME_TYPE_BASE := 16
const MAC_LEN := 8
const MAX_FRAME := 4096

static func put_varint(b: PackedByteArray, v: int) -> void:
	while v >= 0x80:
		b.append((v & 0x7F) | 0x80); v >>= 7
	b.append(v & 0x7F)

## Returns [value, new_offset] or [-1, offset] when truncated.
static func get_varint(b: PackedByteArray, off: int) -> Array:
	var v := 0; var shift := 0
	while off < b.size() and shift < 35:
		var x := b[off]; off += 1
		v |= (x & 0x7F) << shift
		if x < 0x80: return [v, off]
		shift += 7
	return [-1, off]

static var _kc := {}          ## secret (hex) -> [enc key, mac key]

static func _keys(secret: PackedByteArray) -> Array:
	var h := secret.hex_encode()
	if not _kc.has(h):
		var c := Crypto.new()
		_kc[h] = [c.hmac_digest(HashingContext.HASH_SHA256, secret, "ts-enc".to_utf8_buffer()), c.hmac_digest(HashingContext.HASH_SHA256, secret, "ts-mac".to_utf8_buffer())]
		if _kc.size() > 8: _kc.erase(_kc.keys()[0])
	return _kc[h]

static func _mac(key: PackedByteArray, dir: int, data: PackedByteArray) -> PackedByteArray:
	var d := PackedByteArray([dir]); d.append_array(data)
	return Crypto.new().hmac_digest(HashingContext.HASH_SHA256, _keys(key)[1], d).slice(0, MAC_LEN)

## AES-256-CTR keystream XOR (encrypt == decrypt). Counter block: dir, seq (8 bytes LE), block index (4 bytes LE), 3 zero bytes.
static func _crypt(body: PackedByteArray, key: PackedByteArray, dir: int, seq: int) -> PackedByteArray:
	if body.is_empty(): return body
	var aes := AESContext.new()
	aes.start(AESContext.MODE_ECB_ENCRYPT, _keys(key)[0])
	var out := PackedByteArray(); out.resize(body.size())
	var blocks := (body.size() + 15) / 16
	for bi in blocks:
		var ctr := PackedByteArray(); ctr.resize(16)
		ctr[0] = dir
		for i in 8: ctr[1 + i] = (seq >> (8 * i)) & 255
		for i in 4: ctr[9 + i] = (bi >> (8 * i)) & 255
		var ks := aes.update(ctr)
		for j in 16:
			var k := bi * 16 + j
			if k >= body.size(): break
			out[k] = body[k] ^ ks[j]
	aes.finish()
	return out

static func _ct_eq(a: PackedByteArray, b: PackedByteArray) -> bool:
	if a.size() != b.size(): return false
	var r := 0
	for i in a.size(): r |= a[i] ^ b[i]
	return r == 0

## Authenticated, numbered frame.
static func pack(type: int, flags: int, seq: int, body: PackedByteArray, key: PackedByteArray, dir: int) -> PackedByteArray:
	var f := PackedByteArray([(type & 0x3F) | ((flags & 3) << 6)])
	put_varint(f, seq)
	f.append_array(_crypt(body, key, dir, seq))
	f.append_array(_mac(key, dir, f))
	return f

static func pack_ack(acked_seq: int, key: PackedByteArray, dir: int) -> PackedByteArray:
	var f := PackedByteArray([T_ACK])
	put_varint(f, acked_seq)
	f.append_array(_mac(key, dir, f))
	return f

static func pack_plain(subtype: int, body: PackedByteArray) -> PackedByteArray:
	var f := PackedByteArray([T_PLAIN, subtype])
	f.append_array(body)
	return f

## `dir` is the SENDER's direction (the receiver passes 1 - its own). Returns {} on any problem (bad MAC, truncated, oversize),
## else {type, flags, seq, body} (seq = acknowledged seq for ACK frames, body empty).
static func unpack(f: PackedByteArray, key: PackedByteArray, dir: int) -> Dictionary:
	if f.size() < 1 or f.size() > MAX_FRAME: return {}
	var type := f[0] & 0x3F; var flags := f[0] >> 6
	if type == T_PLAIN:
		if f.size() < 2: return {}
		return {"type": T_PLAIN, "flags": 0, "seq": 0, "sub": f[1], "body": f.slice(2)}
	if f.size() < 1 + 1 + MAC_LEN: return {}
	var body_end := f.size() - MAC_LEN
	if not _ct_eq(_mac(key, dir, f.slice(0, body_end)), f.slice(body_end)): return {}
	var sv := get_varint(f, 1)
	if sv[0] < 0 or sv[1] > body_end: return {}
	return {"type": type, "flags": flags, "seq": sv[0], "body": _crypt(f.slice(sv[1], body_end), key, dir, sv[0])}

static func to_b64(f: PackedByteArray) -> String:
	return Marshalls.raw_to_base64(f).replace("+", "-").replace("/", "_").replace("=", "")

static func from_b64(s: String) -> PackedByteArray:
	var t := s.replace("-", "+").replace("_", "/")
	while t.length() % 4 != 0: t += "="
	return Marshalls.base64_to_raw(t)
