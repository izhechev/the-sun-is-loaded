shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
// The light a flying blade leaves behind. UV.x is how long ago, UV.y runs from one edge to the other.
uniform vec3 hot = vec3(1.9,.95,.30);
uniform vec3 cool = vec3(.9,.10,.02);
void fragment() {
	float edge = pow(abs(UV.y),7.);
	float fade = pow(1.-UV.x,1.6);
	float lines = .5+.5*sin(UV.y*21.);
	ALBEDO = mix(cool*.30*lines,hot,edge)*fade*smoothstep(0.,.12,UV.x);
	ALPHA = 1.;
}
