extends Node
## THE AREA PASS's LOOK-AROUND FRAMES for a0, La Estacion (docs/peak/playtest/AREA_PASS_1209.md, note 245): the real game
## (main.tscn) in a small window, the climber stood at each challenge's start (and at each stretch of the tunnel's one camera
## zone, which no challenge starts in), and the game's camera pointed by hand at the six frames the player can reach there:
## close, zoom (hold to zoom) and the four looks (the stick at its full reach, zoomed). The numbers are game/main.gd
## _peak_camera's: close half = the zone's half_h capped at 5.5, zoom half = max(half_h, 2 x close), both aimed at the
## climber's middle + the zone's bias + half x 0.08; a look slides the zoom frame 0.85 x half x 16/9 across or 0.85 x half
## up or down.
##   Godot_console.exe --path . --audio-driver Dummy res://tests/peak_a0_look.tscn -- --no-steam --out=DIR [--sets=0_1,t_gap]
## Run with APPDATA pointed at a scratch folder: main reads the player's own display setting.
const SIZE := Vector2i(1280, 720)
const CAP := 5.5
const REACH := 0.85
const ASPECT := 16.0 / 9.0

## Each set: [name, a challenge id to warp to or "", the stand point if no challenge (the course's metres, the feet)].
## The tunnel's stops are its stretches (a0_dress.py): the mouth, the dip, the crest's drop, the wet tunnel, the gap, the
## join, the incline, the end of the line.
const SETS := [
	["0_1", "0.1", Vector2.ZERO],
	["0_2", "0.2", Vector2.ZERO],
	["0_3", "0.3", Vector2.ZERO],
	["t_mouth", "", Vector2(-42.0, 1.33)],
	["t_dip", "", Vector2(-72.0, -4.2)],
	["t_drop", "", Vector2(-96.0, -4.49)],
	["t_wet", "", Vector2(-113.0, -8.69)],
	["t_gap", "", Vector2(-128.0, -10.85)],
	["t_join", "", Vector2(-145.0, -11.9)],
	["t_incline", "", Vector2(-172.0, -19.3)],
	["t_end", "", Vector2(-204.0, -28.91)],
]

var main: Node
var pk: Peak
var out := "user://peak_a0_look"
var only: Array = []
var _free_cam := false
var _cam_at := Vector2.ZERO
var _cam_half := 5.0


func _ready() -> void:
	process_priority = 1000  # after main: the free camera is set over the game's own
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
		elif a.begins_with("--sets="):
			only = Array(a.get_slice("=", 1).split(","))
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
	for s: Array in SETS:
		if not only.is_empty() and not str(s[0]) in only:
			continue
		await _shoot(s, first)
		first = false
	print("LOOK done")
	get_tree().quit(0)


func _window() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(SIZE)
	DisplayServer.window_set_position(Vector2i(4000, 3000))  # off every screen: it still draws


func _process(_delta: float) -> void:
	if main != null and main.get("_focus_notice") != null:
		(main.get("_focus_notice") as CanvasItem).visible = false  # (the window is off screen and unfocused on purpose)
	if _free_cam and main != null:
		var cam: Camera3D = main.cam
		var dist := _cam_half / tan(deg_to_rad(cam.fov * 0.5))
		cam.position = Vector3(_cam_at.x + Peak.ORIGIN.x, _cam_at.y + Peak.ORIGIN.y, dist)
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
	_free_cam = true
	_cam_at = at
	_cam_half = half


func _place(s: Array) -> void:
	if str(s[1]) != "":
		pk.warp(str(s[1]))
		return
	var c := pk.player
	c.release_all()
	c.apply_pose(c.standing_pose(pk.world_of(s[2]) + Vector2(0.0, 0.05)))
	for b: RigidBody3D in c.bodies.values():
		b.linear_velocity = Vector3.ZERO
		b.angular_velocity = Vector3.ZERO


func _shoot(s: Array, first: bool) -> void:
	_free_cam = false
	_place(s)
	await secs(6.5 if first else 3.5)  # (the area's banner clears; the dark and the motes settle)
	_place(s)  # (stood again: a climber on the incline slides)
	await secs(0.4)
	var fr: Array = pk.cam_frame()
	var half_h := float(fr[0])
	var bias: Vector2 = fr[1]
	var cap := float(fr[3]) if float(fr[3]) > 0.0 else CAP
	var close := minf(half_h, cap)
	var cbias := bias * (cap / half_h) if half_h > cap else bias
	cbias.y = maxf(cbias.y, -1.0)
	var wide := maxf(half_h, close * 2.0)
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
		await secs(0.25)
		await shot("%s_%s" % [s[0], r[0]])
	_free_cam = false
