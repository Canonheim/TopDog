extends Node
## MAIN: the app. Builds the world (sky, sun, stage, camera), holds the one Game
## node (at /root/Main/Game on every machine, so its RPCs line up), and runs the
## screens: title, local play, online, lobby, the match HUD, results, pause,
## controls, options and the F1 feel panel. All screen UI, built in code.

const UiKit := preload("res://ui/ui_kit.gd")
const GameScript := preload("res://game/game.gd")
const Layout := preload("res://climber/body_layout.gd")
const PadNavScript := preload("res://ui/pad_nav.gd")

# Keep each simulation step the same length and schedule fewer steps per real second.
const MATCH_PACE := 0.8
var _original_hz := 0
var _original_speed := 1.0

var world: Node3D
var game: Game
var cam: Camera3D
var ui: CanvasLayer
var screens := {}
var screen := ""
var dev_mode := false
var _dev_label: Label
const RopeRoom := preload("res://stages/peak/rope_room.gd")
var _rope_button: Button
var _dev_results_preview := false
var _dev_previous_results: Dictionary = {}
var _dev_payout: Dictionary = {}
var dev_xp_save_path := "" # Optional isolated save for automated development checks.
var _dev_grant_serial := 0
var banner: Label
var banner_t := 0.0
var hud_clock: Label
var hud_info: Label
var hud_hint: Label
var line_bar: MeshInstance3D
var local_mode := true  # this match was started from Local play
var paused := false
var feel_panel: Control
const PODIUM_HOLD_SECONDS := 3.0
const PODIUM_SHIFT_SECONDS := 3.0
const TOWER_PAN_SPEED := 0.35  # world metres per second
var _results_elapsed := 0.0
var _results_peak := Vector2.ZERO
var _personal_camera := false
var _camera_shared := true
var _camera_loot := false
var _camera_mode := 0  # Players, Personal, Pinata
var _camera_slot := 0
var _camera_buttons := {}
const PLAZA_CAM_X := 14.0  # the plaza camera's centre stays within this of the ring (x)
var _cam_target := Vector3(0, 2, 14)
var _cam_fov := 34.0
## DEL MAR'S CAMERA RIDES UP (Parker 11-11: "raise the camera upwards by about this
## much, there is too much sea being shown"): the frame lifts by this share of its height.
const DELMAR_CAM_LIFT := 0.14
const RESULTS_BOARD_EDGE := 0.589  # the results board's right edge, x aspect of the width (Top Dog Kit PARTS.md J2)
const FOLLOW_HALF_H := 2.05  # in play: the camera shows at least this many metres above and below you
var _last_tick_s := -1
var _lobby_back := "online"
var _lobby_list: VBoxContainer
var _online_status: Label
var _lobby_members: VBoxContainer
var _lobby_chat: RichTextLabel
var _lobby_status: Label
var _local_list: VBoxContainer
var _settings_box: Dictionary = {}
var _results_label: Label
var _rebind_wait := {}  # {"scheme", "action", "index", "button"}
var pad_nav: Node
var lucha: LuchaUI  # Top Dog's 3D front end (ui3d/lucha_ui.gd)
var _pad_readout: Label
var _pad_corner: Label
var _readout_t := 0.0
var _glyphs_on := true
var _glyphs_n := -1
var _input_health: Label  # F2: what the input system knows right now (Players.health)
var _focus_notice: Label  # OS window-focus loss only; not idle/disconnected input
var _net_notice: Label
var _net_notice_until := 0
var _lobby_wait: Label  # the guest's "WAITING FOR ... TO START", bottom left (Parker 11-12, 11-13)
## COUCH PLAYERS IN AN ONLINE LOBBY are parked with Play Together (Parker 11-10:
## "first lets only focus on the online multiplayer"). It was also a trap: a host on a
## pad pressing Space or Enter (the keyboard's Lock In, and the menus' accept) made a
## second climber for the keyboard and pinned player one to the pad. The slot
## machinery under it stays (Players._refresh_pad_routes, its batteries).
const COUCH_JOIN_ONLINE := false
var _build_tag: Label  # "BUILD x.y.z" in the title's corner (Parker 11-07: know which build you booted)
# THE PEAK (the solo climb): the world's light, kept so the mountain can change it and give it back
var _world_env: Environment
var _world_sky: ProceduralSkyMaterial
var _world_sun: DirectionalLight3D
var _peak_look_on := false
var _peak_label: Label
var _peak_hud: Node  # ui3d/peak_hud.gd when it has landed
var _peak_wired := false
var _peak_over_t := 0.0
var _peak_look_key: Array = []
var _peak_warp := ""
var _peak_model_hidden := true  # (so the first frame shows it and sets the flag)
var _peak_plaza_hidden := false
var _peak_clock: Label  # the climb's clock, upper right (Parker 11-12)


const Vault = preload("res://core/progress_vault.gd")
var _xp_poll := 0
var _xp_identity := ""

var _xp_unpaid: Array = []  # [profile, match id, XP]: a payout whose save failed, tried again each second (its receipt stops a double)


func _pay_owed(store) -> void:
	if _xp_unpaid.is_empty() or not store.healthy:
		return
	var owed: Array = _xp_unpaid[0]
	if store.grant(owed[0], owed[1], owed[2]).ok:
		_xp_unpaid.pop_front()
		if lucha != null and lucha.xp_display != null and not lucha.xp_display.dev_xp_enabled:
			lucha.xp_display.refresh()


func _sync_xp() -> void:
	var store = Vault.instance()
	_pay_owed(store)
	var account := preload("res://core/save_paths.gd").current_profile()
	var active: bool = Net.steam_ok and Steam.loggedOn()
	var identity := account + str(active)
	if identity == _xp_identity: return
	# Hold the destination fixed until a live match pays out.
	if game!=null and game.phase in ["loading","turn","round","between"]: return
	if game!=null and is_instance_valid(game.pinata_director):
		var director=game.pinata_director
		if director.reward_thread!=null or not director.reward_jobs.is_empty(): return
	if not store.sync(account,active): return
	_xp_identity = identity
	if lucha!=null and lucha.xp_display!=null:
		lucha.xp_display.refresh()
		if screen=="results" and not _dev_results_preview and game.progress_profile==store.owner:
			var panel = lucha.menus.results.xp_panel
			if panel!=null and panel.belt!=null:
				var row: Dictionary=store.balance()
				panel.belt.confirmed_xp=row.total-row.pending
				if panel.tally_complete: panel.belt.settle_total(row.total)

func _ready() -> void:
	_sync_xp()
	var display := ConfigFile.new()
	if display.load("user://display.cfg") == OK:
		# The three window modes (Parker 11-10); an older save's fullscreen ON was the
		# borderless kind.
		var legacy := "borderless" if bool(display.get_value("display", "fullscreen", false)) else "windowed"
		set_window_mode(str(display.get_value("display", "window_mode", legacy)), false)
	elif get_tree().current_scene == self and not ("--windowed" in OS.get_cmdline_args()) and DisplayServer.get_name() != "headless":
		# THE FIRST LAUNCH IS FULL SCREEN (Parker 11-23: "yes first launch should be full screen"): no saved
		# window yet, so the game opens full screen; once a mode is picked in Options it is remembered.
		# (A test that loads Main inside its own scene, or a --windowed run, keeps the project's window.)
		set_window_mode("fullscreen", false)
	get_tree().auto_accept_quit = false  # the X button runs quit_game too
	# THE PAUSE LAW: the tree pauses the WORLD and the GAME only. Main, its menus,
	# Players and PadNav keep running, or the pause menu can't be clicked and the
	# pause button can't unpause (0.1.2: "quit to menu doesn't work").
	process_mode = Node.PROCESS_MODE_ALWAYS
	_input_defaults()
	_build_world()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	game = GameScript.new()
	game.name = "Game"
	game.world = world
	game.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(game)
	var reset_overlay:=preload("res://ui/reset_overlay.gd").new()
	reset_overlay.main=self
	add_child(reset_overlay)
	game.announce.connect(_on_announce)
	game.phase_changed.connect(_on_phase)
	game.match_over.connect(_on_over)
	game.climber_spawned.connect(_on_spawned)
	# (The host leaving is announced once, by Net's server_disconnected: the code review, 11-23.)
	Players.camera = cam
	_build_ui()
	if Net.internal_build():
		_build_dev_indicator()
	Net.session_started.connect(_on_session_started)
	Net.session_ended.connect(func(r): _to_title(r))
	Net.join_connecting.connect(_on_join_connecting)
	Net.join_dropped.connect(_on_join_dropped)
	Net.session_reset.connect(func():
		if _lobby_chat:
			_lobby_chat.clear())
	Net.status.connect(func(t):
		if _online_status: _online_status.text = t
		if _lobby_status: _lobby_status.text = t
		if screen in ["online", "lobby", "title"]: _show_net_notice(t))
	Net.members_changed.connect(_refresh_lobby)
	Net.members_changed.connect(_sync_waiting_room)
	Net.chat_line.connect(_on_chat)
	Net.settings_changed.connect(_refresh_lobby)
	Net.settings_changed.connect(func(): preview_base(str(Net.settings.get("base", "random"))))
	Net.lobby_list.connect(_fill_lobby_list)
	Players.joined.connect(func(_s): _refresh_local(); Net.update_local_players())
	game.stage = Stage.new("plaza")
	game.stage.build(world, true)
	lucha = LuchaUI.new()
	lucha.name = "LuchaUI"
	add_child(lucha)
	lucha.setup(self)
	# The reward notices are kit pieces on the 3D UI's camera once it exists.
	var reward_notice := find_child("RewardNotices", true, false)
	if reward_notice != null:
		reward_notice.set("lucha", lucha)
	var effect_preparation := preload("res://ui3d/lock_effect_preparation.gd").new()
	preload("res://game/cosmetic_pinata.gd").warm_at_boot(cam)
	effect_preparation.name = "LockEffectPreparation"
	add_child(effect_preparation)
	if _boot_wanted():
		# THE BOOT SCREENS (Parker 11-11): the studio logo, the controller card, then the
		# title waiting on PRESS ANY BUTTON TO START. Nothing plays under the black.
		screen = "boot"
		for k in screens:
			screens[k].visible = false
		lucha.show_screen("boot")
		lucha.title_attract = true
		var boot := BootScreens.new()
		boot.finished.connect(func():
			if screen == "boot":  # (a Steam invite may have opened the lobby meanwhile)
				show_screen("title")
			else:
				lucha.title_attract = false)
		add_child(boot)
	else:
		show_screen("title")
	if not Net.tools_allowed():
		return
	if "--demo" in OS.get_cmdline_user_args():
		call_deferred("_demo")
	# Straight into the solo climb: -- --peak (and --warp=7.3 to start at a challenge; a
	# warped run isn't saved).
	for a3 in OS.get_cmdline_user_args():
		if a3.begins_with("--warp="):
			_peak_warp = a3.get_slice("=", 1)
		if a3.begins_with("--peaktour="):
			call_deferred("_peak_tour", a3.get_slice("=", 1))
	if "--peak-menu-check" in OS.get_cmdline_user_args():
		call_deferred("_check_peak_menu_launch")
	if "--peak" in OS.get_cmdline_user_args():
		call_deferred("_start_peak")
	if "--demo-heap" in OS.get_cmdline_user_args():
		call_deferred("_demo_heap")
	for a2 in OS.get_cmdline_user_args():
		if a2.begins_with("--demo-drag="):
			call_deferred("_demo_drag", a2.get_slice("=", 1))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			_shot(a.get_slice("=", 1))


## The boot screens play only on a real launch: not headless, not with main loaded
## inside a test scene, not for --shot / --demo runs, and never with --no-boot.
func _boot_wanted() -> bool:
	if DisplayServer.get_name() == "headless" or get_tree().current_scene != self:
		return false
	if not Net.tools_allowed():
		return true
	for a in OS.get_cmdline_user_args():
		if a == "--no-boot" or a == "--peak" or a.begins_with("--shot") or a.begins_with("--demo"):
			return false
	return true


## Screenshot hook: --shot=PATH[,SECONDS] saves the window to PATH and quits.
func _shot(spec: String) -> void:
	if not Net.tools_allowed(): return
	var parts := spec.split(",")
	var wait := float(parts[1]) if parts.size() > 1 else 4.0
	await get_tree().create_timer(wait).timeout
	if not Net.tools_allowed() or Net.online: return
	if "--demo" in OS.get_cmdline_user_args():
		# Do not report a successful match when only the empty arena loaded.
		var until := Time.get_ticks_msec() + 15000
		while not _demo_ready() and Time.get_ticks_msec() < until:
			await get_tree().process_frame
		if not _demo_ready():
			push_error("Classic test did not reach two live climbers")
			quit_game()
			return
		print("MATCH_READY Classic 2")
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(parts[0])
	print("SHOT ", parts[0])
	quit_game()  # through the real quit path, so a run with --shot also proves the exit


## Screenshot hook: --demo-heap drops knights on the barrel and freezes each,
## the way a tower builds up over a match.
func _demo_heap() -> void:
	if not Net.tools_allowed(): return
	_demo(false)
	var ClimberScript := load("res://climber/climber.gd")
	var Drivers := load("res://climber/drivers.gd")
	var top := game.stage.barrel_top
	for n in 6:
		var c: Climber = ClimberScript.new()
		c.climber_id = 900 + n
		c.tint = NameGen.tint(n + 1)
		add_child(c)
		c.build(Vector2(randf_range(-0.6, 0.6), top + 0.3), world, Game.KNIGHT)
		c.driver = Drivers.ScriptDriver.new()
		await get_tree().create_timer(1.1).timeout
		c.freeze()
		top = maxf(top, c.top_height())
		game.line = top


## Comparison hook: --demo-drag=DIR plays the same moves made on the reference game
## (hold the left hand with the cursor up-left; then the right hand far up-right;
## then the left foot out to the side) with a script inside the game, and saves a
## frame every 0.5 s to DIR. No keys go through Windows.
func _demo_drag(dir: String) -> void:
	if not Net.tools_allowed(): return
	_demo(false)
	while game.phase in ["loading", "between"]: await get_tree().process_frame
	await get_tree().create_timer(1.2).timeout
	var c: Climber = null
	for cl in game.live_climbers():
		c = cl
	if c == null:
		return
	var D = load("res://climber/drivers.gd")
	var d = D.ScriptDriver.new()
	c.driver = d
	var plan := [
		[0.0, func(): d.point_limb(0, true, c.limb_root(0) + Vector2(-0.55, 0.55))],
		[2.0, func(): d.set_limb(0, false)],
		[2.5, func(): d.point_limb(1, true, c.limb_root(1) + Vector2(2.6, 1.8))],
		[5.0, func(): d.set_limb(1, false)],
		[5.5, func(): d.point_limb(2, true, c.limb_root(2) + Vector2(-0.7, -0.25))],
		[7.7, func(): d.set_limb(2, false)],
	]
	var t := 0.0
	var k := 0
	var shot := 0
	while t < 9.0:
		while k < plan.size() and t >= float(plan[k][0]):
			(plan[k][1] as Callable).call()
			k += 1
		await RenderingServer.frame_post_draw
		if int(t * 2.0) >= shot:
			get_viewport().get_texture().get_image().save_png("%s/drag_%02d.png" % [dir, shot])
			shot += 1
		t += get_process_delta_time()
	print("DEMO-DRAG done, %d frames" % shot)
	quit_game()


