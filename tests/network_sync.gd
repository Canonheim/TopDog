extends "res://tests/battery.gd"
## Three ENet peers with separate worlds. Run at real time, -- --no-steam.
## Pause replication to reproduce lost/late packets without random network faults.
var games: Array[Game] = []
var peers: Array[ENetMultiplayerPeer] = []

func _ready() -> void:
	Game.grow_spawns = false
	var port := 19000 + randi() % 5000
	for i in 3:
		var viewport := SubViewport.new()
		viewport.name = "Peer%d" % i
		viewport.own_world_3d = true
		viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		add_child(viewport)
		var api := SceneMultiplayer.new()
		get_tree().set_multiplayer(api, viewport.get_path())
		var g := Game.new()
		g.name = "Game"
		g.dress = false
		g.world = Node3D.new()
		viewport.add_child(g.world)
		viewport.add_child(g)
		games.append(g)
		var peer := ENetMultiplayerPeer.new()
		peers.append(peer)
		var err := peer.create_server(port, 3) if i == 0 else peer.create_client("127.0.0.1", port)
		if err != OK:
			get_tree().quit(1)
			return
		api.multiplayer_peer = peer
	for i in 300:
		if games.all(func(g): return g.multiplayer.get_peers().size() == 2):
			break
		await frames(1)
	var host := games[0]
	var client := games[1]
	host.bot_drivers[0] = Drivers.ScriptDriver.new()
	client.bot_drivers[1] = Drivers.ScriptDriver.new()
	var players := [{"pid":0,"name":"Host","peer":1,"slot":0,"tint":Color.RED},
		{"pid":1,"name":"Client","peer":client.me(),"slot":0,"tint":Color.BLUE}]
	host.host_start({"mode":"scramble","timer":60.0,"stage":"plaza","base":"barrel"}, players)
	await wait_phase(host, "round", 6.0)
	await frames(24)
	t("three peers in Classic", games.all(func(g): return g.phase == "round" and g._sync_enabled and g.live == host.live))
	if not fails:
		for g in games:
			g.set_physics_process(false)
			for c: Climber in g.climbers.values():
				c.set_physics_process(false)
				c.release_all()
				for body: RigidBody3D in c.bodies.values():
					body.freeze = true
		await frames(8)
		await _pose_recovery()
		_motion()
		await _objects()
		await _grips()
		await _water(players)
	for g in games:
		g.end_match()
	for peer in peers:
		peer.close()
	await frames(3)
	print("RESULT fails=", fails)
	get_tree().quit(fails)

func _pose_recovery() -> void:
	for pid in 2:
		var owner := games[pid]
		var id: int = owner.live[pid]
		var actor: Climber = owner.climbers[id]
		var p := actor.pose()
		for i in range(0, p.size(), 3):
			p[i] += 0.23
			p[i+1] += 0.04 * cos(i)
			p[i+2] = wrapf(p[i+2] + 0.1 * sin(i), -PI, PI)
		actor.apply_pose(p)
		# Simulate the last moving packet missing both receivers. Only the sender
		# remembers this position. No further motion prompts another update.
		owner._last_sent[id] = [actor.pose(), owner._now, actor.touches_solid(), not actor.is_attached()]
		owner._now += 0.6
		owner._stream_t = 0.0
		owner._tick_owned(0.001)
		await frames(10)
		for g in games:
			if g == owner: continue
			g._now += 0.8
			g._tick_puppets()
			var received: PackedFloat32Array = g.climbers[id].pose()
			var worst := 0.0
			var angle := 0.0
			for i in range(0, p.size(), 3):
				worst = maxf(worst, Vector2(p[i]-received[i], p[i+1]-received[i+1]).length())
				angle = maxf(angle, absf(angle_difference(p[i+2],received[i+2])))
			t("peer %d recovers all 16 pieces of player %d" % [games.find(g),pid], worst < 0.0002 and angle < 0.0001, [worst, angle])
			var seq: int = g._last_seq[id]
			g._store_pose(id, seq-1, received, false, false, seq-1)
			t("older pose ignored", g._last_seq[id] == seq)

