shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// A silent film in black and white, twelve pictures a second. The moon chases the sun. Then the sun has had enough, swells up and pops,
// and it is the moon that runs. A hole closes around the last picture, and it starts again.
uniform float power = 1.15;
const float ROUND = 25.;

float dice(float n) { return fract(sin(n*91.345)*47453.5453); }
float seg(vec2 p, vec2 a, vec2 b) {
	vec2 q = p-a, l = b-a;
	return length(q-l*clamp(dot(q,l)/dot(l,l),0.,1.));
}
mat2 turn(float a) { return mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a))); }
// A shape with an ink line around it. `d` is below zero inside.
void ink(inout float g, float d, float fill, float line, float s) {
	g = mix(g,.045,1.-smoothstep(-s,s,d-line));
	g = mix(g,fill,1.-smoothstep(-s,s,d));
}
// A leg like a piece of hose, with a big shoe on it.
void leg(inout float g, vec2 p, vec2 hip, vec2 foot, float way, float s) {
	vec2 knee = (hip+foot)*.5+vec2(way*.06,.02);
	ink(g,min(seg(p,hip,knee),seg(p,knee,foot))-.020,.045,.004,s);
	vec2 q = (p-foot-vec2(way*.045,.012))*vec2(1.,1.65);
	ink(g,length(q)-.082,.93,.018,s);
}
void hand(inout float g, vec2 p, vec2 from, vec2 to, float s) {
	ink(g,seg(p,from,to)-.017,.045,.004,s);
	ink(g,length(p-to)-.058,.97,.016,s);
}
// An eye with a slice of pie missing.
void eye(inout float g, vec2 p, vec2 at, vec2 size, float look, float s) {
	vec2 q = (p-at)/size;
	ink(g,(length(q)-1.)*size.x,.98,.012,s);
	vec2 w = (p-at-vec2(look*size.x*.30,-size.y*.12))/(size*.62);
	float a = atan(w.y,w.x*look);
	g = mix(g,.045,(1.-smoothstep(1.-s*8.,1.+s*8.,length(w)))*step(.45,abs(a-.62)));
}
void sun(inout float g, vec2 p, float r, float t, float way, float fear, float mood, float s) {
	float step_ = t*11.;
	p.y -= .040*abs(sin(step_));
	if (fear > .01) {
		for (int i=0;i<2;i++) {
			float a = step_+3.1416*float(i);
			leg(g,p,vec2(.07*(float(i)*2.-1.),-r*.8),vec2(way*.19*sin(a),-r-.17+.10*max(0.,cos(a))),way,s);
		}
	} else {
		leg(g,p,vec2(-.09,-r*.8),vec2(-.13,-r-.17),-1.,s);
		leg(g,p,vec2(.09,-r*.8),vec2(.13,-r-.17),1.,s);
	}
	// Rays.
	float a = atan(p.y,p.x)+t*.9;
	float part = 6.2831853/11.;
	float k = (fract(a/part)-.5)*part;
	float d = length(p);
	vec2 q = vec2(d*cos(k)-r-.075,d*sin(k));
	ink(g,length(q*vec2(.62,1.))-.042,.90,.017,s);
	ink(g,d-r,.97,.020,s);
	hand(g,p,vec2(way*r*.75,-.02),vec2(way*(r+.12),.06+.09*sin(step_)*fear+.10*(1.-fear)),s);
	hand(g,p,vec2(-way*r*.75,-.02),vec2(-way*(r+.12),.06-.09*sin(step_)*fear+.10*(1.-fear)),s);
	vec2 e = vec2(way*r*.10,r*.18);
	eye(g,p,e+vec2(-r*.26,0.),vec2(r*.19,r*.31),fear > .5 ? -way : way,s);
	eye(g,p,e+vec2(r*.26,0.),vec2(r*.19,r*.31),fear > .5 ? -way : way,s);
	// It screams, or it smiles.
	vec2 m = p-vec2(way*r*.10,-r*.40);
	if (mood > .5) {
		ink(g,max(length(m*vec2(.8,1.))-r*.30,m.y-r*.02),.045,.010,s);
	} else {
		ink(g,length(m*vec2(1.,.8))-r*(.17+.05*sin(step_*2.)),.045,.010,s);
	}
}
void moon(inout float g, vec2 p, float t, float way, float fear, float s) {
	float step_ = t*10.;
	p.y -= .045*abs(sin(step_));
	for (int i=0;i<2;i++) {
		float a = step_+3.1416*float(i);
		leg(g,p,vec2(-way*.10+.06*(float(i)*2.-1.),-.30),vec2(way*.21*sin(a)-way*.08,-.51+.10*max(0.,cos(a))),way,s);
	}
	// A crescent that opens toward where it runs. Its mouth snaps.
	float bite = .5+.5*sin(step_);
	vec2 q = p;
	float body = length(q)-.36;
	vec2 c = q-vec2(way*(.24+.03*bite),-.02);
	float cut = .27-length(c*vec2(1.,1.-.18*bite));
	// Teeth stand in the opening.
	float a = atan(c.y,-c.x*way);
	float n = 13.;
	float tooth = abs(fract(a*n/3.1416)-.5)*2.;
	cut -= (1.-tooth)*.060*smoothstep(1.25,.95,abs(a))*(1.-fear);
	ink(g,max(body,cut),.86,.020,s);
	hand(g,p,vec2(-way*.10,-.08),vec2(way*.26,.02+.11*sin(step_*.5+.6)),s);
	vec2 e = p-vec2(-way*.17,.13);
	eye(g,e,vec2(0.),vec2(.058,.085),way,s);
	// A brow that means it.
	ink(g,seg(e,vec2(-way*.10,.16+.05*fear),vec2(way*.08,.09+.10*fear))-.016,.045,.004,s);
}
float digit(vec2 p, int n) {
	// Three, two, one, out of fat lines.
	float d = 9.;
	if (n == 1) { return min(seg(p,vec2(0.,.30),vec2(0.,-.30)),seg(p,vec2(0.,.30),vec2(-.12,.18))); }
	d = min(d,min(seg(p,vec2(-.16,.30),vec2(.16,.30)),seg(p,vec2(.16,.30),vec2(.16,.0))));
	d = min(d,min(seg(p,vec2(-.16,.0),vec2(.16,.0)),seg(p,vec2(-.16,-.30),vec2(.16,-.30))));
	return min(d,n == 3 ? seg(p,vec2(.16,.0),vec2(.16,-.30)) : seg(p,vec2(-.16,.0),vec2(-.16,-.30)));
}
void fragment() {
	float frame = floor(TIME*12.);
	float t = mod(frame/12.,ROUND);
	vec2 p = (UV-.5)*vec2(3.493,-2.);
	p += .006*vec2(dice(frame)-.5,dice(frame+3.)-.5);
	float s = fwidth(p.y)*1.2+.002;
	float g = .80;
	if (t < 3.) {
		// The strip before the film.
		int n = 3-int(t);
		float u = fract(t);
		float a = atan(p.x,p.y)/6.2831853;
		a = a < 0. ? a+1. : a;
		g = a < u ? .50 : .74;
		g = mix(g,.10,1.-smoothstep(.008,.008+s,min(abs(p.x),abs(p.y))));
		g = mix(g,.97,1.-smoothstep(.016,.016+s,min(abs(length(p)-.66),abs(length(p)-.54))));
		g = mix(g,.05,1.-smoothstep(.060,.060+s,digit(p*.92,n)));
	} else {
		float run = t-3.;
		// Scenery that moves past: clouds, hills and round trees.
		float past = run < 10.5 ? run*.95 : (run < 15. ? 10.5*.95 : 10.5*.95-(run-15.)*.95);
		g = mix(.86,.66,smoothstep(1.,-.7,p.y));
		float cloud = 9.;
		for (int i=0;i<4;i++) {
			float x = mod(float(i)*1.31-past*.12+2.6,5.2)-2.6;
			vec2 q = p-vec2(x,.62-.17*mod(float(i),2.));
			cloud = min(cloud,min(length(q*vec2(1.,1.3))-.15,min(length(q-vec2(.17,-.03))-.105,length(q+vec2(.17,.03))-.11)));
		}
		ink(g,cloud,.97,.012,s);
		ink(g,p.y+.30-.17*sin((p.x+past*.35)*1.5)-.06*sin((p.x+past*.35)*3.7),.56,.014,s);
		for (int i=0;i<4;i++) {
			float x = mod(float(i)*1.37-past*.75+2.75,5.5)-2.75;
			vec2 q = p-vec2(x,-.36);
			ink(g,abs(q.x)-.028+max(0.,abs(q.y+.05)-.18)*9.,.20,.010,s);
			ink(g,length(q-vec2(0.,.24))-.17-.03*mod(float(i),2.),.40,.016,s);
		}
		float ground = p.y+.60-.018*sin((p.x+past)*4.);
		ink(g,ground,.90,.018,s);
		float dash = abs(fract((p.x+past)*1.2)-.5);
		g = mix(g,.35,step(.36,dash)*(1.-smoothstep(.012,.012+s,abs(p.y+.80))));
		// Who runs, and from whom.
		if (run < 10.5) {
			float near = smoothstep(1.,9.5,run);
			moon(g,p-vec2(mix(-2.6,-.42,near)+.06*sin(run*1.7),-.075),t,1.,0.,s);
			sun(g,p-vec2(mix(.15,.62,near)+.10*sin(run*1.1),-.20),.23,t,1.,1.,0.,s);
		} else if (run < 15.) {
			float u = run-10.5;
			// It turns around, swells up and bursts.
			float full = smoothstep(.7,2.3,u);
			float r = .23+.42*full+.02*sin(u*30.)*full;
			moon(g,p-vec2(-.55-.75*smoothstep(1.,2.4,u),-.075),u < 1. ? t*.0+.3 : t*.35,1.,smoothstep(.8,1.2,u),s);
			if (u < 2.6) {
				sun(g,p-vec2(.62,-.20+(r-.23)),r,t*.2,-1.,0.,0.,s);
			} else {
				float v = u-2.6;
				float corn = 9.;
				for (int i=0;i<9;i++) {
					float a = float(i)*2.39996;
					float o = .52*sqrt(float(i)/9.)*(1.+.5*v);
					corn = min(corn,length(p-vec2(.62,.16)-o*vec2(cos(a),sin(a)))-.27+.05*v);
				}
				ink(g,corn,.98,.022,s);
				float burst = abs(fract(atan(p.y-.16,p.x-.62)*2.2282)-.5);
				g = mix(g,1.05,step(.38,burst)*step(.75,length(p-vec2(.62,.16)))*(1.-smoothstep(.2,.7,v)));
				g = mix(g,1.1,1.-smoothstep(0.,.17,v));
			}
		} else {
			float u = run-15.;
			sun(g,p-vec2(.55-.55*smoothstep(0.,4.,u),-.09),.34,t,-1.,1.,1.,s);
			moon(g,p-vec2(-1.15-.25*smoothstep(0.,3.,u)-1.2*smoothstep(3.4,5.,u),-.075),t*1.3,-1.,1.,s);
		}
		// The hole closes.
		float iris = mix(2.2,.0,smoothstep(20.,21.6,run));
		iris = max(iris,.20*step(20.6,run)*step(run,21.75));
		g = mix(g,.012,smoothstep(iris-s,iris+s,length(p-vec2(0.,.02))));
		g = mix(g,.012,1.-smoothstep(0.,.35,run));
	}
	// Dust, scratches and a lamp that is not quite steady.
	for (int i=0;i<3;i++) {
		float n = dice(floor(frame*.34)+float(i)*7.);
		float x = (dice(float(i)+floor(frame*.21))*2.-1.)*1.7;
		g = mix(g,mix(.15,1.,dice(n)),.45*step(.55,n)*(1.-smoothstep(.0035,.0035+s*.6,abs(p.x-x+.01*sin(p.y*3.+frame)))));
		vec2 q = p-vec2(dice(frame+float(i)*3.)*3.4-1.7,dice(frame*1.7+float(i))*2.-1.);
		g = mix(g,.10,.7*step(.62,dice(frame+float(i)*11.))*(1.-smoothstep(.013,.013+s,length(q*vec2(1.,.6)))));
	}
	g *= .94+.09*dice(frame*.77);
	g *= 1.-.34*smoothstep(.55,1.9,length(p*vec2(.86,1.)));
	ALBEDO = to_screen(max(vec3(0.),g*g)*vec3(1.04,.97,.84)*power);
}
