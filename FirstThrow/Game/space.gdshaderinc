// The materials count colours as amounts of light. The version for the browser wants them the way a screen shows them.
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
vec3 to_screen(vec3 c) {
	c = max(c,vec3(0.));
	return mix(c*12.92,1.055*pow(c,vec3(1./2.4))-.055,step(vec3(.0031308),c));
}
vec3 to_light(vec3 c) {
	return mix(c/12.92,pow((c+.055)/1.055,vec3(2.4)),step(vec3(.04045),c));
}
// How much a dark veil covers. The same veil would look heavier there.
float veil(float a) { return 1.-pow(1.-a,.45); }
#define nearness(clip) ((clip).z/(clip).w*.5+.5)
#else
#define to_screen(c) (c)
#define to_light(c) (c)
#define veil(a) (a)
#define nearness(clip) ((clip).z/(clip).w)
#endif
