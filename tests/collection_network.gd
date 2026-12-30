extends Node
## Exercise both directions of the loading barrier with two ENet branches.
const Prep = preload("res://ui3d/lock_effect_preparation.gd")
const Pack = Prep.Collection
var fails: Array[String] = []
var count := 0
var receipts := {}
var host: Game
var guest: Game
var guest_id: int
var server := ENetMultiplayerPeer.new()
var client := ENetMultiplayerPeer.new()

func check(ok: bool, message: String) -> bool:
	if not ok:
		fails.append(message)
		push_error(message)
	return ok

func record(g: Game, id: String, fx) -> void:
	if not check(is_instance_valid(fx) and fx.has_meta("effect_id") and fx.get_meta("effect_id")==id, "Unresolved " + id): return
	if not check(not receipts[g].has(id),"Repeated effect " + id): return
	receipts[g][id] = fx
	fx.set_process(false)
	count += 1

func make_branch(label: String, peer: ENetMultiplayerPeer, flip: int) -> Game:
	var top := Node.new()
	top.name = label
	add_child(top)
	var api := SceneMultiplayer.new()
	get_tree().set_multiplayer(api,top.get_path())
	api.multiplayer_peer = peer
	var view := SubViewport.new()
	view.own_world_3d = true
	view.size = Vector2i(550,330)
	top.add_child(view)
	var world := Node3D.new()
	view.add_child(world)
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.position = Vector3(.8*flip,2,6)
	var g := Game.new()
	g.world = world
	g.name = "Game"
	g.dress = false
	top.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	receipts[g] = {}
	g.climber_spawned.connect(func(c: Climber):
		c.set_physics_process(false)
		c.make_puppet()
		check(Prep.Collection.attach("monarch",c) == null,"Live body cannot be frozen by a cosmetic"))
	g.lock_effect.connect(func(id: String):
		var burst = Prep.burst(id,camera)
		Prep.into_world(burst,camera,world,g.lock_effect_at)
		record(g,id,burst))
	g.attached_lock_effect.connect(func(id: String,c: Climber):
		var fx = Prep.attach(id,c,camera)
		record(g,id,fx))
	return g

func pair(ids: Array, number: int) -> void:
	var seats := []
	for pid in 2:
		seats.append({"pid":pid,"name":"Test"+str(pid),"peer":guest_id if pid else 1,"slot":0,"tint":Color.WHITE,"appearance":{"effect":ids[pid]}})
	if not check(host.host_start({"mode":"scramble","timer":60,"base":"barrel","stage":"plaza"},seats),"start"): return
	var deadline := Time.get_ticks_msec()+15000
	while (host.phase != "between" or guest.phase != "between") and Time.get_ticks_msec()<deadline:
		await get_tree().process_frame
	if not check(host.effect_load_pending.is_empty() and guest.phase == "between" and host.phase == "between", "ready "+str([host.phase,guest.phase,host.effect_load_pending])): return
	var sorted := ids.duplicate()
	sorted.sort()
	for g: Game in [host,guest]:
		check(g.effect_load_report.errors.is_empty() and g.effect_load_report.effects == sorted, "Roster " + str(g.effect_load_report))
		g.phase = "round"
		g.dress = true
	for pid in 2:
		host._rpc_spawn.rpc(pid,100+pid,Vector2(float(pid)*4-2,1.4),"Test"+str(pid))
	deadline = Time.get_ticks_msec()+4000
	while guest.live.size() < 2 and Time.get_ticks_msec()<deadline: await get_tree().process_frame
	if not check(guest.live.size()==2 and host.live.size()==2,"Missing spawn"): return
	for pid in 2:
		var cid := 100+pid
		var actor: Climber = host.climbers[cid]
		host._rpc_freeze.rpc(cid,actor.pose(),"made","locked",2.,2.,true)
	deadline = Time.get_ticks_msec()+4000
	while receipts[guest].size()<2 and Time.get_ticks_msec()<deadline: await get_tree().process_frame
	if not check(receipts[host].size()==2 and receipts[guest].size()==2, "Wrong count "+str(ids)):return
	var seen := []
	for id in ids:
		for g: Game in [host,guest]:
			if not check(receipts[g].has(id),"Wrong roster ID "+id):return
			var fx = receipts[g][id]
			seen.append(fx)
			var pid := ids.find(id)
			var c: Climber = g.climbers[100+pid]
			check(c.state == Climber.State.FROZEN, "Did not lock "+id)
			if Pack.is_body(id):
				check(fx.get_parent()==c and fx.actors.size()==16 and fx==Prep.attach(id,c,null),"Attachment "+id)
			else:
				var p: Vector3 = fx.get_meta("world_burst")
				check(fx.get_parent()==g.world and Vector2(p.x,p.y).distance_to(c.centre_of_mass())<.001,"Burst centre "+id)
				fx.queue_free()
		check(receipts[host][id].seed_value!=receipts[guest][id].seed_value, "Repeated roll "+id)
	for g: Game in [host,guest]:
		g.dress = false
		g.end_match()
		receipts[g].clear()
	await get_tree().process_frame
	await get_tree().process_frame
	check(seen.all(func(it):return not is_instance_valid(it)),"Leaked visuals "+str(ids))
	check(Prep.pending.is_empty() and Prep.cold_requests.is_empty(), "Late loads " + str(Prep.cold_requests))
	print("MATCH ",number," ",ids," ",count," receipts")

func _ready() -> void:
	Game.grow_spawns = false
	server.set_bind_ip("127.0.0.1")
	var port := 38810
	while port<38820 and server.create_server(port,2)!=OK: port+=1
	if not check(port<38820 and client.create_client("127.0.0.1",port)==OK,"Start loopback"):
		get_tree().quit(2)
		return
	host = make_branch("Host",server,-1)
	guest = make_branch("Guest",client,1)
	var deadline := Time.get_ticks_msec()+5000
	while host.multiplayer.get_peers().is_empty() and Time.get_ticks_msec()<deadline: await get_tree().process_frame
	if check(not host.multiplayer.get_peers().is_empty(),"ENet connection failed"):
		guest_id = host.multiplayer.get_peers()[0]
		var ids := Pack.ENTRIES.keys()
		for i in ids.size()/2:
			var p := [ids[i],ids[ids.size()-1-i]]
			if i%2==1:p.reverse()
			await pair(p,i)
			if not fails.is_empty():break
	check(count==68,"Expected 68 activations, got "+str(count))
	client.close()
	server.close()
	Prep.drain()
	await get_tree().process_frame
	print("ENET_COLLECTION ", JSON.stringify({"receipts":count, "errors":fails}))
	get_tree().quit(int(not fails.is_empty()))