var _demo_active := false


func _demo_ready() -> bool:
	if not _demo_active or Net.online or screen != "hud" or game.phase != "round": return false
	if game.live.size() != 2 or game.chair == null or game.xp_tracker.eligible: return false
	if not game.pinata_director.capture_only or game.pinata_director.current != null: return false
	for cid in game.live.values():
		var c: Climber = game.climbers.get(cid)
		if c == null or c.state != Climber.State.LIVE or c.growing(): return false
	return true


## Internal capture only. Use a real Classic pair for the match check.
## The solo movement probes need Practice, since Classic requires two.
func _demo(pair := true) -> void:
	if not Net.tools_allowed() or Net.online or game.phase != "idle": return
	Players.clear_players()
	Players.add_player(Players.ANY, "Parker the Barrel-Hugger")
	local_mode = true
	_demo_active = true
	game.pinata_director.capture_only = pair
	var roster := [{"pid":0,"name":Players.slots[0].name,"tint":Players.slots[0].tint,"peer":1,"slot":0,"appearance":Wardrobe.for_slot(0)}]
	if pair:
		game.bot_drivers[1] = Game.Drivers.ScriptDriver.new()
		roster.append({"pid":1,"name":"Mateo the Mighty","tint":NameGen.tint(1),"peer":1,"slot":1,"appearance":{}})
	var options := Modes.default_settings()
	options.base = "barrel"
	if not pair: options.mode = "practice"
	if not game.host_start(options,roster):
		game.bot_drivers.erase(1)
		_demo_active = false
		game.pinata_director.capture_only = false
		push_error("Internal demo could not start")
		return
	show_screen("hud")


## Menus: PadNav (ui/pad_nav.gd) reads every pad directly and drives ui_* itself.
func _input_defaults() -> void:
	pad_nav = PadNavScript.new()
	pad_nav.name = "PadNav"
	add_child(pad_nav)
	pad_nav.back_pressed.connect(_back)


# ================================================================ the world

func _build_world() -> void:
	world = Node3D.new()
	world.name = "World"
	add_child(world)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	# A bright cartoon sea-adventure blue (Parker 11-07): deep clean blue overhead,
	# lighter toward the horizon, no grey haze.
	sm.sky_top_color = Color("#1E6BFF")
	sm.sky_horizon_color = Color("#8FD0FF")
	sm.ground_horizon_color = Color("#8FD0FF")
	sm.ground_bottom_color = Color("#1E5FD0")
	sm.sky_curve = 0.12
	sm.sun_angle_max = 20.0
	sky.sky_material = sm
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	# The matte cel look (Parker 11-07: "so much bloom"): NO GLOW, no fog, ambient
	# from a light grey half mixed with the sky (Golemheim's island). Linear, not
	# Golemheim's AgX: AgX drained the poster reds, golds and the cartoon sky.
	e.ambient_light_color = Color(0.85, 0.845, 0.853)
	e.ambient_light_sky_contribution = 0.5
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	e.fog_enabled = false
	e.glow_enabled = false
	env.environment = e
	add_child(env)
	CelPass.add_outline_pass(self)  # the house ink (Forward+ only; headless runs get none)
	var sun := DirectionalLight3D.new()
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	sun.rotation_degrees = Vector3(-38, 35, 0)  # from the front-left: side light that shows the knights' volume
	add_child(sun)
	_world_env = e
	_world_sky = sm
	_world_sun = sun
	cam = Camera3D.new()
	cam.fov = _cam_fov
	cam.position = _cam_target
	cam.current = true
	add_child(cam)
	# The line: a bright bar across the deck (unshaded, no emission), and its label.
	line_bar = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(30, 0.035, 0.05)
	line_bar.mesh = bm
	var lm := StandardMaterial3D.new()
	lm.albedo_color = Color(1.0, 0.85, 0.25)
	lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line_bar.material_override = lm
	line_bar.position = Vector3(0, 1.6, 0.35)
	world.add_child(line_bar)


func _process(delta: float) -> void:
	if Time.get_ticks_msec() >= _xp_poll:
		_xp_poll = Time.get_ticks_msec()+1000
		_sync_xp()
	if _rope_button != null:
		_rope_button.visible = _can_test_rope()
	_tick_loading(delta)
	_tick_camera_controls()
	_tick_camera(delta)
	_tick_peak(delta)
	# THE LINE WHERE IT HANGS (Parker 11-23): the flag string's sag is part of the judged line;
	# the camera is not (Game.lock_gap).
	game.shown_bar_sag = LuchaUI.LINE_SAG if line_bar.has_node("LineFlags") else 0.0
	_tick_hud(delta)
	if _net_notice != null and _net_notice.visible:
		var left := _net_notice_until - Time.get_ticks_msec()
		_net_notice.modulate.a = clampf(left / 400.0, 0.0, 1.0)
		if left <= 0: _net_notice.hide()
	if lucha != null and _net_notice != null:
		lucha.tick_note(delta, _net_notice.text if _net_notice.visible and _net_notice.modulate.a > 0.6 else "", screen == "title")
	# The limb letters show only where you climb (Parker 11-23: "make sure these glyphs are not being drawn
	# when you pause so they are not showing up on the menu screens"): never on the pause menu, Options,
	# Controls, the AI settings or the results board (it would wear them).
	var glyphs_on := screen not in ["pause", "results", "options", "controls", "practice_ai", "customize"]
	# (nor under the Peak's summit card: they draw over everything, so they showed through it. 12-23 sweep)
	if glyphs_on and _peak_hud != null and is_instance_valid(_peak_hud) and _peak_hud.get("summit_up") == true:
		glyphs_on = false
	if glyphs_on and game.peak != null and game.peak.ceremony != null:
		glyphs_on = false
	if glyphs_on != _glyphs_on or game.climbers.size() != _glyphs_n:
		_glyphs_on = glyphs_on
		_glyphs_n = game.climbers.size()
		for cid in game.climbers:
			(game.climbers[cid] as Climber).set_glyphs_visible(glyphs_on)
	if screen == "local":
		var dev := Players.poll_join()
		if dev != -2:
			Players.add_player(dev)
	if COUCH_JOIN_ONLINE and screen == "lobby" and Net.is_host():
		var dev2 := Players.poll_join()
		if dev2 != -2 and Players.slots.size() < 4:
			Players.add_player(dev2)
	# THE HOST WENT BACK TO THE LOBBY: SO DOES EVERYONE (Parker 11-12: "They should also be
	# sent to the loby when the host returns to the loby, so they can go back to flopping
	# around in the ring"). A guest still on the results once the waiting room has come.
	# (the code review, 12-17: "hud" and "pause" too. A guest still watching its own lock-in effect when the host left
	# the results never reached the results screen, and sat on the HUD in the lobby with no menu.)
	if screen in ["results", "hud", "pause"] and not local_mode and Net.online and not Net.is_host() and game.phase == "lobby":
		leave_results()
	if _lobby_wait != null:
		_lobby_wait.visible = screen == "lobby" and _lobby_wait.text != ""
	for s in Players.slots.size():
		if screen == "lobby" and Players.pause_pressed(s):
			_lobby_back_pressed()
		elif screen in ["hud", "pause"] and Players.pause_pressed(s):
			_toggle_pause()
	if _build_tag != null:
		_build_tag.visible = screen == "title"
	_readout_t -= delta
	var readout_due := _readout_t <= 0.0
	if readout_due:
		_readout_t = 0.25  # the readout's text is rebuilt four times a second, not every frame
	if _input_health != null and _input_health.visible and readout_due:
		_input_health.text = "INPUT (F2 hides)   log: %s
%s" % [ProjectSettings.globalize_path(Players.LOG_PATH), Players.health()]
	if _pad_corner != null:
		# Only with the F2 input readout open (the UI pass, 1e: it was on every menu).
		_pad_corner.visible = screen not in ["hud", "pause"] and _input_health != null and _input_health.visible
		if _pad_corner.visible and readout_due:
			_pad_corner.text = pad_nav.readout()
	if _pad_readout != null and screen == "controls" and readout_due:
		var hint := ""
		if pad_nav.last_pad < 0 and not Input.get_connected_joypads().is_empty():
			hint = "
