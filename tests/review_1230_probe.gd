extends Node
## THE CODE REVIEW OF 12-30: the menus, the solo climb's way out and the saves. (The network's own: bad_line_probe.gd.)
## Headless or windowed: res://tests/review_1230_probe.tscn -- --no-steam [--shots=DIR]
## It backs the climb's save up and puts it back.
const SAVE := "user://peak.cfg"
var fails := 0
var shots := ""
var main: Node


func check(ok: bool, what: String, detail: Variant = "") -> void:
	fails += 0 if ok else 1
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func shot(nm: String) -> void:
	if shots != "" and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shots.path_join(nm + ".png"))


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots = a.get_slice("=", 1)
	var had := FileAccess.file_exists(SAVE)
	var kept := FileAccess.get_file_as_bytes(SAVE) if had else PackedByteArray()
	main = load("res://game/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await wait(1.5)
	await _menus()
	await _climb()
	_saves()
	if had:
		var f := FileAccess.open(SAVE, FileAccess.WRITE)
		f.store_buffer(kept)
		f.close()
	else:
		DirAccess.remove_absolute(SAVE)
	print("RESULT fails=%d" % fails)
	get_tree().quit(1 if fails > 0 else 0)


func _menus() -> void:
	# Out of a match with a reason: it is read.
	main.show_screen("hud")
	await wait(0.2)
	main._to_title("The host left the game.")
	await wait(0.3)
	check(main._net_notice.is_visible_in_tree() and main._net_notice.modulate.a > 0.5, "the reason for landing on the title is seen", main._net_notice.text)
	await shot("title_reason")
	main.show_screen("online")
	Net.status.emit("That game is mid-match. Try again when it's back in the lobby.")
	await wait(0.6)
	check(main._net_notice.is_visible_in_tree(), "a refused join is told on the online screen")
	await shot("online_news")
	main.show_screen("title")
	# A pad alone gets out of a keyboard key's cell.
	main._rebind_wait = {"scheme": "kbm", "action": "fart", "index": 0, "button": null}
	var e := InputEventJoypadButton.new()
	e.button_index = JOY_BUTTON_B
	e.pressed = true
	main._capture_bind(e)
	check(main._rebind_wait.is_empty(), "B on a pad leaves a keyboard key as it was")
	main._rebind_wait = {}
	# The next match's tags are not the last one's.
	var hud: Node = main.lucha.hud_bottom
	hud._mine_last = "OLD ME"
	hud._enemy_last = "OLD ENEMY"
	var was: String = main.game.phase
	main.game.phase = "loading"
	hud.tick(0.016)
	check(hud._mine_last == "" and hud._enemy_last == "", "a new match forgets the last one's names")
	# Refused half way in, with the host's match already begun here.
	var peer := ENetMultiplayerPeer.new()
	peer.create_client("127.0.0.1", 7999)
	Net.multiplayer.multiplayer_peer = peer
	main.local_mode = true  # (as it is on a machine that was never let in)
	main.show_screen("hud")
	Net._end("That lobby is full")
	await wait(0.2)
	check(main.game.phase == "idle" and main.screen != "hud", "a refused guest is let out of the host's match", "%s %s" % [main.game.phase, main.screen])
	main.game.phase = was
	main.show_screen("title")
	# The start never overtakes the member list.
	var host := ENetMultiplayerPeer.new()
	host.create_server(7993, 4)
	Net.multiplayer.multiplayer_peer = host
	Players.clear_players()
	Players.add_player(Players.KBM)
	Net._start_session_as_host()
	Net.members[77] = {"name": "Guest", "players": [{"name": "Guest", "tint": Color.RED, "slot": 0}], "ready": true, "state_sync": true}
	var kept: Dictionary = Net.settings
	Net.settings = kept.duplicate()
	Net.settings.mode = "scramble"
	Net._members_sent_ms = Time.get_ticks_msec()
	Net._members_dirty = true
	main._start_online()
	check(main.game.phase != "idle" and main.game.phase != "lobby" and not Net._members_dirty, "the member list goes out before the start", "%s, %d in the roster, %s" % [main.game.phase, Net.build_roster().size(), Net._members_dirty])
	Net.settings = kept
	Net.leave()
	main._to_title("")
	await wait(0.3)


func _orchestra() -> AudioStreamPlayer:
	for ch in main.game.peak.audio.get_children():
		if ch is AudioStreamPlayer and ch.stream != null and str(ch.stream.resource_path).contains("belt_ceremony") and ch.playing:
			return ch
	return null


func _tick_ms(ticks: int) -> float:
	await wait(3.0)  # (the engine's own figure is a second old at best)
	var all: Array = []
	for i in ticks:
		await get_tree().physics_frame
		all.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS))
	all.sort()
	return all[all.size() / 2] * 1000.0


