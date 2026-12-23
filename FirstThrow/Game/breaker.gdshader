shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_prepass_alpha;
varying float ridge;
void vertex(){
	float x=VERTEX.x;
	float u=UV.y;
	ridge=sin(7.*x+TIME*4.)*.52+sin(11.*x-TIME*3.)*.28+sin(23.*x+TIME)*.2;
	VERTEX.y=.045+(.48+.09*ridge)*pow(sin(u*3.141592*.84),2.);
	VERTEX.z+=.08*ridge+.19*sin(u*6.28);
}
void fragment(){
	float u=UV.y;
	float foam=smoothstep(.57,.78,u+.125*ridge+.04*sin(UV.x*205.+TIME*8.));
	vec3 col=mix(vec3(.006,.16,.51),vec3(.01,1.25,1.18),u);
	col+=vec3(.12,.49,.5)*pow(abs(sin(u*11.+ridge+TIME*3.)),8.);
	ALBEDO=mix(col,vec3(1.75,2.,1.9),foam);
	ALPHA=smoothstep(0.,.26,u)*.94;
}
