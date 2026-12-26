shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;
// Wings, fins and other thin skin: seen from both sides, with light coming through.
#define THIN
#include "res://hide.gdshaderinc"
