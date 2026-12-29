shader_type spatial;
render_mode specular_schlick_ggx;
#include "res://space.gdshaderinc"
// A ball covered in small square mirrors. Where the skin's mask is black it is an ordinary, shiny monster.
#include "res://bubble.gdshaderinc"
uniform sampler2D tone : source_color, repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D shade : repeat_disable, filter_linear_mipmap_anisotropic;
uniform float rows = 15.;
uniform float beat = 0.;      // 0 it only glitters, 1 it burns in all colours
uniform float hit = 0.;
uniform vec3 rim_tone = vec3(.75,.80,1.);
varying vec3 place;

void vertex() { place = VERTEX; }

vec3 hue(float h) { return clamp(abs(fract(vec3(h)+vec3(0.,.667,.333))*6.-3.)-1.,0.,1.); }
float chance(vec2 p) { return fract(sin(dot(p,vec2(12.98,78.23)))*43758.5); }

void fragment() {
	vec3 paint = to_light(texture(tone,UV).rgb);
	vec3 form = texture(shade,UV).rgb;
	float open = .28+.72*form.r;
	vec3 n = normalize(NORMAL);
	// Which little mirror this is, and which way it looks.
	vec3 d = normalize(place);
	float high = asin(clamp(d.y,-1.,1.))/3.14159+.5;
	float row = floor(high*rows);
	float lat = ((row+.5)/rows-.5)*3.14159;
	float many = max(4.,floor(cos(lat)*rows*2.));
	float turn = atan(d.x,d.z)/6.28318+.5;
	float col = floor(turn*many);
	vec2 cell = vec2(fract(turn*many),fract(high*rows));
	vec2 soft = fwidth(vec2(turn*many,high*rows))*1.2+.02;
	soft.x = min(soft.x,.4);
	vec2 joint = smoothstep(vec2(.05),vec2(.05)+soft,cell)*smoothstep(vec2(.05),vec2(.05)+soft,1.-cell);
	float lon = ((col+.5)/many-.5)*6.28318;
	float luck = chance(vec2(row,col));
	vec3 flat_ = normalize(vec3(sin(lon)*cos(lat),sin(lat),cos(lon)*cos(lat))+(vec3(luck,fract(luck*7.),fract(luck*13.))-.5)*.16);
	float ball = form.b;
	vec3 look = normalize((VIEW_MATRIX*MODEL_MATRIX*vec4(flat_,0.)).xyz);
	n = normalize(mix(n,look,ball*.92));
	NORMAL = n;
	float edge = 1.-clamp(dot(normalize(NORMAL),VIEW),0.,1.);
	vec3 r = reflect(-VIEW,n);
	// What it mirrors: a dark room with coloured lamps in it.
	float lamp = pow(.5+.5*sin(r.x*7.+r.y*5.+TIME*.7+luck*3.),6.);
	vec3 shine = mix(vec3(.10,.09,.30),vec3(.75,.85,1.3),smoothstep(-.5,.9,r.y))+hue(fract(r.x*.35+r.y*.25+luck*.25+TIME*.05))*lamp*1.5;
	float blink = step(.82,fract(luck*17.+floor(TIME*3.+luck*5.)*.37));
	vec3 party = hue(fract(luck+floor(TIME*4.)*.21))*(.5+1.4*blink);
	vec3 glass = mix(shine,party*1.6,beat*.75)+vec3(1.3)*blink*pow(1.-edge,2.)*.35;
	glass = mix(vec3(.04,.02,.12),glass,joint.x*joint.y);
	ALBEDO = mix(paint,glass*.30,ball);
	EMISSION = mix(paint*.16*(.55+.45*open)*(.7+.9*edge*edge),glass*.52*(.45+.55*open),ball);
	EMISSION += mix(rim_tone,film(edge,n),.35)*.40*pow(edge,3.5)*open*(1.-.5*ball);
	EMISSION += mix(paint,vec3(1.),.70)*window_light(normalize(NORMAL),VIEW)*.70*(1.-ball);
	EMISSION += hit*(paint*.6+vec3(1.,.50,.24)*(.10+1.1*edge*edge));
	ROUGHNESS = mix(.26,.16,ball);
	SPECULAR = .5;
	AO = open;
	AO_LIGHT_AFFECT = .35;
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
void light() {
	float round_ = smoothstep(-.42,.92,dot(NORMAL,LIGHT));
	float seen = LIGHT_IS_DIRECTIONAL ? mix(.42,1.,ATTENUATION) : ATTENUATION;
	DIFFUSE_LIGHT += LIGHT_COLOR/PI*seen*round_*mix(blush*1.25,vec3(1.),smoothstep(0.,.75,round_));
	SPECULAR_LIGHT += LIGHT_COLOR/PI*ATTENUATION*pow(max(0.,dot(NORMAL,normalize(VIEW+LIGHT))),60.)*1.2;
}
