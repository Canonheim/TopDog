extends Node3D
## Frozen pose snapshot. No rigid bodies, ray casts, per-frame mesh reads or new lights.
const Layout=preload("res://climber/body_layout.gd")
const LOD=preload("res://ui3d/lock_effect_lod.gd")
const Score=preload("res://ui3d/lock_collection/score.gd")
const FRONT=Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)
const HH=Vector3(0,1.42,0)
var factor:float
var seed_value:int
var age:float=0.
var budget_clock:=0.
var distance_clock:=0.
var step:=.025
var acc:float=0.
var sheet:ShaderMaterial
var bins:Array[MultiMesh]=[]
var rows:Array=[]
var legs:Array[Transform3D]=[]
var starts:=PackedFloat32Array()
var delays:=PackedFloat32Array()
var rates:=PackedFloat32Array()
var phases:=PackedFloat32Array()
var bin:=PackedInt32Array()
var slot:=PackedInt32Array()
var actors:Array=[]
var view_center:=Vector3.ZERO
var upright:=Basis.IDENTITY
var owner_ref:WeakRef
var kind:=0
var pace:=1.
var follow:=PackedInt32Array()
var full:=PackedInt32Array()
var state:=PackedByteArray()
const NONE=Transform3D(Basis(Vector3.ZERO,Vector3.ZERO,Vector3.ZERO),Vector3.ZERO)
const FREE=["ember", "flutter", "bubble", "firefly", "bee", "rock", "twinkle", "swim", "honey"]

static func prepare(row):
	var sheet_template=row.shader.duplicate(false)
	sheet_template.set_shader_parameter("sheet",CelPass.ATLAS)
	var colors:=PackedVector2Array()
	for v in row.info.cells:colors.append(Vector2(v[0],v[1]))
	sheet_template.set_shader_parameter("cells",colors)
	var which=int(row.info.id.substr(1))
	sheet_template.set_shader_parameter("style",which)
	row.template=sheet_template
	row.tracks=Score.new().plan(which)
	row.species=[]
	row.counts=[]
	row.follow=PackedInt32Array()
	row.full=PackedInt32Array()
	row.slots=PackedInt32Array()
	row.bins=PackedInt32Array()
	for c in row.tracks:
		if c.style!="" and c.cut<=0.:row.follow.append(row.full.size())
		row.full.append(row.full.size())
		var n=row.species.find(c.shape)
		if n<0:
			row.species.append(c.shape)
			n=row.counts.size()
			row.counts.append(0)
		row.bins.append(n)
		row.slots.append(row.counts[n])
		row.counts[n]+=1

func begin(host:Node,row:Dictionary,rand_seed:int=0,register=true):
	var gen:=RandomNumberGenerator.new()
	if rand_seed:gen.seed=rand_seed
	else:gen.randomize()
	seed_value=gen.seed
	kind=int(row.info.id.substr(1))
	owner_ref=weakref(host)
	sheet=row.template.duplicate(false)
	sheet.set_shader_parameter("variation",gen.randf_range(.07,6.18))
	var anchor={}
	var game_bodies=host.get("bodies")
	for key in Layout.ORDER:
		var source=game_bodies.get(key) if game_bodies is Dictionary else host
		if source==null:continue
		var limb=source.find_child(Layout.PIECES[key].mesh,true,false) as MeshInstance3D
		if limb:
			anchor[key]=limb.global_transform*FRONT
			actors.append([limb,limb.material_override])
			limb.material_override=sheet
	if not anchor.has("chest"):
		clear()
		return false
	top_level=true
	global_transform=anchor.chest
	var inverse=global_transform.affine_inverse()
	view_center=global_transform*HH
	upright=global_basis.orthonormalized().inverse()
	rows=row.tracks
	bin=row.bins
	slot=row.slots
	follow=row.follow
	full=row.full
	state.resize(rows.size())
	var handed=1 if gen.randi()%2==0 else -1
	factor=gen.randf_range(.92,1.11)
	budget_clock=float(absi(seed_value%533))*(.025/533.)
	distance_clock=fposmod(factor*8.,.25)
	for c in rows:
		var bind=inverse*anchor.get(c.key,anchor.chest)
		legs.append(bind)
		var free=c.style in FREE
		starts.append(c.scale*(gen.randf_range(.82,1.17) if free else 1.))
		delays.append(maxf(.0,c.start+(gen.randf_range(.0,.12) if free else 0.)))
		phases.append(c.offset+(gen.randf_range(-.38,.38) if free else 0.))
		rates.append(c.speed*(gen.randf_range(.88,1.12) if free else 1.)*(handed if c.motion==Score.Motion.ROCK else 1))
	# Pace varies between activations while the whole choreography remains synchronized.
	pace=gen.randf_range(.938,1.065)
	for n in row.species.size():
		var k:int=row.species[n]
		var node=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=row.meshes[k] if k>=0 else row.reverse[-k-1]
		mm.instance_count=row.counts[n]
		# World-up streams can run sideways in chest space on a tilted climber.
		if kind==2:
			mm.custom_aabb=AABB(Vector3(-3.96,-2.52,-1.91),Vector3(7.92,7.91,3.82))
		else:mm.custom_aabb=AABB(Vector3(-2.94,-1.87,-1.91),Vector3(5.88,6.21,3.82))
		node.multimesh=mm
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.material_override=CelPass.one()
		node.name="Detail_%02d"%n
		add_child(node)
		bins.append(mm)
	if register:
		LOD.register(self,LOD.LEGENDARY_GROUP,view_center)
		step=LOD.interval(self,LOD.LEGENDARY_GROUP,.025)
	tick(0.)
	return true

