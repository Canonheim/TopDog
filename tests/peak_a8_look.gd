extends Node
## EL TELEFERICO, LOOKED AROUND (note 245, the area pass of 12-09: docs/peak/playtest/AREA_PASS_1209.md). The real game
## (main.tscn) in a small window off screen; the climber stood at each challenge's start (and, for zone 3, the chairs'
## camera zone, which no challenge starts in, held still in the air at the zone's middle), then the game's camera pointed
## by hand by main.gd's own sums (_peak_camera), six frames a set:
##   close: the zone's half capped at 5.5 (or its `close`), its bias cut in proportion, the lean down at most 1,
##          aimed at the climber's middle + the bias + half x 0.08;
##   zoom:  half = max(the zone's half_h, 2 x close), aimed at the middle + the zone's whole bias + half x 0.08;
##   look:  the zoom frame slid 0.85 x half x 16/9 across and 0.85 x half up or down (PEAK_LOOK_REACH).
## --detail: close looks at the pieces wired in the pass: the fang house's frog six times 0.7 s apart (its eyes open
## between blinks), the dead car's door at rest and after a push, the two socks, the frayed ends.
##   Godot_console.exe --path . --audio-driver Dummy res://tests/peak_a8_look.tscn -- --no-steam --out=DIR [--sets=8.1,z3] [--detail] [--nosets]
## Run it with APPDATA pointed at a scratch folder: main reads the player's own display setting.
const SIZE := Vector2i(1280, 720)
const CAP := 5.5  # main.gd PEAK_CAM_HALF_MAX
const DOWN := 1.0  # PEAK_CAM_DOWN_MAX
const REACH := 0.85  # PEAK_LOOK_REACH
const ASPECT := 16.0 / 9.0
## [name, a challenge to warp to or "", the place to hold the climber's middle at if no challenge]
const SETS := [
	["8.1", "8.1", Vector2.ZERO], ["8.2", "8.2", Vector2.ZERO], ["8.3", "8.3", Vector2.ZERO], ["8.4", "8.4", Vector2.ZERO],
	["8.5", "8.5", Vector2.ZERO], ["z3", "", Vector2(-183.7, 707.5)], ["8.6", "8.6", Vector2.ZERO], ["8.7", "8.7", Vector2.ZERO],
	["8.8", "8.8", Vector2.ZERO], ["8.9", "8.9", Vector2.ZERO], ["8.10", "8.10", Vector2.ZERO], ["8.11", "8.11", Vector2.ZERO],
]

var main: Node
var pk: Peak
var out := "user://peak_a8_look"
var only: Array = []
var _free := false
var _at := Vector2.ZERO
var _half := 5.0


func _ready() -> void:
	process_priority = 1000  # after main: the camera set here is the one drawn
	var detail := false
	var sets := true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
		elif a.begins_with("--sets="):
			only = Array(a.get_slice("=", 1).split(","))
		elif a == "--detail":
			detail = true
		elif a == "--nosets":
			sets = false
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://game/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(0.5).timeout
	_window()
	main._start_peak()
	for i in 600:
		await get_tree().process_frame
		pk = main.game.peak
		if pk != null and pk.player != null and pk.player.live_time > 0.4:
			break
	if pk == null or pk.player == null:
		print("LOOK no climber")
		get_tree().quit(1)
		return
	pk.dev_warp = true  # never the save
	_window()
	var first := true
	if sets:
		for s: Array in SETS:
			if not only.is_empty() and not str(s[0]) in only:
				continue
			await _shoot(s, first)
			first = false
	if detail:
		await _detail(first)
	print("LOOK done")
	get_tree().quit(0)


func _window() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(SIZE)
	DisplayServer.window_set_position(Vector2i(4000, 3000))  # off every screen: it still draws


func _process(_delta: float) -> void:
	if main != null and main.get("_focus_notice") != null:
		(main.get("_focus_notice") as CanvasItem).visible = false
	if _free and main != null:
		var cam: Camera3D = main.cam
		cam.position = Vector3(_at.x + Peak.ORIGIN.x, _at.y + Peak.ORIGIN.y, _half / tan(deg_to_rad(cam.fov * 0.5)))
		cam.look_at(Vector3(cam.position.x, cam.position.y, 0.0), Vector3.UP)


func secs(s: float) -> void:
	await get_tree().create_timer(s, false, true).timeout


func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img.get_size() != SIZE:
		img.resize(SIZE.x, SIZE.y, Image.INTERPOLATE_LANCZOS)
	var path := out.path_join(name + ".jpg")
	img.save_jpg(path, 0.85)
	print("LOOK shot ", path)


