// THE PEAK'S WATER, FALLING (playtest note 22, Parker 11-12: "it doesn't pour off things
// or look like water"). A closed stream that follows the water's own path: over the lip in a
// bend, then down (PeakZones._fall_vis builds it; UV.x runs across it, UV.y is metres
// along it from the lip). Broken white where it breaks over the lip, a sheet with streaks
// that speed up as they fall, ragged edges, and white again where it lands.
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 water_color : source_color = vec4(0.62, 0.84, 0.93, 0.62);
uniform vec4 head_color : source_color = vec4(0.27, 0.72, 0.83, 0.5);  // the pool's own colour, where it leaves it
uniform vec4 white_color : source_color = vec4(0.94, 0.98, 1.0, 0.92);
uniform float feed_m = 0.0;
uniform float length_m = 10.0;  // the whole ribbon
uniform float width_m = 0.5;
uniform float v0 = 1.5;         // m/s as it leaves the lip
uniform float fall_g = 7.0;     // the pull the streaks speed up under
uniform float top_white = 1.0;  // 1 = it breaks over a lip; 0 = it comes out of the rock
uniform float foot_white = 1.0; // 1 = it lands here; 0 = it carries on (into the area below)
uniform float clip_y = -100000.0; // world y: nothing drawn under it (a fall into a lock ends at its moving surface)
varying vec3 world_pos;

#include "res://shaders/water/water_common.gdshaderinc"
#include "res://stages/peak/peak_channel.gdshaderinc"

