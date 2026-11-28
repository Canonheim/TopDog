extends Node
## THE STAR WIPE, WATCHED (Parker 11-20): the real game from its title, the solo climb started through
## main.start_peak_wiped(), the screen saved as the star closes, while it is black, and as it opens on the
## station. Run it with APPDATA pointed at a scratch folder (main reads the player's own settings):
##   Godot --path . --audio-driver Dummy res://tests/star_wipe_probe.tscn -- --no-steam --out=DIR
## THE STAR KEEPS TURNING (Parker 11-28): it also times every frame while LOADING shows and prints the
## longest. The climb's first build used to hold one frame for seconds (the star stood still); built a
## slice a frame now, no frame should run much past a 60 Hz frame or two.
var out := "user://star_wipe"
var main: Node
var n := 0
var _last_us := 0
var _loading_frames := 0
var _loading_s := 0.0
var _longest_ms := 0.0
var _long: Array = []  # the frames over 50 ms: "ms at s"
var _built_at := -1.0  # when the mountain was whole, seconds into LOADING
var _player_at := -1.0  # when the climber was in


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.get_slice("=", 1)
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://game/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(1.5).timeout
	get_window().size = Vector2i(1280, 720)
	await get_tree().create_timer(0.5).timeout
	await shot("0_title")
	main.start_peak_wiped()
	var t0 := Time.get_ticks_msec()
	var marks := [0.15, 0.3, 0.45]
	for m in marks:
		while (Time.get_ticks_msec() - t0) / 1000.0 < m:
			await get_tree().process_frame
		await shot("1_closing_%03d" % int(m * 1000))
	while main._wiping and main._wipe.material.get_shader_parameter("open") > 0.02:
		await get_tree().process_frame
	await shot("2_black")
	while main._wiping and main._wipe.material.get_shader_parameter("open") < 0.25:
		await get_tree().process_frame
	await shot("3_opening_a")
	while main._wiping and main._wipe.material.get_shader_parameter("open") < 0.6:
		await get_tree().process_frame
	await shot("3_opening_b")
	while main._wiping:
		await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
	await shot("4_station")
	print("WIPE done in %.2f s" % ((Time.get_ticks_msec() - t0) / 1000.0))
	print("WIPE loading shown %.2f s over %d frames; the longest frame %.0f ms" % [_loading_s, _loading_frames, _longest_ms])
	# NEAR THINGS FIRST (Parker 11-28): only the areas round the start are dressed behind the star; the rest are
	# dressed in play. --warp=ID jumps to a far challenge straight away and saves the screen: it must be dressed.
	var pk: Peak = main.game.peak
	print("WIPE areas still to dress as the star opens: ", ", ".join(pk._undressed.keys()))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--warp="):
			pk.dev_warp = true
			pk.warp(a.get_slice("=", 1))
			await get_tree().create_timer(2.0).timeout
			await shot("5_warp_" + a.get_slice("=", 1).replace(".", "_"))
			print("WIPE after the warp, still to dress: ", ", ".join(pk._undressed.keys()))
	var t1 := Time.get_ticks_msec()
	while not pk._undressed.is_empty() and Time.get_ticks_msec() - t1 < 120000:
		await get_tree().process_frame
	print("WIPE the whole mountain dressed %.1f s after the star opened" % ((Time.get_ticks_msec() - t1) / 1000.0))
	print("WIPE the mountain whole at %.2f s, the climber in at %.2f s; frames over 50 ms: %s" % [_built_at, _player_at, ", ".join(_long)])
	get_tree().quit()


## Every frame while LOADING shows: how long since the last one.
func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	var shown: bool = main != null and main.get("_loading") != null and main._loading.visible
	if shown and _last_us > 0:
		var gap := (now - _last_us) / 1000.0
		_loading_frames += 1
		_loading_s += gap / 1000.0
		_longest_ms = maxf(_longest_ms, gap)
		if gap > 50.0:
			_long.append("%d ms at %.1f s" % [int(gap), _loading_s])
		if _built_at < 0.0 and main.game.peak != null:
			_built_at = _loading_s
		if _player_at < 0.0 and main.game.peak != null and main.game.peak.player != null:
			_player_at = _loading_s
	_last_us = now


func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.resize(640, 360, Image.INTERPOLATE_BILINEAR)
	img.save_jpg(out.path_join(name + ".jpg"), 0.85)
	print("WIPE shot ", name)
