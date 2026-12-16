extends Node3D
const Forest=preload("res://ui3d/fungal/effect.gd")
const Forged=preload("res://ui3d/magma/effect.gd")
var fails:=0
func check(ok:bool,label:String):
 if not ok:
  push_error(label)
  fails+=1
func actor(x:float)->Climber:
 var c:=Climber.new()
 add_child(c)
 c.build(Vector2(x,0),self,Wardrobe.CLIMBER)
 if x>=-3:c.freeze()
 return c
func _ready():
 await get_tree().process_frame
 Forest.prepared=true
 Forged.prepared=true
 var rock:=actor(-3)
 var holder:=actor(-4)

 var fx=Forged.attach(rock)
 check(fx.has_node("StoneEncasingSound"),"Ruined sound")
 holder.attach(0,rock.bodies.chest)
 check(fx.debris.bursts==0 and fx.steam_hits==0,"no reaction during encasing")
 holder.release(0)
 fx.tick(Forged.DURATION)
 holder.attach(0,rock.bodies.chest)
 check(fx.debris.active and fx.voice.playing,"grab sizzle")
 check(fx.voice.stream in Forged.SIZZLES and fx.grip_loop.playing,"Forge sizzle and steam loop")
 check(fx.grip_puff.emitting and fx.grip_puff.gravity==PeakZones.BURSTS.steam[6]*.05 and fx.grip_puff.amount==24,"Forge steam burst")
 check(is_equal_approx(fx.grip_puff.scale_amount_max,.065),"steam size at 5% of original")
 var vapor:=fx.grip_puff.material_override as StandardMaterial3D
 check(vapor.billboard_keep_scale and vapor.albedo_texture==PeakZones._puff(),"Forged uses the Solo Climb puff at grip scale")
 check(fx.grip_puff.direction.x<0 and fx.grip_puff.explosiveness<.6,"Steam aims toward the grabbing hand on the left")
 var touch:Vector3=holder.bodies[holder.limbs[0].def.end].global_position
 var origin:Vector3=fx.grip_puff.global_position
 check(Vector2(origin.x,origin.y).is_equal_approx(Vector2(touch.x,touch.y)),"Steam starts at the grabbing limb")
 check(is_equal_approx(fx.get_node("StoneEncasingSound").volume_linear,.7),"stone volume")
 check(is_equal_approx(fx.voice.volume_linear,db_to_linear(6.)*.8),"steam volume")
 var hits:int=fx.steam_hits
 for key in Climber.Layout.ORDER.slice(4):
  if key==holder.limbs[0].def.end:continue
  holder.bodies[key].body_entered.emit(rock.bodies.chest)
 check(fx.steam_hits==hits,"no impact steam")
 holder.attach(1,rock.bodies.head)
 check(fx.debris.bursts==1 and fx.steam_hits==1,"coal and steam share cooldown")
 holder.release(1)
 fx._process(.51)
 check(not fx.grip_loop.playing and fx.release_voice.stream in Forged.HISSES and fx.release_voice.playing,"Forge release hiss")
 holder.release(0)
 fx.debris.step(1.2)
 fx.tick(3.)
 check(fx.steam_hits==1,"no queued steam or release trigger")
 holder.bodies.hand_l.body_entered.emit(rock.bodies.chest)
 check(fx.steam_hits==1,"contact ignored even when ready")
 var second:=actor(-6)

 second.attach(1,rock.bodies.head)
 check(fx.debris.bursts==2 and fx.steam_hits==2,"new latch after cooldown")
 fx.debris.step(1.2)
 second.release(1)
 var walker:=actor(-8)
 # Keep physics contacts live while suppressing the automatic foot latch.
 for c in [walker,holder,second]:
  for limb in c.limbs:limb.regrip=5.
 var contacts_before:int=fx.steam_hits
 var collisions: Array=[]
 walker.bodies.foot_l.body_entered.connect(func(other):
  if Climber.climber_of(other)==rock:collisions.append(other))
 var foot:RigidBody3D=walker.bodies.foot_l
 foot.global_position=rock.bodies.head.global_position+Vector3.UP*.18
 Climber.sync_server(foot)
 for frame in 6:
  await get_tree().physics_frame
  if fx.steam_hits>contacts_before:break
 check(not collisions.is_empty() and fx.steam_hits==contacts_before,"physical touch without a grab")
 check(fx.debris.bursts==2,"touch alone does not retrigger coal")
 for side in [Vector3.LEFT,Vector3.RIGHT,Vector3.DOWN,Vector3.UP,Vector3(1,1,0).normalized()]:
  var head:Node3D=rock.bodies.head
  check(fx.on_piece_grab(head,head.global_position+side*.22),"Directional grab accepted")
  check(fx.grip_puff.direction.is_equal_approx(side),"Steam follows contact %s"%side)
  fx.debris.step(1.2)
 walker.remove()
 var wall:=StaticBody3D.new()
 var col:=CollisionShape3D.new()
 col.shape=BoxShape3D.new()
 col.shape.size=Vector3(4,6,4)
 wall.add_child(col)
 add_child(wall)
 wall.position=Vector3(6,1,0)
 for i in 9:
  var body:=actor(6 if i==8 else 0)
  var forest=Forest.attach(body,null,false)
  while not forest.initialized:await get_tree().process_frame
  print("FOREST ",i," vines ",forest.vines.size()," max us ",forest.setup_slice_us)
  if i==8:check(forest.vines.is_empty(),"blocked terrain")
  else:check(not forest.vines.is_empty(),"open pose")
  if forest.vines.size()>0:
   forest.tick(.8)
   check(forest.coils[0].visible and not forest.vines[0].visible,"wrap first")
   forest.tick(1.8)
   var amount:float=forest.vines[0].get_instance_shader_parameter("vine_growth")
   check(amount>0 and amount<1,"tail still growing")
   forest.tick(2.8)
   check(not forest.is_processing() and forest.vines[-1].get_instance_shader_parameter("vine_growth")>.999,"fully grown and idle")
  for vine in forest.vines:check(vine.global_basis.y.normalized().dot(Vector3.UP)>.999 and vine.get_child_count()==0,"static vertical art")
  body.remove()
  await get_tree().process_frame
 print("FOREST FORGED fails=",fails)
 get_tree().quit(fails)
