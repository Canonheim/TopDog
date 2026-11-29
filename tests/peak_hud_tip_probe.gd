extends Node
## THE HUD'S SEE-THROUGH AND THE ZOOM TIP (notes 178 and 183, the CODE-ZONES thread of the 11-28 change pass), in the
## real game, headless: the Peak started as from the menu, the climber held at one of the long jumps.
##   178: a body point set under the mountain map fades it (and only it) to 25% in about a quarter second, and it
##        comes back when clear; a body flickering in and out on the edge doesn't make it flicker.
##   183: arriving at a long jump the tip shows the zoom bind's PICTURE, the keyboard's SHIFT on the keyboard and
##        the pad's LT on a pad (swapping when the device changes), for 5 s, then goes; not again while you stay;
##        back after you've been 10 m away and come back.
##   gdl.sh 600 --headless --path . res://tests/peak_hud_tip_probe.tscn
var fails := 0
var main


func _check(what: String, ok: bool, detail = "") -> void:
	print("%s  %s  [%s]" % ["PASS" if ok else "FAIL", what, str(detail)])
	if not ok:
		fails += 1


func _wait(s: float) -> void:
	var until := Time.get_ticks_msec() + int(s * 1000.0)
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame


func _ready() -> void:
	main = load("res://game/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await _wait(1.2)
	main.lucha.title_attract = false
	main._start_peak()
	var waited := 0.0
	while waited < 60.0 and (main.game.peak == null or main._peak_hud == null or main.game.peak.player == null or main.game.peak.player.live_time < 0.5):
		await _wait(0.25)
		waited += 0.25
	var peak: Peak = main.game.peak
	var hud: PeakHud = main._peak_hud
	print("(the Peak took %.1f s; peak %s, hud %s, player %s)" % [waited, peak != null, hud != null, peak != null and peak.player != null])
	_check("the Peak is up with its HUD", peak != null and hud != null and peak.player != null)
	if peak == null or hud == null or peak.player == null:
		get_tree().quit(1)
		return
	main.screen = "hud"
	# ---------------------------------------------------------------- 178
	var cam: Camera3D = main.cam
	await _wait(0.3)
	var box := hud.see_rect("mountain")
	_check("the mountain map has a box on the screen", box.has_area(), box)
	# THE POINTS ARE TAKEN AFRESH EVERY FRAME (11-29: the game camera is still easing in, and the HUD rides it, so a
	# world point taken once drifts off the mountain's box on the screen; the old one-shot point failed the edge and
	# the hold checks for that reason, counted below as `stale`)
	var vs := get_viewport().get_visible_rect().size
	var under_at := func() -> Vector3:
		return cam.project_position(hud.see_rect("mountain").get_center(), cam.global_position.z)
	var clear_at := func() -> Vector3:
		return cam.project_position(vs * Vector2(0.6, 0.4), cam.global_position.z)
	var stale: Vector3 = under_at.call()
	var stale_off := 0
	var frames := 0
	var t0 := Time.get_ticks_msec()
	var faded_in := -1.0
	while Time.get_ticks_msec() - t0 < 900:
		hud.set_body([under_at.call()])
		main.set("_peak_hud", null)  # (the game's own call would hand it the real climber: held off for the check)
		await get_tree().process_frame
		main.set("_peak_hud", hud)
		frames += 1
		if not hud.see_rect("mountain").has_point(cam.unproject_position(stale)):
			stale_off += 1
		if faded_in < 0.0 and hud.see_alpha("mountain") <= 0.26:
			faded_in = (Time.get_ticks_msec() - t0) / 1000.0
	_check("178: a body behind the mountain fades it to 25% in about a quarter second", faded_in > 0.1 and faded_in < 0.45, "%.2f s, at %.2f" % [faded_in, hud.see_alpha("mountain")])
	_check("178: ...and only it (the odometer stays solid)", hud.see_alpha("odometer") > 0.99, hud.see_alpha("odometer"))
	# on the edge: in and out every 0.1 s
	var lowest_high := 0.0
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1200:
		var on := ((Time.get_ticks_msec() - t0) / 100) % 2 == 0
		hud.set_body([under_at.call()] if on else [clear_at.call()])
		main.set("_peak_hud", null)
		await get_tree().process_frame
		main.set("_peak_hud", hud)
		frames += 1
		if not hud.see_rect("mountain").has_point(cam.unproject_position(stale)):
			stale_off += 1
		lowest_high = maxf(lowest_high, hud.see_alpha("mountain"))
	_check("178: a body on the edge (in and out every 0.1 s) doesn't make it flicker", lowest_high < 0.3, "it rose to %.2f at most" % lowest_high)
	t0 = Time.get_ticks_msec()
	var back := -1.0
	while Time.get_ticks_msec() - t0 < 1500:
		hud.set_body([clear_at.call()])
		main.set("_peak_hud", null)
		await get_tree().process_frame
		main.set("_peak_hud", hud)
		if back < 0.0 and hud.see_alpha("mountain") >= 0.999:
			back = (Time.get_ticks_msec() - t0) / 1000.0
	_check("178: clear of it, it comes back after its hold", back > 0.3 and back < 0.9, "%.2f s" % back)
	print("(the cause: a point taken once was off the mountain's box in %d of %d frames as the camera eased)" % [stale_off, frames])
	# ---------------------------------------------------------------- 183
	peak.long_jump_near(Vector2.ZERO)  # (builds the list)
	var jumps: Array = peak._long_jumps
	_check("183: the long jumps are known", not jumps.is_empty(), jumps.size())
	if jumps.is_empty():
		get_tree().quit(1)
		return
	var jump: Vector2 = jumps[0][0]
	var c := peak.player
	Players.last_device = Players.KBM
	var hold_at := func(p: Vector2) -> void:
		var d := peak.world_of(p) - c.centre_of_mass()
		var pose := c.pose()
		for k in range(0, pose.size(), 3):
			pose[k] += d.x
			pose[k + 1] += d.y
		c.apply_pose(pose)
		for b: RigidBody3D in c.bodies.values():
			b.linear_velocity = Vector3.ZERO
	hold_at.call(jump + Vector2(20, 0))
	await _wait(0.3)
	t0 = Time.get_ticks_msec()
	var shown_s := 0.0
	var first_tex: Texture2D = null
	var pad_tex: Texture2D = null
	var swapped := false
	while Time.get_ticks_msec() - t0 < 7500:
		hold_at.call(jump)
		var el := (Time.get_ticks_msec() - t0) / 1000.0
		Players.last_device = 0 if el > 2.0 and el < 3.0 else Players.KBM  # a second on a pad, mid-tip
		await get_tree().process_frame
		if hud._tip_text != "":
			shown_s = el
			var sp: Sprite3D = null
			for ch in hud._tip_words.get_children():
				if ch is Sprite3D and not (ch as Node).is_queued_for_deletion():
					sp = ch
			if sp != null:
				if el < 2.0 and first_tex == null:
					first_tex = sp.texture
				if el > 2.3 and el < 2.9:
					pad_tex = sp.texture
	Players.last_device = Players.KBM
	_check("183: on the keyboard the tip shows SHIFT's key cap", first_tex != null and first_tex.resource_path.ends_with("keyboard_shift.png"), first_tex.resource_path if first_tex != null else "no picture")
	_check("183: switched to a pad mid-tip it shows the pad's LT", pad_tex != null and pad_tex.resource_path.ends_with("xbox_lt.png"), pad_tex.resource_path if pad_tex != null else "no picture")
	_check("183: it shows for 5 s and goes, staying at the jump", shown_s > 4.6 and shown_s < 5.4, "last seen at %.2f s" % shown_s)
	# away 12 m and back: it shows again
	hold_at.call(jump + Vector2(12, 0))
	await _wait(0.4)
	var again := false
	t0 = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1000:
		hold_at.call(jump)
		await get_tree().process_frame
		again = again or hud._tip_text != ""
	_check("183: back after 10 m away, it shows again", again)
	print("HUD TIP PROBE: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	get_tree().quit(fails)
