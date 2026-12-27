shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://space.gdshaderinc"
// The metal on the boss: worn gold with a grain. Everything else in the rooms wears ornament.gdshader.
uniform float metal = 0.;
uniform float rough = .6;
uniform float shine = .4;
uniform float grain = .16;
uniform float glow = 0.;
uniform float beat = 0.;
uniform float sway = 0.;
uniform float velvet = 0.;
uniform float through = 0.;
uniform float night = 0.;
uniform vec3 night_low = vec3(.010,.006,.020);
uniform vec3 night_high = vec3(.30,.20,.44);
uniform mat3 dye = mat3(1.);   // turns every colour of the room
uniform float snow = 0.;       // lies on whatever faces up
uniform float arch = 0.;       // bends a long thing that lies along X: upward, in radians over a length of ten
uniform float trail = 0.;      // and sideways
uniform float straight = 0.;   // this much of it stays straight
varying vec3 world;

float hash(vec3 p) {
	p = fract(p*.3183099+vec3(.1,.2,.3));
	p *= 17.;
	return fract(p.x*p.y*p.z*(p.x+p.y+p.z));
}

float noise(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(mix(hash(i),hash(i+vec3(1,0,0)),f.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),f.x),mix(hash(i+vec3(0,1,1)),hash(i+vec3(1,1,1)),f.x),f.y),f.z);
}

// Along the arc of a circle. `p` is the length along the bend and the height above it.
void bend(inout vec2 p, inout vec2 n, float k) {
	float x = p.x-straight;
	if (x > 0.) {
		float c = cos(k*x), s = sin(k*x);
		p = vec2(straight+s/k-p.y*s,(1.-c)/k+p.y*c);
		n = vec2(n.x*c-n.y*s,n.x*s+n.y*c);
	}
}

void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if (abs(arch) > .001) {
		vec2 p = VERTEX.xy, n = NORMAL.xy;
		bend(p,n,arch*.1);
		VERTEX.xy = p; NORMAL.xy = n;
	}
	if (abs(trail) > .001) {
		vec2 p = VERTEX.xz, n = NORMAL.xz;
		bend(p,n,trail*.1);
		VERTEX.xz = p; NORMAL.xz = n;
	}
	if (sway > 0.) {
		float t = TIME*1.15+world.x*1.3+world.z*.8;
		VERTEX.x += sway*.016*sin(t)*sin(world.y*.9+.3);
		VERTEX.z += sway*.009*cos(t*1.37);
	}
}

void fragment() {
	// Clamped: edges seen side-on can stretch painted colours past white and set off the glow.
	vec4 paint = clamp(COLOR,0.,1.);
	vec3 tone = paint.rgb*paint.rgb;
	float shade = paint.a;
	vec3 up = normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz);
	float patina = noise(world*2.6)*.55+noise(world*9.7)*.30+noise(world*33.)*.15;
	tone *= mix(1.-grain,1.+grain*.75,patina);
	if (night > 0.) {
		float value = clamp(dot(tone,vec3(.34,.54,.12))*1.35,0.,1.);
		tone = mix(tone,mix(night_low,night_high,value),night);
	}
	tone = max(dye*tone,vec3(0.));
	float rim = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	ALBEDO = tone*mix(.42,1.,shade);
	METALLIC = metal;
	ROUGHNESS = clamp(rough+.34*(patina-.5)*(1.-.4*metal),.06,1.);
	SPECULAR = shine;
	AO = shade;
	AO_LIGHT_AFFECT = .30;
	BACKLIGHT = tone*through;
	// Metal keeps a soft top light so gold still reads in a dim room.
	EMISSION = tone*shade*metal*(.05+.17*smoothstep(-.3,.95,up.y));
	EMISSION += tone*shade*velvet*rim;
	EMISSION += tone*glow*(1.+beat*sin(TIME*2.4+world.x*2.+world.y*3.));
	if (snow > 0.) {
		float lies = clamp(snow*max(smoothstep(.10,.58,up.y+.55*(patina-.5)),.35*step(.001,through)*(.5+patina)),0.,1.);
		ALBEDO = mix(ALBEDO,vec3(.70,.80,.92)*(.86+.22*patina)*mix(.6,1.,shade),lies);
		METALLIC *= 1.-lies;
		ROUGHNESS = mix(ROUGHNESS,.92,lies);
		EMISSION = mix(EMISSION,vec3(.07,.10,.15),lies);
	}
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