# A slow frame can miss a whole interval. Check that a jump still snaps
# instead of sweeping a limb across the ring and that ordinary motion blends.
func _motion() -> void:
	var observer := games[2]
	var id: int = observer.live[0]
	var puppet: Climber = observer.climbers[id]
	var first := puppet.pose()
	var second := first.duplicate()
	for i in range(0, first.size(), 3):
		second[i] += 0.16
		second[i+1] += 0.02 * sin(i)
		second[i+2] += 0.05
	var delay := maxf(Feel.get_k("puppet_delay"), 1.25 / observer.stream_hz())
	var now := observer._now
	observer._puppet_buf[id] = [[now,first],[now+0.04,second]]
	observer._now = now + delay + 0.02
	observer._tick_puppets()
	var mid := puppet.pose()
	var correct := true
	for i in range(0, first.size(), 3):
		correct = correct and absf(mid[i] - first[i] - 0.08) < 0.0001
		correct = correct and absf(angle_difference(first[i+2],mid[i+2]) - 0.025) < 0.0001
	t("all moving pieces interpolate at the same instant", correct)
	var jumped := second.duplicate()
	for i in range(0, first.size(), 3):
		jumped[i] += 2.0
	observer._puppet_buf[id].append([now+0.08,jumped])
	observer._now += 0.2
	observer._tick_puppets()
	t("skipped interval snaps the entire body", absf(puppet.pose()[0]-jumped[0]) < 0.0001 and observer._puppet_buf[id].size() == 1)
	puppet.apply_pose(first)


# Physics catch-up can tick several times before the next ENet poll. Wait for
# accepted serials on both peers, with a wall-time limit and no blind retries.
func _accepted(field: String, target: int, ms: int) -> bool:
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < ms:
		if games.slice(1).all(func(g): return g.get(field) == target):
			return true
		await get_tree().process_frame
	return games.slice(1).all(func(g): return g.get(field) == target)


func _objects() -> void:
	var host := games[0]
	var client := games[1]
	var id: int = client.live[1]
	var generation := host.chair_generation
	var old_seed: int = host.settings.seed ^ 1
	for g in games.slice(1):
		var instance: Node3D = g.chair
		var serial: int = g._chair_serial
		g._rpc_retire_chair(generation,old_seed)
		g._rpc_spawn_chair(generation+1,Vector2(0,0),Vector2i(9,12),old_seed)
		g._rpc_chair_transition(generation,-1,-1,Vector3.ZERO,Transform3D.IDENTITY,16,false,Basis.IDENTITY,serial+1,0,old_seed)
		t("stale match cannot retire, respawn or move current chair", g.chair==instance and g.chair_generation==generation and g._chair_serial==serial and g.chair.hit_count==0)
	var base := host.chair.global_transform
	client.chair.float_time += 0.75
	host._send_chair_transition()
	t("both peers accept bubble update", await _accepted("_chair_serial",host._chair_serial,350))
	print("BUBBLE serials=", games.map(func(g):return g._chair_serial), " ages=",games.map(func(g):return g.chair.float_time))
	t("bubble rotation realigned", absf(client.chair.float_time - host.chair.float_time) < 0.04)
	var point := Vector3(0.1,0.31,0)
	var basis := Basis(Vector3.BACK,0.35)
	for limb in 4:
		host._chair_serial += 1
		host._rpc_chair_transition.rpc(generation,id,limb,point,base,4,false,basis,host._chair_serial,0.0)
		t("reliable grip on limb %d arrives" % limb,await _accepted("_chair_serial",host._chair_serial,350))
		for g in [client,games[2]]:
			var c: Climber = g.climbers[id]
			var end: RigidBody3D = c.bodies[c.limbs[limb].def.end]
			if g.chair.limb != limb or (g.chair.global_transform * point).distance_to(end.global_position) >= 0.0001 or not g.chair.global_basis.is_equal_approx(end.global_basis*basis):
				print("CHAIR expected serial=",host._chair_serial," actual=",g._chair_serial," limb=",g.chair.limb," delta=",(g.chair.global_transform * point).distance_to(end.global_position)," drops=",Net.rejections)
			t("chair stays anchored on limb %d" % limb, g.chair.limb == limb and (g.chair.global_transform * point).distance_to(end.global_position) < 0.0001 and g.chair.global_basis.is_equal_approx(end.global_basis * basis))
	# Miss every pickup sample on one receiver, then deliver the throw.
	games[2].chair.float_above(host.chair_spawn_top)
	games[2].chair.holder = -1
	games[2].chair.limb = -1
	var released := Transform3D(Basis(Vector3.BACK,-0.45),Vector3(3,4,0))
	host._chair_serial += 1
	host._rpc_chair_transition.rpc(generation,-1,-1,Vector3.ZERO,released,6,false,Basis.IDENTITY,host._chair_serial,0.0)
	t("both peers accept the throw",await _accepted("_chair_serial",host._chair_serial,350))
	for g in [client,games[2]]:
		g._rpc_chair_pose(generation,id,3,point,base,4,false,basis,host._chair_serial-1,0.0)
		for i in 120: g._tick_chair(1.0/120.0)
		t("throw converges without duplicate hits or stale regrab", g.chair.holder == -1 and g.chair.hit_count == 6 and g.chair.collision_layer == 0 and g.chair.global_transform.is_equal_approx(released))
		var invalid := released
		invalid.basis = Basis.from_scale(Vector3(12,1,1))
		g._rpc_chair_pose(generation,-1,-1,Vector3.ZERO,invalid,7,false,Basis.IDENTITY,host._chair_serial+1,0.0)
		t("bad transform cannot consume next chair serial", g._chair_serial == host._chair_serial and g.chair.hit_count == 6 and g.chair.global_transform.is_equal_approx(released))
	var remote: Climber = host.climbers[id]
	var airborne := remote.pose()
	for i in range(1,airborne.size(),3): airborne[i] += 15
	var old_line := host.line
	host._broadcast_freeze(id,airborne,"locked",true)
	t("claiming a weld in midair cannot lock in",remote.state == Climber.State.PUPPET and host.live.get(1) == id and host.line == old_line)
	var pos := Vector3(4.25, 8.0, 0)
	client.pinata_director._spawn(99,pos,2,false,host.settings.seed+1)
	t("stale match cannot spawn a new pinata", client.pinata_director.received_generation != 99)
	host.pinata_director._spawn.rpc(45,pos,2)
	await frames(10)
	t("pinata position and rarity agree", games.all(func(g): return is_instance_valid(g.pinata_director.current) and g.pinata_director.current.global_position == pos and g.pinata_director.current.rarity == 2))
	client.pinata_director._collect(45,"",0,-1,Vector3.ZERO,host.settings.seed+1)
	t("stale match cannot collect a pinata",client.pinata_director.collected_generation != 45)
	host.pinata_director._collect.rpc(45)
	await frames(8)
	t("pinata collected across peers", games.all(func(g): return g.pinata_director.collected_generation == 45))

