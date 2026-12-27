shader_type sky;
render_mode use_half_res_pass;
#include "res://sky_pass.gdshaderinc"
#include "res://heavens.gdshaderinc"
void sky() {
	if (DRAWS_SKY) { COLOR = heavens(EYEDIR,true); }
	else { COLOR = HALF_RES_COLOR.rgb; }
	COLOR = to_screen(COLOR);
}