A pad is connected but nothing has arrived. If pressing changes nothing here, something outside the game (Steam Input's desktop layout, or another app) is holding the pad: try closing Steam, or add the game to Steam and launch it from there."
		_pad_readout.text = pad_nav.readout() + hint


func _build_dev_indicator() -> void:
	var overlay := CanvasLayer.new()
	overlay.layer = 100
	_rope_button = Button.new()
	_rope_button.text = "ROPE ROOM   [F6]"
	_rope_button.position = Vector2(16, 14)
	_rope_button.focus_mode = Control.FOCUS_NONE
	_rope_button.visible = false
	_rope_button.add_theme_font_override("font", load(LuchaKit.TITLE_FONT))
	_rope_button.add_theme_font_size_override("font_size", 22)
	for state in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = LuchaKit.RED if state == "normal" else Color("#E22E37")
		style.border_color = LuchaKit.GOLD
		style.set_border_width_all(3)
		style.set_corner_radius_all(10)
		style.content_margin_left = 14
		style.content_margin_right = 14
		style.content_margin_top = 6
		style.content_margin_bottom = 6
		style.shadow_color = Color.BLACK
		style.shadow_size = 2
		_rope_button.add_theme_stylebox_override(state, style)
	_rope_button.pressed.connect(_start_rope_room)
	overlay.add_child(_rope_button)
	add_child(overlay)
	_dev_label = Label.new()
	_dev_label.text = "DEV MODE"
	_dev_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dev_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dev_label.add_theme_color_override("font_color", Color("ff2020"))
	_dev_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_dev_label.add_theme_constant_override("outline_size", 4)
	_dev_label.add_theme_font_size_override("font_size", 24)
	overlay.add_child(_dev_label)
	_dev_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_dev_label.offset_top = -40
	_dev_label.offset_bottom = -8
	_dev_label.visible = dev_mode


func _can_test_rope() -> bool:
	return dev_mode and Net.tools_allowed() and screen == "title" and game.phase == "idle" and not Net.online and not _wiping

func _start_rope_room() -> void:
	if not _can_test_rope(): return
	_rope_button.hide()
	var room := RopeRoom.new()
	world.add_child(room)
	room.setup(game)
	game.peak = room
	_start_peak()

func _input(event: InputEvent) -> void:
	if not Net.tools_allowed(): return
	if screen == "lobby" and lucha.online.chat.visible: return
	if not event is InputEventKey or not event.pressed or event.echo: return
	var key: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
	if key == KEY_F4:
		dev_mode = not dev_mode
		_dev_label.visible = dev_mode
		if game.peak != null: game.peak.dev_warp = dev_mode
		if not dev_mode: close_dev_results()
		get_viewport().set_input_as_handled()
		return
	if not dev_mode or not _rebind_wait.is_empty(): return
	if key == KEY_F6 and _can_test_rope():
		get_viewport().set_input_as_handled()
		_start_rope_room()
		return
	if key == KEY_KP_MULTIPLY and screen in ["hud","pause"]:
		if game.is_host(): game.add_dev_network_npc()
		get_viewport().set_input_as_handled()
		return
	if not game.practice or game.peak_on or Net.online: return
	if screen not in ["hud", "pause", "practice_ai", "results"]: return
	if screen == "results" and not _dev_results_preview: return
	if key == KEY_KP_ENTER:
		if not close_dev_results(): _open_dev_results()
		get_viewport().set_input_as_handled()
	elif key == KEY_KP_ADD:
		_grant_practice_dev_xp()
		get_viewport().set_input_as_handled()


func _dev_progression_path() -> String:
	return dev_xp_save_path if not dev_xp_save_path.is_empty() else "user://practice_xp_preview.cfg"


func _grant_practice_dev_xp() -> void:
	if not Net.tools_allowed(): return
	var progression = preload("res://core/player_progression.gd")
	_dev_grant_serial += 1
	var receipt: Dictionary = progression.grant("dev:%s:%s:%s" % [Time.get_unix_time_from_system(), Time.get_ticks_usec(), _dev_grant_serial], 4500, _dev_progression_path())
	if not receipt.ok:
		_show_net_notice("XP save failed")
		return
	var after := int(receipt.total)
	var before := after - int(receipt.awarded)
	if _dev_results_preview: before = mini(before, int(lucha.menus.results.xp_panel.belt._shown_total))
	var rows := {}
	var pending := after - before - int(receipt.awarded)
	if pending > 0: rows["PENDING XP"] = pending
	var remaining := int(receipt.awarded)
	for reward in range(1, 4):
		var burst := mini(1500, remaining)
		rows["DEV REWARD %d" % reward] = burst
		remaining -= burst
	_dev_payout = {"match_id":"dev-preview-%d" % _dev_grant_serial, "before_total":before,
		"after_total":after, "total":after-before, "awarded":after-before, "saved":true,
		"eligible":true, "rows":rows}
	lucha.xp_display.settle_total(after)
	if _dev_results_preview:
		game.results.local_xp = _dev_payout
		lucha.menus.results.xp_panel.show_payout(_dev_payout)
	else:
		_show_net_notice("+%s XP - Numpad Enter: XP results" % progression.number(int(receipt.awarded)))


func _open_dev_results() -> void:
	if not Net.tools_allowed(): return
	var notices := find_child("RewardNotices", true, false)
	if notices != null:
		notices.clear_xp()
	_dev_previous_results = game.results.duplicate(true)
	_dev_results_preview = true
	if _dev_payout.is_empty():
		var saved: Dictionary = preload("res://core/player_progression.gd").read_save(_dev_progression_path())
		_dev_payout = {"match_id":"dev-preview-current", "before_total":int(saved.total),
			"after_total":int(saved.total), "total":0, "awarded":0, "saved":saved.ok, "eligible":true, "rows":{}}
	game.results = {"winner":-1, "best":{}, "tower":game.tower.size(), "top":game.tower_peak().y, "local_xp":_dev_payout}
	lucha.menus.results.process_mode = Node.PROCESS_MODE_ALWAYS
	show_screen("results")
	get_tree().paused = true


func close_dev_results() -> bool:
	if not _dev_results_preview: return false
	_dev_results_preview = false
	game.results = _dev_previous_results
	get_tree().paused = false
	show_screen("hud")
	lucha.menus.results.process_mode = Node.PROCESS_MODE_INHERIT
	return true


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F1 and Net.tools_allowed() and feel_panel != null:
		feel_panel.visible = not feel_panel.visible
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F2 and _input_health != null and Net.tools_allowed():
		_input_health.visible = not _input_health.visible
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE 			and _rebind_wait.is_empty() and screen not in ["hud", "pause"]:
		_back()
	if event is InputEventKey and event.pressed and not event.echo and pad_nav != null 			and event.physical_keycode in [KEY_UP, KEY_DOWN, KEY_TAB]:
		pad_nav.ensure_focus()
	if not _rebind_wait.is_empty():
		_capture_bind(event)
	# THE PEAK'S WARP KEYS (dev): F4 arms them; [ and ] step through the challenges. A
	# warped run is never saved over the real climb.
	if game.peak_on and game.peak != null and event is InputEventKey and event.pressed and not event.echo:
		if dev_mode and Net.tools_allowed() and not game.peak is RopeRoom and event.physical_keycode in [KEY_BRACKETLEFT, KEY_BRACKETRIGHT]:
			var where: String = game.peak.warp("", -1 if event.physical_keycode == KEY_BRACKETLEFT else 1)
			if where != "":
				_on_announce(where, false)


# ---------------------------------------------------------------- the Peak of DeGayo (the solo climb)

## THE STAR WIPE INTO THE CLIMB (Parker 11-20: "When you press the solo the peak button, I want the screen to
## star swipe inwards ... then star swipe back out to the peak start, instead of the game just freezing while
## it loads ... with the little in and out swipe noise"). The menu closes into a shrinking, turning star with
## its swoosh; once the screen is black the climb is built behind it (the old freeze, now hidden); then the
## star opens back out on the station with its swoosh back. shaders/star_wipe.gdshader draws it, on a layer
## over everything; the sounds are tools/make_star_wipe_sfx.py's. (`--peak` and the tests start it directly.)
const WIPE_IN_S := 0.55
const WIPE_OUT_S := 0.6
const WIPE_SPIN := 1.1  # radians the star turns as it closes (and back as it opens)
var _wipe: ColorRect
var _wiping := false
## Shared controller guide above the closed transition.
var _loading: Control


func _ensure_wipe() -> void:
	if _wipe != null:
		return
	var layer := CanvasLayer.new()
	layer.layer = 128  # (over the HUD and the dev label's 100)
	add_child(layer)
	_wipe = ColorRect.new()
	_wipe.set_anchors_preset(Control.PRESET_FULL_RECT)
	_wipe.mouse_filter = Control.MOUSE_FILTER_STOP  # (nothing under it is pressed while it runs)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/star_wipe.gdshader")
	_wipe.material = mat
	layer.add_child(_wipe)
	_loading = preload("res://ui/loading_screen.gd").new()
	_loading.visible = false
	layer.add_child(_loading)


## A five-pointed star's outline, its points `r` from the middle, one point up.
static func _star_points(r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + TAU * i / 10.0
		pts.append(Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.45))
	return pts


## Full-screen guide fades with the closed transition.
func _loading_show(alpha: float) -> void:
	if _loading == null:
		return
	_loading.visible = alpha > 0.01
	_loading.modulate.a = alpha


func _tick_loading(_delta: float) -> void:
	pass


## Close the star, run `work` on the black, wait until `ready` (if given) says the new scene is
## settled, then open the star on it. The controls guide shows while it is shut.
func _wipe_through(work: Callable, ready := Callable(), settle := 0.0) -> void:
	if _wiping:
		return
	_wiping = true
	_ensure_wipe()
	_loading.set_progress(0.0, "Preparing game…")
	var vs := get_viewport().get_visible_rect().size
	(_wipe.material as ShaderMaterial).set_shader_parameter("aspect", vs.x / maxf(1.0, vs.y))
	_wipe_set(1.0)
	_wipe.visible = true
	Sound.play("star_wipe_in", -3.0)
	await _wipe_tween(1.0, 0.0, WIPE_IN_S, Tween.EASE_IN_OUT)
	# The card's set is built here, on the full black, where a long frame can't be seen; it draws two frames
	# unseen (its first is the long one), then fades up.
	_loading_show(0.02)
	_loading.begin_load()
	await get_tree().process_frame
	await get_tree().process_frame
	var up := create_tween()
	up.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	up.tween_method(_loading_show, 0.02, 1.0, 0.2)
	await up.finished
	await work.call()  # Loading yields frames so the controls guide remains responsive.
	_loading.set_progress(0.9, "Getting ready…")
	if ready.is_valid():
		for i in 900:
			await get_tree().process_frame
			if ready.call():
				break
	if settle > 0.0:
		await _settle_peak(settle)
	await _loading.finish_load()
	for i in 3:
		await get_tree().process_frame
	Sound.play("star_wipe_out", -3.0)
	await _wipe_tween(0.0, 1.0, WIPE_OUT_S, Tween.EASE_OUT)
	_loading_show(0.0)
	_wipe.visible = false
	_wiping = false


const PEAK_SETTLE_S := 3.0
const PEAK_STABLE_MS := 750
const PEAK_MAX_EXTRA_MS := 5000


## Give the live camera and physics a quiet stretch before opening the star.
## A single long frame must not consume the warmup. Bound the wait for low-FPS devices.
func _settle_peak(seconds: float) -> void:
	var minimum := int(seconds * 1000.0)
	var start := Time.get_ticks_msec()
	var last := start
	var stable_since := start
	var frames := 0
	while true:
		await get_tree().process_frame
		var now := Time.get_ticks_msec()
		var elapsed := now - start
		frames += 1
		if now - last > 45:
			stable_since = now
			frames = 0
		last = now
		if elapsed >= minimum and frames >= 18 and now - stable_since >= PEAK_STABLE_MS:
			break
		if elapsed >= minimum + PEAK_MAX_EXTRA_MS:
			break
		var progress := 0.9 + 0.07 * minf(1.0, float(elapsed) / minimum)
		progress += 0.02 * maxf(0.0, float(elapsed - minimum) / PEAK_MAX_EXTRA_MS)
		_loading.set_progress(progress, "Getting ready…")


## Packaged regression follows the real menu path, unlike the direct --peak shortcut.
func _check_peak_menu_launch() -> void:
	if not Net.tools_allowed(): return
	await start_peak_wiped()
	if game.peak != null and is_instance_valid(game.peak.player) and not _wiping:
		print("PEAK_MENU_READY")
	else:
		push_error("Peak menu launch did not reach a live player")


func start_peak_wiped() -> void:
	# Open on the climber standing at the station: wait until he is in and settled (the camera snaps to him
	# then), as the watch scenes do, and past the climb's first hitching frames.
	# Build the mountain a slice per frame and report completed areas.
	_ensure_wipe()
	_loading.peak_mode = true
	var build := func():
		# The scene under the card isn't drawn while the mountain builds (the card has its own world): the time
		# goes to the build. It's back before the climber stands in it, so the settling still warms the view.
		get_viewport().disable_3d = true
		await game.prebuild_peak(func(value: float): _loading.set_progress(value * 0.85, "Building the climb…"))
		get_viewport().disable_3d = false
		if not _alone():
			return  # (an invite accepted while the mountain was built: we are in that lobby now, not in the climb)
		game.peak.spawn_warming = true
		_start_peak()
	await _wipe_through(build, func() -> bool:
		if not _alone():
			return true
		var pk: Peak = game.peak
		return pk != null and pk.player != null and is_instance_valid(pk.player) and pk.player.live_time > 0.4, PEAK_SETTLE_S)
	if is_instance_valid(game.peak):
		game.peak.spawn_warming = false


## LEAVING THE SOLO CLIMB, THROUGH THE STAR (Parker 11-23: "also that it shows up when you leave the solo
## mode too"): QUIT TO MENU from the Peak closes the star, puts the menu up behind it, opens on it.
func leave_peak_wiped() -> void:
	_ensure_wipe()
	_loading.peak_mode = true
	await _wipe_through(func():
		get_tree().paused = false
		if not _alone():
			return  # (into a friend's lobby behind the star: the join ended the climb)
		game.end_match()
		_to_title(""))


## Not in, nor on the way into, an online session.
func _alone() -> bool:
	return multiplayer.multiplayer_peer == null or multiplayer.multiplayer_peer is OfflineMultiplayerPeer


func _wipe_set(v: float) -> void:
	var mat := _wipe.material as ShaderMaterial
	mat.set_shader_parameter("open", v)
	mat.set_shader_parameter("spin", (1.0 - v) * WIPE_SPIN)
	# The card fades out over the first fifth of the open.
	if _loading != null and _loading.visible:
		_loading_show(clampf((0.2 - v) / 0.2, 0.0, 1.0))


func _wipe_tween(from: float, to: float, secs: float, ease_kind: Tween.EaseType) -> void:
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_method(_wipe_set, from, to, secs).set_trans(Tween.TRANS_SINE).set_ease(ease_kind)
	await tw.finished


## SOLO: THE PEAK. Picks the climb up where it was left (the pose is saved), or starts at
## the trailhead.
func _start_peak() -> void:
	Players.clear_players()
	Players.add_player(Players.ANY)
	local_mode = true
	var s := Net.settings.duplicate()
	s.mode = "peak"
	s.stage = "plaza"
	s.practice_npc = false
	_peak_over_t = 0.0
	game.host_start(s, [{"pid": 0, "name": Players.slots[0].name, "random": Players.slots[0].get("random", false), "tint": Players.slots[0].tint, "peer": 1, "slot": 0, "appearance": Wardrobe.for_slot(0)}])
	if game.peak != null and dev_mode and Net.tools_allowed(): game.peak.dev_warp = true
	if game.peak != null and not game.peak is RopeRoom and not _peak_wired:
		_peak_wired = true
		game.peak.area_entered.connect(_on_peak_area)
		game.peak.fell.connect(_on_peak_fell)
		game.peak.milestone.connect(_on_peak_milestone)
		game.peak.achieved.connect(_on_peak_achieved)
		game.peak.summit.connect(_on_peak_summit)
		game.peak.found.connect(_peak_won)
		if ResourceLoader.exists("res://ui3d/peak_hud.gd") and lucha != null:
			_peak_hud = load("res://ui3d/peak_hud.gd").call("make", lucha)
			_peak_hud.connect("summit_closed", func() -> void:
				if game.peak != null and game.peak.ceremony != null:
					game.peak.ceremony.land())
			_peak_hud.set("falls_seen", game.peak.falls)  # (the fall receipts' serial carries on from the save)
	show_screen("hud")
	if game.peak != null and not game.peak is RopeRoom:
		_peak_won.call_deferred("a0")


## WHAT THE CLIMB GIVES YOU (core/peak_unlocks.gd): each place's lock-in the first time you stand in it. A warped run
## (dev mode) wins nothing.
func _peak_won(place: String) -> void:
	if game.peak == null or game.peak.dev_warp or not Wardrobe.unlocks.earn(place):
		return
	var effect: String = Wardrobe.unlocks.REWARDS[place][0]
	if effect == "":
		return  # (nothing to win here yet; the place is saved all the same)
	_peak_reward(str(Wardrobe.EFFECT_NAMES[Wardrobe.EFFECTS.find(effect)]), 3)


func _peak_reward(reward: String, rarity: int) -> void:
	var notice := find_child("RewardNotices", true, false)
	if notice != null:
		notice.enqueue(reward, rarity, "", "NEW LOCK-IN" if rarity < 4 else "NEW IN CUSTOMIZE")
	Sound.play("lock", -2.0)


func _on_peak_area(id: String, area_name: String, number: int) -> void:
	_peak_won(id)
	if _peak_hud != null:
		_peak_hud.call("show_area", area_name, number)
	else:
		_on_announce(area_name.to_upper(), true)


func _on_peak_fell(metres: float) -> void:
	if _peak_hud != null:
		_peak_hud.call("fell", metres, game.peak != null and game.peak.fell_ride)
	else:
		_on_announce("%d m down" % int(metres), false)


func _on_peak_milestone(metres: int) -> void:
	if _peak_hud != null:
		_peak_hud.call("milestone", metres)
	else:
		_on_announce("%d m!" % metres, false)


func _on_peak_achieved(_id: String, title: String) -> void:
	if _peak_hud != null and _peak_hud.has_method("achievement"):
		_peak_hud.call("achievement", title)
	else:
		_on_announce(title.to_upper(), true)


func _on_peak_summit(time_s: float, falls: int, best_s: float) -> void:
	if game.peak != null and game.peak.summits == 1 and not game.peak.dev_warp:
		_peak_reward("Top Dog Belt", 4)
	# (note 101: the belt ceremony plays first, then the card)
	if game.peak != null and game.peak.ceremony != null:
		var cer: PeakCeremony = game.peak.ceremony
		cer.done.connect(_peak_summit_card.bind(time_s, falls, best_s), CONNECT_ONE_SHOT)
		return
	_peak_summit_card(time_s, falls, best_s)


func _peak_summit_card(time_s: float, falls: int, best_s: float) -> void:
	_peak_over_t = 0.001
	if game.peak != null:
		game.peak.audio.card_fanfare()
	if lucha != null:
		lucha.confetti(true)
	if _peak_hud != null:
		_peak_hud.call("summit", time_s, falls, best_s)
	else:
		_on_announce("TOP DOG!  %s, %d falls" % [_clock_text(time_s), falls], true)


## THE TOUR (dev): -- --peak --peaktour=DIR[,ID,ID...] stands the climber at every
## challenge's start in turn (or just the ones named, or an area's with "a3"), lets the
## scene settle, and saves the window to DIR/<id>.png. Then it quits.
func _peak_tour(spec: String) -> void:
	if not Net.tools_allowed(): return
	var parts := spec.split(",")
	var dir := parts[0]
	DirAccess.make_dir_recursive_absolute(dir)
	for i in 400:
		await get_tree().process_frame
		if game.peak != null and game.peak.player != null and game.peak.player.live_time > 0.4:
			break
	var peak: Peak = game.peak
	if peak == null:
		get_tree().quit(1)
		return
	peak.dev_warp = true
	for c in peak.challenges:
		var id := str(c.id)
		if parts.size() > 1:
			var want := false
			for k in range(1, parts.size()):
				want = want or id == parts[k] or (parts[k].begins_with("a") and str(c.area) == parts[k])
			if not want:
				continue
		peak.warp(id)
		for i in 110:
			await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		img.save_png(dir.path_join(id.replace(".", "_") + ".png"))
		print("TOUR ", id, " ", c.name, " at ", c.anchor)
	get_tree().quit(0)


static func _clock_text(seconds: float) -> String:
	var t := int(seconds)
	return "%d:%02d:%02d" % [t / 3600, (t / 60) % 60, t % 60]


var _peak_over_armed := -10.0


func peak_over_asking() -> bool:
	return Time.get_ticks_msec() / 1000.0 - _peak_over_armed <= 5.0


## START OVER, from the pause menu: asked twice, since it throws the climb away.
func _peak_start_over() -> void:
	if game.peak is RopeRoom:
		game.peak.rescue()
		_toggle_pause()
		return
	var now := Time.get_ticks_msec() / 1000.0
	if not peak_over_asking():
		_peak_over_armed = now
		lucha.ask_start_over()  # (the belt itself asks: the words it used to print were on the old flat banner, never seen)
		get_tree().create_timer(5.05).timeout.connect(func() -> void:
			if screen == "pause":
				lucha.ask_start_over())
		return
	_peak_over_armed = -10.0
	get_tree().paused = false
	paused = false
	game.end_match()
	game.peak.reset_run()
	if _peak_hud != null:
		# (the code review, 12-17: the fall receipt's number and "longest yet" carried on from the run before)
		_peak_hud.set("falls_seen", 0)
		_peak_hud.set("longest_fall", 0.0)
		(_peak_hud.get("_line_i") as Dictionary).clear()
	start_peak_wiped()


## THE PEAK'S CAMERA STAYS CLOSE (Parker 11-12: "the camera in general is wayyyy to backed
## out and the character is too high up on it"). The course's 111 camera zones were written
## to "show the drop": 101 of them ask for more than 11 m of view (up to 28) and 60 aim
## more than a metre below the climber. One rule over all of them, here, instead of
## re-authoring each: a zone may pull back only to PEAK_CAM_HALF_MAX and look below the
## climber only by PEAK_CAM_DOWN_MAX. A zone cut down keeps its lean in proportion (a lean
## of 10 m written for a 28 m view would put the climber off a view of 11). Standing in no
## zone (half 4.2) and the step back while falling or flying are as they were.
## FIRST-TRY NUMBERS, Parker's to change.
const PEAK_CAM_HALF_MAX := 5.5  # metres above and below the middle: 11 m of view at most
const PEAK_CAM_DOWN_MAX := 1.0  # metres the view may be aimed below the climber
const PEAK_ZOOM_RATE := 9.0  # 1/s: the zoom is there in about a third of a second
const PEAK_LOOK_REACH := 0.85  # of the way from the middle of the screen to its edge
const PEAK_LOOK_OUT := 9.0  # 1/s: easing out to where the stick points
const PEAK_LOOK_BACK := 12.0  # 1/s: gliding back when it is let go (about a quarter second)
const PEAK_LOOK_MOUSE := 0.35  # of the window's height: the mouse travel that is a full look
var _peak_cam_base := Vector3.ZERO  # the follow camera, before the look and the zoom
var _peak_zoom := 0.0  # 0..1, eased
var _peak_pan := Vector2.ZERO  # -1..1 each way, eased
var _peak_pan_mouse := Vector2.ZERO  # the mouse's share of it, while Alt is down
var _peak_mouse_last := Vector2.ZERO
var _peak_alt := false
var _peak_alt_at := Vector2.ZERO  # where the pointer was when Alt went down
var _peak_mouse_held := false  # the mouse is the camera's: it aims no limb
# THE FOLLOW, SMOOTH (Parker 11-19: "when on the minecart and some other times when moving, the
# whole world is super weirdly shaky ... the camera does not feel smooth at these parts. It's
# nauseating"). The climber moves on the physics tick (120 a second) and the screen draws at its
# own rate, so the follow read a position that jumped in uneven steps between frames, and led
# the climber by the chest's raw velocity, which rattles from tick to tick (the cart's wheels on
# the rails, every contact): the lead, the follow's speed and the step back while flying all
# shook with it, and the whole world shook on screen. Now both are sampled on the tick
# (_physics_process): the position is drawn between the last two ticks by how far into the next
# the frame falls (Engine's interpolation fraction), and the velocity is eased over
# PEAK_CAM_V_EASE.
const PEAK_CAM_V_EASE := 0.2  # s
var _cam_com_prev := Vector2.INF
var _cam_com_now := Vector2.INF
var _cam_v := Vector2.ZERO
var _cam_shake_t := 0.0


## Where the climber is, in the course's metres (for the long jumps' tool tip).
func alt_at(peak: Peak) -> Vector2:
	return peak.player_at()


## The zoom bind of a player's slot, as the Controls board names it: the pad's when they
## play on a pad, the keyboard's otherwise. THE DEVICE YOU'RE USING (note 183): a solo slot is ANY (every device
## drives it), so the device is the one that last sent input (Players.effective_device), not the slot's.
func _zoom_bind(slot: int) -> Dictionary:
	var scheme := "kbm" if Players.effective_device(slot) == Players.KBM else "pad"
	for b in Players.binds[scheme].get("zoom", []):
		if not (b as Dictionary).is_empty():
			return b
	return {}


func _zoom_bind_name(slot: int) -> String:
	var b := _zoom_bind(slot)
	return Players.bind_label(b) if not b.is_empty() else "the zoom button"


## The zoom bind's picture (Glyphs), or its name where it has none.
func _zoom_bind_glyph(slot: int) -> Variant:
	var tex := Glyphs.texture_for(_zoom_bind(slot))
	return tex if tex != null else _zoom_bind_name(slot)


## THE ZOOM TIP'S TIME (note 183, Parker 11-28: "also make it only show for 5 seconds"): it shows ZOOM_TIP_S each time
## you arrive at a long jump, then goes; it comes back at a jump only after you've been ZOOM_TIP_AWAY_M from where
## it last showed.
const ZOOM_TIP_S := 5.0
const ZOOM_TIP_AWAY_M := 10.0
var _zoom_tip_armed := true
var _zoom_tip_at := Vector2.INF
var _zoom_tip_left := 0.0


func _physics_process(delta: float) -> void:
	var peak: Peak = game.peak if game != null and game.peak_on else null
	if peak == null or peak.player == null or not is_instance_valid(peak.player):
		_cam_com_now = Vector2.INF
		return
	var com := peak.player.centre_of_mass()
	var fresh := _cam_com_now == Vector2.INF or com.distance_to(_cam_com_now) > 20.0  # (the first tick, or a warp)
	_cam_com_prev = com if fresh else _cam_com_now
	_cam_com_now = com
	var chest: RigidBody3D = peak.player.bodies.get("chest")
	var raw := Vector2(chest.linear_velocity.x, chest.linear_velocity.y) if chest != null else Vector2.ZERO
	_cam_v = raw if fresh else _cam_v.lerp(raw, 1.0 - exp(-delta / PEAK_CAM_V_EASE))


func _peak_camera(delta: float) -> void:
	var peak: Peak = game.peak
	line_bar.visible = false
	if peak.player == null or not is_instance_valid(peak.player):
		return
	if peak is RopeRoom:
		peak.frame_room(cam)
		return
	var fr: Array = peak.cam_frame()
	var half := float(fr[0])
	var bias: Vector2 = fr[1]
	var cap := PEAK_CAM_HALF_MAX
	if fr.size() > 3 and float(fr[3]) > 0.0:
		cap = float(fr[3])  # (a spot's own close cap: the summit's leap, whose target is 20 m off)
	if half > cap:
		bias *= cap / half
		half = cap
	bias.y = maxf(bias.y, -PEAK_CAM_DOWN_MAX)
	var cut: bool = peak.zones.cam_cut
	peak.zones.cam_cut = false  # (a pipe moved the climber while unseen, notes 159 and 202: cut there)
	if cut:
		_cam_com_prev = _cam_com_now
	var com := peak.player.centre_of_mass()
	var v := _cam_v
	if _cam_com_now != Vector2.INF:
		com = _cam_com_prev.lerp(_cam_com_now, clampf(Engine.get_physics_interpolation_fraction(), 0.0, 1.0))
	else:
		var chest: RigidBody3D = peak.player.bodies.get("chest")
		v = Vector2(chest.linear_velocity.x, chest.linear_velocity.y) if chest != null else Vector2.ZERO
	var loose := 0.0 if peak.player.is_attached() else 1.0
	half += clampf((v.length() - 5.0) * 0.35, 0.0, 6.0) * loose  # falling and flying: step back
	var vs := get_viewport().get_visible_rect().size
	var aspect := vs.x / maxf(1.0, vs.y)
	half = maxf(half, 4.0 / maxf(aspect, 0.5) * 1.2)  # a narrow window still shows 4.8 m across
	var tan_half := tan(deg_to_rad(cam.fov * 0.5))
	var dist := half / tan_half
	var lead := Vector2(clampf(v.x * 0.3, -3.0, 3.0), clampf(v.y * 0.35, -half * 0.45, 2.0))
	_cam_target = Vector3(com.x + bias.x + lead.x, com.y + bias.y + lead.y + half * 0.08, dist)
	if peak.ceremony != null:  # (note 101: close on him and the belt while he turns and rises)
		_cam_target = peak.ceremony.cam_at(tan_half)
	var rate := 3.2 + v.length() * 0.35
	# THE FOLLOW is what it was, kept in its own place (_peak_cam_base): the look-around and
	# the zoom are laid over it, so neither is slowed by the follow's own easing.
	if cut or _peak_cam_base == Vector3.ZERO or _peak_cam_base.distance_to(_cam_target) > 60.0:
		_peak_cam_base = _cam_target  # (a warp, or the first frame)
	_peak_cam_base = Vector3(
		lerpf(_peak_cam_base.x, _cam_target.x, 1.0 - exp(-delta * rate)),
		lerpf(_peak_cam_base.y, _cam_target.y, 1.0 - exp(-delta * rate)),
		lerpf(_peak_cam_base.z, _cam_target.z, 1.0 - exp(-delta * 2.0)))
	# HOLD TO ZOOM OUT (Parker 11-12: "make holding L on controller zoom the camera out and
	# make it holding shift on keyboard and mouse"; "left trigger"). Held, the camera pulls
	# back over a third of a second to the frame this spot's author drew for it (the launch,
	# the landing and the fall below: the frame the close camera no longer uses), or to
	# twice the view where nobody drew one. Let go and it comes back.
	var slot := 0
	var drv = peak.player.driver
	if drv != null and "slot" in drv:
		slot = int(drv.slot)
	var live := screen == "hud"
	var zoom_want := 1.0 if live and Players.zoom_held(slot) else 0.0
	_peak_zoom = lerpf(_peak_zoom, zoom_want, 1.0 - exp(-delta * PEAK_ZOOM_RATE))
	if absf(_peak_zoom - zoom_want) < 0.002:
		_peak_zoom = zoom_want
	# (Anywhere, Parker 11-19: "make sure holding L trigger can zoom out the camera whenever you
	# want, not only on the designated parts". Where a spot's author drew a frame no wider than
	# the close camera, holding it widened nothing; now it is always at least twice the view.)
	var wide_half := maxf(float(fr[0]) if bool(fr[2]) else 0.0, half * 2.0)
	var wide_bias: Vector2 = fr[1]
	var z := smoothstep(0.0, 1.0, _peak_zoom)
	var half_now := lerpf(_peak_cam_base.z * tan_half, wide_half, z)
	var shift := (wide_bias - bias) * z + Vector2(0.0, (wide_half - half) * 0.08 * z)
	# LOOK AROUND (Parker 11-12: "make the right stick let you control the camera a bit ...
	# it returns to normal when you let go of it. Make it holding alt and useing the mouse
	# on mouse and keyboard"). The right stick slides the view, further the harder it is
	# pushed, up to PEAK_LOOK_REACH of the way to the screen's edge, so the climber is
	# still in view on the far side. With Alt held the mouse does the same, and aims no
	# limb until the view is back (a held limb keeps its pose; the pointer is put back
	# where it was when Alt went down, so the limb is not thrown when aiming resumes).
	var want := Players.look_stick(slot) if live else Vector2.ZERO
	var mouse := get_viewport().get_mouse_position()
	var alt := live and Players.look_held(slot)
	if alt:
		if not _peak_alt:
			_peak_alt = true
			_peak_alt_at = mouse
			_peak_pan_mouse = Vector2.ZERO
		else:
			_peak_pan_mouse += Vector2(mouse.x - _peak_mouse_last.x, _peak_mouse_last.y - mouse.y) / maxf(1.0, vs.y * PEAK_LOOK_MOUSE)
			_peak_pan_mouse = Vector2(clampf(_peak_pan_mouse.x, -1.0, 1.0), clampf(_peak_pan_mouse.y, -1.0, 1.0))
		want += _peak_pan_mouse
	elif _peak_alt:
		_peak_alt = false
		_peak_pan_mouse = Vector2.ZERO
		Input.warp_mouse(_peak_alt_at)
		mouse = _peak_alt_at
	_peak_mouse_last = mouse
	want = Vector2(clampf(want.x, -1.0, 1.0), clampf(want.y, -1.0, 1.0))
	var look_rate := PEAK_LOOK_BACK if want.length() < _peak_pan.length() else PEAK_LOOK_OUT
	_peak_pan = _peak_pan.lerp(want, 1.0 - exp(-delta * look_rate))
	if (_peak_pan - want).length() < 0.003:
		_peak_pan = want
	_peak_mouse_held = alt or (_peak_mouse_held and _peak_pan.length() > 0.02)
	Players.mouse_aim_off = _peak_mouse_held
	var look_off := Vector2(_peak_pan.x * half_now * aspect, _peak_pan.y * half_now) * PEAK_LOOK_REACH
	cam.position = Vector3(_peak_cam_base.x + shift.x + look_off.x, _peak_cam_base.y + shift.y + look_off.y, half_now / tan_half)
	if peak.cam_kick > 0.001:
		# a hard landing jolts the view (the cart's hop, note 73; the end of the line's slam), the
		# way cam_kick_dir says, with a quick wobble that dies with it (a smooth one: the old
		# random jump every frame was a judder of its own)
		_cam_shake_t += delta
		var d: Vector2 = peak.cam_kick_dir
		var wob := Vector2(sin(_cam_shake_t * 43.0) * 0.35, sin(_cam_shake_t * 57.0 + 1.3) * 0.2)
		cam.position += Vector3(d.x + wob.x, d.y + wob.y, 0.0) * peak.cam_kick
		peak.cam_kick *= exp(-delta * 9.0)
	else:
		_cam_shake_t = 0.0
		peak.cam_kick_dir = Vector2(0.0, -1.0)
	cam.look_at(Vector3(cam.position.x, cam.position.y, 0.0), Vector3.UP)


## The mountain's light, its sound and its HUD, every frame; and the world's own light
## given back when the climb is left.
func _tick_peak(delta: float) -> void:
	var on: bool = game.peak_on and game.peak != null and not game.peak is RopeRoom
	if _peak_label == null:
		_peak_label = Label.new()
		_peak_label.add_theme_font_size_override("font_size", 40)
		_peak_label.add_theme_color_override("font_color", Color("#FFF2CC"))
		_peak_label.add_theme_color_override("font_outline_color", Color("#201008"))
		_peak_label.add_theme_constant_override("outline_size", 10)
		_peak_label.position = Vector2(28, 20)
		_peak_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui.add_child(_peak_label)
	_peak_label.visible = on and _peak_hud == null and screen in ["hud", "pause"]
	# THE CLIMB'S CLOCK (Parker 11-12: "the timer should be visible in the upper right of the
	# screen during the climb").
	if _peak_clock == null:
		_peak_clock = Label.new()
		if ResourceLoader.exists(LuchaKit.TITLE_FONT):
			_peak_clock.add_theme_font_override("font", load(LuchaKit.TITLE_FONT))
		_peak_clock.add_theme_font_size_override("font_size", 46)
		_peak_clock.add_theme_color_override("font_color", Color("#FFF2CC"))
		_peak_clock.add_theme_color_override("font_outline_color", Color("#201008"))
		_peak_clock.add_theme_constant_override("outline_size", 12)
		_peak_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_peak_clock.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		_peak_clock.offset_left = -360.0
		_peak_clock.offset_right = -30.0
		_peak_clock.offset_top = 18.0
		_peak_clock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui.add_child(_peak_clock)
	_peak_clock.visible = on and screen in ["hud", "pause"]
	if on:
		var secs := int(game.peak.time_s)
		_peak_clock.text = ("%d:%02d:%02d" % [secs / 3600, (secs / 60) % 60, secs % 60]) if secs >= 3600 else ("%d:%02d" % [secs / 60, secs % 60])
	if on != _peak_model_hidden:
		# The model Peak behind the town steps aside while you're on the real one, and
		# flies the flag once the bell has been rung.
		_peak_model_hidden = on
		PlazaMountains.peak_shown(not on)
		PlazaMountains.peak_flag(Peak.summited())
	# THE TOWN STAYS AT THE TRAILHEAD (Parker 11-12, a frame of a climber's body cut off at
	# a tan line in the mine: "this sorta thing happens a lot"). The plaza's land runs to
	# the horizon at the trailhead's height, so inside the mountain it sliced through
	# every view near 0 m and hid whatever was under it. Once the cart is in the tunnel,
	# or the climber is above the town, the plaza and its clouds are not drawn.
	var away := game.peak is RopeRoom
	if on and game.peak.player != null and is_instance_valid(game.peak.player):
		var at: Vector2 = game.peak.player_at()
		away = at.x < -34.0 or at.y > 30.0
	if away != _peak_plaza_hidden:
		_peak_plaza_hidden = away
		for node_name in ["Plaza", "SwirlSky"]:
			var n := world.get_node_or_null(node_name) as Node3D
			if n != null:
				n.visible = not away
	if game.peak is RopeRoom and not get_tree().paused:
		game.peak.frame(delta, cam)
	if not on:
		_peak_cam_base = Vector3.ZERO  # (the climb's camera starts afresh next time)
		_peak_zoom = 0.0
		_peak_pan = Vector2.ZERO
		_peak_alt = false
		if _peak_mouse_held:
			_peak_mouse_held = false
			Players.mouse_aim_off = false
		if _peak_look_on:
			_peak_look_on = false
			_peak_look_key = []
			_world_sky.sky_top_color = Color("#1E6BFF")
			_world_sky.sky_horizon_color = Color("#8FD0FF")
			_world_sky.ground_horizon_color = Color("#8FD0FF")
			_world_sky.ground_bottom_color = Color("#1E5FD0")
			_world_env.ambient_light_color = Color(0.85, 0.845, 0.853)
			_world_env.ambient_light_sky_contribution = 0.5
			_world_sun.light_energy = 1.25
			_world_sun.shadow_opacity = 1.0
			if _peak_hud != null:
				_peak_hud.visible = false
		return
	var peak: Peak = game.peak
	if not get_tree().paused:
		peak.frame(delta, cam)
	_peak_look_on = true
	var look: Dictionary = peak.look()
	var sky: Color = look.sky
	# (the code review, 12-17: written only when the look has changed. Every sky colour write has the engine redraw the
	# sky's light map, and these went out every frame of the climb.)
	var look_key := [sky, look.amb, look.sun, look.inside]
	if look_key != _peak_look_key:
		_peak_look_key = look_key
		_world_sky.sky_top_color = sky.darkened(0.25)
		_world_sky.sky_horizon_color = sky.lightened(0.2)
		_world_sky.ground_horizon_color = sky.lightened(0.2)
		# Outside you look DOWN on the far ranges: no darker band under the horizon there.
		_world_sky.ground_bottom_color = sky.darkened(0.3).lerp(sky.lightened(0.2), 1.0 - float(look.inside))
		_world_env.ambient_light_color = look.amb
		_world_env.ambient_light_sky_contribution = lerpf(0.5, 0.0, float(look.inside))
	_world_sun.light_energy = float(look.sun)
	# INSIDE THE MOUNTAIN THE SUN CASTS NO SHADOW (Parker 11-12, of a pure black band up the
	# wall behind the temple's east balcony: "another one of those weird black spots").
	# The painted back wall was there. The black was the SUN's shadow of the rock in front,
	# thrown 5 m west and 7 m down onto it (the sun stands front-right, and shines on at a
	# third of its strength inside so the toon bands have a key light): a hard-edged shape
	# with nothing lit inside it. Caves are lit by their lanterns; outside it is as it was.
	_world_sun.shadow_opacity = clampf(1.0 - float(look.inside), 0.0, 1.0)
	var alt := peak.player_at().y if peak.player != null else 0.0
	if _peak_hud != null:
		_peak_hud.visible = screen in ["hud", "pause"]
		# (the area banner never drops across the middle of a fall: it waits for a hold)
		_peak_hud.set("holding", peak.player == null or not is_instance_valid(peak.player) or peak.player.is_attached())
		_peak_hud.call("set_altitude", alt, peak.best_m)
		_peak_hud.call("set_paused", screen == "pause", peak.time_s, peak.falls, peak.best_m)
		# (note 178: where the climber is on the screen, so the mountain and the odometer go see-through over him)
		var pieces: Array = []
		if peak.player != null and is_instance_valid(peak.player) and screen == "hud":
			for b in peak.player.bodies.values():
				pieces.append((b as Node3D).global_position)
		_peak_hud.call("set_body", pieces)
		# Note 7: at the nine long jumps, the tool tip names the player's own zoom bind; note 183: as its picture,
		# the device's own, for ZOOM_TIP_S each arrival, and not again at that jump until you've been away.
		var here := alt_at(peak)
		if peak.player != null and screen == "hud":
			if not _zoom_tip_armed and here.distance_to(_zoom_tip_at) > ZOOM_TIP_AWAY_M:
				_zoom_tip_armed = true
			if _zoom_tip_armed and peak.long_jump_near(here):
				_zoom_tip_armed = false
				_zoom_tip_at = here
				_zoom_tip_left = ZOOM_TIP_S
			_zoom_tip_left = maxf(0.0, _zoom_tip_left - delta / maxf(Engine.time_scale, 0.05))  # (seconds on the clock on the wall: a slow-motion moment doesn't stretch it)
		if float(_peak_hud.get("_ach_until")) > 0.0:
			pass  # (an achievement's card is showing)
		elif peak.player != null and screen == "hud" and _zoom_tip_left > 0.0:
			_peak_hud.call("show_tip_parts", ["Hold", _zoom_bind_glyph(peak.player.local_slot), "to widen the camera"])
		else:
			_peak_hud.call("hide_tip")
	else:
		_peak_label.text = "%d m" % int(round(alt))
		if screen == "pause":
			_peak_label.text += "\nbest %d m   %s   %d falls" % [int(peak.best_m), _clock_text(peak.time_s), peak.falls]
	if _peak_warp != "" and Net.tools_allowed() and peak.player != null and peak.player.live_time > 0.3:
		peak.dev_warp = true
		_on_announce(peak.warp(_peak_warp), false)
		_peak_warp = ""


# ---------------------------------------------------------------- camera

func results_podium_focus() -> Vector2:
	# Del Mar's results stand on the pier (Parker 11-10: "at pier"), on the deck just
	# shore-side of the base, the tower reaching out over the sea beside them.
	if game.stage != null and game.stage.delmar:
		return Vector2(game.stage.base_root.position.x - game.stage.barrel_half - 2.8, 1.5)
	return Vector2((game.stage.barrel_half if game.stage != null else 1.0) + 2.8, 1.5)


## The camera to `to`, looking `drop` below level onto the play plane; not moved at all once it has
## settled (the code review, 11-23: every frame's write moved every 3D menu hung on the camera).
func _cam_move(to: Vector3, drop: float) -> void:
	if to.distance_squared_to(cam.position) < 1e-10 and is_equal_approx(float(cam.get_meta(&"cam_drop", -1.0)), drop):
		return
	cam.position = to
	cam.set_meta(&"cam_drop", drop)
	cam.look_at(Vector3(cam.position.x, cam.position.y - drop, 0.0), Vector3.UP)


const LOCK_CAMERA_MIN_MS := 3000
var _lock_camera_until_ms := 0
var _effect_subject: Climber
var _camera_effect: Node

func follow_lock_effect(visual: Node) -> void:
	var subject := game.effect_camera_subject
	if not is_instance_valid(subject) or not is_instance_valid(visual):
		return
	if game.peak_on or (not game.practice and game.roster.size() < 2) or subject.owner_peer != game.me():
		return
	_lock_camera_until_ms = Time.get_ticks_msec() + LOCK_CAMERA_MIN_MS
	_effect_subject = subject
	_camera_effect = visual

func _current_lock_subject() -> Climber:
	if is_instance_valid(_effect_subject) and not _effect_subject.removed:
		if Time.get_ticks_msec() < _lock_camera_until_ms:
			return _effect_subject
		if is_instance_valid(_camera_effect) and not _camera_effect.is_queued_for_deletion():
			if not _camera_effect.has_method("lock_animation_active") or _camera_effect.call("lock_animation_active"):
				return _effect_subject
	_effect_subject = null
	_camera_effect = null
	return null

func _tick_camera(delta: float) -> void:
	if game.peak_on and game.peak != null and screen in ["hud", "pause", "controls", "options"]:
		_peak_camera(delta)
		return
	if screen == "lobby":
		var focus := Vector2(-5.5, 4.85)
		var viewport_size := get_viewport().get_visible_rect().size
		var aspect := viewport_size.x / maxf(1.0, viewport_size.y)
		var distance := maxf(31.0, 16.5 / (tan(deg_to_rad(cam.fov * 0.5)) * aspect))
		if not Net.is_host():
			for actor: Climber in game.live_climbers():
				if actor.owner_peer == game.me():
					focus = actor.centre_of_mass()
					distance = 9.0
					break
		_cam_move(cam.position.lerp(Vector3(focus.x, focus.y + 1.0, distance), 1.0 - exp(-delta * 3.0)), 1.0)
		line_bar.visible = false
		return
	if screen == "customize":
		cam.position = Vector3(-1.1, 2.2, 7.2)
		cam.look_at(Vector3(-1.1, 1.7, 0), Vector3.UP)
		line_bar.visible = false
		return
	if screen == "results":
		_results_elapsed += delta / Engine.time_scale
		var start := Vector2(0, 1.5)
		if game.stage != null and game.stage.delmar:
			start.x = game.stage.base_root.position.x  # the tower's foot, at the pier's end
		var end := Vector2(_results_peak.x, maxf(start.y, _results_peak.y))
		var elapsed := maxf(0.0, _results_elapsed - PODIUM_HOLD_SECONDS)
		var focus := results_podium_focus().lerp(start, smoothstep(0.0, PODIUM_SHIFT_SECONDS, elapsed))
		if elapsed >= PODIUM_SHIFT_SECONDS:
			var length := start.distance_to(end)
			var distance := (elapsed - PODIUM_SHIFT_SECONDS) * TOWER_PAN_SPEED
			var travel := 0.0
			if length > 0.001:
				var cycle := fposmod(distance, length * 2.0)
				travel = cycle if cycle <= length else 2.0 * length - cycle
			focus = start.move_toward(end, travel)
		# THE RESULTS BOARD takes the left of the screen (Parker 11-11: "the podium could be
		# more to our right, based on how the camera is looking at it", all modes): the
		# camera stands left of its subject so the podium, then the tower, sit centred in
		# the space right of the board. Its right edge is at 0.589 / aspect of the width
		# (PARTS.md J2), so the free space's centre is 0.589 x tan(fov / 2) x distance to the
		# right of the view's centre, whatever the window's shape.
		var on_tower := smoothstep(0.0, PODIUM_SHIFT_SECONDS, elapsed)
		var podium_z: float = lucha._podium.position.z if lucha != null and lucha._podium != null else 1.08
		var subject_d := 9.0 - lerpf(podium_z, 0.0, on_tower)
		var vs := get_viewport().get_visible_rect().size
		var aspect := vs.x / maxf(vs.y, 1.0)
		var centre_ndc: float = lucha.board_free_centre_ndc() if lucha != null else RESULTS_BOARD_EDGE / aspect
		var aside := centre_ndc * tan(deg_to_rad(cam.fov * 0.5)) * aspect * subject_d
		cam.position = Vector3(focus.x - aside, focus.y + 0.5, 9.0)
		cam.look_at(Vector3(cam.position.x, focus.y, 0), Vector3.UP)
		line_bar.visible = false
		return
	var live := game.live_climbers()
	# THE LAST LOCK-IN LINGERS (Game.LOCK_LINGER_S): through a pause a lock-in ended, the camera
	# frames that climber as it did in play, then the next turn takes it on.
	var own_lock := _current_lock_subject()
	var linger: Climber = own_lock if own_lock != null else game.lock_linger_climber()
	if linger != null:
		live = [linger]
	var top := 1.6
	if game.stage != null and (live.is_empty() or game.phase == "idle"):
		top = game.tower_top()
	var line_y := top if game.phase == "idle" else game.line
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	# THE FOLLOW CAMERA (Parker 11-07: "it looks at you, not at you and the whole
	# structure", as the reference game does): in play the camera frames only the
	# live climbers, close. With nobody live (menus, between turns) it frames the
	# tower top and the line as before, so the 3D menus riding the camera stay put.
	var follow := not live.is_empty() and (game.phase in ["turn", "round"] or linger != null)
	for climber: Climber in live:
		var point := climber.centre_of_mass()
		lo = lo.min(point)
		hi = hi.max(point)
	if live.is_empty():
		lo = Vector2(0, top)
		hi = lo
	var delmar: bool = game.stage != null and game.stage.delmar
	if lucha != null:
		lucha.mountains_down(delmar, delta)
	if not follow and delmar:
		# Del Mar between rounds: the pier's end and the tower.
		lo = Vector2(Stage.PIER_END - 7.0, -1.0)
		hi = Vector2(maxf(Stage.PIER_END + 3.0, game.tower_peak().x + 1.0), 4.0)
	elif not follow:
		for point in [Vector2(-2.0, maxf(0.0, line_y - 3.0)), Vector2(2.0, line_y + 0.8)]:
			lo = lo.min(point)
			hi = hi.max(point)
	if follow and (Net.online or game.practice or not _camera_shared):
		var spread := hi - lo
		var distance := maxf(spread.x / 1.6, spread.y)
		_personal_camera = not _camera_shared or distance > (13.5 if _personal_camera else 18.0)
		if _personal_camera:
			var target: Climber = null
			for candidate: Climber in live:
				if candidate != game.partner and candidate.owner_peer == game.me() and (_camera_shared or candidate.local_slot == _camera_slot):
					target = candidate
					break
			# Once locked in, follow the next active player in roster order.
			if target == null:
				var local_index := -1
				for i in game.roster.size():
					if int(game.roster[i].peer) == game.me() and (_camera_shared or int(game.roster[i].get("slot",0)) == _camera_slot):
						local_index = i
						break
				for offset in range(1, game.roster.size() + 1):
					var pid := int(game.roster[(local_index + offset) % game.roster.size()].pid)
					for candidate: Climber in live:
						if candidate.player_id == pid:
							target = candidate
							break
					if target != null:
						break
			if target != null:
				lo = target.centre_of_mass()
				hi = lo
	else:
		_personal_camera = false
	# Loot extends the chosen shared/personal view, but never triggers personal
	# camera switching itself. Include the decorative stars as well as the hitbox.
	var frame_loot := false
	if follow and linger == null and _camera_loot and is_instance_valid(game.pinata_director):
		var loot = game.pinata_director.current
		if is_instance_valid(loot) and not loot.taken:
			var loot_point := Vector2(loot.global_position.x, loot.global_position.y)
			lo = lo.min(loot_point - Vector2.ONE)
			hi = hi.max(loot_point + Vector2.ONE)
			frame_loot = true
	var bodies_lo := lo.y  # the lowest live climber (before the frame's own points)
	if follow and delmar and not _personal_camera and linger == null:
		lo = lo.min(Vector2(Stage.PIER_END - 4.0, Stage.WATER_Y - 0.4))
		hi = hi.max(Vector2(Stage.PIER_END, Stage.DECK_Y + 2.6))
	if follow:
		lo -= Vector2(1.2, 1.15)
		hi += Vector2(1.2, 1.35)
	else:
		lo -= Vector2(1.6, 1.0)
		hi += Vector2(1.6, 1.4)
	var centre := (lo + hi) * 0.5
	var aspect := 16.0 / 9.0
	if get_viewport() != null:
		var vs := get_viewport().get_visible_rect().size
		aspect = vs.x / maxf(vs.y, 1.0)
	var half_h := maxf((hi.y - lo.y) * 0.5, (hi.x - lo.x) * 0.5 / aspect)
	half_h = maxf(half_h, FOLLOW_HALF_H if follow else 3.2)
	if delmar and not _personal_camera:
		half_h = maxf(half_h, 4.0) if frame_loot else clampf(half_h, 4.0, 9.5)
	var dist := half_h / tan(deg_to_rad(_cam_fov * 0.5))
	if delmar and not _personal_camera:
		# Less sea: up by DELMAR_CAM_LIFT of the frame, never so far a climber's lowest
		# point leaves the bottom (a fall into the water is still seen going in).
		var lift := half_h * 2.0 * DELMAR_CAM_LIFT
		if follow:
			lift = clampf(bodies_lo - 1.0 - (centre.y - half_h), 0.0, lift)
		centre.y += lift
	# THE PLAZA CLAMP (Parker 11-10, the Environment Maker's plan): the camera's centre
	# stays within PLAZA_CAM_X of the ring, so a climber flung out across the 60 m floor
	# can't swing it round to the beach town (Del Mar, off to the right).
	if not delmar:
		centre.x = clampf(centre.x, -PLAZA_CAM_X, PLAZA_CAM_X)
	if frame_loot:
		# Preserve coverage after the plaza centre clamp or Del Mar's upward lift.
		half_h = maxf(half_h, maxf(centre.y - lo.y, hi.y - centre.y))
		half_h = maxf(half_h, maxf(centre.x - lo.x, hi.x - centre.x) / aspect)
		dist = half_h / tan(deg_to_rad(_cam_fov * 0.5))
	_cam_target = Vector3(centre.x, centre.y + 0.3, dist)
	_cam_move(cam.position.lerp(_cam_target, 1.0 - exp(-delta * 2.5)), 0.3)
	line_bar.position.y = lerpf(line_bar.position.y, line_y, 1.0 - exp(-delta * 8.0))
	line_bar.visible = game.phase in ["turn", "round", "between"] and not delmar  # Del Mar's line is the rope


# ---------------------------------------------------------------- HUD

func _tick_hud(delta: float) -> void:
	banner_t -= delta
	if banner:
		banner.modulate.a = clampf(banner_t, 0.0, 1.0)
	if screen != "hud" and screen != "pause":
		return
	if not hud_info.is_visible_in_tree():
		# The 3D HUD draws all of this; the flat labels are hidden. Only the countdown's
		# tick sound lives here (Parker 11-09).
		if game.phase in ["turn", "round"] and not game.practice:
			var sec := int(ceil(game.clock))
			if sec != _last_tick_s and sec <= LuchaUI.COUNTDOWN_FROM and sec >= 1:
				Sound.play("tick")
			_last_tick_s = sec
		return
	var info := ""
	match game.phase:
		"turn":
			var pid: int = game.turn_order[game.turn_i] if game.turn_i >= 0 else -1
			info = "%s climbing" % game.player_name(pid)
		"round":
			info = "Round %d: %s" % [game.round_n, game.round_matchup()]
		"between":
			info = "Get ready..."
	if game.practice:
		info += "   (Practice)"
	hud_info.text = info
	if game.phase in ["turn", "round"] and not game.practice:
		var s := int(ceil(game.clock))
		hud_clock.text = "%d" % maxi(s, 0)
		hud_clock.modulate = Color(1, 0.35, 0.3) if game.clock <= 10.0 else Color.WHITE
		# THE COUNTDOWN (Parker 11-09: "you should hear it counting down starting at 10").
		if s != _last_tick_s and s <= LuchaUI.COUNTDOWN_FROM and s >= 1:
			Sound.play("tick")
		_last_tick_s = s
	else:
		hud_clock.text = ""
	# The lock-in hint for local climbers above the line.
	var hint := ""
	for c in game.live_climbers():
		var cl: Climber = c
		if cl.owner_peer == game.me() and cl.top_height() > game.line + Game.LOCK_MARGIN and cl.touches_solid():
			hint = "Above the line! Lock in: Space / Start"
			break
	hud_hint.text = hint


func _on_spawned(c: Climber) -> void:
	c.froze.connect(func(_cl): Sound.play("thud", -6.0))


func _on_announce(text: String, big: bool) -> void:
	if banner == null:
		return
	banner.text = text
	banner.add_theme_font_size_override("font_size", 72 if big else 44)
	banner_t = 2.6 if big else 2.0
	if text.contains("locked in") or text.contains("made it"):
		Sound.play("lock")
	elif text.contains("is out"):
		Sound.play("out", -6.0)
	elif text.contains("fell off"):
		Sound.play("fall")
	elif text.contains("turn") or text.begins_with("Round"):
		Sound.play("clap")


func _set_match_pace(active: bool) -> void:
	if active and _original_hz == 0:
		_original_hz = Engine.physics_ticks_per_second
		_original_speed = Engine.time_scale
		var match_hz := maxi(1, roundi(_original_hz * MATCH_PACE))
		Engine.physics_ticks_per_second = match_hz
		Engine.time_scale = _original_speed * match_hz / _original_hz
	elif not active and _original_hz > 0:
		Engine.physics_ticks_per_second = _original_hz
		Engine.time_scale = _original_speed
		_original_hz = 0


func _exit_tree() -> void:
	_set_match_pace(false)


func _on_phase(p: String) -> void:
	if p == "idle" and _demo_active:
		_demo_active = false
		game.pinata_director.capture_only = false
		game.bot_drivers.erase(1)
	_set_match_pace(p in ["turn", "round", "between"])
	var from_pause := (screen == "controls" and (_controls_back == "pause" or (_controls_back == "options" and _options_back == "pause"))) or (screen == "options" and _options_back == "pause")
	if p in ["loading", "turn", "round", "between"] and screen not in ["hud", "pause", "practice_ai"] and not from_pause:
		show_screen("hud")


func _on_over(res: Dictionary) -> void:
	# The first owned slot earns XP for the profile that started the match.
	var owned: Array = game.roster.filter(func(r): return int(r.peer)==game.me())
	owned.sort_custom(func(a,b): return int(a.get("slot",0))<int(b.get("slot",0)))
	var payout: Dictionary = {}
	if not owned.is_empty():
		payout=res.get("xp",{}).get(int(owned[0].pid),{}).duplicate(true)
	if not payout.is_empty():
		var store = Vault.instance()
		var before_total: int=store.balance(game.progress_profile).total
		# Recheck connection at payout, including disconnects during the round.
		var account := preload("res://core/save_paths.gd").current_profile()
		store.connected=store.connected and Net.steam_ok and Steam.loggedOn() and account==game.progress_profile
		_xp_identity=""
		var receipt: Dictionary=store.grant(game.progress_profile,str(res.get("xp_match_id","")),int(payout.total))
		payout.confirmed_xp = int(store.balance(game.progress_profile).total)-int(store.balance(game.progress_profile).pending)
		payout.saved=receipt.ok
		if not receipt.ok:
			_xp_unpaid.append([game.progress_profile,str(res.get("xp_match_id","")),int(payout.total)])
		payout.awarded=int(receipt.get("awarded",0))
		payout.after_total=int(receipt.get("total",before_total))
		payout.before_total=int(payout.after_total)-int(payout.awarded)
		payout.match_id=str(res.get("xp_match_id",""))
		# Results now present the gain. Returning to the title must not tally it twice.
		if receipt.ok and not lucha.xp_display.dev_xp_enabled and game.progress_profile == store.owner:
			lucha.xp_display.refresh()
	res.local_xp=payout
	Sound.play("win")
	var w := int(res.get("winner", -1))
	var lines := []
	lines.append(("%s tops their pals!" % game.player_name(w)) if w >= 0 else "Game over")
	lines.append("")
	var best: Dictionary = res.get("best", {})
	var order := best.keys()
	order.sort_custom(func(a, b): return float(best[a]) > float(best[b]))
	for pid in order:
		lines.append("%s  -  best %.2f m" % [game.player_name(int(pid)), float(best[pid])])
	lines.append("")
	lines.append("Tower: %d climbers, %.2f m tall" % [int(res.get("tower", 0)), float(res.get("top", 0.0))])
	_results_label.text = "\n".join(lines)
	while _current_lock_subject() != null and game.phase == "over":
		await get_tree().process_frame
	if game.phase == "over":
		show_screen("results")
		Net.set_in_match(false)


# ================================================================ screens

func preview_base(choice: String) -> void:
	if game == null or game.stage == null or game.phase != "idle":
		return
	# Random is resolved by the host at match start, never by menu updates.
	if choice == "random":
		return
	game.stage.set_base(world, choice)


func show_screen(id: String) -> void:
	Players.mute_edges()  # the press that changed the screen isn't read again on the next one
	Players.play_muted = id in ["pause", "options", "controls", "practice_ai"]
	if id != "controls":
		_rebind_wait = {}  # a rebind left waiting would eat the next key in play
	if game != null and game.chair != null and (id == "results" or screen == "results"):
		game.chair.visible = id != "results"
	if _net_notice != null and screen != id: _net_notice.hide()
	screen = id
	if id == "pause":
		for button in screens.pause.get_meta("box").get_children():
			if button.has_meta("practice_ai_button"):
				button.visible = game.practice
	if id in ["local", "lobby"]:
		preview_base(str(Net.settings.get("base", "random")))
	if id == "results":
		_results_elapsed = 0.0
		_results_peak = game.tower_peak()
		_tick_camera(0.0)
	if not (game.peak_on and id in ["hud", "pause", "controls", "options"]):  # (the Peak plays its own)
		Sound.music("climb" if id in ["hud", "pause", "practice_ai"] else "title")  # the match music plays on through a pause
	for k in screens:
		screens[k].visible = k == id
	if pad_nav != null:
		pad_nav.screen_root = screens.get(id)
		pad_nav.active = id != "hud" and not (id == "lobby" and not Net.is_host())
	if id == "online":
		Net.ensure_steam()
		_sync_xp()
	# Screens the 3D front end owns: its menu shows, the flat one stays hidden.
	if lucha != null and lucha.show_screen(id):
		if screens.has(id):
			screens[id].visible = false
		if pad_nav != null and id != "online_flat":
			pad_nav.screen_root = null
	if screens.has("customize"):
		screens.customize.on_screen(id)
	paused = false
	var sc: Control = screens.get(id)
	if sc != null:
		var first := UiKit.first_focus(sc)
		if first != null:
			first.call_deferred("grab_focus")
	if id == "local":
		# Play together wants one device per player: an ANY slot from Practice goes.
		for s in range(Players.slots.size() - 1, -1, -1):
			if int(Players.slots[s].device) == Players.ANY:
				Players.remove_player(s)
		_refresh_local()
	if id == "lobby":
		_refresh_lobby()
	Sound.play("ui_open", -10.0)


func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var theme := UiKit.make_theme()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = theme
	ui.add_child(root)
	var reward_notice := preload("res://ui/pinata_reward_notice.gd").new()
	reward_notice.name="RewardNotices"
	root.add_child(reward_notice)
	reward_notice.z_index = 100
	game.xp_achievement.connect(reward_notice.enqueue_xp)
	game.match_over.connect(reward_notice.clear_xp.unbind(1))
	game.pinata_director.reward_unlocked.connect(func(reward: Dictionary):
		reward_notice.enqueue(str(reward.name), int(reward.rarity), str(reward.get("player", ""))))
	screens.title = _screen_title()
	screens.local = _screen_local()
	screens.online = _screen_online()
	screens.lobby = _screen_lobby()
	screens.hud = _screen_hud()
	screens.results = _screen_results()
	screens.pause = _screen_pause()
	screens.practice_ai = _screen_practice_ai()
	screens.controls = _screen_controls()
	screens.options = _screen_options()
	screens.customize = preload("res://ui/customization.gd").new(self)
	for k in screens:
		root.add_child(screens[k])
	banner = Label.new()
	banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	banner.position = Vector2(-700, 150)
	banner.size = Vector2(1400, 120)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_theme_font_size_override("font_size", 64)
	banner.add_theme_constant_override("outline_size", 14)
	banner.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.05))
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(banner)
	if Net.internal_build():
		feel_panel = _feel_panel()
		feel_panel.visible = false
		root.add_child(feel_panel)
		_pad_corner = Label.new()
		_pad_corner.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		_pad_corner.offset_top = -36
		_pad_corner.offset_bottom = -6
		_pad_corner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_pad_corner.add_theme_font_size_override("font_size", 18)
		_pad_corner.modulate = Color(0.85, 0.92, 1.0, 0.95)
		_pad_corner.add_theme_constant_override("outline_size", 8)  # readable on the light plaza floor
		_pad_corner.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.05))
		_pad_corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(_pad_corner)
		# F2: THE INPUT READOUT (the 11-10 input rewrite): devices, Steam's state, each
		# player's device and what it holds, the stale guard, the last log lines.
		_input_health = Label.new()
		_input_health.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		_input_health.position = Vector2(12, 90)
		_input_health.add_theme_font_size_override("font_size", 15)
		_input_health.add_theme_constant_override("outline_size", 6)
		_input_health.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.03))
		_input_health.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_input_health.visible = false
		root.add_child(_input_health)
	_lobby_wait = Label.new()
	if ResourceLoader.exists(LuchaKit.TITLE_FONT):
		_lobby_wait.add_theme_font_override("font", load(LuchaKit.TITLE_FONT))
	_lobby_wait.add_theme_font_size_override("font_size", 40)
	_lobby_wait.add_theme_color_override("font_color", Color("#FFD23F"))
	_lobby_wait.add_theme_color_override("font_outline_color", Color("#201008"))
	_lobby_wait.add_theme_constant_override("outline_size", 12)
	# BOTTOM LEFT (Parker 11-13: "move this waiting for note to the bottom left"): it was
	# under the LOBBY banner, across the church.
	_lobby_wait.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_lobby_wait.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_lobby_wait.grow_horizontal = Control.GROW_DIRECTION_END
	_lobby_wait.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_lobby_wait.offset_left = 28.0
	_lobby_wait.offset_bottom = -22.0
	_lobby_wait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lobby_wait.visible = false
	root.add_child(_lobby_wait)
	# Brief feedback for a failed host, a closed lobby, or a kick. Keep
	# the ring clear and avoid using the match announcement / sound path.
	_net_notice = Label.new()
	_net_notice.name = "NetworkNotice"
	_net_notice.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_net_notice.offset_top = -157.0
	_net_notice.offset_bottom = -47.0
	_net_notice.offset_left = 80.0
	_net_notice.offset_right = -80.0
	_net_notice.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_net_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_net_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_net_notice.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_net_notice.add_theme_font_size_override("font_size", 34)
	_net_notice.add_theme_color_override("font_color", Color("#FFE495"))
	_net_notice.add_theme_color_override("font_outline_color", Color("#201008"))
	_net_notice.add_theme_constant_override("outline_size", 11)
	_net_notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_net_notice.self_modulate.a = 0.0  # (the words show on the 3D UI's plate: LuchaUI.tick_note)
	_net_notice.hide()
	root.add_child(_net_notice)
	_build_tag = Label.new()
	_build_tag.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_build_tag.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_build_tag.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_build_tag.offset_right = -18
	_build_tag.offset_bottom = -8
	_build_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_build_tag.text = "BUILD " + Net.GAME_VERSION
	if ResourceLoader.exists(LuchaKit.TITLE_FONT):
		_build_tag.add_theme_font_override("font", load(LuchaKit.TITLE_FONT))
	_build_tag.add_theme_font_size_override("font_size", 20)
	_build_tag.add_theme_constant_override("outline_size", 8)
	_build_tag.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.05))
	_build_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_build_tag)


