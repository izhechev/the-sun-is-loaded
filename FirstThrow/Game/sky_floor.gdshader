shader_type spatial;
render_mode specular_schlick_ggx;
#include "res://space.gdshaderinc"
// The floors of the Last Sky. 0: the planks of a pier, with a compass that points everywhere. 1: moon dust, and the ways of the planets. 2: tin plates with
// the mould for a star. 3: round stones with a spiral of milk. 4: the last sun there is, with a crack through it.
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
uniform float awake = 0.;        // pattern 4: how bright the cracks are
uniform float dawn = 0.;         // and how golden everything is by now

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
// A fat star with `n` points, seen from above: above zero you are in it.
float points(vec2 c, float n, float r, float slim) {
	vec2 t = round_table(c,n);
	float l = length(c);
	return (r-l)*slim-abs(t.x)*l*.62;
}

void fragment() {
	vec2 p = world.xz;
	vec3 tone; float d; float wide = .13; float soft_glow = 0.;
	if (pattern == 0) {
		vec2 q = vec2(p.x/3.02,p.y/.46);
		q.x += .37*mod(floor(q.y)*3.,5.);
		vec2 id = floor(q);
		d = -rbox((q-id-.5)*vec2(3.02,.46),vec2(1.50,.222),.05);
		tone = three*mix(.78,1.14,dice(id));
		tone *= .94+.08*sin(p.y*41.+dice(id)*30.+1.3*sin(p.x*2.1+dice(id+4.)*9.));
		vec2 nail = abs((q-id-.5)*vec2(3.02,.46))-vec2(1.40,.0);
		if (length(nail) < .035) { tone = two; }
		wide = .055;
		vec2 c = p-vec2(0.,1.2);
		float r = length(c);
		if (r < 2.70) {
			float big = points(c,4.,2.18,.36);
			float small = points(vec2(c.x*.7071+c.y*.7071,-c.x*.7071+c.y*.7071),4.,1.42,.42);
			tone = five; d = min(2.36-r,.4); wide = .10;
			if (small > 0.) { tone = four; d = small; }
			if (big > 0.) { vec2 t = round_table(c,4.); tone = two*(t.x > 0. ? 1. : .74); d = min(big,abs(t.x)*r+.03); }
			if (r < .30) { tone = one; d = .30-r; wide = .13; }
			if (r > 2.36) { tone = one; d = min(r-2.37,2.70-r); wide = .10; }
		} else { d = min(d,r-2.70); }
	} else if (pattern == 1) {
		// Dust, and round holes in it.
		vec2 g = floor(p*.52); vec2 at = (fract(p*.52)-.25-.5*scatter(g))/.52;
		float hole = .16+.40*dice(g+5.);
		float l = length(at);
		float wave = sin(p.x*.8+.9*sin(p.y*.7))*sin(p.y*.7+.5*sin(p.x*.9));
		tone = one*(1.+.07*wave); d = .30; wide = .30;
		if (dice(g+2.) > .42) {
			if (l < hole) { tone = one*.74; d = max(.02,hole-l); wide = .12; }
			else if (l < hole+.12) { tone = one*1.16; d = min(l-hole,hole+.12-l)+.02; wide = .06; }
		}
		vec2 c = p-vec2(0.,1.1);
		float r = length(c);
		if (r < 3.05) {
			float row = floor(r/.61);
			float in_row = fract(r/.61)*.61;
			tone = mod(row,2.) < 1. ? five : five*.72;
			d = min(in_row,.61-in_row)+.02; wide = .10;
			// On every way there is somebody.
			float a = atan(c.x,-c.y)+TIME*(.10-.016*row)+row*2.1;
			float mid = (row+.5)*.61;
			vec2 off = vec2((a-6.2831853*floor(a/6.2831853+.5))*mid,in_row-.305);
			float ball = .19-.02*mod(row,3.)-length(off);
			if (row > .5 && ball > 0.) { tone = mod(row,4.) < 1.5 ? two : (mod(row,4.) < 2.5 ? three : four); d = ball; wide = .16; }
			if (r < .46) { tone = four; d = .46-r; wide = .22; soft_glow = .35; }
			else { d = min(d,3.06-r); }
		} else { d = min(d,r-3.05); }
	} else if (pattern == 2) {
		vec2 q = p/1.16+vec2(.5,.0);
		vec2 id = floor(q);
		vec2 f = (q-id-.5)*1.16;
		d = -rbox(f,vec2(.565),.10);
		tone = mix(one,five,step(.5,mod(id.x+id.y,2.)))*mix(.92,1.07,dice(id));
		wide = .07;
		float rivet = .055-length(abs(f)-vec2(.44));
		if (rivet > 0.) { tone = two; d = rivet; wide = .05; }
		vec2 c = p-vec2(0.,1.16);
		float r = length(c);
		if (r < 2.62) {
			float s = points(c,5.,2.06,.62);
			tone = five*.80; d = min(2.24-r,.4); wide = .10;
			if (s > 0.) { tone = four*mix(.92,1.05,step(.12,s)); d = s; wide = .20; soft_glow = .30; }
			if (r > 2.24) {
				// Warning stripes.
				float a = atan(c.x,-c.y)*24./6.2831853+r*1.8;
				tone = fract(a) < .5 ? three : groove*1.4;
				d = min(min(r-2.25,2.62-r),min(abs(fract(a)-.5),min(fract(a),1.-fract(a)))*.34+.015); wide = .07;
			}
		} else { d = min(d,r-2.62); }
	} else if (pattern == 3) {
		vec3 s = stones(p*1.02);
		d = s.x/1.02-.02;
		tone = mix(one,five,step(.68,dice(s.yz+3.)))*mix(.84,1.12,dice(s.yz));
		wide = .16;
		vec2 c = p-vec2(0.,1.1);
		float r = length(c);
		if (r < 2.85) {
			// Two arms, and small stars between them.
			float a = atan(c.x,-c.y)-TIME*.05;
			float arm = abs(fract((a-2.1*log(r+.18))/3.14159265)-.5)*2.;
			float thick = 1.-smoothstep(.0,.62+.10*sin(r*9.),1.-arm);
			tone = five*.55; d = min(2.60-r,.4); wide = .12;
			float in_arm = (thick-.42)*.55*min(r,.9);
			if (in_arm > 0.) { tone = two; d = in_arm; wide = .12; soft_glow = .10; }
			vec2 g = floor(c*3.1); vec2 at = (fract(c*3.1)-.2-.6*scatter(g))/3.1;
			float st = .040+.05*dice(g+8.)-length(at);
			if (in_arm < -.02 && dice(g+1.) > .62 && st > 0. && r < 2.5) { tone = dice(g+4.) > .5 ? four : three; d = st; wide = .05; soft_glow = .5; }
			if (r < .44) { tone = four; d = .44-r; wide = .22; soft_glow = .35; }
			if (r > 2.60) { tone = three; d = min(r-2.61,2.85-r); wide = .09; }
		} else { d = min(d,r-2.85); }
	} else {
		// A round table for a giant: rays, a face in the middle, and a crack through all of it.
		vec2 c = p-vec2(0.,1.6);
		float r = length(c);
		if (r > 9.2) { discard; }
		vec2 t = round_table(c,24.);
		float odd = mod(t.y,2.);
		vec3 dark = mix(one,two,dawn);
		vec3 gold = mix(three,four,.10+.90*dawn);
		float ray = (.1309-abs(t.x))*r;
		tone = odd < .5 ? gold : dark; d = ray; wide = .15;
		float rim = 1.62;
		if (r > rim+3.05) { vec2 u = round_table(c,48.); tone = mod(u.y,2.) < .5 ? dark*.8 : gold*.75; d = min((.06545-abs(u.x))*r,r-rim-3.06); wide = .15; }
		else if (r > rim) { d = min(d,min(r-rim-.01,rim+3.05-r)); }
		else {
			tone = gold; d = min(rim-r,.6); wide = .22;
			// It sleeps.
			vec2 e = vec2(abs(c.x)-.56,c.y+.10);
			float lid = .035-abs(length(vec2(e.x,e.y+.16))-.30);
			if (lid > 0. && e.y > -.06) { tone = dark*.5; d = lid; wide = .04; }
			float mouth = .038-abs(length(vec2(c.x,c.y-.10))-.62);
			if (mouth > 0. && c.y > .46) { tone = dark*.5; d = mouth; wide = .04; }
			vec2 ch = vec2(abs(c.x)-.98,c.y-.42);
			if (length(ch) < .16) { tone = mix(gold,vec3(1.,.25,.2),.45); d = .16-length(ch); wide = .09; }
		}
		// The cracks: lines that go their own way, with light in them.
		float n1 = c.x*.32+c.y+.55*sin(c.x*1.3+.4)+.20*sin(c.x*4.1)+.08*sin(c.x*11.);
		float n2 = c.x-.45*c.y-.6+.50*sin(c.y*1.1+1.)+.17*sin(c.y*4.7)+.07*sin(c.y*12.);
		float crack = min(abs(n1)/1.35,abs(n2)/1.30+.4*smoothstep(-.3,-.9,c.y));
		float wedge = .030+.022*sin(c.x*3.+c.y*2.);
		if (crack < wedge*(1.-dawn)) { tone = vec3(.02,.0,.03); d = wedge-crack; wide = .03; soft_glow = 0.; }
		LAY(tone,d,wide,polish,groove)
		float hum = .75+.25*sin(TIME*1.9+r*1.3);
		EMISSION += neon*awake*hum*(exp(-crack*26.)*1.1+exp(-crack*7.)*.20)*(1.-dawn);
		EMISSION += tone*dawn*.12;
	}
	if (pattern < 4) {
		float seam = d;
		LAY(tone,d,wide,polish,groove)
		EMISSION += tone*soft_glow*(.75+.25*sin(TIME*1.6));
		if (lines > 0.) {
			float w = fwidth(seam)+.004;
			float line = 1.-smoothstep(.016,.034+w,seam);
			float hum = .78+.22*sin(TIME*1.7+world.x*.8+world.z*.6);
			EMISSION += neon*line*lines*hum+neon*exp(-seam*11.)*.14*lines;
		}
	}
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
