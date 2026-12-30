extends Node
## The 3D online screens with the pad (windowed): title -> PLAY ONLINE -> JOIN A
## FRIEND -> back -> BROWSE GAMES -> back, then a lobby with stand-in members.
## -- --shots=DIR also saves online.png, friends.png, browse.png, lobby.png there.
var fails := 0
var shots := ""


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots = a.get_slice("=", 1)
	var main = load("res://game/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().process_frame
	await get_tree().process_frame
	if DisplayServer.get_name() == "headless":
		main.get_node("LockEffectPreparation").set_process(false)
	Menu3D.pointer_navigation = false
	await get_tree().create_timer(1.2).timeout
	# PLAY ONLINE is the title's first belt (Play Together is off the title since 11-10)
	await _tap(JOY_BUTTON_A)
	await _wait(1.0)
	_check("A on PLAY ONLINE opens the 3D online screen", main.screen == "online" and main.lucha.menus.online.visible, main.screen)
	_check("the flat online page stays hidden", not main.screens.online.visible)
	await _shot("online")
	await _tap(JOY_BUTTON_DPAD_DOWN)  # JOIN A FRIEND
	await _tap(JOY_BUTTON_A)
	await _wait(1.0)
	_check("JOIN A FRIEND opens the friends screen", main.screen == "friends" and main.lucha.menus.friends.visible, main.screen)
	_check("the friends screen always has REFRESH and BACK", main.lucha.menus.friends.items.size() >= 2)
	await _shot("friends")
	await _tap(JOY_BUTTON_B)
	await _wait(1.0)
	_check("B on friends goes back to online", main.screen == "online", main.screen)
	var online: Menu3D = main.lucha.menus.online
	online.focus = 2  # BROWSE GAMES
	await _tap(JOY_BUTTON_A)
	await _wait(1.0)
	_check("BROWSE GAMES opens the browse screen", main.screen == "browse", main.screen)
	await _shot("browse")
	await _tap(JOY_BUTTON_B)
	await _wait(1.0)
	_check("B on browse goes back to online", main.screen == "online", main.screen)
	_check("online provides a host visibility picker", online.items.map(func(i): return i.label) == ["HOST", "JOIN A FRIEND", "BROWSE GAMES", "BACK"])
	_check("Friends is selected on startup", online.items[0].kind == "choice_button" and online.items[0].index == 0)
	online.focus = 0
	await _tap(JOY_BUTTON_DPAD_RIGHT)
	_check("right selects Invite Only", online.items[0].index == 1 and online.focus == 0)
	await _tap(JOY_BUTTON_DPAD_RIGHT)
	_check("right selects Public", online.items[0].index == 2 and online.focus == 0)
	var previous_settings: Dictionary = Net.settings.duplicate(true)
	main.preview_base("cactus")
	var base: Node3D = main.game.stage.base_root
	Net.settings.base = "random"
	for timer in Modes.TIMERS:
		Net.settings.timer = timer
		Net.settings_changed.emit()
	_check("clock changes never reroll the random base preview", main.game.stage.base_root == base and main.game.stage.base_id == "cactus")
	main.preview_base("random")
	_check("selecting Random defers selection to match start", main.game.stage.base_root == base)
	Net.settings = previous_settings
	# Friends as kit rows: two stops each (the row, then JOIN).
	main.lucha.online.test_friends = [{"id": 0, "name": "Matilda", "lobby": 77}, {"id": 0, "name": "Yorick", "lobby": 0}]
	main.show_screen("friends")
	await _wait(0.8)
	var fr: Menu3D = main.lucha.menus.friends
	_check("friends come in as kit rows", fr.items.size() >= 4 and fr.items[0].kind == "row", fr.items.size())
	fr.focus = 0
	await _tap(JOY_BUTTON_DPAD_RIGHT)
	_check("right on a friend row lands on its JOIN plate", fr.items[0].stop == 1 and _ring_on(fr, 0, 1))
	await _shot("friends_rows")
	main.lucha.online.test_friends = null
	await _tap(JOY_BUTTON_B)
	await _wait(1.0)
	# Games as kit rows: isolate the fixture from outstanding Steam search replies.
	Net.lobby_list.disconnect(main.lucha.online._on_lobby_list)
	main.show_screen("browse")
	main.lucha.online._on_lobby_list([
		{"id": 5, "name": "Parker's ring", "count_text": "3/12", "mode_line": "Tower", "joinable": true, "reason": "", "short": ""},
		{"id": 6, "name": "Big Barrel Bash", "count_text": "12/12", "mode_line": "Classic", "joinable": false, "reason": "That game is full.", "short": "Full"},
	])
	await _wait(0.8)
	var br: Menu3D = main.lucha.menus.browse
	_check("games come in as kit rows", br.items.size() >= 4 and br.items[0].kind == "row", br.items.size())
	await _shot("browse_rows")
	Net.lobby_list.connect(main.lucha.online._on_lobby_list)
	await _tap(JOY_BUTTON_B)
	await _wait(1.0)
	# A lobby with stand-in members (offline we're the host).
	Net.members = {
		1: {"name": "Parker", "players": [{"name": "Parker the Barrel-Hugger", "tint": NameGen.tint(0), "slot": 0}], "ready": true},
		2: {"name": "Pal", "players": [{"name": "Matilda the Goose-Toppler", "tint": NameGen.tint(1), "slot": 0}, {"name": "Yorick the Anvil-Wrangler", "tint": NameGen.tint(2), "slot": 1}], "ready": false},
	}
	Net.members[1].mute_tag = Net._alias_for(1)
	Net.members[2].mute_tag = Net._alias_for(2)
	Net.online = true
	main._on_session_started()
	Net.chat_line.emit("Pal", "Hello!")
	Net.chat_line.emit("Parker", "Ready!")
	Net.chat_line.emit("", "Pal joined")
	await _wait(1.2)
	_check("the waiting ring shows both guest seats and no old cards", main.screen == "lobby" and not main.lucha.online._board.visible and main.game.live.size() == 2, main.game.live.size())
	var lobby: Menu3D = main.lucha.menus.lobby
	_check("the host's lobby leads with FIGHT!", lobby.items.size() > 0 and str(lobby.items[0].label) == "FIGHT!")
	_check("multiplayer menu has no Say button", not lobby.items.any(func(item): return str(item.get("label", "")) == "SAY"))
	await _shot("lobby")
	for pid in range(3, 12):
		Net.members[pid] = {"name": "Player %d" % (pid + 1), "players": [{"name": "Player %d" % (pid + 1), "tint": NameGen.tint(pid), "slot": 0}], "ready": true}
	main.lucha.online._fill_lobby()
	main.game.sync_waiting_room()
	await _wait(1.0)
	_check("a twelve-seat lobby still hides cards and shows all eleven guests", not main.lucha.online._board.visible and main.game.live.size() == 11, main.game.live.size())
	await _shot("lobby12")
	# The real host/guest tests cover transport. Check the host pad here
	# before switching to a live guest session.
	# (Parker 11-12: the LEAVE belt is not on the lobby's screen until back is pressed)
	_check("the lobby shows no LEAVE belt while you flop about the ring", not main.lucha.online.leave_shown and not lobby.items.any(func(it): return str(it.get("label", "")) == "LEAVE"))
	await _tap(JOY_BUTTON_B)
	await _wait(1.0)
	_check("raw B in the lobby brings up the LEAVE belt, the cursor on it, and throws nobody out", main.screen == "lobby" and main.lucha.online.leave_shown and str(lobby.items[lobby.items.size() - 1].get("label", "")) == "LEAVE" and lobby.focus == lobby.items.size() - 1, main.screen)
	await _tap(JOY_BUTTON_A)
	await _wait(0.4)
	_check("LEAVE leaves the lobby and returns to its opener", main.screen == "online" and not Net.online, main.screen)
	_check("privacy returns to Friends after a lobby",online.items[0].index==0)
	await _guest_test(main)
	print("ONLINE3D RESULT fails=", fails)
	if DisplayServer.get_name() != "headless" and not fails:
		main.quit_game()
	else:
		preload("res://ui3d/lock_effect_preparation.gd").drain()
		get_tree().quit(fails)


func _guest_test(main: Node) -> void:
	var room := SubViewport.new()
	room.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(room)
	var api := SceneMultiplayer.new()
	get_tree().set_multiplayer(api, room.get_path())
	var host := preload("res://net/net.gd").new()
	host.name = "Net"
	room.add_child(host)
	var server := ENetMultiplayerPeer.new()
	var port := 26000 + randi()%3000
	server.set_bind_ip("127.0.0.1")
	_check("guest test host",server.create_server(port,2)==OK)
	api.multiplayer_peer = server
	host._start_session_as_host()
	var guest := ENetMultiplayerPeer.new()
	_check("join guest test",guest.create_client("127.0.0.1",port)==OK)
	multiplayer.multiplayer_peer = guest
	for i in 360:
		await get_tree().process_frame
		if Net.online: break
	if not Net.online:
		_check("guest admitted",false)
		host.leave()
		Net.leave()
		return
	var lobby: Menu3D = main.lucha.menus.lobby
	var online: LuchaOnline = main.lucha.online
	await _wait(1.0)
	_check("guest controls the waiting climber",main.screen=="lobby" and not main.pad_nav.active and not Players.lobby_controls_blocked)
	await _tap(JOY_BUTTON_B)
	_check("guest B remains a limb control while playing",not online.leave_shown)
	await _tap(JOY_BUTTON_BACK)  # Select is the default pause binding.
	await _wait(1.0)
	_check("guest pause enables navigation only",online.leave_shown and main.pad_nav.active and Players.lobby_controls_blocked)
	_check("guest can leave or mute, never kick",lobby.items[-1].label=="LEAVE" and lobby.items[-2].label=="MUTE PLAYER" and not lobby.items.any(func(row):return row.get("label")=="KICK PLAYER"))
	if online.leave_shown:
		await _tap(JOY_BUTTON_DPAD_UP)
		_check("guest d-pad reaches mute",lobby.items[lobby.focus].label=="MUTE PLAYER")
		var changed: Dictionary = host.settings.duplicate()
		changed.timer = Modes.TIMERS[0]
		host.set_settings(changed)
		await _wait(0.4)
		_check("changing host settings keeps guest focus",lobby.items[lobby.focus].label=="MUTE PLAYER")
		await _shot("guest-actions")
		await _tap(JOY_BUTTON_A)
		await _wait(1.0)
		_check("guest can see the host in the mute list",online._mute_list and lobby.items[0].get("action")=="MUTE")
		await _tap(JOY_BUTTON_A)
		await _wait(0.35)
		_check("guest locally mutes host",Net.is_muted(1) and host.members.size()==2)
		await _shot("guest-muted")
		await _tap(JOY_BUTTON_B)
		await _wait(0.7)
		await _tap(JOY_BUTTON_B)
		await _wait(0.35)
		_check("back restores guest limb controls",not online.leave_shown and not Players.lobby_controls_blocked and not main.pad_nav.active)
		main.show_screen("pause")
		_check("guest pause menu only has local moderation",main.lucha.menus.pause.items.any(func(it):return it.get("label")=="MUTE PLAYER") and not main.lucha.menus.pause.items.any(func(it):return it.get("label")=="KICK PLAYER"))
	main._leave_lobby()
	host.leave()
	await get_tree().process_frame


func _ring_on(m: Menu3D, i: int, stop: int) -> bool:
	var rings: Array = (m.items[i].belt as Node3D).get_meta("focus_nodes", [])
	if rings.size() <= stop:
		return false
	for k in rings.size():
		if (rings[k] as Node3D).visible != (k == stop):
			return false
	return true


func _check(label: String, ok: bool, extra = "") -> void:
	print(("PASS  " if ok else "FAIL  ") + label + ("" if str(extra) == "" else "  [%s]" % str(extra)))
	if not ok:
		fails += 1


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _shot(name: String) -> void:
	if shots == "":
		return
	await _wait(0.8)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(shots.path_join(name + ".png"))


func _tap(btn: int) -> void:
	var e := InputEventJoypadButton.new(); e.device = 0; e.button_index = btn; e.pressed = true
	Input.parse_input_event(e)
	for i in 3: await get_tree().process_frame
	var u := InputEventJoypadButton.new(); u.device = 0; u.button_index = btn; u.pressed = false
	Input.parse_input_event(u)
	for i in 3: await get_tree().process_frame
