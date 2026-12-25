// THE WATER KIT, what its shaders share. All of it is our own (kits/water): the white lines come from one picture we work out
// ourselves (water_web.png, kits/water/web.py), so a pixel costs a few reads instead of a hundred sums.
//   web R, G  how near the seam between two bubbles is (1 = on it): the white lines run along the seams
//   web B, A  slow and quick swells: bend the lines, thin them, chew an edge
uniform sampler2D web_tex : filter_linear_mipmap_anisotropic, repeat_enable;

// a hard edge that is one pixel soft however far away it is
float hard(float v) {
	return clamp(v / max(fwidth(v), 0.0001) + 0.5, 0.0, 1.0);
}

// white where the seam is nearer than `wide` (0 none, 1 everything). `far` = how many metres a pixel covers: lines finer than that sink to a tone
float line(float seam, float wide) {
	float v = seam - (1.0 - wide);
	float w = max(fwidth(seam), 0.025);             // (never finer than the picture's own steps, or they show as grain)
	return clamp(v / w + 0.5, 0.0, 1.0);
}

// lamps in the water at night: a broken streak under each, by the water's own bends (water_drift.gd names the eight nearest the eye)
uniform int lamp_count = 0;
uniform vec4 lamps[8];               // x, y, z, strength
uniform vec4 lamp_tone[8] : source_color;

vec3 glint(vec3 rgb, vec3 at, vec3 eye, vec3 rough) {      // rough: seam, tone, chew at this spot
	for (int i = 0; i < lamp_count; i++) {
		vec3 to = lamps[i].xyz - at;
		vec3 up = normalize(vec3((rough.x - 0.5) * 0.16, 1.0, (rough.y - 0.5) * 0.16));
		vec3 r = reflect(normalize(at - eye), up);
		vec3 l = normalize(to);
		vec2 off = vec2(length(cross(vec3(r.x, 0.0, r.z), vec3(l.x, 0.0, l.z))), abs(r.y - l.y));
		float hit = hard(0.075 - off.x - off.y * 0.22 + (rough.z - 0.5) * 0.07) * step(0.0, dot(r.xz, l.xz)) * step(length(to), 26.0);
		rgb = mix(rgb, lamp_tone[i].rgb, hit * lamps[i].w);
	}
	return rgb;
}
