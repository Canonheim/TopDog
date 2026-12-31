extends Node
## Synthetic remote owner: isolated physics, quantized delayed snapshots and delayed forces.
## Exercises latency/interpolation; does not emulate Steam routing or bandwidth congestion.
const Drivers=preload("res://climber/drivers.gd")
const Wire=preload("res://net/pose_wire.gd")
var game: Node
var cid: int
var actor: Climber
var driver=Drivers.ScriptDriver.new()
var viewport: SubViewport
var world: Node3D
var mirrors: Dictionary={}
var mirror_buffers: Dictionary={}
var load_sequence: Dictionary={}
var force_sequence: Dictionary={}
var terrain: Dictionary={}
var packets: Array=[]
var now:=0.0
var send_time:=0.0
var scene_time:=0.0
var rng:=RandomNumberGenerator.new()
var one_way:=.05
var jitter:=.015
var loss:=.01
var sent:=0
var dropped:=0
var delivered:=0
var received_kinds: Dictionary={}
var outgoing: Dictionary={}
var incoming: Dictionary={}
var stopped:=false
func setup(owner: Node,id: int,feet: Vector2) -> void:
 game=owner;cid=id;rng.seed=424242
 viewport=SubViewport.new();viewport.own_world_3d=true;viewport.size=Vector2i(2,2)
 viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
 add_child(viewport);world=Node3D.new();viewport.add_child(world)
 _sync_terrain(game.world)
 actor=Climber.new();actor.climber_id=cid;actor.owner_peer=1;viewport.add_child(actor)
 actor.build(feet,world,null);actor.driver=driver
 actor.grab_made.connect(_grabbed);actor.grab_lost.connect(_released)
func enqueue(kind: String,data: Dictionary,reliable:=false) -> void:
 if stopped:return
 sent+=1
 if not reliable and rng.randf()<loss:dropped+=1;return
 data=data.duplicate(true);data.sequence=sent
 packets.append({"at":now+maxf(0,one_way+rng.randf_range(-jitter,jitter)),"kind":kind,"data":data.duplicate(true)})
func load_from(source: Climber,limb: int,connected: bool) -> void:
 var grip: Dictionary=source.limbs[limb]
 enqueue("load",{"key":Vector2i(source.climber_id,limb),"piece":grip.grab_piece,"offset":grip.contact_offset,"force":grip.contact_force,"lead":grip.contact_lead,"hanging":grip.load_hanging,"mode":grip.load_mode,"end":grip.end_offset,"supported":source.grounded_locally(),"directly_supported":source.touches_solid(),"connected":connected},not connected)
func hold_from(limb: int,from_id: int,word: Dictionary) -> void:
 var data:=word.duplicate();data["limb"]=limb;data["from"]=from_id
 enqueue("hold_in",data)
func _physics_process(dt: float) -> void:
 if stopped or not is_instance_valid(actor):return
 now+=dt/maxf(.001,Engine.time_scale)
 for i in range(packets.size()-1,-1,-1):
  if packets[i].at>now:continue
  var packet=packets[i];packets.remove_at(i);delivered+=1;_deliver(packet.kind,packet.data)
 var render_time:=now-one_way-maxf(Feel.get_k("puppet_delay"),1.25/game.stream_hz())
 for id in mirror_buffers:
  if not mirrors.has(id):continue
  var buf: Array=mirror_buffers[id]
  if buf.is_empty():continue
  while buf.size()>2 and buf[1][0]<render_time:buf.pop_front()
  var a: Array=buf[0];var b: Array=buf[-1]
  for i in range(buf.size()-1):
   if buf[i][0]<=render_time and buf[i+1][0]>=render_time:a=buf[i];b=buf[i+1];break
  var span: float=b[0]-a[0]
  var blend:=0.0 if span<=0 else clampf((render_time-a[0])/span,0,1)
  mirrors[id].apply_pose(game._lerp_pose(a[1],b[1],blend))
 actor.remote_pulls.clear();actor.remote_support=false
 for key in incoming.keys():
  var sample: Dictionary=incoming[key]
  if not game.climbers.has(key.x):incoming.erase(key);continue
  # Force expires, but a lost sample is not a reliable grip-release event.
  if now-float(sample.time)>.25:continue
  actor.remote_pulls[key]=sample;actor.remote_support=actor.remote_support or sample.supported
 actor.remote_grabbed=incoming.size()
 send_time+=dt/maxf(.001,Engine.time_scale)
 if send_time>=1.0/game.stream_hz():
  send_time=0
  enqueue("pose",{"stamp":int(now*1000),"pose":Wire.pack(actor.pose()),"strain":actor.grip_strain_bytes(),"support":actor.touches_solid()})
  for id in game.climbers:
   if id==cid:continue
   var c: Climber=game.climbers[id]
   if not is_instance_valid(c) or c.removed:continue
   _ensure_mirror(c)
   enqueue("mirror",{"id":id,"pose":Wire.pack(c.pose()),"support":c.touches_solid(),"frozen":c.state==Climber.State.FROZEN,"stamp":now})
  for key in actor.hold_out:
   var word: Dictionary=actor.hold_out[key].duplicate()
   word["target"]=key.x;word["limb"]=key.y
   enqueue("hold",word)
  for limb in outgoing.keys():
   var grip: Dictionary=actor.limbs[limb]
   if is_instance_valid(grip.grab_climber):
    enqueue("force",{"target":grip.grab_climber.climber_id,"limb":limb,"piece":grip.grab_piece,"offset":grip.contact_offset,"force":grip.contact_force,"lead":grip.contact_lead,"hanging":grip.load_hanging,"mode":grip.load_mode,"end":grip.end_offset,"supported":actor.grounded_locally(),"connected":true})
 scene_time+=dt
 if scene_time>=.5:
  scene_time=0;_sync_terrain(game.world)
 for id in mirrors.keys():
  if not game.climbers.has(id):mirrors[id].remove();mirrors.erase(id);mirror_buffers.erase(id)
 if game.stage!=null and game.stage.out_of_bounds(actor.centre_of_mass()):
  game.announce.emit("Network test NPC left the arena; press numpad * to reset it.",false)
  stopped=true;packets.clear();actor.freeze()
