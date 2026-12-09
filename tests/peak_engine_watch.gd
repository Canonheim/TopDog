extends Node
## THE ENGINE PASS, WATCHED (12-09, docs/peak/playtest/ENGINE_PASS_1209.md): the real game (main.tscn) in a small window,
## the new engine looks made in front of the camera, and the window saved as pictures. As tests/peak_watch.gd:
##   APPDATA=<scratch> Godot_console.exe --path . --audio-driver Dummy res://tests/peak_engine_watch.tscn -- --no-steam --out=DIR --watch=bursts,fx
## Scenes:
##   bursts  E3: the six new burst kinds side by side (chalk, snow, straw, flakes, leaf, feather) and red flakes by tone,
##           shot as they fly and as they settle
##   fx      E3 + E13: a leaves column with orbit, a feathers effect, and spores lit at two points (one warm, one cold)
##   trail   E1: a smoke trail let go from a point swinging like a censer
##   clock   E5 + E18: decos swaying, pulsing, sliding, on a belt, and one rattling over a rising mover
const SIZE := Vector2i(1280, 720)

var main: Node
var pk: Peak
var out := "user://peak_engine_watch"
var _free_cam := false
var _cam_at := Vector2.ZERO
var _cam_half := 5.0


func _ready() -> void:
	process_priority = 1000
	var scenes: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
		elif a.begins_with("--watch="):
			scenes = Array(a.get_slice("=", 1).split(","))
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
		print("WATCH no climber")
		get_tree().quit(1)
		return
	pk.dev_warp = true  # never the save
	_window()
	for s: String in scenes:
		if not has_method("_w_" + s):
			print("WATCH no scene ", s)
			continue
		print("WATCH scene ", s)
		await call("_w_" + s)
	get_tree().quit(0)


func _window() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(SIZE)
	DisplayServer.window_set_position(Vector2i(4000, 3000))


func _process(_delta: float) -> void:
	if main != null and main.get("_focus_notice") != null:
		(main.get("_focus_notice") as CanvasItem).visible = false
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
	print("WATCH shot ", path)


## A spot in the open a little over the climber's start, with the camera on it.
func spot() -> Vector2:
	var p := pk.player_at() + Vector2(0.0, 2.5)
	_free_cam = true
	_cam_at = p
	_cam_half = 3.2
	return p


func _w_bursts() -> void:
	var p := spot()
	await secs(0.5)
	var kinds := ["chalk", "snow", "straw", "flakes", "leaf", "feather"]
	for k in 2:
		for i in kinds.size():
			pk.zones.burst(p + Vector2(-4.5 + 1.8 * i, 1.2), kinds[i], 1.0, Vector2.UP, 0.6)
		pk.zones.burst(p + Vector2(0.0, -1.6), "flakes", 1.2, Vector2.UP, 0.6, Color("#D8262E"))
		await secs(0.35 if k == 0 else 0.05)
		await shot("bursts_%d_fly" % k)
		await secs(1.0)
		await shot("bursts_%d_settle" % k)
		await secs(1.5)


func _w_fx() -> void:
	var p := spot()
	var a: Dictionary = {}
	for ar: Dictionary in pk.areas:
		if str(ar.id) == "a0":
			a = ar
	var root := Node3D.new()
	pk.add_child(root)
	pk.zones._effect(a, {"type": "leaves", "rect": [p.x - 4.5, p.y - 2.5, p.x - 2.5, p.y + 2.5], "vel": [0.0, 1.2], "orbit": 1.5, "density": 3.0, "z": 0.5}, root)
	pk.zones._effect(a, {"type": "feathers", "rect": [p.x - 1.5, p.y - 2.5, p.x + 0.5, p.y + 2.5], "density": 6.0, "z": 0.5}, root)
	pk.zones._effect(a, {"type": "spores", "rect": [p.x + 1.0, p.y - 2.5, p.x + 5.0, p.y + 2.5], "density": 14.0, "tone": "#E8E0C8", "round": true, "z": 0.5,
		"lit_at": [[p.x + 2.0, p.y + 1.0, 1.2, "#FFF0C8"], [p.x + 4.0, p.y - 1.0, 1.2, "#9FD0FF"]]}, root)
	for t in [1.0, 2.5, 4.0]:
		await secs(t if t == 1.0 else 1.5)
		await shot("fx_%.1f" % t)
	root.queue_free()


func _w_trail() -> void:
	var p := spot()
	var t0 := pk.clock
	var next := 0.0
	for i in 270:
		var ang := deg_to_rad(28.0) * sin(TAU * (pk.clock - t0) / 3.0)
		var q := p + Vector2(0.0, 2.5) + Vector2(0.0, -3.5).rotated(ang)
		if pk.clock >= next:
			next = pk.clock + 1.0 / 6.0
			pk.zones.trail_puff(q, "smoke", 1.0, Color(0, 0, 0, 0), 0.6, 2.5, Vector2.UP)
		await get_tree().process_frame
		if i == 200 or i == 269:
			await shot("trail_%d" % i)


func _w_clock() -> void:
	var p := spot()
	var made: Array = []
	var rows := [
		[{"how": "sway", "mover": "", "amp": 14.0, "period": 2.0}, Vector2(-4.0, 1.5)],
		[{"how": "pulse", "mover": "", "amp": 0.3, "period": 2.0, "tint": "#FFD23F"}, Vector2(-2.0, 1.5)],
		[{"how": "slide", "mover": "", "to": [1.0, 0.0], "period": 2.0}, Vector2(0.0, 1.5)],
		[{"how": "belt", "mover": "", "path": [[p.x + 2.0, p.y], [p.x + 4.5, p.y], [p.x + 4.5, p.y + 2.0], [p.x + 2.0, p.y + 2.0]], "speed": 1.5, "at": 0.0}, Vector2(2.0, 0.0)],
	]
	for r: Array in rows:
		var n := LuchaKit.box(Vector3(0.25, 0.8, 0.25), Color("#D8262E"))
		pk.add_child(n)
		n.position = Vector3(p.x + (r[1] as Vector2).x, p.y + (r[1] as Vector2).y, 0.6)
		pk.things.followers.append([n, r[0], n.position, n.rotation.z, n.scale.y])
		made.append(n)
	for t in [0.4, 1.2]:
		await secs(t)
		await shot("clock_%.1f" % t)
	for n: Node3D in made:
		pk.things.followers = pk.things.followers.filter(func(f): return f[0] != n)
		n.queue_free()
