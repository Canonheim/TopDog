class_name DonkeyBase
extends RefCounted
## THE DONKEY BASE'S SOLID: the model's side outline (kit/models/donkey_base.glb) cut into convex pieces, x forward and y up in
## metres. The ears are pieces of their own; the space under the belly is left open. Written by
## Top Dog Kit/models_wip/donkey/src/collision.py from the model: change it there, not here.

## The middle of the visible head: the box round every drawn point inside the head and muzzle pieces.
const HEAD := Vector3(0.8993, 1.6397, 0.0)

const PIECES := {
	"body_rump": [Vector2(-0.995, 1.291), Vector2(-0.965, 1.039), Vector2(-0.873, 0.777), Vector2(-0.835, 0.717), Vector2(-0.555, 0.791), Vector2(-0.555, 1.459), Vector2(-0.609, 1.471), Vector2(-0.701, 1.469), Vector2(-0.745, 1.459), Vector2(-0.839, 1.419), Vector2(-0.953, 1.337)],
	"body_loin": [Vector2(-0.585, 0.805), Vector2(-0.447, 0.721), Vector2(-0.245, 0.693), Vector2(-0.245, 1.397), Vector2(-0.585, 1.465)],
	"body_mid": [Vector2(-0.275, 0.695), Vector2(-0.119, 0.679), Vector2(0.045, 0.683), Vector2(0.045, 1.393), Vector2(-0.275, 1.403)],
	"body_chest": [Vector2(0.021, 0.681), Vector2(0.105, 0.599), Vector2(0.391, 0.599), Vector2(0.575, 0.811), Vector2(0.659, 0.979), Vector2(0.615, 1.225), Vector2(0.359, 1.499), Vector2(0.155, 1.499), Vector2(0.021, 1.387)],
	"neck_low": [Vector2(0.169, 1.247), Vector2(0.595, 1.071), Vector2(0.623, 1.137), Vector2(0.677, 1.427), Vector2(0.351, 1.631), Vector2(0.207, 1.481), Vector2(0.181, 1.431)],
	"neck_high": [Vector2(0.331, 1.601), Vector2(0.611, 1.247), Vector2(0.733, 1.427), Vector2(0.787, 1.927), Vector2(0.567, 1.941)],
	"head": [Vector2(0.581, 1.513), Vector2(0.697, 1.431), Vector2(0.933, 1.379), Vector2(1.067, 1.513), Vector2(1.067, 1.689), Vector2(0.995, 1.889), Vector2(0.847, 1.967), Vector2(0.581, 1.967)],
	"muzzle": [Vector2(0.877, 1.397), Vector2(1.013, 1.323), Vector2(1.059, 1.309), Vector2(1.111, 1.313), Vector2(1.163, 1.341), Vector2(1.199, 1.381), Vector2(1.217, 1.427), Vector2(1.219, 1.463), Vector2(1.211, 1.515), Vector2(1.191, 1.573), Vector2(1.021, 1.779), Vector2(0.877, 1.779)],
	"forelock": [Vector2(0.759, 1.823), Vector2(1.009, 1.823), Vector2(1.029, 2.103), Vector2(0.759, 2.103)],
	"ear_near": [Vector2(0.691, 1.899), Vector2(0.881, 1.929), Vector2(0.925, 2.035), Vector2(0.917, 2.289), Vector2(0.899, 2.389), Vector2(0.889, 2.405), Vector2(0.871, 2.417), Vector2(0.837, 2.407), Vector2(0.809, 2.379), Vector2(0.757, 2.307), Vector2(0.731, 2.255), Vector2(0.701, 2.105)],
	"ear_far": [Vector2(0.761, 1.919), Vector2(0.931, 1.959), Vector2(0.955, 1.977), Vector2(1.043, 2.123), Vector2(1.073, 2.185), Vector2(1.099, 2.293), Vector2(1.095, 2.371), Vector2(1.081, 2.387), Vector2(1.057, 2.389), Vector2(1.001, 2.359), Vector2(0.925, 2.289), Vector2(0.859, 2.207), Vector2(0.795, 2.113)],
	"mane_top": [Vector2(0.299, 1.937), Vector2(0.405, 1.889), Vector2(0.523, 1.853), Vector2(0.699, 1.883), Vector2(0.699, 2.073), Vector2(0.481, 2.051), Vector2(0.433, 2.039), Vector2(0.393, 2.021), Vector2(0.345, 1.987)],
	"mane_mid": [Vector2(0.175, 1.711), Vector2(0.283, 1.687), Vector2(0.433, 1.675), Vector2(0.581, 1.909), Vector2(0.425, 1.903), Vector2(0.329, 1.873), Vector2(0.255, 1.829), Vector2(0.217, 1.793)],
	"mane_low": [Vector2(0.121, 1.511), Vector2(0.241, 1.455), Vector2(0.315, 1.469), Vector2(0.419, 1.697), Vector2(0.319, 1.697), Vector2(0.227, 1.667), Vector2(0.191, 1.641), Vector2(0.147, 1.589), Vector2(0.133, 1.561)],
	"tail": [Vector2(-1.085, 0.791), Vector2(-1.011, 0.791), Vector2(-0.799, 1.425), Vector2(-0.815, 1.429), Vector2(-0.839, 1.419), Vector2(-0.953, 1.337), Vector2(-1.005, 1.279), Vector2(-1.037, 1.227), Vector2(-1.067, 1.153), Vector2(-1.081, 1.085), Vector2(-1.087, 0.965)],
	"tail_tuft": [Vector2(-1.173, 0.551), Vector2(-1.089, 0.375), Vector2(-0.941, 0.455), Vector2(-0.955, 0.677), Vector2(-1.009, 0.821), Vector2(-1.085, 0.821), Vector2(-1.163, 0.687), Vector2(-1.175, 0.607)],
	"leg_hind_near_top": [Vector2(-0.983, 0.537), Vector2(-0.941, 0.481), Vector2(-0.761, 0.481), Vector2(-0.517, 0.775), Vector2(-0.517, 0.879), Vector2(-0.917, 0.941), Vector2(-0.983, 0.743)],
	"leg_hind_near_knee": [Vector2(-1.011, 0.489), Vector2(-0.929, 0.309), Vector2(-0.797, 0.309), Vector2(-0.681, 0.599), Vector2(-1.011, 0.599)],
	"leg_hind_near": [Vector2(-0.967, 0.133), Vector2(-0.765, 0.133), Vector2(-0.795, 0.333), Vector2(-0.927, 0.333)],
	"hoof_hind_near": [Vector2(-0.965, 0.123), Vector2(-0.903, 0.005), Vector2(-0.699, 0.003), Vector2(-0.697, 0.009), Vector2(-0.771, 0.171), Vector2(-0.961, 0.171)],
	"leg_hind_far_top": [Vector2(-0.835, 0.861), Vector2(-0.773, 0.461), Vector2(-0.761, 0.433), Vector2(-0.585, 0.481), Vector2(-0.407, 0.775), Vector2(-0.407, 0.893), Vector2(-0.835, 0.893)],
	"leg_hind_far_knee": [Vector2(-0.775, 0.469), Vector2(-0.723, 0.309), Vector2(-0.591, 0.309), Vector2(-0.541, 0.585), Vector2(-0.765, 0.585), Vector2(-0.779, 0.547)],
	"leg_hind_far": [Vector2(-0.711, 0.133), Vector2(-0.511, 0.133), Vector2(-0.515, 0.153), Vector2(-0.597, 0.333), Vector2(-0.727, 0.333)],
	"hoof_hind_far": [Vector2(-0.711, 0.129), Vector2(-0.643, 0.001), Vector2(-0.443, 0.003), Vector2(-0.441, 0.009), Vector2(-0.525, 0.171), Vector2(-0.717, 0.171)],
	"leg_fore_near_top": [Vector2(0.139, 0.691), Vector2(0.201, 0.421), Vector2(0.401, 0.421), Vector2(0.463, 0.763), Vector2(0.463, 1.011), Vector2(0.139, 1.011)],
	"leg_fore_near_knee": [Vector2(0.191, 0.463), Vector2(0.235, 0.309), Vector2(0.367, 0.309), Vector2(0.407, 0.435), Vector2(0.409, 0.505), Vector2(0.393, 0.555), Vector2(0.209, 0.555), Vector2(0.193, 0.511)],
	"leg_fore_near": [Vector2(0.207, 0.133), Vector2(0.405, 0.133), Vector2(0.407, 0.159), Vector2(0.369, 0.333), Vector2(0.237, 0.333)],
	"hoof_fore_near": [Vector2(0.207, 0.133), Vector2(0.279, 0.005), Vector2(0.473, -0.001), Vector2(0.487, 0.009), Vector2(0.401, 0.171), Vector2(0.211, 0.171)],
	"leg_fore_far_top": [Vector2(0.035, 0.681), Vector2(0.081, 0.421), Vector2(0.281, 0.421), Vector2(0.419, 0.741), Vector2(0.419, 0.835), Vector2(0.035, 0.835)],
	"leg_fore_far_knee": [Vector2(0.079, 0.425), Vector2(0.099, 0.309), Vector2(0.231, 0.309), Vector2(0.299, 0.465), Vector2(0.299, 0.497), Vector2(0.287, 0.555), Vector2(0.101, 0.555), Vector2(0.091, 0.537), Vector2(0.079, 0.479)],
	"leg_fore_far": [Vector2(0.043, 0.133), Vector2(0.243, 0.133), Vector2(0.247, 0.153), Vector2(0.237, 0.333), Vector2(0.103, 0.333)],
	"hoof_fore_far": [Vector2(0.043, 0.123), Vector2(0.121, 0.001), Vector2(0.317, 0.001), Vector2(0.321, 0.007), Vector2(0.245, 0.171), Vector2(0.053, 0.171)],
}
