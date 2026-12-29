shader_type spatial;
render_mode specular_schlick_ggx;
#include "res://space.gdshaderinc"
// The floors of the secret rooms. 0: a dance floor, lit from below. 1: the carpet of a casino. 2: the night sky as a mosaic. 3: a cave floor under coins.
// 4: wet stones around a spring, with light that swims over them. 5: black and white tiles that twist. 6: the lanes of a storeroom.
#include "res://floor.gdshaderinc"
uniform int pattern = 0;
uniform float beat = 0.;         // pattern 0: how many beats have gone by
uniform float flash = 0.;        // and how bright this one still is

vec2 scatter(vec2 id) { return vec2(dice(id+3.1),dice(id+7.7)); }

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

vec3 party(float k) {
	k = fract(k)*6.;
	return k < 1. ? vec3(1.,.10,.42) : (k < 2. ? vec3(1.,.42,.04) : (k < 3. ? vec3(1.,.82,.10) : (k < 4. ? vec3(.12,.85,.42) : (k < 5. ? vec3(.08,.52,1.) : vec3(.52,.16,1.)))));
}

void fragment() {
	vec2 p = world.xz;
	vec3 tone; float d; float wide = .10; float rough = .42;
	vec3 groove = vec3(.05,.02,.10);
	vec3 light = vec3(0.);
	if (pattern == 0) {
		vec2 q = p/.92;
		vec2 id = floor(q);
		vec2 f = (q-id-.5)*.92;
		d = -rbox(f,vec2(.435),.09);
		bool on = abs(p.x) < 3.68 && p.y > -1.84 && p.y < 9.2;
		float turn = floor(beat);
		float k = dice(id+turn*1.7);
		// Every beat some of them jump up and the others glow on.
		float hot = on ? step(.52,k)*(.35+.65*flash)+.12 : 0.;
		tone = on ? party(dice(id+floor(beat*.5)*.31)) : mix(vec3(.10,.05,.26),vec3(.15,.08,.36),dice(id));
		light = tone*hot*.75*smoothstep(-.05,.16,d);
		tone *= on ? .55 : 1.;
		groove = vec3(.03,.01,.08);
		wide = .09; rough = .22;
		// Spots from the ball of mirrors wander over it.
		vec2 w = p*1.15+vec2(TIME*.42,sin(TIME*.31)*.8);
		vec2 g = fract(w)-.5-.30*(scatter(floor(w))-.5);
		light += vec3(1.,.95,.88)*smoothstep(.13,.03,length(g))*.34;
	} else if (pattern == 1) {
		// Fans, one over the other.
		vec2 q = p/.90; 
		float best = 0.; vec2 at = vec2(0.);
		for (int j = 1; j >= -1; j--) {
			float row = floor(q.y*2.)+float(j);
			float x = q.x-.5*mod(row,2.);
			vec2 c = vec2(fract(x)-.5,q.y-row*.5-.5);
			if (length(c) < .5) { best = length(c)*2.; at = vec2(floor(x),row); }
		}
		float ring = fract(best*3.);
		tone = best > .92 ? vec3(1.,.58,.10) : (mod(floor(best*3.),2.) < 1. ? vec3(.46,.02,.10) : vec3(.72,.05,.14));
		if (best < .24) { tone = vec3(1.,.72,.26); }
		d = min(abs(best-.92),min(abs(best-.24),abs(fract(best*3.+.5)-.5)/3.))*.45;
		wide = .07; rough = .85;
		groove = vec3(.16,.01,.05);
	} else if (pattern == 2) {
		vec2 c = p-vec2(.55,2.2);
		float r = length(c);
		vec3 s = stones(p*1.55);
		d = s.x/1.55;
		float k = dice(s.yz);
		tone = mix(vec3(.030,.045,.24),vec3(.075,.12,.46),dice(s.yz+4.));
		if (k > .90) { tone = vec3(1.,.72,.22); light = tone*(.25+.25*sin(TIME*1.7+k*400.)); }
		else if (k > .84) { tone = vec3(.72,.82,1.); }
		// Two golden rings, like the orbits on a map of the sky.
		for (int i = 0; i < 2; i++) {
			float ring = .075-abs(r-(3.4+1.55*float(i)));
			if (ring > 0.) { tone = vec3(1.,.62,.13); d = ring; } else { d = min(d,-ring); }
		}
		wide = .08; rough = .34;
		groove = vec3(.012,.012,.07);
	} else if (pattern == 3) {
		vec3 s = stones(p*.80);
		d = s.x/.80;
		tone = mix(vec3(.30,.13,.36),vec3(.46,.23,.46),dice(s.yz));
		wide = .16; rough = .7;
		groove = vec3(.10,.03,.14);
		// Coins, deeper and deeper toward the walls.
		float deep = smoothstep(1.7,3.4,abs(p.x-.2))+smoothstep(1.2,-.6,p.y)+.35*sin(p.x*1.7+2.)*sin(p.y*1.3);
		for (int i = 0; i < 3; i++) {
			vec2 q = (p+vec2(3.7,1.9)*float(i))*3.4;
			vec2 id = floor(q);
			vec2 f = fract(q)-.5-.34*(scatter(id+float(i)*11.)-.5);
			float coin = .40-length(f);
			if (coin > 0. && dice(id+float(i)*5.+.7) < deep*.62+.04) {
				tone = (coin > .10 && coin < .135) ? vec3(.80,.36,.02) : mix(vec3(1.,.55,.06),vec3(1.,.72,.20),dice(id+2.));
				d = coin/3.4; wide = .035; rough = .30;
				groove = vec3(.42,.16,.02);
				light = tone*.10;
			}
		}
	} else if (pattern == 4) {
		vec3 s = stones(p*1.02);
		d = s.x/1.02;
		tone = mix(vec3(.10,.30,.44),vec3(.26,.56,.60),dice(s.yz));
		float moss = smoothstep(.55,.80,dice(s.yz+9.));
		tone = mix(tone,vec3(.20,.55,.22),moss);
		wide = .17; rough = .24+.4*moss;
		groove = vec3(.02,.12,.14);
		float w = 0.;
		for (int i = 0; i < 3; i++) {
			float a = float(i)*2.1+.4;
			w += sin(dot(p,vec2(cos(a),sin(a)))*(2.4+.7*float(i))+TIME*(.7+.2*float(i))+sin(p.x*1.3+TIME*.4+float(i))*1.2);
		}
		light = vec3(.35,1.,.95)*pow(max(0.,1.-abs(w)*.55),3.)*.22;
	} else if (pattern == 6) {
		// Three lanes between yellow lines, on green and cream tiles.
		vec2 q = p/.70;
		vec2 id = floor(q);
		vec2 f = (q-id-.5)*.70;
		d = -rbox(f,vec2(.338),.06);
		tone = mod(id.x+id.y,2.) < 1. ? vec3(.86,.80,.62) : vec3(.12,.40,.25);
		tone *= mix(.90,1.06,dice(id));
		wide = .07; rough = .40;
		groove = vec3(.05,.10,.08);
		float x = abs(p.x);
		float line = max(.055-abs(x-.525),.055-abs(x-1.60));
		if (line > -.02 && p.y > .6) {
			float dash = abs(fract(p.y/1.4)-.5)*1.4-.18;
			float in_ = min(line,dash);
			if (in_ > 0.) { tone = vec3(1.,.70,.06); d = in_; wide = .05; }
		}
		// An arrow in every lane: this way to the till.
		vec2 c = vec2(p.x-1.05*floor(p.x/1.05+.5),mod(p.y-.6,3.2)-1.6);
		float head = min((c.y+.44)-abs(c.x)*1.25,-.06-c.y);
		float stem = min(.075-abs(c.x),min(c.y+.06,.42-c.y));
		float sign_ = max(head,stem);
		if (sign_ > 0. && abs(p.x) < 1.58 && p.y > .6) { tone = vec3(1.,.70,.06); d = sign_; wide = .05; }
	} else {
		// A chessboard somebody has stirred.
		vec2 c = p-vec2(.55,2.3);
		float r = length(c);
		float a = atan(c.x,-c.y)+.55*log(r+.25);
		float part = r < 2.7 ? 8. : (r < 5.4 ? 16. : 32.);
		float ring = log2(max(r,.05)/.675)*2.;
		float u = a/6.2831853*part;
		vec2 id = vec2(floor(u),floor(ring));
		vec2 f = vec2(fract(u)-.5,fract(ring)-.5);
		d = min((.5-abs(f.x))*6.2831853*r/part,(.5-abs(f.y))*r*.35);
		tone = mod(id.x+id.y,2.) < 1. ? vec3(.86,.82,1.) : vec3(.10,.05,.26);
		wide = .09; rough = .20;
		groove = vec3(.05,.03,.14);
		vec3 up = (INV_VIEW_MATRIX*vec4(reflect(-VIEW,NORMAL),0.)).xyz;
		light = tone*smoothstep(.6,.96,sin(atan(up.x,-up.z)*8.+p.x*.7))*smoothstep(.02,.35,up.y)*.20;
	}
	LAY(tone,d,wide,rough,groove)
	EMISSION += light;
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
