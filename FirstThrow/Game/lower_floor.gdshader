shader_type spatial;
render_mode specular_schlick_ggx;
#include "res://space.gdshaderinc"
// The floors of the Lower World. 0: trodden earth with a spiral of pebbles. 1: planks, and a millstone in the middle. 2: a meadow with a ring where they
// have danced. 3: broken slabs with a star of crystal. 4: the boards under a bed, and a round rug. 5: a yard that is half snow and half spring.
#include "res://floor.gdshaderinc"
uniform int pattern = 0;
uniform vec3 one = vec3(.95,.18,.42);
uniform vec3 two = vec3(1.,.86,.72);
uniform vec3 three = vec3(.90,.48,.16);
uniform vec3 four = vec3(1.,.52,.05);
uniform vec3 five = vec3(.20,.06,.45);
uniform vec3 groove = vec3(.22,.05,.16);
uniform float polish = .55;
uniform float lines = 0.;        // the grooves glow
uniform vec3 neon = vec3(.1,1.4,1.2);
uniform float dust = 0.;         // flour, or salt
uniform float border = 0.;       // pattern 5: where the snow ends
uniform float winter = 1.;       // and from which side it comes: 1 is left, -1 is right
uniform float thread = 0.;       // pattern 5: how far the spiral has unrolled

vec2 scatter(vec2 id) { return vec2(dice(id+3.1),dice(id+7.7)); }

// Round stones that lie close together: how far to the edge of this one, and its number.
vec3 stones(vec2 p) {
	vec2 id = floor(p), f = fract(p);
	float near = 9.; vec2 best = vec2(0.); vec2 spot = vec2(0.);
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 g = vec2(float(x),float(y));
		vec2 q = g+.15+.70*scatter(id+g)-f;
		float l = dot(q,q);
		if (l < near) { near = l; best = id+g; spot = q; }
	}
	float gap = 9.;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 g = vec2(float(x),float(y));
		vec2 q = g+.15+.70*scatter(id+g)-f;
		vec2 to = q-spot;
		if (dot(to,to) > .001) { gap = min(gap,dot(.5*(q+spot),normalize(to))); }
	}
	return vec3(gap,best);
}

