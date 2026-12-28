shader_type spatial;
render_mode unshaded, shadows_disabled;
#include "res://space.gdshaderinc"
// A bent rod. The mesh is a straight cylinder one unit high; it follows the curve from `root` over `bend` to `tip`.
uniform vec3 root;
uniform vec3 bend;
uniform vec3 tip;
uniform float thick = 1.;
uniform vec3 paint = vec3(.075,.035,.36);
uniform vec3 rim = vec3(.30,.42,1.);
void vertex() {
	float t = VERTEX.y+.5;
	float u = 1.-t;
	vec3 at = root*u*u+bend*2.*u*t+tip*t*t;
	vec3 way = normalize((bend-root)*u+(tip-bend)*t+vec3(0.,.0001,0.));
	vec3 side = normalize(cross(way,vec3(0.,0.,1.)));
	vec3 high = cross(side,way);
	float wide = thick*mix(1.25,.62,t);
	NORMAL = side*NORMAL.x+high*NORMAL.z;
	VERTEX = at+(side*VERTEX.x+high*VERTEX.z)*wide;
}
void fragment() {
	float edge = clamp(dot(NORMAL,VIEW),0.,1.);
	vec3 up = (INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz;
	vec3 c = paint*mix(.45,1.25,smoothstep(-.6,.8,up.y));
	c += rim*.55*pow(1.-edge,2.5)+vec3(.8)*smoothstep(.93,.97,dot(normalize(up),normalize(vec3(-.35,.8,.5))));
	ALBEDO = to_screen(c);
}
