extends Node
## LA GRUTA DE CRISTAL, LOOKED AROUND (note 245, the area pass of 12-09: docs/peak/playtest/AREA_PASS_1209.md).
## The real game (main.tscn) in a small window off screen; the climber stood at each challenge's start (and in the
## hole's zone, 3.0, which has no challenge), then the game's camera pointed by hand, by main.gd's own sums
## (_peak_camera), and saved: six frames a set.
##   close: the zone's half capped at 5.5 (or its `close`), its bias cut in proportion, the lean down at most 1,
##          aimed at the climber's middle + the bias + half x 0.08;
##   zoom:  half = max(the zone's half_h, 2 x close), aimed at the middle + the zone's whole bias + half x 0.08
##          (main.gd's wide_bias and shift);
##   look:  the zoom frame slid 0.85 x half x 16/9 across and 0.85 x half up or down (PEAK_LOOK_REACH).
## The west horn (note 224) is also held at three moments, the clock stopped: 0.4 m out of R9's socket, 0.4 m short
## of full out, and full out, seen by 3.9's and 3.10's close cameras and close on R9's west end.
##   Godot_console.exe --path . --audio-driver Dummy res://tests/peak_a3_look.tscn -- --no-steam --out=DIR [--sets=3.1,3.2] [--horn]
## Run it with APPDATA pointed at a scratch folder: main reads the player's own display setting.
const SIZE := Vector2i(1280, 720)
const CAP := 5.5  # main.gd PEAK_CAM_HALF_MAX
const DOWN := 1.0  # PEAK_CAM_DOWN_MAX
const REACH := 0.85  # PEAK_LOOK_REACH
const SETS := ["3.0", "3.1", "3.2", "3.3", "3.4", "3.5", "3.6", "3.7", "3.8", "3.9", "3.10"]
const HOLE_STAND := Vector2(-447.3, 176.0)  # (3.0: the hole's zone, on the start floor east of the kerb)

var main: Node
var pk: Peak
var out := "user://peak_a3_look"
var _free := false
var _at := Vector2.ZERO
var _half := 5.0
var _hold_clock := -1.0


func _ready() -> void:
	process_priority = 1000  # after main: the camera set here is the one drawn
	var sets: Array = SETS.duplicate()
	var horn := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
		elif a.begins_with("--sets="):
			sets = Array(a.get_slice("=", 1).split(","))
		elif a == "--horn":
			horn = true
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
	for id: String in sets:
		await _shoot_set(id, first)
		first = false
	if horn:
		await _horn()
	get_tree().quit(0)


func _window() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(SIZE)
	DisplayServer.window_set_position(Vector2i(4000, 3000))


func _process(_delta: float) -> void:
	if main != null and main.get("_focus_notice") != null:
		(main.get("_focus_notice") as CanvasItem).visible = false
	if _hold_clock >= 0.0 and pk != null:
		pk.clock = _hold_clock
	if _free and main != null:
		var cam: Camera3D = main.cam
		cam.position = Vector3(_at.x + Peak.ORIGIN.x, _at.y + Peak.ORIGIN.y, _half / tan(deg_to_rad(cam.fov * 0.5)))
		cam.look_at(Vector3(cam.position.x, cam.position.y, 0.0), Vector3.UP)


func _physics_process(_delta: float) -> void:
	if _hold_clock >= 0.0 and pk != null:
		pk.clock = _hold_clock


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


func _stand(at: Vector2) -> void:
	var c: Climber = pk.player
	c.release_all()
	c.apply_pose(c.standing_pose(pk.world_of(at) + Vector2(0.0, 0.05)))
	for b: RigidBody3D in c.bodies.values():
		b.linear_velocity = Vector3.ZERO
		b.angular_velocity = Vector3.ZERO


