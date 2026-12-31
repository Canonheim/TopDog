extends Node3D
signal popped
signal launched(offset: float)
## Three configurable fireworks: bold streaks with a bright core and a dark edge, flying out from fixed burst centers.
## (The UI pass, 12-30: they were added light, which all but vanished on the bright plaza; now they are painted.)
## One shared quad and three atlas materials; instanced trails avoid hundreds of nodes.
const COLORS := [Color("ff3295"),Color("28e4ff"),Color("ffd34a")]
const RAYS := 16
const TRAIL := 3
var simultaneous := false
var elapsed := 0.0
var bursts: Array = []
var rng := RandomNumberGenerator.new()
static var spark_shader: Shader
func _ready() -> void:
	set_meta("xp_sparks",true)
	position = Vector3(0,-.1,-.18)
	rng.randomize()
	if spark_shader == null:
		spark_shader = Shader.new()
		spark_shader.code = """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
uniform sampler2D atlas : source_color, filter_nearest;
uniform vec2 swatch;
varying flat vec2 half_size;
void vertex() { half_size = vec2(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz)) * 0.5; }
void fragment() {
 // A round-ended streak: how far in from its edge, against its half width.
 vec2 p = (UV * 2.0 - 1.0) * half_size;
 float r = min(half_size.x, half_size.y);
 vec2 q = max(abs(p) - (half_size - vec2(r)), vec2(0.0));
 float d = length(q) / r;
 // A long one tapers to its tail, like a spark flying.
 if (half_size.x > r * 1.25) d = max(d, abs(p.y) / (r * mix(0.12, 1.0, smoothstep(-1.0, 0.75, p.x / half_size.x))));
 float aa = fwidth(d);
 vec3 color = texture(atlas,swatch).rgb;
 color = mix(color, vec3(1.0, 0.97, 0.86), smoothstep(0.26 + aa * 0.5, 0.26 - aa * 0.5, d));
 color = mix(color, vec3(0.055, 0.02, 0.03), smoothstep(0.7 - aa * 0.5, 0.7 + aa * 0.5, d));
 ALBEDO = color;
 ALPHA = smoothstep(1.0, 1.0 - aa * 1.5, d) * COLOR.a;
}
"""
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	for i in 3:
		var material := ShaderMaterial.new()
		material.shader = spark_shader
		material.set_shader_parameter("atlas",CelPass.ATLAS)
		material.set_shader_parameter("swatch",AtlasPalette.matte_uv(COLORS[i]))
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = quad
		mm.instance_count = RAYS*TRAIL+10
		var draw := MultiMeshInstance3D.new()
		draw.multimesh = mm
		draw.material_override = material
		draw.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(draw)
		for j in mm.instance_count: mm.set_instance_color(j,Color(0,0,0,0))
		var rays: Array = []
		for j in RAYS:
			var angle := TAU*(j+rng.randf_range(-.3,.3))/RAYS
			var speed := rng.randf_range(2.8,4.7)*(1.0 if j%3 else .55)
			rays.append({"velocity":Vector2(cos(angle),sin(angle))*speed,"life":rng.randf_range(1.2,1.7),"phase":rng.randf()*TAU})
		bursts.append({"mesh":mm,"rays":rays,"delay":rng.randf_range(0.0, 0.4) if simultaneous else i*.22,  # (Parker 11-19: "stagger the shots a little so they don't all go off at once")
			"target":Vector2([-1.4,0.0,1.4][i],[1.3,2.0,1.3][i])})

## One streak: `size` its length and thickness, turned to `angle`; `light` 0 hides it.
func point(mm: MultiMesh, index: int, at: Vector2, size: Vector2, light: float, angle := 0.0) -> void:
	var on := light > 0.0 and size.x > 0.001 and size.y > 0.001
	mm.set_instance_transform(index,Transform3D(Basis(Vector3.BACK,angle)*Basis().scaled(Vector3(maxf(size.x,.001),maxf(size.y,.001),1)),Vector3(at.x,at.y,0)))
	mm.set_instance_color(index,Color(1,1,1,clampf(light*3.0,0,1) if on else 0.0))

func trajectory(v: Vector2, t: float) -> Vector2:
	# Decelerate along the original ray; neither rim adds vertical drift after the pop.
	return v*(1.0-exp(-1.4*t))/1.4

func _process(delta: float) -> void:
	elapsed += delta
	for burst in bursts:
		var age: float = elapsed-burst.delay
		if age<0: continue
		if not burst.get("launch_played", false):
			burst["launch_played"] = true
			if age < .38 and is_visible_in_tree(): launched.emit(age)
		var mm: MultiMesh = burst.mesh
		var target: Vector2 = burst.target
		var t := age-.38
		if t >= 0 and not burst.get("sound_played", false):
			burst["sound_played"] = true
			if is_visible_in_tree(): popped.emit()
		# The rocket: one streak climbing to its place; then a quick round flash.
		var up := target.angle()
		for j in 10:
			var index := RAYS*TRAIL+j
			if t<0 and j<4:
				var travel := clampf((age-j*.03)/.38,0,1)
				point(mm,index,target*travel,Vector2(.5,.2) if j==0 else Vector2.ONE*(.18-j*.03),1.0 if travel>0.0 else 0.0,up)
			elif t>=0 and j==0:
				point(mm,index,target,Vector2.ONE*(.5+t*5.0)*(1.0 if t<.1 else maxf(0,1-(t-.1)/.1)),1.0 if t<.2 else 0.0)
			else:
				point(mm,index,target,Vector2.ZERO,0)
		if t<0: continue
		for j in RAYS:
			var ray: Dictionary = burst.rays[j]
			var v: Vector2 = ray.velocity
			var left := maxf(0,1-t/float(ray.life))
			var girth := pow(left,.6)  # (it thins as it dies; a painted streak never goes see-through)
			var head := trajectory(v,t)
			var tail_at := trajectory(v,maxf(0,t-.17))
			point(mm,j*TRAIL,target+(head+tail_at)*.5,Vector2(head.distance_to(tail_at)*1.25+.27*girth,.27*girth),left,v.angle())
			for tail in range(1,TRAIL):
				var pos := target+trajectory(v,maxf(0,t-.17-tail*.09))
				var twinkle := .7+.3*sin(t*20+float(ray.phase)+tail)
				point(mm,j*TRAIL+tail,pos,Vector2.ONE*(.2-tail*.04)*girth*twinkle,left if t>.2+tail*.09 else 0.0)
	if elapsed>2.7: queue_free()
