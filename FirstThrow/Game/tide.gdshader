shader_type spatial;
render_mode specular_schlick_ggx, fog_disabled;
#include "res://space.gdshaderinc"
// The floor of the temple: a starfish and a ring of fish in fat tiles, then soft sand. Curly light from the surface runs over all of it.
#include "res://floor.gdshaderinc"
uniform vec3 open_sea = vec3(.030,.30,.50);
uniform float daylight = 1.;
uniform float dark = 0.;
uniform vec3 lantern = vec3(0.,-9.,0.);
uniform vec3 torch = vec3(0.,-9.,0.);
const vec3 AQUA = vec3(.060,.70,.62);
const vec3 TEAL = vec3(.012,.33,.43);
const vec3 DEEP = vec3(.020,.125,.44);
const vec3 CREAM = vec3(1.,.84,.64);
const vec3 CORAL = vec3(1.,.115,.13);
const vec3 YELLOW = vec3(1.,.62,.050);
const vec3 GROOVE = vec3(.010,.10,.20);

void fragment() {
	vec2 p = world.xz-vec2(0.,3.8);
	float r = length(p);
	float t = TIME;
	if (r < 4.42) {
		vec3 tone; float d; float wide = .14;
		if (r > 3.72) {
			vec2 s = round_table(p,28.);
			float bead = .19-length(vec2(r-4.06,r*sin(s.x)));
			tone = bead > 0. ? CREAM : CORAL;
			d = bead > 0. ? bead : min(min(r-3.74,4.40-r),-bead);
		} else if (r > 2.42) {
			// Fish, nose to tail.
			vec2 s = round_table(p,9.);
			vec2 q = vec2(s.x*3.07,r-3.07);
			float body = .335-length(vec2(q.x-.10,q.y*1.30));
			float tail = max(.155-length(vec2(q.x+.42,abs(q.y)-.105)*vec2(.95,1.25)),.10-length(vec2(q.x+.27,q.y)));
			float fish_ = max(body,tail);
			float eye_ = .055-length(q-vec2(.26,.07));
			bool even = mod(s.y,2.) == 0.;
			tone = TEAL; d = min(min(r-2.44,3.72-r),-fish_*.8);
			if (fish_ > 0.) {
				tone = even ? CORAL : YELLOW;
				if (abs(q.x-.02) < .055 || abs(q.x+.16) < .045) { tone = CREAM; }
				if (eye_ > 0.) { tone = vec3(.02,.01,.06); }
				d = fish_;
			}
		} else {
			// A starfish in the middle.
			vec2 s = round_table(p,5.);
			float along = clamp(r*cos(s.x),0.,1.62);
			float star = mix(.52,.17,along/1.62)-length(vec2(r*cos(s.x)-along,r*sin(s.x)));
			float dot_ = min(.075-length(vec2(r*cos(s.x)-.85,r*sin(s.x))),1.);
			dot_ = max(dot_,.058-length(vec2(r*cos(s.x)-1.25,r*sin(s.x))));
			dot_ = max(dot_,.13-r);
			vec2 c = round_table(p,16.);
			float tile = min((3.14159265/16.-abs(c.x))*r-.012,min(2.40-r,.9));
			if (star > 0.) { tone = dot_ > 0. ? CREAM : CORAL; d = dot_ > 0. ? dot_ : min(star,-dot_); wide = .20; }
			else { tone = mod(c.y,2.) == 0. ? AQUA : vec3(.20,.86,.72); d = min(tile,-star); }
		}
		LAY(tone,d,wide,.36,GROOVE)
	} else {
		// Sand in long soft waves.
		float wave = sin(p.x*.9+p.y*2.3+1.3*sin(p.x*.55-p.y*.3));
		vec3 sand = mix(vec3(.86,.60,.30),vec3(1.,.80,.46),smoothstep(-.55,.55,wave));
		sand *= mix(.72,1.,smoothstep(4.42,4.75,r));
		vec3 c = max(dye*sand,vec3(0.));
		NORMAL = VIEW_MATRIX[1].xyz;
		ALBEDO = c; ROUGHNESS = .9; SPECULAR = .1; EMISSION = c*.07;
	}
	// Curly light.
	vec2 q = p*.95;
	float a = sin(q.x*1.25+1.3*sin(q.y*.9+t*.45)+t*.25)+sin(q.y*1.45+1.2*sin(q.x*1.05-t*.38)-t*.22);
	float curl = smoothstep(.30,.12,abs(a-.15));
	EMISSION += ALBEDO*curl*.34*daylight*(1.-smoothstep(9.,18.,r));
	float away = smoothstep(7.,21.,r);
	vec3 deep = max(dye*open_sea,vec3(0.));
	ALBEDO *= 1.-away;
	EMISSION = mix(EMISSION,deep,away);
	SPECULAR *= 1.-away;
	if (dark > 0.) {
		vec3 a = world-lantern;
		vec3 b = world-torch;
		vec3 seen = vec3(1.,.66,.30)*1.5*exp(-.85*dot(a,a))+vec3(1.,.55,.16)*.9*exp(-1.1*dot(b,b))+vec3(.006,.010,.030);
		ALBEDO *= mix(vec3(1.),seen,dark);
		EMISSION *= mix(vec3(1.),seen,dark);
		SPECULAR *= 1.-dark;
	}
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
#include "res://soft_light.gdshaderinc"
