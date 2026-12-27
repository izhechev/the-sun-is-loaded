shader_type spatial;
render_mode specular_schlick_ggx, cull_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// The terrace: a big compass rose in fat tiles. Its north points at the boss, and there lies the N.
#include "res://floor.gdshaderinc"
uniform float dawn = 0.;
const vec3 CREAM = vec3(1.,.80,.58);
const vec3 CORAL = vec3(1.,.20,.095);
const vec3 BRICK = vec3(.62,.045,.085);
const vec3 PLUM = vec3(.115,.030,.27);
const vec3 LILAC = vec3(.42,.28,1.);
const vec3 GOLD = vec3(1.,.50,.045);
const vec3 GROOVE = vec3(.045,.010,.10);

float line(vec2 p, vec2 a, vec2 b) {
	vec2 d = b-a;
	return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.,1.));
}
void fragment() {
	vec2 p = world.xz-vec2(0.,4.8);
	float r = length(p);
	if (r > 5.62) { discard; }
	vec3 tone; float d; float wide = .14;
	if (r > 4.72) {
		vec2 s = round_table(p,30.);
		d = min(min(r-4.74,5.50-r),(3.14159265/30.-abs(s.x))*r-.012);
		d = min(d,.15-length(max(vec2(.15)-vec2(min(r-4.74,5.50-r),(3.14159265/30.-abs(s.x))*r-.012),0.)));
		tone = mod(s.y,2.) == 0. ? BRICK : CORAL;
	} else if (r > 4.08) {
		// A ring with thirty-two marks, and the N at the top.
		vec2 s = round_table(p,32.);
		vec2 q = vec2(r*sin(s.x),r*cos(s.x)-4.40);
		bool north = abs(p.x) < .42 && p.y < 0.;
		float bead = (mod(s.y,4.) == 0. ? .155 : .085)-length(q);
		if (north) {
			vec2 n = vec2(p.x,-p.y-4.40);
			bead = .060-min(min(line(n,vec2(-.15,-.19),vec2(-.15,.19)),line(n,vec2(.15,-.19),vec2(.15,.19))),line(n,vec2(-.15,.19),vec2(.15,-.19)));
		}
		tone = bead > 0. ? GOLD : PLUM;
		d = bead > 0. ? bead : min(min(r-4.10,4.70-r),-bead);
		wide = .10;
	} else if (r > .92) {
		// Eight points, four of them long. Each has a light half and a dark half, as on an old map.
		vec2 s = round_table(p,8.);
		bool long_ = mod(s.y,2.) == 0.;
		vec2 q = vec2(r*sin(s.x),r*cos(s.x));
		float tip = long_ ? 3.92 : 2.86;
		float half_ = (long_ ? .74 : .60)*(tip-q.y)/(tip-.80);
		float point = (half_-abs(q.x))*.97;
		if (point > 0.) {
			bool lit = q.x < 0.;
			tone = long_ ? (lit ? CREAM : GOLD) : (lit ? LILAC : LILAC*.55);
			d = min(min(point,abs(q.x)),r-.94);
		} else {
			vec2 t = round_table(p,16.);
			tone = vec3(.150,.062,.46);
			d = min(min(min(-point,4.04-r),r-.94),(3.14159265/16.-abs(t.x))*r+.35);
		}
		wide = .16;
	} else {
		// A little sun in the middle.
		vec2 s = round_table(p,12.);
		float along = clamp(r*cos(s.x),.44,.70);
		float ray = mix(.085,.035,(along-.44)/.26)-length(vec2(r*cos(s.x)-along,r*sin(s.x)));
		float disc = .36-r;
		if (disc > 0.) { tone = GOLD; d = disc; }
		else if (ray > 0.) { tone = GOLD; d = ray; }
		else { tone = PLUM; d = min(min(.90-r,-ray),-disc); }
		wide = .10;
	}
	LAY(tone,d,wide,.36,GROOVE)
	// The glow of the sky lies on the wet tiles.
	vec3 v = normalize(world-CAMERA_POSITION_WORLD);
	float graze = pow(1.-clamp(-v.y,0.,1.),4.);
	EMISSION += mix(vec3(.42,.06,.26),vec3(1.05,.55,.20),dawn)*graze*.26*smoothstep(.0,.06,d);
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
#include "res://soft_light.gdshaderinc"