# The game follows a visual for at least three seconds. Ambient motion and a
# permanent material must not keep the camera on an old lock after that.
func lock_animation_active() -> bool:
	return age<2.55 and not actors.is_empty()

# Late joiners start in the same pose as a finished opening on the local client.
func finish_opening():
	tick(2.56)
	acc=0.
	if follow.is_empty():set_process(false)

func clear():
	for pair in actors:
		if is_instance_valid(pair[0]) and pair[0].material_override==sheet:
			pair[0].material_override=pair[1]
	actors.clear()
	set_process(false)

func _exit_tree():
	clear()

func _process(dt:float)->void:
	if owner_ref==null or owner_ref.get_ref()==null:
		queue_free()
		return
	var owner_node=owner_ref.get_ref()
	if "removed" in owner_node and owner_node.removed:
		queue_free()
		return
	acc+=dt
	if age>=2.55:
		distance_clock+=dt
		if distance_clock>=.25:
			distance_clock=fposmod(distance_clock,.25)
			step=LOD.interval(self,LOD.LEGENDARY_GROUP,.025)
		budget_clock+=dt
		if budget_clock<step:return
		budget_clock=fposmod(budget_clock,step)
	tick(age+acc)
	acc=0.
	if age>=2.55 and follow.is_empty():set_process(false)

func smooth_growth(t:float)->float:
	var u=clampf(t,0.,1.)
	return u*u*(3.-2.*u)

