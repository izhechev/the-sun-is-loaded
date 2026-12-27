// Skies are drawn at half the size and then stretched. The version for the browser can't do that, so there they are drawn directly.
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
#define DRAWS_SKY true
#else
#define DRAWS_SKY (AT_HALF_RES_PASS || AT_CUBEMAP_PASS)
#endif
#include "res://space.gdshaderinc"
