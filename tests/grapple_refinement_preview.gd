extends Node
var world: Node3D
func actor(at: Vector2) -> Climber:
 var c:=Climber.new();add_child(c);c.build(at,world,Wardrobe.CLIMBER);c.set_physics_process(false);c._free_joints()
 for body: RigidBody3D in c.bodies.values():body.freeze=true;body.collision_mask=0
 return c
func shot(name: String) -> void:
 await RenderingServer.frame_post_draw
 get_viewport().get_texture().get_image().save_png(OS.get_environment("TEMP")+"/topdog-refine-"+name+".png")
func _ready() -> void:
 DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED);DisplayServer.window_set_size(Vector2i(960,540));get_tree().root.content_scale_size=Vector2i(960,540)
 Game.grow_spawns=false;world=Node3D.new();add_child(world)
 var env:=WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color(.035,.05,.085);env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.environment.ambient_light_color=Color.WHITE;env.environment.ambient_light_energy=.8;world.add_child(env)
 var light:=DirectionalLight3D.new();world.add_child(light);light.rotation_degrees=Vector3(-25,-25,0)
 var camera:=Camera3D.new();world.add_child(camera);camera.position=Vector3(0,1.1,12);camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=2.6;camera.current=true
 var a:=actor(Vector2(-.45,.2));var b:=actor(Vector2(.45,.2));b.make_puppet()
 var shift: Vector3=a.bodies.hand_r.global_position-b.bodies.hand_l.global_position
 for body: RigidBody3D in b.bodies.values():body.position+=shift;Climber.sync_server(body)
 a.set_glyphs([{"text":"W"},{"text":"A"},{"text":"S"},{"text":"D"}])
 a.attach(1,b.bodies.hand_l)
 for body: RigidBody3D in b.bodies.values():body.position.x+=.18;Climber.sync_server(body)
 var burst=preload("res://game/reset_confetti.gd").new();world.add_child(burst)
 for i in 30:
  b.accept_grip_strain(PackedByteArray([230,0,0,0]),i+1);await get_tree().process_frame
 await shot("contact-red")
 a.reset_charge=.95
 for i in 10:
  b.accept_grip_strain(PackedByteArray([230,0,0,0]),40+i);await get_tree().process_frame
 await shot("reset-charge")
 var at:=a.centre_of_mass();a.remove();burst.pop(Vector3(at.x,at.y,0))
 for i in 12:await get_tree().process_frame
 await shot("reset-pop")
 print("REFINEMENT_VISUAL_DONE")
 get_tree().quit()
