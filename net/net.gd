extends Node
## NET: sessions and the lobby. Autoload "Net".
##
## Transports (nothing above this file knows which is in use):
## - Steam: GodotSteam's SteamMultiplayerPeer over a Steam lobby (Valve's relay,
##   no ports). App 480 (Spacewar) with our own lobby tag until our own app exists.
##
## The lobby: every machine sends the host its local players; the host keeps the
## member list, ready flags, chat and match settings, and starts the match through
## Game (game/game.gd), which owns everything after that.
##
## Lifted from Golemheim's net.gd (Steam init, lobby create/join/browse, invites,
## +connect_lobby, the version gate, the ghost-lobby and crossed-join guards), cut
## down to this game. See docs/PROVENANCE.md.

signal status(text: String)
signal members_changed
signal chat_line(who: String, text: String)
signal mute_changed(peer: int, muted: bool)
signal settings_changed
signal session_started  # we're connected (host or client)
signal session_ended(reason: String)
signal lobby_list(rows: Array)
## Every leave(): the session's leftovers (chat, the host's settings) are gone; clear yours.
signal session_reset
## A join is about to swap the peer to a Steam client: a local match can't keep
## running under it (its is_host() would turn false mid-match).
signal join_connecting
## A join ended before we were let in (refused, closed, given up on): whatever the host had already sent us goes.
signal join_dropped

const SteamAuth := preload("res://net/steam_auth.gd")
var _auth: SteamAuth
var _relay_configured := false
var rejections := {}
var _hello_due := {}
var _pending_visibility := VIS_FRIENDS

const LobbyLogic := preload("res://net/lobby_logic.gd")
const SteamInputScript := preload("res://core/steam_input.gd")

const STEAM_APP_ID := 480  # Spacewar (Valve's dev app) until Top Your Pals has its own
const LOBBY_TAG := "topdog"  # must equal lobby_logic.gd GAME_TAG
const GAME_VERSION := "0.3.184"  # shared release version; never increment for a local rebuild
const MAX_MACHINES := 20  # Parker 11-10: "raise loby cap to 20"
const MAX_CLIMBERS := 20
const CHAT_PRESETS := ["Hello!", "Ready!", "Not ready", "Nice one!", "Oops!", "Get off me!", "Hold on!", "GG"]

const VIS_PUBLIC := "public"
const VIS_FRIENDS := "friends"
const VIS_INVITE := "invite"

# A shipping export has neither feature. No run-time argument can enable tools.
const VISIBILITIES := [VIS_FRIENDS, VIS_INVITE, VIS_PUBLIC]
const VISIBILITY_LABELS := ["FRIENDS", "INVITE ONLY", "PUBLIC"]
var lobby_visibility := VIS_FRIENDS


static func internal_build() -> bool:
	return OS.has_feature("editor") or OS.has_feature("topdog_internal")


func tools_allowed() -> bool:
	return internal_build() and not ((online or steam_lobby != 0) and lobby_visibility == VIS_PUBLIC)


func visibility_label() -> String:
	var i := VISIBILITIES.find(lobby_visibility)
	return VISIBILITY_LABELS[i] if i >= 0 else "PUBLIC"


func _apply_session_policy() -> void:
	if not tools_allowed():
		Feel.reset()


var steam_ok := false
## Reads controllers through Steam's controller API (core/steam_input.gd); made when Steam starts.
var steam_input: Node = null
var steam_lobby := 0
var online := false
## peer id -> {"name": String, "players": [{name, tint}], "ready": bool}
var members := {}
var settings := Modes.default_settings()
var in_match := false

var _pending_lobby := false
var _joining_lobby := 0
var _join_started_ms := 0
var _awaiting_accept := false
const JOIN_TIMEOUT_MS := 20000
var _hosting := false
var _invite_lobby := 0
var _list_wanted := false
var _text_filter := preload("res://net/text_filter.gd").new()
var _chat_times := {}
var _aliases := {}
var _muted := {}
var _lobby_limits := {}
var _member_names := {}  # local HUD display cache, never included in roster RPCs
# Host only. Never accept a Steam ID from a player dictionary or a hello.
# Admission is by connection, and exclusion lasts for this lobby across rematches.
var _accounts := {}  # connected peer -> transport Steam ID
var _chat_sources := {}  # guests that understand a sender peer ID on chat lines
var _removed_accounts := {}
var _removing := {}  # peer -> unique pending disconnect token
const KICK_REASON := "The host removed you from this lobby."
const REMOVAL_NOTICE_SECONDS := 0.2
const CHAT_GAP_MS := 500  # one chat line per machine per half second
const CHAT_INPUT_CAP := 140
const CHAT_CAP := 200  # letters kept from any chat line we receive
## THE COALESCED ROSTER: the host marks the member list dirty and sends it at most
## every MEMBERS_GAP_MS, and only when it really changed (each send makes main resend
## the waiting room's poses to every guest).
const MEMBERS_GAP_MS := 250
var _members_dirty := false
var _members_sent_ms := -100000
var _sent_members := {}
## The player's own match settings, kept while a host's settings stand in (a guest).
var _own_settings := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if multiplayer is SceneMultiplayer: multiplayer.allow_object_decoding = false
	# Steam starts when Online play opens (ensure_steam), not at boot. PROVEN by
	# Parker on 0.1.3: his pad worked only with Steam off. On the shared dev app
	# (480) Steam applies Spacewar's controller settings, which hand the game
	# nothing. (0.1.1's late start looked like it failed only because Practice was
	# hard-wired to the keyboard then.) Our own app ID ends this. --steam starts it
	# at boot; +connect_lobby starts it for an invite.
	if "--steam" in OS.get_cmdline_user_args():
		_init_steam()
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(func(): _end("Couldn't connect"))
	multiplayer.server_disconnected.connect(func():
		_end("The host left the game." if online else "The host closed the connection before letting you in."))
	var argv := OS.get_cmdline_args()
	for i in argv.size():
		# Steam launches a CLOSED game with +connect_lobby <id> when a friend
		# accepts an invite; join_requested only fires for a running game.
		if argv[i] == "+connect_lobby" and i + 1 < argv.size() and int(argv[i + 1]) > 0:
			_init_steam()
			call_deferred("join_steam", int(argv[i + 1]))


