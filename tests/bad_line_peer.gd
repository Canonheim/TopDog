extends MultiplayerPeerExtension
## A BAD LINE, FOR TESTS ONLY: wraps a real peer (ENet on this PC) and hands its packets on late, out of order or not at
## all. Nothing in the game knows of it: give it to a MultiplayerAPI in the wrapped peer's place.
## `steam`: treat packets as our Steam add-on sends them. GodotSteam 4.20 has no unreliable-ordered send:
## _get_steam_packet_flags gives that mode Steam's Reliable flag, so a lost one is sent again and all the reliable ones
## after it wait for it.
var inner: MultiplayerPeer
var steam := true
var delay := 0.05  # s, one way
var jitter := 0.015  # s, more at random
var loss := 0.0  # 0..1 of the packets lost
var held := false  # true: nothing at all comes through (a stall); it all comes at once when let go
var rng := RandomNumberGenerator.new()
var counts := {"in": 0, "lost": 0, "resent": 0, "reliable": 0}

var _queue: Array = []  # [due, number, from, mode, channel, data], as they came
var _ready_now: Array = []
var _last_reliable := {}  # sender -> when its newest reliable packet is due: the next is never before it
var _n := 0


func _init(p_inner: MultiplayerPeer, p_seed := 1) -> void:
	inner = p_inner
	rng.seed = p_seed
	inner.peer_connected.connect(func(id: int): peer_connected.emit(id))
	inner.peer_disconnected.connect(func(id: int): peer_disconnected.emit(id))


static func now() -> float:
	return Time.get_ticks_usec() / 1000000.0


func _poll() -> void:
	inner.poll()
	var t := now()
	while inner.get_available_packet_count() > 0:
		var from := inner.get_packet_peer()
		var mode := inner.get_packet_mode()
		var channel := inner.get_packet_channel()
		var data := inner.get_packet()
		counts["in"] += 1
		var sure := mode == TRANSFER_MODE_RELIABLE or (steam and mode == TRANSFER_MODE_UNRELIABLE_ORDERED)
		var due := t + delay + rng.randf() * jitter
		if rng.randf() < loss:
			if not sure:
				counts["lost"] += 1
				continue
			counts["resent"] += 1
			due += delay * 2.0 + 0.02  # (noticed and sent again: a round trip more)
		if sure:
			counts["reliable"] += 1
			due = maxf(due, float(_last_reliable.get(from, 0.0)))
			_last_reliable[from] = due
		_n += 1
		_queue.append([due, _n, from, mode, channel, data])
	if held:
		return
	var due_now := _queue.filter(func(p: Array) -> bool: return p[0] <= t)
	if due_now.is_empty():
		return
	_queue = _queue.filter(func(p: Array) -> bool: return p[0] > t)
	due_now.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
	_ready_now.append_array(due_now)


func _get_available_packet_count() -> int:
	return _ready_now.size()


func _get_packet_script() -> PackedByteArray:
	return PackedByteArray() if _ready_now.is_empty() else _ready_now.pop_front()[5]


func _get_packet_peer() -> int:
	return 1 if _ready_now.is_empty() else _ready_now[0][2]


func _get_packet_mode() -> MultiplayerPeer.TransferMode:
	return TRANSFER_MODE_RELIABLE if _ready_now.is_empty() else _ready_now[0][3]


func _get_packet_channel() -> int:
	return 0 if _ready_now.is_empty() else _ready_now[0][4]


func _put_packet_script(data: PackedByteArray) -> Error:
	return inner.put_packet(data)


func _get_max_packet_size() -> int:
	return 1 << 24


func _set_transfer_channel(c: int) -> void:
	inner.transfer_channel = c


func _get_transfer_channel() -> int:
	return inner.transfer_channel


func _set_transfer_mode(m: MultiplayerPeer.TransferMode) -> void:
	inner.transfer_mode = m


func _get_transfer_mode() -> MultiplayerPeer.TransferMode:
	return inner.transfer_mode


func _set_target_peer(id: int) -> void:
	inner.set_target_peer(id)


func _is_server() -> bool:
	return inner.get_unique_id() == 1


func _is_server_relay_supported() -> bool:
	return inner.is_server_relay_supported()


func _close() -> void:
	inner.close()


func _disconnect_peer(id: int, force: bool) -> void:
	inner.disconnect_peer(id, force)


func _get_unique_id() -> int:
	return inner.get_unique_id()


func _set_refuse_new_connections(on: bool) -> void:
	inner.refuse_new_connections = on


func _is_refusing_new_connections() -> bool:
	return inner.refuse_new_connections


func _get_connection_status() -> MultiplayerPeer.ConnectionStatus:
	return inner.get_connection_status()
