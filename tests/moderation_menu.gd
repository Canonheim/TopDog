extends Node
## The real front end, loopback clients and the same lobby/paused input paths
## as a match. Run with -- --no-steam (a running Steam brings its own word filter and profile).
## Optional --shots=DIR captures the rendered menu states.
class Guest extends "res://net/net.gd":
	var handle := ""
	var actor := ""
	var seats := 1
	func my_name() -> String:
		return handle
	func _local_players() -> Array:
		var list := []
		for seat in seats:
			list.append({"name": actor, "state_sync": 1, "slot": seat, "random":false, "tint":Color.LIME_GREEN})
		return list

var main: Node
var host := ENetMultiplayerPeer.new()
var port := 34000 + randi() % 8000
var clients := {}
var failures := 0
var shots := ""


func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
	print("PASS " if ok else "FAIL ", label)


func _settle(m: Menu3D) -> void:
	for tick in 240:
		await get_tree().process_frame
		if not m._dropping():
			break
	await get_tree().physics_frame
	await get_tree().process_frame


func _guest(handle: String, actor: String, seats := 1) -> void:
	var room := SubViewport.new()
	room.own_world_3d = true
	room.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(room)
	var api := SceneMultiplayer.new()
	get_tree().set_multiplayer(api, room.get_path())
	var guest := Guest.new()
	guest.name = "Net"
	guest.handle = handle
	guest.actor = actor
	guest.seats = seats
	room.add_child(guest)
	var parent := Node.new()
	parent.name = "Main"
	room.add_child(parent)
	var game := Game.new()
	game.name = "Game"
	game.world = Node3D.new()
	parent.add_child(game.world)
	game.dress = false
	parent.add_child(game)
	guest.session_ended.connect(func(_reason): game.end_match())
	var client := ENetMultiplayerPeer.new()
	if client.create_client("127.0.0.1", port) != OK:
		check(false, "client connection")
		return
	api.multiplayer_peer = client
	for tick in 360:
		await get_tree().process_frame
		if guest.online and Net.members.has(guest.me()):
			break
	check(guest.online and not guest.can_kick(1), "joined guest has no host privileges")
	if guest.online:
		clients[guest.me()] = guest


func _press(m: Menu3D, label: String) -> void:
	await _settle(m)
	var i := m.items.find_custom(func(it): return it.get("label") == label)
	if i < 0:
		check(false, "missing button " + label)
		return
	m.focus = i
	var event := InputEventAction.new()
	event.action = "ui_accept"
	event.pressed = true
	m._unhandled_input(event)
	await get_tree().process_frame


func _shot(m: Menu3D, filename: String) -> void:
	if shots == "" or DisplayServer.get_name() == "headless":
		return
	await _settle(m)
	await get_tree().create_timer(0.24).timeout
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	check(image.save_png(shots.path_join(filename + ".png")) == OK, "rendered " + filename)


