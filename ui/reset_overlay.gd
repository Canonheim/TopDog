extends CanvasLayer
const Hold=preload("res://core/reset_hold.gd")
var main: Node
var states: Dictionary={}
var ids: Dictionary={}
var sent: Dictionary={}
var sent_amount: Dictionary={}
var shade: ColorRect
var label: Label
## THE COUNTDOWN'S MEDAL (the UI pass, 12-30): the kit's reset_dial hung on the camera, top middle: the number on its
## face and twelve wedges lighting round it as you hold. The grey stays out of a hole the medal's own shape, so it keeps
## its colours. Without the kit model or the 3D UI (a unit test) the words show instead.
const MEDAL_Y:=1.5  # HUD units above the screen's middle: over the ring, clear of the climbers
var medal: Node3D
var segs: Array=[]
var number: Label3D
var shown:=0
var medal_in:=0.0
func _ready() -> void:
 layer=95;process_mode=Node.PROCESS_MODE_ALWAYS
 shade=ColorRect.new();shade.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(shade);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var shader:=Shader.new();shader.code="shader_type canvas_item; uniform sampler2D screen_texture : hint_screen_texture, filter_linear; uniform float amount=0.0; uniform vec2 at=vec2(0.0); uniform vec2 unit=vec2(0.0); void fragment(){vec4 c=texture(screen_texture,SCREEN_UV);float y=dot(c.rgb,vec3(0.2126,0.7152,0.0722));float k=amount;if(unit.x>0.0){vec2 p=(SCREEN_UV-at)/unit;vec2 q=abs(p-vec2(0.0,0.72))-vec2(0.535,0.195);if(length(p)<0.615||max(q.x,q.y)<0.0)k=0.0;}COLOR=vec4(mix(c.rgb,vec3(y),k),1.0);}"
 var mat:=ShaderMaterial.new();mat.shader=shader;shade.material=mat
 label=Label.new();label.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(label);label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 label.add_theme_font_size_override("font_size",54);label.add_theme_color_override("font_outline_color",Color.BLACK);label.add_theme_constant_override("outline_size",8)
 visible=false
func _process(dt: float) -> void:
 if not is_instance_valid(main) or main.game==null:return
 var game: Game=main.game
 var seen: Dictionary={};var progress:=0.0;var remaining:=3
 for pid in game.live.keys():
  var c: Climber=game.climbers.get(game.live[pid])
  if c==null or c.owner_peer!=game.me() or c.local_slot<0:continue
  seen[pid]=true
  if not states.has(pid):states[pid]=Hold.new()
  var state=states[pid]
  if ids.get(pid,c.climber_id)!=c.climber_id:state.elapsed=0.0
  ids[pid]=c.climber_id
  var held:=Players.reset_held(c.local_slot)
  var eligible: bool=main.screen=="hud" and not get_tree().paused and game.phase in ["turn","round"] and c.state==Climber.State.LIVE and not c.growing() and not game.peak_on  # (no reset in the Peak, solo: note 228)
  var finished: bool=state.tick(held,eligible,dt/maxf(.001,Engine.time_scale))
  var was_charge: float=c.reset_charge
  c.reset_charge=state.elapsed/3.0
  if c.reset_charge==0 and was_charge>0 and is_instance_valid(c.presentation):c.presentation.draw(0)
  var now:=Time.get_ticks_msec()
  if (c.reset_charge>0 and now-int(sent.get(pid,0))>=80) or (c.reset_charge==0 and float(sent_amount.get(pid,0))>0):
   if multiplayer.multiplayer_peer!=null and not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer):game._rpc_reset_charge.rpc(c.climber_id,c.reset_charge,now)
   sent[pid]=now;sent_amount[pid]=c.reset_charge
  if finished:game.request_round_reset(c.climber_id)
  if state.elapsed>progress:progress=state.elapsed;remaining=state.remaining()
 for pid in states.keys():
  if not seen.has(pid):states.erase(pid);ids.erase(pid)
 show_progress(progress,remaining)
 tick_medal(dt)
func show_progress(seconds: float,remaining: int) -> void:
 if seconds<=0 and not visible:return
 visible=seconds>0
 shade.material.set_shader_parameter("amount",clampf(seconds/3.0,0,1))
 label.text="Reset in %d..."%remaining if visible else ""
 set_medal(clampf(seconds/3.0,0,1),remaining)
func build_medal() -> void:
 if medal!=null or not is_instance_valid(main) or main.get("lucha")==null or main.lucha.hud_bottom==null or not LuchaKit.kit_model_exists("reset_dial"):return
 medal=Node3D.new();medal.name="ResetMedal";main.lucha.hud_bottom.add_child(medal);medal.position=Vector3(0,MEDAL_Y,0.2)
 var kit:=LuchaKit.kit_model("reset_dial");medal.add_child(kit)
 for i in 12:segs.append(kit.find_child("reset_seg_%02d"%i,true,false))
 number=LuchaKit.text3d("3",.52,LuchaKit.CREAM);number.position=Vector3(0,0,.03);LuchaKit.center_digits(number);medal.add_child(number)
 var word:=LuchaKit.poster_text("RESET",.2,LuchaKit.CREAM,LuchaKit.INK,.02);LuchaKit.center_digits(word);word.position=Vector3(0,-.692,.025);medal.add_child(word)
 LuchaUI.no_shadows(medal);medal.visible=false
func set_medal(share: float,remaining: int) -> void:
 build_medal()
 if medal==null:return
 label.visible=false
 if share<=0:return
 if remaining!=shown:
  shown=remaining;number.text=str(remaining)
  number.scale=Vector3.ONE*1.35  # (it lands on the face; tick_medal settles it)
 for i in segs.size():
  if segs[i]!=null:segs[i].visible=share*12.0>=i+.5
func tick_medal(dt: float) -> void:
 if medal==null:return
 dt=minf(dt/maxf(.001,Engine.time_scale),.05)
 medal_in=move_toward(medal_in,1.0 if visible else 0.0,dt/.14)
 medal.visible=medal_in>0.0
 if not medal.visible:shown=0;return
 var u:=medal_in-1.0
 medal.scale=Vector3.ONE*maxf(.01,1.0+2.4*u*u*u+1.4*u*u)  # (a small overshoot in; the same way out)
 number.scale=number.scale.lerp(Vector3.ONE,1.0-exp(-dt*14.0))
 var cam: Camera3D=main.lucha.cam;var size: Vector2=get_viewport().get_visible_rect().size
 var a:=cam.unproject_position(medal.global_position);var b:=cam.unproject_position(medal.to_global(Vector3(1,0,0)))
 shade.material.set_shader_parameter("at",a/size);shade.material.set_shader_parameter("unit",Vector2(b.x-a.x,b.x-a.x)/size)
