extends Node3D
const Frost=preload("res://ui3d/absolute_zero/absolute_zero.gd")
class SmallOnly:
 extends "res://ui3d/absolute_zero/absolute_zero.gd"
 var rejected_large:=0
 func fitted_icicle(point: Vector3,length: float,faces: Array) -> ArrayMesh:
  if length>.10:
   rejected_large+=1
   return null
  return await super.fitted_icicle(point,length,faces)
class NoFit:
 extends "res://ui3d/absolute_zero/absolute_zero.gd"
 func fitted_icicle(_point: Vector3,_length: float,_faces: Array) -> ArrayMesh:
  return null
func _ready() -> void:
 for mode in [0,1,1,2]:
  var actor:=Climber.new();actor.climber_id=990;add_child(actor)
  actor.build(Vector2.ZERO,self,Wardrobe.CLIMBER);actor.freeze()
  var fx=Frost.new() if mode==0 else (SmallOnly.new() if mode==1 else NoFit.new())
  actor.add_child(fx);fx.set_process(false)
  await fx.setup(actor)
  assert(fx.get_meta("ready",false))
  assert(fx.icicles.size()<=10)
  var small:=0
  for ice in fx.icicles:
   if ice.get_meta("small_fallback",false):small+=1
  if mode==1:
   assert(fx.rejected_large>0)
   assert(fx.icicles.size()>=6)
   assert(small==fx.icicles.size())
  if mode==2:assert(fx.icicles.is_empty())
  print("FROST_SMALL_CHECK mode=",mode," count=",fx.icicles.size()," smaller=",small," max_slice_us=",fx.setup_max_slice_us," readbacks=",fx.geometry_readbacks)
  actor.remove()
  await get_tree().process_frame
 print("FROST_SMALL_FALLBACK_PASS")
 get_tree().quit()
