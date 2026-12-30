extends RefCounted
# Animation score in the climber's rest coordinates. Mirrors use reversed winding
# baked at import, because per-instance negative scale breaks backface culling.
enum Motion { STILL, BEE, BUBBLE, EMBER, FIREFLY, FLUTTER, HALO, HONEY, PLUME, POP, PULSE, ROCK, SWAY, SWIM, TWINKLE, WING }
class Cue:
	var shape:int
	var pivot:=Vector3.ZERO
	var pos:Vector3
	var start:float
	var span:float
	var scale:float
	var tilt:float
	var key:String
	var style:=""
	var motion:=Motion.STILL
	var amp:=0.
	var speed:=1.
	var offset:=0.
	var drift:=Vector3.ZERO
	var cut:=0.
	var rx:=0.
	var ry:=0.
	var squash:=Vector3.ONE
	var shift:=0.
	func act(kind:String,a=1.,v=1.,at=0.):
		style=kind;amp=a;speed=v;offset=at
		motion=Motion[kind.to_upper()]
		return self
	func pin(x,y,z=0.):
		pivot=Vector3(x,y,z)
		return self
	func enter(x,y,z=0.,turn=0.):
		drift=Vector3(x,y,z);shift=deg_to_rad(turn)
		return self
	func stop(t):
		cut=t
		return self
	func turn(x,y):
		rx=deg_to_rad(x);ry=deg_to_rad(y)
		return self
	func stretch(x,y,z=1.):
		squash=Vector3(x,y,z)
		return self
var tracks:Array=[]
func p(index:int,x:float,y:float,z:float,delay:=0.,span:=.4,size:=1.,roll:=0.,key:="chest")->Cue:
	var c=Cue.new()
	c.shape=index;c.pos=Vector3(x,y,z);c.start=delay;c.span=span;c.scale=size;c.tilt=deg_to_rad(roll);c.key=key
	tracks.append(c)
	return c
func twin(index,side):
	return index if side>0 else -index-1
func limb(arm,side):
	return arm+("_r" if side>0 else "_l")
func shimmer(index,n=10,delay=.55,radius=.66):
	for i in n:
		var a=i*2.39996
		p(index,cos(a)*radius*(.81+.22*sin(i*4.)),1.12+.9*sin(a),.41,delay+.071*i,.23,.59+.55*abs(cos(7*i))).act("twinkle",.48,4.+i*.17,a)
