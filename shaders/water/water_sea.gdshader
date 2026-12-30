// THE WATER KIT, the open sea: today's look and today's swell, on our own lines (water_common.gdshaderinc). It takes water.gd's own
// settings by their own names, and water.gd wears it on every sea and pond.
shader_type spatial;
render_mode blend_mix, cull_disabled, unshaded, shadows_disabled;

#include "res://shaders/water/water_common.gdshaderinc"

uniform vec4 shallow_color : source_color = vec4(0.27, 0.72, 0.83, 0.45);
uniform vec4 deep_color : source_color = vec4(0.11, 0.44, 0.74, 0.85);
uniform vec4 sparkle_color : source_color = vec4(0.85, 0.95, 1.0, 1.0);
uniform vec4 foam_color : source_color = vec4(0.92, 0.98, 1.0, 0.95);
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 half_size = vec2(10.0);
uniform float round_radius = 0.0;
uniform float rim_fade = 0.0;
uniform float wave_height = 0.05;
uniform float glint_scale = 1.0;
uniform float foam_tile_m = 14.0;
uniform float foam_speed = 1.0;
uniform float foam_strength = 0.9;
uniform float foam_edge_m = 1.6;
uniform float foam_edge_strength = 1.0;
uniform float foam_edge_rings = 2.0;  // how many lines leave the shore, over foam_edge_m of depth
uniform float foam_edge_speed = 0.8;  // ...and how fast
uniform float shore_edge_break = 0.25; // m the waterline wanders
uniform float murk_min = 0.3;         // how much of the bed a thin film hides (main.gd raises both after dark)
uniform float murk_max = 0.85;
uniform float depth_fade = 1.6;
uniform float line_w = 0.125;
uniform float quality = 2.0;
uniform int ripple_count = 0;
uniform vec4 ripples[12];
uniform sampler2D outline_ink : hint_default_black, filter_linear;
uniform vec4 outline_ink_color = vec4(0.0, 0.0, 0.0, 0.9);
uniform float ink_on_water = 0.0;
uniform float ink_depth_fade = 1.5;

varying vec3 wpos;
varying vec2 lxz;

void vertex() {
	lxz = VERTEX.xz;
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// THE SWELL: a plain sum of three sines, our own numbers since 2026-07-16 (5de3eb67). water.gd's walls and the kit's foam patches use the same sum
	float up = (sin(wpos.x * 1.9 + TIME * 1.2) + sin(wpos.z * 2.4 + TIME * 0.9) + sin((wpos.x + wpos.z) * 1.1 - TIME * 1.5)) * wave_height * 0.333;
	float rim = round_radius > 0.0 ? round_radius - length(lxz) : min(half_size.x - abs(lxz.x), half_size.y - abs(lxz.y));
	up *= smoothstep(0.0, 0.5, rim);          // (0.5 = water.gd's own flat rim)
	VERTEX.y += up;
	wpos.y += up;
}

vec3 behind(vec2 suv, mat4 ip, mat4 iv) {
	vec4 v = ip * vec4(suv * 2.0 - 1.0, texture(depth_tex, suv).x, 1.0);
	return (iv * vec4(v.xyz / v.w, 1.0)).xyz;
}

// hard(), for what is measured off the depth picture: where that jumps (a hull, a sunken rock) one pixel may not smear into a hairline
float firm(float v) {
	return clamp(v / clamp(fwidth(v), 0.0001, 0.03) + 0.5, 0.0, 1.0);
}

// line() for the sea's big picture of the net: it is drawn three times the river's size, so its edge may be, and must be, finer
float crisp(float seam, float wide) {
	return clamp((seam - (1.0 - wide)) / max(fwidth(seam), 0.007) + 0.5, 0.0, 1.0);
}

