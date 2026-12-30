extends Node
## THE LOADING SCREEN, LOOKED AT: the card alone at a few fill levels, for the duel and the Peak.
##   Godot --path . res://tests/loading_look.tscn -- --no-steam --out=DIR [--size=1920x1080] [--only=peak_55]
## Frame times with the card up are printed, so it can be seen that it costs the load nothing.
var out := "user://loading_look"
var only := ""
var want := Vector2i(1920, 1080)


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
		if a.begins_with("--only="):
			only = a.get_slice("=", 1)
		if a.begins_with("--size="):
			var p := a.get_slice("=", 1).split("x")
			want = Vector2i(int(p[0]), int(p[1]))
	DirAccess.make_dir_recursive_absolute(out)
	get_window().mode = Window.MODE_WINDOWED
	get_window().size = want
	for peak in [false, true]:
		for fill in [0.0, 0.55, 1.0]:
			var tag := "%s_%02d" % ["peak" if peak else "duel", int(fill * 100)]
			if only != "" and not tag in only.split(","):
				continue
			await _look(peak, fill, tag)
	get_tree().quit()


func _look(peak: bool, fill: float, tag: String) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	var t0 := Time.get_ticks_usec()
	var card: Control = load("res://ui/loading_screen.gd").new()
	card.peak_mode = peak
	layer.add_child(card)
	var built := (Time.get_ticks_usec() - t0) / 1000.0
	card.set_progress(fill, "Building the climb…" if peak else "Preparing player effects…")
	var waits := 40
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--frames="):
			waits = int(a.get_slice("=", 1))
	for i in waits:
		await get_tree().process_frame
	card.progress = fill
	var t1 := Time.get_ticks_usec()
	for i in 60:
		card.progress = fill
		await get_tree().process_frame
	print("LOADING_LOOK %s: built in %.1f ms, %.2f ms a frame" % [tag, built, (Time.get_ticks_usec() - t1) / 60000.0])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, tag])
	layer.queue_free()
	await get_tree().process_frame
