extends Node
## Lightning's sky view with the world's ink pass and with its own empty one (12-31): the same frame drawn both ways must be
## the same picture. Also: the strike lands on the same point measured on a dressed piece's own mesh as on its recoloured one.
## Needs a window.  Godot --path . res://tests/lightning_look_probe.tscn -- --no-steam [--out=DIR]
const Effect = preload("res://ui3d/lightning_effect.gd")
const Foreground = preload("res://ui3d/lightning_foreground.gd")
const Prep = preload("res://ui3d/lock_effect_preparation.gd")
var fails := 0


func check(ok: bool, what: String) -> void:
	print("ok " if ok else "FAIL ", what)
	if not ok: fails += 1


func _ready() -> void:
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.trim_prefix("--out=")
	Wardrobe.profiles[Wardrobe.selected].effect = "lightning"
	Wardrobe.profiles[Wardrobe.selected].skin = 2
	var main = load("res://game/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main._start_practice()
	for i in 3600:
		if not main.game.live_climbers().is_empty(): break
		await get_tree().process_frame
	await get_tree().create_timer(.7).timeout
	check(Prep.is_prepared("lightning"), "prepared by the match's own loading")
	var c: Climber = main.game.live_climbers()[0]
	var cold := 0
	for item in Effect.skin_meshes(c):
		if not Effect.vertex_cache.has(Effect.shape_of(item)): cold += 1
		var worn := -INF
		var own := -INF
		for s in item.mesh.get_surface_count():
			for p in item.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]: worn = maxf(worn, (item.global_transform * p).y)
		for p in Effect.vertices(Effect.shape_of(item)): own = maxf(own, (item.global_transform * p).y)
		if absf(worn - own) > 0.0005: check(false, "%s: the top at %.4f worn, %.4f own" % [item.name, worn, own])
	check(cold == 0, "every piece measured beforehand (%d not)" % cold)
	main.game._rpc_freeze(c.climber_id, c.pose(), "made", "locked", 2.0, 2.0, true)
	var fx = c.get_node_or_null("LightningStrike")
	check(fx != null, "it strikes")
	var over = Foreground.ensure(main.cam)
	main.set_process(false)
	main.cam.global_position = fx.impact + Vector3(0, .45, 4.2)
	main.cam.look_at(fx.impact + Vector3(0, .45, 0), Vector3.UP)
	while fx.age < Effect.STRIKE_START + .04: await get_tree().process_frame
	fx.set_process(false)
	var pics: Array[Image] = []
	for own in [false, true, true]:
		over.eye.compositor = Compositor.new() if own else null
		for i in 8: await RenderingServer.frame_post_draw
		pics.append(over.view.get_texture().get_image())
		if out != "": pics[-1].save_png("%s/sky_%d.png" % [out, pics.size()])
	var seen := 0
	var most := [0.0, 0.0]
	for y in pics[0].get_height():
		for x in pics[0].get_width():
			var a := pics[1].get_pixel(x, y)
			if a.a > .05: seen += 1
			for k in 2:
				var b := pics[k * 2].get_pixel(x, y)
				most[k] = maxf(most[k], maxf(maxf(absf(a.r - b.r), absf(a.g - b.g)), maxf(absf(a.b - b.b), absf(a.a - b.a))))
	check(seen > 1000, "clouds in the picture (%d pixels)" % seen)
	check(most[0] <= maxf(most[1], 0.005), "the same picture with its own empty pass (most %.4f a pixel; two alike %.4f)" % [most[0], most[1]])
	print("LIGHTNING LOOK fails=", fails)
	get_tree().quit(1 if fails else 0)
