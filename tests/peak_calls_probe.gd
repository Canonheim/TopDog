extends Node
## THE CALLS PROBE (Parker's answers to a6's calls, 12-02). Headless, through the lock:
##   bash gdl.sh 400 --headless --path . res://tests/peak_calls_probe.tscn
## Parts (-- --only=NAME, or all of them):
##   chunks   every breakable hold in a1..a6 names its own break piece (PeakThings.chunk_stem); the chockstone's
##            crumble throws that piece (scaled to each chunk) once it has landed, else boxes.
##   bellows  the three stepping bellows: at the top of a stroke each sole is where it rests (on its bracket), the
##            pleats' top on the board and their foot on the sole.
##   strike   each drop hammer strikes once a cycle (PeakThings.strikes).
##   rakes    the three rake handles: each bar's middle between its pin and its raft's eye, the raft's eye carried.
##   statues  a6's two statues carved: every piece on the one material in one stone, none in the climber's colours.
##   tint     a6's cool boss 1 carries its placement's tint (boss 3's was dropped after the w9 frames).
## Each part prints PROBE lines and a verdict line "PROBE <part>: PASS|FAIL ...".
var pk: Peak
var world: Node3D
var hz := 120.0
var fails := 0


func _ready() -> void:
	Game.grow_spawns = false
	hz = float(Engine.physics_ticks_per_second)
	world = Node3D.new()
	add_child(world)
	pk = Peak.new()
	world.add_child(pk)
	pk.setup(null)
	pk.begin()
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.get_slice("=", 1)
	for part in ["chunks", "bellows", "strike", "rakes", "statues", "tint"]:
		if only == "" or part in only.split(","):
			await call("_" + part)
	print("PROBE RESULT fails=%d" % fails)
	get_tree().quit(mini(fails, 100))


func verdict(part: String, ok: bool, extra := "") -> void:
	print("PROBE %s: %s  %s" % [part, "PASS" if ok else "FAIL", extra])
	if not ok:
		fails += 1


func step(n: int) -> void:
	for i in n:
		pk.tick(1.0 / hz)
		pk.things.frame(1.0 / hz)
		await get_tree().physics_frame


func _chunks() -> void:
	var ok := true
	var seen := {}
	var chock: Dictionary = {}
	for h: Dictionary in pk.things.holds:
		if str(h.type) != "crumble" or not str(h.area) in ["a1", "a2", "a3", "a4", "a5", "a6"]:
			continue
		var stem := PeakThings.chunk_stem(str(h.area), str(h.kind), str(h.skin))
		var key := "%s %s %s -> %s" % [h.area, h.kind, h.skin, stem]
		seen[key] = int(seen.get(key, 0)) + 1
		if stem == "":
			ok = false
		if str(h.skin) == "forja_chockstone":
			chock = h
	for k in seen:
		print("PROBE chunks  %d x %s" % [seen[k], k])
	if chock.is_empty():
		verdict("chunks", false, "no chockstone hold")
		return
	var before: int = pk.things._debris.size()
	pk.things._crumble(chock)
	var made: Array = pk.things._debris.slice(before)
	var stem := PeakThings.chunk_stem("a6", str(chock.kind), str(chock.skin))
	var landed := LuchaKit.kit_model_exists(stem)
	var boxes := 0
	for row: Array in made:
		var rb: RigidBody3D = row[0]
		for ch in rb.get_children():
			if ch is MeshInstance3D:
				boxes += 1
	print("PROBE chunks  chockstone threw %d chunks, %d plain boxes; %s landed: %s" % [made.size(), boxes, stem, landed])
	ok = ok and made.size() > 0 and (boxes == 0 if landed else boxes == made.size())
	verdict("chunks", ok, "%d kinds of breakable" % seen.size())


func _mover(id: String) -> Dictionary:
	for k in pk.things.movers:
		if str(pk.things.movers[k].id) == id:
			return pk.things.movers[k]
	return {}


