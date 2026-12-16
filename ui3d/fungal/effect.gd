extends Node3D
const BODY=preload("res://ui3d/spider_body_geometry.res")
const SITES=preload("res://ui3d/crystal_growth/roots.res")
const FILM=preload("res://ui3d/fungal/film.tres")
const MODELS=[preload("res://ui3d/fungal/assets/mushroom_0.res"),preload("res://ui3d/fungal/assets/mushroom_1.res"),preload("res://ui3d/fungal/assets/mushroom_2.res"),preload("res://ui3d/fungal/assets/mushroom_3.res")]
const VINES=[preload("res://ui3d/fungal/assets/vine_0.res"),preload("res://ui3d/fungal/assets/vine_1.res"),preload("res://ui3d/fungal/assets/vine_2.res")]
var vines:Array[MeshInstance3D]=[]
const MESH=MODELS[0]
const MATERIAL=preload("res://ui3d/fungal/mushroom.tres")
const Lod=preload("res://ui3d/lock_effect_lod.gd")
const DURATION=2.8
const SurfaceCache=preload("res://ui3d/condor/effect.gd")
const Growth=preload("res://ui3d/vines/vines.gd")
var coils:Array[MeshInstance3D]=[]
var rng:=RandomNumberGenerator.new()
var batches: Array=[]
var skins: Array=[]
var film_seed:=0.0
var roots: Array=[]
var collision_skins: Array=[]
var cap_boxes: Array=[]
var variant_offset:=0
var rejected_caps:=0
var reduced_caps:=0
var owner_ref: WeakRef
var age:=0.0
var initialized:=false
var shard_count:=0
var setup_us:=0
var setup_slice_us:=0
var setup_latency_ms:=0.0
static var work_frame: int=-1
static var work_us: int=0
static var shared_peak_us: int=0
static var prepared:=false
static var preparing:=false
static func prepare() -> void:
 if preparing:
  while not prepared:await (Engine.get_main_loop() as SceneTree).process_frame
  return
 preparing=true
 var tree:=Engine.get_main_loop() as SceneTree
 await tree.process_frame
 var view:=SubViewport.new();view.size=Vector2i(64,64);view.own_world_3d=true;view.msaa_3d=tree.root.msaa_3d;tree.root.add_child(view)
 var node:=MultiMeshInstance3D.new();node.multimesh=MultiMesh.new();node.multimesh.transform_format=MultiMesh.TRANSFORM_3D;node.multimesh.use_custom_data=true;node.multimesh.mesh=MESH;node.multimesh.instance_count=1;node.multimesh.set_instance_transform(0,Transform3D(Basis.IDENTITY.scaled(Vector3(.25,1,.25)),Vector3.ZERO));node.multimesh.set_instance_custom_data(0,Color(0,.3,.5,1));node.material_override=MATERIAL;node.set_instance_shader_parameter("age",2.0);view.add_child(node)
 var model:=Wardrobe.CLIMBER.instantiate();view.add_child(model)
 for skin in model.find_children("*","MeshInstance3D",true,false):skin.material_override=FILM;skin.set_instance_shader_parameter("stone_progress",1.0)
 var camera:=Camera3D.new();camera.position=Vector3(0,.5,3);view.add_child(camera)
 var light:=DirectionalLight3D.new();light.rotation_degrees=Vector3(-30,-25,0);view.add_child(light)
 for key in Climber.Layout.ORDER.slice(4):
  var limb:=model.find_child(Climber.Layout.PIECES[key].mesh,true,false) as MeshInstance3D
  if limb:SurfaceCache.surface_for(limb.mesh)
  await tree.process_frame
 var warm:=new();model.add_child(warm);await warm.begin(model,false,true)
 for model_mesh in MODELS:
  node.multimesh.mesh=model_mesh
  for i in 2:
   if DisplayServer.get_name()=="headless":await tree.process_frame
   else:await RenderingServer.frame_post_draw
 view.queue_free();prepared=true
static func prepare_unit(_index: int) -> bool:
 if not preparing:prepare()
 return prepared
static func preview(model: Node3D,_camera: Camera3D) -> Node:
 return attach_owner(model,true)
static func attach(actor: Climber,_camera: Camera3D,animate:=true) -> Node:
 if not is_instance_valid(actor) or actor.removed or actor.state!=Climber.State.FROZEN:return null
 return attach_owner(actor,animate)
