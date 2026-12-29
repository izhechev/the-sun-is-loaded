shader_type spatial;
render_mode specular_schlick_ggx;
#include "res://space.gdshaderinc"
// The floors of the Night Fair. 0: waffles around a big sweet. 1: the planks of the carousel. 2: a stage with a star. 3: tiles in a hall of mirrors.
// 4: the cobbles around the carousel. 5: sawdust in a circus ring.
#include "res://floor.gdshaderinc"
uniform int pattern = 0;
uniform vec3 one = vec3(.95,.18,.42);
uniform vec3 two = vec3(1.,.86,.72);
uniform vec3 three = vec3(.90,.48,.16);
uniform vec3 four = vec3(1.,.52,.05);
uniform vec3 five = vec3(.20,.06,.45);
uniform vec3 groove = vec3(.22,.05,.16);
uniform float polish = .42;
uniform float lines = 0.;        // the grooves glow
uniform vec3 neon = vec3(.1,1.4,1.2);
uniform float spill = 0.;        // something green has been spilled
uniform vec3 slime = vec3(.30,.95,.05);

float star_at(vec2 q, float r) {
	// How far inside a fat five-pointed star.
	vec2 s = round_table(q,5.);
	float l = length(q);
	vec2 p = vec2(abs(sin(s.x))*l,cos(s.x)*l);
	vec2 a = vec2(0.,r), b = vec2(.5878,.8090)*r*.55;
	vec2 e = normalize(b-a);
	return -dot(p-a,vec2(e.y,-e.x)*-1.);
}

