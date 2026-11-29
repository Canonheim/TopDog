extends Node
## THE ODOMETER'S REEL WHILE IT IS SEE-THROUGH (note 178 again, the a3 scene review; the CODE-THINGS thread): in the
## real game, headless. A body point held under the odometer fades it to 25%; then every drum shows only the digits
## in its window (the one read, and one rolling in), none above or below; clear again, every digit is back.
##   gdl.sh 600 --headless --path . res://tests/peak_hud_reel_probe.tscn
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


## [digits drawn, digits drawn outside the window] over every drum.
func _reel(hud: PeakHud) -> Array:
	var drawn := 0
	var outside := 0
	for spin: Node3D in hud._drums:
		var digits := spin.get_node_or_null("digits") as Node3D
		if digits == null or not digits.is_visible_in_tree():
			continue
		for d: Node3D in digits.get_children():
			if not d.visible:
				continue
			drawn += 1
			var p := spin.transform * (digits.transform * d.position)
			if absf(atan2(p.y, p.z)) > PeakHud.REEL_WINDOW + 0.001:
				outside += 1
	return [drawn, outside]


## Hold a body point under the odometer (`under`: its box's middle, found again every frame: the game's camera
## moves) or well clear of it, for `ms`.
func _hold(hud: PeakHud, under: bool, ms: int) -> void:
	var cam: Camera3D = main.cam
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		var at := cam.project_position(hud.see_rect("odometer").get_center() if under else get_viewport().get_visible_rect().size * Vector2(0.6, 0.4), 10.0)
		hud.set_body([at])
		main.set("_peak_hud", null)  # (the game's own call would hand it the real climber: held off for the check)
		await get_tree().process_frame
		main.set("_peak_hud", hud)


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
	_check("the Peak is up with its HUD", peak != null and hud != null and peak != null and peak.player != null)
	if peak == null or hud == null:
		print("PEAK HUD REEL RESULT fails=", fails)
		get_tree().quit(1)
		return
	main.screen = "hud"
	var cam: Camera3D = main.cam
	await _wait(0.3)
	var mask := hud._reel_mask_mi
	var mb := mask.get_aabb() if mask != null else AABB()
	_check("each reel is clipped to its window: the depth-only mask lies above and below the windows, in front of the digits, never faded", mask != null and mask.mesh.get_faces().size() == hud._drums.size() * 2 * 2 * 3 and mb.position.z > 0.25 and mb.position.z < 0.3 and mask.transparency == 0.0 and (mask.material_override as ShaderMaterial).render_priority < 2, "%s" % mb)
	var solid: Array = _reel(hud)
	_check("solid, every drum draws all its digits (the case hides the rest)", int(solid[0]) == 10 * hud._drums.size() or int(solid[0]) == 10 * (hud._drums.size() - 1), "%d drawn" % int(solid[0]))
	var box := hud.see_rect("odometer")
	_check("the odometer has a box on the screen", box.has_area(), box)
	await _hold(hud, true, 2000)
	var g: Dictionary = hud._see.get("odometer", {})
	print("(after the hold: the box %s, the body at %s on the screen, clear %.2f, visible %s, the mountain %.2f, viewport %s)" % [hud.see_rect("odometer"), cam.unproject_position(cam.project_position(hud.see_rect("odometer").get_center(), 10.0)), float(g.get("clear", -1.0)), hud.visible, hud.see_alpha("mountain"), get_viewport().get_visible_rect().size])
	var faded: Array = _reel(hud)
	_check("behind it, the odometer fades to 25%", hud.see_alpha("odometer") <= 0.26, "%.2f" % hud.see_alpha("odometer"))
	_check("faded, no digit is drawn above or below a drum's window", int(faded[1]) == 0 and int(faded[0]) >= hud._drums.size() - 1 and int(faded[0]) <= 2 * hud._drums.size(), "%d drawn, %d outside the window, %d hidden" % [int(faded[0]), int(faded[1]), hud.reel_hidden])
	# the height changing while it is faded: the drums turn, and still nothing shows outside the windows
	var worst := 0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1500:
		hud.set_body([cam.project_position(hud.see_rect("odometer").get_center(), 10.0)])
		main.set("_peak_hud", null)
		hud.set("_target_m", 123.0 + (Time.get_ticks_msec() - t0) / 100.0)
		await get_tree().process_frame
		main.set("_peak_hud", hud)
		var rr: Array = _reel(hud)
		if int(rr[1]) > worst:
			print("(turning: %d outside at %.2f s, alpha %.2f, hidden %d)" % [int(rr[1]), (Time.get_ticks_msec() - t0) / 1000.0, hud.see_alpha("odometer"), hud.reel_hidden])
		worst = maxi(worst, int(rr[1]))
	_check("faded, the drums turning still show nothing outside their windows", worst == 0, "%d at worst" % worst)
	await _hold(hud, false, 1500)
	var back: Array = _reel(hud)
	_check("faded and back, the mask stayed unfaded (depth only)", mask != null and mask.transparency == 0.0, "")
	_check("clear of it, solid again with every digit drawn", hud.see_alpha("odometer") >= 0.999 and hud.reel_hidden == 0 and int(back[0]) == int(solid[0]), "%.2f, %d drawn" % [hud.see_alpha("odometer"), int(back[0])])
	print("PEAK HUD REEL RESULT fails=", fails)
	get_tree().quit(mini(fails, 100))
