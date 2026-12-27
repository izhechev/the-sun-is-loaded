shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// Bright water with a few fat glints on it. In winter it is ice under round heaps of snow.
uniform float ice = 0.;
uniform mat3 dye = mat3(1.);
varying vec3 p;

void vertex() { p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment() {
	vec2 q = p.xz;
	float t = TIME;
	float swell = sin(q.x*.9+.6*sin(q.y*.7+t*.3)+t*.35)+sin(q.y*1.25+.7*sin(q.x*.8-t*.25)-t*.3);
	vec3 water = mix(vec3(.030,.42,.55),vec3(.10,.70,.76),smoothstep(-1.4,1.5,swell));
	// Darker under the path, lighter toward the shore.
	float shore = max(abs(q.x)-3.6,-q.y-2.8);
	water *= mix(.62,1.,smoothstep(-.1,.9,shore));
	float soft = fwidth(q.y)*2.;
	vec2 g = q*vec2(.62,1.55)+vec2(.35*sin(q.y*.9+t*.4),t*.10);
	vec2 cell = floor(g); vec2 f = fract(g)-.5;
	float pick = fract(sin(dot(cell,vec2(12.98,78.23)))*4375.5);
	float bar = length(vec2(max(0.,abs(f.x)-.20*pick-.06),f.y*1.1))-.050-.03*pick;
	water = mix(water,vec3(.72,1.,.98),(1.-smoothstep(-soft*.4,.02+soft*.4,bar))*step(.45,pick)*(.55+.35*sin(t*.9+pick*40.)));
	vec3 tone = water;
	if (ice > 0.) {
		float heap = sin(q.x*.8+1.3*sin(q.y*.55))+sin(q.y*1.05+1.1*sin(q.x*.6+2.));
		vec3 frozen = mix(vec3(.36,.70,.92),vec3(.58,.86,1.),smoothstep(-.8,.6,heap));
		frozen = mix(frozen,vec3(.93,.97,1.),smoothstep(.62,.72,heap));
		frozen = mix(frozen,vec3(.80,.92,1.),(1.-smoothstep(.0,.04,bar))*step(.45,pick)*.8);
		tone = mix(tone,frozen,ice);
	}
	ALBEDO = max(dye*tone,vec3(0.));
	ALBEDO = to_screen(ALBEDO);
}