void fragment() {
	if (round_radius > 0.0 && length(lxz) > round_radius) {
		discard;
	}
	vec3 floor_w = behind(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	float vdepth = wpos.y - floor_w.y;
	float column = max(length(CAMERA_POSITION_WORLD - floor_w) - length(CAMERA_POSITION_WORLD - wpos), 0.0);

	float tile = foam_tile_m * 2.0 * glint_scale;
	float t = TIME * foam_speed;
	vec2 q = wpos.xz / tile + vec2(t * 0.0032, t * 0.0021);
	vec2 bend = (texture(web_tex, q * 0.43 + t * 0.0016).ba - 0.5) * vec2(0.20, 0.20);
	vec2 small = (texture(web_tex, q * 1.3 - t * 0.004).ba - 0.5) * 0.035;
	float swell = texture(web_tex, wpos.xz / tile * 0.37 - t * 0.004).b;
	float seam = texture(web_tex, q + bend + small).r;
	float tone = texture(web_tex, q * 0.81 + bend.yx + vec2(0.37, 0.11) - t * 0.002).g;
	float chew = texture(web_tex, wpos.xz * 0.13 + t * 0.012).a;
	float foam = crisp(seam, line_w * mix(0.45, 1.25, swell)) * foam_strength * 0.86;

	// the shore: white where the bed or a wall stands within reach, and a second broken line behind it
	bool dry = vdepth < -shore_edge_break * mix(0.1, 0.6, swell * chew);      // no water before dry ground: the line laps in slow tongues, by the web's two swells
	float near = max(vdepth, 0.0) / max(foam_edge_m, 0.05);
	if (quality > 0.5) {
		vec4 c0 = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wpos, 1.0));
		float grow = PROJECTION_MATRIX[1][1] / c0.w * 0.5;
		vec2 asp = vec2(VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, 1.0);
		int taps = quality > 1.5 ? 8 : 4;
		float first = 9.0;
		float second = 9.0;                  // (two reads must agree: one alone that grazes a hull draws a scratch)
		for (int i = 0; i < taps; i++) {
			float an = float(i) * 6.2832 / float(taps) + 0.4;
			vec3 w = behind(SCREEN_UV + vec2(cos(an), sin(an)) * asp * grow * (i % 2 == 0 ? 0.18 : 0.4), INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
			if (w.y > wpos.y + 0.01 && w.y < wpos.y + 0.45) {      // (what stands IN the water, not a hull or a deck leaning over it)
				float d = distance(w, wpos) / 1.2;
				second = min(second, max(first, d));
				first = min(first, d);
			}
		}
		near = min(near, second);
	}
	float breathe = 0.05 * sin(t * 0.8 + swell * 9.0);
	float edge = firm(0.10 + 0.14 * chew + breathe - near);
	float off_shore = near + (swell - 0.5) * 0.45 + (chew - 0.5) * 0.16;          // (wavers, or it reads as a contour)
	float out_going = fract(off_shore * foam_edge_rings - t * foam_edge_speed * 0.5 + swell * 0.8);       // lines that leave the shore one after another, thinner the further they get
	float thin = 0.46 * (1.0 - near) - 0.02;
	edge = max(edge, firm(thin * 0.5 - abs(out_going - 0.5)) * step(near, 0.92) * hard(chew - 0.34 - near * 0.25) * step(fwidth(near), 0.12));
	edge *= foam_edge_strength;
	foam = max(foam, edge * 0.95);

	for (int i = 0; i < ripple_count; i++) {
		vec4 rp = ripples[i];
		float off = abs(length(wpos.xz - rp.xy) + (chew - 0.5) * 0.16 - rp.z);
		foam = max(foam, hard((0.10 + rp.w * 0.05) * (1.0 - rp.w) - off) * step(0.30 + rp.w * 0.3, chew + 0.25) * 0.9);
	}

	float deep = clamp(column / depth_fade, 0.0, 1.0);
	vec3 blue = mix(shallow_color.rgb, deep_color.rgb, deep) * mix(vec3(1.0), vec3(0.83, 0.87, 0.91), line(tone, 0.30));       // the second blue, a little deeper and cooler
	vec2 bob = (vec2(texture(web_tex, wpos.xz * 0.11 + t * 0.02).b, texture(web_tex, wpos.zx * 0.09 - t * 0.018).b) - 0.5) * 0.02 * clamp(column, 0.0, 1.0);
	vec2 ruv = SCREEN_UV + bob;
	if (behind(ruv, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX).y > wpos.y) {
		ruv = SCREEN_UV;
	}
	vec3 rgb = mix(texture(screen_tex, ruv).rgb, blue, mix(murk_min, murk_max, deep));
	rgb = glint(rgb, wpos, CAMERA_POSITION_WORLD, vec3(seam, tone, chew));
	rgb = mix(rgb, mix(sparkle_color.rgb, foam_color.rgb, max(edge, 0.5)), foam);
	if (ink_on_water > 0.5) {
		float ink = texture(outline_ink, SCREEN_UV).r;
		if (ink > 0.0 && ink_depth_fade > 0.0) {      // a line wholly under water sinks away; one that touches the air stays (the highest thing five pixels round decides)
			float high = floor_w.y;
			for (int i = 0; i < 4; i++) {
				vec2 to = i < 2 ? vec2(float(i) * 2.0 - 1.0, 0.0) : vec2(0.0, float(i) * 2.0 - 5.0);
				high = max(high, behind(SCREEN_UV + to * 5.0 / VIEWPORT_SIZE, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX).y);
			}
			ink *= 1.0 - smoothstep(ink_depth_fade * 0.3, ink_depth_fade, wpos.y - high);
		}
		rgb = mix(rgb, outline_ink_color.rgb, ink * outline_ink_color.a);
	}
	if (dry) {
		discard;                             // (last, so the soft edges above still know their neighbours)
	}
	ALBEDO = rgb;
	if (rim_fade > 0.0) {
		float rim = round_radius > 0.0 ? round_radius - length(lxz) : min(half_size.x - abs(lxz.x), half_size.y - abs(lxz.y));
		ALPHA = smoothstep(0.0, rim_fade, rim);
	}
}
