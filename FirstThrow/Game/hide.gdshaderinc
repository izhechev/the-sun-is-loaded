// The hide of a sculpted monster. Colour and fine surface were baked in Blender, see Sculpt/clay.py.
#include "res://space.gdshaderinc"
uniform sampler2D tone : source_color, repeat_disable, filter_linear_mipmap_anisotropic; // alpha: 1 minus the fire in the cracks
uniform sampler2D relief : repeat_disable, filter_linear_mipmap_anisotropic; // bend in x and y, light with the mouth open, light with it shut
uniform float rough = .75;
uniform float shine = .30;
uniform float depth = 1.;
uniform float least = .05;   // it never gets darker than this
uniform float gape = 0.;     // how far the mouth is open
uniform float rim = 0.;      // light along the edge
uniform vec3 rim_tone = vec3(.55,.62,.95);
uniform float soak = 0.;     // light that sinks into flesh and teeth
uniform vec3 under = vec3(1.,.16,.10);
uniform float power = 1.;    // of the fire in the cracks
uniform vec3 tint = vec3(1.);
uniform vec3 cool = vec3(1.1,.055,.010);  // the edge of that fire
uniform vec3 hot = vec3(3.1,1.05,.16);    // and its middle
uniform float flicker = 0.;
uniform float heat = 0.;     // something burns inside it
uniform float hit = 0.;
uniform float blaze = 0.;    // a fire down the throat, at `gullet`
uniform vec3 gullet = vec3(0.);
// Strings of flesh between two jaws. COLOR.r says how much each point belongs to the lower one.
uniform bool strung = false;
uniform vec3 hinge = vec3(0.);
uniform vec3 slide = vec3(0.);
uniform float made = 0.;     // the angle they were modelled at
uniform float turn = 0.;     // the angle of the jaw now
#ifdef THIN
uniform float flutter = 0.;  // how far the loose edge waves
uniform float through = 0.;  // light from behind
uniform float root = .5;     // still up to here, along x
#endif
varying vec3 place;

vec3 swing(vec3 p, float a) {
	p -= hinge;
	return vec3(p.x,p.y*cos(a)-p.z*sin(a),p.y*sin(a)+p.z*cos(a))+hinge;
}
void vertex() {
	if (strung) {
		VERTEX = mix(VERTEX,swing(swing(VERTEX,-made),turn)+slide,COLOR.r);
	}
#ifdef THIN
	float loose = max(0.,abs(VERTEX.x)-root);
	VERTEX.z += flutter*loose*(sin(TIME*2.3+VERTEX.x*4.1+VERTEX.y*5.)+.5*sin(TIME*4.7-VERTEX.x*7.3+VERTEX.y*9.));
#endif
	place = VERTEX;
}
uniform float burnt = 0.;     // 1 makes it the shadow of itself
void fragment() {
	vec4 paint = texture(tone,UV);
	paint.rgb = to_light(paint.rgb);
	paint.rgb = mix(paint.rgb,vec3(.018,.009,.042)+dot(paint.rgb,vec3(.30,.55,.15))*vec3(.090,.040,.175),burnt);
	vec4 form = texture(relief,UV);
	vec2 bend = (form.rg*2.-1.)*depth;
	vec3 n = normalize(TANGENT*bend.x+BINORMAL*bend.y+NORMAL*sqrt(max(.04,1.-dot(bend,bend))));
	// A bump that faces away from the camera makes the highlight overflow.
	n = normalize(n+VIEW*max(0.,.12-dot(n,VIEW)));
	NORMAL = n;
	float shade = least+(1.-least)*mix(form.a,form.b,gape);
	float edge = 1.-clamp(dot(n,VIEW),0.,1.);
	ALBEDO = paint.rgb*mix(.40,1.,shade);
	ROUGHNESS = rough;
	SPECULAR = shine;
	AO = shade;
	AO_LIGHT_AFFECT = .55;
	float fire = 1.-paint.a;
	fire *= fire*.35+.65;
	if (flicker > 0.) {
		// It eats its way along: bright here, almost out there.
		vec2 p = place.xy*9.;
		fire *= 1.+flicker*(.55*sin(p.x*1.7+p.y*2.3-TIME*2.6)*sin(p.y*3.1-p.x+TIME*1.7)+.35*sin(p.x*5.3-p.y*4.1+TIME*5.2));
	}
	EMISSION = fire*power*tint*mix(cool,hot,smoothstep(.20,.95,fire));
	EMISSION += rim_tone*rim*edge*edge*edge*shade;
	EMISSION += burnt*shade*vec3(2.1,.66,.10)*edge*edge*edge;
	EMISSION += paint.rgb*under*soak*(.30+.70*edge)*shade;
	EMISSION += heat*vec3(1.9,.42,.05)*(.012+.22*smoothstep(.75,.15,form.b)*step(form.b,.75));
	// A hit runs along its edges like hot light. The hide underneath stays what it is.
	EMISSION += hit*(paint.rgb*.8*shade+vec3(1.,.34,.09)*(.05+1.5*edge*edge*edge));
#ifdef THIN
	BACKLIGHT = paint.rgb*through;
	EMISSION += paint.rgb*through*.16;
#endif
	if (blaze > 0.) {
		// Rings of light run down the throat to the fire at the end of it.
		float away = length((place-gullet)*vec3(1.,1.,.80));
		float rings = .5+.5*sin(away*17.+TIME*6.);
		EMISSION += blaze*(vec3(.62,.045,.012)*(.25+.75*rings)*smoothstep(1.75,.25,away)+vec3(2.6,.92,.14)*exp(-away*away*5.5)*(.92+.08*sin(TIME*11.)));
	}
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
