extends Node
## LA CHIMENEA, LOOKED AROUND (note 245, the area pass of 12-09: docs/peak/playtest/AREA_PASS_1209.md).
## COURSE-a3's tests/peak_a3_look.gd (and a4's stands) for a6: the real game (main.tscn) in a small window off screen;
## the climber stood at each challenge's start (and twice on the hall's floor, whose zone has no challenge), then the
## game's camera pointed by hand, by main.gd's own sums (_peak_camera), and saved: six frames a set.
##   close: the zone's half capped at 5.5 (or its `close`), its bias cut in proportion, the lean down at most 1,
##          aimed at the climber's middle + the bias + half x 0.08;
##   zoom:  half = max(the zone's half_h, 2 x close), aimed at the middle + the zone's whole bias + half x 0.08
##          (main.gd's wide_bias and shift);
##   look:  the zoom frame slid 0.85 x half x 16/9 across and 0.85 x half up or down (PEAK_LOOK_REACH).
##   Godot_console.exe --path . --audio-driver Dummy res://tests/peak_a6_look.tscn -- --no-steam --out=DIR [--sets=6.1,6.9]
## Run it with APPDATA pointed at a scratch folder: main reads the player's own display setting.
const SIZE := Vector2i(1280, 720)
const CAP := 5.5  # main.gd PEAK_CAM_HALF_MAX
const DOWN := 1.0  # PEAK_CAM_DOWN_MAX
const REACH := 0.85  # PEAK_LOOK_REACH
const SETS := ["6.0w", "6.0e", "6.1", "6.2", "6.3", "6.3z", "6.4", "6.4z", "6.5", "6.6", "6.6z", "6.7", "6.8", "6.8z",
	"6.9", "6.9z"]
## The hall floor's zone (-296..-236, 476..484) has no challenge and is 60 m long: stood at twice, on the landing by
## the well (6.0w) and on the floor by the banked mouths and the hut (6.0e). And five challenges whose start lies in
## the zone before theirs (the game picks the smaller), seen again inside their own zone ("z"): the climber held
## still (pinned) where the route takes it: up 6.3's second column, on 6.4's third bellows, on 6.6's second anvil,
## on 6.8's first grate, on 6.9's third step.
const STANDS := {"6.0w": ["6.1", Vector2(-292.6, 480.0)], "6.0e": ["6.1", Vector2(-254.0, 478.5)],
	"6.3z": ["6.3", Vector2(-262.8, 506.0), true], "6.4z": ["6.4", Vector2(-274.5, 516.6), true],
	"6.6z": ["6.6", Vector2(-250.8, 527.6), true], "6.8z": ["6.8", Vector2(-246.0, 557.2), true],
	"6.9z": ["6.9", Vector2(-240.0, 576.0), true]}

var main: Node
var pk: Peak
var out := "user://peak_a6_look"
var _free := false
var _at := Vector2.ZERO
var _half := 5.0


func _ready() -> void:
	process_priority = 1000  # after main: the camera set here is the one drawn
	var sets: Array = SETS.duplicate()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
		elif a.begins_with("--sets="):
			sets = Array(a.get_slice("=", 1).split(","))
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
	get_tree().quit(0)


func _window() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(SIZE)
	DisplayServer.window_set_position(Vector2i(4000, 3000))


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
	if STANDS.has(id):
		pk.warp(str(STANDS[id][0]))
		await secs(0.3)
		_stand(STANDS[id][1])
		if (STANDS[id] as Array).size() > 2:
			_pin(true)
	else:
		pk.warp(id)
	await secs(6.5 if first else 3.0)  # (the area's banner clears; the climber settles)
	var rows := frames()
	for row: Array in rows:
		look(row[1], float(row[2]))
		await secs(0.35)
		await shot("a6_%s_%s" % [id.replace(".", "_"), row[0]])
	print("LOOK set %s: climber at %s" % [id, pk.player_at()])
	_pin(false)


func _pin(on: bool) -> void:
	for b: RigidBody3D in pk.player.bodies.values():
		b.freeze = on
		b.linear_velocity = Vector3.ZERO
		b.angular_velocity = Vector3.ZERO