func _screen_title() -> Control:
	var c := UiKit.panel_screen("TOP DOG", "Grab, fling, freeze. Climb the tower of everyone who went before you.")
	var box: VBoxContainer = c.get_meta("box")
	# Play together is off the title for now (Parker 11-10: online first).
	UiKit.button(box, "Play online", func(): show_screen("online"))
	UiKit.button(box, "Practice", _open_practice)
	UiKit.button(box, "Customize", func(): show_screen("customize"))
	UiKit.button(box, "Controls", func(): _controls_back = "title"; show_screen("controls"))
	UiKit.button(box, "Options", func(): _options_back = "title"; show_screen("options"))
	UiKit.button(box, "Quit", quit_game)
	return c


var _controls_back := "title"
var _options_back := "title"


func _screen_local() -> Control:
	var c := UiKit.panel_screen("Play together", "Each player: press A on your pad, or Space on the keyboard, to join.")
	var box: VBoxContainer = c.get_meta("box")
	_local_list = VBoxContainer.new()
	box.add_child(_local_list)
	_settings_box = UiKit.settings_rows(box, Net.settings, func(s): Net.settings = s; preview_base(str(s.get("base", "random"))))
	UiKit.button(box, "Start", _start_local)
	UiKit.button(box, "Remove last player", func():
		if not Players.slots.is_empty():
			Players.remove_player(Players.slots.size() - 1)
		_refresh_local())
	UiKit.button(box, "Back", func(): show_screen("title"))
	return c


