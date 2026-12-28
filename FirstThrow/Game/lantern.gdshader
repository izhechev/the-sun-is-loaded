shader_type spatial;
render_mode unshaded, fog_disabled, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Light around a lantern: bright near it, then nothing, with one soft step on the way.
uniform vec3 tint = vec3(1.,.62,.20);
uniform float power = 1.;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*length(MODEL_MATRIX[0]),INV_VIEW_MATRIX[1]*length(MODEL_MATRIX[1]),INV_VIEW_MATRIX[2]*length(MODEL_MATRIX[2]),MODEL_MATRIX[3]);
}
void fragment() {
	float r = length(UV-.5)*2.;
	float far = max(0.,1.-r);
	ALBEDO = tint*power*(.85*far*far*far+.16*far+.10*smoothstep(.60,.52,r));
	ALPHA = 1.;
}
