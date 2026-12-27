shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;
#include "res://space.gdshaderinc"
// Where the next attack goes: a fat red strip with arrows. They light up one after another until it comes.
uniform float progress : hint_range(0.,1.) = 0.;
uniform float distance_to_player = 5.;
uniform float reach = .7;     // half its width

float line(vec2 p, vec2 a, vec2 b) {
	vec2 d = b-a;
	return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.,1.));
}

void fragment() {
	vec2 p = vec2((UV.x*2.-1.)*reach,UV.y*distance_to_player);
	vec2 box = abs(p-vec2(0.,distance_to_player*.5))-vec2(reach,distance_to_player*.5)+reach*.55;
	float edge = length(max(box,0.))+min(max(box.x,box.y),0.)-reach*.55;
	float soft = clamp(fwidth(p.x)+fwidth(p.y)*.5,.004,.05);
	float gap = .74;
	float along = p.y-progress*1.1;
	float row = (floor(along/gap)+.5)*gap;
	vec2 q = vec2(abs(p.x),along-row);
	float arrow = 1.-smoothstep(.085-soft,.085+soft,line(q,vec2(0.,.17),vec2(reach*.46,-.13)));
	float lit = 1.-smoothstep(progress-.03,progress+.05,(row+progress*1.1)/distance_to_player);
	float rim = 1.-smoothstep(.060-soft,.060+soft,abs(edge+.075));
	vec3 tone = mix(vec3(1.05,.035,.085),vec3(1.35,.13,.03),lit);
	tone = mix(tone,mix(vec3(.46,.008,.060),vec3(2.1,1.55,.42),lit),arrow);
	tone = mix(tone,vec3(1.75,1.40,1.12),rim);
	ALBEDO = tone;
	ALPHA = (1.-smoothstep(-soft,soft,edge))*mix(.82,.97,max(arrow,rim))*smoothstep(0.,.10,UV.y)*(1.-smoothstep(.80,.97,UV.y));
	ALBEDO = to_screen(ALBEDO);
}
