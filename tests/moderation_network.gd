extends Node
## Live loopback peers, real Net RPCs. Only the Steam account lookup and
## viewer preference callback are stand-ins. Run with -- --no-steam.
class TestSession extends "res://net/net.gd":
	var accounts := {}
	var next_account := 0
	var handle := "Same Name"
	var seat_name := "Guest"
	var seats := 1
	var current_chat := true
	var ignore_removal := false
	func _end(reason: String) -> void:
		if ignore_removal and reason == KICK_REASON:
			notices.append("intentional test delay")
			return
		super._end(reason)
	var messages := []
	var notices := []
	var endings := []
	func _steam_account(id: int) -> int:
		if id == me():
			return 1 if is_host() else 0
		if id > 1 and next_account and not accounts.has(id):
			accounts[id] = next_account
		return accounts.get(id, 0)
	func my_name() -> String:
		return handle
	func _local_players() -> Array:
		var players := []
		for slot in seats:
			players.append({"state_sync":1, "chat_source":int(current_chat), "name":seat_name, "slot":slot, "tint":Color.WHITE})
		return players

var sessions: Array[TestSession] = []
var games: Array[Game] = []
var port := 30000 + randi() % 10000
var failures := 0
var checks := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _until(condition: Callable, limit := 3500) -> bool:
	var end := Time.get_ticks_msec() + limit
	while not condition.call() and Time.get_ticks_msec() < end:
		await get_tree().process_frame
	return condition.call()


func _add(account: int, nickname: String, seats := 1) -> TestSession:
	var index := sessions.size()
	var viewport := SubViewport.new()
	viewport.name = "Machine%d" % index
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(viewport)
	var api := SceneMultiplayer.new()
	get_tree().set_multiplayer(api, viewport.get_path())
	var net := TestSession.new()
	net.name = "Net"
	net.seat_name = nickname
	net.seats = seats
	net.current_chat = index != 1  # one older client in the same room
	if index == 0:
		net.handle = "Host"
	viewport.add_child(net)
	sessions.append(net)
	var game := Game.new()
	game.name = "Game"
	game.dress = false
	game.world = Node3D.new()
	viewport.add_child(game.world)
	viewport.add_child(game)
	games.append(game)
	net.chat_line.connect(func(who, line): net.messages.append([who, line]))
	net.status.connect(func(line): net.notices.append(line))
	net.session_ended.connect(func(reason): net.endings.append(reason); game.end_match())
	var peer := ENetMultiplayerPeer.new()
	if index == 0:
		peer.set_bind_ip("127.0.0.1")
		check(peer.create_server(port, Net.MAX_MACHINES + 1) == OK, "loopback host")
		api.multiplayer_peer = peer
		net._start_session_as_host()
	else:
		sessions[0].next_account = account
		check(peer.create_client("127.0.0.1", port) == OK, "loopback guest connects")
		api.multiplayer_peer = peer
	return net


func _filter_tests() -> void:
	var out := []
	var capture := func(who, line): out.append([who,line])
	Net.chat_line.connect(capture)
	Net._rpc_chat_line("[b]SHIT", "hi [color=red] f.u.c.k! \u202eS\u200bH1T")
	check(out == [["[lb]b]****", "hi [lb]color=red] ****! ****"]], "fallback filters obfuscation, preserves BBCode escaping")
	Net._rpc_chat_line("Sender", "\t \n\u202e\u0001")
	check(out.size() == 1, "no control-only messages")
	var clean := "Classic pass, Scunthorpe, Dickinson! Piñata 日本語 🎮"
	Net._rpc_chat_line("Sender", clean)
	check(out[-1][1] == clean, "legitimate words and international text")
	Net._rpc_chat_line("A".repeat(99), "X".repeat(400))
	check(out[-1][0].length() == 32 and out[-1][1].length() == Net.CHAT_CAP, "sender and relayed text capped")
	for preset in Net.CHAT_PRESETS:
		Net._rpc_chat_line("Player", preset)
		check(out[-1][1] == preset, "preset " + preset)
	var calls := []
	Net._text_filter.steam_filter = func(context, source, msg):
		calls.append([context, source, msg])
		return "" if msg == "hide" else msg.replace("secret", "[blocked]\n")
	Net._rpc_chat_line("secret", "secret")
	check(out[-1] == ["[lb]blocked]", "[lb]blocked]"] and calls[0][0] == Steam.TEXT_FILTERING_CONTEXT_CHAT and calls[1][0] == Steam.TEXT_FILTERING_CONTEXT_NAME, "Steam contexts and escaping after filtering")
	var before := out.size()
	Net._rpc_chat_line("Visible", "hide")
	check(out.size() == before and Net.display_name("hide", 1) == "Player", "empty filter result never exposes original")
	Net._text_filter.steam_filter = Callable()
	Net.chat_line.disconnect(capture)