## (The gears' own pivots touch nothing and cost nothing: not counted.)
func _awake() -> int:
	return main.game.peak.find_children("*", "RigidBody3D", true, false).filter(func(b: RigidBody3D) -> bool: return not b.freeze and not b.sleeping and b.collision_layer != 0).size()


## The climb from its menu call to the climber standing in it (its loading card comes first).
func _begin() -> void:
	main._start_peak()
	for i in 120:
		await wait(0.5)
		var pk: Peak = main.game.peak
		if pk != null and pk.player != null and pk.player.live_time > 1.0:
			break


func _climb() -> void:
	DirAccess.remove_absolute(SAVE)
	var idle: float = await _tick_ms(360)
	await _begin()
	var pk: Peak = main.game.peak
	check(pk != null and pk.player != null, "the climb starts")
	if pk == null or pk.player == null:
		return
	# A ride into water tells its metres and counts nothing.
	if main._peak_hud != null:
		var n: int = main._peak_hud.falls_seen
		pk.set("fell_ride", true)
		pk.fell.emit(80.0)
		pk.set("fell_ride", false)
		check(main._peak_hud.falls_seen == n and main._peak_hud.longest_fall < 80.0, "a ride into water is no fall on the receipt", main._peak_hud.falls_seen - n)
	# On a one-way ride the last place before it is the one kept.
	var ride: Dictionary = {}
	for id in pk.things.movers:
		var m: Dictionary = pk.things.movers[id]
		if str((m.def.motion as Dictionary).get("mode", "loop")) == "once" and id in ["cart0", "cart1", "carrito"]:
			ride = m
			break
	if not ride.is_empty() and pk.things.has_method("on_ride"):
		var was_d := float(ride.dist)
		var was_o: Vector2 = ride.offset
		var was_a: bool = ride.active
		var at_home: bool = pk.things.call("on_ride")
		ride.active = true
		ride.dist = 5.0
		ride.offset = pk.local_of(Climber.pos2(pk.player.bodies.pelvis)) - (ride.home as Vector2) - ((ride.lo as Vector2) + (ride.hi as Vector2)) * 0.5
		check(not at_home and pk.things.call("on_ride"), "aboard a cart that has left, the pose isn't saved", ride.id)
		ride.dist = was_d
		ride.offset = was_o
		ride.active = was_a
	else:
		check(false, "aboard a cart that has left, the pose isn't saved")
	# THE CEREMONY
	var cer := PeakCeremony.new()
	pk.ceremony = cer
	cer.begin(pk, pk.player_at(), null)
	pk.audio.finale()
	await wait(0.3)
	check(_orchestra() != null, "the orchestra plays")
	get_tree().paused = true
	await wait(0.1)
	var o := _orchestra()
	check(o == null or o.stream_paused, "it stops with the pause")
	get_tree().paused = false
	await wait(0.1)
	cer._t = 4.0
	var esc := InputEventKey.new()
	esc.physical_keycode = KEY_ESCAPE
	esc.pressed = true
	cer._input(esc)
	check(not cer._over, "the pause key doesn't skip the ceremony")
	var before: float = await _tick_ms(360)
	var awake := _awake()
	main.game.end_match()
	main.show_screen("title")
	await wait(1.0)
	check(pk.ceremony == null and not is_instance_valid(cer), "leaving the climb ends the ceremony")
	check(_orchestra() == null, "and its orchestra")
	var after: float = await _tick_ms(360)
	var left := _awake()
	check(left == 0, "nothing on the mountain moves once it is left", "%d bodies awake" % left)
	print("MEASURE physics: title %.3f ms a tick before the climb, %.3f in it (%d bodies awake), %.3f at the title after it (%d awake)" % [idle, before, awake, after, left])
	# The next climb has its things moving again.
	await _begin()
	_speeds(pk)
	# Left from the place with the most hanging in it: held still, against moving on as it used to.
	var most := ""
	var count := {}
	for row in pk.things.ropes:
		count[row.area] = int(count.get(row.area, 0)) + (row.segs as Array).size()
		if most == "" or int(count[row.area]) > int(count[most]):
			most = str(row.area)
	pk.dev_warp = true
	for ch in pk.challenges:
		if str(ch.area) == most:
			pk.warp(str(ch.id))
			break
	await wait(2.0)
	check(_awake() > 50, "and it moves again on the next climb", _awake())
	var on: Array = pk._area_active.keys().filter(func(id: Variant) -> bool: return pk._area_active[id])
	main.game.end_match()
	main.show_screen("title")
	await wait(0.3)
	var still_ms: float = await _tick_ms(360)
	var still_n := _awake()
	for id in on:
		pk.things.set_area_active(str(id), true)
	var moving_ms: float = await _tick_ms(360)
	print("MEASURE left from %s (%d rope pieces): %.3f ms a tick held still (%d awake), %.3f moving on (%d awake)" % [most, count[most], still_ms, still_n, moving_ms, _awake()])
	for id in on:
		pk.things.set_area_active(str(id), false)