func _process(_delta: float) -> void:
	if steam_ok:
		Steam.run_callbacks()  # every frame, online or not: invites arrive here
	if _auth != null: _auth.poll()
	if not _hello_due.is_empty():
		for id in _hello_due.keys():
			if Time.get_ticks_msec() >= _hello_due[id]:
				_hello_due.erase(id)
				_disconnect_guest(id, "Joining timed out. Please rejoin.")
	if _hosting and _pending_lobby and Time.get_ticks_msec() - _host_started_ms >= JOIN_TIMEOUT_MS:
		# Steam never answered the lobby request: let the player try again.
		_pending_lobby = false
		_hosting = false
		status.emit("Steam didn't answer. Try hosting again.")
	if _members_dirty:
		_flush_members()
	if _joining_lobby != 0:
		var peer := multiplayer.multiplayer_peer
		if not _awaiting_accept and peer is SteamMultiplayerPeer and 1 in multiplayer.get_peers() and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
			_on_connected()
		if Time.get_ticks_msec() - _join_started_ms >= JOIN_TIMEOUT_MS:
			leave()
			status.emit("The host did not finish connecting. Refresh the list and try joining again.")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		leave()


## Cut our connections on the Steam singleton as the tree closes (Golemheim's
## THE STEAM EXIT CUT: GodotSteam's teardown crashed a quit holding them).
func _exit_tree() -> void:
	if _auth != null:
		_auth.close()
		_auth = null
	if not ClassDB.class_exists(&"Steam"):
		return
	for sig in Steam.get_signal_list():
		for c in Steam.get_signal_connection_list(sig.name):
			if c.callable.get_object() == self:
				Steam.disconnect(sig.name, c.callable)


func is_host() -> bool:
	return multiplayer.multiplayer_peer == null or multiplayer.is_server()


func me() -> int:
	return multiplayer.get_unique_id()


func my_name() -> String:
	if steam_ok:
		return str(Steam.getPersonaName())
	return OS.get_environment("USERNAME") if OS.get_environment("USERNAME") != "" else "Player"


# ================================================================ Steam

var _steam_tried := false


## Start Steam once, on first need (the Online screen).
func ensure_steam() -> void:
	if not steam_ok:
		_steam_tried = false
		_init_steam()


func _init_steam() -> void:
	if _steam_tried:
		return
	_steam_tried = true
	if "--no-steam" in OS.get_cmdline_user_args() or not ClassDB.class_exists(&"Steam"):
		return
	var res: Dictionary = Steam.steamInitEx(STEAM_APP_ID, false)
	if int(res.get("status", -1)) != Steam.STEAM_API_INIT_RESULT_OK:
		print("[Net] Steam init failed (is Steam running?): ", res)
		return
	steam_ok = true
	# Disable ICE candidate sharing before opening any P2P socket.
	_relay_configured = Steam.setGlobalConfigValueInt32(Steam.NETWORKING_CONFIG_P2P_TRANSPORT_ICE_ENABLE, 0)
	Steam.initRelayNetworkAccess()
	Steam.get_auth_session_ticket_response.connect(_on_ticket_issued)
	Steam.validate_auth_ticket_response.connect(_on_ticket_validated)
	if Steam.initFilterText():
		_text_filter.steam_filter = Steam.filterText
	Steam.lobby_created.connect(_on_lobby_created)
	Steam.lobby_joined.connect(_on_lobby_joined)
	Steam.lobby_match_list.connect(_on_lobby_match_list)
	Steam.join_requested.connect(_on_join_requested)
	Steam.lobby_data_update.connect(_on_lobby_data_update)
	print("[Net] Steam ready")
	# Steam takes the controllers once it's running here: read them through it.
	steam_input = SteamInputScript.new()
	steam_input.name = "SteamInput"
	add_child(steam_input)
	steam_input.start()


func _secure_peer(peer: SteamMultiplayerPeer) -> void:
	# Server relay here refers to Godot forwarding guest-to-guest messages.
	# Steam's network route is a separate setting applied before socket creation.
	_enable_authentication()
	multiplayer.multiplayer_peer = peer


func _enable_authentication() -> void:
	if _auth != null:
		_auth.close()
	_auth = SteamAuth.new()
	_auth.start(self)


func _auth_lost(guard: RefCounted, reason: String) -> void:
	if guard == _auth:
		_end(reason)


func _on_ticket_issued(handle: int, result: int) -> void:
	if _auth != null: _auth.issued(handle, result)


func _on_ticket_validated(account: int, result: int, owner: int) -> void:
	if _auth != null: _auth.validated(account, result, owner)


func _transport_account(id: int) -> int:
	var peer := multiplayer.multiplayer_peer
	if peer is SteamMultiplayerPeer and steam_ok:
		var account := int(peer.get_steam_id_for_peer_id(id))
		if account > 0: return account
		# During admission, the packet peer may already carry the connected
		# account before the transport's reverse lookup is populated.
		if id in multiplayer.get_authenticating_peers() or id in multiplayer.get_peers():
			var packet := peer.get_peer(id) as SteamPacketPeer
			if packet != null: return maxi(0, int(packet.get_steam_id()))
	return 0


func _in_current_lobby(id: int, account: int) -> bool:
	if not steam_ok or steam_lobby == 0 or account <= 0 or account == Steam.getSteamID(): return false
	var owner := int(Steam.getLobbyOwner(steam_lobby))
	if id == 1:
		return not is_host() and account == owner
	if not is_host() or owner != Steam.getSteamID(): return false
	var count := int(Steam.getNumLobbyMembers(steam_lobby))
	if count < 2 or count > MAX_MACHINES: return false
	for i in count:
		if Steam.getLobbyMemberByIndex(steam_lobby, i) == account: return true
	return false


