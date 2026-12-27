shader_type spatial;
render_mode unshaded, fog_disabled;
#include "res://space.gdshaderinc"
// Calm water in clear colours. The moon and every lantern lie on it as fat glints.
#include "res://heavens.gdshaderinc"
const int MOST = 32;
uniform vec4 lamps[MOST];
uniform int lit = 0;
uniform float lamps_on = 1.;
uniform vec3 deep = vec3(.045,.050,.36);
uniform vec3 pale = vec3(.12,.16,.66);
uniform vec3 lamplight = vec3(1.25,.52,.16);
uniform vec3 path_light = vec3(1.35,1.05,.66);
uniform vec3 glint = vec3(.52,.56,1.05);
varying vec3 world;
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }

void fragment() {
	vec3 to = world-CAMERA_POSITION_WORLD;
	float far = length(to);
	vec3 v = to/far;
	vec2 q = world.xz;
	float t = TIME;
	float swell = sin(q.x*.55+.6*sin(q.y*.45+t*.3)+t*.35)+sin(q.y*.80+.7*sin(q.x*.5-t*.25)-t*.3);
	vec3 c = mix(deep,pale,smoothstep(-1.5,1.6,swell)*exp(-far*.012));
	float low = pow(1.-clamp(-v.y,0.,1.),5.);
	c = mix(c,backdrop(max(0.,-v.y)*1.2)*.92,.72*low);
	// Glints: short fat bars, in rows that get longer with the distance so they never shimmer.
	float row = max(1.,far*.055);
	float level = floor(log2(row)); float k = exp2(level);
	float light = 0., gold = 0., warm = 0.;
	for (int i=0;i<2;i++) {
		float size = k*(i==0 ? 1. : 2.);
		float share = i==0 ? 1.-fract(log2(row)) : fract(log2(row));
		vec2 g = q/size*vec2(.52,1.55)+vec2(.35*sin(q.y/size*.9+t*.4),t*.09);
		vec2 cell = floor(g); vec2 f = fract(g)-.5;
		float pick = speck(cell+17.);
		float bar = length(vec2(max(0.,abs(f.x)-.24*pick-.05),f.y*1.1))-.055-.05*pick;
		float soft = .03+fwidth(g.y)*.6;
		float on = smoothstep(soft*.5,-soft*.5,bar)*share;
		light += on*step(.62,pick);
		gold += smoothstep(soft*.5,-soft*.5,bar-.055)*share*step(.18,pick);
		warm += on;
	}
	// The path of the moon.
	float side = atan(v.x,-v.z)-MOON_AT.x;
	float path = smoothstep(.15+.02*orb_size,.03,abs(side))*step(v.z,0.);
	c = mix(c,glint,light*(.34+.16*sin(t*.9+q.x)));
	c = mix(c,path_light,clamp(gold,0.,1.)*path*.88);
	// Lanterns: a soft pool, and glints in it.
	vec3 r = vec3(v.x,abs(v.y)+.004,v.z);
	float pool = 0.;
	for (int i=0;i<lit;i++) {
		vec3 d = lamps[i].xyz-world;
		float along = dot(d,r);
		if (along < 0.) { continue; }
		vec3 miss = d-along*r;
		float wide = .16+.020*along;
		pool += lamps[i].w*exp(-dot(miss.xz,miss.xz)/(wide*wide)*.5)*exp(-miss.y*miss.y*1.6);
	}
	pool = min(pool,1.2)*lamps_on;
	c = mix(c,lamplight,clamp(pool*(.30+.55*clamp(gold+warm,0.,1.)),0.,.92));
	// The stage and the causeway shade the water beside them.
	float dais = length(world.xz-vec2(0.,1.4))-4.75;
	float road = max(abs(world.x)-2.65,max(5.-world.z,world.z-17.));
	c *= mix(.45,1.,smoothstep(-.1,.7,min(dais,road)));
	ALBEDO = c;
	ALBEDO = to_screen(ALBEDO);
}
