shader_type spatial;
render_mode specular_schlick_ggx;
#include "res://space.gdshaderinc"
// The skin of a monster: one smooth colour that runs into the next, blown up and shiny. Painted in Blender, see Sculpt/bubble.py.
#include "res://bubble.gdshaderinc"
uniform sampler2D tone : source_color, repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D shade : repeat_disable, filter_linear_mipmap_anisotropic; // light, glow, and what may flutter
uniform float rough = .26;
uniform float inner = .16;    // light of its own
uniform vec3 rim_tone = vec3(.75,.80,1.);
uniform float rim = .40;
uniform float glow = 1.;
uniform vec3 cool = vec3(1.2,.30,.03);
uniform vec3 hot = vec3(2.6,1.4,.30);
uniform float flicker = 0.;
uniform float flutter = 0.;   // how far the loose edge waves
uniform float root = .5;      // still up to here, along x
uniform float hit = 0.;
uniform float sway = 0.;      // how far the tips of a flame lean, and in which colour everything that glows burns
uniform mat3 dye = mat3(1.);
uniform mat3 kin = mat3(1.);  // turns every clear colour, but leaves white, black and grey: brothers and sisters of one mould
uniform float burnt = 0.;     // 1 makes it the shadow of itself: black, and only its edge still glows
uniform float gild = -99.;    // up to this height, seen from the floor, it has turned to gold
varying float tall;
varying vec3 place;

void vertex() {
	float loose = max(0.,abs(VERTEX.x)-root);
	VERTEX.z += flutter*loose*(sin(TIME*2.3+VERTEX.x*3.1+VERTEX.y*3.)+.35*sin(TIME*4.1-VERTEX.x*5.3+VERTEX.y*6.));
	float high = max(0.,VERTEX.y);
	VERTEX.x += sway*high*high*(sin(TIME*2.6-VERTEX.y*4.)+.5*sin(TIME*4.3-VERTEX.y*6.+VERTEX.z*5.));
	VERTEX.z += sway*.6*high*high*sin(TIME*2.1-VERTEX.y*3.5+1.);
	place = VERTEX;
	tall = (MODEL_MATRIX*vec4(VERTEX,1.)).y;
}
void fragment() {
	vec3 paint = to_light(texture(tone,UV).rgb);
	vec3 form = texture(shade,UV).rgb;
	float most = max(paint.r,max(paint.g,paint.b));
	paint = mix(paint,max(vec3(0.),kin*paint),smoothstep(.25,.75,(most-min(paint.r,min(paint.g,paint.b)))/max(most,.001)));
	paint = mix(paint,max(vec3(0.),dye*paint),smoothstep(.10,.35,form.g));
	float gold = 1.-smoothstep(gild-.05,gild+.05,tall);
	paint = mix(paint,vec3(1.,.52,.055)*(.45+.75*dot(paint,vec3(.30,.55,.15))),gold);
	paint = mix(paint,vec3(.018,.009,.042)+dot(paint,vec3(.30,.55,.15))*vec3(.090,.040,.175),burnt);
	vec3 n = normalize(NORMAL);
	n = normalize(n+VIEW*max(0.,.10-dot(n,VIEW)));
	NORMAL = n;
	float open = .28+.72*form.r;
	float edge = 1.-clamp(dot(n,VIEW),0.,1.);
	float fire = form.g*(1.+flicker*.30*sin(place.x*9.+place.y*7.-TIME*2.4));
	ALBEDO = paint;
	EMISSION = paint*inner*(.55+.45*open)*(.7+.9*edge*edge);
	EMISSION += fire*fire*glow*max(vec3(0.),dye*mix(cool,hot,smoothstep(.30,.95,fire)));
	EMISSION += mix(rim_tone,film(edge,n),.35)*rim*pow(edge,3.5)*open;
	EMISSION += mix(paint,vec3(1.),.70)*window_light(n,VIEW)*.70*(.45+.55*open);
	EMISSION += vec3(2.4,1.5,.45)*exp(-pow((tall-gild)*9.,2.));
	EMISSION += burnt*open*(vec3(2.1,.66,.10)*pow(edge,3.2)+vec3(.55,.06,.30)*pow(edge,1.5)*.35);
	EMISSION += hit*(paint*.8+vec3(1.,.50,.24)*(.06+1.2*edge*edge*edge));
	ROUGHNESS = mix(rough,.22,gold);
	METALLIC = .55*gold;
	SPECULAR = .45;
	AO = open;
	AO_LIGHT_AFFECT = .35;
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
void light() {
	float d = dot(NORMAL,LIGHT);
	float round_ = smoothstep(-.42,.92,d);
	float seen = LIGHT_IS_DIRECTIONAL ? mix(.42,1.,ATTENUATION) : ATTENUATION;
	// Where the light fades out it takes on a warm blush, never black.
	DIFFUSE_LIGHT += LIGHT_COLOR/PI*seen*round_*mix(blush*1.25,vec3(1.),smoothstep(0.,.75,round_));
	float g = ROUGHNESS*ROUGHNESS;
	SPECULAR_LIGHT += LIGHT_COLOR/PI*ATTENUATION*SPECULAR_AMOUNT*.10*pow(max(0.,dot(NORMAL,normalize(VIEW+LIGHT))),2./max(.004,g*g))/max(.03,g);
}
