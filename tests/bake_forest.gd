extends Node
# Flatten the solo climb vine art into one atlas mesh per variant. No rope
# bodies, grab points or joints from the authoring scene enter the effect.
func _ready():
 var maker:=PeakThings.new(null)
 for variant in 3:
  var st:=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  var plan:=PeakThings._vine_plan("forest%d"%variant,5,.34)
  for i in 5:
   var piece:=RigidBody3D.new()
   var main:=MeshInstance3D.new()
   piece.add_child(main)
   maker._vine_piece(main,piece,.34,i,plan)
   append_piece(piece,Transform3D(Basis.IDENTITY,Vector3.DOWN*(i+.5)*.34),st)
   piece.free()
  st.index()
  var mesh:=st.commit()
  print("VINE ",variant," ",mesh.get_aabb()," ",mesh.get_faces().size()/3)
  if ResourceSaver.save(mesh,"res://ui3d/fungal/assets/vine_%d.res"%variant)!=OK:
   get_tree().quit(1)
   return
 get_tree().quit()

func append_piece(node:Node3D,parent_xf:Transform3D,st:SurfaceTool):
 var xf:=parent_xf*node.transform
 if node is MeshInstance3D:
  var uv:Vector2=node.get_instance_shader_parameter("swatch_uv")
  assert(uv.x>=0.)
  var points:PackedVector3Array=xf*node.mesh.get_faces()
  for i in range(0,points.size(),3):
   var normal:Vector3=(points[i+2]-points[i]).cross(points[i+1]-points[i]).normalized()
   for j in 3:
    st.set_normal(normal)
    st.set_uv(uv)
    st.set_uv2(Vector2(clampf((.015-points[i+j].y)/1.73,0.,1.),0.))
    st.add_vertex(points[i+j])
 for child in node.get_children():append_piece(child,xf,st)
