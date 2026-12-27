shader_type spatial;
render_mode specular_schlick_ggx;
#include "res://space.gdshaderinc"
// Fat floorboards with a round rug on them.
#include "res://floor.gdshaderinc"
const vec3 OAK = vec3(.78,.30,.085);
const vec3 HONEY = vec3(1.,.50,.16);
const vec3 CREAM = vec3(1.,.82,.55);
const vec3 GREEN = vec3(.045,.48,.17);
const vec3 LIME = vec3(.42,.86,.12);
const vec3 PINK = vec3(1.,.24,.46);
const vec3 GOLD = vec3(1.,.52,.045);
const vec3 GROOVE = vec3(.22,.055,.012);

void fragment() {
	vec2 p = world.xz-vec2(.1,4.35);
	float r = length(p);
	vec3 tone; float d; float wide = .10; vec3 groove = GROOVE;
	if (r < 2.36) {
		groove = vec3(.010,.15,.055);
		if (r > 1.92) {
			vec2 s = round_table(p,26.);
			float bead = .15-length(vec2(r-2.13,r*sin(s.x)));
			tone = bead > 0. ? CREAM : LIME;
			d = bead > 0. ? bead : min(min(r-1.94,2.34-r),-bead);
		} else {
			// One big leaf with seven fingers.
			vec2 q = p+vec2(0.,-.34);
			float leaf = -9.;
			for (int i=0;i<7;i++) {
				float a = (float(i)-3.)*.56;
				vec2 w = vec2(q.x*cos(a)+q.y*sin(a),-q.x*sin(a)+q.y*cos(a));
				float long_ = 1.42-.17*abs(float(i)-3.);
				vec2 e = vec2(w.x/.185,(-w.y-long_*.5)/(long_*.52));
				leaf = max(leaf,(1.-length(e))*.17);
			}
			leaf = max(leaf,.045-length(vec2(q.x,q.y-clamp(q.y,0.,.62))));
			tone = leaf > 0. ? GOLD : GREEN;
			d = leaf > 0. ? leaf : min(-leaf,1.92-r);
		}
	} else {
		// Boards, each row shifted a little.
		float row = floor(world.x/.62);
		vec2 q = vec2(world.x/.62,world.z/2.1+.37*row);
		vec2 id = floor(q);
		d = min(-rbox((q-id-.5)*vec2(.62,2.1),vec2(.295,1.035),.11),r-2.38);
		tone = mix(OAK,HONEY,.15+.75*dice(id));
	}
	LAY(tone,d,wide,.42,groove)
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
#include "res://soft_light.gdshaderinc"
