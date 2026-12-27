shader_type spatial;
render_mode specular_schlick_ggx;
#include "res://space.gdshaderinc"
// The path through the glasshouse: big soft tiles around a sun with twelve fat rays.
#include "res://floor.gdshaderinc"
const vec3 CREAM = vec3(.88,.70,.42);
const vec3 MINT = vec3(.10,.55,.44);
const vec3 PALE = vec3(.36,.76,.56);
const vec3 SUN = vec3(1.,.50,.04);
const vec3 GROOVE = vec3(.05,.30,.27);

void fragment() {
	vec2 p = world.xz;
	vec2 c = p-vec2(0.,1.1);
	float r = length(c);
	vec2 q = vec2(p.x+3.6,p.y+2.8);
	vec2 cell = floor(q/.90);
	float d = -rbox(q-(cell+.5)*.90,vec2(.43),.13);
	vec3 tone = mod(cell.x+cell.y,2.) < .5 ? CREAM : PALE;
	const float EDGE_AT = 3.05;
	if (r < EDGE_AT+.05) {
		vec2 t = round_table(c,16.);
		float bead = .19-length(vec2(r-2.72,r*sin(t.x)));
		float band = .30-abs(r-2.72);
		if (bead > 0.) { tone = CREAM; d = bead; }
		else if (band > 0.) { tone = MINT; d = min(band,-bead); }
		else if (r < 2.42) {
			vec2 s = round_table(c,12.);
			float along = clamp(r,1.22,1.92);
			float ray = mix(.235,.085,(along-1.22)/.70)-length(vec2(r*cos(s.x)-along,r*sin(s.x)));
			float disc = .93-r;
			if (disc > 0.) { tone = SUN; d = disc; }
			else if (ray > 0.) { tone = SUN; d = ray; }
			else { tone = CREAM; d = min(min(-disc,-ray),2.42-r); }
		} else { d = r-EDGE_AT; d = abs(d); }
	}
	LAY(tone,d,.13,.42,GROOVE)
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
