extends Node
## Real loopback handshakes and RPCs through SceneMultiplayer. Only the
## external Steam calls, account lookup and ticket callbacks are simulated.
class Session extends "res://net/net.gd":
	var self_id := 0
	var other_id := 0
	var connections := {}
	var allowed := true
	var wait_validation := false
	var reject_issue := false
	var reject_begin := false
	var reject_validation := false
	var issued := 0
	var ended := 0
	var canceled := 0
	var begun := 0
	var player_name := "Robin"
	var notices := []
	var messages := []
	func my_name() -> String: return player_name
	func _local_players() -> Array:
		return [{"slot":0, "name":player_name, "chat_source":1, "state_sync":1, "tint":Color.WHITE}]
	func _transport_account(id: int) -> int:
		if not connections.has(id): connections[id] = other_id
		return connections[id]
	func _in_current_lobby(id: int, account: int) -> bool:
		return allowed and account == _transport_account(id) and ((is_host() and id > 1) or (not is_host() and id == 1))
	func _steam_account(id: int) -> int:
		if id == me(): return self_id
		return _auth.verified_account(id) if _auth != null else 0
	func _issue_ticket(account: int) -> Dictionary:
		issued += 1
		var h := 100 + issued
		_on_ticket_issued.call_deferred(h, Steam.RESULT_FAIL if reject_issue else Steam.RESULT_OK)
		return {"buffer":PackedByteArray([self_id, account, 8, 9, 0, 0]), "id":h,"size":4}
	func _begin_ticket(data: PackedByteArray, account: int) -> bool:
		begun += 1
		if reject_begin or data != PackedByteArray([account, self_id, 8, 9]): return false
		if not wait_validation:
			_on_ticket_validated.call_deferred(account, 8 if reject_validation else 0, account)
		return true
	func _end_ticket(_account: int) -> void: ended += 1
	func _cancel_ticket(_handle: int) -> void: canceled += 1

var failures := 0
var port := 30000 + randi() % 9000
var sessions: Array[Session] = []
var host: Session


func check(ok: bool, label: String) -> void:
	if not ok: failures += 1
	print("PASS " if ok else "FAIL ", label)


func _until(condition: Callable, limit := 2500) -> bool:
	var end := Time.get_ticks_msec() + limit
	while not condition.call() and Time.get_ticks_msec() < end:
		await get_tree().process_frame
	return condition.call()


func _peer(self_id: int, other_id: int) -> Session:
	var viewport := SubViewport.new()
	viewport.name = "Test%d" % sessions.size()
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(viewport)
	var api := SceneMultiplayer.new()
	get_tree().set_multiplayer(api,viewport.get_path())
	var net := Session.new()
	net.name = "Net"
	net.self_id = self_id
	net.other_id = other_id
	viewport.add_child(net)
	net.status.connect(func(t):net.notices.append(t))
	net.chat_line.connect(func(who,t):net.messages.append([who,t]))
	sessions.append(net)
	var peer := ENetMultiplayerPeer.new()
	if self_id == 1:
		peer.set_bind_ip("127.0.0.1")
		check(peer.create_server(port, 22) == OK,"loopback host")
	else:
		host.other_id = self_id
		check(peer.create_client("127.0.0.1", port) == OK, "connect loopback client")
	net._enable_authentication()
	api.peer_disconnected.connect(func(id): net.connections.erase(id))
	api.peer_authentication_failed.connect(func(id): net.connections.erase(id))
	api.multiplayer_peer = peer
	if self_id == 1: net._start_session_as_host()
	return net


func _clear(guest: Session) -> void:
	guest.leave()
	check(await _until(func():return host._auth.entries.is_empty() and host.members.size() == 1),"all temporary auth and lobby entries released")
	check(host._auth.by_account.is_empty() and host._auth.by_handle.is_empty() and host._accounts.is_empty(),"no stale ticket or connection bindings")


