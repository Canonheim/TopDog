shader_type spatial;
// Opaque, depth-writing surface. Same diffuse ramp, atlas and pre-transparent outline
// as the character. One shader across the whole collection. Palettes are baked UVs.
#include "res://shaders/cel/includes/base-cel-shader.gdshaderinc"
uniform sampler2D sheet:source_color, filter_nearest,repeat_disable;
uniform vec2 cells[6];
uniform float age=0.0;
uniform float variation=0.0;
uniform int style;
varying vec3 rest;
void vertex() {
 rest=vec3(-VERTEX.x,VERTEX.y,-VERTEX.z);
}
float hash2(vec2 p){
 vec3 p3=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
 p3+=dot(p3,p3.yzx+33.33);
 return fract((p3.x+p3.y)*p3.z);
}
float track(float v,float w){
 float f=clamp(fwidth(v)*.55,.001,.08);
 return 1.0-smoothstep(w-f,w+f,abs(v));
}
float hoops(float a,float r){return track(fract(a+.5)-.5,r);}
vec2 hexcell(vec2 p){
 vec2 g=vec2(1.,1.7320508);
 vec2 a=mod(p,g)-.5*g;
 vec2 b=mod(p-.5*g,g)-.5*g;
 return dot(a,a)<dot(b,b)?a:b;
}
vec2 ceramic(vec2 uv){
 vec2 base=floor(uv); vec2 nearest=vec2(4.);
 float fst=8.,snd=8.;
 for(int j=-1;j<=1;j++){
  for(int i=-1;i<=1;i++){
   vec2 id=base+vec2(float(i),float(j));
   vec2 n=id+vec2(.20)+.60*vec2(hash2(id),hash2(id+vec2(2.1)));
   float d=length(uv-n);
   if(d<fst){snd=fst;fst=d;nearest=id;}
   else{snd=min(d,snd);}
  }
 }
 return vec2(snd-fst,hash2(nearest));
}
void fragment(){
 vec3 coat=texture(sheet,UV).rgb;
 vec3 a=texture(sheet,cells[0]).rgb;
 vec3 b=texture(sheet,cells[1]).rgb;
 vec3 c=texture(sheet,cells[2]).rgb;
 vec3 d=texture(sheet,cells[3]).rgb;
 vec3 e=texture(sheet,cells[4]).rgb;
 vec3 f=texture(sheet,cells[5]).rgb;
 float seed=variation;
 vec3 p=rest;
 vec2 q=vec2(p.x+.35*p.z,p.y-.4*p.z);
 vec2 s=vec2(abs(p.x),p.y);
 float t=age;
 float grain=.5*sin(q.x*11.+sin(q.y*7.+seed))+.5*sin(19.*q.y+13.*p.z+seed);
 float r=length(p.xy-vec2(0.,1.44));
 float cool=clamp((1.0-dot(NORMAL,VIEW))*.92,0.,1.);
 float rim=smoothstep(.47,.82,cool);
 float front=1.-smoothstep(.05,.19,abs(p.x));
 float angle=atan(p.y-1.44,abs(p.x)+.001);
 float phase=(2.-p.y)*.48;
 float roll=.5+.5*sin(q.x*9.-q.y*13.+seed);
 float shine=0.;
 vec3 paint=b;
 if(style==1){
  phase=.59*r+.035*grain;
  float sun=step(.0,sin(15.*angle+3.1*r));
  paint=mix(mix(b,c,sun*.59),a,smoothstep(.20,.54,r));
  paint=mix(paint,d,hoops(4.3*r,.063));
  paint=mix(paint,e,rim*.8);
  shine=track(r-(t-.4)*1.55,.042);
 }else if(style==2){
  phase=.49*p.y+.11*grain;
  float ripple=sin(24.*q.y+2.*sin(15.*q.x+.8*t)+.55*sin(33.*q.x-2.*t));
  paint=mix(a,b,.24+.48*roll+.2*grain);
  paint=mix(paint,c,smoothstep(.05,.95,ripple)*.68);
  paint=mix(paint,d,track(ripple-.85,.086)*.86);paint=mix(paint,e,rim*.65);
 }else if(style==5){
  phase=.46*(2.-p.y)+.20*abs(p.x)+.067*grain;
  vec2 g=vec2(q.x*11.,q.y*13.);
  vec2 uv=vec2(fract(g.x+.5*floor(g.y))-.5,fract(g.y));
  float arc=uv.y-.6*pow(uv.x,2.)*3.;
  float seam=hoops(arc,.067);
  paint=mix(b*.58,c*.80,.17+.68*roll);
  paint=mix(paint,a,seam);
  paint=mix(paint,d,hoops(arc-.123,.045)*.69);
  paint=mix(paint,e,step(.5,rim)*.62);
 }else if(style==6){
  phase=.44*p.y+.11*cos(17.*s.x-3.*s.y+seed)+.12*grain;
  float tendril=abs(sin((q.x+sin(q.y*8.+seed)*.07)*22.));
  paint=mix(a,b,.65*roll+.2);
  paint=mix(paint,c,track(tendril,.085));
  paint=mix(paint,d,rim*.81);
  paint=mix(paint,e,smoothstep(.969,1.,sin(q.x*71.)*cos(q.y*55.)));
 }else if(style==9){
  phase=.5*r+.12*grain;
  vec2 star_uv=q*22.+seed;
  float star=step(.837,hash2(floor(star_uv)))*(1.-smoothstep(.036,.135,length(fract(star_uv)-.5)));
  paint=mix(a,b,.41+.39*roll+.20*grain);paint=mix(paint,c,.49*hoops(q.x+q.y*1.8+.16*sin(12.*q.y+t),.149));
  paint=mix(paint,d,star);paint=mix(paint,e,rim);
 }else if(style==10){
  vec2 uv=hexcell(q*11.);
  phase=floor(r*11.)*.047+hash2(floor(q*8.+seed))*.18;
  float h=max(dot(abs(uv),vec2(.5,.866025)),abs(uv.x));
  paint=mix(a,b,smoothstep(.04,.49,h));
  paint=mix(paint,d,track(h-.451,.034));
  paint=mix(paint,c,smoothstep(.475,.496,h));
  paint=mix(paint,e,.48*rim);
 }else if(style==12){
  vec2 cell=ceramic(q*5.15+vec2(variation,0.));
  phase=.12+cell.y*.6+r*.17;
  paint=mix(a,b,.22+.72*cell.y);
  paint=mix(paint,c,hoops(.93*length(vec2(q.x+q.y*.5,q.y)*4.),.082)*.94);
  paint=mix(paint,e,1.-smoothstep(.069,.098,cell.x));
  paint=mix(paint,d,1.-smoothstep(.036,.061,cell.x));
  shine=track(r-(t-1.2)*2.1,.055);
 }else if(style==13){
  phase=.34*r+s.x*.34+.08*grain;
  float vein=max(hoops(2.88*r,.046),hoops(angle*1.92+r*.25,.043));
  paint=mix(b,c,roll);
  paint=mix(paint,a,vein);
  paint=mix(paint,a,smoothstep(.28,.54,cool));
  paint=mix(paint,d,rim*step(.36,sin(p.y*66.)));
 }else if(style==14){
  phase=.54*r;
  vec2 grid=fract(vec2(q.x+q.y,q.y-q.x)*24.)-.5;
  paint=mix(b,c,step(.5,fract((p.y+.45*s.x)*2.)));
  paint=mix(paint,d,step(.0,sin(12.*angle))*smoothstep(.19,.79,r)*.45);
  paint=mix(paint,a,(1.-smoothstep(.114,.227,length(grid)))*.83);
  paint=mix(paint,e,rim);
 }else if(style==18){
  vec2 tile=q*15.;
  float rnd=hash2(floor(tile)+seed);
  phase=.47*r+rnd*.32;
  float light=.5+.5*sin(t*3.+5.*rnd+.8*floor(tile.x));
  paint=mix(a,b,smoothstep(.0,.49,rnd));
  paint=mix(paint,c,smoothstep(.5,.95,rnd));
  paint=mix(paint,d,pow(light,5.)*.74);
  paint=mix(paint,e,max(hoops(tile.x,.044),hoops(tile.y,.044)));
 }else{
  phase=.46*p.y-.12*abs(p.x)+.096*grain;
  float flame=sin(p.y*8.+4.*sin((s.x+.15*p.z)*24.+p.y*7.+seed)+.6*sin(t*2.));
  paint=mix(a,b,.34+.31*roll+.26*grain);
  paint=mix(paint,c,smoothstep(.11,.85,flame));
  paint=mix(paint,d,track(flame-.864,.044));paint=mix(paint,e,rim*.76);
 }
 float duration=style==14?.61:1.24;
 float boundary=clamp(phase,.015,1.12)-t/duration;
 float cover=1.0-smoothstep(-.059,.0,boundary);
 // The original head uses warm dark swatches for brow, eyes, hair and moustache.
 float eyes=1.-smoothstep(.14,.21,max(coat.r,max(coat.g,coat.b)));
 // Leave room for the stage lights. Preserve the hand-painted muscle shading and suit.
 float value=dot(paint,vec3(.27,.63,.10));
 paint*=mix(1.05,.70,smoothstep(.18,.68,value));
 paint*=.89+.11*smoothstep(.25,.59,coat.r);
 float relief=.74+.26*smoothstep(-.55,.75,dot(normalize(NORMAL),normalize(vec3(-.72,.65,.5))));
 paint*=relief;
 // Preserve midtone detail in dark costumes against the outline pass.
 if(style==6||style==9){
   paint+=.19*b*(1.0-smoothstep(.07,.23,value))*(.38+.62*relief);
 }
 float face=(1.-smoothstep(.137,.166,abs(p.x)))*smoothstep(1.699,1.76,p.y);
 if(face>0.) {
  vec3 features=mix(b,coat,.49);
  if(style==6||style==9) features=mix(mix(b,coat,.74),coat,.33);
  paint=mix(paint,features*.83,face*.89);
 }

 if(p.y>1.63&&abs(p.x)<.23)paint=mix(paint,coat*.72,eyes*.999);
 if(p.y<1.12&&p.y>.76)paint=mix(paint,paint*.37,eyes*.81);
 float edge=track(boundary+.022,.025)*smoothstep(.02,.07,t);
 ALBEDO=mix(coat,paint,cover);
 ALBEDO=mix(ALBEDO,f,max(edge*.77,shine*.76*cover));
 SPECULAR=0.;METALLIC=0.;ROUGHNESS=1.;
}
void light(){
 DIFFUSE_LIGHT+=diffuse_light(ALBEDO,LIGHT_COLOR,LIGHT,NORMAL,ATTENUATION);
}
