extends Node3D
const Prep=preload("res://ui3d/lock_effect_preparation.gd")
const Loader=preload("res://game/match_effect_preloader.gd")
const OUT="C:/Users/growi/Documents/ChatGPT/Top Dog/effect-reviews/solo-variants/"
var errors: Array=[]
func check(ok: bool,label: String) -> void:
 if not ok:errors.append(label);push_error(label)
func wait_fx(fx: Node) -> void:
 var end:=Time.get_ticks_msec()+15000
 while is_instance_valid(fx) and not fx.get_meta("ready",false) and Time.get_ticks_msec()<end:await get_tree().process_frame
 check(is_instance_valid(fx) and fx.get_meta("ready",false),"Effect ready")
func _ready() -> void:
 check(Prep.validation_errors().is_empty(),str(Prep.validation_errors()))
 var job:=Loader.new();add_child(job);job.start([{"appearance":{"effect":"crystal_caverns"}},{"appearance":{"effect":"magma"}}],false)
 var report: Dictionary=await job.completed
 check(report.errors.is_empty(),"Preload errors");print("SOLO_PRELOAD ",JSON.stringify(report));job.queue_free()
 var main=load("res://game/main.tscn").instantiate();add_child(main)
 for node in main.find_children("*","Node",true,false):
  if node.get_script()==Prep:node.set_process(false)
 main.show_screen("customize")
 var previous=Wardrobe.profiles[Wardrobe.selected].effect
 var world:=Node3D.new();add_child(world)
 var game:=Game.new();game.world=world;game.dress=false;add_child(game);game.set_process(false);game.set_physics_process(false)
 game.attached_lock_effect.connect(func(id: String,c: Climber):main.lucha.play_attached_lock_effect(id,c))
 for item in [["crystal_caverns","Crystaline","CrystalGrowth"],["magma","Forged","Magma"]]:
  var id: String=item[0]
  Wardrobe.profiles[Wardrobe.selected].effect=id
  check(item[1] in main.screens.customize.menu.items[4].options,"Menu "+id)
  check(Wardrobe.clean({"effect":id}).effect==id,"Saved selection")
  check(Net._clean_players([{"name":"Test","slot":0,"appearance":{"effect":id}}])[0].appearance.effect==id,"Network selection")
  var seeds: Array=[]
  for replay in 2:
   main.screens.customize._rebuild_preview(0)
   main.screens.customize.menu.items[4].index=Wardrobe.EFFECTS.find(id);main.screens.customize.menu._relabel(4)
   main.lucha.play_lock_effect(id)
   var fx=main.screens.customize.preview.get_node_or_null(item[2]);check(fx!=null,"Preview "+id)
   if fx==null:continue
   await wait_fx(fx);fx.tick(3)
   seeds.append(fx.film_seed if id=="crystal_caverns" else fx.stone_seed)
   check(not fx.lock_animation_active(),"Persistent ambience does not block menus")
  check(seeds.size()==2 and seeds[0]!=seeds[1],"Randomized previews")
  await RenderingServer.frame_post_draw
  get_viewport().get_texture().get_image().save_png(OUT+"menu-"+id+".png")
  game.roster=[{"pid":0,"peer":1,"name":"Test","appearance":{"effect":id}}]
  var actor:=Climber.new();actor.climber_id=990;actor.player_id=0;game.add_child(actor);actor.build(Vector2.ZERO,world,Wardrobe.CLIMBER);actor.make_puppet();actor.set_physics_process(false)
  game.climbers[990]=actor;game.live[0]=990
  game._rpc_freeze(990,actor.pose(),"made","locked",actor.top_height(),game.line,true)
  var fx=actor.get_node_or_null(item[2]);check(fx!=null,"Actual match dispatch "+id)
  if fx!=null:
   await wait_fx(fx);check(Prep.attach(id,actor,main.cam)==fx,"Duplicate guard")
   fx.tick(3)
   if id=="magma":
    var tris:=0
    for batch in [fx.steam,fx.debris.rocks,fx.debris.dust]:tris+=batch.multimesh.mesh.get_faces().size()/3*batch.multimesh.instance_count
    print("MAGMA_MAX_TRIANGLES ",tris)
    check(tris<=Prep.PERSISTENT_EFFECTS.magma.triangles_per_climber,"Geometry budget")
    check(fx.on_grab(actor.bodies.chest.global_position),"Touch reaction")
    check(not fx.on_grab(actor.bodies.chest.global_position),"No overlapping reaction")
   var skin=fx.skins[0].node;var material=fx.skins[0].original
   fx.queue_free();await get_tree().process_frame;await get_tree().process_frame
   check(skin.material_override==material,"Material restored")
   check(not actor.is_in_group(&"legendary_locked_lod"),"LOD cleanup")
   var restored=Prep.attach(id,actor,main.cam,false);await wait_fx(restored)
   check(not restored.lock_animation_active(),"Restore already complete")
  game.climbers.clear();game.live.clear();actor.remove();await get_tree().process_frame
 Wardrobe.profiles[Wardrobe.selected].effect=previous
 print("SOLO_INSTALL_RESULT ",JSON.stringify(errors))
 get_tree().quit(0 if errors.is_empty() else 1)
