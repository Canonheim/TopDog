extends Node3D
const BODY=preload("res://ui3d/spider_body_geometry.res")
const LOD=preload("res://ui3d/lock_effect_lod.gd")
const Drop=preload("res://ui3d/condor/dropping.gd")
signal drop_released(drop: Node)
const RELEASE=3.12
var dropping:Node3D
var departure:Vector3
var camera:Camera3D
static var parts:Array=[preload("res://ui3d/condor/part0.res"), preload("res://ui3d/condor/part1.res"), preload("res://ui3d/condor/part2.res"), preload("res://ui3d/condor/part3.res")]
static var vertices:Dictionary={}
static var surfaces:Dictionary={}
static func surface_for(mesh:Mesh)->TriangleMesh:
 var source:String=mesh.get_meta("lock_geometry_source",mesh.resource_path)
 var key:Variant=source if not source.is_empty() else mesh.get_instance_id()
 if not surfaces.has(key):
  var data:Dictionary=BODY.get_meta("surfaces").get(source,{})
  if data.is_empty():
   surfaces[key]=mesh.generate_triangle_mesh()
  else:
   var points:PackedVector3Array=data.vertices
   var ids:PackedInt32Array=data.indices
   var faces:=PackedVector3Array()
   faces.resize(ids.size())
   for i in ids.size():faces[i]=points[ids[i]]
   var tree:=TriangleMesh.new()
   tree.create_from_faces(faces if not faces.is_empty() else points)
   surfaces[key]=tree
   vertices[mesh]=points
 return surfaces[key]
var perch_key: String
var perch_up: float
static var ink:ShaderMaterial=preload("res://ui3d/condor/front.tres")
var feet:Node3D
var torso:Node3D
var head:Node3D
var wings:Array=[]
var start:Vector3
var perch:Vector3
var side:float
var age:=0.
var tempo:=1.
var clock:=0.
var rng:=RandomNumberGenerator.new()
static var template:Node
static func drain()->void:
 if is_instance_valid(template):template.free()
 template=null
static func prepare_unit(index:int)->bool:
 prepare()
 if not is_instance_valid(template):
  template=Wardrobe.CLIMBER.instantiate()
  return false
 if template:
  var piece:=template.find_child(Climber.Layout.PIECES[Climber.Layout.ORDER[index]].mesh,true,false) as MeshInstance3D
  if piece:surface_for(piece.mesh)
  if index==Climber.Layout.ORDER.size()-1:
   drain()
 return true
static func prepare():
 Drop.prepare()
static func preview(model:Node3D,cam:Camera3D)->Node:
 return spawn(model,cam)
static func attach(actor:Climber,cam:Camera3D,animate:=true)->Node:
 if not animate or not is_instance_valid(actor) or actor.removed or actor.state!=Climber.State.FROZEN:return null
 return spawn(actor,cam)
static func spawn(actor:Node,cam:Camera3D)->Node:
 var existing:=actor.get_node_or_null("Condor")
 if existing:return existing
 prepare()
 var fx:=new()
 if actor.has_meta("condor_seed"):fx.rng.seed=int(actor.get_meta("condor_seed"))
 else:fx.rng.randomize()
 actor.add_child(fx)
 fx.top_level=true
 fx.name="Condor"
 fx.camera=cam
 fx.set_meta("ready",true)
 fx.side=-1. if fx.rng.randf()<.5 else 1.
 fx.tempo=fx.rng.randf_range(.91,1.09)
 fx.choose_perch(actor)
 var rect:=cam.get_viewport().get_visible_rect().size
 var edge:=Vector2(-rect.x*.15 if fx.side>0 else rect.x*1.15,rect.y*.12)
 fx.start=cam.project_position(edge,-cam.to_local(fx.perch).z)
 fx.feet=fx.part(0,fx,Vector3.ZERO)
 fx.torso=fx.part(1,fx,Vector3(0,.05,0))
 fx.head=fx.part(2,fx.torso,Vector3(0,.54,.04))
 for sign_x in [-1.,1.]:
  var wing:=fx.part(3,fx.torso,Vector3(sign_x*.22,.37,-.05))
  fx.wings.append(wing)
 fx.scale=Vector3.ONE*.245
 fx.tick(0.)
 LOD.register(fx,LOD.LEGENDARY_GROUP,fx.perch,actor)
 return fx