func _refresh_local() -> void:
	if _local_list == null:
		return
	for ch in _local_list.get_children():
		ch.queue_free()
	if Players.slots.is_empty():
		var l := Label.new()
		l.text = "(nobody yet)"
		_local_list.add_child(l)
	for s in Players.slots.size():
		var l := Label.new()
		l.text = "%d.  %s   [%s]" % [s + 1, Players.slots[s].name, Players.device_label(Players.slots[s].device)]
		l.add_theme_color_override("font_color", (Players.slots[s].tint as Color).lightened(0.35))
		_local_list.add_child(l)


func _start_local() -> void:
	if Modes.row(str(Net.settings.get("mode", "scramble"))).get("round_robin", false) and Players.slots.size() < 2:
		_on_announce("Classic needs two players. Use Practice to climb alone.", false)
		return
	if Players.slots.is_empty():
		Players.add_player(Players.KBM)
	local_mode = true
	var roster: Array = []
	for s in Players.slots.size():
		roster.append({"pid": s, "name": Players.slots[s].name, "random": Players.slots[s].get("random", false), "tint": Players.slots[s].tint, "peer": 1, "slot": s, "appearance": Wardrobe.for_slot(s)})
	game.host_start(Net.settings.duplicate(), roster)
	show_screen("hud")


