shader_type sky;
#include "res://heavens.gdshaderinc"
void sky() {
	COLOR = heavens(EYEDIR,true);
}
