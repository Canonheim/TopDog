extends CanvasLayer
const Hold=preload("res://core/reset_hold.gd")
var main: Node
var states: Dictionary={}
var ids: Dictionary={}
var sent: Dictionary={}
var sent_amount: Dictionary={}
var shade: ColorRect
var label: Label
func _ready() -> void:
 layer=95;process_mode=Node.PROCESS_MODE_ALWAYS
 shade=ColorRect.new();shade.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(shade);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var shader:=Shader.new();shader.code="shader_type canvas_item; uniform sampler2D screen_texture : hint_screen_texture, filter_linear; uniform float amount=0.0; void fragment(){vec4 c=texture(screen_texture,SCREEN_UV);float y=dot(c.rgb,vec3(0.2126,0.7152,0.0722));COLOR=vec4(mix(c.rgb,vec3(y),amount),1.0);}"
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
func show_progress(seconds: float,remaining: int) -> void:
 if seconds<=0 and not visible:return
 visible=seconds>0
 shade.material.set_shader_parameter("amount",clampf(seconds/3.0,0,1))
 label.text="Reset in %d..."%remaining if visible else ""