func _issue_ticket(account: int) -> Dictionary:
	return Steam.getAuthSessionTicket(account)


func _begin_ticket(data: PackedByteArray, account: int) -> bool:
	return Steam.beginAuthSession(data, data.size(), account) == Steam.BEGIN_AUTH_SESSION_RESULT_OK


func _cancel_ticket(handle: int) -> void:
	if steam_ok: Steam.cancelAuthTicket(handle)


func _end_ticket(account: int) -> void:
	if steam_ok: Steam.endAuthSession(account)


# Only short, locally defined categories go into this per-session counter.
func record_rejection(kind: String) -> void:
	rejections[kind] = int(rejections.get(kind, 0)) + 1


func _ready_for_secure_play() -> bool:
	if not _relay_configured:
		status.emit("Steam couldn't enable private routing. Restart Steam and try again.")
	return _relay_configured


func host_steam(visibility := VIS_FRIENDS, lobby_name := "") -> void:
	if online or _pending_lobby:
		return  # one round-trip at a time: a second createLobby tore the live peer
	if not steam_ok:
		status.emit("Steam isn't running. Start Steam and restart the game.")
		return
	if visibility not in VISIBILITIES or not _ready_for_secure_play(): return
	_pending_visibility = visibility
	_pending_lobby = true
	_hosting = true
	_host_started_ms = Time.get_ticks_msec()
	_pending_name = lobby_name if lobby_name != "" else "%s's climb" % my_name()
	status.emit("Creating a Steam lobby...")
	var t := Steam.LOBBY_TYPE_PUBLIC
	if visibility == VIS_FRIENDS:
		t = Steam.LOBBY_TYPE_FRIENDS_ONLY
	elif visibility == VIS_INVITE:
		t = Steam.LOBBY_TYPE_PRIVATE
	Steam.createLobby(t, MAX_MACHINES)


var _pending_name := ""
var _host_started_ms := 0


func _on_lobby_created(result: int, lobby_id: int) -> void:
	# THE LATE REPLY: past the host timeout (or after a leave) nobody wants this lobby.
	# Without this a reply 20 s late made us host of a public lobby out of nowhere.
	var wanted := _hosting
	if wanted:
		_pending_lobby = false  # (not when unwanted: a join may be pending now)
	_hosting = false
	if result != Steam.RESULT_OK:
		if wanted:
			status.emit("Steam lobby failed (%d)" % result)
		return
	if online or not wanted:
		Steam.setLobbyJoinable(lobby_id, false)
		Steam.leaveLobby(lobby_id)
		return
	steam_lobby = lobby_id
	lobby_visibility = _pending_visibility
	Steam.setLobbyData(lobby_id, "game", LOBBY_TAG)
	Steam.setLobbyData(lobby_id, "visibility", lobby_visibility)
	Steam.setLobbyData(lobby_id, "auth", SteamAuth.PROTOCOL)
	Steam.setLobbyData(lobby_id, "version", GAME_VERSION)
	Steam.setLobbyData(lobby_id, "name", _pending_name)
	Steam.setLobbyData(lobby_id, "host", my_name())
	Steam.setLobbyData(lobby_id, "mode", str(settings.mode))
	var peer := SteamMultiplayerPeer.new()
	peer.set_server_relay(true)
	var err = peer.host_with_lobby(lobby_id)
	if err is int and err != OK:
		# NO GHOST LOBBY: never leave a tagged, joinable room nobody serves.
		Steam.setLobbyJoinable(lobby_id, false)
		Steam.leaveLobby(lobby_id)
		steam_lobby = 0
		status.emit("Steam socket failed (%s)" % err)
		return
	_secure_peer(peer)
	_start_session_as_host()
	Steam.setLobbyJoinable(lobby_id, true)


func request_lobby_list() -> void:
	if not steam_ok:
		lobby_list.emit([])
		return
	_list_wanted = true
	Steam.addRequestLobbyListStringFilter("game", LOBBY_TAG, Steam.LOBBY_COMPARISON_EQUAL)
	Steam.addRequestLobbyListDistanceFilter(Steam.LOBBY_DISTANCE_FILTER_WORLDWIDE)
	Steam.requestLobbyList()


static func _version_label(value: String) -> String:
	# This field is shown in mismatch notices. Only display version numbers.
	if value.is_empty() or value.length() > 24: return ""
	var parts := value.split(".")
	if parts.size() != 3: return ""
	for n in parts:
		if not n.is_valid_int() or str(int(n)) != n or int(n) < 0: return ""
	return value


func _on_lobby_match_list(lobbies: Array) -> void:
	if not _list_wanted:
		return
	_list_wanted = false
	var raw: Array = []
	for l in lobbies:
		if Steam.getLobbyData(l, "visibility") not in ["", VIS_PUBLIC]: continue
		raw.append({
			"compatible":Steam.getLobbyData(l, "auth") == SteamAuth.PROTOCOL,
			"id": int(l), "game": Steam.getLobbyData(l, "game"), "version": _version_label(Steam.getLobbyData(l, "version")),
			"name": _filtered_name(Steam.getLobbyData(l, "name"), 0, 64),
			"host": _filtered_name(Steam.getLobbyData(l, "host"), 0, 32),
			"mode": Steam.getLobbyData(l, "mode"), "count": Steam.getNumLobbyMembers(l), "max": Steam.getLobbyMemberLimit(l),
		})
	lobby_list.emit(LobbyLogic.rows_from(raw, GAME_VERSION))