func _ready() -> void:
	Game.grow_spawns = false
	_filter_tests()
	var host := _add(1, "Host")
	var a := _add(101, "Robin", 2)
	check(await _until(func(): return a.online and host.members.size() == 2), "first guest admitted with two seats")
	var b := _add(202, "Blue")
	check(await _until(func(): return b.online and a.members.size() == 3), "second guest admitted")
	if not a.online or not b.online:
		_end()
		return
	var aid := a.me()
	var bid := b.me()
	check(host.members[aid].name == host.members[bid].name and host._climber_count() == 4, "same name, distinct accounts and seats")
	check(not host.kick_peer(1, host.members[1]) and not host.kick_peer(-1, {}) and not host.kick_peer(0, {}), "online host cannot kick self, broadcast or invalid peers")
	check(not a.kick_peer(bid, a.members[bid]) and not a.kick_peer(1, a.members[1]), "no guest kick authority")
	check(not host.kick_peer(aid, host.members[aid].duplicate(true)), "stale confirmation cannot affect reused ID")
	b.accounts[aid] = 101
	check(not host._chat_sources.has(aid) and host._chat_sources.has(bid), "legacy and current chat formats negotiated")
	var viewer_calls := []
	b._text_filter.steam_filter = func(ctx, source, msg):
		viewer_calls.append([ctx, source])
		return msg.replace("apple", "*****")
	for s in sessions:
		s.messages.clear()
	a.send_chat("apple [i] shit")
	a.send_chat("ignored")
	check(await _until(func(): return b.messages.size() > 0), "guest chat arrives")
	await get_tree().create_timer(0.1).timeout
	check(host.messages == [["Same Name", "apple [lb]i] ****"]] and a.messages == host.messages, "host and sender filter independently with rate cap")
	check(b.messages == [["Same Name", "***** [lb]i] shit"]], "recipient dictionary independent from host")
	check(viewer_calls.size() >= 2 and viewer_calls[0][1] == 101 and viewer_calls[1][1] == 101, "duplicate names resolved by transport for chat and sender")
	check(b._chat_source("Same Name") == 0, "ambiguous legacy name cannot borrow a friend's exemption")
	b._text_filter.steam_filter = Callable()
	a.set_ready(true)
	check(await _until(func(): return host.members[aid].ready), "ready before kick")
	check(host.kick_peer(aid, host.members[aid]), "host kicks only the selected guest")
	check(not host.members.has(aid) and not host._chat_sources.has(aid) and not host.can_kick(aid), "membership and message privileges end synchronously")
	check(await _until(func(): return not a.online and not host.members.has(aid) and not b.members.has(aid)), "real transport disconnect updates both remaining peers")
	check(a.endings == [host.KICK_REASON], "one clear removal reason on the departing guest")
	check(host.members.has(bid) and b.online and host._climber_count() == 2 and not host._chat_times.has(aid), "same-name guest stays, both removed seats and chat pacing cleared")
	check(host._removed_accounts.has(101) and not host._removed_accounts.has(202), "session exclusion uses transport identity")
	check(await _until(func(): return not host._accounts.has(aid) and not host._removing.has(aid)), "transient peer mapping released")
	var retry := _add(101, "Different")
	retry.handle = "Changed Name"
	check(await _until(func(): return host.KICK_REASON in retry.notices or not retry.endings.is_empty()), "new connection from excluded account refused with reason")
	check(not retry.online and retry.endings.is_empty() and host.members.size() == 2 and b.online, "no member created or second session ended on retry")
	var slow := _add(404, "Slow")
	check(await _until(func(): return slow.online), "slow guest admitted for disconnect test")
	if slow.online:
		slow.ignore_removal = true
		var slow_id := slow.me()
		check(host.kick_peer(slow_id, host.members[slow_id]), "host removes unresponsive guest")
		check(await _until(func(): return not slow.online and slow_id not in host.multiplayer.get_peers()), "host enforces disconnect without guest cooperation")
		check("intentional test delay" in slow.notices and not host._removing.has(slow_id), "guest ignored notice and transport still cleaned up")
		check(host.members.size() == 2 and b.online, "unresponsive guest did not disturb remaining player")
	var c := _add(303, "Yellow")
	check(await _until(func(): return c.online and host.members.size() == 3), "new account with same name still accepted")
	if c.online:
		await _match_tests(host, b, c)
	host.leave()
	check(host._removed_accounts.is_empty() and host._accounts.is_empty(), "end of session clears exclusions")
	check(host._chat_sources.is_empty() and host._removing.is_empty(), "session clears pending removals and capabilities")
	check(not host.kick_peer(2, {}), "offline has no moderation")
	_end()


