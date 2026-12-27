shader_type spatial;
render_mode unshaded;
#include "res://space.gdshaderinc"
// The crab's wave, water and foam. It rolls: every lobe rises and sinks in its turn. Colour comes from Sculpt/wave.py.
#include "res://bubble.gdshaderinc"
void vertex() {
	float beat = sin(TIME*7.+VERTEX.x*4.9);
	VERTEX.y *= 1.+.07*beat;
	VERTEX.z += .035*beat*smoothstep(.1,.5,VERTEX.y);
}
void fragment() {
	vec4 paint = clamp(COLOR,0.,1.);
	vec3 tone = paint.rgb*paint.rgb;
	vec3 n = normalize(NORMAL);
	float up = normalize((INV_VIEW_MATRIX*vec4(n,0.)).xyz).y;
	float edge = 1.-clamp(dot(n,VIEW),0.,1.);
	float foam = smoothstep(.40,.60,tone.r);
	vec3 water = tone*(.95+.45*smoothstep(-.5,.9,up)+.5*edge*edge);
	vec3 froth = mix(vec3(.62,.90,1.25),vec3(1.62),smoothstep(-.75,.55,up))*mix(.80,1.,paint.a)+vec3(.8)*window_light(n,VIEW);
	ALBEDO = mix(water,froth,foam);
	ALBEDO = to_screen(ALBEDO);
}