func join_steam(lobby_id: int) -> void:
	if _pending_lobby:
		if _joining_lobby != 0 and Time.get_ticks_msec() - _join_started_ms >= JOIN_TIMEOUT_MS:
			leave()
		else:
			status.emit("Still connecting to the lobby. Please wait...")
			return
	if online:
		status.emit("Already connected. Leave the current lobby before joining another.")
		return
	if lobby_id == 0:
		status.emit("This lobby is no longer available. Refresh the list.")
		return
	if not steam_ok:
		status.emit("Steam isn't running.")
		return
	if not _ready_for_secure_play(): return
	if _own_settings.is_empty():
		_own_settings = settings.duplicate(true)  # the host's arrive next; leave() puts these back
	_pending_lobby = true
	_joining_lobby = lobby_id
	_join_started_ms = Time.get_ticks_msec()
	_awaiting_accept = false
	status.emit("Joining lobby...")
	Steam.joinLobby(lobby_id)

## THE FRIENDS LIST (lifted from Golemheim's friends_in_game): Steam friends running
## this game right now, [{id, name, lobby}], those in a joinable game first. lobby 0
## means playing but not in a game you can join. Empty without Steam.
func friends_in_game() -> Array:
	var out: Array = []
	ensure_steam()
	if not steam_ok:
		return out
	var app := int(Steam.getAppID())
	var flag := int(Steam.FRIEND_FLAG_IMMEDIATE)
	for i in int(Steam.getFriendCount(flag)):
		var sid := int(Steam.getFriendByIndex(i, flag))
		var gp: Dictionary = Steam.getFriendGamePlayed(sid)
		if gp.is_empty() or int(gp.get("id", 0)) != app:
			continue
		out.append({"id": sid, "name": _filtered_name(Steam.getFriendPersonaName(sid), sid, 32), "lobby": int(gp.get("lobby", 0))})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if (int(a.lobby) != 0) != (int(b.lobby) != 0):
			return int(a.lobby) != 0
		return str(a.name).naturalnocasecmp_to(str(b.name)) < 0)
	return out


func invite_friends() -> void:
	if not steam_ok or steam_lobby == 0:
		return
	if Steam.isOverlayEnabled():
		Steam.activateGameOverlayInviteDialog(steam_lobby)
	else:
		status.emit("The Steam overlay isn't available here (launch through Steam). Friends can still join from your Steam profile.")


## A running game: a friend's invite was accepted. Check the build first.
func _on_join_requested(lobby_id: int, _steam_id: int) -> void:
	if online:
		status.emit("Leave this game first, then accept the invite.")
		return
	_invite_lobby = lobby_id
	if not Steam.requestLobbyData(lobby_id):
		_invite_lobby = 0
		status.emit("Couldn't reach the friend's lobby")


func _on_lobby_data_update(_success: bool, lobby_id: int, _member: int) -> void:
	if _invite_lobby == 0 or lobby_id != _invite_lobby or online:
		return
	_invite_lobby = 0
	var v := _version_label(Steam.getLobbyData(lobby_id, "version"))
	if v != GAME_VERSION:
		status.emit("Can't join: they're on version %s (you have %s)" % [v if v != "" else "unknown", GAME_VERSION])
		return
	join_steam(lobby_id)


func _on_lobby_joined(lobby_id: int, _perms: int, _locked: bool, response: int) -> void:
	if lobby_id != _joining_lobby and lobby_id != steam_lobby:
		# Not one we're waiting for. (The code review, 12-30: while our own lobby was being made, the late answer to a join
		# we had given up on was taken for a join.) Our own new lobby's entry comes here too, before lobby_created: kept.
		var own := _hosting and Steam.getLobbyOwner(lobby_id) == Steam.getSteamID()
		if response == Steam.CHAT_ROOM_ENTER_RESPONSE_SUCCESS and not own:
			Steam.leaveLobby(lobby_id)
		return
	if response != Steam.CHAT_ROOM_ENTER_RESPONSE_SUCCESS:
		_end("Couldn't enter the lobby (%d)" % response)
		return
	if Steam.getLobbyOwner(lobby_id) == Steam.getSteamID():
		if steam_lobby == 0 and not _hosting:
			# A joiner made owner: the host's leave and our join crossed. Nobody serves it.
			Steam.leaveLobby(lobby_id)
			_end("That lobby has no host any more")
		return
	if online:
		if lobby_id == steam_lobby: return
		Steam.leaveLobby(lobby_id)
		_pending_lobby = false
		_joining_lobby = 0
		return
	if lobby_id == steam_lobby and _auth != null:
		return  # (a second answer for the lobby we are already joining: it built the connection again)
	steam_lobby = lobby_id
	if str(Steam.getLobbyData(lobby_id, "game")) != LOBBY_TAG:
		_end("That friend is in a different game.")
		return
	var v := _version_label(Steam.getLobbyData(lobby_id, "version"))
	if v != GAME_VERSION:
		_end("Can't join: they're on version %s (you have %s)" % [v if v != "" else "unknown", GAME_VERSION])
		return
	if Steam.getLobbyData(lobby_id, "auth") != SteamAuth.PROTOCOL:
		_end("This lobby uses a different network update. Both players need the latest build.")
		return
	var visibility := str(Steam.getLobbyData(lobby_id, "visibility"))
	lobby_visibility = visibility if visibility in VISIBILITIES else VIS_PUBLIC
	var peer := SteamMultiplayerPeer.new()
	peer.set_server_relay(true)
	var err = peer.connect_to_lobby(lobby_id)
	if err is int and err != OK:
		_end("Steam connect failed (%s)" % err)
		return
	join_connecting.emit()  # (main ends a running local match before the peer swaps)
	_secure_peer(peer)
	status.emit("Verifying the Steam lobby...")


# ================================================================ the session

func _start_session_as_host() -> void:
	_clear_moderation()
	Players.prepare_online(my_name())
	online = true
	_apply_session_policy()
	in_match = false
	members.clear()
	members[1] = {"mute_tag": _alias_for(0), "name": clean_text(my_name(), 32), "players": _local_players(), "ready": false}
	_members_dirty = false
	_sent_members = members.duplicate(true)
	members_changed.emit()
	session_started.emit()