static func attach_owner(owner_node: Node,animate:bool) -> Node:
 var existing:=owner_node.get_node_or_null("FungalGrowth")
 if existing!=null:return existing
 var fx:=new();fx.name="FungalGrowth";owner_node.add_child(fx);fx.set_process(false);fx.begin(owner_node,animate);return fx
func begin(owner_node: Node,animate: bool,warmup:=false) -> void:
 var start:=Time.get_ticks_usec()
 if not prepared and not warmup and not preparing:prepare()
 if not is_instance_valid(self) or not is_instance_valid(owner_node):return
 rng.randomize();film_seed=rng.randf()*100.;owner_ref=weakref(owner_node)
 set_meta("persistent_lock_effect",true)
 if owner_node is Climber:Lod.register(self,Lod.LEGENDARY_GROUP,owner_node.bodies.chest.global_position,owner_node)
 setup_us=Time.get_ticks_usec()-start
 variant_offset=rng.randi_range(0,MODELS.size()-1)
 # Capture body and accessory boxes before any mushrooms are attached.
 for key in Climber.Layout.ORDER:
  var part: Node=owner_node.bodies.get(key) if owner_node is Climber else owner_node
  if part==null:continue
  if not owner_node is Climber and not collision_skins.is_empty():break
  for body_mesh in part.find_children("*","MeshInstance3D",true,false):
   if body_mesh.mesh!=null and not collision_skins.any(func(row):return row.node==body_mesh):
    var box: AABB=body_mesh.mesh.get_aabb().grow(.003)
    collision_skins.append({"node":body_mesh,"inverse":body_mesh.global_transform.affine_inverse(),"box":box})
 var setup_start:=Time.get_ticks_usec()
 for key in Climber.Layout.ORDER:
  if work_frame!=Engine.get_process_frames():work_frame=Engine.get_process_frames();work_us=0
  while work_us>=1000:
   await get_tree().process_frame
   if work_frame!=Engine.get_process_frames():work_frame=Engine.get_process_frames();work_us=0
  var slice:=Time.get_ticks_usec()
  var body: Node=owner_node.bodies.get(key) if owner_node is Climber else owner_node
  if body!=null:
   var skin:=body.find_child(Climber.Layout.PIECES[key].mesh,true,false) as MeshInstance3D
   if skin!=null:populate(skin,key)
  var elapsed:=Time.get_ticks_usec()-slice
  setup_slice_us=maxi(setup_slice_us,elapsed);work_us+=elapsed;shared_peak_us=maxi(shared_peak_us,work_us)
 if owner_node is Climber:
  await get_tree().physics_frame
  if not is_instance_valid(owner_node) or owner_node.removed:return
 await hang_vines(owner_node)
 if not is_instance_valid(owner_node) or not is_inside_tree():return
 if not warmup:
  var source: Vector3=owner_node.bodies.chest.global_position if owner_node is Climber else owner_node.find_child("Chest",true,false).global_transform*owner_node.find_child("Chest",true,false).get_aabb().get_center()
  var second: Vector3=owner_node.bodies.pelvis.global_position if owner_node is Climber else source-Vector3.UP*.45
  var third: Vector3=owner_node.bodies.head.global_position if owner_node is Climber else source+Vector3.UP*.35
  if not roots.is_empty():
   third=source
   source=roots[rng.randi_range(0,roots.size()-1)].surface

  for entry in skins:
   entry.node.set_instance_shader_parameter("colony_a",source)
   entry.node.set_instance_shader_parameter("colony_b",second)
   entry.node.set_instance_shader_parameter("colony_c",third)
 initialized=true;set_meta("ready",true);setup_latency_ms=(Time.get_ticks_usec()-setup_start)/1000.
 tick(0.0 if animate else DURATION);set_process(true)