var practice_settings := {"practice_mode": "scramble", "base": "barrel", "practice_npc": false}


func _open_practice() -> void:
	show_screen("practice_settings")


func _start_practice() -> void:
	Players.clear_players()
	Players.add_player(Players.ANY)  # keyboard, mouse or any pad, swapped at will
	local_mode = true
	var s := Net.settings.duplicate()
	s.mode = "practice"
	s.merge(practice_settings, true)
	game.host_start(s, [{"pid": 0, "name": Players.slots[0].name, "random": Players.slots[0].get("random", false), "tint": Players.slots[0].tint, "peer": 1, "slot": 0, "appearance": Wardrobe.for_slot(0)}])
	show_screen("hud")


func _screen_online() -> Control:
	var c := UiKit.panel_screen("Play online", "Through Steam, or on your local network.")
	var box: VBoxContainer = c.get_meta("box")
	var row := HBoxContainer.new()
	box.add_child(row)
	UiKit.button(row, "Host (public)", func(): _ensure_player(); Net.host_steam(Net.VIS_PUBLIC))
	UiKit.button(row, "Host (friends)", func(): _ensure_player(); Net.host_steam(Net.VIS_FRIENDS))
	UiKit.button(row, "Host (invite only)", func(): _ensure_player(); Net.host_steam(Net.VIS_INVITE))
	var finds := HBoxContainer.new()
	box.add_child(finds)
	UiKit.button(finds, "Join a friend", func(): _ensure_player(); _fill_friends())
	UiKit.button(finds, "Refresh the lobby list", func(): Net.request_lobby_list())
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(900, 260)
	box.add_child(sc)
	_lobby_list = VBoxContainer.new()
	_lobby_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(_lobby_list)
	_online_status = Label.new()
	_online_status.text = "Steam ready." if Net.steam_ok else "Start Steam and restart to play online."
	_online_status.autowrap_mode = TextServer.AUTOWRAP_WORD
	_online_status.custom_minimum_size = Vector2(900, 0)
	box.add_child(_online_status)
	UiKit.button(box, "Back", func(): show_screen("title"))
	return c


