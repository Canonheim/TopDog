extends Node
## The HUD bottom (windowed): the nameplate shows the climber, the lock-in tab
## read the height and roll over like a real one, and the lock-in tab shows above
## the line. -- --shots=DIR saves hud_bottom.png and hud_lockin.png there.
var fails := 0
var shots := ""


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots = a.get_slice("=", 1)
	var main = load("res://game/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(0.8).timeout
	Players.clear_players()
	Players.add_player(Players.ANY, "Bartholomew the Exceedingly Long-Named")
	main.local_mode = true
	main.game.host_start({"mode": "tower", "timer": 60.0, "spawn": "alternate", "stage": "plaza"},
		[{"pid": 0, "name": "Bartholomew the Exceedingly Long-Named", "tint": Color.RED, "peer": 1, "slot": 0}])
	main.show_screen("hud")
	await get_tree().create_timer(2.0).timeout
	var hb: LuchaHudBottom = main.lucha.hud_bottom
	_check("the bottom shows in a turn", hb.is_visible_in_tree())
	# Parker 11-10: the plate holds the made name only; the Steam name goes up top (top right since 11-22).
	_check("the nameplate names the climber in full, never clipped", hb._name_shown == "BARTHOLOMEW THE EXCEEDINGLY LONG-NAMED", hb._name_shown)
	await get_tree().create_timer(3.0).timeout
	_check("...and keeps it (no cycling)", hb._name_shown == "BARTHOLOMEW THE EXCEEDINGLY LONG-NAMED", hb._name_shown)
	_check("offline there's no Steam name (the tag stays empty)", hb.steam_shown == "" and main.lucha._steam_tag.get_child_count() == 0, hb.steam_shown)
	# Online, the climber's player's Steam name shows top right, over the clock (Parker 11-22).
	Net.online = true
	Net.members[1] = {"name": "SteamPal", "players": [], "ready": true}
	await get_tree().create_timer(0.3).timeout
	_check("online, the Steam name shows", hb.steam_shown == "SteamPal" and main.lucha._steam_text == "STEAMPAL" and main.lucha._steam_tag.get_child_count() > 0, main.lucha._steam_text)
	var tag_at: Vector3 = main.lucha._steam_tag.position
	var buckle_at: Vector3 = (hb.get_node("Buckle") as Node3D).position
	_check("the Steam name is top right, centred over the clock", tag_at.x > 0.0 and absf(tag_at.x - buckle_at.x) < 0.01 and tag_at.y > buckle_at.y + 0.5, [tag_at, buckle_at])
	await _shot("hud_steam_tag")
	# A long Steam name keeps its right end on screen.
	Net.members[1] = {"name": "Captain Overlongname The Third", "players": [], "ready": true}
	await get_tree().create_timer(0.3).timeout
	var long_right: float = main.lucha._steam_tag.position.x + main.lucha._steam_text.length() * LuchaUI.STEAM_CHAR_W * 0.5
	_check("a long Steam name stays on screen", long_right <= main.lucha.virtual_half_w - 0.29, long_right)
	await _shot("hud_steam_tag_long")
	Net.online = false
	Net.members.erase(1)
	_check("below the line the toast is down in its slot, and hidden", not hb.popped and hb._lock.position.y < hb.TAB_DOWN_Y + 0.01 and not hb._lock.visible, hb._lock.position.y)
	# THE TWO TAGS (Parker 12-05): the enemy's mirrors yours on the right, ROUND n always up on it.
	_check("the enemy's tag sits bottom right, level with yours, mirrored", hb._enemy.is_visible_in_tree() and absf(hb._enemy.position.x + hb._plate.position.x) < 0.01 and absf(hb._enemy.position.y - hb._plate.position.y) < 0.001, [hb._plate.position, hb._enemy.position])
	_check("the enemy's tab shows the round, up", hb._round_tab.visible and hb._round_shown >= 1, hb._round_shown)
	_check("the old corner ROUND line is gone", not main.lucha._info.visible or main.lucha._info.get_child_count() == 0)
	_check("your tag is 60% of the old plate (scale 1.44)", is_equal_approx(hb._plate.scale.x, 1.44))
	# Uncovered, the plate is fully opaque again (exactly 0), so the screen ink outlines it.
	var plate_meshes: Array = hb._plate.find_children("*", "MeshInstance3D", true, false)
	main.cam.position += Vector3(0, 6, 0)
	main.set_process(false)
	await get_tree().create_timer(1.0).timeout
	_check("uncovered, the nameplate is fully opaque (inked)", plate_meshes.all(func(m): return m.transparency == 0.0), plate_meshes.map(func(m): return m.transparency))
	main.set_process(true)
	await get_tree().create_timer(0.5).timeout
	await _shot("hud_bottom")
	# A banner up top lifts the clock out of the frame; it drops back after.
	main.lucha._on_announce("Winifred the Drawbridge-Scrambler's turn", true)
	await get_tree().create_timer(0.6).timeout
	_check("with a banner up, the clock waits above the frame", main.lucha._clock_up > 2.0, main.lucha._clock_up)
	await _shot("hud_banner_up")
	main.lucha._on_announce("The line moved! Climb higher.", false)
	await get_tree().create_timer(0.6).timeout
	await _shot("hud_banner_note")
	await get_tree().create_timer(4.0).timeout
	_check("after the banner flies out, the clock is back", main.lucha._clock_up == 0.0 and not main.lucha._banner.visible, main.lucha._clock_up)
	main.game.line = -5.0
	await get_tree().create_timer(0.4).timeout
	_check("above the line the LOCK IN toast pops up", hb.popped and hb._lock.position.y > hb.TAB_UP_Y - 0.01 and hb._lock.visible, hb._lock.position.y)
	await _shot("hud_lockin")
	# THE COUNTDOWN PULSE (Parker 11-09): at 10 the number lands big and thumps back.
	var clock_text: Node3D = main.lucha._clock_text
	_check("above 10 the clock rests at its size", is_equal_approx(clock_text.scale.x, 1.0), clock_text.scale.x)
	main.game.clock = 9.95  # just inside 10, a whole second before 9 pulses
	var peak_scale := 0.0  # the springy pulse crosses 1.0 as it settles: take its biggest
	for k in 12:
		await get_tree().process_frame
		peak_scale = maxf(peak_scale, clock_text.scale.x)
	# It starts at 1.6x; how much of that a check sees depends on the frame time.
	_check("at 10 the clock number pulses big", peak_scale > 1.1 and main.lucha._pulse_tween != null, peak_scale)
	await get_tree().create_timer(0.45).timeout
	_check("...and settles back", absf(clock_text.scale.x - 1.0) < 0.05, clock_text.scale.x)
	_check("the countdown ticks from 10", LuchaUI.COUNTDOWN_FROM == 10)
	var player: Climber = main.game.live_climbers()[0]
	player.release_all()
	player.set_physics_process(false)
	for body: RigidBody3D in player.bodies.values():
		body.freeze = true
		body.global_position += Vector3(0, 15, 0)
		Climber.sync_server(body)
	await get_tree().create_timer(0.4).timeout
	_check("airborne above the line hides LOCK IN", not hb.popped)
	var rival: Climber = preload("res://climber/climber.gd").new()
	main.world.add_child(rival)
	player.limbs[0].grab_other = rival
	player.limbs[0].grab_climber = rival
	hb.tick(0.5)
	_check("holding a live climber hides LOCK IN", not hb.popped)
	rival.state = Climber.State.FROZEN
	await get_tree().physics_frame  # (touches_solid answers once per physics frame since the 11-10 sweep)
	hb.tick(0.5)
	_check("holding the frozen tower shows LOCK IN", hb.popped)
	# THE STEADY TAB (Parker 11-09: "flashing oddly"): a hold flickering live / frozen
	# every frame at the line never drops the tab.
	var flips := 0
	var was: bool = hb.popped
	for k in 30:
		rival.state = Climber.State.LIVE if k % 2 == 0 else Climber.State.FROZEN
		hb.tick(1.0 / 60.0)
		if hb.popped != was:
			flips += 1
			was = hb.popped
	_check("a lock-in flickering every frame doesn't flash the tab", flips == 0, "%d flips" % flips)
	rival.state = Climber.State.FROZEN
	player.limbs[0].grab_other = null
	player.limbs[0].grab_climber = null
	rival.queue_free()
	print("HUD RESULT fails=", fails)
	get_tree().quit(fails)


func _near(a: Array, b: Array, eps: float) -> bool:
	for i in a.size():
		if absf(float(a[i]) - float(b[i])) > eps:
			return false
	return true


func _check(label: String, ok: bool, extra = "") -> void:
	print(("PASS  " if ok else "FAIL  ") + label + ("" if str(extra) == "" else "  [%s]" % str(extra)))
	if not ok:
		fails += 1


func _shot(n: String) -> void:
	if shots == "":
		return
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(shots.path_join(n + ".png"))
