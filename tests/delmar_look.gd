extends Node
## DEL MAR, LOOKED AT in a real match (its water, its line, its pier), from where the match camera goes: the start, then
## out and up as the tower grows. -- --out=DIR [--only=a,b] [--jpg] [--cam=name:x,y,z[,lookx,looky,lookz[,fov]]]
## --mode=practice looks at the plaza instead (with --cam=..., one per view).
## --time prints each view's frame time with vsync off. The plain cameras look straight back at the play plane, as the match's does (fov 34).
const CAMS := {
	"start": Vector3(102.5, 2.8, 13.1), "wide": Vector3(112.0, 5.0, 25.8), "left": Vector3(96.0, 4.0, 20.0),
	"up10": Vector3(108.0, 10.0, 20.0), "up20": Vector3(114.0, 20.0, 28.0), "up35": Vector3(122.0, 35.0, 31.0),
	"out": Vector3(140.0, 12.0, 31.0), "outup": Vector3(150.0, 30.0, 31.0), "far": Vector3(175.0, 45.0, 31.0),
}
const LOOKS := {
	"aerial": [Vector3(110, 75, 60), Vector3(110, 0, -90), 40.0], "row": [Vector3(100, 3.0, 2.0), Vector3(84, 0.5, -34), 30.0],
	"beach": [Vector3(92, 3.5, 16), Vector3(72, -0.5, 0), 40.0], "pan": [Vector3(51.0, 2.5, 11.8), Vector3(51.0, 2.2, 0.0), 34.0],
	"row_far": [Vector3(112, 5.0, -20), Vector3(104, 1.0, -100), 34.0],
}
var out := "user://delmar_look"
var jpg := false


func _ready() -> void:
	var only: Array = []
	var extra := {}
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
		elif a == "--jpg":
			jpg = true
		elif a.begins_with("--only="):
			only = Array(a.get_slice("=", 1).split(","))
		elif a.begins_with("--cam="):
			var nm := a.get_slice("=", 1).get_slice(":", 0)
			var v := a.get_slice(":", 1).split_floats(",")
			extra[nm] = [Vector3(v[0], v[1], v[2]), Vector3(v[3], v[4], v[5]) if v.size() > 5 else Vector3(v[0], v[1] - 0.3, 0.0), v[6] if v.size() > 6 else 34.0]
	DirAccess.make_dir_recursive_absolute(out)
	var main = load("res://game/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(1.5).timeout
	get_window().mode = Window.MODE_WINDOWED
	get_window().size = Vector2i(1280, 720)
	# --mode=NAME looks at another arena the same way (12-23: "practice" is the plaza)
	var mode := "delmar"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mode="):
			mode = a.get_slice("=", 1)
	main.practice_settings.practice_mode = mode
	main._start_practice()
	while main.game.phase == "loading":
		await get_tree().process_frame
	await get_tree().create_timer(2.5).timeout
	var cam := Camera3D.new()
	cam.fov = 34.0
	cam.far = main.cam.far
	get_tree().root.add_child(cam)
	if main.lucha != null and main.lucha.get("hud") is Node3D:
		main.lucha.hud.visible = false
	var shots := {}
	for k in CAMS:
		shots[k] = [CAMS[k], CAMS[k] - Vector3(0, 0.3, CAMS[k].z), 34.0]
	shots.merge(LOOKS)
	if not extra.is_empty():
		shots = extra
	for k in shots:
		if not only.is_empty() and not k in only:
			continue
		cam.position = shots[k][0]
		cam.look_at(shots[k][1])
		cam.fov = shots[k][2]
		cam.make_current()
		await get_tree().create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		if jpg:
			img.save_jpg("%s/%s.jpg" % [out, k], 0.9)
		else:
			img.save_png("%s/%s.png" % [out, k])
		if "--time" in OS.get_cmdline_user_args():
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			var t0 := Time.get_ticks_usec()
			for i in 240:
				await get_tree().process_frame
			print("DELMAR_TIME %s: %.2f ms a frame, %d draws, %d k triangles" % [k, (Time.get_ticks_usec() - t0) / 240000.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	print("DELMAR_LOOK done: %d draw calls" % RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	main.quit_game()
