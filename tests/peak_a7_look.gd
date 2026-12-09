extends Node
## THE LOOK-AROUND FRAMES (the area pass, 12-09, note 245): for every challenge of an area (and every camera zone
## no challenge starts in), the climber stood at its start and the game's camera pointed by hand at the six frames
## the player can see: close, zoom, and the zoom slid left, right, up and down to the stick's full reach.
## Numbers from game/main.gd (_peak_camera): close half = the zone's half_h capped at 5.5 (or its `close`), the
## lean cut in proportion, the downward lean at most 1; zoom half = max(half_h, 2 x close) with the zone's whole
## lean; the aim the climber's middle + lean + half x 0.08; the look slides 0.85 x half x aspect across, 0.85 x half
## up or down.
##   gdl.sh 300 --path . --audio-driver Dummy res://tests/peak_a7_look.tscn -- --no-steam --area=a7 --out=DIR [--only=7.1,z2,w1]
## Run it with APPDATA pointed at a scratch folder: main reads the player's display setting.
## (The a7 remake's, 12-09: a copy of the a1 thread's scene with the three wides added: w1 lower, w2 middle, w3 upper,
## each half 22 about the stack, x -211, y 592 / 630 / 668.)
const SIZE := Vector2i(1280, 720)
const CAP := 5.5
const DOWN := 1.0
const REACH := 0.85
const DEFAULT_HALF := 4.2

var main: Node
var pk: Peak
var out := "user://peak_look"
var area := "a7"
const WIDES := [["w1", Vector2(-211.0, 592.0)], ["w2", Vector2(-211.0, 630.0)], ["w3", Vector2(-211.0, 668.0)]]
var only: Array = []
var _free := false
var _at := Vector2.ZERO
var _half := 5.0


func _ready() -> void:
	process_priority = 1000  # after main: the hand camera is set over the game's own
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
		elif a.begins_with("--area="):
			area = a.get_slice("=", 1)
		elif a.begins_with("--only="):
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
	var ar: Dictionary = {}
	for a in pk.areas:
		if str(a.get("id", "")) == area:
			ar = a
	if ar.is_empty():
		print("LOOK no area ", area)
		get_tree().quit(1)
		return
	for s: Array in sets(ar):
		if not only.is_empty() and not (str(s[0]) in only):
			continue
		await shoot_set(str(s[0]), s[1])
	for w: Array in WIDES:
		if not only.is_empty() and not (str(w[0]) in only):
			continue
		stand(Vector2(-228.0, 578.05))
		_at = w[1]
		_half = 22.0
		_free = true
		await ticks(3)
		await shot("%s_%s" % [area, w[0]])
		_free = false
	print("LOOK done")
	get_tree().quit(0)


func _window() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(SIZE)
	DisplayServer.window_set_position(Vector2i(4000, 3000))  # off every screen: it still draws


func _process(_delta: float) -> void:
	if main != null and main.get("_focus_notice") != null:
		(main.get("_focus_notice") as CanvasItem).visible = false
	if main != null and main.lucha != null and main.lucha.get("_banner") != null:
		(main.lucha.get("_banner") as Node3D).visible = false  # (the game's title banner and the area cards hide the frame's top)
	if main != null and main.get("_peak_hud") != null and is_instance_valid(main._peak_hud) and main._peak_hud.get("_area") != null:
		(main._peak_hud.get("_area") as Node3D).visible = false
	if _free and main != null:
		var cam: Camera3D = main.cam
		var dist := _half / tan(deg_to_rad(cam.fov * 0.5))
		cam.position = Vector3(_at.x + Peak.ORIGIN.x, _at.y + Peak.ORIGIN.y, dist)
		cam.look_at(Vector3(cam.position.x, cam.position.y, 0.0), Vector3.UP)


## [id, stand point]: each challenge at its anchor; each camera zone no anchor lies in, at the first route point in
## it (any challenge's move), else its middle. Zones are named z1, z2 ... in the area's order.
func sets(ar: Dictionary) -> Array:
	var res: Array = []
	var pts: Array = []
	for ch in ar.get("challenges", []):
		res.append([str(ch.id), Peak.v2(ch.anchor)])
		for m in ch.get("moves", []):
			pts.append(Peak.v2(m[1]))
			pts.append(Peak.v2(m[2]))
	var cams: Array = ar.get("cams", [])
	for k in cams.size():
		var r: Array = cams[k].rect
		var rect := Rect2(Vector2(minf(r[0], r[2]), minf(r[1], r[3])), Vector2(absf(r[2] - r[0]), absf(r[3] - r[1])))
		var has := false
		for ch in ar.get("challenges", []):
			if rect.grow(0.01).has_point(Peak.v2(ch.anchor)):
				has = true
		if has:
			continue
		var at := rect.get_center()
		for p: Vector2 in pts:
			if rect.has_point(p):
				at = p
				break
		res.append(["z%d" % (k + 1), at])
	return res


func shoot_set(id: String, at: Vector2) -> void:
	_free = false
	stand(at)
	await ticks(3)
	stand(at)
	await ticks(2)
	var com := pk.player_at()
	var fr: Array = pk.cam_frame()
	var half := float(fr[0])
	var bias: Vector2 = fr[1]
	var cap := CAP
	if fr.size() > 3 and float(fr[3]) > 0.0:
		cap = float(fr[3])
	var close := half
	var cbias := bias
	if close > cap:
		cbias = bias * (cap / half)
		close = cap
	cbias.y = maxf(cbias.y, -DOWN)
	var wide := maxf(half if bool(fr[2]) else 0.0, close * 2.0)
	var aspect := float(SIZE.x) / float(SIZE.y)
	var c_aim := com + cbias + Vector2(0.0, close * 0.08)
	var z_aim := com + bias + Vector2(0.0, wide * 0.08)
	print("LOOK set %s stand %s com %s zone half %.2f bias %s drawn %s -> close %.2f zoom %.2f" % [id, at, com, half, bias, fr[2], close, wide])
	var frames := [
		["close", c_aim, close],
		["zoom", z_aim, wide],
		["left", z_aim + Vector2(-REACH * wide * aspect, 0.0), wide],
		["right", z_aim + Vector2(REACH * wide * aspect, 0.0), wide],
		["up", z_aim + Vector2(0.0, REACH * wide), wide],
		["down", z_aim + Vector2(0.0, -REACH * wide), wide],
	]
	for f: Array in frames:
		stand(at)
		_at = f[1]
		_half = float(f[2])
		_free = true
		await ticks(2)
		await shot("%s_%s_%s" % [area, id, f[0]])
	_free = false


func ticks(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


## Stand the climber with its feet on a point (the course's metres), holding nothing.
func stand(at: Vector2) -> void:
	var c: Climber = pk.player
	c.release_all()
	c.apply_pose(c.standing_pose(pk.world_of(at) + Vector2(0.0, 0.05)))
	for b: RigidBody3D in c.bodies.values():
		b.linear_velocity = Vector3.ZERO
		b.angular_velocity = Vector3.ZERO


func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img.get_size() != SIZE:
		img.resize(SIZE.x, SIZE.y, Image.INTERPOLATE_LANCZOS)
	var path := out.path_join(name + ".jpg")
	img.save_jpg(path, 0.82)
	print("LOOK shot ", path)
