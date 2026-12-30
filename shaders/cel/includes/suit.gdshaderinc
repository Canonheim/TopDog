// THE SPEEDO DESIGNS. UV2 on the suit's faces: x round the hips (front .25, back .75, wraps), y = design + how far
// down the cloth (0..1). Everything else on the mesh has y below 0 and never comes here.
varying flat float suit_layer;
varying vec2 suit_uv;

#ifndef SUIT_GOLD
uniform sampler2DArray suit_sheet : source_color, filter_linear_mipmap_anisotropic, repeat_enable;

vec3 suit_color() {
	return texture(suit_sheet, vec3(suit_uv, suit_layer)).rgb;
}
#else
uniform vec3 gold_deep : source_color = vec3(0.36, 0.17, 0.03);
uniform vec3 gold_amber : source_color = vec3(0.64, 0.41, 0.07);
uniform vec3 gold_rich : source_color = vec3(0.80, 0.56, 0.10);
uniform vec3 gold_light : source_color = vec3(0.95, 0.75, 0.30);
uniform vec3 gold_white : source_color = vec3(1.0, 0.94, 0.62);

float gold_step(float edge, float t, float soft) {
	return smoothstep(edge - soft, edge + soft, t);
}

// A four-pointed glint: 1 inside, soft over one pixel.
float gold_star(vec2 p, float r) {
	p = abs(p);
	float d = sqrt(p.x) + sqrt(p.y) - sqrt(max(r, 0.0001));
	float w = max(fwidth(p.x) + fwidth(p.y), 0.002);
	return (1.0 - smoothstep(-w * 1.6, w * 1.6, d)) * step(0.004, r);
}

// n: the view-space normal; at: where the body stands, so the shine slides as he climbs.
vec3 suit_gold(vec3 n, vec2 at) {
	vec2 p = vec2(suit_uv.x * 3.0, suit_uv.y);              // strip heights
	vec2 side = vec2(mod(p.x, 1.5) - 0.75, p.y);            // 0 at the middle of the front and of the back
	// THE BANDS: a cartoon chrome ramp down the cloth, bent by the way each part faces.
	float t = side.y * 1.7 - n.y * 0.22 + n.x * 0.40 + 0.045 * sin(side.x * 6.0 + 1.0) + 0.10 * sin((at.x + at.y) * 1.7);
	float w = clamp(fwidth(t) * 0.75, 0.004, 0.25);
	vec3 c = gold_rich;
	c = mix(c, gold_light, gold_step(-0.04, t, w));
	c = mix(c, gold_white, gold_step(0.12, t, w));
	c = mix(c, gold_light, gold_step(0.24, t, w));
	c = mix(c, gold_rich, gold_step(0.34, t, w));
	c = mix(c, gold_amber, gold_step(0.60, t, w));
	c = mix(c, gold_deep, gold_step(0.72, t, w));
	c = mix(c, gold_white, gold_step(0.78, t, w));
	c = mix(c, gold_light, gold_step(0.85, t, w));
	c = mix(c, gold_rich, gold_step(1.00, t, w));
	c = mix(c, gold_amber, gold_step(1.25, t, w));
	// THE SLIDING SHINE: a slanted pair of bright lines that crosses every four seconds, sooner when he moves.
	float s = side.x + side.y * 0.55 - (fract(TIME / 4.0 + (at.x + at.y) * 0.22) * 3.4 - 1.5);
	float sw = max(fwidth(s), 0.004);
	float shine = 1.0 - smoothstep(0.055 - sw, 0.055 + sw, abs(s));
	shine = max(shine, 1.0 - smoothstep(0.018 - sw, 0.018 + sw, abs(s + 0.11)));
	c = mix(c, gold_white, shine * 0.85);
	// THE GLINTS: one on each side that is always lit, two more that flash in their turn.
	bool front = p.x < 1.5;
	vec2 spots[3] = { front ? vec2(-0.24, 0.17) : vec2(-0.34, 0.26), front ? vec2(0.27, 0.11) : vec2(0.36, 0.20), front ? vec2(0.07, 0.36) : vec2(0.13, 0.47) };
	for (int i = 0; i < 3; i++) {
		float beat = pow(max(sin(TIME * 1.15 + float(i) * 2.1), 0.0), 6.0);
		float r = mix(i == 0 ? 0.10 : 0.0, 0.19, beat);
		vec2 q = side - spots[i];
		c = mix(c, gold_deep, gold_star(q, r * 1.55));
		c = mix(c, vec3(1.0, 0.99, 0.93), gold_star(q, r));
	}
	return c;
}
#endif
