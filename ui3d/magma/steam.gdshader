shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform sampler2D atlas:source_color,filter_nearest;
uniform vec2 swatch;
instance uniform float steam_age=0.0;
varying float opacity;
void vertex(){
 float t=steam_age+INSTANCE_CUSTOM.r*4.0;
 float phase=fract(t/(2.8+INSTANCE_CUSTOM.g));
 float cycle=floor(t/(2.8+INSTANCE_CUSTOM.g));
 float turn=INSTANCE_CUSTOM.b*6.283+cycle*2.4;
 vec3 center=MODEL_MATRIX[3].xyz;
 center+=vec3(sin(turn+phase*2.0)*.055*phase,phase*.32,cos(turn)*.035*phase);
 float size=.075+phase*.14;
 MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz*size,0),vec4(INV_VIEW_MATRIX[1].xyz*size*1.4,0),vec4(INV_VIEW_MATRIX[2].xyz,0),vec4(center,1));
 opacity=sin(phase*3.14159)*smoothstep(1.0,2.2,steam_age)*.18;
}
void fragment(){
 vec2 p=UV*2.0-1.0;
 float soft=pow(max(0.0,1.0-dot(p,p)),3.0);
 ALBEDO=texture(atlas,swatch).rgb;ALPHA=soft*opacity;
}
