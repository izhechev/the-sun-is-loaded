shader_type spatial;
render_mode specular_schlick_ggx, cull_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// The bottom of the well: mud that has dried into plates. `flood` lets the water back in, first between the plates, then over them.
#include "res://floor.gdshaderinc"
uniform float flood = 0.;
uniform vec4 under = vec4(0.);
const vec3 MUD_A = vec3(.72,.34,.15);
const vec3 MUD_B = vec3(.86,.47,.22);
const vec3 MUD_C = vec3(.58,.25,.16);
const vec3 CRACK = vec3(.11,.022,.075);
const vec3 DEEP = vec3(.015,.26,.50);
const vec3 CLEAR = vec3(.06,.66,.74);
const vec2 PIT = vec2(0.,-2.5);

float soft_noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(dice(i),dice(i+vec2(1,0)),f.x),mix(dice(i+vec2(0,1)),dice(i+vec2(1)),f.x),f.y);
}
// Distance to the nearest crack, and the number of the plate.
vec2 plates(vec2 p) {
	vec2 cell = floor(p), f = fract(p);
	vec2 best = vec2(0.); vec2 id = vec2(0.); float near = 9.;
	for (int j=-1;j<=1;j++) { for (int i=-1;i<=1;i++) {
		vec2 g = vec2(float(i),float(j));
		vec2 o = .5+.36*(vec2(dice(cell+g),dice(cell+g+37.))*2.-1.);
		vec2 r = g+o-f;
		float d = dot(r,r);
		if (d < near) { near = d; best = r; id = cell+g; }
	} }
	float edge = 9.;
	for (int j=-2;j<=2;j++) { for (int i=-2;i<=2;i++) {
		vec2 g = vec2(float(i),float(j));
		vec2 o = .5+.36*(vec2(dice(cell+g),dice(cell+g+37.))*2.-1.);
		vec2 r = g+o-f;
		if (dot(r-best,r-best) > .0001) { edge = blob(edge,dot(.5*(best+r),normalize(r-best)),.10); }
	} }
	return vec2(edge,dice(id+5.));
}
void fragment() {
	vec2 q = world.xz;
	float hole = length(q-PIT);
	if (hole < 2.2 || length(q-vec2(0.,2.6)) > 9.2) { discard; }
	vec2 plate = plates(q*.86+3.);
	float d = plate.x*.95;
	vec3 tone = plate.y < .4 ? MUD_A : (plate.y < .75 ? MUD_B : MUD_C);
	tone *= .92+.12*soft_noise(q*2.6);
	// Damp near the pit, and in the corners.
	float damp = smoothstep(4.2,2.4,hole);
	tone = mix(tone,tone*vec3(.50,.42,.62),damp*.8);
	float dark = under.w*smoothstep(1.,.2,length(q-under.xy)/max(under.z,.01));
	tone *= mix(vec3(1.),vec3(.34,.26,.44),dark);
	// How deep a point lies under water.
	float bed = min(plate.x,.30)*1.5+soft_noise(q*.55+9.)*.42+soft_noise(q*1.7)*.12;
	float high = mix(-.10,1.35,flood);
	float deep = high-bed;
	float wet = smoothstep(-.01,.015+fwidth(deep),deep);
	float t = TIME;
	float swell = sin(q.x*.9+.6*sin(q.y*.7+t*.3)+t*.35)+sin(q.y*1.25+.7*sin(q.x*.8-t*.25)-t*.3);
	vec3 water = mix(CLEAR,DEEP,smoothstep(.05,1.05,deep))*(.94+.08*swell);
	water = mix(tone*vec3(.35,.60,.72),water,smoothstep(0.,.35,deep));
	vec2 g = q*vec2(.62,1.55)+vec2(.35*sin(q.y*.9+t*.4),t*.10);
	vec2 cell = floor(g); vec2 f = fract(g)-.5;
	float pick = dice(cell+2.);
	float bar = length(vec2(max(0.,abs(f.x)-.20*pick-.06),f.y*1.1))-.050-.03*pick;
	float soft = fwidth(q.y)*2.;
	water = mix(water,vec3(.80,1.05,1.),(1.-smoothstep(-soft*.4,.02+soft*.4,bar))*step(.40,pick)*(.60+.35*sin(t*.9+pick*40.))*smoothstep(.15,.6,deep));
	// A light line where the water ends.
	float shore = (1.-smoothstep(.012,.030+fwidth(deep),abs(deep-.02)))*wet;
	tone = mix(tone,water,wet);
	tone = mix(tone,vec3(.62,.98,.98),shore*.8);
	LAY(tone,mix(d,.4,wet),.17,mix(.55,.16,wet),mix(CRACK,tone,wet))
	EMISSION += tone*wet*.20;
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
#include "res://soft_light.gdshaderinc"
