extends Node3D
## Small reusable pool per player, prepared at spawn, using the pinata paper palette.
const Pinata=preload("res://game/cosmetic_pinata.gd")
var papers: Array[CPUParticles3D]=[]
var remaining:=0.0
func _ready() -> void:
 for i in 6:
  var p:=CPUParticles3D.new();p.emitting=false;p.amount=16;p.one_shot=true;p.explosiveness=1;p.lifetime=1.6
  p.direction=Vector3(cos(TAU*i/6),sin(TAU*i/6),.05);p.spread=38
  p.initial_velocity_min=1.0;p.initial_velocity_max=3.3;p.gravity=Vector3(0,-2.5,0)
  p.angular_velocity_min=-300;p.angular_velocity_max=300;p.scale_amount_min=.55;p.scale_amount_max=1.25
  if Pinata.shared_paper==null:
   Pinata.shared_paper=BoxMesh.new();Pinata.shared_paper.size=Vector3(.075,.12,.008)
  p.mesh=Pinata.shared_paper;p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  CelPass.paint(p,Pinata.COLORS[i]);add_child(p);papers.append(p)
 hide();set_process(false)
func pop(at: Vector3) -> void:
 global_position=at;show();remaining=1.8;set_process(true)
 for p in papers:p.restart();p.emitting=true
func _process(dt: float) -> void:
 remaining-=dt
 if remaining<=0:hide();set_process(false)
