extends Node3D
## Twenty-one launches in each third of the play field. One MultiMesh per prop.
const Frame=preload("res://ui3d/common_effects/launch_frame.gd")
const ORIGIN=Vector3(0,.4,-5.)
const HIDDEN=Transform3D(Basis(Vector3.ZERO,Vector3.ZERO,Vector3.ZERO),Vector3.ZERO)
const ROWS:=21
const LIFE:=2.65
const DRAG:=.58
const GRAVITY:=3.1
var age:float=0.
var bins:Array[MultiMesh]=[]
var start:Array[Transform3D]=[]
var velo:PackedVector3Array
var offsets:PackedFloat32Array
var spins:PackedVector3Array
var rates:PackedFloat32Array
var shape:PackedInt32Array
var slot:PackedInt32Array
var seed_value:int
# Measured match-camera silhouettes, normalized to the shipped Pickles burst.
const VISUAL_SCALE={
	"t01":0.694,"t02":0.622,"t03":0.633,"t04":0.743,"t05":0.657,"t06":0.658,
	"t08":0.74,"t09":0.774,"t11":0.616,
	"t13":0.621,"t14":0.618,"t15":0.646,"t17":0.582,
	"t19":0.844,"t20":0.627,"t21":0.624,"t22":0.618,"t23":0.798,"t24":0.68,
	"t25":0.728,"t27":0.608,"t29":0.786,"t30":0.63
}

static func quota(spec:Array)->Array:
	var total:=0.
	var q=[]
	for p in spec:total+=float(p.weight)
	var tally=[]
	for p in spec:
		q.append(tally.size())
		tally.append(1)
	while q.size()<ROWS:
		var best:=0
		var high:=-1e8
		for j in spec.size():
			var need:float=float(spec[j].weight)*ROWS/total-tally[j]
			if need>high:high=need;best=j
		tally[best]+=1
		q.append(best)
	return q

func begin(data:Dictionary,rand_seed:int=0):
	var rng:=RandomNumberGenerator.new()
	if rand_seed==0:rng.randomize()
	else:rng.seed=rand_seed
	seed_value=rng.seed
	var pieces:Array=data.info.pieces
	var adjust:float=VISUAL_SCALE.get(data.info.id,1.0)
	var lean:=rng.randf_range(-.2,.2)
	var lift:=rng.randf_range(.94,1.06)
	var spread:=rng.randf_range(.94,1.06)
	set_meta("burst_profile",[lean,lift,spread,seed_value])
	var choices:Array=data.quota.duplicate()
	var portions:Array=[]
	var shift=0
	if data.has("layouts"):
		portions=data.layouts[0 if posmod(seed_value,10)<int(data.info.cutoff) else 1]
		shift=posmod(seed_value/10,3)
	var counts:=PackedInt32Array()
	counts.resize(pieces.size())
	var mean:=0.
	for region in 3:
		if not portions.is_empty():choices=portions[(region+shift)%3].duplicate()
		for i in range(choices.size()-1,0,-1):
			var j:=rng.randi_range(0,i)
			var old:int=choices[i]
			choices[i]=choices[j];choices[j]=old
		for i in ROWS:
			var kind:int=choices[i]
			shape.append(kind);slot.append(counts[kind]);counts[kind]+=1
			var x:=rng.randf_range(-.25,.25)
			mean+=x
			var initial:=Vector3(rng.randf_range(-.8,.8),rng.randf_range(-.8,.8),rng.randf_range(-PI,PI))
			var size:float=[.85,1.00,1.15][i%3]*adjust*rng.randf_range(.95,1.05)
			start.append(Transform3D(Basis.from_euler(initial).scaled(Vector3.ONE*size),Vector3(x,0,0)))
			var lane:=region*4+(i+region)%4
			var layer:=i/4
			var vx:=lerpf(-3.8,3.8,(lane+rng.randf_range(.1,.9))/12.)*spread+lean
			var vy:=lerpf(.8,6.5,(layer+rng.randf_range(.1,.9))/6.)*lift
			velo.append(Vector3(vx,vy,rng.randf_range(-.18,.18)))
			var w:=Vector3(rng.randf_range(-5,5),rng.randf_range(-5,5),rng.randf_range(-6,6))
			spins.append(w.normalized() if w.length_squared()>.001 else Vector3.RIGHT)
			rates.append(w.length())
			offsets.append(rng.randf_range(0,.24))
	for i in start.size():start[i].origin.x-=mean/start.size()
	# Keep the same launch, velocities, spin and 21-per-third recipe. Of
	# two randomly assigned props, the larger one favors the wider trajectory.
	# Precomputed bounding-box surface area keeps this out of the frame loop.
	var area:PackedFloat32Array=data.area
	# Region 1 offsets its lane by one, so each group maps to lanes 5, 6, 7, 4.
	# Its first two arcs pass closest to the face. Keep the high outlier random.
	for n in 5:
		var left:=ROWS+4*n
		for a in 2:
			var lead:=left+a
			var alt:=left+2+int((seed_value+n+a)&1)
			if area[shape[lead]]>area[shape[alt]]:
				var token:=shape[lead]
				shape[lead]=shape[alt];shape[alt]=token
				token=slot[lead]
				slot[lead]=slot[alt];slot[alt]=token
			if a==0 and n%3==1:continue
			if start[lead].basis.x.length_squared()>start[alt].basis.x.length_squared():
				var swap:=start[lead].basis
				start[lead].basis=start[alt].basis
				start[alt].basis=swap
	for k in pieces.size():
		var node:=MultiMeshInstance3D.new()
		node.name="Toss_%d"%k
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.material_override=CelPass.one()
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=data.meshes[k]
		mm.instance_count=counts[k]
		mm.custom_aabb=AABB(Vector3(-6.7,-7.,-1.0),Vector3(13.4,13.,2.0))
		node.multimesh=mm
		node.position=ORIGIN
		bins.append(mm)
		add_child(node)
	Frame.align(self,ORIGIN.y)
	tick(0.)
	return self

func _process(delta:float):
	tick(age+delta)
	if age>=LIFE+.24:queue_free()

func tick(time:float):
	age=time
	for i in shape.size():
		var t:=time-offsets[i]
		if t<=0. or t>=LIFE:
			bins[shape[i]].set_instance_transform(slot[i],HIDDEN)
			continue
		# Closed form of the Pickles gravity and drag, independent of display FPS.
		var flight:float=(1.-exp(-DRAG*t))/DRAG
		var pos:=start[i].origin+velo[i]*flight
		pos.y-=(t-flight)*GRAVITY/DRAG
		var b:=start[i].basis*Basis(spins[i],rates[i]*t)
		if t>LIFE-.22:b=b.scaled(Vector3.ONE*((LIFE-t)/.22))
		bins[shape[i]].set_instance_transform(slot[i],Transform3D(b,pos))