func tick(t:float)->void:
	var sleeping:=t>2.55 and age>2.55
	age=t
	t*=pace
	if not sleeping or kind==2 or kind==9 or kind==18 or kind==20:
		sheet.set_shader_parameter("age",t)
	var time:float=t*factor
	var halo_sine:float=sin(time*1.34) if kind==1 else 0.
	var offset_key:int=seed_value%11
	var plume_y:float=.22+.15*sin(time*2.74) if kind==20 else 0.0
	var order:PackedInt32Array=follow if sleeping else full
	for i:int in order:
		var c:Score.Cue=rows[i]
		if not sleeping and state[i]==2 and t>=delays[i]+c.span:continue
		var inv:MultiMesh=bins[bin[i]]
		var n:int=slot[i]
		if t<=delays[i] or (c.cut>0. and t>=c.cut):
			if state[i]!=1:
				inv.set_instance_transform(n,NONE)
				state[i]=1
			continue
		var grow:float=1.0
		if not sleeping:
			if t>=delays[i]+c.span and c.style=="" and c.cut<=0.:
				state[i]=2
			else:
				grow=smooth_growth((t-delays[i])/c.span)
				state[i]=3
		var scale_by:float=starts[i]*grow
		if c.cut>0.:scale_by*=smooth_growth((c.cut-t)/.17)
		var alt:Vector3=c.pos if grow>=1. else c.pos+c.drift*(1.-grow)
		var rz:float=c.tilt if grow>=1. else c.tilt+c.shift*(1.-grow)
		var rx:float=c.rx
		var ry:float=c.ry
		var squash:Vector3=c.squash
		var k:float=c.amp
		var motion:int=c.motion
		var phase:float=phases[i]
		if motion==Score.Motion.PLUME:
			rz+=phase*(.91*(1.-grow)+k*cos(time*2.74+i*.04))
			ry+=phase*plume_y
		elif motion==Score.Motion.EMBER or motion==Score.Motion.BUBBLE:
			var u:float=fposmod((t-delays[i])*rates[i]+phase,1.)
			var delta_x:float=.14*(sin(5.2*u+phase*7.+offset_key)-sin(phase*7.+offset_key))
			alt+=upright*Vector3(delta_x,k*u,0)
			scale_by*=smooth_growth(minf(u/.15,(1.-u)/.23))
			rz+=u*.61
		elif motion!=Score.Motion.STILL:
			var a:float=rates[i]*time+phase
			var swing:float=sin(a)

			if motion==Score.Motion.SWAY:
				rz+=k*swing
			elif motion==Score.Motion.PULSE:
				scale_by*=1.+swing*k
			elif motion==Score.Motion.HALO:
				rz+=k*halo_sine+.17*(1.-grow)
				squash.y*=1.+swing*.105
			elif motion==Score.Motion.WING:
				ry+=phase*(1.386*(1.-grow)+k*(.48+.47*cos(time*c.speed)))
				rz+=phase*.07*sin(time*c.speed)
			elif motion==Score.Motion.TWINKLE:
				scale_by*=.04+.98*pow(.5+.5*swing,2.1)
				rz+=.45*a
				alt.x+=.053*cos(.7*a);alt.y+=.085*sin(.53*a)
			elif motion==Score.Motion.SWIM or motion==Score.Motion.BEE or motion==Score.Motion.FIREFLY or motion==Score.Motion.FLUTTER:
				var sgn:float=-1. if swing>0. else 1.
				var depth:float=k*.77
				alt.x+=k*cos(a)
				alt.z+=swing*depth
				alt.y+=.137*sin(2.*a)+.053*sin(3.58*a)
				rz+=.15*cos(3.*a)
				if motion==Score.Motion.SWIM or motion==Score.Motion.BEE:
					ry+=-a-PI*.5
					rz+=sgn*.188*cos(2.*a)
					if motion==Score.Motion.BEE:alt.y+=.042*sin(18.*time+phase)
				if motion==Score.Motion.FLUTTER or motion==Score.Motion.FIREFLY:
					squash.x*=.38+.65*abs(sin(11.*time+phase))
					rz+=.53*swing
					alt.y+=.064*sin(8.*time+phase)
			elif motion==Score.Motion.ROCK:
				alt.x+=k*cos(a);alt.y+=.256*swing+.263*cos(a);alt.z+=.74*swing
				ry+=1.55*a;rz+=a
			elif motion==Score.Motion.HONEY:
				var u:float=fposmod((t-delays[i])*rates[i]+phase,1.)
				var delta_x:float=.016*(sin(5.2*u+phase*7.+offset_key)-sin(phase*7.+offset_key))
				alt+=upright*Vector3(delta_x,-k*u*u,0)
				scale_by*=smooth_growth(minf(u/.15,(1.-u)/.23))
				squash.y*=.72+u*.81
			elif motion==Score.Motion.POP:
				scale_by*=1.+.16*sin(grow*PI)+k*swing*grow
		var turn:Basis=Basis(Vector3.BACK,rz) if rx==0. and ry==0. else Basis.from_euler(Vector3(rx,ry,rz))
		var b:Basis=turn*Basis.from_scale(squash*maxf(.0001,scale_by))
		if motion==Score.Motion.HONEY:b=upright*b
		var xf:Transform3D=Transform3D(b,alt-b*c.pivot)
		inv.set_instance_transform(n,legs[i]*xf)
