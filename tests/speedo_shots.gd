extends Node
## The speedo designs on the real climber, in the ring's light and ink, for the contact sheets and for looking at.
##   -- --out=DIR [--only=id,id] [--mode=sheet|turn|dark|game]
## Top Dog Kit\speedos\contact.py puts the pictures together.
const Speedos = preload("res://core/speedos.gd")
var out := ""
var only := PackedStringArray()
var mode := "sheet"
var main: Node
var cam: Camera3D
var figure: Node3D

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.get_slice("=", 1)
		if a.begins_with("--only="): only = a.get_slice("=", 1).split(",")
		if a.begins_with("--mode="): mode = a.get_slice("=", 1)
	main = load("res://game/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(1.5).timeout
	main.show_screen("customize")
	await get_tree().create_timer(0.5).timeout
	var editor: Node = main.screens.customize
	figure = editor.preview
	editor.menu.visible = false
	main.lucha.visible = false
	cam = Camera3D.new()
	main.world.add_child(cam)
	main.set_process(false)
	cam.make_current()
	cam.fov = 30.0
	if mode == "dark":
		for n in main.find_children("*", "Light3D", true, false):
			n.light_energy *= 0.18
		for n in main.find_children("*", "WorldEnvironment", true, false):
			n.environment.ambient_light_energy *= 0.35
			n.environment.background_energy_multiplier *= 0.2
	var hips: Vector3 = figure.find_child("Pelvis", true, false).to_global(Vector3(0, 0.92, -0.08))
	var k := Feel.get_k("body_scale")
	var numbers: Array = []
	if only.is_empty():
		numbers = range(Speedos.FIRST, Speedos.FIRST + Speedos.DESIGNS.size())
	else:
		for id in only:
			numbers.append(int(id) if id.is_valid_int() else Speedos.number(id))
	for number: int in numbers:
		var skin: int = [1, 3, 2, 5][number % 4]
		Wardrobe.apply(figure, {"speedo": number, "skin": skin})
		var tag := "%02d" % (number - Speedos.FIRST + 1)
		if mode == "turn":
			for f in 12:
				await _shot(hips, 1.35 * k, PI + f * TAU / 12.0, 0.0, "%s_turn%02d" % [tag, f])
			for f in 8:
				await _shot(hips, 1.35 * k, PI + 0.4, 0.45, "%s_time%02d" % [tag, f])
			continue
		if mode == "game":
			await _shot(hips, 17.0 * k, PI, 0.0, tag + "_gfront")
			await _shot(hips, 17.0 * k, 0.0, 0.0, tag + "_gback")
			continue
		await _shot(hips, 1.35 * k, PI, 0.0, tag + "_front")
		await _shot(hips, 1.35 * k, 0.0, 0.0, tag + "_back")
		await _shot(hips, 1.35 * k, PI * 0.5, 0.0, tag + "_side")
	print("RESULT shots ", numbers.size())
	await main.quit_game()

func _shot(at: Vector3, far: float, turn: float, wait: float, tag: String) -> void:
	figure.rotation.y = turn
	cam.global_position = at + Vector3(0, far * 0.06, far)
	cam.look_at(at)
	if wait > 0.0:
		await get_tree().create_timer(wait).timeout
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var h := image.get_height()
	image.get_region(Rect2i((image.get_width() - h) / 2, 0, h, h)).save_png(out.path_join(tag + ".png"))
