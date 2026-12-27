shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// Panes looking out over a sleeping toy town.
varying vec3 world;
float dice(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment() {
	vec3 d = normalize(world-CAMERA_POSITION_WORLD);
	vec2 q = d.xy/max(.2,abs(d.z));
	float soft = fwidth(q.x)*1.5+.001;
	vec3 tone = mix(vec3(.28,.14,.60),vec3(.050,.050,.34),smoothstep(-.05,.62,q.y));
	vec2 st = q*13.; vec2 id = floor(st);
	float much = dice(id);
	tone = mix(tone,vec3(1.,.95,1.2),smoothstep(.10*much+soft*8.,.07*much,length(fract(st)-.2-.6*vec2(dice(id+3.),dice(id+7.))))*step(.62,much)*smoothstep(.10,.25,q.y));
	float moon = length(q-vec2(.42,.46));
	tone += vec3(.10,.09,.16)*(smoothstep(.150,.150-soft,moon)+smoothstep(.115,.115-soft,moon));
	tone = mix(tone,vec3(1.35,1.22,.86),smoothstep(.080,.080-soft,moon));
	// Two rows of round houses with a light on here and there.
	for (int i=0;i<2;i++) {
		float k = float(i);
		float wide = .15+.07*k;
		float s = q.x/wide+3.7*k; float house = floor(s); float x = (fract(s)-.5)*wide;
		float high = .10-.13*k+.09*dice(vec2(house,k+2.));
		float roof = high+wide*.42*sqrt(max(0.,1.-pow(x/(wide*.47),2.)));
		float in_ = min(roof-q.y,wide*.47-abs(x));
		vec3 wall = mix(vec3(.20,.12,.52),vec3(.38,.16,.56),dice(vec2(house,k+5.)))*mix(1.,.62,k);
		tone = mix(tone,wall,smoothstep(0.,soft,in_));
		vec2 w = vec2(abs(x)-wide*.17,q.y-high+wide*.22);
		float pane = wide*.095-length(max(abs(w)-wide*.03,0.));
		tone = mix(tone,vec3(1.45,.95,.32),smoothstep(0.,soft,pane)*step(.45,dice(vec2(house+step(0.,x)*31.,k+9.)))*step(0.,in_));
	}
	ALBEDO = tone;
	ALBEDO = to_screen(ALBEDO);
}
