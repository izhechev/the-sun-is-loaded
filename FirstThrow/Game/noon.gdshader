shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// The floor while the last boss burns. Everything glows, but not where a moon throws its shadow, and not in the last spots of light.
uniform float heat = 0.;            // 0 to 1 while it gets hotter
uniform float burn = 0.;            // and 1 while it burns
uniform float shown = 0.;
uniform vec3 moon = vec3(0.,0.,0.); // where the moon is, seen from above, and how wide
uniform vec2 from = vec2(0.,-2.7);  // where the light comes from
uniform vec4 spots[3];              // x, z, radius, and how much of it is left
uniform float spotted = 0.;
varying vec3 world;
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment() {
	vec2 p = world.xz;
	float edge = 9.;                 // how far you are from the nearest border of what is safe; below zero you are safe
	if (spotted > .5) {
		for (int i = 0; i < 3; i++) { if (spots[i].w > .02) { edge = min(edge,length(p-spots[i].xy)-spots[i].z); } }
	} else if (moon.z > 0.) {
		float far = (p.y-from.y)/(moon.y-from.y);
		float mid = from.x+(moon.x-from.x)*far;
		float wide = moon.z*far;
		edge = p.y < moon.y ? 9. : abs(p.x-mid)-wide;
	}
	float w = fwidth(edge)+.01;
	float lit = smoothstep(-w,w,edge);
	float line = 1.-smoothstep(.035,.035+w*1.5,abs(edge));
	// Heat that crawls over the floor.
	float flow = noise(p*2.2+vec2(TIME*.35,-TIME*.9))*.6+noise(p*5.1-vec2(TIME*.6,TIME*1.3))*.4;
	float vein = smoothstep(.42,.70,flow+.25*heat);
	vec3 c = mix(vec3(.85,.10,.02),vec3(1.9,.70,.08),vein*heat);
	c = mix(c,vec3(2.6,2.0,1.0),burn*(.55+.45*flow));
	float cover = lit*(mix(.10,.52,heat)+.30*vein*heat);
	cover = mix(cover,lit*.92,burn);
	vec3 tone = c;
	float alpha = cover;
	// The shadow itself is cool and blue, with a bright border.
	vec3 cool = vec3(.10,.09,.55);
	float inside = (1.-lit)*(spotted > .5 ? 0. : mix(.45,.72,max(heat,burn)));
	tone = mix(tone,cool,inside/max(.001,inside+alpha));
	alpha = max(alpha,inside);
	tone = mix(tone,vec3(.55,1.6,2.2),line*(spotted > .5 ? 0. : 1.));
	alpha = max(alpha,line*(spotted > .5 ? 0. : .95));
	alpha *= smoothstep(1.2,2.6,p.y)*smoothstep(11.,9.6,p.y)*smoothstep(4.2,3.2,abs(p.x))*shown;
	ALBEDO = to_screen(tone);
	ALPHA = clamp(alpha,0.,.95);
}
