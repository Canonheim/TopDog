extends Node3D
const FX = preload("res://ui3d/condor/effect.gd")
var fails := 0
var game := Game.new()

func check(ok: bool, message: String) -> void:
	if not ok:
		fails += 1
		push_error(message)

func actor(cid: int, pid: int, x: float) -> Climber:
	var c := Climber.new()
	c.climber_id = cid
	c.player_id = pid
	add_child(c)
	c.build(Vector2(x,0),self,Wardrobe.CLIMBER)
	c.freeze()
	game.climbers[cid] = c
	return c

func _ready() -> void:
	FX.prepare_unit(0)
	FX.drain()
	check(FX.template==null,"interrupted condor preload releases its model")
	game.world = self
	add_child(game)
	game.set_physics_process(false)
	game.phase = "between"
	game.roster = [{"pid":0,"peer":1,"name":"A"},{"pid":1,"peer":1,"name":"B"}]
	game.xp_tracker.begin(game.roster,true)
	game.xp_tracker.elapsed = 30
	var cam := Camera3D.new()
	add_child(cam)
	cam.position = Vector3(0,1,10)
	var older := actor(1,0,-3.0)
	var other := actor(2,1,3.0)
	var source := actor(3,0,-3.0)
	for body in source.bodies.values():
		body.global_position.y+=2.5
		Climber.sync_server(body)
	source.set_meta("condor_seed",42)
	await get_tree().physics_frame
	for target in [source,other]:
		var bird = FX.attach(source,cam)
		bird.set_process(false)
		game._pending_drops[3] = game._now + 6.0
		bird.drop_released.connect(game._watch_drop.bind(3,1),CONNECT_ONE_SHOT)
		bird.tick(FX.RELEASE + 0.01)
		var drop = bird.dropping
		drop.global_position = target.bodies.head.global_position + Vector3.UP * 0.45
		game._finish()
		check(game.phase=="between","final payout waits for a falling drop")
		for frame in 100:
			await get_tree().physics_frame
			if drop.landed: break
		var expected := older if target==source else other
		check(drop.landed and drop.mark.get_parent()==expected.bodies.head,"drop bypasses entire source and strikes next head")
		if drop.landed:
			var patch: MeshInstance3D=drop.mark.get_child(0)
			var vertices:PackedVector3Array=patch.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			check(vertices.size()==33 and patch.mesh.get_aabb().position.y<-.005,"splat curves around head")
			var offset:Vector3=drop.mark.position
			expected.bodies.head.global_position.x+=.1
			check(drop.mark.global_position.is_equal_approx(expected.bodies.head.to_global(offset)),"splat follows head")
		check(game._pending_drops.is_empty(),"landed drop resolved")
		check(game.xp_tracker.stats[0].head_hits==1,"exclude source but allow older same-owner head")
		bird.queue_free()
		await get_tree().process_frame
	check(game.xp_tracker.stats[1].head_hits==1,"opponent gets 50")
	game._pending_drops[3] = game._now + 6.0
	game._resolve_drop(other.bodies.chest,3,1)
	game._resolve_drop(other.bodies.head,3,1)
	check(game.xp_tracker.stats[1].head_hits==1,"body and duplicate excluded")
	var slope:=StaticBody3D.new()
	var col:=CollisionShape3D.new()
	var box:=BoxShape3D.new()
	box.size=Vector3(1,.1,1)
	col.shape=box
	slope.add_child(col)
	add_child(slope)
	slope.position=Vector3(5,1,0)
	slope.rotation.z=.5
	var test_drop:=FX.Drop.new()
	test_drop.begin(source,Vector3(5,1.5,0),FX.ink)
	for frame in 100:
		await get_tree().physics_frame
		if test_drop.landed:break
	check(test_drop.landed and test_drop.mark.get_parent()==slope and test_drop.mark.global_basis.y.dot(slope.global_basis.y)>.999,"splat follows sloped terrain")
	game._finish()
	check(game.phase=="over" and game.results.xp[1].rows["BIRD DROPPING"]==50,"final score includes head hit")
	var permanent_mark:=test_drop.mark
	game.climbers.erase(3)
	source.remove()
	await get_tree().process_frame
	await get_tree().process_frame
	check(is_instance_valid(permanent_mark) and permanent_mark.get_parent()==slope,"mark outlives source")
	print("CONDOR POINTS fails=",fails)
	for c in game.climbers.values(): c.remove()
	await get_tree().process_frame
	get_tree().quit(fails)
