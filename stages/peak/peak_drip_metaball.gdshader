shader_type spatial;
render_mode blend_mix, unshaded, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;

// THE WATER DRIP, MADE THE FIRE'S WAY (note 157, Parker 11-28: "these water drops look awful. Lets use some metaballs
// like the fire but to make it a water ball dripping down"). The torches' flame (shaders/fx/flame_metaball_3d) is a
// field of lobes raymarched in a box; this is the same in a small box that rides one drip down La Cortina's staples:
// three lobes (the drop, the bead it leaves under a staple, a satellite that follows it and merges back), each a ball
// stretched by its own x and y. The surface is found where the field crosses `merge_threshold`, its normal read off the
// field, and it is drawn in the house's solid cel bands: water blue, a darker blue under, a small pale highlight to the
// upper left, and an ink edge round it. A little see-through, matte: no glow. PeakZones._frame_drips sets the lobes
// (instance uniforms, metres in the box's own frame, origin its middle) every frame.
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec4 water_color : source_color = vec4(0.25, 0.52, 0.74, 1.0);
uniform vec4 under_color : source_color = vec4(0.12, 0.30, 0.52, 1.0);
uniform vec4 light_color : source_color = vec4(0.80, 0.92, 0.97, 1.0);
uniform vec4 ink_color : source_color = vec4(0.06, 0.07, 0.12, 1.0);
uniform float merge_threshold = 0.3;
uniform float opacity = 0.86;
uniform vec3 half_box = vec3(0.25, 0.45, 0.2);
instance uniform vec4 lobe0 = vec4(0.0, 0.0, 0.0, 0.07);  // the drop: x, y, z, radius
instance uniform vec2 shape0 = vec2(1.0, 1.0);            // ... stretched along x and y
instance uniform vec4 lobe1 = vec4(0.0, 0.2, 0.0, 0.0);   // the bead under the staple
instance uniform vec4 lobe2 = vec4(0.0, 0.1, 0.0, 0.0);   // the satellite
instance uniform float shown = 1.0;
varying flat mat4 world_to_local;

float ball(vec3 p, vec4 b, vec2 s) {
	if (b.w <= 0.0005) { return 0.0; }
	vec3 q = (p - b.xyz) / vec3(b.w * s.x, b.w * s.y, b.w * s.x);
	float h = max(1.0 - dot(q, q), 0.0);
	return h * h * h;
}

float field(vec3 p) {
	// the drop tapers into a teardrop above its middle while it falls (shape0.y > 1)
	vec3 q = p;
	float up = max(q.y - lobe0.y, 0.0) / max(lobe0.w * shape0.y, 0.001);
	q.x = lobe0.x + (q.x - lobe0.x) * (1.0 + 1.4 * up * up * max(shape0.y - 1.0, 0.0));
	q.z = lobe0.z + (q.z - lobe0.z) * (1.0 + 1.4 * up * up * max(shape0.y - 1.0, 0.0));
	return ball(q, lobe0, shape0) + ball(p, lobe1, vec2(1.0, 1.0)) + ball(p, lobe2, vec2(1.0, 1.15));
}

vec3 unproject(vec2 uv, float z, mat4 inv_projection) {
	vec4 v = inv_projection * vec4(uv * 2.0 - 1.0, z, 1.0);
	return v.xyz / v.w;
}

void vertex() {
	world_to_local = inverse(MODEL_MATRIX);
}

void fragment() {
	if (shown < 0.5) { discard; }
	mat4 view_to_local = world_to_local * INV_VIEW_MATRIX;
	vec3 near_v = unproject(SCREEN_UV, 1.0, INV_PROJECTION_MATRIX);
	vec3 far_v = unproject(SCREEN_UV, 0.001, INV_PROJECTION_MATRIX);
	vec3 ro = (view_to_local * vec4(near_v, 1.0)).xyz;
	vec3 rd = normalize((view_to_local * vec4(far_v - near_v, 0.0)).xyz);
	vec3 safe_rd = mix(vec3(0.00001), rd, greaterThan(abs(rd), vec3(0.00001)));
	vec3 ta = (-half_box - ro) / safe_rd;
	vec3 tb = (half_box - ro) / safe_rd;
	vec3 lo = min(ta, tb);
	vec3 hi = max(ta, tb);
	float start = max(max(lo.x, max(lo.y, lo.z)), 0.0);
	float end = min(hi.x, min(hi.y, hi.z));
	float z = textureLod(scene_depth, SCREEN_UV, 0.0).r;
	vec3 opaque = (view_to_local * vec4(unproject(SCREEN_UV, max(z, 0.000001), INV_PROJECTION_MATRIX), 1.0)).xyz;
	end = min(end, dot(opaque - ro, rd));
	if (end <= start) { discard; }
	// march to the first crossing, then halve the step on it
	float step_size = (end - start) / 24.0;
	float t = start;
	float prev = 0.0;
	bool hit = false;
	float best = 0.0;
	for (int i = 0; i < 24; i++) {
		t = start + (float(i) + 0.5) * step_size;
		float f = field(ro + rd * t);
		best = max(best, f);
		if (f > merge_threshold) { hit = true; break; }
	}
	if (!hit) { discard; }
	float a = t - step_size;
	float b = t;
	for (int j = 0; j < 5; j++) {
		float m = (a + b) * 0.5;
		if (field(ro + rd * m) > merge_threshold) { b = m; } else { a = m; }
	}
	vec3 p = ro + rd * b;
	float e = 0.004;
	vec3 n = -normalize(vec3(
		field(p + vec3(e, 0.0, 0.0)) - field(p - vec3(e, 0.0, 0.0)),
		field(p + vec3(0.0, e, 0.0)) - field(p - vec3(0.0, e, 0.0)),
		field(p + vec3(0.0, 0.0, e)) - field(p - vec3(0.0, 0.0, e))) + vec3(0.0, 0.0, 0.00001));
	// the bands: lit from the upper left and in front, as the house's cel light
	float lit = dot(n, normalize(vec3(-0.45, 0.6, 0.65)));
	vec3 col = mix(under_color.rgb, water_color.rgb, step(-0.15, lit));
	col = mix(col, light_color.rgb, step(0.86, lit));
	// the ink edge: where the surface turns away from the eye
	float facing = abs(dot(n, -rd));
	col = mix(ink_color.rgb, col, step(0.32, facing));
	ALBEDO = col;
	ALPHA = opacity;
}