func _on_connected() -> void:
	if _auth != null and (_auth.verified_account(1) <= 0 or 1 not in multiplayer.get_peers()): return
	if _awaiting_accept or online:
		return
	Players.prepare_online(my_name())
	_awaiting_accept = true
	status.emit("Connected to Steam. Waiting for the host to accept your player...")
	_rpc_hello.rpc_id(1, GAME_VERSION, my_name(), _local_players())


func _clear_moderation() -> void:
	rejections.clear()
	_hello_due.clear()
	_accounts.clear()
	_aliases.clear()
	_muted.clear()
	_lobby_limits.clear()
	_chat_sources.clear()
	_member_names.clear()
	_removed_accounts.clear()
	_removing.clear()


func _steam_account(id: int) -> int:
	if id <= 0 or not steam_ok:
		return 0
	if id == me():
		return int(Steam.getSteamID())
	if _auth != null:
		return _auth.verified_account(id)
	if _accounts.has(id):
		return _accounts[id]
	var peer := multiplayer.multiplayer_peer
	if peer is SteamMultiplayerPeer and id in multiplayer.get_peers():
		return maxi(0, int(peer.get_steam_id_for_peer_id(id)))
	return 0


func _on_peer_connected(id: int) -> void:
	if not is_host():
		return
	_hello_due[id] = Time.get_ticks_msec() + 8000
	var account := _steam_account(id)
	if account > 0 and _removed_accounts.has(account):
		_disconnect_guest(id, KICK_REASON)


# The host assigns a lobby-only alias per account. Relayed guests can mute
# each other without distributing Steam IDs or conflating duplicate names.
func _alias_for(account: int) -> String:
	if account > 0 and _aliases.has(account): return _aliases[account]
	var tag := Crypto.new().generate_random_bytes(12).hex_encode()
	if account > 0: _aliases[account] = tag
	return tag


func can_mute(id: int) -> bool:
	return online and id > 0 and id != me() and members.has(id) and not _removing.has(id) \
		and not str(members[id].get("mute_tag", "")).is_empty()


func is_muted(id: int) -> bool:
	return can_mute(id) and _muted.has(members[id].mute_tag)


func toggle_mute(id: int, expected_member: Dictionary) -> bool:
	if not can_mute(id) or not is_same(members[id], expected_member): return false
	var tag: String = members[id].mute_tag
	if _muted.has(tag):
		_muted.erase(tag)
	else:
		_muted[tag] = true
		if _muted.size() > 256: _muted.erase(_muted.keys()[0])
	mute_changed.emit(id, _muted.has(tag))
	return true


func _chat_muted(who: String, id: int) -> bool:
	if id != 0: return not members.has(id) or is_muted(id)
	if who != "" and not _muted.is_empty():
		for peer in members:
			if is_muted(peer) and members[peer].name == who: return true
	return false


func can_kick(id: int) -> bool:
	return online and is_host() and id > 1 and members.has(id) and not _removing.has(id) \
		and id in multiplayer.get_peers()


# Deliberately local, never an RPC. A stale confirmation cannot remove the
# occupant of a reused peer ID, even when both players share a display name.
func kick_peer(id: int, expected_member: Dictionary) -> bool:
	if not can_kick(id) or not is_same(members[id], expected_member):
		return false
	var account := _steam_account(id)
	if account > 0:
		_removed_accounts[account] = true
	_disconnect_guest(id, KICK_REASON)
	return true


func _disconnect_guest(id: int, reason: String) -> void:
	if _removing.has(id) or not is_host() or id <= 1 or id not in multiplayer.get_peers():
		return
	var ticket := RefCounted.new()
	_removing[id] = ticket
	_rpc_refused.rpc_id(id, reason)
	_remove_member(id)
	# A same-tick disconnect can discard even a reliable notice. Give it a
	# brief head start, then enforce disconnection even if the guest stays.
	# A departure or lobby switch invalidates this exact ticket.
	await get_tree().create_timer(REMOVAL_NOTICE_SECONDS, true, false, true).timeout
	if _removing.get(id) == ticket and is_host() and id in multiplayer.get_peers():
		# Stop scene broadcasts now, before the transport closes its channels.
		# SceneMultiplayer.disconnect_peer suppresses the local signal. Send
		# it once for the loading barrier, chair, grips and round cleanup.
		var session := multiplayer as SceneMultiplayer
		session.disconnect_peer(id)
		if _removing.get(id) == ticket and id not in session.get_peers():
			session.peer_disconnected.emit(id)


func _on_peer_disconnected(id: int) -> void:
	if _auth != null: _auth.release(id)
	_hello_due.erase(id)
	if not is_host():
		return
	_accounts.erase(id)
	_removing.erase(id)
	_remove_member(id)


func _remove_member(id: int) -> void:
	_hello_due.erase(id)
	_chat_times.erase(id)
	_lobby_limits.erase(id)
	_chat_sources.erase(id)
	if members.has(id):
		var n: String = members[id].name
		members.erase(id)
		_member_names.erase(id)
		_push_members()
		_send_chat_line("", "%s left" % n)


func _local_players() -> Array:
	var out: Array = []
	for s in Players.slots.size():
		out.append({"state_sync": 1, "chat_source": 1, "name": clean_text(str(Players.slots[s].name), 40), "random": bool(Players.slots[s].get("random", false)), "tint": Players.slots[s].tint, "slot": s, "appearance": Wardrobe.for_slot(s)})
	return out


## Re-send our local players (after a local player joins or leaves in the lobby).
func update_local_players() -> void:
	if not online or in_match:
		return
	if is_host():
		var players := _local_players()
		if not can_fit_players(1, players.size()):
			status.emit("That lobby is full (%d players maximum)." % MAX_CLIMBERS)
			return
		members[1].players = players
		_push_members()
	else:
		_rpc_players.rpc_id(1, _local_players())


