shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
// The glow around a comet. It always faces you.
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz*length(MODEL_MATRIX[0].xyz),0.),vec4(INV_VIEW_MATRIX[1].xyz*length(MODEL_MATRIX[1].xyz),0.),vec4(INV_VIEW_MATRIX[2].xyz*length(MODEL_MATRIX[2].xyz),0.),MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = (UV-.5)*2.;
	float r = length(p), a = atan(p.y,p.x);
	float lick = .5+.5*sin(a*7.+TIME*6.+2.*sin(a*3.-TIME*4.));
	float edge = .36;
	float rim = exp(-abs(r-edge)*26.);
	float rays = exp(-max(0.,r-edge)*(9.-4.5*lick));
	float hole = smoothstep(edge-.06,edge+.01,r);
	ALBEDO = (vec3(1.9,1.75,1.9)*rim+vec3(1.7,.10,.12)*rays)*hole*(1.-smoothstep(.72,1.,r));
	ALPHA = 1.;
}
