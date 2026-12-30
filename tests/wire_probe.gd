extends Node
## The packed grips (net/grip_wire.gd) against what went in, their size against the plain arguments', and the buffer
## that grows with a bad line (Game.puppet_delay_of). Headless: res://tests/wire_probe.tscn
const W := preload("res://net/grip_wire.gd")
var fails := 0


func check(ok: bool, what: String) -> void:
	fails += 0 if ok else 1
	print("%s  %s" % ["ok  " if ok else "FAIL", what])


func near(a: Variant, b: Variant, tol: float) -> bool:
	if a is Vector3:
		return (not a.is_finite() and not b.is_finite()) or (a - b).length() <= tol
	if a is float:
		return absf(a - b) <= tol
	return a == b


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var v := func(k: float) -> Vector3: return Vector3(rng.randf_range(-k, k), rng.randf_range(-k, k), rng.randf_range(-k, k))
	var ok_pull := true
	var ok_hold := true
	var plain := 0
	for i in 3000:
		var args := [rng.randi_range(0, 100000), rng.randi_range(0, 100000), rng.randi_range(0, 3), W.Layout.ORDER[rng.randi_range(0, 15)], v.call(.4), v.call(1300.0),
			rng.randf() < .5, rng.randf() < .5, Vector3.INF if rng.randf() < .3 else v.call(300.0), rng.randf() < .5, rng.randi_range(0, 3), Vector3.INF if rng.randf() < .3 else v.call(.4), rng.randi_range(-1, 1 << 30)]
		var data: PackedByteArray = W.pack_pull(args[0], args[1], args[2], args[3], args[4], args[5], args[6], args[7], args[8], args[9], args[10], args[11], args[12])
		var back := W.unpack_pull(data)
		var tols := [0, 0, 0, 0, .0003, 2.0, 0, 0, .0001, 0, 0, .0003, 0]
		for k in 13:
			ok_pull = ok_pull and near(args[k], back[k], tols[k])
		if i == 0:
			for a in args:
				plain += var_to_bytes(a).size()
		var h := [args[0], args[2], args[1], args[5], args[8], args[6], args[7], rng.randf_range(0, 900.0), args[12]]
		var hb := W.unpack_hold(W.pack_hold(h[0], h[1], h[2], h[3], h[4], h[5], h[6], h[7], h[8]))
		var ht := [0, 0, 0, 2.0, .0001, 0, 0, 1.0, 0]
		for k in 9:
			ok_hold = ok_hold and near(h[k], hb[k], ht[k])
	check(ok_pull, "3000 pulls come back as they went")
	check(ok_hold, "3000 answers come back as they went")
	check(W.unpack_pull(PackedByteArray([1, 2, 3])).is_empty() and W.unpack_hold(PackedByteArray()).is_empty(), "a short packet is nothing")
	check(W.pack_pull(1, 2, 0, "nose", Vector3.ZERO, Vector3.ZERO, true, true, Vector3.ZERO, true, 0, Vector3.ZERO, 1).is_empty(), "a piece that isn't one is not sent")
	print("one pull: %d bytes plain, %d packed" % [plain, W.SIZE_PULL])
	_buffer()
	print("RESULT fails=%d" % fails)
	get_tree().quit(1 if fails > 0 else 0)


## A line whose packets come up to 120 ms late: how long the playback runs dry with the buffer fixed and fitted.
func _buffer() -> void:
	var game_script: Script = load("res://game/game.gd")
	var g = game_script.new()
	var rng := RandomNumberGenerator.new()
	for bad in [0.0, 0.12]:
		rng.seed = 11
		g._late.clear()
		g._extra.clear()
		g._clock_off.clear()
		var arrivals: Array = []
		for i in 900:
			arrivals.append([i / 30.0 + .04 + rng.randf() * bad, i / 30.0])
		arrivals.sort_custom(func(a, b): return a[0] < b[0])
		var newest := -1.0
		var dry_fixed := 0
		var dry_fitted := 0
		var k := 0
		for tick in 60 * 29:
			g._now = tick / 60.0
			while k < arrivals.size() and arrivals[k][0] <= g._now:
				newest = maxf(newest, g._owner_clock(5, int(arrivals[k][1] * 1000.0)))
				k += 1
			g._tick_extra(5, 1.0 / 60.0)
			if tick > 180:
				dry_fixed += 1 if g._now - .1 > newest else 0
				dry_fitted += 1 if g._now - g.puppet_delay_of(5) > newest else 0
		print("packets up to %3d ms late: run dry %d ticks fixed, %d fitted; buffer now %.0f ms" % [bad * 1000, dry_fixed, dry_fitted, g.puppet_delay_of(5) * 1000])
		if bad == 0.0:
			check(is_equal_approx(g.puppet_delay_of(5), .1), "a good line keeps the old buffer")
		else:
			check(dry_fitted * 5 < maxi(dry_fixed, 5), "a bad line runs dry far less")
	g.free()