func _grips() -> void:
	var host := games[0]
	var client := games[1]
	var id: int = client.live[1]
	var target_id: int = host.live[0]
	var actor: Climber = client.climbers[id]
	var target: Climber = client.climbers[target_id]
	var receiver: Climber = host.climbers[target_id]
	var key := Vector2i(id,0)
	var anchor := Vector3(0.03,0.07,0)
	client._rpc_grabbed.rpc_id(1,target_id,id,0,true,"hand_r",35)
	actor.limbs[0].grab_piece = "hand_r"
	actor.limbs[0].contact_offset = anchor
	actor.grip_anchor_changed.emit(actor,0,target)
	await frames(8)
	t("spectator receives moved grip anchor",games[2].climbers[id].visual_grips.get(0,{}).get("contact") == anchor)
	for serial in [37,36,35]:
		client._rpc_pull.rpc_id(1,target_id,id,0,"hand_r",anchor,Vector3.RIGHT*serial,true,false,Vector3.ZERO,false,Climber.GRIP_SOFT,Vector3.ZERO,serial)
		await frames(5)
	t("delayed pull cannot move a newer contact", host._pulls.get(target_id,{}).get(key,{}).get("seq") == 37)
	client._rpc_grabbed.rpc_id(1,target_id,id,0,false)
	client._rpc_grabbed.rpc_id(1,target_id,id,0,true,"hand_r",41)
	await frames(8)
	client._rpc_pull.rpc_id(1,target_id,id,0,"hand_r",anchor,Vector3.RIGHT,true,false,Vector3.ZERO,false,Climber.GRIP_SOFT,Vector3.ZERO,40)
	await frames(6)
	t("old force stays out of regrab", receiver.remote_grabbed == 1 and not host._pulls[target_id][key].has("force"))
	host._rpc_spawn.rpc(1,999,Vector2(3,1),"Reset")
	await frames(8)
	t("respawn clears incoming grips even before release",receiver.remote_grabbed == 0 and receiver.incoming_grip_pieces.is_empty() and not host._pulls.has(target_id))
	t("all peers removed old climber", games.all(func(g): return not g.climbers.has(id) and g.live[1] == 999))
	var frozen := receiver.pose()
	host._rpc_freeze.rpc(target_id,frozen,"made","locked",3.0,4.0,true)
	await frames(8)
	host._rpc_pose_q.rpc(target_id,999999,Game.PoseWire.pack(frozen),0)
	host._rpc_reset_charge.rpc(target_id,1.0)
	await frames(8)
	for g in games:
		var tower_piece: Climber = g.climbers[target_id]
		t("tower stays locked despite late updates", tower_piece.state == Climber.State.FROZEN and tower_piece.reset_charge == 0.0 and _pose_diff(tower_piece.pose(), frozen) < 0.0001 and not g._puppet_buf.has(target_id))

