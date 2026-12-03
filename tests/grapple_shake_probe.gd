extends "res://tests/battery.gd"
## THE SHAKE PROBE (Parker 12-02, playing online: "when grappling each other, there was still a large amount
## of shaking back and forth, even with no inputs from us"; "the location of our limbs was still sliding").
## Two owners in their own physics worlds (the host's player, and the dev network NPC), each seeing the other
## as a delayed puppet, as two machines do. They stand side by side and hold hands; nobody steers. Headless:
##   Godot_console.exe --headless --path . --audio-driver Dummy res://tests/grapple_shake_probe.tscn -- --no-steam --frozenfeet --solidarm --shake
##       [--rtt=0,100,200] [--case=hanglocal,hanglocalrecip,hang,hangrecip,hangcatch,oneway,recip,pull,pullrecip] [--feel=key:value,...] [--detail=TICKS] [--secs=N]
## The cases: hang (the player hangs from the NPC's foot; the NPC hangs from a bar), hangrecip (and the foot
## holds the hand back), hangcatch (only the NPC grips: it has caught the player), hanglocal / hanglocalrecip
## (both on one machine), oneway / recip (both standing, hand in hand), pull / pullrecip (and one steers its
## hand away and back). Prints, each half second and over the last four seconds: the grip's gap, the hands'
## and chests' speeds, how often a velocity turned round, and how often the grip let go.
## Before 12-02's change: hang tore loose within 1-4 s at every delay; hanglocal sat 6-11 cm off its grip.