@rpc("any_peer", "call_remote", "reliable")
func _rpc_hello(version: String, pname: String, players: Array) -> void:
	if not is_host():
		return
	var id := multiplayer.get_remote_sender_id()
	if not online or id <= 1 or _removing.has(id):
		return
	var account := _steam_account(id)
	if (_auth != null or multiplayer.multiplayer_peer is SteamMultiplayerPeer) and (
			_auth == null or account <= 0 or _auth.verified_account(id) != account or not _in_current_lobby(id, account)):
		_disconnect_guest(id, "Steam could not identify this connection. Please rejoin.")
		return
	if _removed_accounts.has(account):
		_disconnect_guest(id, KICK_REASON)
		return
	if version != GAME_VERSION:
		_disconnect_guest(id, "The host is on version %s. Update both games." % GAME_VERSION)
		return
	if members.has(id):
		# A second hello from a member: only its players can have changed. No second
		# "joined" line, no settings resend (a looping client spammed every peer).
		_rpc_players(players)
		return
	if in_match:
		_disconnect_guest(id, "That game is mid-match. Try again when it's back in the lobby.")
		return
	var cleaned := _clean_players(players)
	if cleaned.is_empty() or pname.length() > 256:
		record_rejection("invalid_players")
		_disconnect_guest(id, "Please rejoin with valid player settings.")
		return
	if members.size() >= MAX_MACHINES or not can_fit_players(id, cleaned.size()):
		_disconnect_guest(id, "That lobby is full")
		return
	# Use the persona Steam associates with the transport when available.
	# A display name can change and is never an admission or exclusion key.
	var n := clean_text(pname, 32)
	if steam_ok and account > 0:
		var persona := clean_text(str(Steam.getFriendPersonaName(account)), 32)
		if not persona.is_empty() and persona != "[unknown]":
			n = persona
	if n == "":
		n = "Player"
	# Advertised inside the existing player dictionary so an older host can ignore it.
	var sync := is_same(players[0].get("state_sync"), 1)
	if is_same(players[0].get("chat_source"), 1):
		_chat_sources[id] = true
	if account > 0:
		_accounts[id] = account
	_hello_due.erase(id)
	members[id] = {"mute_tag":_alias_for(account), "name": n, "players": cleaned, "ready": false, "state_sync": sync}
	_rpc_settings.rpc_id(id, settings)
	_push_members()
	_send_chat_line("", "%s joined" % n)


@rpc("any_peer", "call_remote", "reliable")
func _rpc_players(players: Array) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not is_host() or not members.has(id):
		return
	if in_match or not _allow_lobby(id,"players",12):
		return
	var cleaned := _clean_players(players)
	if cleaned.is_empty():
		record_rejection("invalid_players")
		return
	if cleaned == members[id].players:
		return  # the same players again: nothing to tell anyone, and they stay ready
	if not can_fit_players(id, cleaned.size()):
		_rpc_note_capacity.rpc_id(id)
		return
	members[id].players = cleaned
	members[id].ready = false
	_push_members()


## Host: the member list changed; it goes out within MEMBERS_GAP_MS (coalesced).
func _push_members() -> void:
	_members_dirty = true
	_flush_members()


## Host: the list goes out now, whatever the gap. Before a match starts: the start used to overtake a member let in within
## the last quarter second, who then ended the match on its machine when the list came (the code review, 12-30).
func send_members_now() -> void:
	_flush_members(true)


func _flush_members(force := false) -> void:
	if not _members_dirty or not is_host():
		return
	var now := Time.get_ticks_msec()
	if not force and now - _members_sent_ms < MEMBERS_GAP_MS:
		return  # _process sends it when the gap is up
	_members_dirty = false
	if members == _sent_members:
		return  # changed and changed back: nothing to send
	_members_sent_ms = now
	_sent_members = members.duplicate(true)
	_rpc_members.rpc(members)


func _allow_lobby(id: int, kind: String, cap: int) -> bool:
	if id <= 0: return false
	var limits: Dictionary = _lobby_limits.get(id, {})
	var t := Time.get_ticks_msec()
	var w: Array = limits.get(kind, [t, 0])
	if t - w[0] >= 1000: w = [t, 0]
	if w[1] >= cap:
		record_rejection("lobby_rate")
		return false
	w[1] += 1
	limits[kind] = w
	_lobby_limits[id] = limits
	return true


func _clean_players(players: Array) -> Array:
	if players.is_empty() or players.size() > Players.MAX_LOCAL: return []
	var out: Array = []
	var slots := {}
	for p in players:
		if not p is Dictionary or p.size() > 10: return []
		var slot: Variant = p.get("slot", out.size())
		if not slot is int or slot < 0 or slot >= Players.MAX_LOCAL or slots.has(slot): return []
		slots[slot] = true
		var nm: Variant = p.get("name", "Climber")
		var random: Variant = p.get("random", true)
		var tint: Variant = p.get("tint", Color.WHITE)
		var look: Variant = p.get("appearance", {})
		if not nm is String or nm.length() > 160 or not random is bool or not tint is Color: return []
		if not is_finite(tint.r) or not is_finite(tint.g) or not is_finite(tint.b) or not is_finite(tint.a): return []
		if not look is Dictionary or look.size() > 8: return []
		for key in ["head","skin","speedo","belt"]:
			if not look.get(key,0) is int: return []
		if not look.get("effect","") is String or look.get("effect","").length() > 64: return []
		var color := Color(clampf(tint.r,0,1), clampf(tint.g,0,1), clampf(tint.b,0,1), 1)
		out.append({"name":clean_text(nm, 40), "random":random, "tint":color, "slot":slot, "appearance":Wardrobe.clean(look)})
	return out


