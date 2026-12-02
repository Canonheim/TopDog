extends Node2D
## Screen-space feedback only. Never alters camera, body pose, or grip forces.
var actor: Climber
var levels:=PackedFloat32Array([0,0,0,0])
var samples:=PackedByteArray([0,0,0,0])
func _process(dt: float) -> void:
 if not is_instance_valid(actor):queue_free();return
 samples=actor.displayed_grip_strain()
 for i in mini(4,samples.size()):
  var value:=maxf(0,(float(samples[i])-1)/254.0)
  levels[i]=lerpf(levels[i],value,1.0-exp(-dt*24.0)) if samples[i]>0 else 0.0
 queue_redraw()
func _draw() -> void:
 if not is_instance_valid(actor) or actor.removed or actor.growing() or not actor.strain_visible or actor.state==Climber.State.FROZEN:return
 var camera:=get_viewport().get_camera_3d()
 if camera==null:return
 for i in mini(samples.size(),actor.limbs.size()):
  if samples[i]==0:continue
  var end: RigidBody3D=actor.bodies.get(actor.limbs[i].def.end)
  if end==null or camera.is_position_behind(end.global_position):continue
  var local_glyph: bool=i<actor._glyphs.size() and is_instance_valid(actor._glyphs[i]) and actor._glyphs[i].visible
  var point: Vector3=actor._glyphs[i].global_position if local_glyph else end.global_position
  if not local_glyph and is_instance_valid(actor.presentation) and actor.presentation.wraps.has(actor.limbs[i].def.end):
   point+=end.global_basis*actor.presentation.wraps[actor.limbs[i].def.end].position
  var centre:=camera.unproject_position(point)
  var extent:=.14
  if local_glyph and actor._glyphs[i] is Sprite3D:
   var glyph: Sprite3D=actor._glyphs[i]
   extent=glyph.texture.get_width()*glyph.pixel_size*glyph.scale.x*.5+.012
  var radius:=maxf(7,camera.unproject_position(point+camera.global_basis.x*extent).distance_to(centre))
  var amount: float=levels[i]
  var tint:=Color(1,.85,.1).lerp(Color(1,.12,.03),amount)
  if local_glyph:
   draw_arc(centre,radius,0,TAU,64,Color(.08,.06,.02,.8),5,true)
   if amount>.002:draw_arc(centre,radius,-PI*.5,-PI*.5+TAU*amount,64,tint,3,true)
  else:
   # Every enemy hold is visibly red; strain strengthens the halo without shake.
   var red:=Color(1,.04,.025)
   for layer in range(8,0,-1):
    var glow:=red;glow.a=.035+amount*.065
    draw_circle(centre,radius*(.6+layer*(.15+amount*.07)),glow)
   draw_arc(centre,radius,0,TAU,64,Color(.2,0,0,.85),6,true)
   draw_arc(centre,radius,0,TAU,64,Color(1,.05,.03,.65+amount*.35),3+amount*2,true)