func populate(skin: MeshInstance3D,key: String) -> void:
 var source: String=skin.mesh.get_meta("lock_geometry_source",skin.mesh.resource_path)
 var baked: Dictionary=BODY.get_meta("surfaces")
 if not baked.has(source):return
 var candidates: Array=SITES.get_meta("sites").get(source,[])
 if candidates.is_empty():return
 var model_index: int=(Climber.Layout.ORDER.find(key)+variant_offset)%MODELS.size()
 var selected_mesh: Mesh=MODELS[model_index]
 var count:=rng.randi_range(5,7) if key in ["chest","navel"] else rng.randi_range(2,4)
 var positions: Array=[];var transforms: Array=[];var custom: Array=[]
 skins.append({"node":skin,"original":skin.material_override})
 skin.set_instance_shader_parameter("stone_progress",0.0);skin.set_instance_shader_parameter("stone_seed",film_seed)
 skin.material_override=FILM
 for attempt in (76 if key in ["chest","navel"] else 60):
  if transforms.size()>=count:break
  var site: Dictionary=candidates[rng.randi_range(0,candidates.size()-1)]
  var normal: Vector3=site.normal
  var world_normal: Vector3=(skin.global_basis.inverse().transposed()*normal).normalized()
  if world_normal.z<-.2:continue
  if key.contains("foot") and world_normal.y<-.15:continue
  if key=="head" and world_normal.z>.73:continue
  var point: Vector3=site.origin
  if positions.any(func(p):return p.distance_to(point)<.032):continue
  var helper:=Vector3.FORWARD if absf(normal.z)<.9 else Vector3.RIGHT
  var right:=normal.cross(helper).normalized()
  var tangent:=right.cross(normal).normalized()
  var jitter: Vector3=(right*rng.randf_range(-.1,.1)+tangent*rng.randf_range(-.1,.1))*float(site.clearance)
  point+=jitter
  var safe_radius: float=site.clearance-jitter.length()
  var sky: Vector3=(skin.global_basis.inverse()*Vector3.UP).normalized()
  var axis: Vector3=(normal+sky*rng.randf_range(.16,.42)+right*rng.randf_range(-.15,.15)+tangent*rng.randf_range(-.15,.15)).normalized()
  right=axis.cross(helper).normalized()
  var basis:=Basis(right,axis,right.cross(axis)).orthonormalized()*Basis(Vector3.UP,rng.randf()*TAU)
  var world_scale: float=(skin.global_basis*axis).length()
  var length:=rng.randf_range(.17,.26) if transforms.is_empty() else rng.randf_range(.14,.23)
  if key.contains("foot") or key=="head":length*=.7
  var desired_radius: float=0.0
  # The complete base disc stays inside a verified interior sphere, including jitter.
  var max_scale: float=maxf(skin.global_basis.get_scale().abs().x,maxf(skin.global_basis.get_scale().abs().y,skin.global_basis.get_scale().abs().z))
  desired_radius=length*rng.randf_range(.08,.14)/maxf(.001,max_scale)
  var radius:=minf(desired_radius,safe_radius*rng.randf_range(.68,.90))
  # Reduce the entire shard proportionally if the origin cannot contain its base.
  length*=minf(1.0,radius/maxf(.00001,desired_radius))
  if length<.035:continue
  var fitted:=false
  var transform:=Transform3D.IDENTITY
  for shrink in [1.0,.78,.58,.42]:
   # Narrow crowded caps without pulling them back into the body.
   var test_length: float=length/world_scale+site.depth
   transform=Transform3D(basis.scaled_local(Vector3(radius*shrink/.20,test_length,radius*shrink/.20)),point)
   if caps_clear(skin,transform,selected_mesh):
    if shrink<1.0:reduced_caps+=1
    radius*=shrink;fitted=true;break
  if not fitted:rejected_caps+=1;continue
  transforms.append(transform)
  cap_boxes.append(skin.global_transform*transform*(selected_mesh.get_meta("cap_bounds") as AABB))
  custom.append(Color(rng.randf_range(.10,.95),rng.randf_range(.30,.60),rng.randf(),1))
  positions.append(point)
  roots.append({"point":skin.to_global(point),"normal":world_normal,"length":length,"radius":radius,"safe_radius":safe_radius,"jitter":jitter.length(),"clearance":site.clearance,"surface":skin.to_global(site.surface),"crystal_transform":skin.global_transform*transforms[-1],"model":model_index})
 if transforms.is_empty():return
 var node:=MultiMeshInstance3D.new();node.multimesh=MultiMesh.new();node.multimesh.transform_format=MultiMesh.TRANSFORM_3D;node.multimesh.use_custom_data=true;node.multimesh.mesh=selected_mesh
 node.multimesh.instance_count=transforms.size();node.multimesh.visible_instance_count=0
 node.material_override=MATERIAL;node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for i in transforms.size():node.multimesh.set_instance_transform(i,transforms[i]);node.multimesh.set_instance_custom_data(i,custom[i])
 skin.add_child(node)
 batches.append(node);shard_count+=transforms.size()
