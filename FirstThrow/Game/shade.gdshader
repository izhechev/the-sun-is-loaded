shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, fog_disabled, cull_disabled;
#include "res://space.gdshaderinc"
uniform float strength=.66;
void fragment() {
    float d=distance(vec2(.5),UV)*2.;
    ALBEDO=vec3(.003,.018,.037);
    ALPHA=veil((1.-smoothstep(.12,1.,d))*strength);
	ALBEDO = to_screen(ALBEDO);
}