## Join a friend: your Steam friends playing Top Dog, each with a Join button for
## the game they're in (a friend not in a game says so).
func _fill_friends() -> void:
	for ch in _lobby_list.get_children():
		ch.queue_free()
	var friends: Array = Net.friends_in_game()
	if friends.is_empty():
		var l := Label.new()
		l.text = "No friends are playing Top Dog right now." if Net.steam_ok else "Steam isn't running."
		_lobby_list.add_child(l)
		return
	for f in friends:
		var row := HBoxContainer.new()
		_lobby_list.add_child(row)
		var l := Label.new()
		l.text = str(f.name) + ("" if int(f.lobby) != 0 else "   (playing, not in a game)")
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var b := UiKit.button(row, "Join", func(): Net.join_steam(int(f.lobby)))
		b.disabled = int(f.lobby) == 0
	call_deferred("_focus_first_in", _lobby_list)


func _focus_first_in(n: Control) -> void:
	var f := UiKit.first_focus(n)
	if f != null:
		f.grab_focus()


func _ensure_player() -> void:
	if Players.slots.is_empty():
		Players.add_online_player(Net.my_name())  # Steam name for the player, made names for its climbers


func _fill_lobby_list(rows: Array) -> void:
	for ch in _lobby_list.get_children():
		ch.queue_free()
	if rows.is_empty():
		var l := Label.new()
		l.text = "No games found. Host one!"
		_lobby_list.add_child(l)
	for r in rows:
		var row := HBoxContainer.new()
		_lobby_list.add_child(row)
		var l := Label.new()
		l.text = "%s   %s   %s" % [r.name, r.mode_line, r.count_text]
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var b := UiKit.button(row, "Join" if r.joinable else str(r.short), func(): _ensure_player(); Net.join_steam(int(r.id)))
		b.disabled = not r.joinable


func _show_net_notice(message: String) -> void:
	if _net_notice == null or message.is_empty(): return
	_net_notice.text = Net.clean_text(message, Net.CHAT_CAP)
	_net_notice_until = Time.get_ticks_msec() + 5500
	_net_notice.modulate.a = 1.0
	_net_notice.show()


func _on_session_started() -> void:
	if lucha != null and lucha.xp_display != null: lucha.xp_display.end_preview()
	if not Net.tools_allowed():
		dev_mode = false
		_peak_warp = ""
		close_dev_results()
		for control in [_dev_label, _rope_button, feel_panel, _input_health]:
			if control != null:
				control.hide()
	_lobby_back = screen if screen in ["online", "online_flat", "friends", "browse", "title"] else "online"
	# An invite accepted during a (paused) Practice: that match ends here.
	get_tree().paused = false
	if local_mode and game.phase != "idle":
		game.end_match()
	local_mode = false
	_sync_xp()
	show_screen("lobby")
	_sync_waiting_room()


func _screen_lobby() -> Control:
	var c := UiKit.panel_screen("Lobby", "More players on this PC can press A / Space to join here too.")
	var box: VBoxContainer = c.get_meta("box")
	var cols := HBoxContainer.new()
	box.add_child(cols)
	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(520, 0)
	cols.add_child(left)
	_lobby_members = VBoxContainer.new()
	left.add_child(_lobby_members)
	var set_holder := VBoxContainer.new()
	set_holder.name = "Settings"
	left.add_child(set_holder)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(560, 0)
	cols.add_child(right)
	_lobby_chat = RichTextLabel.new()
	_lobby_chat.custom_minimum_size = Vector2(560, 260)
	_lobby_chat.scroll_following = true
	right.add_child(_lobby_chat)
	var presets := HFlowContainer.new()
	right.add_child(presets)
	for p in Net.CHAT_PRESETS:
		UiKit.button(presets, p, func(): Net.send_chat(p), 22)
	var say := LineEdit.new()
	say.placeholder_text = "Say something (Enter)"
	say.max_length = Net.CHAT_INPUT_CAP
	say.text_submitted.connect(func(t): Net.send_chat(t); say.clear())
	right.add_child(say)
	var actions := HBoxContainer.new()
	box.add_child(actions)
	UiKit.button(actions, "Ready", func(): Net.set_ready(not bool(Net.members.get(Net.me(), {}).get("ready", false))))
	UiKit.button(actions, "Start", _start_online)
	UiKit.button(actions, "Invite friends", func(): Net.invite_friends())
	UiKit.button(actions, "Leave", _leave_lobby)
	_lobby_status = Label.new()
	_lobby_status.autowrap_mode = TextServer.AUTOWRAP_WORD
	_lobby_status.custom_minimum_size = Vector2(1000, 0)
	box.add_child(_lobby_status)
	c.set_meta("settings_holder", set_holder)
	return c


func _refresh_lobby() -> void:
	if _lobby_members == null:
		return
	for ch in _lobby_members.get_children():
		ch.queue_free()
	var ids := Net.members.keys()
	ids.sort()
	for id in ids:
		var m: Dictionary = Net.members[id]
		var l := Label.new()
		var names: Array = m.players.map(func(p): return Net.display_name(str(p.name), id))
		l.text = "%s%s  %s\n    %s" % ["(host) " if id == 1 else "", Net.member_name(id), "READY" if m.ready or id == 1 else "not ready", ", ".join(names)]
		_lobby_members.add_child(l)
	var holder: VBoxContainer = screens.lobby.get_meta("settings_holder")
	for ch in holder.get_children():
		ch.queue_free()
	if Net.is_host():
		UiKit.settings_rows(holder, Net.settings, func(s): Net.set_settings(s))
	else:
		var l := Label.new()
		var mrow := Modes.row(str(Net.settings.mode))
		l.text = "%s  -  %d s clock  -  spawns %s" % [mrow.name, int(Net.settings.timer), str(Net.settings.spawn)]
		holder.add_child(l)


func _on_chat(who: String, text: String) -> void:
	if _lobby_chat:
		# (Net escapes "[" in guests' words and names: no markup gets through. The code review, 11-23.)
		if who == "":
			_lobby_chat.append_text("[i]%s[/i]\n" % text)
		else:
			_lobby_chat.append_text("[b]%s:[/b] %s\n" % [who, text])
		while _lobby_chat.get_paragraph_count() > 101:
			_lobby_chat.remove_paragraph(0)


## A join swaps the peer to a Steam client: a local match can't run under it (the code review,
## 11-23: a practice kept running as a guest of nobody until the join was refused, then was wiped).
func _on_join_connecting() -> void:
	get_tree().paused = false
	if local_mode and game.phase != "idle":
		game.end_match()
		show_screen("friends")


## The host's messages reach us from the moment we connect, before it lets us in: a match it started meanwhile left us on
## its loading card for good when we were then refused (the code review, 12-30).
func _on_join_dropped() -> void:
	if game.phase == "idle":
		return  # (never by local_mode: it is still true here, a session's start is what clears it)
	get_tree().paused = false
	game.end_match()
	show_screen("online")


func _start_online() -> void:
	if not Net.is_host():
		_lobby_status.text = "Only the host can start. Press Ready!"
		return
	Net.send_members_now()
	if game.host_start(Net.settings.duplicate(), Net.build_roster()):
		Net.set_in_match(true)  # only once it has really started: a refused start left the lobby shut


func _screen_hud() -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_clock = Label.new()
	hud_clock.set_anchors_preset(Control.PRESET_CENTER_TOP)
	hud_clock.position = Vector2(-150, 20)
	hud_clock.size = Vector2(300, 100)
	hud_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_clock.add_theme_font_size_override("font_size", 84)
	hud_clock.add_theme_constant_override("outline_size", 16)
	hud_clock.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.05))
	c.add_child(hud_clock)
	hud_info = Label.new()
	hud_info.position = Vector2(32, 24)
	hud_info.add_theme_font_size_override("font_size", 34)
	hud_info.add_theme_constant_override("outline_size", 10)
	hud_info.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.05))
	c.add_child(hud_info)
	hud_hint = Label.new()
	hud_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hud_hint.position = Vector2(-600, -110)
	hud_hint.size = Vector2(1200, 60)
	hud_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud_hint.add_theme_font_size_override("font_size", 36)
	hud_hint.add_theme_color_override("font_color", Color(1, 0.88, 0.4))
	hud_hint.add_theme_constant_override("outline_size", 10)
	hud_hint.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.05))
	hud_hint.visible = false  # the flat prompt is gone (Parker 11-08); the 3D nameplate shows lock-in
	c.add_child(hud_hint)
	var help := Label.new()
	help.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	help.position = Vector2(32, -60)
	help.text = "Hold a limb's button to drag it (pad: X A hands, Y B feet; keyboard: A D hands, W S feet) and steer with the stick or mouse. Let go and it sticks. Start / Space: lock in. Back / Esc: pause."
	help.add_theme_font_size_override("font_size", 20)
	help.modulate = Color(1, 1, 1, 0.95)
	help.add_theme_constant_override("outline_size", 8)  # readable on the light plaza floor
	help.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.05))
	# Parker 11-08: "The tooltips and dev stuff? Get rid of it." The controls live on
	# the Controls screen; the bottom becomes the 3D nameplate and odometer.
	help.free()
	return c


