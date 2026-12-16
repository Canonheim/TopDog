// THE PEAK'S WATER, ONE BODY SEEN FROM THE SIDE (playtest note 22, Parker 11-12: "water
// will need a full visual overhaul, it is in weird cubes and it doesn't pour off things or
// look like water"). One mesh for a whole connected stretch (PeakZones._body_vis builds
// it from the joined outline of every water rule that touches), so there is no seam, no
// overlap and no end wall. The top of the body still wears Del Mar's own surface
// (DelMarSea); this is its front:
//   - a waterline that MOVES: a travelling ripple cuts the top edge;
//   - a body with depth: the cave's two blues, shallow to deep;
//   - current you can read: long soft streaks that slide with the flow (each vertex
//     carries its own flow speed, so a river, its quick end and its eddies are one
//     surface; a still patch has none: note 170);
//   - foam where the water meets a wall, a pile, a lip or the foot of a fall.
// Vertex COLOR: r = flow along x (0.5 is still, +-4 m/s is 1 and 0), g = how still a
// patch it is (an eddy), b unused.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://stages/peak/peak_channel.gdshaderinc"

varying vec2 wp;
varying float flow;
varying float eddy;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xy;
	flow = (COLOR.r - 0.5) * 8.0;
	eddy = COLOR.g;
}

void fragment() {
	vec4 water = channel(wp, flow, eddy, 0.0);
	ALBEDO = water.rgb;
	ALPHA = water.a;
}