# The locked pose stays fixed. Test the entire mesh, including leaves and
# curls, once at placement. Only render nodes survive the query.
func hang_vines(actor:Node):
 Growth.warm_material()
 var limbs:=Climber.Layout.ORDER.slice(4)
 var wanted:=rng.randi_range(3,5)
 var query:=PhysicsShapeQueryParameters3D.new()
 var volume:=BoxShape3D.new()
 query.shape=volume
 query.collision_mask=Climber.SOLID_MASK|Climber.LAYER_PROP
 # The actual body meshes are tested below. Ignore their oversized physics proxies.
 if actor is Climber:
  var own:Array[RID]=[]
  for body in actor.bodies.values():own.append(body.get_rid())
  query.exclude=own
 var occupied:Array[AABB]=[]
 var sites:Dictionary=SITES.get_meta("sites")
 var slice_start:=Time.get_ticks_usec()
 while not limbs.is_empty() and vines.size()<wanted:
  if Time.get_ticks_usec()-slice_start>=650:
   setup_slice_us=maxi(setup_slice_us,Time.get_ticks_usec()-slice_start)
   await get_tree().physics_frame
   if not is_instance_valid(actor) or (actor is Climber and actor.removed):return
   slice_start=Time.get_ticks_usec()
  var space:=get_world_3d().direct_space_state
  var key:String=limbs.pop_at(rng.randi_range(0,limbs.size()-1))
  var part:Node=actor.bodies[key] if actor is Climber else actor
  var skin:=part.find_child(Climber.Layout.PIECES[key].mesh,true,false) as MeshInstance3D
  if not skin:continue
  var candidates:Array=sites.get(skin.mesh.get_meta("lock_geometry_source",skin.mesh.resource_path),[])
  if candidates.is_empty():continue
  var normals:=skin.global_basis.inverse().transposed()
  var mesh:Mesh=VINES[rng.randi_range(0,VINES.size()-1)]
  for attempt in 36:
   var site:Dictionary=candidates[rng.randi_range(0,candidates.size()-1)]
   var n:Vector3=(normals*site.normal).normalized()
   if n.y>-.12 or n.z<.05:continue
   var anchor:Vector3=skin.to_global(site.surface)-n*.003
   var size:=rng.randf_range(.095,.185) if attempt<18 else rng.randf_range(.07,.11)
   var basis_v:=Basis(Vector3.UP,rng.randf_range(-.5,.5))*Basis.from_scale(Vector3.ONE*size)
   var bounds:AABB=(Transform3D(basis_v,anchor)*mesh.get_aabb()).grow(.004)
   if not actor is Climber and bounds.position.y<actor.global_position.y:continue
   if occupied.any(func(box):return box.intersects(bounds)):continue
   if cap_boxes.any(func(box):return box.intersects(bounds)):continue
   if collision_skins.any(func(row):return row.node!=skin and (row.inverse*bounds).intersects(row.box)):continue
   if actor is Climber:
    volume.size=bounds.size
    query.transform=Transform3D(Basis.IDENTITY,bounds.get_center())
    if not space.intersect_shape(query,1).is_empty():continue
   var path:=coil_path(skin,site.surface,anchor)
   if path.is_empty():continue
   var envelope:=AABB(path[0],Vector3.ZERO)
   for point in path:envelope=envelope.expand(point)
   envelope=envelope.grow(.013)
   if actor is Climber:
    volume.size=envelope.size
    query.transform=Transform3D(Basis.IDENTITY,envelope.get_center())
    if not space.intersect_shape(query,1).is_empty():continue
   var coil:=MeshInstance3D.new()
   coil.mesh=coil_mesh(path,anchor,clampf(size*.069,.008,.012))
   coil.material_override=Growth.material
   coil.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   coil.visible=false
   add_child(coil)
   coil.global_transform=Transform3D(Basis.IDENTITY,anchor)
   coils.append(coil)
   var vine:=MeshInstance3D.new()
   vine.mesh=mesh
   vine.material_override=Growth.material
   vine.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   vine.visible=false
   add_child(vine)
   vine.global_transform=Transform3D(basis_v,anchor)
   vines.append(vine)
   occupied.append(bounds)
   break
 setup_slice_us=maxi(setup_slice_us,Time.get_ticks_usec()-slice_start)

