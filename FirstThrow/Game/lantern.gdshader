shader_type spatial;
render_mode unshaded, fog_disabled, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Light around a lantern: bright near it, and it fades away without an edge.
uniform vec3 tint = vec3(1.,.62,.20);
uniform float power = 1.;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*length(MODEL_MATRIX[0]),INV_VIEW_MATRIX[1]*length(MODEL_MATRIX[1]),INV_VIEW_MATRIX[2]*length(MODEL_MATRIX[2]),MODEL_MATRIX[3]);
}
void fragment() {
	float r = length(UV-.5)*2.;
	float far = max(0.,1.-r);
	ALBEDO = tint*power*(.62*pow(far,2.6)+.50*pow(far,7.));
	ALPHA = 1.;
}
