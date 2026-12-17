extends Node
## DEL MAR AND MOUNTAIN FRAMES (the TD Environment Maker): shoots the plaza's cameras
## (the mountains behind the town), then builds DelMarScenery, sinks the mountains as
## the game does for Del Mar, and shoots the Del Mar cameras.
## -- --out=DIR (writes dm_<name>.png)  --mountains=new (the modelled PlazaMountains in
## place of whatever the plaza built, to review them before they're wired in)
## --plaza-only (stop after the plaza's cameras)  --flag (the Peak's summit flag shown)
## --cards=a,b,c,d (kit models to stand as the four ranges' painted cards, with
## --mountains=new: tries PlazaMountains' card path with models that have landed)
## --jpg (writes JPEG)  The window is small and off every screen: main would maximise it.
const PLAZA_CAMS := [
	["title", Vector3(0.0, 2.13, 10.47), Vector3(0.0, 1.83, 0.0)],
	["lobby", Vector3(-5.5, 5.85, 31.0), Vector3(-5.5, 4.85, 0.0)],
	["plaza_wide", Vector3(14.0, 3.0, 32.0), Vector3(14.0, 2.5, 0.0)],
	["plaza_high", Vector3(0.0, 15.0, 10.47), Vector3(0.0, 14.7, 0.0)],
	["plaza_left", Vector3(-14.0, 3.0, 32.0), Vector3(-14.0, 2.5, 0.0)],
	["play_35m", Vector3(0.0, 35.0, 14.0), Vector3(0.0, 34.7, 0.0)],
	["play_55m", Vector3(0.0, 55.0, 18.0), Vector3(0.0, 54.7, 0.0)],
	["play_35m_side", Vector3(12.0, 35.0, 20.0), Vector3(12.0, 34.7, 0.0)],
	["play_20m", Vector3(0.0, 20.27, 6.71), Vector3(0.0, 19.97, 0.0)],
	# the Peak of DeGayo through a long lens (fov 11), to review its detail
	["peak_tele", Vector3(-5.5, 5.85, 31.0), Vector3(-290.0, 92.0, -700.0), 14.0],
]
const CAMS := [
	["start", Vector3(102.5, 2.8, 13.1), Vector3(102.5, 2.5, 0.0)],
	["wide", Vector3(114.0, 3.2, 25.8), Vector3(114.0, 2.9, 0.0)],
	["far", Vector3(126.0, 5.0, 31.0), Vector3(126.0, 4.5, 0.0)],
	["results", Vector3(98.5, 2.0, 9.0), Vector3(98.5, 1.5, 0.0)],
	["midpan", Vector3(51.0, 2.5, 11.8), Vector3(51.0, 2.2, 0.0)],
	["beach", Vector3(76.0, 2.0, 12.0), Vector3(82.0, 0.0, -10.0)],
	["aerial", Vector3(110.0, 70.0, 60.0), Vector3(120.0, 0.0, -90.0)],
	# the far shore's hills straight on, and the three far isles (890 to 1,110 m out)
	["far_shore", Vector3(114.0, 3.2, 25.8), Vector3(150.0, 9.0, -296.0), 16.0],
	["far_shore_point", Vector3(114.0, 3.2, 25.8), Vector3(232.0, 6.0, -296.0), 9.0],
	["isles", Vector3(640.0, 2.8, 13.1), Vector3(640.0, 9.0, -1000.0), 12.0],
]


var _jpg := false


func _window() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	DisplayServer.window_set_position(Vector2i(4000, 3000))  # off every screen: it still draws


func _ready() -> void:
	var out := "user://dm_frames"
	var new_mountains := false
	var plaza_only := false
	var flag := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
		elif a == "--mountains=new":
			new_mountains = true
		elif a == "--plaza-only":
			plaza_only = true
		elif a == "--flag":
			flag = true
		elif a == "--jpg":
			_jpg = true
		elif a.begins_with("--cards="):
			PlazaMountains.range_cards = Array(a.get_slice("=", 1).split(","))
	DirAccess.make_dir_recursive_absolute(out)
	var main = load("res://game/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(0.5).timeout
	_window()
	await get_tree().create_timer(2.5).timeout
	_window()
	var lucha = main.lucha
	if new_mountains:
		for m in lucha._mountains:
			if is_instance_valid(m[0]):
				(m[0] as Node3D).queue_free()
		lucha._mountains.clear()
		var plaza: Node3D = main.world.find_child("Plaza", true, false)
		for m in PlazaMountains.build(plaza, Stage.PLAZA_GROUND):
			lucha._mountains.append(m)
		lucha._mountains_t = 0.0
		for m in lucha._mountains:
			var n: Node3D = m[0]
			print("MOUNTAIN %s at %s, yaw %.2f, sinks %.1f m" % [n.name, n.position, n.rotation.y, float(m[2])])
	var cam := Camera3D.new()
	cam.fov = 34.0
	get_tree().root.add_child(cam)
	PlazaMountains.peak_flag(flag)
	for c in PLAZA_CAMS:
		await _shoot(cam, c, out)
	if plaza_only:
		get_tree().quit()
		return
	# Del Mar: the scenery, and the mountains sunk (the game's option B).
	var scenery := DelMarScenery.new()
	main.world.add_child(scenery)
	scenery.build()
	for i in 60:
		lucha.mountains_down(true, 1.0 / 30.0)
		scenery.tick(1.0 / 30.0)
	# main.gd drives mountains_down(Del Mar on?) every frame, and no Del Mar match is
	# running here, so it would raise them again: keep them down by leaving the list.
	for m in lucha._mountains:
		if is_instance_valid(m[0]):
			(m[0] as Node3D).visible = false
	lucha._mountains.clear()
	for c in CAMS:
		await _shoot(cam, c, out)
	get_tree().paused = false
	get_tree().quit()


func _shoot(cam: Camera3D, c: Array, out: String) -> void:
	cam.position = c[1]
	cam.fov = float(c[3]) if c.size() > 3 else 34.0
	cam.look_at(c[2], Vector3.UP)
	cam.make_current()
	await get_tree().create_timer(0.4).timeout
	for n in get_tree().root.get_children():
		if n.get("_focus_notice") != null:
			(n.get("_focus_notice") as CanvasItem).visible = false  # (the window is off screen and unfocused on purpose)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if _jpg:
		img.save_jpg(out + "/dm_" + str(c[0]) + ".jpg", 0.85)
	else:
		img.save_png(out + "/dm_" + str(c[0]) + ".png")
	print("SHOT ", c[0])
