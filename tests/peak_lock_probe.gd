extends Node
## LA ESCLUSA'S RIM (note 161, the a1/a2 seam; the CODE-ZONES thread): the lock takes a2's `through` curl, whose end
## sits on the flap's top just over the chamber, as its own. Over one whole lock cycle (14 s) on the real mountain:
## at high water with the flap shut the spill under the curl shows, cut at the lock's level, ringing on it; while
## the flap is open (its sheet takes the curl on) nothing is drawn at the handover; with the water low it is gone.
##   gdl.sh 300 --headless --path . res://tests/peak_lock_probe.tscn
var fails := 0


func _check(what: String, ok: bool, detail = "") -> void:
	print("%s  %s  [%s]" % ["PASS" if ok else "FAIL", what, str(detail)])
	if not ok:
		fails += 1


func _ready() -> void:
	var world := Node3D.new()
	add_child(world)
	var pk := Peak.new()
	world.add_child(pk)
	pk.setup(null)
	pk.begin()
	pk.dev_warp = true
	var hz := Engine.physics_ticks_per_second
	var row: Dictionary = {}
	for r: Dictionary in pk.zones.locks:
		if str(r.area) == "a1":
			row = r
	_check("the a1 lock is there", not row.is_empty())
	if row.is_empty():
		get_tree().quit(1)
		return
	pk.tick(1.0 / hz)
	var rims: Array = row.get("rims", [])
	_check("161: a2's curl is the lock's rim fall", rims.size() == 1 and str((rims[0].f as Dictionary).area) == "a2",
		"%d rim falls%s" % [rims.size(), (" (foot %.2f, x %.2f)" % [float(rims[0].f.foot), float(rims[0].f.x)]) if rims.size() > 0 else ""])
	if rims.is_empty():
		get_tree().quit(1)
		return
	var rim: Dictionary = rims[0]
	_check("161: the flap's sheet is found to take it on", not (rim.gate as Dictionary).is_empty(), str((rim.gate as Dictionary).get("mover", "none")))
	var high_shut := 0
	var high_shut_shown := 0
	var open_n := 0
	var open_shown_worst := 0.0
	var low_n := 0
	var low_shown_worst := 0.0
	var rings0 := int(rim.rings)
	var timeline: Array = []
	var period := 14.0
	var t := 0.0
	while t < period * 1.5:
		pk.tick(1.0 / hz)
		pk.zones._frame_gated_falls(1.0 / hz)
		await get_tree().physics_frame
		t += 1.0 / hz
		if t < period * 0.5:
			continue  # (one half cycle to settle)
		var level := float(row.def.surface)
		var gate_k := float((rim.gate as Dictionary).get("k", 0.0))
		var shown := float(rim.shown)
		if gate_k > 0.99:
			open_n += 1
			open_shown_worst = maxf(open_shown_worst, shown)
		elif gate_k < 0.01 and level >= 88.3:
			high_shut += 1
			# (the flap's fade is read a tick behind the lock's, one fade step: 0.95, not 1)
			var clip_ok := is_equal_approx(float((rim.mat as ShaderMaterial).get_shader_parameter("clip_y")), level + Peak.ORIGIN.y)
			if shown > 0.95 and clip_ok:
				high_shut_shown += 1
			else:
				print("  (high and shut at %.3f s: level %.3f, flap %.3f, spill %.3f, clip %s)" % [fposmod(t, period), level, gate_k, shown, clip_ok])
		if level < float(rim.f.foot) - LOCK_RIM_M() - 0.05:
			low_n += 1
			low_shown_worst = maxf(low_shown_worst, shown)
		if int(t * 2.0) != int((t - 1.0 / hz) * 2.0):
			timeline.append("%.1fs L%.2f flap %.2f spill %.2f" % [fposmod(t, period), level, gate_k, shown])
	print("  " + " | ".join(timeline.slice(0, 28)))
	_check("161: at high water with the flap shut the spill shows, cut at the lock's level", high_shut > 0 and high_shut_shown == high_shut,
		"%d of %d ticks" % [high_shut_shown, high_shut])
	_check("161: ...and rings on the water", int(rim.rings) > rings0, "%d rings" % (int(rim.rings) - rings0))
	_check("161: while the flap is open nothing is drawn at the handover", open_n > 0 and open_shown_worst <= 0.001, "%d ticks open, the spill at %.3f at most" % [open_n, open_shown_worst])
	_check("161: with the water low the spill is gone", low_n > 0 and low_shown_worst <= 0.001, "%d ticks low, at %.3f at most" % [low_n, low_shown_worst])
	print("LOCK PROBE: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	get_tree().quit(fails)


static func LOCK_RIM_M() -> float:
	return PeakZones.LOCK_RIM_M