func _match_tests(host: TestSession, b: TestSession, c: TestSession) -> void:
	var g := games[0]
	var bid := b.me()
	var cid := c.me()
	host.set_in_match(true)
	var players := [{"pid":0,"name":"Host","peer":1,"slot":0,"tint":Color.RED},
		{"pid":1,"name":"Blue","peer":bid,"slot":0,"tint":Color.BLUE},
		{"pid":2,"name":"Yellow","peer":cid,"slot":0,"tint":Color.YELLOW}]
	g.bot_drivers[0] = Game.Drivers.ScriptDriver.new()
	games[2].bot_drivers[1] = Game.Drivers.ScriptDriver.new()
	g.host_start({"mode":"scramble", "timer":60.0, "stage":"plaza", "base":"barrel"}, players)
	check(g.phase == "loading" and g.effect_load_pending.has(cid), "loading waits for guest")
	check(host.kick_peer(cid, host.members[cid]), "kick during loading")
	check(await _until(func(): return not g.effect_load_pending.has(cid) and not g.alive.get(2, true) and g.phase == "round", 9500), "disconnect releases loading barrier and skips removed player")
	if not g.live.has(1) or not is_instance_valid(g.chair):
		check(false, "chair and remaining guest live")
		return
	var actor_id: int = g.live[1]
	var actor: Climber = g.climbers[actor_id]
	g.set_physics_process(false)
	var local: Climber = g.climbers[g.live[0]]
	local.attach(0, actor.bodies.arm_l_lo)
	check(local.limbs[0].grab_climber == actor, "local player attached to guest before removal")
	g.chair.pick_up(actor, 0)
	g.remote_chair_limbs[actor_id] = 0
	check(g.chair.holder == actor_id, "guest carries chair before kick")
	check(host.kick_peer(bid, host.members[bid]), "kick mid-match")
	check(await _until(func(): return not host.members.has(bid) and g.phase == "over"), "two-player round settles after a kick")
	check((not is_instance_valid(g.chair) or g.chair.holder == -1) and not g.remote_chair_limbs.has(actor_id), "chair released even without another physics tick")
	check(local.limbs[0].grab_climber == null and g._remote_grabs.is_empty(), "live grips release on disconnect")
	check(not g.alive.get(1, true) and not g._pending_freeze.has(actor_id), "no active or pending player remains")
	g.set_physics_process(true)


func _end() -> void:
	for g in games:
		g.end_match()
	for s in sessions:
		s.leave()
	print("MODERATION checks=", checks, " failures=", failures)
	get_tree().quit(1 if failures else 0)
