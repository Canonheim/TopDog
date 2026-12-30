extends Node
## The solo climb's unlocks (12-24): each place's lock-in won once and kept, older climbs counted, a warped run wins
## nothing, a locked one is shown and never worn, and the belt needs the summit. With --shots=DIR it also saves pictures.
var U = Wardrobe.unlocks
const Prep = preload("res://ui3d/lock_effect_preparation.gd")
const MINE := "user://_unlock_test.cfg"
const CLIMB := "user://_unlock_peak_test.cfg"
var fails := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
	print("%s  %s" % ["ok  " if ok else "FAIL", what])


func climb(best: float, summits: int) -> void:
	var cf := ConfigFile.new()
	cf.set_value("peak", "best_m", best)
	cf.set_value("peak", "summits", summits)
	cf.save(CLIMB)
	U.reload()


func _ready() -> void:
	U.use_files(MINE, CLIMB)
	DirAccess.remove_absolute(MINE)
	DirAccess.remove_absolute(CLIMB)
	U.reload()
	check(U._file() == MINE, "the test keeps to its own files")
	var was: Array = Wardrobe.profiles.duplicate(true)
	var was_sel: int = Wardrobe.selected
	check(Prep.validation_errors().is_empty(), "every effect has its preparation and budgets " + str(Prep.validation_errors()))
	check(Wardrobe.EFFECTS.size() == Wardrobe.EFFECT_NAMES.size(), "a name for every effect")
	for id in U.REWARDS:
		if U.REWARDS[id][0] == "":
			continue  # (no lock-in of its own yet)
		check(U.REWARDS[id][0] in Wardrobe.EFFECTS and not U.has_effect(U.REWARDS[id][0]), "%s's %s is locked at first" % [id, U.REWARDS[id][0]])
	check(U.has_effect("confetti") and not U.has_belt(), "confetti is everybody's; no belt yet")
	check(U.next_reward() == ["", "BEAT THE PEAK IN SOLO"], "the title names the first reward to win: the belt, past the places that give nothing")
	check(U.earn("oasis") and not U.earn("oasis"), "won once")
	U.reload()
	check(U.has_effect("frog_burst") and not U.earned().has("a9"), "kept through a restart, and nothing else with it")
	climb(300.0, 0)
	check(U.earned().has("a4") and not U.earned().has("a5"), "an older climb to 300 m counts to the garden, whatever it gives")
	climb(1000.0, 0)
	check(U.next_reward()[0] == "", "still the belt")
	climb(1068.0, 1)
	check(U.earned().has("a11") and U.has_belt(), "a summit gives the belt")
	check(Wardrobe.clean({"effect": "cold_snap"}).effect == "confetti", "a save wearing one that came out gets confetti")
	check(U.next_reward().is_empty(), "and nothing is left once all are won")
	var worn := Wardrobe.clean({"belt": 1})
	check(worn.belt == 1 and Wardrobe.clean({"belt": 77}).belt == 1 and Wardrobe.clean({}).belt == 0, "the belt is cleaned on the wire")
	var man: Node3D = Wardrobe.CLIMBER.instantiate()
	add_child(man)
	Wardrobe.apply(man, worn)
	Wardrobe.apply(man, worn)
	var pelvis := man.find_child("Pelvis", true, false)
	check(pelvis.get_children().filter(func(c): return c.has_meta("champion_belt")).size() == 1, "one belt, however often he is dressed")
	Wardrobe.apply(man, Wardrobe.clean({}))
	await get_tree().process_frame
	check(pelvis.get_children().filter(func(c): return c.has_meta("champion_belt")).is_empty(), "and it comes off")
	man.queue_free()
	Wardrobe.profiles = [Wardrobe.clean({"belt": 1, "effect": "frog_burst"})]
	Wardrobe.selected = 0
	check(Wardrobe.for_slot(0).belt == 1 and Wardrobe.for_slot(0).effect == "frog_burst", "won things go into a match")
	DirAccess.remove_absolute(MINE)
	climb(5.0, 0)
	check(Wardrobe.for_slot(0).belt == 0 and Wardrobe.for_slot(0).effect == "confetti", "things not won do not")
	# every burst: its counts, its thirds, and nothing left behind
	var cam := Camera3D.new()
	cam.fov = 34
	add_child(cam)
	for id in U.REWARDS:
		var effect: String = U.REWARDS[id][0]
		if effect == "":
			continue
		var root := Prep.burst(effect, cam)
		var thirds := [{}, {}, {}]
		for piece in root.get_children():
			var t: Dictionary = thirds[piece.get_meta("coverage_region")]
			t[piece.get_meta("variant")] = int(t.get(piece.get_meta("variant"), 0)) + 1
		check(root.get_child_count() == int(Prep.REGISTRY[effect][3]) and thirds[0] == thirds[1] and thirds[1] == thirds[2], "%s: %d pieces, the same in every third" % [effect, root.get_child_count()])
	await get_tree().create_timer(3.8).timeout
	check(cam.get_child_count() == 0, "every burst cleaned up after itself")
	cam.queue_free()
	var out := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			out = a.get_slice("=", 1)
	await _screen(out)
	Wardrobe.profiles = was
	Wardrobe.selected = was_sel
	Wardrobe.save()
	DirAccess.remove_absolute(MINE)
	DirAccess.remove_absolute(CLIMB)
	U.use_files("", "")
	print("RESULT fails=%d" % fails)
	get_tree().quit(1 if fails > 0 else 0)


func shot(out: String, name_: String) -> void:
	if out == "":
		return
	DirAccess.make_dir_recursive_absolute(out)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(out.path_join(name_ + ".jpg"), 0.9)


## The customization screen: a locked lock-in on show, a won one worn, the belt refused and then put on.
func _screen(out: String) -> void:
	climb(5.0, 0)
	Wardrobe.profiles = [Wardrobe.clean({})]
	Wardrobe.selected = 0
	var main = load("res://game/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(2.0).timeout
	main.show_screen("customize")
	var ed: Control = main.screens.customize
	await get_tree().create_timer(1.6).timeout
	ed._set_choice("effect", "frog_burst")
	check(Wardrobe.profiles[0].effect == "confetti" and ed.menu.items[4].options[ed.menu.items[4].index] == "Frog Burst", "a locked lock-in is shown, not worn")
	await get_tree().create_timer(0.8).timeout
	await shot(out, "locked_effect")
	ed._set_belt(1)
	check(Wardrobe.profiles[0].belt == 0, "the belt is refused before the summit")
	await get_tree().create_timer(0.3).timeout
	await shot(out, "locked_belt")
	climb(1068.0, 1)
	ed._set_belt(1)
	check(Wardrobe.profiles[0].belt == 1, "and worn after it")
	await get_tree().create_timer(0.4).timeout
	await shot(out, "belt")
	ed._set_choice("effect", "frog_burst")
	U.earn("oasis")
	for id in U.REWARDS:
		var effect: String = U.REWARDS[id][0]
		if effect == "":
			continue
		ed._set_choice("effect", effect)
		check(Wardrobe.profiles[0].effect == effect, effect + " worn")
		if out != "":
			for k in 3:
				await get_tree().create_timer(0.45).timeout
				await shot(out, "%s_%d" % [effect, k])
	main.queue_free()
	await get_tree().process_frame
