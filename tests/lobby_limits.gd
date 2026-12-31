extends "res://tests/moderation_network.gd"
## Exercise capacity and admission through the same ENet APIs used by the lobby.
## All identities are fixtures. No Steam connection or save needed.
func _ready() -> void:
	Game.grow_spawns = false
	var host := _add(1,"Host")
	var seen := {}
	for i in range(1,Net.MAX_MACHINES):
		var guest := _add(100+i,"Seat "+str(i))
		if not await _until(func(): return host.members.size()==i+1):
			check(false, "admission on seat "+str(i))
			_end()
			return
		seen[guest.me()] = 100+i
	host._flush_members(true)
	check(await _until(func():return sessions.all(func(s):return s.online and s.members.size()==Net.MAX_MACHINES)), "all 20 member lists agree")
	check(host._accounts == seen, "each account associated with one transport")
	var tags := {}
	for m in host.members.values(): tags[m.mute_tag] = true
	check(tags.size()==20, "all mute identities distinct despite duplicate names")
	var players := host.build_roster()
	check(Game.Wire.roster(players,false).size()==20, "valid twenty-climber roster")
	# The waiting room's own list, as the host sends it, gets through a guest's check.
	var sender := Game.new()
	var waiting := []
	for row in host.build_roster():
		if int(row.peer) != 1:
			row.pid = sender._waiting_id(int(row.peer), int(row.slot))
			waiting.append(row)
	check(waiting.size()==19 and Game.Wire.roster(waiting,true).size()==19, "guests take the host's waiting room")
	waiting[0].pid = 3
	check(Game.Wire.roster(waiting,true).is_empty(), "a match's climber id is no waiting climber's")
	sender.free()
	check(not host.can_fit_players(0,1) and not host.can_fit_players(sessions[1].me(),2), "full lobby rejects over-capacity seats")
	var extra := _add(500,"Excess")
	check(await _until(func():return extra.notices.has("That lobby is full")) and not extra.online and host._climber_count()==20,"extra guest refused while current seats retained")
	var current := sessions.slice(0,20)
	for session in current: session.messages.clear()
	for session in current: session.send_chat("GG")
	check(await _until(func():return current.all(func(s):return s.messages.size()==20),5000),"all 20 simultaneous messages arrive once per listener")
	var bad := host.members.duplicate(true)
	bad[1].players[0].tint.r = NAN
	check(host._clean_members(bad).is_empty(),"reject nonfinite appearance")
	bad = host.members.duplicate(true)
	bad[1].mute_tag = bad[sessions[1].me()].mute_tag
	check(host._clean_members(bad).is_empty(),"reject duplicate mute identity")
	bad = host.members.duplicate(true)
	bad[1].state_sync = []
	check(host._clean_members(bad).is_empty(),"reject malformed capability")
	check(host._clean_players([{"slot":0},{"slot":0}]).is_empty(),"reject duplicate local slots")
	check(host._valid_settings(Modes.default_settings()) and not host._valid_settings({"timer":NAN}),"validate online settings")
	var variant_settings := Modes.default_settings()
	variant_settings.timer = 30
	check(not host._valid_settings(variant_settings),"reject unsupported timer")
	var start := Time.get_ticks_msec()
	var g := games[0]
	# Classic sends the full 20-person roster, two climbers and 18 spectators.
	host.set_in_match(true)
	check(g.host_start(Modes.default_settings(),players),"start full lobby")
	var admitted := await _until(func():return games.slice(0,20).all(func(game):return game.phase=="round" and game.roster.size()==20 and game.live.size()==2),14000)
	print("Full lobby round reached in ",Time.get_ticks_msec()-start," ms")
	check(admitted and g.effect_load_pending.is_empty(),"all nineteen clients load into round with identical participant counts")
	if admitted:
		check(await _until(func():return games.slice(0,20).all(func(game):return game._clock_serial>=2)),"every spectator continues to receive clocks")
		print("sync=",g._sync_enabled," serials=",games.slice(0,20).map(func(x):return x._clock_serial)," clocks=", games.slice(0,20).map(func(x):return x.clock)," rejected=",Net.rejections)
		var last := sessions[19].me()
		var departures := []
		host.multiplayer.peer_disconnected.connect(func(id): departures.append(id))
		# Force the host to end the connection itself during live broadcasts.
		sessions[19].ignore_removal = true
		check(host.kick_peer(last,host.members[last]),"remove spectator at capacity")
		check(await _until(func():return not sessions[19].online and host.members.size()==19 and not host._accounts.has(last)), "full lobby removes just one player")
		check(g.phase=="round" and g.live.size()==2,"removal leaves both current players active")
		var serial: int = g._clock_serial
		check(await _until(func():return games.slice(0,19).all(func(x):return x._clock_serial>serial and last not in x.multiplayer.get_peers()),5000),"all remaining machines receive new clocks after forced removal")
		check(departures == [last] and not host._removing.has(last),"one disconnect event and no pending removal")
	else:
		print("Phases ",games.map(func(game):return game.phase)," drops=",Net.rejections)
	_end()
