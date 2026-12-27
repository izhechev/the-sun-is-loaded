shader_type spatial;
render_mode unshaded, fog_disabled;
// Still black water: it mirrors the sky, stretches every lantern into a trembling streak and calms with distance.
#include "res://heavens.gdshaderinc"
const int MOST = 28;
uniform vec4 lamps[MOST];
uniform int lit = 0;
uniform vec3 deep = vec3(.004,.012,.040);
uniform vec3 lamplight = vec3(1.9,.62,.16);
uniform vec3 path_light = vec3(1.5,.92,.52);
uniform float mirror = .10;
varying vec3 world;
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float swell(vec2 p) {
	return haze(p,4096.)*.62+haze(p*2.1+7.,4096.)*.38;
}
void fragment() {
	vec3 to = world-CAMERA_POSITION_WORLD;
	float far = length(to);
	vec3 v = to/far;
	vec2 p = world.xz+vec2(200.);
	float t = TIME*.35;
	const float e = .06;
	// Two layers of ripples. The fine one fades out before it can shimmer into a moire.
	float fine = exp(-far*.10);
	float broad = exp(-far*.018);
	vec2 a = p*vec2(.55,1.15)+vec2(t*.6,t*.35);
	vec2 b = p*vec2(1.9,3.7)-vec2(t*.9,t*.5);
	float a0 = swell(a), b0 = haze(b,4096.);
	vec2 slope = vec2(swell(a+vec2(e,0.))-a0,swell(a+vec2(0.,e))-a0)/e*.060*broad;
	slope += vec2(haze(b+vec2(e,0.),4096.)-b0,haze(b+vec2(0.,e),4096.)-b0)/e*.022*fine;
	vec3 n = normalize(vec3(-slope.x,1.,-slope.y));
	vec3 r = reflect(v,n);
	r.y = abs(r.y)+.004;
	float f = .05+.95*pow(1.-clamp(-dot(v,n),0.,1.),4.);
	vec3 c = mix(deep,min(heavens(normalize(r),false),vec3(1.4)),clamp(mirror+f*1.05,0.,1.));
	// The moon lays a broken path across the lake.
	float path = max(0.,dot(normalize(r),MOON_DIR));
	c += path_light*(.55*pow(path,900.)+.12*pow(path,60.))*(.5+.9*smoothstep(.45,.75,a0));
	for (int i=0;i<lit;i++) {
		vec3 d = lamps[i].xyz-world;
		float along = dot(d,r);
		if (along < 0.) { continue; }
		vec3 miss = d-along*r;
		float wide = .055+.018*along;
		float glow = exp(-dot(miss.xz,miss.xz)/(wide*wide)*.45)*exp(-abs(miss.y)*1.5);
		c += lamplight*lamps[i].w*glow*(.55+.7*b0);
	}
	// The dais and the causeway shade the water beside them.
	float dais = length(world.xz-vec2(0.,1.4))-4.4;
	float road = max(abs(world.x)-2.45,max(5.-world.z,world.z-17.));
	c *= mix(.22,1.,smoothstep(-.1,1.0,min(dais,road)));
	ALBEDO = c;
}