void fragment() {
	vec2 p = world.xz;
	vec3 tone; float d; float wide = .13; float soft_glow = 0.;
	if (pattern == 0) {
		vec2 c = p-vec2(0.,1.1);
		float r = length(c);
		// Earth, with a flat stone here and there.
		vec3 s = stones(p*.86);
		float stone = step(.62,dice(s.yz+.5));
		d = max(.0,s.x/.86-mix(.10,.05,stone));
		tone = stone > .5 ? five*mix(.85,1.2,dice(s.yz)) : one*mix(.92,1.08,dice(s.yz+2.));
		if (stone < .5) { d = .13+.02*sin(p.x*3.1)*sin(p.y*2.7); }
		wide = .15;
		if (r < 2.62) {
			// The spiral.
			float a = atan(c.x,-c.y);
			float arm = r/.42-a/6.2831853;
			float ring = floor(arm);
			float round_ = ring+a/6.2831853+.5;
			float along = 3.9*round_*round_;      // as long as the way you walk along it, so there is no seam
			float across = (abs(fract(arm)-.5))*.42;
			float bead = abs(fract(along)-.5);
			float k = floor(along);
			float peb = .165-length(vec2(across,(bead)*.34));
			tone = peb > 0. ? mix(two,four,step(.72,dice(vec2(k,ring)))) *mix(.82,1.1,dice(vec2(k,ring+4.))) : three;
			d = peb > 0. ? peb : -peb+.02;
			wide = .11;
			if (r < .34) { tone = four; d = .34-r; wide = .16; }
			d = min(d,2.62-r+.03);
		} else { d = min(d,r-2.62); }
	} else if (pattern == 1) {
		// Planks that lie across.
		vec2 q = vec2(p.x/2.7,p.y/.44);
		q.x += .37*mod(floor(q.y)*3.,5.);
		vec2 id = floor(q);
		d = -rbox((q-id-.5)*vec2(2.7,.44),vec2(1.34,.212),.05);
		tone = three*mix(.76,1.14,dice(id));
		tone *= .93+.10*sin(p.y*43.+dice(id)*30.+1.3*sin(p.x*2.3+dice(id+4.)*9.));
		wide = .05;
		vec2 c = p-vec2(0.,1.2);
		float r = length(c);
		if (r < 2.62) {
			// The furrows of a millstone: eight fields, each with its own straight lines.
			vec2 s = round_table(c,8.);
			vec2 f = vec2(sin(s.x),cos(s.x))*r;
			float line = abs(fract((f.x+f.y*.4142)/.36)-.5)*.36;
			tone = two*mix(.90,1.05,mod(s.y,2.));
			d = min(line,(.3927-abs(s.x))*r);
			d = min(d,2.40-r);
			wide = .07;
			if (r > 2.40) { tone = five; d = min(r-2.41,2.62-r); wide = .08; }
			if (r < .62) { tone = one; d = .62-r; wide = .18; }
			if (r < .26) { tone = five; d = .26-r; wide = .10; }
		} else { d = min(d,r-2.62); }
	} else if (pattern == 2) {
		// Tufts of grass in rows, like the scales of a fish.
		vec2 q = vec2(p.x/.62,p.y/.40);
		float row = floor(q.y);
		vec2 u = vec2(q.x+.5*mod(row,2.),fract(q.y));
		float id = floor(u.x);
		vec2 f = vec2((fract(u.x)-.5)*.62,u.y*.40);
		float tuft = .33-length(vec2(f.x,(f.y-.03)*.92));
		float who = dice(vec2(id,row));
		if (tuft < 0.) { row -= 1.; float w = q.x+.5*mod(row,2.); id = floor(w); who = dice(vec2(id,row)); f = vec2((fract(w)-.5)*.62,u.y*.40+.40); tuft = .33-length(vec2(f.x,(f.y-.37)*.92))+.02; }
		tone = one*mix(.86,1.12,who);
		d = max(tuft,.0); wide = .14;
		vec2 c = p-vec2(0.,1.0);
		float r = length(c);
		float path = .42-abs(r-2.75+.10*sin(atan(c.x,c.y)*5.));
		if (path > 0.) { tone = three; d = path+.03; wide = .20; }
		// Small flowers in the grass and along the ring.
		vec2 g = floor(p*1.15); vec2 at = (fract(p*1.15)-.2-.6*scatter(g))/1.15;
		float bl = dice(g+11.);
		if (bl > .55 && path < -.02) {
			float a = atan(at.x,at.y);
			float petal = .085+.035*cos(a*5.)-length(at);
			if (petal > 0.) { tone = length(at) < .035 ? four : (bl > .78 ? two : five); d = petal; wide = .06; }
		}
		if (r < 1.28) {
			vec2 s = round_table(c,8.);
			float petal = 1.16-r-.30*pow(abs(s.x)/.3927,2.);
			if (petal > 0.) { tone = mod(s.y,2.) == 0. ? two : five; d = min(petal,(.3927-abs(s.x))*r); wide = .14; }
			if (r < .34) { tone = four; d = .34-r; wide = .16; }
		}
	} else if (pattern == 3) {
		vec3 s = stones(p*.70);
		d = s.x/.70-.02;
		tone = one*mix(.76,1.16,dice(s.yz));
		wide = .13;
		vec2 c = p-vec2(0.,1.1);
		float r = length(c);
		if (r < 2.70) {
			vec2 t = round_table(c,6.);
			vec2 t2 = round_table(vec2(c.x*.866+c.y*.5,-c.x*.5+c.y*.866),6.);
			float big = (2.38-r)*.30-abs(t.x)*r*.50;
			float small = (1.62-r)*.42-abs(t2.x)*r*.50;
			float side = t.x > 0. ? 1. : .72;
			tone = five; d = min(2.42-r,-max(big,small));
			if (small > 0.) { tone = three*(t2.x > 0. ? 1. : .72); d = min(small,abs(t2.x)*r+.03); }
			if (big > 0.) { tone = two*side; d = min(big,abs(t.x)*r+.03); soft_glow = .35; }
			wide = .09;
			if (r > 2.42) { tone = four; d = min(r-2.43,2.70-r); wide = .10; }
		} else { d = min(d,r-2.70); }
	} else if (pattern == 4) {
		// The boards are as wide as you are tall.
		vec2 q = vec2(p.x/1.72+.5,p.y/9.);
		q.y += .41*mod(floor(q.x)*3.,5.);
		vec2 id = floor(q);
		vec2 f = (q-id-.5)*vec2(1.72,9.);
		d = -rbox(f,vec2(.845,4.48),.08);
		tone = three*mix(.80,1.12,dice(id));
		float grain = sin(f.x*17.+1.6*sin(p.y*.9+dice(id)*9.)+dice(id+2.)*20.);
		tone *= .94+.09*grain;
		vec2 knot = f-vec2(.35*(dice(id+5.)-.5),4.*(dice(id+6.)-.5));
		float kn = length(knot*vec2(1.,.55));
		tone = mix(tone*.72,tone,smoothstep(.10,.16,abs(kn-.13)+.06));
		wide = .10;
		// A rug, braided out of old shirts.
		vec2 c = p-vec2(0.,1.3);
		float r = length(c);
		if (r < 2.85) {
			float row = floor(r/.285);
			float in_row = (fract(r/.285)-.5)*.285;
			float a = atan(c.x,-c.y)*max(row+.5,.5)*2.;
			float braid = .125-length(vec2(in_row,(abs(fract(a/3.14159)-.5))*.23));
			tone = mod(row,5.) < 1. ? one : (mod(row,5.) < 2. ? two : (mod(row,5.) < 3. ? five : (mod(row,5.) < 4. ? four : two)));
			tone *= mix(.84,1.08,dice(vec2(floor(a/3.14159),row)));
			d = max(braid,.0)+.012; wide = .10;
			d = min(d,2.87-r);
		} else { d = min(d,r-2.85); }
	} else {
		// Winter on the left, spring on the right. Nobody knows where the border will be tomorrow.
		float edge = border+.42*sin(p.y*.9+1.)+.22*sin(p.y*2.3);
		float side = p.x*winter-edge;
		vec2 q = vec2(p.x/.62,p.y/.40);
		float row = floor(q.y);
		vec2 u = vec2(q.x+.5*mod(row,2.),fract(q.y));
		vec2 f = vec2((fract(u.x)-.5)*.62,u.y*.40);
		float tuft = .33-length(vec2(f.x,(f.y-.03)*.92));
		float who = dice(vec2(floor(u.x),row));
		if (tuft < 0.) { row -= 1.; float w = q.x+.5*mod(row,2.); who = dice(vec2(floor(w),row)); f = vec2((fract(w)-.5)*.62,u.y*.40+.40); tuft = .33-length(vec2(f.x,(f.y-.37)*.92))+.02; }
		vec3 green = one*mix(.86,1.12,who); float dg = max(tuft,0.); float wg = .14;
		vec2 g = floor(p*1.3); vec2 at = (fract(p*1.3)-.2-.6*scatter(g))/1.3;
		float bl = dice(g+11.);
		float petal = .080+.030*cos(atan(at.x,at.y)*5.)-length(at);
		if (bl > .42 && petal > 0.) { green = length(at) < .032 ? four : (bl > .72 ? vec3(1.) : five); dg = petal; wg = .06; }
		// Snow in soft waves, with a glint here and there.
		float wave = sin(p.x*1.1+.8*sin(p.y*1.3))*sin(p.y*1.0+.6*sin(p.x*.8));
		vec3 white = two*(1.02+.06*wave); float dw = .16+.06*wave;
		if (dice(floor(p*13.)) > .985) { white *= 1.35; }
		tone = side > 0. ? green : white;
		d = side > 0. ? min(dg,side) : min(dw,-side);
		wide = side > 0. ? wg : .22;
		// Two threads, red and white, wound around each other from the middle outward.
		vec2 c = p-vec2(0.,1.3);
		float r = length(c);
		float a = atan(c.x,-c.y)/6.2831853;
		float arm = fract(r/.62-a);
		float turn = floor(r/.62-a)+a;
		float line = .115-abs(arm-.5)*.62;
		float far = turn*.62+.3;
		if (line > 0. && r < 2.75*thread && r > .30) {
			float twist = fract(turn*r*4.4+arm*1.7);
			tone = twist < .5 ? three : vec3(1.02,.98,.96);
			d = min(line,min(abs(twist-.5),min(twist,1.-twist))*.20+.02); wide = .07;
		} else if (r < .30) { tone = three; d = .30-r; wide = .14; }
	}
	float seam = d;
	LAY(tone,d,wide,polish,groove)
	EMISSION += tone*soft_glow*(.75+.25*sin(TIME*1.6));
	if (lines > 0.) {
		float w = fwidth(seam)+.004;
		float line = 1.-smoothstep(.016,.034+w,seam);
		float hum = .78+.22*sin(TIME*1.7+world.x*.8+world.z*.6);
		EMISSION += neon*line*lines*hum;
		EMISSION += neon*exp(-seam*11.)*.14*lines;
	}
	if (dust > 0.) {
		// It lies deeper toward the walls, and there are tracks in it.
		float n = sin(p.x*1.7+sin(p.y*1.3))*sin(p.y*1.5+1.2*sin(p.x*.9))+.4*sin(p.x*4.1+1.)*sin(p.y*3.7);
		float lie = smoothstep(-.25,.35,n*.5+dust*1.4-1.+.42*smoothstep(1.2,4.2,abs(p.x)));
		ALBEDO = mix(ALBEDO,two*(1.05+.05*n),lie*.92);
		ROUGHNESS = mix(ROUGHNESS,.95,lie);
		NORMAL = normalize(mix(NORMAL,VIEW_MATRIX[1].xyz,lie*.75));
	}
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