func look(at: Vector2, half: float) -> void:
	_free = true
	_at = at
	_half = half


func _hold(c: Climber, still: bool) -> void:
	for b: RigidBody3D in c.bodies.values():
		b.linear_velocity = Vector3.ZERO
		b.angular_velocity = Vector3.ZERO
		b.freeze = still


func _place(s: Array) -> void:
	var c := pk.player
	if str(s[1]) != "":
		_hold(c, false)
		pk.warp(str(s[1]))
		return
	c.release_all()
	c.apply_pose(c.standing_pose(pk.world_of(s[2]) + Vector2(0.0, -0.9)))
	_hold(c, true)  # (zone 3 is air: the climber is held where the camera's sums want its middle)


func _shoot(s: Array, first: bool) -> void:
	_free = false
	_place(s)
	await secs(6.5 if first or str(s[0]) == "8.11" else 3.0)  # (the area's banner clears, a9's at 8.11 too; the climber settles)
	if str(s[1]) == "":
		_place(s)
		await secs(0.3)
	var fr: Array = pk.cam_frame()
	var half_h := float(fr[0])
	var bias: Vector2 = fr[1]
	var cap := float(fr[3]) if float(fr[3]) > 0.0 else CAP
	var close := minf(half_h, cap)
	var cbias := bias * (cap / half_h) if half_h > cap else bias
	cbias.y = maxf(cbias.y, -DOWN)
	var wide := maxf(half_h if bool(fr[2]) else 0.0, close * 2.0)
	var mid := pk.player_at()
	var aim_close := mid + cbias + Vector2(0.0, close * 0.08)
	var aim_wide := mid + bias + Vector2(0.0, wide * 0.08)
	var dx := REACH * wide * ASPECT
	var dy := REACH * wide
	print("LOOK set %s: climber's middle (%.2f, %.2f); zone half_h %.2f (drawn: %s), close %.2f, zoom %.2f, bias %s" % [
		s[0], mid.x, mid.y, half_h, fr[2], close, wide, bias])
	var rows := [["close", aim_close, close], ["zoom", aim_wide, wide],
			["left", aim_wide + Vector2(-dx, 0.0), wide], ["right", aim_wide + Vector2(dx, 0.0), wide],
			["up", aim_wide + Vector2(0.0, dy), wide], ["down", aim_wide + Vector2(0.0, -dy), wide]]
	for r: Array in rows:
		look(r[1], r[2])
		await secs(0.3)
		await shot("a8_%s_%s" % [str(s[0]).replace(".", "_"), r[0]])
	_free = false
	_hold(pk.player, false)


func _detail(first: bool) -> void:
	_free = false
	pk.warp("8.7")  # (the fang's top: the house and its frog)
	await secs(6.5 if first else 3.0)
	for i in 6:
		look(Vector2(-155.5, 727.0), 1.1)
		await secs(0.7)
		await shot("a8_detail_frog_%d" % i)
	look(Vector2(-158.5, 727.5), 4.0)
	await secs(0.3)
	await shot("a8_detail_frog_house")
	pk.warp("8.9")  # (pylon 3's head: the dead car at rest)
	await secs(4.0)
	look(Vector2(-208.3, 751.6), 2.2)
	await secs(0.3)
	await shot("a8_detail_door_rest")
	look(Vector2(-208.3, 751.4), 4.5)
	await secs(0.2)
	await shot("a8_detail_car_rest")
	var b: Dictionary = pk.things.bodies.get("dead_gondola", {})
	if not b.is_empty():
		var rb: RigidBody3D = b.rb
		rb.apply_torque_impulse(Vector3(0, 0, 160.0))  # (a push, as a climber swinging on it: the door a beat behind)
		for i in 4:
			await secs(0.35)
			await shot("a8_detail_door_swing_%d" % i)
	pk.warp("8.2")
	await secs(4.0)
	look(Vector2(-214.6, 709.6), 1.6)
	await secs(0.3)
	await shot("a8_detail_sock_line2")
	look(Vector2(-207.4, 710.5), 2.2)
	await secs(0.3)
	await shot("a8_detail_frayed_east")
	pk.warp("8.4")
	await secs(4.0)
	look(Vector2(-199.3, 715.0), 2.2)
	await secs(0.3)
	await shot("a8_detail_sock_arm")
	look(Vector2(-229.9, 711.0), 2.0)
	await secs(0.3)
	await shot("a8_detail_streamer_p1")
