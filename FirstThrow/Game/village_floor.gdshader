shader_type spatial;
render_mode specular_schlick_ggx, cull_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// The village square: rings of round cobbles with a sun of coloured stones in the middle, and grass around it.
// Deep snow lies on all of it. It melts with `spring`, first where the fire and the feet are, last at the edge.
#include "res://floor.gdshaderinc"
uniform float spring = 0.;
uniform vec4 stamps[6];          // where he came down: place, size, and how old it is
uniform vec4 under = vec4(0.);   // his shadow: place, size, and how dark
const vec3 STONE_A = vec3(.24,.15,.52);
const vec3 STONE_B = vec3(.14,.080,.38);
const vec3 STONE_C = vec3(.38,.24,.64);
const vec3 GOLD = vec3(1.,.52,.06);
const vec3 RED = vec3(.90,.075,.12);
const vec3 CREAM = vec3(1.,.80,.58);
const vec3 GROOVE = vec3(.045,.018,.14);
const vec3 GRASS = vec3(.045,.36,.10);
const vec3 MEADOW = vec3(.15,.58,.10);

float soft_noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(dice(i),dice(i+vec2(1,0)),f.x),mix(dice(i+vec2(0,1)),dice(i+vec2(1)),f.x),f.y);
}

void fragment() {
	vec2 p = world.xz-vec2(0.,4.8);
	float r = length(p);
	vec3 tone; float d; float wide = .13; vec3 groove = GROOVE;
	if (r > 5.30) {
		// Grass in soft tufts.
		float n = soft_noise(world.xz*1.7)*.65+soft_noise(world.xz*4.1)*.35;
		tone = mix(GRASS,MEADOW,smoothstep(.32,.68,n));
		d = min(r-5.32,.22)+.25*step(5.6,r);
		groove = vec3(.05,.22,.12);
		wide = .20;
	} else if (r > .98) {
		// Six rings of cobbles, each as wide as the stones in it are long.
		float ring = floor((r-.98)/.72);
		float inside = r-.98-ring*.72;
		float many = floor(6.2831853*(1.34+ring*.72)/.80);
		vec2 s = round_table(mat2(vec2(cos(ring*1.3),sin(ring*1.3)),vec2(-sin(ring*1.3),cos(ring*1.3)))*p,many);
		vec2 q = vec2(s.x*r,inside-.36);
		float fat = 3.14159265*(1.34+ring*.72)/many;
		d = -rbox(q,vec2(fat-.030,.332),.17);
		float pick = dice(vec2(ring*7.+3.,s.y+.5));
		tone = pick < .40 ? STONE_A : (pick < .74 ? STONE_B : STONE_C);
		if (ring == 5. && mod(s.y,3.) == 0.) { tone = RED; }
	} else {
		vec2 s = round_table(p,10.);
		float along = clamp(r*cos(s.x),.50,.78);
		float ray = mix(.095,.040,(along-.50)/.28)-length(vec2(r*cos(s.x)-along,r*sin(s.x)));
		float disc = .40-r;
		if (disc > 0.) { tone = GOLD; d = disc; }
		else if (ray > 0.) { tone = GOLD; d = ray; }
		else { tone = RED; d = min(min(.95-r,-ray),-disc); }
		wide = .10;
	}
	// The snow on top. `deep` is how far inside the edge of the snow a point lies.
	float n = soft_noise(world.xz*.62+7.)*.55+soft_noise(world.xz*1.45)*.32+soft_noise(world.xz*3.6)*.13;
	float cold = mix(1.35,-.55,spring)+.20*smoothstep(2.2,6.2,r)-.22*smoothstep(3.6,1.2,length(vec2(abs(world.x),world.z)-vec2(3.35,-4.9)));
	float deep = (n-.5+cold*.62)*.95;
	// Big feet press it flat. It gets darker there, and has a rim.
	float pressed = 0.;
	for (int i = 0; i < 6; i++) {
		if (stamps[i].z > 0.) {
			vec2 q = (world.xz-stamps[i].xy)*vec2(1.,.82);
			float hole = length(q)-stamps[i].z*(1.+.06*sin(atan(q.x,q.y)*7.+float(i)));
			pressed = max(pressed,smoothstep(.03,-.05,hole)*(1.-stamps[i].w));
			deep = mix(deep,min(deep,max(.02,abs(hole)*.9)),(1.-stamps[i].w)*step(hole,.12));
		}
	}
	float white = smoothstep(-.008,.012+fwidth(deep),deep);
	// Blue by night, white by day.
	vec3 snow_tone = mix(mix(vec3(.085,.11,.60),vec3(.23,.29,.86),smoothstep(0.,.30,deep)),mix(vec3(.40,.50,.96),vec3(.72,.80,1.),smoothstep(0.,.30,deep)),smoothstep(.0,.75,spring));
	snow_tone *= (.94+.06*soft_noise(world.xz*2.3+3.))*(1.-.42*pressed);
	tone = mix(tone,snow_tone,white);
	d = mix(d,min(deep*.55,.30),white);
	wide = mix(wide,.16,white);
	float shade_ = under.w*smoothstep(1.,.25,length((world.xz-under.xy)*vec2(1.,1.25))/max(under.z,.01));
	tone *= mix(vec3(1.),vec3(.34,.30,.52),shade_);
	LAY(tone,d,wide,mix(.42,.72,white),mix(groove,vec3(.36,.42,.92),white))
	EMISSION += tone*white*.07;
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
#include "res://soft_light.gdshaderinc"
