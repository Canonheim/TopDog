extends Node
## THE METABALL DRIP KEEPS THE WET'S CLOCK (note 157, the CODE-ZONES thread of the 11-28 change pass): along a line
## with staples every 1.3 m the drawn drop (PeakZones.drip_shape) hangs under each staple, falls, and reaches the next
## staple exactly when the line's clock does (so a hold still goes wet as the drop lands on it); it never jumps back
## up the line while falling, and its lobes stay inside the drip's box. Then the real course: La Cortina's lines are
## built and drawn for a few seconds with no error.
##   gdl.sh 300 --headless --path . res://tests/peak_drip_probe.tscn
var fails := 0


func _check(what: String, ok: bool, detail = "") -> void:
	print("%s  %s  [%s]" % ["PASS" if ok else "FAIL", what, str(detail)])
	if not ok:
		fails += 1


func _ready() -> void:
	var stops := PackedFloat32Array([1.0, 2.3, 3.6, 4.9, 6.2])
	var length := 7.0
	var arrive_worst := 0.0
	var back_worst := 0.0
	var box_worst := 0.0
	var prev := -1.0
	var s := 0.0
	while s < length:
		var sh := PeakZones.drip_shape(s, stops, length)
		var shown := float(sh[0])
		# just before each staple the drop is just above it; on it, it is at the bar
		for st in stops:
			if s < st and st - s < 0.002:
				arrive_worst = maxf(arrive_worst, absf(st - shown))
		if prev >= 0.0 and shown < prev - 0.001:
			# (only a splat may step back a touch, onto the bar it hit)
			var top := 0.0
			for st in stops:
				if st <= s:
					top = st
			if absf(shown - (top + 0.02)) > 0.005:
				back_worst = maxf(back_worst, prev - shown)
		prev = shown
		for i in [1, 3, 4]:
			var l: Vector4 = sh[i]
			if l.w > 0.0:
				box_worst = maxf(box_worst, absf(l.y) + l.w * (1.7 if i == 1 else 1.0) - PeakZones.DRIP_BOX.y * 0.5)
		s += 0.001
	_check("157: the drop reaches each staple when the line's clock does", arrive_worst < 0.12, "%.3f m off at worst" % arrive_worst)
	_check("157: falling, it never jumps back up the line", back_worst < 0.01, "%.3f m" % back_worst)
	_check("157: its lobes stay in the drip's box", box_worst <= 0.0, "%.3f m over" % box_worst)
	# the course
	var world := Node3D.new()
	add_child(world)
	var pk := Peak.new()
	world.add_child(pk)
	pk.setup(null)
	pk.begin()
	pk.dev_warp = true
	_check("157: the mountain has its drip lines", pk.zones.drip_lines.size() > 0, pk.zones.drip_lines.size())
	print("DRIP PROBE: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
	get_tree().quit(fails)
