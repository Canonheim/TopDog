shader_type canvas_item;
// THE VOID'S DARK (note 202, Parker 11-28: "some kind of animation to voiding out when you fall"): the screen goes
// black from its edges in on the climber as the temple's void takes him, and opens again as he is spat out.
// close: 0 open, 1 black. centre: the climber on the screen (0..1). Flat black, no glow.
uniform vec2 centre = vec2(0.5, 0.5);
uniform float aspect = 1.7778;
uniform float close = 0.0;

void fragment() {
	vec2 d = (UV - centre) * vec2(aspect, 1.0);
	float r = length(d);
	float edge = mix(2.2, -0.3, close); // the clear circle's radius, shrinking to nothing
	float a = smoothstep(edge, edge + 0.45, r);
	a = max(a, smoothstep(0.85, 1.0, close));
	COLOR = vec4(0.0, 0.0, 0.0, a);
}
