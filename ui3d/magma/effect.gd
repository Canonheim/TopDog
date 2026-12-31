extends Node3D
const Layout=preload("res://climber/body_layout.gd")
const Lod=preload("res://ui3d/lock_effect_lod.gd")
const MATERIAL=preload("res://ui3d/magma/coal.tres")
const DURATION=2.2
const AUDIO=preload("res://ui3d/petrified/audio.gd")
const SIZZLES=[preload("res://audio/sfx/peak/sizzle_01.wav"),preload("res://audio/sfx/peak/sizzle_02.wav")]
const HISSES=[preload("res://audio/sfx/peak/steam_hiss_01.wav"),preload("res://audio/sfx/peak/steam_hiss_02.wav")]
const LOOP_PATH="res://audio/sfx/peak/steam_loop.wav"
static var loop_stream:AudioStream
const STEAM_GAIN=.8
const GRIP_STEAM_SIZE=.05
var steam_hits:=0
var grip_puff:CPUParticles3D
var grip_loop:AudioStreamPlayer3D
var release_voice:AudioStreamPlayer3D
var heat_time:=-1.
const STEAM=preload("res://ui3d/magma/steam.tres")
const COAL=preload("res://ui3d/magma/rock.tres")
var steam: MultiMeshInstance3D
var voice: AudioStreamPlayer3D
var steam_clock:=0.0
var steam_update_max_us:=0
var owner_ref: WeakRef
var frozen_complete:=false
static var steam_mesh:=QuadMesh.new()
const GRABS=preload("res://ui3d/petrified/grabs.gd")
const DEBRIS=preload("res://ui3d/petrified/debris.gd")
var debris: Node3D
var grab_watch: Node
var rng:=RandomNumberGenerator.new()
var stone_seed:=0.0
var pattern:=Vector2.ZERO
static var prepared:=false
static var preparing:=false
var skins: Array=[]
var age:=0.0
var setup_us:=0
static func prepare() -> void:
 if preparing:
  while not prepared:await (Engine.get_main_loop() as SceneTree).process_frame
  return
 preparing=true
 var tree:=Engine.get_main_loop() as SceneTree
 await tree.process_frame
 var view:=SubViewport.new();view.size=Vector2i(32,32);view.own_world_3d=true;view.render_target_update_mode=SubViewport.UPDATE_ALWAYS;view.msaa_3d=tree.root.msaa_3d;tree.root.add_child(view)
 var model:=Wardrobe.CLIMBER.instantiate();view.add_child(model)
 var fx:=new();model.add_child(fx);fx.setup(model,false)
 var camera:=Camera3D.new();camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=3;camera.position=Vector3(0,1,5);view.add_child(camera)
 var light:=DirectionalLight3D.new();view.add_child(light)
 var dust:=DEBRIS.new();view.add_child(dust);dust.burst(Vector3(0,1,0));
 fx.create_steam();fx.update_steam(3.0)
 dust.rocks.material_override=COAL
 var muted:=AudioStreamPlayer3D.new();muted.volume_db=-80;view.add_child(muted)
 fx.prepare_grip()
 fx.grip_puff.global_position=Vector3(0,1,.5)
 fx.grip_puff.restart()
 for sound in SIZZLES+HISSES+AUDIO.ENCASING+[loop_stream]:
  muted.stream=sound;muted.play()
  await preload("res://ui3d/drawn_frames.gd").wait()
 muted.stop()
 await preload("res://ui3d/drawn_frames.gd").wait(4)
 view.queue_free();prepared=true
static func attach_owner(owner_node: Node,animate:=true) -> Node:
 var old:=owner_node.get_node_or_null("Magma")
 if old!=null:return old
 var fx:=new();fx.name="Magma";owner_node.add_child(fx);fx.set_process(false);fx.begin(owner_node,animate);return fx
func begin(owner_node: Node,animate: bool) -> void:
 if not prepared:await prepare()
 if not is_instance_valid(self) or not is_instance_valid(owner_node):return
 var begin_start:=Time.get_ticks_usec()
 owner_ref=weakref(owner_node)
 setup(owner_node,animate);set_process(animate)
 debris=DEBRIS.new();add_child(debris)
 if owner_node is Climber:grab_watch=GRABS.watch(self,owner_node)
 debris.rocks.material_override=COAL
 prepare_grip()
 debris.dust.hide()
 create_steam();set_process(true);set_meta("ready",true)
 setup_us=Time.get_ticks_usec()-begin_start