void fragment() {
	vec2 p = world.xz;
	vec3 tone; float d; float wide = .13;
	float glint = 0.;
	if (pattern == 0) {
		vec2 c = p-vec2(0.,1.1);
		float r = length(c);
		if (r < 2.72) {
			// Peppermint.
			float turn = atan(c.x,-c.y)/6.2831853*12.+r*.62;
			float id = floor(turn+.5);
			float gap = (.5-abs(turn-id))*r*.5236;
			tone = mod(id,2.) < .5 ? one : two;
			d = min(gap,2.72-r);
			if (r < .62) { tone = two; d = .62-r; wide = .20; } else { d = min(d,r-.62); }
			wide = .16;
		} else if (r < 3.36) {
			vec2 s = round_table(c,18.);
			float bead = .215-length(vec2(r-3.04,r*sin(s.x)));
			float k = mod(s.y+9.,5.);
			tone = bead > 0. ? (k < .5 ? four : (k < 1.5 ? one : (k < 2.5 ? vec3(.20,.70,.95) : (k < 3.5 ? vec3(.25,.85,.55) : vec3(.55,.35,1.))))) : five;
			d = bead > 0. ? bead : min(min(r-2.74,3.34-r),-bead);
			wide = bead > 0. ? .19 : .10;
		} else if (abs(p.x) < 4.42 && p.y > -3.2) {
			// Waffles, with a dent in every field.
			vec2 q = vec2(p.x+4.42,p.y+3.2)/.884;
			vec2 id = floor(q);
			vec2 f = (q-id-.5)*.884;
			float rim = -rbox(f,vec2(.425),.10);
			float dent = rbox(f,vec2(.27),.08);
			tone = dent < 0. ? three*.80 : three*1.12;
			tone = mix(tone,tone*vec3(1.10,1.08,1.05),dice(id));
			d = dent < 0. ? -dent : min(rim,dent+.02);
			wide = .09;
		} else {
			// Icing, with sugar on it.
			tone = two*vec3(.62,.36,.78);
			vec2 q = p*2.1; vec2 id = floor(q);
			vec2 f = fract(q)-.5-.5*(vec2(dice(id+3.),dice(id+8.))-.5);
			float w = dice(id+5.)*3.1416;
			f = mat2(vec2(cos(w),sin(w)),vec2(-sin(w),cos(w)))*f;
			float crumb = .055-length(max(abs(f)-vec2(.13,0.),0.));
			d = 1.;
			if (crumb > 0. && dice(id+1.) > .45) { float k = dice(id+2.); tone = k < .25 ? one : (k < .5 ? four : (k < .75 ? vec3(.25,.85,.65) : two)); }
		}
	} else if (pattern == 1) {
		vec2 c = p-vec2(0.,5.2);
		float r = length(c);
		if (r > 7.45) { discard; }
		if (r > 6.62) {
			vec2 s = round_table(c,40.);
			float gem = .24-abs(r-7.03)-abs(r*sin(s.x))*.72;
			tone = gem > 0. ? (mod(s.y,2.) == 0. ? one : four) : two;
			d = gem > 0. ? gem : min(min(r-6.64,7.43-r),-gem);
		} else {
			float ring = r > 4.3 ? 40. : (r > 2.3 ? 26. : 14.);
			float lo = r > 4.3 ? 4.3 : (r > 2.3 ? 2.3 : 0.);
			float hi = r > 4.3 ? 6.6 : (r > 2.3 ? 4.3 : 2.3);
			vec2 s = round_table(c,ring);
			d = min((3.14159265/ring-abs(s.x))*r,min(r-lo,hi-r)-.02);
			tone = three*mix(.80,1.18,dice(vec2(s.y,lo)));
			tone *= .94+.10*sin(r*9.+dice(vec2(s.y,lo+2.))*20.+sin(s.x*30.)*.8);
			// A star where the round begins, and a thin band of gold between the rows.
			vec2 q = p-vec2(0.,1.3);
			float st = star_at(q,1.15);
			float disc = 1.32-length(q);
			if (st > 0.) { tone = four; d = st; wide = .20; }
			else if (disc > 0.) { tone = one; d = min(disc,-st); }
			else {
				float band = .075-min(abs(r-4.3),abs(r-2.3));
				if (band > 0. && disc < -.05) { tone = four; d = band; wide = .06; } else { d = min(d,-disc); }
			}
		}
	} else if (pattern == 2) {
		// Boards that run toward you.
		vec2 q = vec2(p.x/.46,p.y/2.9);
		q.y += .37*mod(floor(q.x)*3.,5.);
		vec2 id = floor(q);
		d = -rbox((q-id-.5)*vec2(.46,2.9),vec2(.222,1.44),.05);
		tone = three*mix(.74,1.16,dice(id));
		tone *= .93+.10*sin(p.x*41.+dice(id)*30.+1.3*sin(p.y*2.3+dice(id+4.)*9.));
		wide = .05;
		vec2 c = p-vec2(0.,1.35);
		float r = length(c);
		if (r < 2.42) {
			float st = star_at(c,1.80);
			vec2 s = round_table(c,16.);
			float bead = .115-length(vec2(r-2.17,r*sin(s.x)));
			if (st > 0.) { tone = four; d = st; wide = .26; }
			else if (r < 1.92) { tone = one; d = min(1.92-r,-st); wide = .13; }
			else if (bead > 0.) { tone = two; d = bead; wide = .10; }
			else { tone = five; d = min(min(r-1.94,2.40-r),-bead); wide = .10; }
		} else { d = min(d,r-2.42); }
	} else if (pattern == 4) {
		// Round cobbles outside.
		vec2 q = p*.62; vec2 id = floor(q+vec2(.5*mod(floor(q.y),2.),0.));
		d = -rbox((q+vec2(.5*mod(floor(q.y),2.),0.)-id-.5)/.62,vec2(.76),.30);
		tone = five*mix(.75,1.15,dice(id));
	} else if (pattern == 5) {
		// Sawdust in a ring, raked in circles, with a painted star.
		vec2 c = p-vec2(0.,4.7);
		float r = length(c);
		vec2 q = p-vec2(0.,1.3);
		float st = star_at(q,1.25);
		float disc = 1.62-length(q);
		float comb = abs(fract(r/.34+.05*sin(atan(c.x,c.y)*9.))-.5)*.34;
		if (r > 7.0) {
			vec2 g = p*.62; vec2 id = floor(g+vec2(.5*mod(floor(g.y),2.),0.));
			d = -rbox((g+vec2(.5*mod(floor(g.y),2.),0.)-id-.5)/.62,vec2(.76),.30);
			tone = five*mix(.75,1.15,dice(id));
		} else if (st > 0.) { tone = four; d = st; wide = .22; }
		else if (disc > 0.) { tone = one; d = min(disc,-st); wide = .16; }
		else if (abs(r-5.4) < .16) { tone = two; d = .16-abs(r-5.4); wide = .09; }
		else {
			tone = three*mix(.92,1.06,dice(floor(p*7.)));
			d = min(.05+comb*.55,min(-disc,abs(abs(r-5.4)-.16)));
			wide = .14;
		}
	} else {
		// Slanted squares, and a sun of glass in the middle.
		vec2 c = p-vec2(0.,1.2);
		float r = length(c);
		vec2 q = vec2(p.x+p.y,p.x-p.y)*.7071/.92;
		vec2 id = floor(q);
		vec2 f = (q-id-.5)*.92;
		d = -rbox(f,vec2(.445),.07);
		tone = mod(id.x+id.y,2.) < .5 ? one : two;
		tone *= mix(.90,1.08,dice(id));
		wide = .08;
		if (r < 2.62) {
			vec2 s = round_table(c,8.);
			float a = abs(s.x);
			float ray = (2.42-r)*.32-a*r*.42+.06*(1.-r/2.42);
			float disc = .62-r;
			if (disc > 0.) { tone = four; d = disc; wide = .20; }
			else if (ray > 0. && r < 2.42) { tone = mod(s.y,2.) == 0. ? four : three; d = min(ray,r-.62); wide = .10; }
			else if (r < 2.42) { tone = five; d = min(min(-ray,2.42-r),r-.62); }
			else { tone = four; d = min(r-2.42,2.62-r); wide = .09; }
		} else { d = min(d,r-2.62); }
		// What it mirrors: the lights of the hall, stretched.
		vec3 ray = reflect(-VIEW,NORMAL);
		vec3 up = (INV_VIEW_MATRIX*vec4(ray,0.)).xyz;
		glint = smoothstep(.55,.95,sin(atan(up.x,-up.z)*9.+world.x*.6))*smoothstep(.02,.35,up.y)*(1.-smoothstep(.35,.8,up.y));
	}
	float seam = d;
	LAY(tone,d,wide,polish,groove)
	EMISSION += tone*glint*.22;
	if (lines > 0.) {
		float w = fwidth(seam)+.004;
		float line = 1.-smoothstep(.016,.030+w,seam);
		float hum = .80+.20*sin(TIME*2.+world.x*.7+world.z*.9);
		EMISSION += neon*line*lines*hum;
		EMISSION += neon*exp(-seam*13.)*.13*lines;
	}
	if (spill > 0.) {
		vec2 q = p*.62;
		float n = sin(q.x*2.3+sin(q.y*1.7+1.))*sin(q.y*2.1+1.6*sin(q.x*1.3))+.45*sin(q.x*4.7+2.)*sin(q.y*5.1);
		float pool = n-1.05+.35*spill-.55*smoothstep(2.6,1.2,abs(p.x));
		float in_ = smoothstep(0.,.05,pool);
		float edge = smoothstep(.0,.14,pool);
		ALBEDO = mix(ALBEDO,slime*mix(.55,1.05,edge),in_);
		ROUGHNESS = mix(ROUGHNESS,.12,in_);
		EMISSION = mix(EMISSION,slime*.16,in_);
		NORMAL = normalize(mix(NORMAL,VIEW_MATRIX[1].xyz,in_));
	}
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
