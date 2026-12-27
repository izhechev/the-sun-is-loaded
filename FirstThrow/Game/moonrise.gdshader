shader_type sky;
render_mode use_half_res_pass;
#include "res://heavens.gdshaderinc"
void sky() {
	if (AT_HALF_RES_PASS || AT_CUBEMAP_PASS) { COLOR = heavens(EYEDIR,true); }
	else { COLOR = HALF_RES_COLOR.rgb; }
}
