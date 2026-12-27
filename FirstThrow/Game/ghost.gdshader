shader_type spatial;
render_mode unshaded, depth_prepass_alpha, shadows_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// Somebody made of light. Red is how bright the paint is (eyes and mouth are dark), green how solid the body is.
uniform vec3 tint = vec3(.30,.72,1.);
uniform vec3 deep = vec3(.030,.060,.34);
uniform float power = 1.;
void vertex() {
	// The tail streams behind it.
	float back = smoothstep(.0,1.,-VERTEX.z);
	VERTEX.x += .16*back*sin(TIME*1.6+VERTEX.z*4.5);
	VERTEX.y += .10*back*sin(TIME*1.2+VERTEX.z*3.5+1.);
}
void fragment() {
	vec2 paint = clamp(COLOR.rg,0.,1.);
	paint *= paint;
	float rim = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),1.5);
	vec3 body = mix(tint*.72,mix(tint,vec3(1.),.62)*1.15,rim);
	ALBEDO = mix(deep,body*power,paint.r);
	ALPHA = clamp(mix(.62+.36*rim,1.,1.-paint.r)*paint.g,0.,1.);
	ALBEDO = to_screen(ALBEDO);
}
