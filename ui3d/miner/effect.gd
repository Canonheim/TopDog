extends RefCounted
const NAMES=["yellow_hat","orange_hat","pickaxe","coal","gold_ore","lantern"]
const QUOTA=[0,0,1,1,2,2,2,2,3,3,3,3,3,3,4,4,4,4,5,5,5]
static var meshes: Array=[preload("res://ui3d/miner/assets/yellow_hat.res"), preload("res://ui3d/miner/assets/orange_hat.res"), preload("res://ui3d/miner/assets/pickaxe.res"), preload("res://ui3d/miner/assets/coal.res"), preload("res://ui3d/miner/assets/gold_ore.res"), preload("res://ui3d/miner/assets/lantern.res")]
static func prepare_unit(_index:int)->bool:
 CelPass.one()
 return true
static func burst(camera: Node3D) -> Node3D:
 var rng:=RandomNumberGenerator.new();rng.randomize()
 var root:=Node3D.new()
 root.name="MinerBurst"
 camera.add_child(root)
 var lean:=rng.randf_range(-.2,.2)
 var lift:=rng.randf_range(.94,1.06)
 var spread:=rng.randf_range(.94,1.06)
 root.set_meta("burst_profile",[lean,lift,spread,rng.randi()])
 for region in 3:
  var choices:=QUOTA.duplicate()
  for i in range(choices.size()-1,0,-1):
   var j:=rng.randi_range(0,i);var v=choices[i];choices[i]=choices[j];choices[j]=v
  for i in choices.size():
   var item:=preload("res://ui3d/pickles_effect.gd").PickleFlight.new()
   item.mesh=meshes[choices[i]]
   item.material_override=CelPass.one()
   item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   root.add_child(item)
   item.position=Vector3(rng.randf_range(-.25,.25),.4,-5)
   item.rotation=Vector3(rng.randf_range(-.8,.8),rng.randf_range(-.8,.8),rng.randf_range(-PI,PI))
   item.base_size=([.90,1.04,1.18][i%3] as float)*rng.randf_range(.96,1.04)
   item.scale=Vector3.ONE*item.base_size
   # Stratify the 21 pieces per region over the same launch range as Pickles.
   var lane:=region*4+(i+region)%4
   var layer:=i/4
   item.set_meta("coverage_lane",lane)
   item.set_meta("height_layer",layer)
   item.set_meta("coverage_region",region)
   item.set_meta("shape",choices[i])
   item.set_meta("size_class",i%3)
   item.velocity=Vector3(lerpf(-3.8,3.8,(lane+rng.randf_range(.1,.9))/12)*spread+lean,lerpf(.8,6.5,(layer+rng.randf_range(.1,.9))/6)*lift,rng.randf_range(-.18,.18))
   item.spin=Vector3(rng.randf_range(-5,5),rng.randf_range(-5,5),rng.randf_range(-6,6))
   item.delay=rng.randf_range(0,.24)
   item.hide()
 root.get_tree().create_timer(3.).timeout.connect(root.queue_free)
 return root