func setup(owner_node: Node,animate: bool) -> void:
 var start:=Time.get_ticks_usec();var bottom:=INF;var top:=-INF;var center:=Vector3.ZERO
 for key in Layout.ORDER:
  var body: Node=owner_node.bodies.get(key) if owner_node is Climber else owner_node
  if body==null:continue
  var skin:=body.find_child(Layout.PIECES[key].mesh,true,false) as MeshInstance3D
  if skin==null:continue
  var box: AABB=skin.global_transform*skin.mesh.get_aabb()
  bottom=minf(bottom,box.position.y);top=maxf(top,box.end.y);center+=skin.global_position
  skins.append({"node":skin,"original":skin.material_override})
 rng.randomize();stone_seed=rng.randf()*100;pattern=Vector2(rng.randf()*TAU,rng.randf_range(5.5,9.0))
 for entry in skins:
  entry.node.set_instance_shader_parameter("stone_floor",bottom)
  entry.node.set_instance_shader_parameter("stone_height",maxf(.1,top-bottom))
  entry.node.set_instance_shader_parameter("stone_seed",stone_seed)
  entry.node.set_instance_shader_parameter("stone_pattern",pattern)
  entry.node.set_instance_shader_parameter("stone_progress",0.0 if animate else 1.0)
  entry.node.material_override=MATERIAL
 if animate and not skins.is_empty():AUDIO.play(self,center/skins.size(),true).volume_db=linear_to_db(.7)
 if owner_node is Climber:Lod.register(self,Lod.LEGENDARY_GROUP,center/maxi(1,skins.size()),owner_node)
 set_meta("persistent_lock_effect",true);tick(0.0 if animate else DURATION)
 setup_us=Time.get_ticks_usec()-start
func tick(t: float) -> void:
 age=t
 if not frozen_complete:
  for entry in skins:
   if is_instance_valid(entry.node):entry.node.set_instance_shader_parameter("stone_progress",clampf(age/DURATION,0.0,1.0))
  frozen_complete=age>=DURATION
 steam_clock+=get_process_delta_time()
 if steam_clock>=1.0/15.0 and steam_clock>=Lod.interval(self,Lod.LEGENDARY_GROUP,1.0/15.0):
  steam_clock=0;update_steam(age)
func _process(dt: float) -> void:
 tick(age+dt)
 if heat_time<0.:return
 heat_time+=dt
 var used:=minf(1.,heat_time/.5)
 grip_loop.volume_db=lerpf(-20.,-1.,used)+4.+linear_to_db(STEAM_GAIN)
 grip_loop.pitch_scale=lerpf(.75,1.7,used*used)
 if used>=1.:
  heat_time=-1.
  grip_loop.stop()
  release_voice.stream=HISSES[rng.randi_range(0,1)]
  release_voice.pitch_scale=rng.randf_range(.96,1.04)
  release_voice.play()

func prepare_grip():
 # Use the Forge hot hold's own particle factory and PeakAudio's spatial settings.
 grip_puff=PeakZones.new(null).burst_node(Vector2.ZERO,"steam",1.5)
 grip_puff.emitting=false
 grip_puff.scale_amount_min*=GRIP_STEAM_SIZE
 grip_puff.scale_amount_max*=GRIP_STEAM_SIZE
 # Keep the Solo Climb puff and its soft falloff at a hand-sized scale.
 var vapor:=grip_puff.material_override as StandardMaterial3D
 vapor.billboard_keep_scale=true
 var quad:=grip_puff.mesh as QuadMesh
 quad.size*=5.5
 grip_puff.emission_shape=CPUParticles3D.EMISSION_SHAPE_POINT
 grip_puff.explosiveness=.58
 grip_puff.lifetime_randomness=.24
 grip_puff.direction=Vector3.UP
 grip_puff.initial_velocity_min=.16
 grip_puff.initial_velocity_max=.49
 grip_puff.gravity*=GRIP_STEAM_SIZE
 add_child(grip_puff)
 if not loop_stream:loop_stream=PeakAudio._looped(LOOP_PATH)
 grip_loop=AudioStreamPlayer3D.new()
 grip_loop.stream=loop_stream
 grip_loop.bus="Effects"
 grip_loop.unit_size=6.
 grip_loop.max_distance=45.
 add_child(grip_loop)
 voice=AudioStreamPlayer3D.new()
 release_voice=AudioStreamPlayer3D.new()
 for player in [voice,release_voice]:
  player.bus="Effects"
  player.unit_size=9.
  player.max_distance=70.
  player.attenuation_model=AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
  add_child(player)
 voice.volume_db=6.+linear_to_db(STEAM_GAIN)
 release_voice.volume_db=3.+linear_to_db(STEAM_GAIN)

