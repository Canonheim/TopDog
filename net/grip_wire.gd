extends RefCounted
## THE GRIPS ON THE WIRE (12-24, the shipping pass): while two climbers hold each other, each held limb sends its pull
## and gets its answer 30 times a second. As plain arguments (vectors, a piece's name, eight numbers) one pull is about
## 190 bytes; packed it is SIZE_PULL. Offsets are in 1/8000 m (as net/pose_wire.gd), forces in half floats (a
## thousandth), points in the world in full floats.

const Layout := preload("res://climber/body_layout.gd")
const STEP := 1.0 / 8000.0
const SIZE_PULL := 44
const SIZE_HOLD := 33


static func _near(out: PackedByteArray, at: int, v: Vector3) -> void:
	for i in 3:
		out.encode_s16(at + i * 2, clampi(roundi(v[i] / STEP), -32767, 32767))


static func _from_near(data: PackedByteArray, at: int) -> Vector3:
	return Vector3(data.decode_s16(at), data.decode_s16(at + 2), data.decode_s16(at + 4)) * STEP


static func _half(out: PackedByteArray, at: int, v: Vector3) -> void:
	for i in 3:
		out.encode_half(at + i * 2, clampf(v[i], -60000.0, 60000.0))


static func _from_half(data: PackedByteArray, at: int) -> Vector3:
	return Vector3(data.decode_half(at), data.decode_half(at + 2), data.decode_half(at + 4))


static func _far(out: PackedByteArray, at: int, v: Vector3) -> void:
	for i in 3:
		out.encode_float(at + i * 4, v[i])


static func _from_far(data: PackedByteArray, at: int) -> Vector3:
	return Vector3(data.decode_float(at), data.decode_float(at + 4), data.decode_float(at + 8))


## Empty when there is nothing worth sending (a piece that isn't one, a number that isn't).
static func pack_pull(cid: int, source: int, limb: int, piece: String, offset: Vector3, force: Vector3, supported: bool, direct: bool, lead: Vector3, hanging: bool, mode: int, end: Vector3, seq: int) -> PackedByteArray:
	var out := PackedByteArray()
	var k := Layout.ORDER.find(piece)
	if k < 0 or not offset.is_finite() or not force.is_finite():
		return out
	var has_lead := lead.is_finite()
	var has_end := end.is_finite() and end.length() < 3.0
	out.resize(SIZE_PULL)
	out.encode_u32(0, cid)
	out.encode_u32(4, source)
	out.encode_s32(8, seq)
	out.encode_u8(12, (limb & 3) | ((mode & 7) << 2))
	out.encode_u8(13, k | (128 if has_end else 0))
	_near(out, 14, offset)
	_half(out, 20, force)
	_far(out, 26, lead if has_lead else Vector3.ZERO)
	if has_end:
		_near(out, 38, end)
	var flags := (1 if supported else 0) | (2 if direct else 0) | (4 if hanging else 0) | (8 if has_lead else 0)
	out[12] |= (flags & 7) << 5
	out[13] |= (flags >> 3) << 6
	return out


## The arguments of Game._rpc_pull, in its order; empty if `data` isn't a packed pull.
static func unpack_pull(data: PackedByteArray) -> Array:
	if data.size() != SIZE_PULL:
		return []
	var a := data.decode_u8(12)
	var b := data.decode_u8(13)
	var k := b & 63
	if k >= Layout.ORDER.size():
		return []
	return [data.decode_u32(0), data.decode_u32(4), a & 3, Layout.ORDER[k], _from_near(data, 14), _from_half(data, 20),
		a & 32 != 0, a & 64 != 0, _from_far(data, 26) if b & 64 != 0 else Vector3.INF, a & 128 != 0, (a >> 2) & 7,
		_from_near(data, 38) if b & 128 != 0 else Vector3.INF, data.decode_s32(8)]


static func pack_hold(cid: int, limb: int, holder: int, force: Vector3, lead: Vector3, hanging: bool, following: bool, strain: float, ack: int) -> PackedByteArray:
	var out := PackedByteArray()
	if not force.is_finite() or not is_finite(strain):
		return out
	var has_lead := lead.is_finite()
	out.resize(SIZE_HOLD)
	out.encode_u32(0, cid)
	out.encode_u32(4, holder)
	out.encode_s32(8, ack)
	out.encode_u8(12, (limb & 3) | (4 if hanging else 0) | (8 if following else 0) | (16 if has_lead else 0))
	_half(out, 13, force)
	_far(out, 19, lead if has_lead else Vector3.ZERO)
	out.encode_half(31, clampf(strain, -60000.0, 60000.0))
	return out


## The arguments of Game._rpc_hold, in its order.
static func unpack_hold(data: PackedByteArray) -> Array:
	if data.size() != SIZE_HOLD:
		return []
	var a := data.decode_u8(12)
	return [data.decode_u32(0), a & 3, data.decode_u32(4), _from_half(data, 13), _from_far(data, 19) if a & 16 != 0 else Vector3.INF,
		a & 4 != 0, a & 8 != 0, data.decode_half(31), data.decode_s32(8)]
