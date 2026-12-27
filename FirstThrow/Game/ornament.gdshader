shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
#include "res://space.gdshaderinc"
// Every modelled surface in the rooms: smooth and clean like a toy, one clear colour with soft shade on it.
// Colour is stored as a square root, alpha is baked shade (Sculpt/kit.py).
#include "res://bubble.gdshaderinc"
uniform float metal = 0.;      // gold and iron: a brighter, tighter shine
uniform float rough = .6;
uniform float shine = .4;
uniform float gleam = 0.;      // the mirrored window
uniform float glow = 0.;
uniform float beat = 0.;
uniform float sway = 0.;
uniform float velvet = 0.;     // light along the outline
uniform float through = 0.;    // light from behind
uniform float night = 0.;
uniform vec3 night_low = vec3(.010,.006,.020);
uniform vec3 night_high = vec3(.30,.20,.44);
uniform mat3 dye = mat3(1.);   // turns every colour of the room
uniform float snow = 0.;       // lies on whatever faces up
uniform float arch = 0.;       // bends a long thing that lies along X: upward, in radians over a length of ten
uniform float trail = 0.;      // and sideways
uniform float straight = 0.;   // this much of it stays straight
varying vec3 world;

// Along the arc of a circle. `p` is the length along the bend and the height above it.
void bend(inout vec2 p, inout vec2 n, float k) {
	float x = p.x-straight;
	if (x > 0.) {
		float c = cos(k*x), s = sin(k*x);
		p = vec2(straight+s/k-p.y*s,(1.-c)/k+p.y*c);
		n = vec2(n.x*c-n.y*s,n.x*s+n.y*c);
	}
}

void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if (abs(arch) > .001) {
		vec2 p = VERTEX.xy, n = NORMAL.xy;
		bend(p,n,arch*.1);
		VERTEX.xy = p; NORMAL.xy = n;
	}
	if (abs(trail) > .001) {
		vec2 p = VERTEX.xz, n = NORMAL.xz;
		bend(p,n,trail*.1);
		VERTEX.xz = p; NORMAL.xz = n;
	}
	if (sway > 0.) {
		float t = TIME*1.15+world.x*1.3+world.z*.8;
		VERTEX.x += sway*.016*sin(t)*sin(world.y*.9+.3);
		VERTEX.z += sway*.009*cos(t*1.37);
	}
}

void fragment() {
	// Clamped: edges seen side-on can stretch painted colours past white and set off the glow.
	vec4 paint = clamp(COLOR,0.,1.);
	vec3 tone = paint.rgb*paint.rgb;
	float open = .34+.66*paint.a;
	vec3 n = normalize(NORMAL);
	vec3 up = normalize((INV_VIEW_MATRIX*vec4(n,0.)).xyz);
	if (night > 0.) {
		float value = clamp(dot(tone,vec3(.34,.54,.12))*1.35,0.,1.);
		tone = mix(tone,mix(night_low,night_high,value),night);
	}
	tone = max(dye*tone,vec3(0.));
	float cap = snow > 0. ? clamp(snow*max(smoothstep(.22,.42,up.y),.30*step(.001,through)),0.,1.) : 0.;
	tone = mix(tone,vec3(.80,.89,1.),cap);
	float edge = 1.-clamp(dot(n,VIEW),0.,1.);
	ALBEDO = tone;
	ROUGHNESS = mix(rough,.85,cap);
	SPECULAR = shine;
	AO = open;
	AO_LIGHT_AFFECT = .30;
	BACKLIGHT = tone*through;
	EMISSION = tone*open*(.07+.16*metal);
	EMISSION += tone*open*velvet*edge*edge*edge;
	EMISSION += tone*glow*(1.-cap)*(1.+beat*sin(TIME*2.4+world.x*2.+world.y*3.));
	EMISSION += mix(tone,vec3(1.),.45)*(gleam*(1.-cap)*window_light(n,VIEW)*(.4+.6*open)*(1.-night));
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
#include "res://soft_light.gdshaderinc"
