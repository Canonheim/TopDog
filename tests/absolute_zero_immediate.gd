extends Node3D
const Frost=preload("res://ui3d/absolute_zero/absolute_zero.gd")
func _ready() -> void:
 var env:=WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color("202b35");env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.environment.ambient_light_energy=.6;add_child(env)
 var camera:=Camera3D.new();camera.position=Vector3(0,1,4);add_child(camera)
 var sun:=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-30,-25,0);add_child(sun)
 for mode in [0,1,2]:
  var actor:=Climber.new();actor.climber_id=900+mode;add_child(actor);actor.build(Vector2.ZERO,self,Wardrobe.CLIMBER);actor.freeze()
  var before:=Time.get_ticks_usec()
  var fx=Frost.attach(actor,null,mode!=1)
  var sync_us:=Time.get_ticks_usec()-before
  assert(fx.visible and fx.is_processing())
  assert(not fx.get_meta("ready",false))
  assert(fx.skins.size()>0 and fx.icicles.is_empty())
  var originals: Array=[]
  for skin in fx.skins:
   originals.append(skin)
   assert(skin.node.material_override==Frost.frost_material)
   assert(float(skin.node.get_instance_shader_parameter("frost_progress"))>=.1)
  if mode==2:
   fx.cancel_preview()
   await get_tree().process_frame
   fx.queue_free()
   await get_tree().process_frame
   for skin in originals:assert(skin.node.material_override==skin.original)
  else:
   var initial_age: float=fx.age
   await get_tree().process_frame;await RenderingServer.frame_post_draw
   if mode==0:get_viewport().get_texture().get_image().save_png("user://absolute-zero-first-frame.png")
   var previous: float=fx.age
   while not fx.get_meta("ready",false):
    await get_tree().process_frame
    assert(fx.age>=previous);previous=fx.age
   assert(fx.age>initial_age)
   assert(fx.icicles.size()>=6 and fx.icicles.size()<=10)
   fx.tick(5.0)
   for ice in fx.icicles:assert(ice.scale.x>.001)
   print("FROST_IMMEDIATE mode=",mode," synchronous_us=",sync_us," count=",fx.icicles.size()," slice_us=",fx.setup_max_slice_us," readbacks=",fx.geometry_readbacks)
  actor.remove();await get_tree().process_frame
 print("FROST_IMMEDIATE_PASS")
 get_tree().quit()