func create_steam() -> void:
 if skins.is_empty():return
 steam=MultiMeshInstance3D.new();steam.multimesh=MultiMesh.new()
 steam.multimesh.transform_format=MultiMesh.TRANSFORM_3D;steam.multimesh.use_custom_data=true
 steam.multimesh.mesh=steam_mesh;steam.multimesh.instance_count=8
 steam.material_override=STEAM;steam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(steam)
 for i in 8:
  var skin: MeshInstance3D=skins[(i*skins.size()/8+rng.randi_range(0,1))%skins.size()].node
  var box:=skin.mesh.get_aabb()
  var p:=box.get_center();p.y=rng.randf_range(box.position.y,box.end.y);p.z=box.end.z
  steam.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,to_local(skin.to_global(p))))
  steam.multimesh.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),1))
func update_steam(t: float) -> void:
 var start:=Time.get_ticks_usec()
 if is_instance_valid(steam):steam.set_instance_shader_parameter("steam_age",t)
 steam_update_max_us=maxi(steam_update_max_us,Time.get_ticks_usec()-start)
# Aim out of the touched surface, including the sides of long rotated limbs.
func on_piece_grab(body:Node3D,point:Vector3)->bool:
 var actor:Climber=owner_ref.get_ref()
 var shape:Array=actor._shape_geo.get(body.get_meta("piece"),[])
 var local:=body.to_local(point)
 var offset:=Vector2(local.x,local.y)
 var outward:=offset
 if not shape.is_empty():
  match shape[0]:
   "capsule":outward-=Geometry2D.get_closest_point_to_segment(offset,shape[1],shape[2])
   "box":
    var half_size:Vector2=shape[1]
    outward-=offset.clamp(-half_size,half_size)
 if outward.is_zero_approx():outward=offset
 var direction:=body.global_basis*Vector3(outward.x,outward.y,0)
 direction.z=0
 return on_grab(point,direction)

func on_grab(point:Vector3,direction:=Vector3.UP)->bool:
 if not is_instance_valid(debris) or age<DURATION:return false
 var nearest:=point;var distance:=INF
 for entry in skins:
  if not is_instance_valid(entry.node):continue
  var box: AABB=entry.node.global_transform*entry.node.mesh.get_aabb()
  var candidate:=point.clamp(box.position,box.end)
  var d:=candidate.distance_squared_to(point)
  if d<distance:
   distance=d;nearest=candidate
   nearest.z=box.end.z+.012
 # As in Ruined, discard repeat latches while the debris is active.
 if not debris.burst(nearest):return false
 steam_hits+=1
 grip_puff.global_position=Vector3(point.x,point.y,maxf(.5,nearest.z))
 grip_puff.direction=Vector3.UP if direction.is_zero_approx() else direction.normalized()
 grip_puff.restart()
 for player in [voice,release_voice,grip_loop]:
  player.global_position=Vector3(nearest.x,nearest.y,0)
 heat_time=0.
 grip_loop.volume_db=-16.+linear_to_db(STEAM_GAIN)
 grip_loop.pitch_scale=.75
 grip_loop.play(rng.randf()*maxf(0.,loop_stream.get_length()-.1))
 voice.stream=SIZZLES[rng.randi_range(0,1)]
 voice.pitch_scale=rng.randf_range(.96,1.04)
 voice.play()
 return true
func _exit_tree() -> void:
 var actor: Node=owner_ref.get_ref() if owner_ref!=null else null
 if is_instance_valid(actor):
  var another:=false
  for child in actor.get_children():
   if child!=self and child.get_meta("lod_registered",false):another=true
  if not another:actor.remove_from_group(Lod.LEGENDARY_GROUP);Lod.counts.clear()
 if is_instance_valid(grab_watch):grab_watch.unwatch(self)
 for entry in skins:
  if is_instance_valid(entry.node) and entry.node.material_override==MATERIAL:entry.node.material_override=entry.original
static func prepare_unit(_index: int) -> bool:
 if not preparing:prepare()
 return prepared
static func preview(model: Node3D,_camera: Camera3D) -> Node:
 return attach_owner(model,true)
static func attach(actor: Climber,_camera: Camera3D=null,animate:=true) -> Node:
 if not is_instance_valid(actor) or actor.removed or actor.state!=Climber.State.FROZEN:return null
 return attach_owner(actor,animate)

func lock_animation_active() -> bool:
 return age<DURATION or not get_meta("ready",false)
