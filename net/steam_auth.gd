extends RefCounted
## One verifier per live Steam lobby. SceneMultiplayer blocks normal RPCs
## until both sides have presented a fresh ticket addressed to each other.
## Transport identity is read *before* admission, so get_peers() is not used.
const PROTOCOL := "tickets-1"
const MAX_TICKET := 4096
const AUTH_MS := 14000
const FAIL := "Steam could not verify the connection. Please rejoin."
const BLOCKED := "The host removed you from this lobby."
const LOBBY_GONE := "The Steam lobby is no longer available."
const IN_MATCH := "That game is mid-match. Try again when it's back in the lobby."
const STILL_IN := "Your last connection to that game is still closing. Try again in a moment."
const HOST_LEFT := "The host left the game."
const DENIED := 1
const REMOVED := 2
const REASONS := {DENIED: FAIL, REMOVED: BLOCKED, 3: IN_MATCH, 4: STILL_IN}  # what a refused guest is told, by its one byte

var api: SceneMultiplayer
var net: Node
var entries := {}  # peer -> handshake state, retained until disconnect
var by_account := {}
var by_handle := {}
var _next_audit := 0
var _previous_timeout := 0.0


func start(owner: Node) -> void:
	net = owner
	api = net.multiplayer
	api.allow_object_decoding = false
	_previous_timeout = api.auth_timeout
	api.auth_timeout = (AUTH_MS + 1000) / 1000.0
	api.auth_callback = receive
	api.peer_authenticating.connect(_connected)
	api.peer_authentication_failed.connect(_failed)


func close() -> void:
	if api == null: return
	api.auth_callback = Callable()
	api.auth_timeout = _previous_timeout
	api.peer_authenticating.disconnect(_connected)
	api.peer_authentication_failed.disconnect(_failed)
	for id in entries.keys(): release(id)
	api = null
	net = null


func release(id: int) -> void:
	if not entries.has(id): return
	var e: Dictionary = entries[id]
	entries.erase(id)
	if by_account.get(e.account) == id: by_account.erase(e.account)
	if by_handle.get(e.handle) == id: by_handle.erase(e.handle)
	if e.begun: net._end_ticket(e.account)
	if e.handle > 0: net._cancel_ticket(e.handle)


func verified_account(id: int) -> int:
	var e: Dictionary = entries.get(id, {})
	return int(e.account) if e.get("verified", false) and not e.denied else 0


func _connected(id: int) -> void:
	if entries.has(id): return
	entries[id] = {"since":Time.get_ticks_msec(), "account":0, "handle":0,
		"outgoing":PackedByteArray(), "incoming":PackedByteArray(), "sent":false,
		"begun":false, "verified":false, "denied":false, "missing":false}
	if id <= 0 or (api.is_server() and id == 1) or (not api.is_server() and id != 1):
		_reject(id)


func _failed(id: int) -> void:
	release(id)
	if id == 1 and not api.is_server():
		net._auth_lost.call_deferred(self, FAIL)


func _reject(id: int, reason := FAIL) -> void:
	if not entries.has(id) or entries[id].denied: return
	var e: Dictionary = entries[id]
	e.denied = true
	e.until = Time.get_ticks_msec() + 200
	net.record_rejection("authentication")
	if not api.is_server():
		net._auth_lost.call_deferred(self, reason)
	elif id in api.get_peers():
		net._disconnect_guest(id, reason)
	elif id in api.get_authenticating_peers() and api.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
		api.send_auth(id, PackedByteArray([REASONS.find_key(reason) if reason in REASONS.values() else DENIED]))


func receive(id: int, data: PackedByteArray) -> void:
	if not entries.has(id) or entries[id].denied: return
	var e: Dictionary = entries[id]
	if data.size() < 2 or data.size() > MAX_TICKET or e.begun or not e.incoming.is_empty():
		_reject(id, REASONS.get(data[0], FAIL) if id == 1 and data.size() == 1 else FAIL)
		return
	e.incoming = data


# Called after Steam callbacks. Some transports emit peer_authenticating
# before the Steam ID mapping and lobby membership update are available.
func poll() -> void:
	if api == null or api.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	var now := Time.get_ticks_msec()
	var audit := now >= _next_audit
	if audit: _next_audit = now + 1500
	for id in entries.keys():
		if not entries.has(id): continue
		var e: Dictionary = entries[id]
		if e.denied:
			if now >= e.until and id in api.get_authenticating_peers():
				api.disconnect_peer(id)
				release(id)
			continue
		if e.verified and id in api.get_peers():
			if audit:
				var missing: bool = not _matches(id, e.account)
				if missing and e.missing: _reject(id, LOBBY_GONE)
				e.missing = missing
			continue
		if now - e.since >= AUTH_MS:
			_reject(id)
			continue
		if e.account == 0:
			if now < e.get("retry", 0): continue
			e.retry = now + 100
			var account: int = net._transport_account(id)
			if account <= 0 or not net._in_current_lobby(id, account): continue
			if api.is_server() and net._removed_accounts.has(account):
				_reject(id, BLOCKED)
				continue
			if api.is_server() and net.in_match:
				_reject(id, IN_MATCH)
				continue
			if by_account.has(account):
				_reject(id, STILL_IN)
				continue
			e.account = account
			by_account[account] = id
			var ticket: Dictionary = net._issue_ticket(account)
			var handle: int = ticket.get("id", ticket.get("handle", 0))
			if handle <= 0 or by_handle.has(handle):
				_reject(id)
				continue
			e.handle = handle
			by_handle[handle] = id
			var buffer: PackedByteArray = ticket.get("buffer", PackedByteArray())
			var size: int = ticket.get("size", buffer.size())
			if size < 2 or size > MAX_TICKET or size > buffer.size():
				_reject(id)
				continue
			e.outgoing = buffer.slice(0, size)
		if not e.begun and not e.incoming.is_empty():
			if not net._begin_ticket(e.incoming, e.account):
				_reject(id)
				continue
			e.begun = true
			e.incoming = PackedByteArray()


func issued(handle: int, result: int) -> void:
	var id: int = by_handle.get(handle, 0)
	if not entries.has(id): return
	var e: Dictionary = entries[id]
	if e.denied or e.sent: return
	if result != Steam.RESULT_OK or id not in api.get_authenticating_peers() or api.send_auth(id, e.outgoing) != OK:
		_reject(id)
		return
	e.sent = true
	e.outgoing = PackedByteArray()
	_try_complete(id)


func validated(account: int, result: int, _owner: int) -> void:
	var id: int = by_account.get(account, 0)
	if not entries.has(id): return
	var e: Dictionary = entries[id]
	if not e.begun or e.denied: return
	# A later revocation also applies to an already admitted peer.
	if result != Steam.AUTH_SESSION_RESPONSE_OK:
		# (a host that leaves cancels its ticket first, and that could come before the end of the connection)
		_reject(id, HOST_LEFT if e.verified and id == 1 and result == Steam.AUTH_SESSION_RESPONSE_AUTH_TICKET_CANCELED else FAIL)
		return
	e.accepted = true
	_try_complete(id)


func _matches(id: int, account: int) -> bool:
	return account > 0 and net._transport_account(id) == account and net._in_current_lobby(id, account)


func _try_complete(id: int) -> void:
	var e: Dictionary = entries[id]
	if e.verified or not e.sent or not e.get("accepted", false): return
	if not _matches(id, e.account) or id not in api.get_authenticating_peers():
		_reject(id)
		return
	e.verified = true
	# complete_auth can synchronously admit a waiting peer.
	if api.complete_auth(id) != OK:
		_reject(id)
