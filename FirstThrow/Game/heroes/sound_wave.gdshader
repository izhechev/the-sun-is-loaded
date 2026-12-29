shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, blend_mix, shadows_disabled;
#include "res://space.gdshaderinc"
// A ring of sound: gold when the bell rings, mint when the echo comes back.
uniform float fade = 1.;
uniform float echo = 0.;
void fragment() {
	float rim = 1.-abs(dot(normalize(NORMAL),VIEW));
	ALBEDO = mix(vec3(1.5,1.,.30),vec3(.42,1.35,1.05),echo)*(.85+.5*rim);
	ALPHA = fade*(.55+.45*rim);
	ALBEDO = to_screen(ALBEDO);
}