func _deliver(kind: String,data: Dictionary) -> void:
 received_kinds[kind]=int(received_kinds.get(kind,0))+1
 match kind:
  "pose":game._rpc_dev_npc_pose.rpc(cid,data.stamp,data.pose,data.support,data.strain)
  "mirror":
   if not mirrors.has(data.id):return
   var c: Climber=mirrors[data.id]
   if data.stamp<=float(c.get_meta("dev_stamp",-1)):return
   c.set_meta("dev_stamp",data.stamp);c.puppet_on_support=data.support
   if not mirror_buffers.has(data.id):mirror_buffers[data.id]=[]
   mirror_buffers[data.id].append([data.stamp,Wire.unpack(data.pose)])
   if mirror_buffers[data.id].size()>12:mirror_buffers[data.id].pop_front()
   if data.frozen and c.state!=Climber.State.FROZEN:c.freeze()
  "load":
   if int(data.sequence)<=int(load_sequence.get(data.key,-1)):return
   load_sequence[data.key]=data.sequence
   if not data.connected:
    incoming.erase(data.key)
    if mirrors.has(data.key.x):mirrors[data.key.x].set_remote_grip(data.key.y,null,"")
    return
   if mirrors.has(data.key.x):
    var source: Climber=mirrors[data.key.x]
    source.set_remote_grip(data.key.y,actor,data.piece)
   data.time=now;incoming[data.key]=data
  "hold":
   # The NPC's word on a host climber's grip on it (Game._rpc_hold's path).
   var gripper: Climber=game.climbers.get(data.target)
   if gripper==null or gripper.state!=Climber.State.LIVE or data.limb<0 or data.limb>=gripper.limbs.size():return
   var held=gripper.limbs[data.limb].grab_climber
   if not is_instance_valid(held) or held.climber_id!=cid:return
   gripper.accept_hold(data.limb,data)
  "hold_in":
   # A host climber's word on the NPC's grip on it.
   if data.limb<0 or data.limb>=actor.limbs.size():return
   var mine=actor.limbs[data.limb].grab_climber
   if not is_instance_valid(mine) or mine.climber_id!=int(data.from):return
   actor.accept_hold(data.limb,data)
  "force":
   if int(data.sequence)<=int(force_sequence.get(data.limb,-1)):return
   force_sequence[data.limb]=data.sequence
   game._dev_force_serial+=1
   game._rpc_dev_npc_force.rpc(game._dev_force_serial,cid,data.target,data.limb,data.piece,data.offset,data.force,data.supported,data.connected,data.get("lead",Vector3.INF),data.get("hanging",false),data.get("mode",Climber.GRIP_SOFT),data.get("end",Vector3.INF))
func _ensure_mirror(source: Climber) -> void:
 if mirrors.has(source.climber_id):return
 var copy:=Climber.new();copy.climber_id=source.climber_id;copy.owner_peer=source.owner_peer
 viewport.add_child(copy);copy.build(source.spawn_at,world,null);copy.driver=Drivers.NullDriver.new()
 copy.make_puppet();copy.apply_pose(source.pose());mirrors[source.climber_id]=copy
func _grabbed(_c: Climber,limb: int,other: Object) -> void:
 var target:=Climber.climber_of(other)
 if target!=null and target.state!=Climber.State.FROZEN:outgoing[limb]=target.climber_id
func _released(_c: Climber,limb: int) -> void:
 if not outgoing.has(limb):return
 enqueue("force",{"target":outgoing[limb],"limb":limb,"piece":"","offset":Vector3.ZERO,"force":Vector3.ZERO,"supported":false,"connected":false},true)
 outgoing.erase(limb)
func _sync_terrain(root: Node) -> void:
 var seen: Dictionary={}
 _copy_shapes(root,seen)
 for id in terrain.keys():
  if not seen.has(id):terrain[id].queue_free();terrain.erase(id)
func _copy_shapes(node: Node,seen: Dictionary) -> void:
 if node is PhysicsBody3D and not node.has_meta("climber"):
  var id:=node.get_instance_id();seen[id]=true
  if not terrain.has(id):
   var copy:=StaticBody3D.new();world.add_child(copy)
   for child in node.get_children():
    if child is CollisionShape3D:
     var shape:=CollisionShape3D.new();shape.shape=child.shape;shape.transform=child.transform;shape.disabled=child.disabled;copy.add_child(shape)
   if node.has_meta("no_weld"):copy.set_meta("no_weld",true)
   terrain[id]=copy
  var copy: StaticBody3D=terrain[id];copy.global_transform=node.global_transform;copy.collision_layer=node.collision_layer;copy.collision_mask=node.collision_mask
  Climber.sync_server(copy)
 for child in node.get_children():_copy_shapes(child,seen)
func stop() -> void:
 stopped=true;packets.clear()
 if is_instance_valid(actor):actor.remove()
 for copy in mirrors.values():if is_instance_valid(copy):copy.remove()
 mirrors.clear()