func choose_perch(actor:Node):
 var boxes:Dictionary={}
 var skins:Dictionary={}
 for key in Climber.Layout.ORDER:
  var parent:Node=actor.bodies[key] if actor is Climber else actor
  var mesh:=parent.find_child(Climber.Layout.PIECES[key].mesh,true,false) as MeshInstance3D
  if not mesh:continue
  skins[key]=mesh
  boxes[key]=mesh.global_transform*mesh.get_aabb()
 # Roll body parts before sampling faces so dense meshes don't dominate.
 var order:=skins.keys()
 for i in range(order.size()-1,0,-1):
  var j:=rng.randi_range(0,i)
  var temp=order[i];order[i]=order[j];order[j]=temp
 for key in order:
  var mesh:MeshInstance3D=skins[key]
  var surface:=surface_for(mesh.mesh)
  var box:AABB=boxes[key]
  var xf:=mesh.global_transform
  var inverse:=xf.affine_inverse()
  var normals:=xf.basis.inverse().transposed()
  var offset:=rng.randf()
  for i in 12:
   var from:=box.get_center()
   from.y=box.end.y+.02
   from.x+=box.size.x*(fposmod(offset+i*.618034,1.)-.5)*.94
   from.z+=box.size.z*rng.randf_range(-.1,.24)
   var hit:=surface.intersect_ray(inverse*from,inverse.basis*Vector3.DOWN)
   if hit.is_empty():continue
   var normal:Vector3=(normals*hit.normal).normalized()
   if normal.y<.68:continue
   var point:Vector3=xf*hit.position
   var clear:=true
   var room:=AABB(point+Vector3(-.085,.108,-.078),Vector3(.17,.26,.156))
   var toes:=AABB(point+Vector3(-.025,.012,-.02),Vector3(.05,.096,.04))
   for other in boxes:
    if other==key:continue
    if room.intersects(boxes[other]) or toes.intersects(boxes[other]):
     # Rotated limb boxes include empty corners. Test in the limb's frame too.
     var limb:MeshInstance3D=skins[other]
     var inv:=limb.global_transform.affine_inverse()
     var local:=limb.get_aabb()
     if not (inv*room as AABB).intersects(local) and not (inv*toes as AABB).intersects(local):continue
     clear=false
     break
   if not clear:continue
   perch=point
   if absf(normal.x)>.12:side=-signf(normal.x)
   perch_key=key
   perch_up=normal.y
   return
 # A model without baked samples still has a supported top vertex.
 perch=Vector3(0,-INF,0)
 for key in order:
  var mesh:MeshInstance3D=skins[key]
  var xf:=mesh.global_transform
  if boxes[key].end.y<perch.y:continue
  if not vertices.has(mesh.mesh):
   var points:=PackedVector3Array()
   for surface in mesh.mesh.get_surface_count():points.append_array(mesh.mesh.surface_get_arrays(surface)[0])
   vertices[mesh.mesh]=points
  var posed:PackedVector3Array=xf*vertices[mesh.mesh]
  for point in posed:
   if point.y>perch.y:
    perch=point
    perch_key=key
    perch_up=1.
func part(kind:int,parent:Node3D,pivot:Vector3)->Node3D:
 var joint:=Node3D.new()
 parent.add_child(joint)
 joint.position=pivot
 var visual:=MeshInstance3D.new()
 visual.mesh=parts[kind]
 visual.material_override=ink
 visual.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 joint.add_child(visual)
 visual.position=[Vector3.ZERO,Vector3(0,-.05,0),Vector3(0,-.59,-.04),Vector3.ZERO][kind]
 return joint
func tick(t:float):
 age=t
 var u:=clampf(t/1.12,0.,1.)
 var fold:=smoothstep(.79,1.22,t)
 var leave:=clampf((t-RELEASE-.16)/.91,0.,1.)
 fold*=1.-smoothstep(0.,.24,leave)
 var phase:=fposmod(maxf(0.,t-1.38)*tempo,2.18)
 var jab:=0.
 for beat in [.24,.58,1.48]:
  jab=maxf(jab,1.-smoothstep(0.,.155,absf(phase-beat)))
 jab*=1.-smoothstep(2.99,RELEASE,t)
 var land:=sin(PI*clampf((t-1.11)/.22,0.,1.))
 global_position=start.lerp(perch,1.-pow(1.-u,1.65))+Vector3.UP*(sin(PI*u)*.066+.028*sin(t*23.)*(1.-u))
 if leave>0.:
  global_position=perch.lerp(departure,leave*leave)+Vector3.UP*.35*sin(PI*leave)
 rotation.y=side*(.48+.58*fold-.52*jab)
 var crouch:=.48*jab+.15*land+.20*(1.-fold)
 feet.scale.y=1.-crouch
 feet.position.y=.515*(1.-crouch)
 torso.position.y=feet.position.y+.05*(1.-crouch)
 torso.rotation.x=.55*(1.-fold)+.13*land+1.62*jab+.035*sin(t*5.)
 head.rotation.x=-.39*(1.-fold)+.33*jab+.08*sin(t*7.)
 head.rotation.y=.21*sin(t*4.)*(1.-jab)
 for i in 2:
  var s:=float(i*2-1)
  var wing:Node3D=wings[i]
  wing.basis=Basis(Vector3.UP,(PI if i==0 else 0.)+s*fold*1.30)*Basis(Vector3.BACK,lerpf(.76*sin(t*23.),-.43,fold))*Basis(Vector3.RIGHT,fold*1.22)
  wing.scale=Vector3(lerpf(1.,.53,fold),1.,1.)
 if t>=RELEASE and not dropping:
  var rect:=camera.get_viewport().get_visible_rect().size
  departure=camera.project_position(Vector2(rect.x*(1.25 if side>0 else -.25),rect.y*.08),-camera.to_local(perch).z)
  dropping=Drop.new()
  drop_released.emit(dropping)
  dropping.begin(get_parent(),torso.to_global(Vector3(0,.19,-.34)),ink)
 if leave>=1.:
  set_process(false)
  visible=false
  queue_free()
func _process(dt:float):
 clock+=dt
 if age>1.4 and age<3. and clock<LOD.interval(self,LOD.LEGENDARY_GROUP,.032):return
 tick(age+clock)
 clock=0.
func lock_animation_active()->bool:return age<4.19
func _exit_tree():
 var actor:=get_parent()
 if not is_instance_valid(actor):return
 for child in actor.get_children():
  if child!=self and child.get_meta("lod_registered",false):return
 actor.remove_from_group(LOD.LEGENDARY_GROUP)
 LOD.counts.clear()
