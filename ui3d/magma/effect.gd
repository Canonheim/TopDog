extends Node3D
const Layout=preload("res://climber/body_layout.gd")
const Lod=preload("res://ui3d/lock_effect_lod.gd")
const MATERIAL=preload("res://ui3d/magma/coal.tres")
const DURATION=2.2
const SIZZLES=[preload("res://audio/sfx/peak/sizzle_01.wav"),preload("res://audio/sfx/peak/sizzle_02.wav")]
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
 var view:=SubViewport.new();view.size=Vector2i(32,32);view.own_world_3d=true;view.msaa_3d=tree.root.msaa_3d;tree.root.add_child(view)
 var model:=Wardrobe.CLIMBER.instantiate();view.add_child(model)
 var fx:=new();model.add_child(fx);fx.setup(model,false)
 var camera:=Camera3D.new();camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=3;camera.position=Vector3(0,1,5);view.add_child(camera)
 var light:=DirectionalLight3D.new();view.add_child(light)
 var dust:=DEBRIS.new();view.add_child(dust);dust.burst(Vector3(0,1,0));
 fx.create_steam();fx.update_steam(3.0)
 dust.rocks.material_override=COAL
 var muted:=AudioStreamPlayer3D.new();muted.volume_db=-80;view.add_child(muted)
 for sound in SIZZLES:
  muted.stream=sound;muted.play()
  await RenderingServer.frame_post_draw
 muted.stop()
 for frame in 4:await RenderingServer.frame_post_draw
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
 voice=AudioStreamPlayer3D.new();voice.bus="Effects";voice.unit_size=6.0;voice.max_distance=30;add_child(voice)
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
 if steam_clock>=Lod.interval(self,Lod.LEGENDARY_GROUP,1.0/15.0):
  steam_clock=0;update_steam(age)
func _process(dt: float) -> void:tick(age+dt)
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
func on_grab(point: Vector3) -> bool:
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
 if not debris.burst(nearest):return false
 voice.global_position=nearest;voice.stream=SIZZLES[rng.randi_range(0,1)];voice.play()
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