func _ready() -> void:
	host = _peer(1, 2)
	check(not host.multiplayer.allow_object_decoding, "object decoding disabled")
	host.wait_validation = true
	var guest := _peer(2,1)
	check(await _until(func(): return host.begun > 0 and guest.begun > 0), "both peers check a fresh targeted ticket trimmed to its declared size")
	check(not guest.online and host.members.size() == 1 and host.multiplayer.get_peers().is_empty(), "no gameplay or roster before Steam response")
	host._on_ticket_validated(99, 0, 99)
	check(host.members.size() == 1 and host._auth.verified_account(guest.me()) == 0, "unknown validation callback ignored")
	host._on_ticket_validated(2, 0, 2)
	host.wait_validation = false
	check(await _until(func():return guest.online), "mutual verification admits the guest")
	if not guest.online:
		_done()
		return
	var id := guest.me()
	check(host._auth.verified_account(id) == 2 and guest._auth.verified_account(1) == 1, "verified account bound to opposite connection")
	check(host.members[id].players[0].size() == 5 and not guest.members[id].has("account"), "no ticket or account shared in roster")
	check(host.toggle_mute(id,host.members[id]) and not host.toggle_mute(1,host.members[1]), "host mutes guest but cannot mute self")
	check(guest.toggle_mute(1,guest.members[1]) and not guest.is_muted(id), "guest mutes host independently")
	host.send_chat("test one")
	guest.send_chat("test two")
	await get_tree().create_timer(.15).timeout
	check(not ["Robin","test one"] in guest.messages and not ["Robin","test two"] in host.messages, "local chat mutes in both directions")
	check(["Robin","test two"] in guest.messages and ["Robin","test one"] in host.messages, "chat still reaches other listeners")
	await _clear(guest)
	check(guest.canceled == 1 and guest.ended == 1 and host.ended == 1 and host.canceled == 1, "completed tickets canceled and sessions ended")
	guest = _peer(2,1)
	guest.player_name = "A new handle"
	check(await _until(func():return guest.online) and host.is_muted(guest.me()), "same account stays muted through reconnection and renaming")
	check(not guest.is_muted(1), "a departing viewer clears local lobby mute state")
	host._on_ticket_validated(2, Steam.AUTH_SESSION_RESPONSE_AUTH_TICKET_CANCELED,2)
	check(await _until(func():return not guest.online and host.members.size() == 1),"post-admission revocation removes peer")
	await _clear(guest)
	guest = _peer(3,1)
	host.reject_begin = true
	check(await _until(func():return guest._auth == null) and not guest.online,"synchronous ticket refusal")
	host.reject_begin = false
	await _clear(guest)
	guest = _peer(4,1)
	guest.reject_issue = true
	check(await _until(func():return guest._auth == null) and not guest.online,"ticket issuance failure never falls back")
	await _clear(guest)
	guest = _peer(5,1)
	guest.reject_validation = true
	check(await _until(func():return guest._auth == null) and not guest.online,"guest rejects invalid host ticket")
	await _clear(guest)
	guest = _peer(6,1)
	host.allowed = false
	check(await _until(func():return not host._auth.entries.is_empty()),"pending membership")
	await get_tree().create_timer(.24).timeout
	check(not guest.online and host._auth.by_account.is_empty(), "nonmember cannot authenticate")
	for e in host._auth.entries.values(): e.since -= 16000
	check(await _until(func():return guest._auth == null), "bounded handshake timeout")
	host.allowed = true
	await _clear(guest)
	guest = _peer(7,1)
	check(await _until(func():return guest.online) and not host.is_muted(guest.me()),"different account never inherits mute")
	if guest.online:
		check(host.kick_peer(guest.me(),host.members[guest.me()]),"kick verified account")
		check(await _until(func():return not guest.online),"kicked account disconnected")
	await _clear(guest)
	guest = _peer(7,1)
	check(await _until(func():return guest._auth == null) and not guest.online, "rejoin rejected before gameplay")
	check(Net.KICK_REASON in guest.notices, "blocked account sees removal reason")
	await _clear(guest)
	guest = _peer(8,1)
	host.allowed = false
	await get_tree().create_timer(.3).timeout
	host.allowed = true
	check(await _until(func():return guest.online), "late lobby member callback recovers during handshake")
	if guest.online:
		host.allowed = false
		host._auth._next_audit = 0
		host._auth.poll()
		check(host.members.size() == 2, "one delayed lobby update tolerated")
		host._auth._next_audit = 0
		host._auth.poll()
		check(await _until(func():return not guest.online), "sustained lobby departure enforced")
	await _clear(guest)
	# Two relayed guests have a direct verification session only with the host.
	host.allowed = true
	var first := _peer(9,1)
	check(await _until(func():return first.online), "first guest reconnects to clean lobby")
	var second := _peer(10,1)
	var both := await _until(func(): return second.online and first.members.size()==3 and second.members.size()==3)
	check(both,"host admits two independently verified guests")
	if both:
		check(host._auth.entries.size()==2 and first._auth.entries.size()==1 and second._auth.entries.size()==1,"relayed guests authenticate only the host")
		check(host._auth.verified_account(first.me())==9 and host._auth.verified_account(second.me())==10,"same names never mix verified identities")
		check(first.toggle_mute(second.me(),first.members[second.me()]),"relayed guest mutes a same-name guest")
		second.send_chat("relay test")
		check(await _until(func():return ["Robin","relay test"] in host.messages),"relay sends guest chat to host")
		await get_tree().create_timer(.15).timeout
		check(not ["Robin","relay test"] in first.messages,"muted relay stays silent")
		check(host.kick_peer(second.me(),host.members[second.me()]),"host removes second verified guest")
		check(await _until(func():return not second.online and first.online and first.members.size()==2 and host._auth.entries.size()==1),"other verified session stays connected")
	second.leave()
	await _clear(first)
	_done()


func _done() -> void:
	for s in sessions: s.leave()
	check(not host.multiplayer.auth_callback.is_valid() and host._muted.is_empty() and host._aliases.is_empty(), "leave releases moderation, handshake callbacks and ticket state")
	print("RESULT auth checks failures=",failures)
	get_tree().quit(1 if failures else 0)