func _clean_members(source: Dictionary) -> Dictionary:
	if not source.has(1) or source.size() > MAX_MACHINES: return {}
	var clean := {}
	var tags := {}
	var total := 0
	for id in source:
		if not id is int or id <= 0 or id > 0x7fffffff: return {}
		var m: Variant = source[id]
		if not m is Dictionary or m.size() > 8 or not m.get("players") is Array: return {}
		if not m.get("name") is String or m.name.length() > 128 or not m.get("ready") is bool: return {}
		var tag: Variant = m.get("mute_tag", "")
		if not tag is String or tag.length() != 24 or not tag.is_valid_hex_number() or tags.has(tag): return {}
		if not m.get("state_sync",false) is bool: return {}
		tags[tag] = true
		var players := _clean_players(m.players)
		total += players.size()
		if players.is_empty() or total > MAX_CLIMBERS: return {}
		clean[id] = {"name":clean_text(m.name,32), "players":players, "ready":m.ready,
			"mute_tag":tag, "state_sync":m.get("state_sync", false) == true}
	return clean


func _valid_settings(s: Dictionary) -> bool:
	if s.size() > 12 or not s.get("mode") in ["scramble", "tower", "delmar"]: return false
	if not s.get("timer") in Modes.TIMERS or not s.get("spawn") in Modes.SPAWNS: return false
	if not s.get("base") in Modes.BASES or not s.get("stage") in ["plaza", "dock"]: return false
	return true


@rpc("authority", "call_remote", "reliable")
func _rpc_note_capacity() -> void:
	status.emit("That lobby is full (%d players maximum)." % MAX_CLIMBERS)


func can_fit_players(id: int, count: int) -> bool:
	var previous: Array = members.get(id, {}).get("players", [])
	return _climber_count() - previous.size() + count <= MAX_CLIMBERS


func _climber_count() -> int:
	var n := 0
	for m in members.values():
		n += m.players.size()
	return n


@rpc("authority", "call_remote", "reliable")
func _rpc_refused(reason: String) -> void:
	_end(filtered_message(reason))


@rpc("authority", "call_local", "reliable")
func _rpc_members(m: Dictionary) -> void:
	# The host only sends a list that changed; a guest still checks (a resend of the
	# same list must not make main resend the waiting room).
	if not is_host():
		if not _allow_lobby(1,"members",12): return
		m = _clean_members(m)
		if m.is_empty():
			record_rejection("invalid_members")
			return
	var changed := is_host() or m != members
	members = m
	if _awaiting_accept and members.has(me()):
		_awaiting_accept = false
		_pending_lobby = false
		_joining_lobby = 0
		online = true
		_apply_session_policy()
		changed = true
		session_started.emit()
	if changed:
		_member_names.clear()
		members_changed.emit()


func set_ready(on: bool) -> void:
	if is_host():
		members[1].ready = on
		_push_members()
	else:
		_rpc_ready.rpc_id(1, on)


@rpc("any_peer", "call_remote", "reliable")
func _rpc_ready(on: bool) -> void:
	var id := multiplayer.get_remote_sender_id()
	if is_host() and not in_match and members.has(id) and _allow_lobby(id,"ready",12) and bool(members[id].ready) != on:
		members[id].ready = on
		_push_members()


func all_ready() -> bool:
	for id in members:
		if id != 1 and not members[id].ready:
			return false
	return _climber_count() >= int(Modes.row(str(settings.get("mode", "scramble"))).min_players) and _climber_count() <= MAX_CLIMBERS


func send_chat(text: String) -> void:
	if not online or not members.has(me()): return
	text = clean_text(text, CHAT_INPUT_CAP)
	if text == "":
		return
	if is_host():
		_relay_chat(1, text)
	else:
		_rpc_chat.rpc_id(1, text)


@rpc("any_peer", "call_remote", "reliable")
func _rpc_chat(text: String) -> void:
	var id := multiplayer.get_remote_sender_id()
	if is_host() and members.has(id) and _allow_lobby(id,"chat",8):
		if text.length() > CHAT_INPUT_CAP * 4:
			record_rejection("chat_size")
			return
		text = clean_text(text, CHAT_INPUT_CAP)
		if text != "":
			_relay_chat(id, text)


func _relay_chat(id: int, text: String) -> void:
	var now := Time.get_ticks_msec()
	if _chat_times.has(id) and now - int(_chat_times[id]) < CHAT_GAP_MS:
		record_rejection("chat_rate")
		return  # rate limit, per machine (the host relays everyone's chat)
	_chat_times[id] = now
	var who: String = members[id].name if members.has(id) else "?"
	_send_chat_line(who, text, id)


# Only admitted peers receive chat. A guest supplies only text to _rpc_chat.
# The host supplies the sending peer ID, never a client-provided account ID.
func _send_chat_line(who: String, text: String, sender := 0) -> void:
	for id in multiplayer.get_peers():
		if not members.has(id):
			continue
		if sender > 0 and _chat_sources.has(id):
			_rpc_chat_line.rpc_id(id, who, text, sender)
		else:
			_rpc_chat_line.rpc_id(id, who, text)
	_rpc_chat_line(who, text, sender)


## SAFE CHAT ON RECEIPT: every machine cleans what it is handed (a guest's words, or a
## host's), so no consumer sees markup or control letters. "[" arrives as "[lb]", which
## a RichTextLabel's append_text shows as "[" (unescape_chat() for plain labels).
@rpc("authority", "call_local", "reliable")
func _rpc_chat_line(who: String, text: String, sender_id := 0) -> void:
	if not is_host() and not _allow_lobby(1,"chat_in",MAX_MACHINES * 5): return
	if who.length() > 128 or text.length() > CHAT_CAP * 4:
		record_rejection("chat_size")
		return
	who = clean_text(who, 32)
	if _chat_muted(who, sender_id): return
	var source := _steam_account(sender_id) if sender_id > 0 else _chat_source(who)
	text = filtered_message(text, source)
	if text.is_empty():
		return
	var sender := _filtered_name(who, source, 32) if not who.is_empty() else ""
	chat_line.emit(escape_chat(sender), escape_chat(text))


