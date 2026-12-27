shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, blend_mix, depth_prepass_alpha, shadows_disabled;
#include "res://space.gdshaderinc"
// A window into the next room. The picture sits a little way behind the ring, so it shifts as you move,
// and fat arms of light turn around it.
uniform sampler2D view : source_color, repeat_disable, filter_linear_mipmap;
uniform vec3 hue = vec3(.45,.85,1.);
uniform float age = 0.;
varying vec3 eye;

void vertex() {
	vec3 to = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz-CAMERA_POSITION_WORLD;
	eye = vec3(dot(to,normalize(MODEL_MATRIX[0].xyz)),dot(to,normalize(MODEL_MATRIX[1].xyz)),dot(to,normalize(MODEL_MATRIX[2].xyz)));
}
void fragment() {
	vec2 p = (UV-.5)*vec2(2.12,-2.12);
	float r = length(p);
	float a = atan(p.y,p.x);
	float t = age;
	float rim = smoothstep(.46,.93,r);
	float turn = .42*rim*rim;
	vec2 q = mat2(vec2(cos(turn),sin(turn)),vec2(-sin(turn),cos(turn)))*p;
	vec2 shift = clamp(eye.xy/max(.4,abs(eye.z)),vec2(-.7),vec2(.7));
	vec3 c = to_light(texture(view,vec2(.5,.52)+q*vec2(.375,-.395)+shift*vec2(.16,-.10)).rgb)*1.12;
	// Fat arms of light wind in from the edge.
	float edge = .80+.075*sin(a*7.-r*9.+t*.9);
	float soft = fwidth(r)*1.5+.004;
	vec3 pale = mix(hue,vec3(1.),.45), full = hue*.95;
	float arm = sin(7.*a+15.*r-1.5*t);
	vec3 swirl = mix(full,pale,smoothstep(-.12,.12,arm));
	c = mix(c,mix(hue,vec3(1.),.72),smoothstep(edge-.030-soft,edge-.030,r));
	c = mix(c,swirl,smoothstep(edge-soft,edge,r));
	// It blooms open from a point of light.
	float born = smoothstep(0.,.55,age);
	c = mix(mix(hue,vec3(1.),.35)*1.9,c,born);
	ALBEDO = c;
	ALPHA = 1.-smoothstep(.945,.965,r);
	ALBEDO = to_screen(ALBEDO);
}
