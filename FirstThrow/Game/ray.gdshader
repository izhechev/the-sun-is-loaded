shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never;
#include "res://space.gdshaderinc"
// A fat beam of light: white in the middle, coloured at its edge, and things run along it.
uniform vec3 tint = vec3(1.,.16,.62);
varying vec3 spot;
void vertex() { spot = VERTEX; }
void fragment() {
	float face = abs(dot(normalize(NORMAL),VIEW));
	float core = pow(face,2.2);
	float run = .75+.25*sin(spot.y*46.-TIME*60.);
	ALBEDO = to_screen(tint*(.55+1.1*core)*run+vec3(1.4)*pow(face,7.));
	ALPHA = .92*smoothstep(0.,.35,face);
}