func _screen_results() -> Control:
	var c := UiKit.panel_screen("Results", "")
	var box: VBoxContainer = c.get_meta("box")
	_results_label = Label.new()
	_results_label.add_theme_font_size_override("font_size", 34)
	box.add_child(_results_label)
	UiKit.button(box, "Play again", func():
		if local_mode:
			game.host_start(Net.settings.duplicate() if game.settings.mode != "practice" else game.settings, game.roster)
			show_screen("hud")
		elif Net.is_host():
			Net.send_members_now()
			if game.host_start(Net.settings.duplicate(), Net.build_roster()):
				Net.set_in_match(true)
		else:
			_lobby_status.text = "The host starts the next game.")
	UiKit.button(box, "Back", leave_results)
	return c


func _screen_practice_ai() -> Control:
	var c := UiKit.panel_screen("Practice AI", "Choose how the practice partner behaves.")
	var box: VBoxContainer = c.get_meta("box")
	for level in ["none", "stationary", "easy", "hard"]:
		var choice: String = level
		UiKit.button(box, "No NPC" if choice == "none" else ("Stationary" if choice == "stationary" else "Climb " + choice.capitalize()), func(): game.set_practice_ai(choice))
	UiKit.button(box, "Back", func(): show_screen("pause"))
	return c

func _screen_pause() -> Control:
	var c := UiKit.panel_screen("Paused", "")
	var box: VBoxContainer = c.get_meta("box")
	UiKit.button(box, "Resume", _toggle_pause)
	var ai_button := UiKit.button(box, "AI Settings", func(): show_screen("practice_ai"))
	ai_button.set_meta("practice_ai_button", true)
	UiKit.button(box, "Controls", func(): _controls_back = "pause"; show_screen("controls"))
	UiKit.button(box, "Options", func(): _options_back = "pause"; show_screen("options"))
	UiKit.button(box, "Quit to the menu", func():
		get_tree().paused = false
		game.end_match()
		if Net.online:
			Net.leave()
		_to_title(""))
	return c


var _quitting := false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_game()


## THE QUIT. Godot 4.7.2's exported release build crashes (exit 139) about two
## seconds into its own shutdown here, with or without Steam (the editor binary
## exits clean; Golemheim's record 755 and the style kit saw the same crash). A
## crashing teardown can leave a frozen window or a crash dialog, which is what
## "quit doesn't work" looked like. So: leave the session, shut Steam down, pull the
## ink pass off the world, give the renderer two frames, and then an exported build
## ends its own process instead of walking into the crash. Options and binds are
## saved the moment they change, so nothing is lost. The editor still quits normally.
func quit_game() -> void:
	if _quitting:
		return
	_quitting = true
	if game != null and game.peak_on and is_instance_valid(game.peak):
		game.peak.save_now()  # (closing the window lost the climb since its last save)
	preload("res://ui3d/lock_effect_preparation.gd").drain()  # every threaded effect load collected before teardown (the code review, 11-23: quitting mid-load segfaulted)
	Net.shutdown()
	# Drop the static reference before detaching the compositor. Its GPU
	# resources must be released while the rendering device is still alive.
	CelPass._outline_fx = null
	for child in get_children():
		if child is WorldEnvironment:
			var we := child as WorldEnvironment
			if we.compositor != null:
				for fx in we.compositor.compositor_effects:
					if fx != null:
						fx.enabled = false
				we.compositor.compositor_effects = []
				we.compositor = null
	# Two frames drawn, or half a second: a minimised window draws nothing, and waiting for it the game never closed.
	var drawn := Engine.get_frames_drawn()
	for i in 30:
		await get_tree().process_frame
		if Engine.get_frames_drawn() >= drawn + 2:
			break
	if OS.has_feature("template") and not ("--slow-quit" in OS.get_cmdline_user_args()):
		OS.kill(OS.get_process_id())
	get_tree().quit()


## Back (or pause) in the lobby: the LEAVE belt comes up, or goes away again. Nobody is
## thrown out of a lobby by one press any more.
func _lobby_back_pressed() -> void:
	if lucha != null and lucha.online != null:
		lucha.online.toggle_leave()
	else:
		_leave_lobby()


## A line of words at the top of the lobby (a guest's "WAITING FOR ... TO START"); "" hides it.
func set_lobby_wait(text: String) -> void:
	if _lobby_wait != null:
		_lobby_wait.text = text


## Whose climb this machine is watching once its own climbers are all locked in or out:
## the next player still climbing, in roster order (the camera's rule). null when one of
## its own is still climbing, or nobody is.
func spectate_target() -> Climber:
	var live_now: Array = game.live_climbers()
	for c: Climber in live_now:
		if c.owner_peer == game.me():
			return null
	var local_index := -1
	for i in game.roster.size():
		if int(game.roster[i].peer) == game.me():
			local_index = i
			break
	for offset in range(1, game.roster.size() + 1):
		var pid := int(game.roster[(local_index + offset) % game.roster.size()].pid)
		for c: Climber in live_now:
			if c.player_id == pid:
				return c
	return live_now[0] if not live_now.is_empty() else null


func _leave_lobby() -> void:
	Net.leave()
	game.end_match()
	local_mode = true
	show_screen(_lobby_back)


## Back one level: B on any pad, or Escape.
func _back() -> void:
	if not _rebind_wait.is_empty():
		return
	match screen:
		"customize":
			if screens.customize.confirming:
				screens.customize._cancel_delete()
			else:
				show_screen("title")
		"local", "online", "practice_settings":
			show_screen("title")
		"lobby":
			_lobby_back_pressed()
		"friends", "browse", "online_flat":
			show_screen("online")
		"controls":
			show_screen(_controls_back)
		"options":
			show_screen(_options_back)
		"practice_ai":
			show_screen("pause")
		"pause":
			_toggle_pause()
		"results":
			leave_results()
	Sound.play("ui_close", -8.0)


func _toggle_pause() -> void:
	if screen == "hud":
		show_screen("pause")
		if not Net.online:
			get_tree().paused = true
	elif screen == "pause":
		if lucha != null and lucha.online != null and lucha.online.kick_back():
			return
		get_tree().paused = false
		show_screen("hud")


## Back from the results: the title after a local match; online, the lobby with its
## waiting room (the host sends it again; a guest keeps the room the host already sent).
func leave_results() -> void:
	if close_dev_results(): return
	# Back in the lobby, it opens again (the code review, 11-23: after a failed match load the
	# host's lobby stayed "mid-match", shut to joins and with an empty ring, until the next FIGHT!).
	if Net.is_host():
		Net.set_in_match(false)
	if local_mode or Net.is_host() or game.phase != "lobby":
		game.end_match()
	show_screen("title" if local_mode else "lobby")
	_sync_waiting_room()


func _to_title(reason: String) -> void:
	_camera_shared = true
	_camera_loot = false
	_camera_mode = 0
	_camera_buttons.clear()
	get_tree().paused = false
	if screen == "title" and game.phase == "idle":
		if reason != "":
			_show_net_notice(reason)
		return  # already there (the host leaving reports twice)
	game.end_match()
	show_screen("title")
	if reason != "":
		_show_net_notice(reason)


func _screen_controls() -> Control:
	var c := UiKit.panel_screen("Controls", "Hold a limb button and steer with the stick or mouse. Release to plant it. Plant a hand or foot on another player to climb or pull together. Hard tension breaks the contact. Push another player with your active limb to add tension. Hard hits can knock you out. Grab the floating chair with a held limb and release to drop it. Lock in above the line while touching the stage or stack.")
	var box: VBoxContainer = c.get_meta("box")
	var grid := GridContainer.new()
	grid.columns = 5
	box.add_child(grid)
	for h in ["", "Keyboard 1", "Keyboard 2", "Pad", ""]:
		var l := Label.new()
		l.text = h
		grid.add_child(l)
	for ai in Players.ACTIONS.size():
		var action: String = Players.ACTIONS[ai]
		var l := Label.new()
		l.text = Players.ACTION_NAMES[ai]
		grid.add_child(l)
		for spec in [["kbm", 0], ["kbm", 1], ["pad", 0]]:
			var b := Button.new()
			b.custom_minimum_size = Vector2(220, 0)
			b.text = Players.bind_label(Players.binds[spec[0]][action][spec[1]])
			b.pressed.connect(func():
				_rebind_wait = {"scheme": spec[0], "action": action, "index": spec[1], "button": b}
				b.text = "press...")
			grid.add_child(b)
		grid.add_child(Control.new())
	UiKit.button(box, "Reset to defaults", func(): Players.reset_binds(); _rebuild_controls())
	UiKit.button(box, "Back", func(): show_screen(_controls_back))
	_pad_readout = Label.new()
	_pad_readout.add_theme_font_size_override("font_size", 22)
	_pad_readout.modulate = Color(0.8, 0.9, 1.0)
	box.add_child(_pad_readout)
	return c


func _rebuild_controls() -> void:
	var old: Control = screens.controls
	var parent := old.get_parent()
	screens.controls = _screen_controls()
	parent.add_child(screens.controls)
	old.queue_free()
	show_screen("controls")


func _capture_bind(event: InputEvent) -> void:
	var w := _rebind_wait
	var b := {}
	if w.scheme == "kbm":
		if event is InputEventKey and event.pressed:
			if event.physical_keycode == KEY_ESCAPE and w.action != "pause":
				_rebind_wait = {}
				_rebuild_controls()
				return
			b = {"key": event.physical_keycode}
		elif event is InputEventMouseButton and event.pressed:
			b = {"mouse": event.button_index}
		elif event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B:
			# (a pad alone could not get out of a keyboard key's cell: B is its way back)
			get_viewport().set_input_as_handled()
			_rebind_wait = {}
			_rebuild_controls()
			return
	else:
		if event is InputEventJoypadButton and event.pressed:
			b = {"pad": event.button_index}
		elif event is InputEventJoypadMotion and absf(event.axis_value) > 0.6 and event.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
			b = {"axis": event.axis}
		elif event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
			_rebind_wait = {}
			_rebuild_controls()
			return
	if b.is_empty():
		return
	get_viewport().set_input_as_handled()
	Players.set_bind(w.scheme, w.action, w.index, b)
	_rebind_wait = {}
	_rebuild_controls()


## THE WINDOW MODES (Parker 11-10: the TV's knob, "Windowed, Full screen, and Windowed
## Full screen"): "windowed" (a maximised window), "fullscreen" (exclusive) and
## "borderless" (windowed fullscreen). Saved between launches.
const WINDOW_MODES := ["windowed", "fullscreen", "borderless"]


func set_window_mode(mode: String, save := true) -> void:
	if not mode in WINDOW_MODES:
		mode = "windowed"
	DisplayServer.window_set_mode({
		"windowed": DisplayServer.WINDOW_MODE_MAXIMIZED,
		"fullscreen": DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN,
		"borderless": DisplayServer.WINDOW_MODE_FULLSCREEN,
	}[mode])
	if save:
		var display := ConfigFile.new()
		display.load("user://display.cfg")
		display.set_value("display", "window_mode", mode)
		display.set_value("display", "fullscreen", mode != "windowed")
		display.save("user://display.cfg")


func window_mode() -> String:
	match DisplayServer.window_get_mode():
		DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			return "fullscreen"
		DisplayServer.WINDOW_MODE_FULLSCREEN:
			return "borderless"
	return "windowed"


func _set_fullscreen(on: bool, save := true) -> void:
	set_window_mode("borderless" if on else "windowed", save)


func _screen_options() -> Control:
	var c := UiKit.panel_screen("Options", "")
	var box: VBoxContainer = c.get_meta("box")
	for bus in ["Master", "Music", "Effects"]:
		UiKit.slider(box, "%s volume" % bus, Sound.volumes[bus], 0.0, 1.0, func(v): Sound.set_volume(bus, v))
	var fs := Button.new()
	fs.name = "FullscreenToggle"
	fs.toggle_mode = true
	fs.custom_minimum_size = Vector2(0, 56)
	var refresh_display := func():
		var on := DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
		fs.set_pressed_no_signal(on)
		fs.text = "Fullscreen: ON" if on else "Fullscreen: OFF"
	refresh_display.call()
	fs.toggled.connect(func(on):
		_set_fullscreen(on)
		refresh_display.call())
	c.visibility_changed.connect(refresh_display)
	box.add_child(fs)
	if Net.internal_build():
		var tuning := UiKit.button(box, "Feel panel (F1)", func():
			if Net.tools_allowed(): feel_panel.visible = not feel_panel.visible)
		c.visibility_changed.connect(func(): tuning.visible = Net.tools_allowed())
	UiKit.button(box, "Back", func(): show_screen(_options_back))
	return c


func _feel_panel() -> Control:
	var p := PanelContainer.new()
	p.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	p.position = Vector2(-560, 0)
	p.custom_minimum_size = Vector2(560, 0)
	var sc := ScrollContainer.new()
	p.add_child(sc)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(box)
	var title := Label.new()
	title.text = "THE FEEL TABLE (F1)  -  new climbers pick up body changes"
	box.add_child(title)
	for k in Feel.SPEC:
		var spec: Array = Feel.SPEC[k]
		UiKit.slider(box, "%s: %s" % [k, spec[3]], Feel.get_k(k), spec[1], spec[2], func(v): Feel.set_k(k, v), 16)
	UiKit.button(box, "Reset all", func(): Feel.reset(); feel_panel.queue_free(); feel_panel = _feel_panel(); ui.get_child(0).add_child(feel_panel))
	return p

func _sync_waiting_room() -> void:
	if screen == "lobby" and Net.is_host() and not Net.in_match:
		game.sync_waiting_room.call_deferred()

func _tick_camera_controls() -> void:
	var enabled := screen == "hud" and game.phase in ["turn", "round", "between"] and not game.peak_on and Players.focused
	for slot in Players.slots.size():
		var down := Players.camera_button(slot, "camera_players")
		if enabled and down and not _camera_buttons.get(slot, false):
			_set_camera_mode((_camera_mode + 1) % 3)
			_camera_slot = slot
		_camera_buttons[slot] = down

func _set_camera_mode(mode: int) -> void:
	_camera_mode = posmod(mode,3)
	_camera_shared = _camera_mode == 0
	_camera_loot = _camera_mode == 2
