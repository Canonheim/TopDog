extends Node
## The title's XP belt: the level curve, its fill, the cap, where it shows, and that it fits 16:10 and 4:3 windows.
## res://tests/xp_display_probe.tscn -- --no-steam [--shots=DIR]   (the window sizes and the shots need a window)
const Progression = preload("res://core/player_progression.gd")
var fails := 0
var shots := ""


func check(ok: bool, what: String, detail: Variant = "") -> void:
	fails += 0 if ok else 1
	print("%s  %s  [%s]" % ["PASS" if ok else "FAIL", what, detail])


func shot(nm: String) -> void:
	if shots != "" and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shots.path_join(nm + ".png"))


func show_total(bar: Node3D, total: int) -> void:
	bar.confirmed_xp = total  # (all of it synced: XP still waiting for Steam is the amber part)
	bar.set_progress(Progression.snapshot(total))


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots = a.get_slice("=", 1)
	check(Progression.snapshot(-1).xp == 0, "XP below nothing is nothing")
	check(Progression.snapshot(9999).level == 1, "9,999 XP is still level 1")
	check(Progression.snapshot(10000).level == 2 and Progression.snapshot(10000).xp == 0, "10,000 XP is level 2 exactly")
	check(Progression.snapshot(21000).level == 3, "level 3 takes 11,000 more")
	var sum := 0
	for level in range(1, Progression.MAX_LEVEL):
		sum += Progression.required_xp(level)
	check(sum == Progression.MAX_TOTAL, "the cap is every level's XP added up", sum)
	check(Progression.snapshot(sum - 1).level == 99 and Progression.snapshot(sum).level == 100 and Progression.snapshot(sum).fraction == 1.0, "level 100 at the cap, not before")
	var main = load("res://game/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(2.0).timeout
	main.lucha.title_attract = false
	main.show_screen("title")
	await get_tree().create_timer(1.5).timeout
	var bar = main.lucha.xp_display
	show_total(bar, 0)
	check(bar.visible and not bar.fill.visible, "the title shows the belt, empty at 0 XP")
	show_total(bar, 5000)
	check(is_equal_approx(bar.fill.scale.x, bar.meter_width * 0.5), "half a level fills half the meter", bar.fill.scale.x)
	await shot("xp_half")
	show_total(bar, Progression.MAX_TOTAL)
	check(bar.amount_text.text == "MAX LEVEL", "the cap reads MAX LEVEL", bar.amount_text.text)
	main.show_screen("practice_settings")
	check(not bar.is_visible_in_tree(), "it is the title's only")
	main.show_screen("title")
	await get_tree().create_timer(0.5).timeout
	await shot("xp_title")
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		for window_size in [Vector2i(1280, 800), Vector2i(1024, 768)]:
			DisplayServer.window_set_size(window_size)
			await get_tree().create_timer(0.5).timeout
			var view := get_viewport().get_visible_rect()
			check(absf(view.size.aspect() - Vector2(window_size).aspect()) < 0.02, "the view takes the window's shape", view.size)
			for corner in [Vector3(-2.58, -0.99, 0), Vector3(2.58, 1.08, 0)]:
				var pixel: Vector2 = main.cam.unproject_position(bar.to_global(corner))
				check(view.has_point(pixel), "the belt's corner is on the screen at %d x %d" % [window_size.x, window_size.y], pixel)
			await shot("xp_%d" % window_size.x)
	print("XP DISPLAY RESULT fails=%d" % fails)
	get_tree().quit(1 if fails > 0 else 0)