## The six frames main.gd's sums give at the climber's place now: [[name, at, half], ...].
func frames() -> Array:
	var fr: Array = pk.cam_frame()
	var half_h := float(fr[0])
	var bias: Vector2 = fr[1]
	var cap := CAP
	if fr.size() > 3 and float(fr[3]) > 0.0:
		cap = float(fr[3])
	var half := half_h
	if half > cap:
		bias *= cap / half
		half = cap
	bias.y = maxf(bias.y, -DOWN)
	var aspect := float(SIZE.x) / float(SIZE.y)
	half = maxf(half, 4.0 / aspect * 1.2)
	var com := pk.player_at()
	var close_at := com + bias + Vector2(0.0, half * 0.08)
	var wide := maxf(half_h if bool(fr[2]) else 0.0, half * 2.0)
	var wide_at := com + (fr[1] as Vector2) + Vector2(0.0, wide * 0.08)
	var sx := REACH * wide * aspect
	var sy := REACH * wide
	print("LOOK frame: climber %s, zone half %.1f bias %s drawn %s; close half %.2f at %s; zoom half %.2f at %s" % [
		com, half_h, fr[1], fr[2], half, close_at, wide, wide_at])
	return [["close", close_at, half], ["zoom", wide_at, wide], ["look_left", wide_at + Vector2(-sx, 0.0), wide],
		["look_right", wide_at + Vector2(sx, 0.0), wide], ["look_up", wide_at + Vector2(0.0, sy), wide],
		["look_down", wide_at + Vector2(0.0, -sy), wide]]


func _shoot_set(id: String, first: bool) -> void:
	_free = false
	if id == "3.0":
		pk.warp("3.1")
		await secs(0.3)
		_stand(HOLE_STAND)
	else:
		pk.warp(id)
	await secs(6.5 if first else 3.0)  # (the area's banner clears; the climber settles)
	var rows := frames()
	for row: Array in rows:
		look(row[1], float(row[2]))
		await secs(0.35)
		await shot("a3_%s_%s" % [id.replace(".", "_"), row[0]])
	print("LOOK set %s: climber at %s" % [id, pk.player_at()])


## Smoothstep's inverse (peak_things _ease): u with u*u*(3 - 2u) = e.
func _uneased(e: float) -> float:
	var lo := 0.0
	var hi := 1.0
	for i in 40:
		var m := (lo + hi) * 0.5
		if m * m * (3.0 - 2.0 * m) < e:
			lo = m
		else:
			hi = m
	return (lo + hi) * 0.5


## The west horn held still at three moments of its cycle (the course's clock stopped there).
func _horn() -> void:
	var m: Dictionary = pk.things.movers["west_horn"]
	var mo: Dictionary = m.mo
	var t_out := float(mo.t_out)
	var h_out := float(mo.hold_out)
	var t_in := float(mo.t_in)
	var ph := float(mo.phase)
	var stroke := absf(float((mo.to as Array)[0]))
	var e := 0.4 / stroke
	var moments := [
		["horn_04_out", _uneased(e) * t_out],                          # 0.4 m out of the socket, on its way out
		["horn_04_short", t_out + h_out + _uneased(e) * t_in],         # 0.4 m back in from full out, on its way home
		["horn_full_out", t_out + h_out * 0.5]]                        # full out
	for mt: Array in moments:
		_hold_clock = float(mt[1]) - ph + 18.0 * 40.0
		for id: String in ["3.9", "3.10"]:
			_free = false
			pk.warp(id)
			await secs(2.5)
			var rows := frames()
			look(rows[0][1], float(rows[0][2]))
			await secs(0.35)
			print("LOOK %s: the horn's offset %s (stroke %.2f)" % [mt[0], m.offset, stroke])
			await shot("a3_%s_%s" % [mt[0], id.replace(".", "_")])
		look(Vector2(-325.0, 265.2), 2.0)  # close on R9's west end and its socket mouth
		await secs(0.35)
		await shot("a3_%s_r9_end" % mt[0])
	_hold_clock = -1.0
