shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// A fire behind a crack in the stone. The crack gives it its outline, `open` closes it like a pair of lids.
// The pupil is a blade that stands upright and follows you.
uniform float open = 1.;
uniform vec2 size = vec2(.5,.2); // half the width and height, in metres
uniform float tilt = 0.;     // of the crack
uniform float slit = .4;
uniform float heat = 0.;     // rage: from orange to white-hot
uniform float seed = 0.;
uniform vec2 look = vec2(0.);
float hash(vec2 p) { return fract(sin(dot(p,vec2(41.3,289.1)))*4375.5); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void fragment() {
	vec2 p = (UV-.5)*vec2(2.,-2.);
	vec2 q = p*size;
	q = vec2(q.x*cos(tilt)-q.y*sin(tilt),q.x*sin(tilt)+q.y*cos(tilt));
	float lick = noise(vec2(q.x*11.+seed,q.y*9.-TIME*2.6))*.6+noise(vec2(q.x*24.-seed,q.y*20.-TIME*4.4))*.4;
	float lens = max(0.,1.-p.x*p.x);
	float inside = 1.12*open*lens-abs(p.y)+.16*(lick-.5)*open;
	float body = smoothstep(-.02,.12,inside)*step(.02,open);
	// Hottest in the middle.
	float deep = smoothstep(.0,.75,inside)*lens;
	vec3 fire = mix(vec3(.80,.035,.004),vec3(2.2,.46,.03),smoothstep(0.,.45,deep));
	fire = mix(fire,vec3(3.1,1.9,.55),smoothstep(.40,1.05,deep+.42*heat+.24*(lick-.5)));
	fire *= .84+.34*lick+.35*heat;
	vec2 at = q-look;
	float blade = (.013+.050*slit)*sqrt(max(0.,1.-pow(at.y/(size.y*1.35),2.)));
	float pupil = 1.-smoothstep(-.004,.006,abs(at.x)-blade);
	fire *= 1.-pupil*.99;
	fire += vec3(2.6,1.2,.25)*exp(-60.*max(0.,abs(at.x)-blade))*(1.-pupil)*(.30+.65*heat)*step(.001,blade);
	ALBEDO = fire*body;
	ALBEDO = to_screen(ALBEDO);
}