func _bellows() -> void:
	var ok := true
	pk.things.set_area_active("a6", true)
	for row: Array in pk.things._bellows:
		var m: Dictionary = row[0]
		var sole: Node3D = row[1]
		var leather: Node3D = row[2]
		var rest_y := (m.home as Vector2).y
		var top := 0.0
		for i in int(6.0 * hz):
			await step(1)
			if (m.offset as Vector2).y > 1.7:
				top = (m.offset as Vector2).y
				break
		var sole_y := sole.global_position.y - pk.global_position.y - (rest_y + (row[3] as Vector3).y)
		# the pleats' top and foot in the mover's frame: top -0.35, foot at -1.36 - lift
		var foot := leather.position.y + -1.36 * leather.scale.y
		var want_foot := -1.36 - (m.offset as Vector2).y
		print("PROBE bellows  %s lift %.2f: sole off its rest %.3f m, pleats' foot %.3f (want %.3f)" % [m.id, top, sole_y, foot, want_foot])
		ok = ok and top > 1.7 and absf(sole_y) < 0.01 and absf(foot - want_foot) < 0.01
	verdict("bellows", ok and pk.things._bellows.size() == 3, "%d bellows" % pk.things._bellows.size())


func _strike() -> void:
	pk.things.set_area_active("a6", true)
	var was: int = pk.things.strikes
	await step(int(7.3 * hz))
	var n: int = pk.things.strikes - was
	print("PROBE strike  %d strikes in 7.3 s (three hammers, one each a cycle of 7.15 s)" % n)
	verdict("strike", n >= 3 and n <= 4)


func _rakes() -> void:
	var ok := true
	var n := 0
	pk.things.set_area_active("a6", true)
	await step(int(2.0 * hz))
	for f: Array in pk.things.followers:
		var how: Dictionary = f[1]
		if str(how.how) != "reach":
			continue
		var node: Node3D = f[0]
		var m := _mover(str(how.mover))
		var off: Vector2 = m.offset
		var pin := Vector2(float(how.pin_x), float(how.pin_y))
		var tip := Vector2(float(how.tip_x), float(how.tip_y)) + off
		var p := Vector2(node.position.x, node.position.y)
		var want := (pin + tip) * 0.5 if int(how.part) == 0 else (pin if int(how.part) == 1 else tip)
		print("PROBE rakes  %s part %d (raft off %.2f): at %s, want %s" % [how.mover, int(how.part), off.length(), p, want])
		ok = ok and p.distance_to(want) < 0.01
		n += 1
	verdict("rakes", ok and n == 9, "%d pieces" % n)


func _statues() -> void:
	var ok := true
	var n := 0
	for c: Climber in pk.things.statues:
		var at := pk.local_of(Climber.pos2(c.bodies["pelvis"]))
		if at.y < 470.0 or at.y > 600.0:
			continue
		n += 1
		var bad := 0
		var all := 0
		for b in c.bodies.values():
			for mi in (b as Node).find_children("*", "MeshInstance3D", true, false):
				all += 1
				if (mi as MeshInstance3D).material_override != CelPass.one():
					bad += 1
		print("PROBE statues  a6 statue at %s: %d of %d pieces not carved" % [at, bad, all])
		ok = ok and bad == 0 and all > 0
	verdict("statues", ok and n == 2, "%d a6 statues" % n)


func _tint() -> void:
	var tinted := 0
	var all := 0
	for n in pk.find_children("*", "Node3D", true, false):
		if str((n as Node).get_meta("deco", "")) != "forja_cool_boss":
			continue
		all += 1
		var t: Variant = null
		for g in (n as Node).find_children("*", "GeometryInstance3D", true, false):
			t = (g as GeometryInstance3D).get_instance_shader_parameter(&"tint")
			break
		print("PROBE tint  %s at %s: tint %s" % [n.name, (n as Node3D).global_position - pk.global_position, t])
		if t is Color and t != Color.WHITE:
			tinted += 1
	verdict("tint", tinted == 1, "%d of %d bosses tinted" % [tinted, all])
