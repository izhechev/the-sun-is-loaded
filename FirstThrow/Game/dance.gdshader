shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled,fog_disabled;
#include "res://space.gdshaderinc"
// A dance floor of glass tiles in four rows that run toward you. Some rows fill up with light, and burn when they are full.
uniform float square = .8;
uniform vec4 on = vec4(0.);      // the rows that are filling up
uniform float much = 0.;
uniform vec4 burnt = vec4(0.);   // the ones that burn right now
uniform float flash = 0.;
uniform float shown = 1.;
varying vec3 spot;
void vertex() { spot = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float pick(vec4 v, float k) { return k < .5 ? v.x : (k < 1.5 ? v.y : (k < 2.5 ? v.z : v.w)); }
void fragment() {
	vec2 p = vec2(spot.x/square+2.,spot.z/square);
	vec2 cell = floor(p);
	vec2 f = fract(p)-.5;
	float box = length(max(abs(f)-.35,0.))-.10;
	float soft = clamp(fwidth(p.x)+fwidth(p.y),.006,.10);
	float tile = 1.-smoothstep(-soft,soft,box);
	float rim = 1.-smoothstep(.010,.030+soft,abs(box+.035));
	float mine = pick(on,cell.x);
	float hot = pick(burnt,cell.x)*flash;
	float grown = 1.-smoothstep(much*.56-.03,much*.56+.03,max(abs(f.x),abs(f.y)));
	// Every tile of a lit row has a red of its own.
	float tint = fract(sin(dot(cell,vec2(12.98,78.23)))*43758.5);
	vec3 tone = mix(vec3(.95,.03,.16),vec3(1.10,.10,.55),tint);
	vec3 c = mix(vec3(.05,.05,.24)*(.8+.5*tint),tone*(.50+.95*grown),mine*smoothstep(0.,.10,much));
	c = mix(c,mix(vec3(.24,.34,1.05),vec3(1.7,1.05,.95),mine),rim*.9);
	c = mix(c,vec3(2.4,1.75,1.05),hot);
	float a = tile*mix(.62,.88,mine);
	a *= smoothstep(1.66,1.58,abs(spot.x))*smoothstep(-1.25,-.7,spot.z)*smoothstep(10.5,9.6,spot.z);
	ALBEDO = to_screen(c);
	ALPHA = clamp(a*shown,0.,1.);
}