uniform bool joined = false;
uniform bool seep = false;
uniform bool flush_lip = false;
uniform float landing_y = -100000.0;
uniform float lip_x = 0.0;
uniform float lip_dir = 1.0;
uniform float lip_depth = 1.0;
uniform bool front_wound = false; // whether the ribbon's near face is a front face (its winding turns with the lip's side)
const float TOP_SPEED = 9.0;       // m/s: falling water stops speeding up; without it a tall fall's lines are pulled into a barcode

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (world_pos.y < clip_y) {
		discard;
	}
	// A wide fall shows its near side only: its far side was drawn over it, and rock standing inside it cut bands (12-25)
	if (width_m > 2.0 && UV.y > 0.001 && FRONT_FACING != front_wound) {  // (UV.y 0 = the river's own face, wound its own way)
		discard;
	}
	float s = UV.y;
	float across = UV.x;
	float dx = (world_pos.x - lip_x) * lip_dir;
	float depth = surface_y - world_pos.y;
	float run = dx;
	float layer = depth;
	if (flush_lip) {
		// Continue the channel coordinates around concentric elliptical paths.
		// Both faces use the same field, even at the pinched inside corner.
		float lead = width_m * 0.85;
		float radius = width_m + lead;
		vec2 radial = max(vec2((dx + lead) / radius, 1.0 - depth / lip_depth), vec2(0.0));
		float angle = atan(radial.x, max(radial.y, 0.12));
		float drop = max(depth - lip_depth, 0.0);
		float arc = angle * radius;
		float inner = smoothstep(-lead, 0.12 * width_m, dx);
		run = mix(dx, arc - lead + drop, inner);
		float rim = s <= 0.0 ? depth : across * (lip_depth + 0.16) - 0.16;
		// The lowest streak hugs the corner. Match horizontal tangents
		// at the inlet and vertical tangents at the outlet.
		vec2 offset = vec2(max(dx, 0.0) / width_m, radial.y);
		float curved = lip_depth * (1.0 - length(offset));
		layer = mix(rim, curved, inner * smoothstep(0.05, 0.38, rim / lip_depth));
		layer = mix(depth, layer, smoothstep(-lead, 0.0, dx));
		s = (angle * 1.08 + drop) * smoothstep(-lead, 0.0, dx);
		across = mix(clamp(layer / lip_depth, 0.0, 1.0), UV.x, smoothstep(lip_depth, lip_depth + 0.65, depth));
	}
	// the time a drop took to get here: streaks drawn in it stretch as they fall
	float gather = fall_g > 0.01 ? max(0.0, (TOP_SPEED * TOP_SPEED - v0 * v0) / (2.0 * fall_g)) : 100000.0;  // m until it is at its top speed
	float sg = min(s, gather);
	float tf = 2.0 * sg / max(0.001, sqrt(v0 * v0 + 2.0 * fall_g * sg) + v0) + max(0.0, s - gather) / TOP_SPEED;
	float q = tf - TIME;
	// THE STRANDS, the water kit's own way (water_fall.gdshader): the web's white lines read by how long the water has
	// been falling, so they are pulled long as it gathers speed. A thin stream reads a finer picture than a wide sheet.
	float xm = across * width_m;
	float fine = mix(1.5, 0.36, smoothstep(0.5, 4.0, width_m));
	float sway = (texture(web_tex, vec2(xm * 0.11, q * 0.21)).b - 0.5) * 0.10;
	float mass = texture(web_tex, vec2(xm * 0.07 + 0.4, q * 0.16)).b;
	float seam = texture(web_tex, vec2(xm * fine + sway, q * 0.40)).r;
	float seam2 = texture(web_tex, vec2(xm * fine * 1.9 + 0.31, q * 0.51 + 0.7)).g;
	float wide = mix(0.12, 0.30, clamp(tf * 1.1, 0.0, 1.0)) * mix(0.5, 1.4, mass);
	float dash = max(line(seam, wide), line(seam2, wide * 0.55));
	// ragged edges: the sheet's sides waver, and tear more the further it has fallen
	float tear = 0.1 + 0.1 * clamp(s / 6.0, 0.0, 1.0);
	float wob = sin(q * 9.0) * 0.5 + sin(q * 23.0) * 0.5;
	float edge = smoothstep(0.0, tear * (1.0 + 0.6 * wob), across) * smoothstep(0.0, tear * (1.0 - 0.6 * wob), 1.0 - across);
	// broken white over the lip, and where it lands
	float lumps = sin(across * 19.0 + q * 11.0) * 0.5 + 0.5;
	// it leaves the pool as the pool's own water and breaks white from its outer edge
	// inward over the first metre and a half
	float breaking = smoothstep(0.0, 0.5, s * 0.8 - across * 1.1 + lumps * 0.35) * (1.0 - smoothstep(1.2, 2.6, s));
	float feed = smoothstep(0.0, max(feed_m, 0.001), s);
	float head = breaking * top_white * mix(1.0, 0.56 * feed, step(0.01, feed_m));
	float foot = smoothstep(length_m - 1.4, length_m - 0.1, s) * foot_white;
	if (flush_lip) {
		foot = foot_white * (1.0 - smoothstep(0.0, 0.55, world_pos.y - landing_y)) * smoothstep(-0.4, 0.35, dx);
	}
	float falling = smoothstep(0.1 + feed_m * 0.5, 1.3 + feed_m * 0.55, s);
	float white = max(max(head * (0.5 + 0.5 * lumps), foot * (0.5 + 0.5 * lumps)), dash * 0.75 * falling);
	// broken white where it meets a lock's surface (clip_y), over its last 0.4 m
	float entry = (1.0 - smoothstep(clip_y, clip_y + 0.4, world_pos.y)) * step(-99999.0, clip_y);
	white = max(white, entry * (0.6 + 0.4 * lumps));
	vec4 base = mix(head_color, water_color, falling);
	// BODY (12-23, the full sweep: a 6 m fall read as one flat striped card): broad masses of deeper and paler water
	// that travel down it, and a deeper tone toward its torn sides, where it is thinnest.
	float tone = smoothstep(0.3, 0.7, texture(web_tex, vec2(xm * 0.16 + sway, q * 0.10)).b);
	base.rgb *= mix(1.0, mix(0.74, 1.1, tone), falling * smoothstep(0.8, 2.0, width_m));
	base.rgb = mix(base.rgb, base.rgb * vec3(0.72, 0.82, 0.92), falling * (1.0 - edge) * 0.6);
	// (a wide fall is thick water: what stands behind it must not show through as hard strips, 12-24)
	vec4 water = vec4(mix(base.rgb, white_color.rgb, white),
		mix(base.a, white_color.a, white) * mix(1.0, 0.65 + 0.35 * edge, falling) * mix(0.68, 0.94, smoothstep(2.0, 5.0, width_m)) * (1.0 - foot * 0.35 * (1.0 - lumps)));
	// (12-24: the ribbons' own alpha still let the well's collar and shelf through as grey bars: a wide fall is solid but for its torn sides)
	water.a = mix(water.a, max(water.a, 0.985), falling * smoothstep(2.0, 5.0, width_m) * smoothstep(0.0, 0.35, edge));
	if (joined && s < 1.65) {
		// Unroll the bend to keep the current and surface highlight continuous.
		float bend = smoothstep(0.0, 1.55, s);
		vec2 p = s <= 0.0 ? world_pos.xy : vec2(lip_x + lip_dir * s, surface_y + 0.16 - across * (lip_depth + 0.16));
		if (flush_lip) {
			p = vec2(lip_x + lip_dir * run, surface_y - layer);
		}
		vec4 river = channel(p, (COLOR.r - 0.5) * 8.0, COLOR.g, smoothstep(0.0, 1.25, s));
		water = mix(river, water, bend);
		if (!flush_lip) {
			water.a *= mix(1.0, smoothstep(0.0, 1.35, s), COLOR.b);
		}
	}
	if (!joined && feed_m > 0.0) {
		water.a *= smoothstep(0.0, feed_m + 0.18, s);
	}
	if (landing_y > -99999.0) {
		float height = world_pos.y - landing_y;
		float surge = sin(world_pos.x * 16.0 + TIME * 4.0) * 0.03;
		float impact = 1.0;
		if (flush_lip && surface_y - landing_y < 2.0) {
			// The short sill reaches below the pool. Carry its foam over the
			// submerged step instead of cutting the inlet off at pool level.
			float crest = smoothstep(-0.64, 0.08, dx) * (1.0 - smoothstep(0.06, 0.38, abs(height + surge)));
			water = mix(water, line_color, crest);
			impact = smoothstep(0.0, 0.54, dx);
		}
		water.rgb = mix(water.rgb, line_color.rgb, impact * 0.88 * (1.0 - smoothstep(0.0, 0.5, height)));
		water.a *= mix(1.0, smoothstep(-0.07, 0.25, height + surge), impact);
	}
	if (flush_lip) {
		// Keep the rear and bevels visible in profile without a second crest
		// showing through the front of the transparent sheet.
		float profile = 1.0 - smoothstep(0.3, 0.86, abs((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).z));
		water.a *= mix(1.0, profile, COLOR.b);
	}
	if (seep) {
		float fringe = 0.06 * sin(across * 14.0 + TIME * 3.0);
		water.a *= smoothstep(0.0, 0.32, s + fringe);
	}
	ALBEDO = water.rgb;
	ALPHA = water.a;
}
