extends Node
## Match-scoped barrier job: only equipped effects, immutable render warmup, no live bursts.
signal completed(report: Dictionary)
const Prep=preload("res://ui3d/lock_effect_preparation.gd")
const Pickup=preload("res://game/cosmetic_pinata.gd")
var report: Dictionary={"effects":[],"errors":[],"max_unit_ms":0.0,"gpu_samples":0,"pinata_ms":0.0}
var view: SubViewport
var camera: Camera3D
var card: Control
var completed_units := 0
var total_units := 1
var overlay: CanvasLayer
var cancelled:=false
var started:=0
static var rendered: Dictionary={}
static var chair_rendered: Dictionary={}
static var pinata_rendered: Dictionary={}
static func selected(roster: Array) -> Array[String]:
 var ids: Array[String]=[]
 for row in roster:
  var id: String=Wardrobe.clean(row.get("appearance",{})).effect
  if not ids.has(id):ids.append(id)
 ids.sort()
 return ids
var worn: Array=[]
func start(roster: Array, show_ui:=true) -> void:
 started=Time.get_ticks_msec()
 if show_ui:
  overlay=CanvasLayer.new();overlay.layer=100;add_child(overlay)
  card=preload("res://ui/loading_screen.gd").new();card.peak_mode=bool(get_parent().get("peak_on"));overlay.add_child(card)
 worn=roster
 report.effects=selected(roster)
 total_units=report.effects.size()+6
 # An earlier failure (a load that failed once) gets a fresh try every match.
 Prep.retry_failed(report.effects)
 await get_tree().process_frame
 view=SubViewport.new();view.size=Vector2i(64,64);view.own_world_3d=true;view.msaa_3d=get_viewport().msaa_3d;add_child(view)
 view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 camera=Camera3D.new();camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=3;camera.position=Vector3(0,0,5);view.add_child(camera)
 var sun:=DirectionalLight3D.new();view.add_child(sun)
 var chair_key := str(view.msaa_3d)
 if not chair_rendered.has(chair_key):
  update_progress("Preparing chair…")
  var chair := preload("res://game/arena_chair.gd").new()
  chair.setup(true,Vector2i(9,12))
  view.add_child(chair)
  for stage in chair.MODELS.size():
   if stage > 0:chair._show_stage(stage)
   await frames(2)
   if cancelled:return
  chair.free()
  var pop := preload("res://game/bubble_pop.gd").new()
  view.add_child(pop)
  await frames(5)
  if cancelled:return
  chair_rendered[chair_key]=true
 completed_units+=1
 await prepare_collection()
 if cancelled:return
 if not report.errors.is_empty():finish();return
 for id in report.effects:
  if cancelled:return
  update_progress("Preparing player effects…")
  while not Prep.is_prepared(id):
   if cancelled:return
   if Time.get_ticks_msec()-started>90000 or Prep.failed_effects.has(id):
    report.errors.append("Could not prepare "+id);finish();return
   var tick:=Time.get_ticks_usec()
   Prep.prepare_step(id)
   report.max_unit_ms=maxf(report.max_unit_ms,(Time.get_ticks_usec()-tick)/1000.0)
   await get_tree().process_frame
  var render_key: String=str(id)+":"+str(view.msaa_3d)
  if not rendered.has(render_key):
   await warm_effect(id)
   if cancelled:return
   if not report.errors.is_empty():finish();return
   rendered[render_key]=true
  completed_units+=1
  update_progress("Preparing player effects…")
 var pinata_key:=str(view.msaa_3d)
 if not pinata_rendered.has(pinata_key):
  update_progress("Preparing piñatas…")
  # Five rarity styles plus collection pipelines. Silent, separate world, never a live pickup.
  for rarity in 5:
   var tick:=Time.get_ticks_usec()
   var pickup:=Pickup.new();pickup.contact_enabled=false;pickup.monitoring=false;pickup.rarity=rarity
   view.add_child(pickup)
   report.pinata_ms=maxf(report.pinata_ms,(Time.get_ticks_usec()-tick)/1000.0)
   # Explicitly draw normal sized particles and ribbons, not subpixel primitives.
   pickup.burst_root.show();pickup.burst_root.scale=Vector3.ONE
   for child in pickup.burst_root.get_children():
    if child is CPUParticles3D:child.emitting=true
    elif child is Pickup.Spark:
     child.ribbon.visible_instance_count=1
     child.ribbon.set_instance_transform(0,Transform3D(Basis.IDENTITY.scaled(Vector3(.1,.2,1)),Vector3.ZERO))
   await frames(5)
   if cancelled:return
   pickup.free()
   completed_units+=1
   update_progress("Preparing piñatas…")
   await get_tree().process_frame
  pinata_rendered[pinata_key]=true
 finish()
