shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// The light a flying blade leaves behind. UV.x is how long ago, UV.y runs from one edge to the other.
uniform vec3 hot = vec3(1.4,1.05,.42);
uniform vec3 cool = vec3(1.1,.42,.08);
void fragment() {
	// Clamped: close to your eyes the numbers can run past the ends, and then the picture tears.
	float wide = clamp(abs(UV.y),0.,1.), ago = clamp(UV.x,0.,1.);
	float edge = smoothstep(.74,.80,wide);
	ALBEDO = mix(cool,hot,edge);
	ALPHA = (1.-ago)*smoothstep(0.,.12,ago)*mix(.30,.85,edge)*smoothstep(1.,.96,wide);
	ALBEDO = to_screen(ALBEDO);
}