# A legacy chat packet carries a name. For an ambiguous name or a system
# line, use an unknown source so nobody inherits another player's exemptions.
func _chat_source(who: String) -> int:
	var sender := 0
	if not who.is_empty():
		for id in members:
			if members[id].get("name") == who:
				if sender != 0:
					return 0
				sender = id
	return _steam_account(sender)


func filtered_message(text: String, source: int = 0) -> String:
	var safe := _text_filter.apply(clean_text(text, CHAT_CAP), Steam.TEXT_FILTERING_CONTEXT_CHAT, source)
	return clean_text(safe, CHAT_CAP)


func _filtered_name(text: String, source: int, cap: int) -> String:
	var safe := _text_filter.apply(clean_text(text, cap), Steam.TEXT_FILTERING_CONTEXT_NAME, source)
	safe = clean_text(safe, cap)
	return safe if not safe.is_empty() else "Player"


func display_name(text: String, peer: int, cap := 40) -> String:
	return _filtered_name(text, _steam_account(peer), cap)


func member_name(peer: int, fallback := "") -> String:
	if not members.has(peer):
		return fallback
	var raw := str(members[peer].get("name", fallback))
	var cached: Dictionary = _member_names.get(peer, {})
	if cached.get("raw") != raw:
		cached = {"raw":raw, "text":display_name(raw, peer, 32)}
		_member_names[peer] = cached
	return cached.text


## Control letters (newlines, tabs, the bidi overrides) out, edges trimmed, at most `cap`.
static func clean_text(s: String, cap: int) -> String:
	var out := ""
	# Bound work even for a long run of invisible characters.
	for i in mini(s.length(), cap * 4):
		var c := s.unicode_at(i)
		if c < 32 or c == 127 or (c >= 0x80 and c < 0xA0) or c in [0xAD, 0x61C, 0x200B, 0x200E, 0x200F, 0xFEFF] \
				or (c >= 0x2028 and c <= 0x202E) or (c >= 0x2060 and c <= 0x206F):
			out += " " if c == 9 or c == 10 or c == 13 else ""
			continue
		out += s[i]
	return out.strip_edges().left(cap)


static func escape_chat(s: String) -> String:
	return s.replace("[", "[lb]")


## The exact inverse of escape_chat (every "[" it made is followed by "lb]").
static func unescape_chat(s: String) -> String:
	return s.replace("[lb]", "[")


func set_settings(s: Dictionary) -> void:
	if not is_host():
		return
	settings = s
	if online:
		_rpc_settings.rpc(s)
		if steam_ok and steam_lobby != 0:
			Steam.setLobbyData(steam_lobby, "mode", str(s.mode))
	else:
		settings_changed.emit()


@rpc("authority", "call_local", "reliable")
func _rpc_settings(s: Dictionary) -> void:
	if not is_host():
		if not _allow_lobby(1,"settings",24) or not _valid_settings(s):
			record_rejection("invalid_settings")
			return
		s = {"mode":s.mode, "timer":s.timer, "spawn":s.spawn, "stage":s.stage, "base":s.base}
	settings = s
	settings_changed.emit()


## Host: the roster for Game.host_start, one entry per climber across machines.
func build_roster() -> Array:
	var roster: Array = []
	var pid := 0
	var ids := members.keys()
	ids.sort()
	for id in ids:
		for p in members[id].players:
			roster.append({"pid": pid, "name": p.name, "random": bool(p.get("random", false)), "tint": p.tint, "peer": id, "slot": p.slot, "appearance": Wardrobe.clean(p.get("appearance", {}))})
			pid += 1
	return roster


func set_in_match(on: bool) -> void:
	in_match = on
	if is_host() and steam_ok and steam_lobby != 0:
		Steam.setLobbyJoinable(steam_lobby, not on)


## The way out: leave, cut every Steam signal, shut the Steam API down. GodotSteam's
## own teardown on process exit is where Golemheim's quit crashed and this game's
## quit hung (0.1.1); shutting it down ourselves first lets the engine exit clean.
func shutdown() -> void:
	leave()
	if steam_input != null:
		steam_input.shutdown()
	if ClassDB.class_exists(&"Steam"):
		for sig in Steam.get_signal_list():
			for c in Steam.get_signal_connection_list(sig.name):
				Steam.disconnect(sig.name, c.callable)
		if steam_ok:
			Steam.steamShutdown()
	steam_ok = false
	_text_filter.steam_filter = Callable()


func leave() -> void:
	var half_in := not online and multiplayer.multiplayer_peer != null and not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer)
	if _auth != null:
		_auth.close()
		_auth = null
	lobby_visibility = VIS_FRIENDS
	_pending_visibility = VIS_FRIENDS
	if steam_ok and steam_lobby != 0:
		if online and is_host():
			Steam.setLobbyJoinable(steam_lobby, false)
		Steam.leaveLobby(steam_lobby)
		steam_lobby = 0
	if multiplayer.multiplayer_peer != null and not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer):
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	online = false
	_joining_lobby = 0
	_invite_lobby = 0
	_list_wanted = false
	_awaiting_accept = false
	_hosting = false
	in_match = false
	_pending_lobby = false
	members.clear()
	_members_dirty = false
	_sent_members = {}
	_chat_times.clear()
	_clear_moderation()
	# A guest goes back to its own settings (it kept the old host's mode, and hosted
	# with it next).
	if not _own_settings.is_empty():
		var differs: bool = settings != _own_settings
		settings = _own_settings
		_own_settings = {}
		if differs:
			settings_changed.emit()
	session_reset.emit()
	if half_in:
		join_dropped.emit()


## REFUSED OR FAILED BEFORE WE WERE LET IN: a status line, never session_ended (it sent
## main to the title and ended the local match). Only a session we were in ends one.
func _end(reason: String) -> void:
	var was := online
	leave()
	status.emit(reason)
	if was:
		session_ended.emit(reason)