# All collection props share one atlas and vertex layout. Warm one example of
# that pipeline and one posed skin per MSAA level, even with a full roster.
func prepare_collection() -> void:
 var queue: Array[String]=[]
 var film_id: String=""
 var sample_id: String=""
 for id in report.effects:
  if not Prep.Collection.ENTRIES.has(id):continue
  if not Prep.is_prepared(id):queue.append(id)
  if Prep.Collection.is_body(id):film_id=id
  sample_id=id
 if sample_id=="":return
 update_progress("Preparing player effects…")
 while not queue.is_empty():
  if cancelled:return
  var frame:=Time.get_ticks_usec()
  for i in mini(queue.size(),Prep.MAX_IN_FLIGHT):
   var id: String=queue.pop_front()
   if Time.get_ticks_msec()-started>90000 or Prep.failed_effects.has(id):
    report.errors.append("Could not prepare "+id)
    return
   var tick:=Time.get_ticks_usec()
   if not Prep.prepare_step(id):queue.append(id)
   report.max_unit_ms=maxf(report.max_unit_ms,(Time.get_ticks_usec()-tick)/1000.0)
   if Time.get_ticks_usec()-frame>=1600:break
  await get_tree().process_frame
 if cancelled:return
 var key: String="lock_collection:"+str(view.msaa_3d)
 var need_skin: bool=film_id!="" and not Prep.Collection.primed.has(view.msaa_3d)
 if need_skin or not rendered.has(key):
  var sample:=Node3D.new()
  view.add_child(sample)
  camera.position=Vector3(0,1,5)
  camera.size=3.4
  if need_skin:Prep.Collection.sample_skin(sample,Prep.Collection.assets[film_id].template)
  if not rendered.has(key):Prep.Collection.sample_prop(sample,Prep.Collection.assets[sample_id].meshes[0])
  await frames(6)
  if cancelled:return
  sample.free()
  if need_skin:Prep.Collection.primed[view.msaa_3d]=true
  rendered[key]=true
  report.gpu_samples+=1
 for id in report.effects:
  if Prep.Collection.ENTRIES.has(id):rendered[str(id)+":"+str(view.msaa_3d)]=true

func frames(count: int) -> void:
 for i in count:
  if cancelled:return
  if DisplayServer.get_name()=="headless":await get_tree().process_frame
  else:
   # (a minimised window draws nothing: waiting for its frame, everybody waited for this machine)
   var drawn:=Engine.get_frames_drawn()
   for k in 10:
    await get_tree().process_frame
    if cancelled or Engine.get_frames_drawn()!=drawn:break
func gather(value: Variant, meshes: Array, scenes: Array) -> void:
 if value is Mesh:
  if not meshes.has(value):meshes.append(value)
 elif value is PackedScene:
  if not scenes.has(value):scenes.append(value)
 elif value is Dictionary:
  for item in value.values():gather(item,meshes,scenes)
 elif value is Array:
  for item in value:gather(item,meshes,scenes)
