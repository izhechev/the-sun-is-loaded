shader_type spatial;
render_mode specular_schlick_ggx;
#include "res://space.gdshaderinc"
// The carpet of the picture palace: a red runner with moons and suns on it, and round tufts at both sides.
#include "res://floor.gdshaderinc"
const vec3 RED = vec3(.74,.030,.060);
const vec3 WINE = vec3(.34,.012,.075);
const vec3 PLUM = vec3(.115,.022,.29);
const vec3 LILAC = vec3(.24,.060,.50);
const vec3 GOLD = vec3(1.,.52,.045);
const vec3 CREAM = vec3(1.,.82,.55);
const vec3 GROOVE = vec3(.060,.006,.045);

void fragment() {
	vec2 p = world.xz;
	vec3 tone; float d; float wide = .10;
	float x = abs(p.x);
	if (x < 2.0) {
		if (x > 1.70) {
			// A golden edge with beads.
			float bead = .115-length(vec2(x-1.85,(fract(p.y/.42)-.5)*.42));
			tone = bead > 0. ? CREAM : GOLD;
			d = bead > 0. ? bead : min(min(x-1.72,1.98-x),-bead);
		} else {
			// Suns and moons, one after another.
			float cell = 1.70;
			float id = floor((p.y+.55)/cell);
			vec2 q = vec2(p.x,(fract((p.y+.55)/cell)-.5)*cell);
			float r = length(q);
			float a = atan(q.x,q.y);
			float thing;
			if (mod(id,2.) < 1.) {
				float part = 6.2831853/10.;
				float k = (fract(a/part)-.5)*part;
				thing = max(.30-r,.095-length(vec2(r*cos(k)-.46,r*sin(k))));
			} else {
				thing = min(.46-r,length(q-vec2(.17,-.06))-.36);
			}
			float ring = .055-abs(r-.70);
			thing = max(thing,ring);
			tone = thing > 0. ? GOLD : (r < .70 ? WINE : RED);
			d = thing > 0. ? thing : min(-thing,1.70-x);
			wide = .08;
		}
	} else {
		vec2 q = p/.74;
		float row = floor(q.y);
		q.x += .5*mod(row,2.);
		vec2 c = fract(q)-.5;
		vec2 id = floor(q);
		d = .335-length(c)*.74;
		float gap = -d;
		tone = d > 0. ? mix(PLUM,LILAC,.25+.75*dice(id)) : PLUM*.62;
		d = d > 0. ? d : gap;
		d = min(d,x-2.02);
		wide = .13;
	}
	LAY(tone,d,wide,.62,GROOVE)
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
#include "res://soft_light.gdshaderinc"