func plan(num:int):
	match num:
		1:  # Solar Regent
			for i in 16:
				var a=i*TAU/16.
				p(2,0,1.648,-.38,.15+.024*i,.56,1.22 if i%2==0 else .68,-rad_to_deg(a)).pin(0,-.439).act("halo",.12,.93,i*.5)
			p(0,0,1.962,.035,.49,.52,.94,0.,"head").pin(0,-.148,-.027).enter(0,.42,0,15)
			p(1,0,1.448,.341,.015,.47,1.12).enter(0,0,.54,-100)
			shimmer(3,11,.55,.71)
		2:  # Abyssal
			for side in [-1,1]:
				var up=limb("arm",side)+"_up"
				p(twin(0,side),side*.393,1.646,.022,.65+.07*side,.66,1.15,side*-19.,up).pin(0,-.126).act("sway",.056,2.8,side)
				p(twin(5,side),side*.544,1.593,.079,.86,.62,1.04,side*-29.,up).pin(0,-.092).act("sway",.12,2.6,side)
				p(4,side*.172,1.41+side*.072,.324,.69,.39,1.08,side*16.).enter(side*.66,.43,.21,155)
				p(5,side*.196,.57,.051,.16,.71,1.25,-27.*side,limb("leg",side)+"_up").pin(0,-.084)
			for i in 3:
				p(i%2+1,0,.71+.48*i,0,.50+.36*i,.44,1.31 if i==1 else 1.1).act("swim",.83-.07*i,2.22-.24*i,3.26*i+.4)
			for i in 12:p(3,(-1 if i%2 else 1)*(.49+.17*sin(7*i)),.22,.32,.21+.099*i,.23,.44+.52*abs(cos(i*11))).act("bubble",1.98,.46+.097*(i%3),i*.151)
		5:  # Dragonhide
			for side in [-1,1]:
				p(twin(0,side),.084*side,1.91,.068,.15,.58,1.12,-side*20.,"head").pin(-side*.033,-.134)
				p(twin(1,side),side*.157,1.506,-.16,.38+.06*side,.73,1.18,side*7.).pin(-.413*side,-.134,.061).act("wing",.42,2.65,side)
				for j in 3:
					p(2,side*(.338+.08*j),1.626,.054,.4+.09*j,.37,1.14-.15*j,-side*(15.+j*9),limb("arm",side)+"_up").pin(0,-.055)
			p(3,0,1.442,.347,.2,.4,1.24).enter(0,.72,0,180)
			for i in 11:
				p(4,(-1 if i%2 else 1)*(.41+.12*sin(7.*i)),.42+.61*abs(sin(i)),.36,.14+.124*i,.24,.5+.6*abs(sin(9*i))).act("ember",1.08,.71,i*.17)
		6:  # Midnight Bloom
			p(3,0,1.93,-.21,.45,.74,1.93,18.,"head").enter(.4,-.41,0,57).act("sway",.12,1.4)
			for side in [-1,1]:
				sprig(side,.238*side,.33,.142,.11+.071*side,.68,limb("leg",side)+"_lo")
				sprig(side,side*.72,1.583,.105,.41+.12*side,.72,limb("arm",side)+"_lo")
				sprig(side,.36*side,1.622,.135,.72+.048*side,1.18,limb("arm",side)+"_up")
				sprig(side,.16*side,1.29+side*.09,.298,.8+.08*side,.81,"chest")
			sprig(1,.103,1.955,.105,1.04,.7,"head")
			for i in 8:p(4,0,.33+.257*i,.06,.52+i*.14,.32,1.47).act("firefly",.58+.17*sin(i),1.73+.33*(i%3),2.41*i)
		9:  # Gravity Well
			p(0,0,1.41,.344,.01,.62,1.07,0.).act("sway",.135,1.9).enter(0,0,.41,121)
			for i in 11:
				var y=1.04 if i%2==0 else 1.35
				p(1+i%2,0,y,.04,.16+i*.068,.6,.78+.39*abs(sin(7.*i))).act("rock",.91+.10*cos(i),1.93 if i%2==0 else -1.47,PI*2.*i/11.).enter(0,0,.08)
			shimmer(3,9,.6,.94)
		10:  # Hive Mind
			for side in [-1,1]:
				for i in 5:
					var xx=side*(.322+.126*(i%2));var yy=1.37+.148*(i/2)+.073*(i%2)
					p(i%2,xx,yy,-.18,.31+.093*i,.32,1.12).enter(side*.69,.28,0,90.*side)
					if i%2==0:p(2,xx,yy-.075,.0,.63+.06*i,.51,1.07).act("honey",.76,.63,i*.133+.5*side)
				p(twin(4,side),.08*side,1.956,.076,.46,.41,1.25,-15.*side,"head").pin(0,-.074).act("sway",.15,4.,side)
			for i in 5:p(3,0,1.13+.225*i,.031,.35+.18*i,.45,1.21).act("bee",.69+.145*cos(i),2.12+i*.23,i*2.82)

		12:  # Kintsugi
			p(2,0,1.448,.326,.41,.47,.95).enter(0,.69,.27,147.)
			for side in [-1,1]:
				for i in 7:
					var h=.19+.23*i
					var who=limb("leg",side)+"_lo" if i<2 else (limb("leg",side)+"_up" if i<=3 else ("navel" if i==4 else "chest"))
					p(i%2,side*(.245-.016*i),h,.07,.13+.072*i+.06*side,.63,1.01+.28*sin(5*i),side*45.,who).enter((.64+.32*sin(7*i))*side,.48*cos(i*7),.41,257.*side).stop(.86+.072*i+.06*side)
			shimmer(3,10,.87,.48)
		13:  # Monarch
			for side in [-1,1]:
				p(twin(0,side),.108*side,1.396,-.23,.18+.041*side,.94,1.18,-side*11.).pin(-.394*side,-.46,0).act("wing",.62,3.31,side)
				p(twin(1,side),.152*side,1.38,-.227,.35+.033*side,.77,1.25,side*7.).pin(-.315*side,.289,0).act("wing",.61,3.31,side)
				p(twin(2,side),.07*side,1.942,.076,.53,.38,1.18,-side*11.,"head").pin(0,-.095).act("sway",.081,4.,side)
			for j in 5:p(3,0,.8+.258*j,.06,.68+.092*j,.42,.93+.21*cos(j)).act("flutter",.715+.133*sin(18*j),1.85-.17*j,j*2.42)
			shimmer(4,8,.63,1.04)
		14:  # Pow
			# The backing and the relief share the same spring so the text never separates.
			p(0,0,1.412,.371,.137,.35,1.16,7.).act("pop",.065,5.)
			p(1,0,1.412,.458,.137,.35,1.16,7.).act("pop",.065,5.)
			for i in 16:
				var a=TAU*i/16.
				p(3,.76*cos(a),1.37+.76*sin(a),-.238,.03+.045*(i%3),.48,1.81 if i%2==0 else .96,rad_to_deg(a)).enter(-.72*cos(a),-.72*sin(a)).stop(.82+.05*(i%4))
			for i in 7:
				var a=TAU*i/7.+.18
				p(2,.72*cos(a),1.412+.70*sin(a),.195,.25+.06*i,.36,1.28+.69*sin(4*i),rad_to_deg(a)).act("twinkle",.31,4.,a)
		18:  # Disco Fever
			p(2,0,1.501,.36,.49,.36,1.247).act("sway",.24,3.81).pin(0,.083)
			for j in 6:p(0,0,.41+.187*j,.0,.135+.132*j,.431,.35+.186*cos(j*7)).act("rock",.6+.26*sin(j*3.8),2.29+j*.19,j*3.7)
			shimmer(1,13,.41,.86)
		20:  # Phoenix King
			for side in [-1,1]:
				for j in 9:
					var n=0 if j<5 else (1 if j<8 else 2)
					var reach=[.78,.59,.42][n]
					p(twin(n,side),side*(.156+.031*j),1.405-.033*j,-.331+j*.026,.12+.069*j+.042*side,.557,1.279-.04*j,-side*(21.+13.4*j)).pin(0,-.479*reach).act("plume",.13,2.97,side)
				for j in 2:p(twin(j+1,side),side*(.034+.043*j),1.934,.03,.72+j*.083,.589,.507,-side*(16.+19.*j),"head").pin(0,-[.269,.187][j]).act("sway",.074,2.91,side)
			p(3,0,1.463,.347,.36,.366,1.16).enter(0,.58,.12,123)
			for i in 13:p(4,(-1 if i%2 else 1)*(.41+.498*abs(cos(7.*i))),.34+.31*abs(sin(i)),.24,.097*i,.26,.88+.35*sin(i*7.)).act("ember",1.54,.727,i*.17)
	return tracks

func sprig(side,x,y,z,t,k,slot):
	p(2,x,y,z,t-.13,.514,k,-51.*side,slot).pin(0,-.089)
	p(2,x,y,z,t-.088,.45,k*.777,29.*side,slot).pin(0,-.079)
	p(1,x+.084*side,y+.046,z+.041,t+.14,.31,k,-17.,slot).enter(0,.01,0,78.)
	p(0,x,y,z+.06,t,.495,k,15.*side,slot).enter(0,0,0,89.).act("pulse",.048,2.83,side)