# Trace the spiral backwards from the exact point where the tail hangs.
func coil_path(skin:MeshInstance3D,tip:Vector3,anchor:Vector3)->PackedVector3Array:
 var box:=skin.mesh.get_aabb()
 var axis:=Vector3.ZERO
 axis[box.size.max_axis_index()]=1.
 var center:=box.get_center()
 var along:=(tip-center).dot(axis)
 var radial:=tip-center-axis*along
 var path:=PackedVector3Array()
 if radial.length()<.01:return path
 var surface:=SurfaceCache.surface_for(skin.mesh)
 var turn:=rng.randf_range(1.02,1.24)*TAU*(1. if rng.randf()<.5 else -1.)
 var pitch:=box.size.dot(axis)*.27*(1. if along<0 else -1.)
 for i in 29:
  var t:=1.-i/28.
  var out:=radial.normalized().rotated(axis,turn*t)
  var start:=center+axis*(along+pitch*t)+out*box.size.length()
  var hit:=surface.intersect_ray(start,-out)
  if hit.is_empty():return PackedVector3Array()
  var normal:Vector3=(skin.global_basis.inverse().transposed()*hit.normal).normalized()
  var point:Vector3=skin.to_global(hit.position)+normal*.006
  if i==28:point=anchor
  if i>0 and point.distance_to(path[-1])>.085:return PackedVector3Array()
  path.append(point)
 return path

func coil_mesh(path:PackedVector3Array,anchor:Vector3,radius:float)->ArrayMesh:
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var stem:Vector2=AtlasPalette.swatch(PeakThings.VINE_STEM).uv
 var twist:Vector2=AtlasPalette.swatch(PeakThings.VINE_TWIST).uv
 var across:=Vector3.UP
 for i in path.size():
  var tangent:Vector3=(path[mini(i+1,path.size()-1)]-path[maxi(i-1,0)]).normalized()
  if absf(across.dot(tangent))>.98:across=Vector3.RIGHT if absf(tangent.x)<.9 else Vector3.BACK
  across=(across-tangent*across.dot(tangent)).normalized()
  var t:=float(i)/(path.size()-1)
  for j in 6:
   var normal:=across.rotated(tangent,TAU*j/6.+t*TAU)
   st.set_normal(normal)
   st.set_uv(stem if j<3 else twist)
   st.set_uv2(Vector2(t,0))
   st.add_vertex(path[i]-anchor+normal*radius*lerpf(.55,1.,smoothstep(0.,.22,t)))
   if i==0:continue
   var a:=(i-1)*6+j
   var b:=(i-1)*6+(j+1)%6
   for k in [a,a+6,b,b,a+6,b+6]:st.add_index(k)
 return st.commit()

func tick(t: float) -> void:
 age=t
 for i in vines.size():
  var local:=age-.32-.12*i
  coils[i].visible=local>0.
  coils[i].set_instance_shader_parameter("vine_growth",smoothstep(0.,.94,local))
  vines[i].visible=local>.94
  vines[i].set_instance_shader_parameter("vine_growth",smoothstep(.94,2.,local))
 for entry in skins:
  if is_instance_valid(entry.node):entry.node.set_instance_shader_parameter("stone_progress",clampf(age/1.60,0.,1.))
 for node in batches:
  node.multimesh.visible_instance_count=node.multimesh.instance_count
  node.set_instance_shader_parameter("age",age)
 if age>=DURATION:set_process(false)
func _process(dt: float) -> void:tick(age+dt)
func _exit_tree() -> void:
 for entry in skins:
  if is_instance_valid(entry.node) and entry.node.material_override==FILM:entry.node.material_override=entry.original
 var actor: Node=owner_ref.get_ref() if owner_ref!=null else null
 if is_instance_valid(actor):
  var another:=false
  for child in actor.get_children():
   if child!=self and child.get_meta("lod_registered",false):another=true
  if not another:actor.remove_from_group(Lod.LEGENDARY_GROUP);Lod.counts.clear()
 for node in batches:
  if is_instance_valid(node):node.queue_free()

func lock_animation_active() -> bool:
 return age < DURATION

func caps_clear(skin: MeshInstance3D, transform: Transform3D, mesh: Mesh) -> bool:
 var cap: AABB=mesh.get_meta("cap_bounds")
 var world:=skin.global_transform*transform
 var grown: AABB=world*cap
 for existing in cap_boxes:
  if grown.intersects(existing):return false
 for obstacle in collision_skins:
  var relative: Transform3D=obstacle.inverse*world
  var cap_local: AABB=relative*cap
  # Union with the growth origin bounds the ENTIRE continuous scale-up path,
  # not just a few sampled frames. The original attachment skin is allowed
  # to contain the seed, but never the fully grown head.
  if obstacle.node!=skin:cap_local=cap_local.expand(relative.origin)
  if cap_local.intersects(obstacle.box):return false
 return true