func _water(players: Array) -> void:
	var host := games[0]
	# Rejoining a different host after a long match cannot suppress a new spawn.
	for g in games.slice(1): g.chair_generation = 245
	for g in games: g.set_physics_process(true)
	host.host_start({"mode":"delmar","timer":60.0,"stage":"plaza","base":"barrel"},players)
	await wait_phase(host,"round",6.0)
	await frames(18)
	t("new match accepts its first chair on all peers", games.all(func(g): return g.chair != null and g.chair_generation == 1))
	t("three peers in Del Mar",games.all(func(g): return g.phase == "round" and g.stage.floaties != null))
	if host.stage.floaties == null: return
	for g in games: g.set_physics_process(false)
	await frames(8)
	for g in games.slice(1):
		for i in 120: g.stage.floaties.tick(1.0/120.0)
	var water := host.stage.floaties.drift_snapshot()
	# Send the exact production snapshot. Record each peer BEFORE allowing
	# the next normal 4 Hz update. A lost datagram must recover on a later one.
	host.clock = 42.0
	host._send_clock()
	var initial := host._clock_serial
	var first := await _accepted("_clock_serial",initial,250)
	for g in games:
		print("DEL MAR baseline peer=",games.find(g)," phase=",g._phase_id," target=",initial," serial=",g._clock_serial," water=",g.stage.floaties.drift_snapshot()==water," clock=",g.clock," line=",g.line)
	if not first:
		# Continue only at the production cadence, through the next reliable
		# baseline. Never skip verification on a peer missing its initial packet.
		for i in int(Game.CLOCK_HZ):
			host._send_clock()
			if await _accepted("_clock_serial",host._clock_serial,250): break
		t("both clients recover by the next reliable baseline",games.slice(1).all(func(g):return g._clock_serial==host._clock_serial))
	for g in games.slice(1):
		var peer := games.find(g)
		var before: PackedFloat64Array = g.stage.floaties.drift_snapshot()
		var accepted: int = g._clock_serial
		var time: float = g.clock
		var line_before: float = g.line
		t("peer %d accepts host clock serial" % peer,accepted == host._clock_serial)
		t("peer %d restores drift after one second of skew" % peer,before == water)
		t("peer %d restores timer" % peer,time == 42.0)
		t("peer %d restores line" % peer,line_before == host.line)
		var old := water.duplicate()
		old[0] += 1.0
		g._rpc_clock(10.0,host.line+4,host.settings.seed,host._phase_id-1,accepted+1,old)
		g._rpc_clock_baseline(15.0,host.line+4,host.settings.seed,host._phase_id,accepted-1,old)
		g._rpc_clock(15.0,host.line+4,host.settings.seed,host._phase_id,accepted-1,old)
		g._rpc_clock(13.0,host.line+4,host.settings.seed+1,host._phase_id,accepted+1,old)
		t("old clocks cannot change serial or timer", g._clock_serial==accepted and g.clock==time)
		t("old clocks cannot raise line",g.line == line_before)
		t("old snapshots cannot change drift",g.stage.floaties.drift_snapshot()==before)
		old[1] = NAN
		g._rpc_clock(17.0,host.line+5,host.settings.seed,host._phase_id,accepted+1,old)
		t("malformed water leaves all fields untouched", g._clock_serial==accepted and g.clock==time and g.line==line_before and g.stage.floaties.drift_snapshot()==before)
	# Deliberately omit a complete serial for both clients and ensure a fresh
	# update is accepted even if the missing packet turns up afterward.
	host._clock_serial += 1
	var missed := host._clock_serial
	host.stage.floaties.tick(0.25)
	host.clock = 41.5
	host._send_clock()
	for i in int(Game.CLOCK_HZ):
		if await _accepted("_clock_serial",host._clock_serial,250): break
		host._send_clock()
	await _accepted("_clock_serial",host._clock_serial,300)
	for g in games.slice(1):
		g._rpc_clock(41.75,host.line+2,host.settings.seed,host._phase_id,missed,water)
		print("DEL MAR recovery peer=",games.find(g)," target=",host._clock_serial," accepted=",g._clock_serial," clock=",g.clock)
		t("fresh snapshot recovers despite skipped serial",g._clock_serial==host._clock_serial and g.clock==host.clock and g.line==host.line and g.stage.floaties.drift_snapshot()==host.stage.floaties.drift_snapshot())
	# No capabilities in the simulated lobby. The host must use legacy packets.
	var online := Net.online
	Net.online = true
	var members: Dictionary = Net.members
	Net.members = {1: {}, games[1].me(): {}}  # (a guest on an older build: it never says state_sync)
	host.host_start({"mode":"scramble","timer":60.0,"stage":"plaza","base":"barrel"},players)
	Net.online = online
	Net.members = members
	for g in games: g.set_physics_process(true)
	await wait_phase(host,"round",6.0)
	await frames(30)
	t("mixed lobby falls back to legacy packets",games.all(func(g): return not g._sync_enabled and g.phase == "round" and g.chair != null and absf(g.clock-host.clock)<0.25))