func _has(m: Menu3D, label: String) -> bool:
	return m.items.any(func(it): return it.get("label") == label)


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.get_slice("=", 1)
	main = load("res://game/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().process_frame
	await get_tree().process_frame
	# The dummy headless renderer cannot build the unrelated background
	# lock-effect previews. The Vulkan run exercises those normally.
	if DisplayServer.get_name() == "headless":
		main.get_node("LockEffectPreparation").set_process(false)
	Menu3D.pointer_navigation = false
	var lobby: Menu3D = main.lucha.menus.lobby
	var pause: Menu3D = main.lucha.menus.pause
	var online: LuchaOnline = main.lucha.online
	main.show_screen("title")
	check(main.lucha.xp_display.next_text.text.begins_with("NEXT REWARD:"),"title names the next reward while no offline XP waits")
	if main.lucha.xp_display.kit != null:
		var belt=main.lucha.xp_display
		var v=preload("res://core/progress_vault.gd")
		var previous=v.live
		var sample=v.new()
		sample.data={"xp":{"offline":{"total":8300,"pending":3600}}}
		sample.healthy=true
		v.live=sample
		belt.refresh()
		check(belt.next_text.text.contains("+3,600 OFFLINE XP"),"offline XP waiting to sync is told first")
		await _shot(main.lucha.menus.title,"xp-pending")
		sample.data.xp.offline.pending=0
		sample.connected=true
		belt.refresh()
		await _shot(main.lucha.menus.title,"xp-synced")
		v.live=previous
		belt.refresh()
	main.show_screen("online")
	var host_picker: Menu3D = main.lucha.menus.online
	await _settle(host_picker)
	var picker: Dictionary = host_picker.items[0]
	check(picker.kind == "choice_button" and picker.options[picker.index] == "FRIENDS", "host defaults to Friends")
	await _shot(host_picker, "host-privacy")
	Net.host_steam(Net.VIS_FRIENDS)
	check(main._net_notice.visible and main._net_notice.text.contains("Steam isn't running") and not online._status_node.visible, "host failure visible without a lobby poster")
	check(Net._version_label("0.3.172")=="0.3.172" and Net._version_label("[message]")=="", "version messages show numeric labels only")
	await _shot(host_picker,"host-notice")
	host_picker.focus = 0
	host_picker._cycle(1)
	check(picker.options[picker.index] == "INVITE ONLY" and Net.VISIBILITIES[picker.index] == "invite","invite only privacy")
	host_picker._cycle(1)
	check(picker.options[picker.index] == "PUBLIC" and Net.VISIBILITIES[picker.index] == "public","public privacy")
	host_picker._cycle(1)
	check(not _has(host_picker,"IMPORT XP"),"automatic import needs no menu")
	main.show_screen("pause")
	check(not _has(pause, "MUTE PLAYER"), "offline pause has no mute")
	check(not _has(pause, "KICK PLAYER"), "offline pause has no moderation")
	host.set_bind_ip("127.0.0.1")
	check(host.create_server(port, 10) == OK, "host bound to loopback")
	Net.multiplayer.multiplayer_peer = host
	var dev_key := InputEventKey.new()
	dev_key.pressed = true
	dev_key.physical_keycode = KEY_F4
	main._input(dev_key)
	Feel.set_k("puppet_delay",0.3)
	check(Net.tools_allowed() and main.dev_mode and is_equal_approx(Feel.get_k("puppet_delay"),0.3),"private test controls work before hosting")
	main.lucha.xp_display.handle_dev_key(dev_key)
	check(main.lucha.xp_display.dev_xp_enabled,"internal XP preview enabled before joining")
	Net.lobby_visibility = Net.VIS_PUBLIC
	Net._start_session_as_host()
	main._input(dev_key)
	Feel.set_k("puppet_delay",0.3)
	Feel.load_from({"puppet_delay":0.3})
	check(not main.lucha.xp_display.dev_xp_enabled and not main.lucha.xp_display._dev_hint.visible,"session discards previous XP preview")
	check(not Net.tools_allowed() and not main.dev_mode and not main._dev_label.visible,"public session closes and disables developer controls")
	check(is_equal_approx(Feel.get_k("puppet_delay"),Feel.SPEC.puppet_delay[0]),"public host clears and blocks tuning overrides")
	check(main.screen == "lobby" and not _has(lobby, "KICK PLAYER"), "solo host cannot kick self")
	await _guest("Sky", "Rosita the Bold", 2)
	await _guest("Sky", "Teo the Brave")
	await _guest("Armando", "Mango the Mighty")
	await _guest("S.H.I.T", "SH1T the Strong")
	await _guest("Sparrow", "Sunny the Bright")
	if clients.size() != 5:
		_done()
		return
	await _settle(lobby)
	check(_has(lobby, "KICK PLAYER") and main.game.climbers.size() == 6, "host has single kick button and ring has all six guest seats")
	var filtered: int = clients.keys()[3]
	check(Net.member_name(filtered) == "****" and main.game.player_name(main.game._waiting_id(filtered, 0)) == "**** the Strong", "host sees filtered account and climber names")
	await _shot(lobby, "host-lobby")
	main._back()
	await _settle(lobby)
	check(_has(lobby,"MUTE PLAYER") and _has(lobby,"LEAVE") and lobby.items[lobby.focus].label == "LEAVE", "back menu keeps leave accessible")
	await _shot(lobby, "lobby-actions")
	await _press(lobby,"CHAT")
	check(online.chat.visible and not online.chat.send("too early"),"no send while chat belts are dropping")
	await _settle(lobby)
	check(online.chat.send("Hello!") and not online.chat.send("Too soon"), "chat preset and local cooldown")
	var twin1: int = clients.keys()[0]
	var twin2: int = clients.keys()[1]
	Net.toggle_mute(twin1,Net.members[twin1])
	clients[twin1].send_chat("Hidden line")
	clients[twin2].send_chat("Nice shit! [wave]")
	await get_tree().create_timer(0.65).timeout
	var message := online.chat.log_view.text
	check(message.contains("Nice ****! [wave]") and not message.contains("Hidden line") and not online.chat.log_view.bbcode_enabled,"same-name chat respects local mute, word filter and literal markup")
	Net.toggle_mute(twin1,Net.members[twin1])
	await _press(lobby,"TYPE MESSAGE")
	check(online.chat.entry.has_focus() and online.chat.entry.editable,"typing has focus")
	online.chat.entry.text = "Ready to climb!"
	online.chat.entry.text_submitted.emit(online.chat.entry.text)
	check(online.chat.entry.text.is_empty() and online.chat.log_view.text.contains("Ready to climb!"),"typed submission uses filtered relay")
	await _shot(lobby,"lobby-chat")
	main._back()
	await _settle(lobby)
	check(not online.chat.visible and lobby.items[lobby.focus].label=="CHAT","Back closes chat and keeps lobby open")
	await _press(lobby, "MUTE PLAYER")
	await _settle(lobby)
	var ordered := clients.keys()
	ordered.sort()
	var chosen: int = ordered[0]
	check(lobby.items[0].action == "MUTE" and online._mute_list, "local mute opens the same numbered guest list")
	await _press(lobby, lobby.items[0].label)
	check(Net.is_muted(chosen) and lobby.items[0].action == "UNMUTE" and lobby.focus == 0, "mute updates in place")
	await _shot(lobby, "mute-list")
	await _press(lobby, lobby.items[0].label)
	check(not Net.is_muted(chosen) and Net.members.has(chosen), "unmute never disconnects a guest")
	await _press(lobby, "BACK")
	await _settle(lobby)
	check(lobby.items[lobby.focus].label == "MUTE PLAYER", "back restores mute focus")
	if online.leave_shown:
		online._leave_toggled_at = 0
		online.toggle_leave()
	await _press(lobby, "KICK PLAYER")
	check(lobby._dropping() and lobby._pick(Vector2.ZERO) == -1, "list stays inert while dropping")
	await _settle(lobby)
	check(_has(lobby, "NEXT PAGE") and lobby.items.size() == 6, "four guests per page")
	await _shot(lobby, "kick-list")
	await _press(lobby, "NEXT PAGE")
	check(online._kick_page == 1 and _has(lobby, "PREVIOUS PAGE") and not _has(lobby, "NEXT PAGE"), "last page accessible")
	await _press(lobby, "PREVIOUS PAGE")
	var ids: Array = clients.keys()
	var target: int = ids[0]
	var same_name: int = ids[1]
	ids.sort()
	if ids.find(target) >= 4:
		await _press(lobby, "NEXT PAGE")
	await _settle(lobby)
	var row := ids.find(target) % 4
	var center := lobby.cam.unproject_position(lobby.items[row].node.global_position)
	check(lobby._pick(center) == row, "mouse ray finds intended player")
	var click := InputEventMouseButton.new()
	click.position = center
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	lobby._unhandled_input(click)
	Menu3D.pointer_navigation = false
	await _settle(lobby)
	check(online._kick_id == target and lobby.focus == 0 and lobby.items[0].label == "CANCEL", "confirmation defaults to cancel")
	check(str(lobby.items[-1].label).contains("P%d -" % (ids.find(target) + 2)) and str(lobby.items[-1].label).contains("ALL 2 PLAYERS") and str(lobby.items[-1].label).contains("NO REJOINING"), "warning covers shared machine and rejoin")
	await _shot(lobby, "kick-confirm")
	main._back()
	check(online._kick_id == 0 and online._kick_screen == "lobby" and Net.members.has(target), "Back cancels one level")
	await _settle(lobby)
	await _press(lobby, lobby.items[row].label)
	await _press(lobby, "YES, KICK")
	for tick in 180:
		await get_tree().process_frame
		if not clients[target].online and main.game.climbers.size() == 4:
			break
	check(not clients[target].online and clients[same_name].online and main.game.climbers.size() == 4, "confirmed kick only clears intended seats from waiting ring")
	check(_has(lobby, "KICK PLAYER") and online._kick_screen == "", "returns to host controls")
	main.show_screen("pause")
	check(_has(pause, "KICK PLAYER") and _has(pause, "MUTE PLAYER"), "online host pause offers kick and local mute")
	await _shot(pause, "host-pause")
	await _press(pause, "KICK PLAYER")
	await _settle(pause)
	await _press(pause, pause.items[0].label)
	check(_has(pause, "YES, KICK"), "pause confirmation opens")
	main._toggle_pause()
	check(online._kick_screen == "pause" and online._kick_id == 0 and main.screen == "pause", "pause button backs out of confirmation")
	await _settle(pause)
	await _press(pause, pause.items[0].label)
	var leaver := online._kick_id
	clients[leaver].leave()
	for tick in 250:
		await get_tree().process_frame
		if not Net.members.has(leaver) and online._kick_id == 0:
			break
	check(online._kick_id == 0 and not _has(pause, "YES, KICK"), "departure cancels stale confirmation")
	main._back()
	check(main.screen == "pause" and _has(pause, "RESUME"), "back from list restores pause")
	_done()


func _done() -> void:
	for guest in clients.values():
		guest.leave()
	Net.leave()
	check(main.lucha.online.chat.history.is_empty(), "chat cleared on leave")
	check(Net.tools_allowed() and not Players.lobby_controls_blocked, "private controls restored after leaving")
	main.game.end_match()
	main._to_title(Net.KICK_REASON)
	await get_tree().process_frame
	check(main.lucha.xp_display.next_text.text.begins_with("NEXT REWARD:"),"back on the title the next reward is named again")
	check(main.screen=="title" and main._net_notice.visible and main._net_notice.text==Net.KICK_REASON,"kicked guest sees a reason on return to title")
	print("MODERATION MENU failures=", failures)
	if DisplayServer.get_name() != "headless" and not failures:
		main.quit_game()
	else:
		preload("res://ui3d/lock_effect_preparation.gd").drain()
		get_tree().quit(1 if failures else 0)
