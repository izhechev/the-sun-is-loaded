shader_type spatial;
render_mode unshaded, depth_prepass_alpha, shadows_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// A jellyfish like a glass bubble with light in it. The bell opens and closes, everything below it trails after.
#include "res://bubble.gdshaderinc"
uniform vec3 tint = vec3(.10,.75,1.);
uniform vec3 heart = vec3(1.,.95,.85);
uniform float power = 1.;
varying float beat;
varying vec3 own;
float dice(float n) { return fract(sin(n*91.345)*47453.5453); }
void vertex() {
	float id = dot(MODEL_MATRIX[3].xyz,vec3(1.7,3.1,2.3));
	float t = TIME*(.62+.25*dice(id))+id;
	beat = .5+.5*sin(t*2.);
	float low = smoothstep(.42,-.05,VERTEX.y);
	float hang = max(0.,-VERTEX.y-.02);
	VERTEX.xz *= 1.-.17*beat*low*smoothstep(1.2,.0,hang);
	VERTEX.y += .05*beat*(1.-low);
	VERTEX.x += hang*(.16*sin(t*1.1-hang*3.2)+.06*sin(t*2.3-hang*6.));
	VERTEX.z += hang*(.13*cos(t*.9-hang*2.8+1.));
	own = VERTEX;
	// It rises with every beat and sinks again.
	VERTEX.y += .28*sin(t*.41+id)+.05*sin(t*2.-.9);
	VERTEX.x += .22*sin(t*.23+id*2.);
}
void fragment() {
	float paint = clamp(COLOR.r,0.,1.);
	paint *= paint;
	vec3 n = normalize(NORMAL);
	float rim = pow(clamp(1.-abs(dot(n,VIEW)),0.,1.),1.6);
	float inside = exp(-7.*dot(own-vec3(0.,.10,0.),own-vec3(0.,.10,0.)));
	vec3 tone = tint*(.42+.75*rim)+mix(tint,heart,.6)*inside*.45;
	ALBEDO = tone*paint*power*(.85+.30*beat)+vec3(.95)*window_light(n,VIEW);
	ALPHA = clamp(.50+.45*rim+.25*inside,0.,1.);
	ALBEDO = to_screen(ALBEDO);
}