func _speeds(pk: Peak) -> void:
	var t := Time.get_ticks_usec()
	for i in 200:
		Wardrobe.unlocks.has_belt()
	print("MEASURE has_belt: %.1f us a call" % ((Time.get_ticks_usec() - t) / 200.0))
	var m: Dictionary = pk.things.movers.get("compuerta1", {})
	if not m.is_empty():
		var kept: Dictionary = m.get("cy", {})
		m["cy"] = {}
		t = Time.get_ticks_usec()
		pk.things._cycle_now(m, m.mo, 5.0 * 3600.0)
		print("MEASURE a five-hour climb's cycles worked out: %.1f ms a gate" % ((Time.get_ticks_usec() - t) / 1000.0))
		m["cy"] = kept
	t = Time.get_ticks_usec()
	pk.things.on_player(pk.player)
	print("MEASURE rope exceptions for a climber: %.1f ms" % ((Time.get_ticks_usec() - t) / 1000.0))


func _saves() -> void:
	var pk: Peak = main.game.peak
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string("[peak]\npose=PackedFloat32Array(1, 2,")  # (a write cut off half way)
	f.close()
	var bytes := FileAccess.get_file_as_bytes(SAVE)
	pk._save_achievement()
	check(FileAccess.get_file_as_bytes(SAVE) == bytes, "an achievement never writes over a climb it couldn't read")
	pk.dev_warp = false
	pk.best_m = 321.0
	pk._save()
	var cf := ConfigFile.new()
	check(cf.load(SAVE) == OK and float(cf.get_value("peak", "best_m", 0.0)) == 321.0 and not FileAccess.file_exists(SAVE + ".tmp"), "the climb saves whole")
	var paths: Object = load("res://core/save_paths.gd")
	check(paths.get_script_method_list().any(func(d: Dictionary) -> bool: return d.name == "write"), "saves are written beside the file, then swapped in")