func warm_effect(id: String) -> void:
 var script: Script=Prep.effect_script(id)
 var meshes: Array=[];var scenes: Array=[];var materials: Array=[]
 var adapter: String=Prep.REGISTRY[id][1]
 if adapter.begins_with("scene:"):
  gather(script.scenes,meshes,scenes)
 elif id in ["ruby", "sapphire", "emerald", "quartz", "rose_quartz", "topaz", "amethyst", "crystal_caverns"]:
  # Shared crystal preparation draws skin, shards and sparkle pipelines.
  await frames(2);report.gpu_samples+=1
  return
 elif id=="condor":
  gather([script.parts,script.Drop.blob],meshes,scenes)
  materials=[script.ink]
 elif id in ["petrified","magma","fungal"]:
  # Petrified.prepare_unit renders body, grass, flower and both debris pools.
  await frames(2);report.gpu_samples+=1
  return
 elif id=="gold":
  gather(script.star_mesh,meshes,scenes);materials=[script.star_material]
 elif id=="absolute_zero":
  gather([script.ice_mesh,script.mist_mesh],meshes,scenes);materials=[script.frost_material,script.mist_material]
 elif id=="spiders":
  gather([script.thread_mesh,script.spider_meshes],meshes,scenes);materials=[script.web_material,script.spider_material]
 elif id=="vines":
  gather([script.cache,script.connector],meshes,scenes);materials=[script.material]
 else:
  gather(script.meshes,meshes,scenes)
  if id=="roses":gather(script.rose_meshes,meshes,scenes)
  if id=="lightning":
   for row in worn:  # (each head it will strike, read now and not at the lock)
    var head:=int(Wardrobe.clean(row.get("appearance",{})).head)
    if head>0:script.vertices(Wardrobe._head_mesh(head))
   gather([script.cloud_mesh,script.rain_mesh],meshes,scenes);materials=[script.weather_material,script.material]
  if id=="math":materials=[script.shared_material]
 if id in ["absolute_zero","gold"]:
  var body:=Wardrobe.CLIMBER.instantiate();view.add_child(body)
  for skin in body.find_children("*","MeshInstance3D",true,false):
   skin.material_override=script.frost_material if id=="absolute_zero" else script.gold_material
   if id=="absolute_zero":skin.set_instance_shader_parameter("frost_progress",1.0)
  camera.position=Vector3(0,1,5);camera.size=3
  await frames(3);report.gpu_samples+=1;body.free()
 # A static script property list varies by adapter; all common effects expose meshes.
 if meshes.is_empty() and scenes.is_empty():
  report.errors.append("No render warmup assets found: "+id)
  return
 for scene in scenes:
  if cancelled:return
  var model: Node3D=scene.instantiate();view.add_child(model);CelPass.celify(model)
  var box:=AABB();var first:=true
  for mesh_node in model.find_children("*","MeshInstance3D",true,false):
   var bound: AABB=mesh_node.global_transform*mesh_node.mesh.get_aabb()
   box=bound if first else box.merge(bound);first=false
  camera.position=box.get_center()+Vector3(0,0,maxf(3.,box.size.length()*2.))
  camera.size=maxf(.1,box.size.length()*1.2)
  await frames(2);report.gpu_samples+=1;model.free()
 for mesh in meshes:
  if cancelled:return
  var list: Array=materials if not materials.is_empty() else [null]
  for material in list:
   var node:=MeshInstance3D.new();node.mesh=mesh;node.material_override=material;view.add_child(node)
   if material==null and mesh.get_surface_count()>0 and mesh.surface_get_material(0)==null:node.material_override=CelPass.one()
   var box: AABB=mesh.get_aabb();camera.position=box.get_center()+Vector3(0,0,maxf(3.,box.size.length()*2.));camera.size=maxf(.05,box.size.length()*1.2)
   # Draw both ordinary and instanced layouts; webs and other effects use MultiMesh.
   var inst:=MultiMeshInstance3D.new();inst.multimesh=MultiMesh.new();inst.multimesh.transform_format=MultiMesh.TRANSFORM_3D;inst.multimesh.mesh=mesh;inst.multimesh.instance_count=1;inst.multimesh.set_instance_transform(0,Transform3D.IDENTITY);inst.material_override=node.material_override;view.add_child(inst)
   await frames(2);report.gpu_samples+=1;node.free();inst.free()
func finish() -> void:
 report.total_ms=Time.get_ticks_msec()-started
 if is_instance_valid(view):view.queue_free()
 if report.errors.is_empty():
  completed_units=total_units
  update_progress("Finishing preparations…")
  if is_instance_valid(card):
   while Time.get_ticks_msec()-card.shown_at < card.MIN_DISPLAY_MS:
    await get_tree().process_frame
    if cancelled:return
  update_progress("Waiting for players…")
 completed.emit(report)
func fail() -> void:
 update_progress("Loading failed · Return to the lobby and retry.")
 if is_instance_valid(overlay):
  # A belt-red plate over the pad, focused so a pad or the keyboard can press it.
  var button:=Button.new();button.text="RETURN";button.custom_minimum_size=Vector2(300,84)
  if ResourceLoader.exists(LuchaKit.TITLE_FONT):button.add_theme_font_override("font",load(LuchaKit.TITLE_FONT))
  button.add_theme_font_size_override("font_size",40)
  for state in ["normal","hover","focus","pressed","hover_pressed"]:
   var box:=StyleBoxFlat.new();box.bg_color=LuchaKit.RED if state in ["normal","focus"] else LuchaKit.MAGENTA
   box.border_color=LuchaKit.GOLD;box.set_border_width_all(7);box.set_corner_radius_all(16)
   button.add_theme_stylebox_override(state,box)
  for tint in ["font_color","font_hover_color","font_focus_color","font_pressed_color","font_hover_pressed_color"]:button.add_theme_color_override(tint,LuchaKit.CREAM)
  var holder:=CenterContainer.new();holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);holder.mouse_filter=Control.MOUSE_FILTER_IGNORE
  overlay.add_child(holder);holder.add_child(button);button.grab_focus()
  button.pressed.connect(func():
   var main=get_parent().get_parent()
   if main.has_method("leave_results"):main.leave_results())
func _exit_tree() -> void:cancelled=true

func update_progress(message: String) -> void:
 if is_instance_valid(card):card.set_progress(float(completed_units)/total_units,message)
