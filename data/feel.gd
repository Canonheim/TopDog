extends Node
## THE FEEL TABLE: every knob that changes how climbing feels, in one place.
## Autoload "Feel". Read as Feel.get_k("name") or Feel.v.name; the dev panel (F1)
## edits the same dictionary live. Units: metres, seconds, degrees, unless named.

signal changed(key: String)

const PPM := 100.0  # 2D physics pixels per metre (the physics world is in px)

## [value, min, max, help]. Order here is the dev panel's order.
const SPEC := {
	"grapple_idle_friction": [1.0, 0.0, 1.0, "Passive wrist/ankle damping while a live grip is not being steered"],
	"grapple_catch_ramp": [0.05, 0.0, 0.15, "Seconds to build a new live grip spring to full force; contact still catches instantly"],
	"grapple_stiffness": [24.0, 5.0, 60.0, "Live grip spring stiffness per body weight"],
	"grapple_force_cap": [3.0, 1.0, 8.0, "Maximum live grip spring force in body weights"],
	"grapple_strain_ratio": [1.45, 0.5, 3.0, "Strain starts above this multiple of two body weights"],
	"grapple_strain_limit": [0.055, 0.01, 0.3, "Accumulated overload required to release a player grip"],
	"grapple_max_stretch": [0.60, 0.2, 1.2, "Player grip stretch limit in metres"],
	"grapple_regrip": [0.22, 0.0, 1.0, "Regrip delay after a player spring breaks (s)"],
	"grapple_net_damping": [14.0, 0.0, 40.0, "Online: while a hold joins you to another machine's climber, how fast your speed along the hold is eased to theirs (a second; takes the bounce out of the delay)"],
	"soft_stiffness": [60.0, 5.0, 300.0, "Climber against climber: how hard two bodies push apart, in body-weights per metre they overlap"],
	"soft_damping": [0.8, 0.0, 2.0, "Climber against climber: how much the push takes off the speed they meet at (1 = they meet dead, 0 = they bounce)"],
	"soft_cap": [6.0, 0.5, 12.0, "Climber against climber: the most one touching pair of pieces pushes with, in body-weights"],
	"soft_limb": [0.5, 0.0, 1.0, "An arm or leg against another climber's arm or leg: this share of the full push (0 = limbs pass through limbs; bodies always push in full)"],
	"soft_friction": [0.25, 0.0, 1.5, "Climber against climber: the rub along the touch, as a share of the push"],
	"shove_peel": [3.0, 0.3, 12.0, "A body coming into you this fast (m/s) knocks your hands and feet loose: the push"],
	"shove_scrape": [5.5, 0.5, 15.0, "At this speed (m/s) you are scraped off: hands and feet stay off for shove_regrip_max"],
	"shove_regrip_min": [0.12, 0.0, 1.0, "Knocked loose by the lightest shove that counts: seconds before hands and feet stick again"],
	"shove_regrip_max": [0.9, 0.1, 3.0, "Scraped off: seconds before hands and feet stick again"],
	"chair_body_nudge": [0.45, 0.0, 1.5, "Non-head chair impulse speed budget per connected limb mass (m/s)"],
	"chair_body_hit_speed": [0.6, 0.1, 1.8, "Minimum chair contact speed for a light body nudge (m/s)"],
	"chair_unstick_delay": [0.3, 0.0, 1.0, "Resting player contact before a grounded loose chair slips away (s)"],
	"chair_unstick_speed": [0.9, 0.0, 1.5, "Gentle sideways speed of a chair slipping out from under a player (m/s)"],
	"chair_unstick_acceleration": [6.0, 0.0, 15.0, "Acceleration clearing a grounded chair from under a player (m/s2)"],
	"body_scale": [0.9, 0.6, 1.3, "Climber size (1.0 = the climber's modelled 2.0 m)"],
	"shoulder_flare": [0.0, 0.0, 0.3, "Wide shoulders: arms sit this far further out than the model (m, Golemheim's flare). Rebuilds on the next spawn"],
	"shoulder_drop": [0.0, 0.0, 0.2, "Arms sit this much lower than the model (m). Rebuilds on the next spawn"],
	"gravity_scale": [0.75, 0.2, 2.0, "Gravity on climbers"],
	"latched_gravity_multiplier": [0.38, 0.2, 1.0, "Fraction of normal climber gravity while gripping or being held"],
	"free_gravity_multiplier": [0.38, 0.1, 1.0, "Fraction of normal climber gravity while completely unlatched"],
	"drag_strength": [3.1, 0.2, 6.0, "The pull budget, in body-weights at full gravity: applied to the active limb"],
	"swing_share": [0.69, 0.0, 1.0, "Maximum share of the active pull used to swing around a single grip"],
	"drag_stiffness": [240.0, 20.0, 600.0, "How hard the pull grows with distance (per kg of body, N/m/kg)"],
	"drag_damping": [12.0, 0.0, 60.0, "How much the pulled hand or foot is steadied (per kg of body)"],
	"drag_max_speed": [12.5, 2.0, 30.0, "A held hand or foot is never pushed faster than this (m/s): power without speed"],
	"joint_friction": [0.9, 0.0, 2.0, "Friction in shoulders and hips: how stiffly the body holds a pose (body-weights x 0.5 m)"],
	"bend_friction": [0.16, 0.0, 2.0, "Friction in elbows and knees: low = they buckle sideways under a pull"],
	"held_friction": [0.06, 0.0, 1.0, "Friction in the joints of the limb you're pulling: low = it straightens to follow"],
	"fold_resistance": [3.0, 0.0, 6.0, "Elbows and knees you are NOT moving: how hard a deep fold pushes back (keeps a loaded knee up; body-weights x 0.5 m)"],
	"fold_resistance_held": [0.8, 0.0, 4.0, "The elbow or knee of the limb you ARE moving: the lighter hump it swings through"],
	"wrist_friction": [0.1, 0.0, 1.0, "Friction in wrists and ankles"],
	"spine_spring": [0.55, 0.05, 3.0, "Torso flex spring back to straight"],
	"spine_damping": [0.5, 0.0, 2.0, "Torso flex damping ratio"],
	"spine_limit": [12.0, 0.0, 30.0, "Torso flex per spine joint (deg, two joints)"],
	"neck_spring": [0.8, 0.0, 3.0, "Neck spring"],
	"stick_reach": [1.15, 0.5, 2.0, "Pad: a full stick puts the held hand or foot's target this many limb-lengths out from its shoulder or hip"],
	"stick_deadzone": [0.22, 0.05, 0.6, "Pad stick deadzone"],
	"trigger_press": [0.45, 0.1, 0.9, "Pad trigger press point (both triggers)"],
	"regrip_delay": [0.12, 0.0, 0.6, "Seconds before a released limb can stick again"],
	"friction_ends": [1.2, 0.0, 3.0, "Friction of hands and feet"],
	"friction_body": [0.6, 0.0, 3.0, "Friction of the rest of the body"],
	"bounce": [0.0, 0.0, 0.8, "Bounciness of climbers"],
	"linear_damp": [0.05, 0.0, 2.0, "Air drag on every piece"],
	"angular_damp": [0.4, 0.0, 5.0, "Spin drag on every piece"],
	"rope_bounce": [1.875, 1.0, 3.0, "The side ropes throw you back at this many times the speed you hit them"],
	"rope_bounce_up": [1.25, 0.0, 2.0, "Falling into the ropes throws you (or the chair) back up at this many times the fall; rising into them, you keep rising"],
	"puppet_delay": [0.1, 0.0, 0.4, "Online: seconds of buffer behind a remote climber"],
	"smooth_motion": [1.0, 0.0, 1.0, "Draw moving bodies between physics ticks (1 on, 0 off: the old stepped look, core/smooth_motion.gd)"],
	"pull_cap": [4.0, 0.0, 6.0, "Online: cap on a rival's pull, in body-weights"],
	"rope_pull": [2.4, 0.5, 8.0, "The Peak, hanging by ropes only: the pull budget of the limb you steer, in body-weights at the climber's OWN gravity (on rock it is drag_strength at full gravity, about seven times this)"],
	"rope_pump": [0.16, 0.0, 0.5, "The Peak, hanging by ropes only: the push along the swing while you steer a limb that way, in body-weights at the climber's own gravity. Each push adds about twice this, in radians, to the swing"],
}

var v := {}


func _ready() -> void:
	reset()


func reset() -> void:
	for k in SPEC:
		v[k] = SPEC[k][0]


func get_k(key: String) -> float:
	return float(v.get(key, SPEC[key][0] if SPEC.has(key) else 0.0))


func climber_gravity(attached: bool) -> float:
	var key := "latched_gravity_multiplier" if attached else "free_gravity_multiplier"
	return get_k("gravity_scale") * get_k(key)


func set_k(key: String, value: float) -> void:
	if not SPEC.has(key):
		return
	v[key] = clampf(value, SPEC[key][1], SPEC[key][2])
	changed.emit(key)


## For a battery or a lobby: the whole table as plain data, and back.
func dump() -> Dictionary:
	return v.duplicate()


func load_from(d: Dictionary) -> void:
	for k in d:
		if SPEC.has(k):
			v[k] = clampf(float(d[k]), SPEC[k][1], SPEC[k][2])
