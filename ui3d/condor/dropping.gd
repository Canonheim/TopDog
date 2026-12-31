extends Node3D
signal settled(body: Node)
const MASK=Climber.SOLID_MASK|Climber.LAYER_PROP
var sweep:PhysicsRayQueryParameters3D
static var blob:SphereMesh
static var white:Vector2
var speed:=0.
var landed:=false
var mark:Node3D
var source:Node
var visual:MeshInstance3D
static func prepare():
 if blob:return
 blob=SphereMesh.new()
 blob.radius=1.
 blob.height=2.
 blob.radial_segments=10
 blob.rings=5
 white=AtlasPalette.swatch(Color("fffdf3")).uv
func lump(parent:Node3D,offset:Vector3,size:Vector3)->MeshInstance3D:
 var item:=MeshInstance3D.new()
 item.mesh=blob
 item.material_override=parent.get_meta("ink")
 item.set_instance_shader_parameter("swatch_uv",white)
 item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(item)
 item.position=offset
 item.scale=size
 return item
func begin(actor:Node,point:Vector3,ink:Material):
 source=actor
 if actor is Climber:
  # Body nodes are siblings of their owner. Ignore just this incarnation.
  var ignored:Array[RID]=[]
  for body:RigidBody3D in actor.bodies.values():
   ignored.append(body.get_rid())
  sweep=PhysicsRayQueryParameters3D.create(point,point+Vector3.DOWN,MASK,ignored)
  sweep.hit_from_inside=true
 actor.add_child(self)
 top_level=true
 global_position=point
 set_meta("ink",ink)
 visual=lump(self,Vector3.ZERO,Vector3(.018,.024,.018))
 lump(self,Vector3(0,.023,0),Vector3(.010,.015,.010))
func _physics_process(dt:float):
 if landed:return
 var a:=global_position
 var b:=a+Vector3.DOWN*(speed*dt+4.9*dt*dt)
 speed+=9.8*dt
 visual.scale.y=minf(.043,.024+speed*.004)
 # Query the gameplay plane. The bird and the white mark render in the foreground.
 a.z=0.
 b.z=0.
 if not source is Climber:
  var floor_y:float=source.global_position.y
  if b.y<=floor_y:settle({"collider":source,"position":Vector3(a.x,floor_y,global_position.z),"normal":Vector3.UP})
  else:global_position.y=b.y
  return
 sweep.from=a
 sweep.to=b
 var hit:=get_world_3d().direct_space_state.intersect_ray(sweep)
 if hit.is_empty():
  global_position.y=b.y
  if b.y < -1000.:queue_free()
  return
 settle(hit)
func settle(hit:Dictionary):
 landed=true
 set_physics_process(false)
 visible=false
 var target:Node3D=hit.collider
 settled.emit(target)
 mark=Node3D.new()
 mark.name="CondorSplat"
 mark.add_to_group("condor_splat")  # (game.gd end_match wipes the ring)
 mark.set_meta("ink",get_meta("ink"))
 target.add_child(mark)
 mark.global_position=hit.position
 var normal:Vector3=hit.normal
 if normal.length_squared()<.1:normal=Vector3.UP
 var tangent:=normal.cross(Vector3.BACK).normalized()
 if tangent.is_zero_approx():tangent=Vector3.RIGHT
 mark.global_basis=Basis(tangent,normal,tangent.cross(normal))
 _spread(target)

# Sample the support once, in the impact's tangent plane. Pull the rim inward
# at edges so it cannot bridge to a different body or hang in empty space.
func _spread(target:Node3D):
 const SIDES=16
 var space:=get_world_3d().direct_space_state
 var up:=mark.global_basis.y
 var points:=PackedVector3Array([Vector3.UP*.017])
 var indices:=PackedInt32Array()
 for i in SIDES:
  var angle:=TAU*i/SIDES
  var reach:=1.+.13*sin(3.*angle+.8)+.08*cos(5.*angle)
  var radius:=Vector3(.059*cos(angle),0,.034*sin(angle))*reach
  var last:=Vector3.ZERO
  var clipped:=false
  for step in [0.52,1.0]:
   var point:Vector3=radius*step
   if sweep and not clipped:
    var center:=mark.to_global(point)
    sweep.from=center+up*.035
    sweep.to=center-up*.048
    sweep.hit_from_inside=false
    var sample:=space.intersect_ray(sweep)
    if sample.get("collider")==target and up.dot(sample.normal)>.18:
     point=mark.to_local(sample.position)
    else:
     clipped=true
   if clipped:point=last
   last=point
   points.append(point+Vector3.UP*(.0105 if step<1. else .001))
  var inner:=1+2*i
  var adjacent:=1+2*((i+1)%SIDES)
  indices.append_array(PackedInt32Array([0,inner,adjacent,inner,inner+1,adjacent,adjacent,inner+1,adjacent+1]))
 var surface:=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for point in points:surface.add_vertex(point)
 for index in indices:surface.add_index(index)
 surface.generate_normals()
 var patch:=MeshInstance3D.new()
 patch.mesh=surface.commit()
 patch.material_override=get_meta("ink")
 patch.set_instance_shader_parameter("swatch_uv",white)
 patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 mark.add_child(patch)

func _exit_tree():
 # Only menu previews need explicit cleanup. Match splats belong to the hit surface.
 if sweep==null and is_instance_valid(mark):mark.queue_free()