func _arg(key: String, fallback: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--" + key + "="):
			return a.get_slice("=", 1)
	return fallback


func _run_shake() -> void:
	for kv in _arg("feel", "").split(",", false):
		Feel.set_k(kv.get_slice(":", 0), float(kv.get_slice(":", 1)))
		print("FEEL ", kv.get_slice(":", 0), " = ", Feel.get_k(kv.get_slice(":", 0)))
	var rtts: Array = []
	for s in _arg("rtt", "0,100,200").split(","):
		rtts.append(float(s))
	for case in _arg("case", "oneway,recip").split(","):
		if case == "hanglocal" or case == "hanglocalrecip":
			await _hang_local(case)
			continue
		for rtt in rtts:
			if case.begins_with("hang"):
				await _hang_case(case, rtt)
			else:
				await _shake_case(case, rtt)


func _shake_case(case: String, rtt_ms: float) -> void:
	var g := make_game("practice", 1, 600, "plaza")
	await wait_phase(g, "turn")
	if not g.add_dev_network_npc():
		t("shake: the dev NPC spawns", false)
		return
	var sim = g.dev_network_npc
	sim.one_way = rtt_ms / 2000.0
	sim.jitter = minf(0.015, sim.one_way * 0.3)
	sim.loss = 0.01 if rtt_ms > 0 else 0.0
	var owner: Climber = sim.actor
	var visible: Climber = g.climbers[g.dev_npc_cid]
	var player: Climber = g.climbers[g.live[0]]
	await frames(120)
	# Stand the NPC beside the player, at the player's own foot height, hands 0.4 m apart.
	var k_hr := Climber.Layout.ORDER.find("hand_r") * 3
	var k_hl := Climber.Layout.ORDER.find("hand_l") * 3
	var k_fl := Climber.Layout.ORDER.find("foot_l") * 3
	var rel := player.standing_pose(Vector2.ZERO)
	var p_feet := Vector2(player.bodies.foot_l.global_position.x - rel[k_fl], player.bodies.foot_l.global_position.y - rel[k_fl + 1])
	var gap_x := float(_arg("apart", "0.4"))  # (side by side, no part of one inside the other: nothing in play starts overlapped)
	var o_feet := Vector2(player.bodies.hand_r.global_position.x + gap_x - rel[k_hl], p_feet.y + 0.01)
	owner.release_all()
	owner.apply_pose(owner.standing_pose(o_feet))
	for b: RigidBody3D in owner.bodies.values():
		b.linear_velocity = Vector3.ZERO
		b.angular_velocity = Vector3.ZERO
	for c: Climber in [player, owner]:
		c.limbs[0].regrip = 100000.0  # (the hands make only the grips the probe makes; the feet stand)
		c.limbs[1].regrip = 100000.0
	await frames(180)  # (the placement reaches both sides; both settle on their feet)
	var mirror: Climber = sim.mirrors[player.climber_id]
	print("SHAKE %s rtt=%d start: player hand_r %s  puppet hand_l %s  owner hand_l %s  player feet stuck %s owner feet stuck %s" % [case, rtt_ms, _v(player.bodies.hand_r.global_position), _v(visible.bodies.hand_l.global_position), _v(owner.bodies.hand_l.global_position), _stuck(player), _stuck(owner)])
	player.attach(1, visible.bodies.hand_l)
	if case == "recip" or case == "pullrecip":
		owner.attach(0, mirror.bodies.hand_r)
	var controls: Drivers.ScriptDriver = player.driver
	var secs := float(_arg("secs", "8"))
	var total := int(secs * 120)
	var releases := 0
	var held_before := true
	var flips := 0
	var last_sign := 0.0
	var sum_gap := 0.0
	var max_gap := 0.0
	var sum_hand := 0.0
	var max_hand := 0.0
	var sum_chest_p := 0.0
	var sum_chest_o := 0.0
	var max_chest_p := 0.0
	var max_chest_o := 0.0
	var n := 0
	var win_gap := 0.0
	var win_hand := 0.0
	var win_chest := 0.0
	var win_ochest := 0.0
	var win_force := 0.0
	var line := ""
	for tick in total:
		if case.begins_with("pull"):
			# One steers the holding hand away and back; the other stays neutral.
			if tick == 240:
				controls.set_limb(1, true, Vector2.LEFT, 0.8)
			if tick == 480:
				controls.set_limb(1, true, Vector2.UP, 0.8)
			if tick == 720:
				controls.clear()
		await frames(1)
		var l: Dictionary = player.limbs[1]
		var held_now: bool = l.grab_climber == visible
		if held_before and not held_now:
			releases += 1
		if not held_now and float(l.regrip) <= 0.0 and _arg("regrab", "1") == "1":
			pass
		held_before = held_now
		var hand: RigidBody3D = player.bodies.hand_r
		var gap := 0.0
		if held_now:
			gap = (l.grab_other as Node3D).to_global(l.contact_offset).distance_to(hand.to_global(l.end_offset))
		var hv := hand.linear_velocity.length()
		if _arg("detail", "0") != "0" and tick < int(_arg("detail", "0")) and tick % 5 == 0:
			var touch: Array = []
			for pn in player.bodies:
				for o in (player.bodies[pn] as RigidBody3D).get_colliding_bodies():
					touch.append("%s>%s.%s@%s" % [pn, str((o.get_meta("climber") as Climber).climber_id) if o.has_meta("climber") else "?", str(o.get_meta("piece", o.name)), _v((o as Node3D).global_position)])
			print("  t %.2f chest %s v %s | pelvis v %s | hand %s v %s | feet stuck %s | mode %d attached %s | F %s | touching %s" % [tick / 120.0, _v(player.bodies.chest.global_position), _v(player.bodies.chest.linear_velocity), _v(player.bodies.pelvis.linear_velocity), _v(hand.global_position), _v(hand.linear_velocity), _stuck(player), int(l.mode), player.is_attached(), _v((l.contact_force as Vector3) / (player.total_mass * 9.8)), touch])
		var cp: float = player.bodies.chest.linear_velocity.length()
		var co: float = owner.bodies.chest.linear_velocity.length()
		win_gap = maxf(win_gap, gap)
		win_hand = maxf(win_hand, hv)
		win_chest = maxf(win_chest, cp)
		win_ochest = maxf(win_ochest, co)
		win_force = maxf(win_force, (l.contact_force as Vector3).length() / (player.total_mass * 9.8))
		if tick % 60 == 59:
			line += " | %.1fs gap %.3f hand %.2f chest %.2f/%.2f F %.2f" % [(tick + 1) / 120.0, win_gap, win_hand, win_chest, win_ochest, win_force]
			win_gap = 0.0
			win_hand = 0.0
			win_chest = 0.0
			win_ochest = 0.0
			win_force = 0.0
		if tick >= total - 480:
			n += 1
			sum_gap += gap
			max_gap = maxf(max_gap, gap)
			sum_hand += hv * hv
			max_hand = maxf(max_hand, hv)
			sum_chest_p += cp * cp
			sum_chest_o += co * co
			max_chest_p = maxf(max_chest_p, cp)
			max_chest_o = maxf(max_chest_o, co)
			var vx := hand.linear_velocity.x
			if absf(vx) > 0.03:
				if last_sign != 0.0 and signf(vx) != last_sign:
					flips += 1
				last_sign = signf(vx)
	print("SHAKE %s rtt=%d trace:%s" % [case, rtt_ms, line])
	print("SHAKE %s rtt=%d LAST4S: releases(all) %d  held %s  gap mean %.3f max %.3f  hand rms %.3f max %.3f m/s  flips %d  chest rms player %.3f npc %.3f  max %.3f/%.3f  com apart %.2f" % [case, rtt_ms, releases, held_before, sum_gap / maxf(1, n), max_gap, sqrt(sum_hand / maxf(1, n)), max_hand, flips, sqrt(sum_chest_p / maxf(1, n)), sqrt(sum_chest_o / maxf(1, n)), max_chest_p, max_chest_o, player.centre_of_mass().distance_to(owner.centre_of_mass())])
	if not case.begins_with("pull"):
		t("standing %s rtt=%d: a no-input grip holds and is quiet (no release, hand and chests < 0.15 m/s rms, gap < 0.1 m)" % [case, rtt_ms], sqrt(sum_hand / maxf(1, n)) < 0.15 and sqrt(sum_chest_p / maxf(1, n)) < 0.15 and sqrt(sum_chest_o / maxf(1, n)) < 0.15 and releases == 0 and held_before and max_gap < 0.1)
	else:
		t("standing %s rtt=%d: a hand steered away and back tears nothing loose it should not (finite, at most one release)" % [case, rtt_ms], releases <= 1 and player.centre_of_mass().is_finite())
	g.end_match()
	g.queue_free()
	await frames(3)


func _v(p: Vector3) -> String:
	return "(%.2f, %.2f)" % [p.x, p.y]


func _stuck(c: Climber) -> String:
	return "%s/%s" % [(c.limbs[2].grab as RID).is_valid(), (c.limbs[3].grab as RID).is_valid()]


## A standing pose (relative to the feet) with one arm straight up, to hang by or to hold up with.
func _raised_pose(c: Climber, arm_id: String) -> PackedFloat32Array:
	var p := c.standing_pose(Vector2.ZERO)
	for ld in Climber.Layout.LIMBS:
		if ld.id != arm_id:
			continue
		var s_rel: Vector2 = (c.joints[ld.root].at as Vector2) - c.spawn_at
		var turn := PI * 0.5 if arm_id == "arm_r" else -PI * 0.5
		for pname in [ld.up, ld.lo, ld.end]:
			var k: int = Climber.Layout.ORDER.find(pname) * 3
			var q: Vector2 = s_rel + (c._piece_rest_centre(pname) - s_rel).rotated(turn)
			p[k] = q.x
			p[k + 1] = q.y
			p[k + 2] = turn
	return p


func _place(c: Climber, rel: PackedFloat32Array, piece: String, at: Vector2) -> void:
	var k := Climber.Layout.ORDER.find(piece) * 3
	var feet := at - Vector2(rel[k], rel[k + 1])
	var p := rel.duplicate()
	for i in range(0, p.size(), 3):
		p[i] += feet.x
		p[i + 1] += feet.y
	c.release_all()
	c.apply_pose(p)
	for b: RigidBody3D in c.bodies.values():
		b.linear_velocity = Vector3.ZERO
		b.angular_velocity = Vector3.ZERO
		Climber.sync_server(b)
	for l in c.limbs:
		l.regrip = 100000.0  # (only the grips the probe makes)


## THE LOADED GRIP: the NPC hangs from a bar by one hand; the player hangs from the NPC's foot by one hand.
## Nobody steers. The whole of the player's weight goes through the grip, across the network.
func _hang_case(case: String, rtt_ms: float) -> void:
	var g := make_game("practice", 1, 600, "plaza")
	await wait_phase(g, "turn")
	if not g.add_dev_network_npc():
		t("hang: the dev NPC spawns", false)
		return
	var sim = g.dev_network_npc
	sim.one_way = rtt_ms / 2000.0
	sim.jitter = minf(0.015, sim.one_way * 0.3)
	sim.loss = 0.01 if rtt_ms > 0 else 0.0
	var owner: Climber = sim.actor
	var visible: Climber = g.climbers[g.dev_npc_cid]
	var player: Climber = g.climbers[g.live[0]]
	await frames(60)
	var floor_y: float = player.bodies.foot_l.global_position.y
	var bar_at := Vector2(float(player.bodies.pelvis.global_position.x) + 3.0, floor_y + 5.2)
	var bar := static_box(bar_at, Vector2(0.5, 0.06))
	await frames(2)
	sim._sync_terrain(g.world)
	await frames(2)
	_place(owner, _raised_pose(owner, "arm_l"), "hand_l", bar_at + Vector2(0, -0.06 - 0.05))
	await frames(2)
	owner.attach(0, sim.terrain[bar.get_instance_id()])
	await frames(360)  # (the NPC settles on its hand; its pose reaches the host)
	_place(player, _raised_pose(player, "arm_r"), "hand_r", Vector2(visible.bodies.foot_l.global_position.x, visible.bodies.foot_l.global_position.y - 0.1))
	await frames(2)
	if case == "hangcatch":
		# THE CATCH: only the NPC grips (its foot on the player's hand); the player hangs by that alone.
		await frames(30)
		var mirror: Climber = sim.mirrors[player.climber_id]
		owner.attach(2, mirror.bodies.hand_r)
		var chest_y0: float = player.bodies["chest"].global_position.y
		await _measure("%s rtt=%d (gripper = the one above; 'hanger' column = the gripper, 'holder' = the one caught)" % [case, rtt_ms], owner, 2, mirror, player, 0.35, 1.0)  # (the caught one swings under the grip, as a pendulum does)
		var fell := chest_y0 - float(player.bodies["chest"].global_position.y)
		print("HANG %s rtt=%d: the caught player's chest fell %.2f m in all" % [case, rtt_ms, fell])
		t("hang %s rtt=%d: the caught player is held up (fell under 0.5 m)" % [case, rtt_ms], fell < 0.5)
	else:
		player.attach(1, visible.bodies.foot_l)
		if case == "hangrecip":
			await frames(40)
			owner.attach(2, (sim.mirrors[player.climber_id] as Climber).bodies.hand_r)
		await _measure("%s rtt=%d" % [case, rtt_ms], player, 1, visible, owner, 0.03)
	g.end_match()
	g.queue_free()
	await frames(3)


## The same, both on one machine (no network): what the grip itself does under a load.
func _hang_local(case: String) -> void:
	var bar_at := Vector2(0, 8)
	var bar := static_box(bar_at, Vector2(0.5, 0.06))
	var top := spawn(Vector2(0, 5))
	var low := spawn(Vector2(3, 2))
	await frames(2)
	_place(top, _raised_pose(top, "arm_l"), "hand_l", bar_at + Vector2(0, -0.06 - 0.05))
	_place(low, low.standing_pose(Vector2.ZERO), "foot_l", Vector2(20, -20))
	for b: RigidBody3D in low.bodies.values():
		b.freeze = true
	await frames(2)
	top.attach(0, bar)
	await frames(360)
	for b: RigidBody3D in low.bodies.values():
		b.freeze = false
	_place(low, _raised_pose(low, "arm_r"), "hand_r", Vector2(top.bodies.foot_l.global_position.x, top.bodies.foot_l.global_position.y - 0.1))
	await frames(2)
	low.attach(1, top.bodies.foot_l)
	if case == "hanglocalrecip":
		top.attach(2, low.bodies.hand_r)
	await _measure(case, low, 1, top, top, 0.03)
	top.remove()
	low.remove()
	bar.queue_free()
	await frames(3)


func _measure(label: String, player: Climber, limb: int, rival: Climber, owner: Climber, gap_limit: float, other_limit := 0.25) -> void:
	var secs := float(_arg("secs", "10"))
	var total := int(secs * 120)
	var releases := 0
	var held_before := true
	var flips := 0
	var last_sign := 0.0
	var n := 0
	var sum_gap := 0.0
	var max_gap := 0.0
	var sum_p := 0.0
	var sum_o := 0.0
	var y_lo := INF
	var y_hi := -INF
	var w := {"gap": 0.0, "p": 0.0, "o": 0.0, "f": 0.0, "ylo": INF, "yhi": -INF}
	var line := ""
	for tick in total:
		await frames(1)
		var l: Dictionary = player.limbs[limb]
		var held_now: bool = l.grab_climber == rival
		if held_before and not held_now:
			releases += 1
		held_before = held_now
		var hand: RigidBody3D = player.bodies[l.def.end]
		var gap := 0.0
		if held_now:
			gap = (l.grab_other as Node3D).to_global(l.contact_offset).distance_to(hand.to_global(l.end_offset))
		var chest: RigidBody3D = player.bodies["chest"]
		var cp: float = chest.linear_velocity.length()
		var co: float = owner.bodies.chest.linear_velocity.length()
		if _arg("detail", "0") != "0" and tick < int(_arg("detail", "0")) and tick % 6 == 0:
			var ox: RigidBody3D = owner.bodies[str(l.grab_piece)] if str(l.grab_piece) != "" else owner.bodies["foot_l"]
			var vis: Vector3 = (l.grab_other as Node3D).global_position if held_now else Vector3.ZERO
			print("  t %.2f held %s hand %s v %s | seen piece %s real piece %s v %s | chest %s holder chest %s | F %s strain %.3f gap %.3f" % [tick / 120.0, held_now, _v(hand.global_position), _v(hand.linear_velocity), _v(vis), _v(ox.global_position), _v(ox.linear_velocity), _v(chest.global_position), _v(owner.bodies["chest"].global_position), _v((l.contact_force as Vector3) / (player.total_mass * 9.8)), float(l.strain_time), gap])
		w.gap = maxf(w.gap, gap)
		w.p = maxf(w.p, cp)
		w.o = maxf(w.o, co)
		w.f = maxf(w.f, (l.contact_force as Vector3).length() / (player.total_mass * 9.8))
		w.ylo = minf(w.ylo, chest.global_position.y)
		w.yhi = maxf(w.yhi, chest.global_position.y)
		if tick % 60 == 59:
			line += " | %.1fs gap %.3f chest %.2f/%.2f y %.2f..%.2f F %.2f" % [(tick + 1) / 120.0, w.gap, w.p, w.o, w.ylo, w.yhi, w.f]
			w = {"gap": 0.0, "p": 0.0, "o": 0.0, "f": 0.0, "ylo": INF, "yhi": -INF}
		if tick >= total - 480:
			n += 1
			sum_gap += gap
			max_gap = maxf(max_gap, gap)
			sum_p += cp * cp
			sum_o += co * co
			y_lo = minf(y_lo, chest.global_position.y)
			y_hi = maxf(y_hi, chest.global_position.y)
			var vy := chest.linear_velocity.y
			if absf(vy) > 0.03:
				if last_sign != 0.0 and signf(vy) != last_sign:
					flips += 1
				last_sign = signf(vy)
	print("HANG %s trace:%s" % [label, line])
	print("HANG %s LAST4S: releases(all) %d  held %s  gap mean %.3f max %.3f  chest rms hanger %.3f holder %.3f m/s  hanger chest y range %.3f m  vy flips %d" % [label, releases, held_before, sum_gap / maxf(1, n), max_gap, sqrt(sum_p / maxf(1, n)), sqrt(sum_o / maxf(1, n)), y_hi - y_lo, flips])
	# (a hanging pair swings as a pendulum does: the check is that the grip holds, stays at its contact, and
	# the holder is not shaken; the growing whip of the old grip tore loose within 1-4 s)
	t("hang %s: a no-input loaded grip holds at its contact (no release, gap < %.2f m, the other's chest < %.2f m/s rms)" % [label, gap_limit, other_limit], releases == 0 and held_before and max_gap < gap_limit and sqrt(sum_o / maxf(1, n)) < other_limit)


## THE FEET ON THE TOWER (Parker 12-02: "the feet when attaching to any part of the tower were weirdly
## teleporting around and through the tower"): a hold on a frozen climber is drawn where the foot is, whatever
## offsets an earlier live grip left on the limb.   ... -- --frozenfeet
func _run_frozenfeet() -> void:
	var a := spawn(Vector2(-1, 4))
	var b := spawn(Vector2(1, 4))
	for c in [a, b]:
		c.set_physics_process(false)
		c.release_all()
		for body: RigidBody3D in c.bodies.values():
			body.freeze = true
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	a.bodies.foot_l.add_child(mesh)
	a.presentation.wraps["foot_l"] = mesh
	# a live grip first: the closing-up is drawn
	a.attach(2, b.bodies.arm_l_lo)
	a.limbs[2].contact_offset += Vector3(0.1, 0, 0)
	a.presentation.draw(1.0 / 60)
	t("feet: a live grip's gap is drawn closed", mesh.position.length() > 0.05)
	# then the held climber freezes into the tower: the grip becomes a weld, with the live grip's offsets left behind
	b.freeze()
	a.release(2)
	a.limbs[2].regrip = 0.0
	a.attach(2, b.bodies.arm_l_lo)
	t("feet: the hold on the frozen climber is a weld", (a.limbs[2].grab as RID).is_valid() and a.limbs[2].grab_climber == b)
	a.limbs[2].contact_offset = Vector3(0.3, 0.2, 0)  # (what an old live grip, or none, leaves there)
	a.presentation.draw(1.0 / 60)
	t("feet: a hold on the frozen tower is drawn where the foot is", mesh.transform == Transform3D.IDENTITY, mesh.position)
	a.remove()
	b.remove()
	await frames(2)


## THE ARM THAT HOLDS IS SOLID (Parker 12-02: "Arms that hold players should not pass through them ... the
## arm shouldn't be able to phase through people other than just the hand"). Only the holding hand passes
## through the climber it holds; the forearm and upper arm behind it meet that climber as any body does.
## Checked on the grip's own machine and on a machine that only sees the grip (set_remote_grip).
func _run_solidarm() -> void:
	for seen_remotely in [false, true]:
		var a := spawn(Vector2(-3, 4))
		var b := spawn(Vector2(0, 4))
		for c: Climber in [a, b]:
			c.release_all()
			for body: RigidBody3D in c.bodies.values():
				body.gravity_scale = 0
			c.bodies.pelvis.freeze = true
			c.bodies.chest.freeze = true
			for l in c.limbs:
				l.regrip = 100000.0
		arm_out(a, "arm_r")
		var hand: RigidBody3D = a.bodies.hand_r
		var target: RigidBody3D = b.bodies.arm_l_lo
		var shift := Vector3(-b.reach_of("arm_l_lo", Climber.xf2(target), Vector2.LEFT) - a.reach_of("hand_r", Climber.xf2(hand), Vector2.RIGHT) - 0.001, target.global_position.y - hand.global_position.y, 0)
		for body: RigidBody3D in a.bodies.values():
			body.global_position += shift
			Climber.sync_server(body)
		if seen_remotely:
			a.set_remote_grip(1, b, "arm_l_lo")
		else:
			a.attach(1, target)
		var arm_passes: Array = []
		for mine in ["arm_r_lo", "arm_r_up"]:
			for other in (a.bodies[mine] as RigidBody3D).get_collision_exceptions():
				if other.get_meta("climber", null) == b:
					arm_passes.append("%s>%s" % [mine, other.get_meta("piece", "?")])
		var hand_passes: Array = []
		for other in hand.get_collision_exceptions():
			if other.get_meta("climber", null) == b:
				hand_passes.append(str(other.get_meta("piece", "?")))
		var label := "seen from another machine" if seen_remotely else "on its own machine"
		t("solid arm (%s): the forearm and upper arm of the holding arm pass through nothing of the held climber" % label, arm_passes.is_empty(), arm_passes)
		t("solid arm (%s): the holding hand passes through the held climber's body and limbs, not its hands and feet" % label, hand_passes.has("arm_l_lo") and hand_passes.has("chest") and hand_passes.has("arm_l_up") and not hand_passes.has("hand_r") and not hand_passes.has("foot_l"), hand_passes)
		if seen_remotely:
			a.set_remote_grip(1, null, "")
		else:
			for tick in 240:
				await frames(1)
			var l: Dictionary = a.limbs[1]
			var gap := 1.0
			if l.grab_climber == b:
				gap = target.to_global(l.contact_offset).distance_to(hand.to_global(l.end_offset))
			t("solid arm (%s): the grip holds at its contact with the arm solid (two seconds, under 1 cm)" % label, l.grab_climber == b and gap < 0.01, gap)
			a.release(1)
		var left: Array = []
		for other in hand.get_collision_exceptions():
			if other.get_meta("climber", null) == b:
				left.append(str(other.get_meta("piece", "?")))
		t("solid arm (%s): letting go makes the hand solid to it again" % label, left.is_empty(), left)
		a.remove()
		b.remove()
		await frames(3)
