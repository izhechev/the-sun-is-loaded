shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// Your glove, shiny like a balloon. It carries its own light, so it looks the same in every room; the sun in your fingers warms it.
#include "res://bubble.gdshaderinc"
uniform int finish = 0;        // glove, gold, cloth, the sun, its rays
uniform float light_up = 0.;
uniform vec3 reel_center;
varying vec3 location;

void vertex() { location = (MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz; }

void fragment() {
	vec3 n = normalize(NORMAL), eye = normalize(VIEW);
	if (dot(n,eye) < 0.) { n = -n; }
	vec3 ink = clamp(COLOR.rgb,0.,1.);
	ink *= ink;
	float day = smoothstep(-.55,.85,dot(n,normalize(vec3(-.55,.78,.42))));
	float edge = 1.-clamp(dot(n,eye),0.,1.);
	vec3 c = ink*mix(vec3(.40,.34,.66),vec3(1.06),day);
	c += ink*edge*edge*edge*.55;
	vec3 to = reel_center-location;
	float near = 1.-smoothstep(.040,.150,length(to));
	float side = max(dot(normalize(to),n),0.);
	if (finish == 3) {
		c = ink*(1.45+.55*light_up+.06*sin(TIME*3.1));
	} else if (finish == 4) {
		c = ink*1.5;
	} else {
		c += vec3(1.,.50,.10)*light_up*near*(.10+.55*side)*(finish == 2 ? .6 : 1.);
		c += mix(ink,vec3(1.),.6)*window_light(n,eye)*(finish == 2 ? .30 : .85);
	}
	ALBEDO = c;
	ALBEDO = to_screen(ALBEDO);
}
