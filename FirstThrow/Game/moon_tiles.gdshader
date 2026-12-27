shader_type spatial;
render_mode specular_schlick_ggx, cull_disabled;
#include "res://space.gdshaderinc"
// The floor of the stage: a crescent, eight fat petals, a ring of tiles and a ring of pearls. Behind you the stones of the causeway.
// Everything else is left open for the lake.
#include "res://floor.gdshaderinc"
uniform float bed = 0.;                           // 1 when the crescent in the middle is a trap: a dark hole to lie in
uniform float litter = 0.;                        // petals that have fallen on the stone
uniform vec3 litter_dark = vec3(.90,.26,.48);
uniform vec3 litter_light = vec3(1.,.62,.78);
const vec3 LILAC = vec3(.56,.46,1.);
const vec3 PERI = vec3(.20,.22,.90);
const vec3 INK = vec3(.055,.050,.42);
const vec3 PINK = vec3(.96,.27,.55);
const vec3 GOLD = vec3(1.,.52,.05);
const vec3 GROOVE = vec3(.030,.022,.24);

void fragment() {
	vec2 c = world.xz-vec2(0.,1.4);
	float r = length(c);
	bool dais = r < 4.06;
	if (!dais && (abs(world.x) > 2.36 || world.z < 3.)) { discard; }
	vec3 tone; float d; float wide = .13;
	if (!dais || (world.z > 5.35 && r > 4.02)) {
		vec2 q = vec2(world.x/1.18,world.z/.92);
		q.y += .5*mod(floor(q.x),2.);
		vec2 id = floor(q);
		d = -rbox((q-id-.5)*vec2(1.18,.92),vec2(.565,.435),.16);
		tone = mod(id.x+id.y,2.) < .5 ? LILAC : PERI*1.25;
	} else if (r > 3.42) {
		vec2 s = round_table(c,26.);
		float bead = .165-length(vec2(r-3.74,r*sin(s.x)));
		tone = bead > 0. ? GOLD : INK;
		d = bead > 0. ? bead : min(min(r-3.42,4.06-r),-bead);
	} else if (r > 2.66) {
		vec2 s = round_table(c,18.);
		d = min(min(r-2.68,3.40-r),(3.14159265/18.-abs(s.x))*r-.012);
		d = min(d,.13-length(max(vec2(.13)-vec2(min(r-2.68,3.40-r),(3.14159265/18.-abs(s.x))*r-.012),0.)));
		tone = mod(s.y,2.) == 0. ? LILAC : PERI;
	} else if (r > .98) {
		vec2 s = round_table(c,8.);
		vec2 q = vec2(r*sin(s.x),r*cos(s.x)-1.84);
		float fat = .50*mix(.70,1.,smoothstep(-.9,.3,q.y));
		float petal = (1.-length(vec2(q.x/fat,q.y/.72)))*.46;
		tone = petal > 0. ? (mod(s.y,2.) == 0. ? PINK : LILAC) : INK*1.6;
		d = petal > 0. ? petal : min(min(-petal,2.66-r),r-.98);
		wide = .20;
	} else {
		float moonlet = max(-(.60-r),.52-length(c-vec2(.21,-.05)));
		vec2 s = round_table(c-vec2(.24,-.04),3.);
		float star = .062-length(vec2((r > 5. ? 1. : length(c-vec2(.24,-.04)))*sin(s.x),length(c-vec2(.24,-.04))*cos(s.x)-.20));
		tone = INK; d = min(.96-r,max(moonlet,0.));
		if (moonlet < 0.) { tone = GOLD; d = -moonlet; }
		else if (star > 0.) { tone = GOLD; d = star; }
		else { d = min(d,-star); }
		if (bed > 0.) {
			// The moon makes room for the blade: a dark bed with a golden lip.
			tone = r < .66 ? vec3(.012,.006,.050) : GOLD;
			d = r < .66 ? .66-r : min(r-.66,.96-r);
			wide = .15;
		}
	}
	LAY(tone,d,wide,.38,GROOVE)
	for (int i=0;i<2 && litter>0.;i++) {
		float k = float(i);
		vec2 q = world.xz*(2.6+k*.9)+k*17.3;
		vec2 id = floor(q)+k*31.;
		vec2 f = fract(q)-.5-.30*(vec2(dice(id+2.),dice(id+5.))-.5);
		float w = dice(id+9.)*6.2831853;
		f = mat2(vec2(cos(w),sin(w)),vec2(-sin(w),cos(w)))*f;
		float petal = (1.-length(vec2(f.x/.27,f.y/(.17+.10*f.x))))*step(dice(id+13.),litter*(.20+.70*smoothstep(1.0,3.9,r)));
		float in_ = smoothstep(.0,.05+fwidth(petal),petal);
		ALBEDO = mix(ALBEDO,mix(litter_dark,litter_light,dice(id+21.)),in_);
		NORMAL = normalize(mix(NORMAL,VIEW_MATRIX[1].xyz,in_));
	}
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
#include "res://soft_light.gdshaderinc"
