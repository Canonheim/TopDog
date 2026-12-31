extends Node
var failures := 0
var presses := 0

func try_press(menu: Menu3D) -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = menu.cam.unproject_position(menu.items[0].node.global_position)
	menu._unhandled_input(click)

func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1
func point_at(menu: Menu3D, at: Vector2) -> void:
	get_viewport().warp_mouse(at)
	var event := InputEventMouseMotion.new()
	event.position = at
	event.global_position = at
	event.relative = Vector2(5, 0)
	get_viewport().push_input(event, true)
	menu._unhandled_input(event)
	menu._process(0.016)
func _ready() -> void:
	var main = load("res://game/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(1.0).timeout
	Players._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	var menu: Menu3D = main.lucha.menus.pause
	main.show_screen("pause")
	menu.items[0].cb = func(): presses += 1
	var accept := InputEventAction.new()
	accept.action = "ui_accept"
	accept.pressed = true
	menu._unhandled_input(accept)
	await get_tree().create_timer(0.5).timeout
	try_press(menu)
	check(menu._dropping() and presses == 0, "First belt blocked while the last one falls")
	menu.close()
	menu.open()
	await get_tree().create_timer(0.25).timeout
	menu._unhandled_input(accept)
	check(menu._dropping() and presses == 0, "Reopening restarts the input guard")
	await get_tree().create_timer(0.65).timeout
	check(not menu._dropping() and presses == 0, "Early presses never replay")
	try_press(menu)
	check(presses == 1, "Click works after landing")
	var title: Menu3D = main.lucha.menus.title
	main.show_screen("title")
	title.open_attract()
	title.leave_attract()
	await get_tree().create_timer(0.5).timeout
	check(title._dropping(), "Title waits beyond the initial press delay")
	await get_tree().create_timer(0.4).timeout
	check(not title._dropping(), "Title unlocks after the last belt")
	main.show_screen("friends")
	var friends: Menu3D = main.lucha.menus.friends
	check(friends._dropping(), "Online rows participate in the entrance")
	main.lucha.online._fill_friends()
	check(friends._dropping(), "Refreshing mid-drop keeps replacement rows locked")
	await get_tree().create_timer(0.9).timeout
	main.lucha.online._fill_friends()
	check(not friends._dropping(), "Ordinary refresh remains immediate")
	var settings: LuchaSettings = main.lucha.settings
	for id in ["options", "controls"]:
		main.show_screen(id)
		check(settings._dropping(), id + " blocks input during entry")
		await get_tree().create_timer(1.5).timeout
		check(not settings._dropping(), id + " unlocks after landing")
	main.show_screen("pause")
	await get_tree().create_timer(0.9).timeout
	var at: Vector2 = main.cam.unproject_position(menu.items[0].node.global_position)
	point_at(menu, at)
	check(menu._pick(at) == 0, "The pointer finds a real menu option")
	if DisplayServer.get_name() != "headless":  # (no window, no pointer to move: the star follows the real one)
		check(menu.cursor.visible, "Star appears over a real menu option")
	point_at(menu, Vector2(-100, -100))
	check(not menu.cursor.visible, "Star disappears off menu options")
	var nav := InputEventAction.new()
	nav.action = "ui_down"
	nav.pressed = true
	menu._unhandled_input(nav)
	menu._process(0.016)
	check(menu.cursor.visible, "Keyboard/controller navigation keeps focus visible")
	point_at(menu, Vector2(-100, -100))
	check(not menu.cursor.visible, "Moving mouse restores hover-only star")
	point_at(menu, at)
	get_window().mouse_exited.emit()
	menu._process(0.016)
	check(not menu.cursor.visible, "Star hides when pointer leaves window")
	get_window().mouse_entered.emit()
	for screen in ["pause", "practice_ai", "options", "title"]:
		main.show_screen(screen)
		Players._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		main._process(0.0)
		check(not Players.focused, "Window focus loss is tracked on " + screen)
		Players._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
		main._process(0.0)
		check(Players.focused, "Window focus recovery is tracked on " + screen)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			main.show_screen("pause")
			Players._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
			await get_tree().create_timer(0.8).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(arg.get_slice("=", 1))
	print("RESULT ", failures)
	if DisplayServer.get_name() == "headless" or failures > 0:
		get_tree().quit(failures)
	else:
		main.quit_game()
