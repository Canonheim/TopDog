extends Node
## Render-only contact closure and reset tremble. Never moves a physics body.
var actor: Climber
var wraps := {}
var elapsed := 0.0
var reset_seen := 0
# Only these wrappers need restoring on the next draw, including on release/freeze.
var _shifted: Array[Node3D] = []
var _shook := false
func _ready() -> void:
 for name in actor.bodies:
  var body: RigidBody3D=actor.bodies[name]
  var mesh:=body.find_child(str(Climber.Layout.PIECES[name].mesh),true,false) as Node3D
  if mesh==null:continue
  var wrapper:=Node3D.new();wrapper.name="GripPresentation";body.add_child(wrapper)
  mesh.reparent(wrapper,false)
  wraps[name]=wrapper
func draw(dt: float) -> void:
 if not is_instance_valid(actor) or actor.removed or actor.bodies.is_empty():return
 elapsed+=dt/maxf(.001,Engine.time_scale)
 if _shook:
  for wrapper: Node3D in wraps.values():wrapper.transform=Transform3D.IDENTITY
  _shook=false
 else:
  for wrapper in _shifted:wrapper.transform=Transform3D.IDENTITY
 _shifted.clear()
 for i in actor.limbs.size():
  var l: Dictionary=actor.limbs[i]
  var other: Object=l.grab_other if is_instance_valid(l.grab_other) else null  # (12-17: a freed thing here stopped the whole draw with an error)
  var end_offset: Vector3=l.end_offset
  var contact_offset: Vector3=l.contact_offset
  if actor.state==Climber.State.PUPPET and actor.visual_grips.has(i):
   var info: Dictionary=actor.visual_grips[i]
   other=info.body if is_instance_valid(info.body) else null
   end_offset=info.end;contact_offset=info.contact
  if not is_instance_valid(other):continue
  var rival:=Climber.climber_of(other)
  # Only a hold on a LIVE climber is closed up (Parker 12-02: "the feet when attaching to any part of the
  # tower were weirdly teleporting around and through the tower"). A hold on the frozen tower is a weld
  # made where the foot is, with no offsets of its own: this read the last live grip's (or none: the two
  # pieces' centres) and drew the foot up to 0.3 m into the tower.
  if rival==null or rival.state==Climber.State.FROZEN:continue
  var end: RigidBody3D=actor.bodies[l.def.end]
  var gap: Vector3=other.to_global(contact_offset)-end.to_global(end_offset)
  # Both ends of an end-to-end reciprocal hold meet at the same midpoint.
  var reciprocal:=false
  for grip in rival.limbs:
   if grip.grab_other==end and rival.bodies.get(grip.def.end)==other:reciprocal=true
  for reverse_i in rival.visual_grips:
   var reverse: Dictionary=rival.visual_grips[reverse_i]
   if is_instance_valid(reverse.body) and reverse.body==end and rival.bodies.get(rival.limbs[reverse_i].def.end)==other:reciprocal=true
  if reciprocal:gap*=.5
  gap=gap.limit_length(Feel.get_k("grapple_visual_reach")*actor.body_scale)
  if wraps.has(l.def.end):
   _shifted.append(wraps[l.def.end])
   wraps[l.def.end].position=end.global_basis.inverse()*gap
  if wraps.has(l.def.lo):
   var lower: RigidBody3D=actor.bodies[l.def.lo]
   var mid: Dictionary=Climber.Layout.JOINTS[l.def.mid]
   var rest: Vector2=actor.spawn_at+(mid.at+Climber.Layout.shift(l.def.mid))*actor.body_scale
   var a2: Vector2=actor._rest_local(l.def.lo,rest)
   var a:=Vector3(a2.x,a2.y,0)
   var b:=lower.to_local(end.global_position)
   var v:=b-a;var shift:=lower.global_basis.inverse()*gap
   if v.length_squared()>.0001:
    var n:=v/v.length_squared()
    var basis:=Basis(Vector3.RIGHT+shift*n.x,Vector3.UP+shift*n.y,Vector3.BACK+shift*n.z)
    _shifted.append(wraps[l.def.lo])
    wraps[l.def.lo].transform=Transform3D(basis,a-basis*a)
 var charge:=actor.reset_charge
 if actor.state==Climber.State.PUPPET and Time.get_ticks_msec()-reset_seen>400:charge=0
 if charge<=0:return
 _shook=true
 var offset:=shake_offset(charge,elapsed)
 for name in wraps:
  wraps[name].position+=actor.bodies[name].global_basis.inverse()*offset
static func shake_offset(charge: float,time: float) -> Vector3:
 var p:=clampf(charge,0,1)
 var amplitude:=.045*p*p
 return Vector3(sin(time*83),sin(time*107)*.55,0)*amplitude
