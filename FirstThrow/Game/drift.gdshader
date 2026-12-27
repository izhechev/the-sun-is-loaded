shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// A cloud of small things that all move on their own: petals, sky lanterns, embers, bubbles.
// Each copy finds its own path from its number, so the whole cloud is one draw call.
uniform vec3 span = vec3(16.,7.,16.);   // the box they live in
uniform vec3 wind = vec3(.2,-.35,.05);
uniform vec3 stray = vec3(.5,.1,.5);
uniform float spin = 1.;
uniform float least = .6;
uniform float power = 1.;
uniform vec3 tint = vec3(1.);
uniform bool upright = false;
uniform bool facing = false;
uniform bool petal = false;   // cut each card into a petal
uniform bool bubble = false;  // draw each copy as a thin ring of light
varying float fade;
varying vec3 shade;
float dice(float n) { return fract(sin(n*91.345)*47453.5453); }
void vertex() {
	float id = float(INSTANCE_ID)+1.;
	float t = TIME*(.75+.5*dice(id+.7));
	vec3 at = vec3(dice(id),dice(id+.31),dice(id+.63))*span+wind*t;
	at = mod(at,span);
	// Fade in and out at the ends of the box, never pop.
	vec3 edge = min(at,span-at)/span;
	fade = smoothstep(0.,.10,min(min(edge.x,edge.z)*2.,edge.y));
	at += stray*vec3(sin(t*.9+id),sin(t*1.3+id*2.),cos(t*.7+id*3.));
	// Nothing drifts right into your face.
	float gap = length((MODEL_MATRIX*vec4(at,1.)).xyz-CAMERA_POSITION_WORLD);
	float size = mix(least,1.,dice(id+.17))*fade*smoothstep(.7,1.9,gap);
	float a = upright ? .10*sin(t*1.1+id) : t*spin*(dice(id+.5)-.5)*4.+id;
	float b = upright ? 0. : t*spin*(dice(id+.9)-.5)*3.+id*2.;
	mat3 turn = mat3(vec3(cos(a),sin(a),0.),vec3(-sin(a),cos(a),0.),vec3(0.,0.,1.))*mat3(vec3(cos(b),0.,-sin(b)),vec3(0.,1.,0.),vec3(sin(b),0.,cos(b)));
	vec3 v = turn*VERTEX*size;
	if (facing) {
		MODELVIEW_MATRIX = VIEW_MATRIX;
		VERTEX = (MODEL_MATRIX*vec4(at,1.)).xyz+(INV_VIEW_MATRIX*vec4(VERTEX*size,0.)).xyz;
	} else {
		VERTEX = v+at;
	}
	NORMAL = turn*NORMAL;
	shade = COLOR.rgb*COLOR.rgb;
}
void fragment() {
	float light = .62+.38*abs(NORMAL.z);
	ALBEDO = clamp(shade,0.,1.)*tint*power*light;
	if (petal) {
		vec2 p = UV*2.-1.;
		float wide = .86*pow(max(0.,1.-p.x*p.x),.55)*(.72+.28*p.x);
		if (abs(p.y) > wide || (p.x > .74 && abs(p.y) < (p.x-.74)*.7)) { discard; }
		ALBEDO *= mix(vec3(1.),vec3(1.25,1.7,1.45),smoothstep(-.6,1.,p.x));
	} else if (bubble) {
		vec2 p = UV*2.-1.;
		float r = length(p);
		float rim = smoothstep(.62,.90,r);
		float spot = smoothstep(.24,.12,length(p-vec2(-.34,-.38)));
		if (r > 1. || max(rim,spot) < .35) { discard; }
		ALBEDO = tint*power*max(rim*.65,spot*1.4);
	} else if (facing) {
		if (length(UV*2.-1.) > 1.) { discard; }
	}
	ALBEDO = to_screen(ALBEDO);
}
