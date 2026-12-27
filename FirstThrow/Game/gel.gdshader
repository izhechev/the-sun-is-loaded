shader_type spatial;
render_mode specular_schlick_ggx;
#include "res://space.gdshaderinc"
// The jelly's body: a gumdrop with bubbles rising inside. Its texture holds no colours but numbers: r how light the paint is,
// g how deep, b how pale. The room decides what that means, see KINDS in jelly.gd.
#include "res://bubble.gdshaderinc"
uniform sampler2D tone : repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D shade : repeat_disable, filter_linear_mipmap_anisotropic; // light, glow
uniform vec3 dark = vec3(.10,.003,.025);
uniform vec3 middle = vec3(.76,.043,.107);
uniform vec3 bright = vec3(1.,.48,.43);
uniform vec3 deep = vec3(.25,.005,.05);
uniform vec3 pale = vec3(1.,.87,.72);
uniform vec3 cool = vec3(.9,.16,.05);  // the edge of its glow
uniform vec3 hot = vec3(2.4,1.1,.45);  // and the middle
uniform float inner = .30;    // light of its own
uniform float molten = 0.;    // glowing blobs float inside it, like in a lava lamp
uniform float rough = .20;
uniform float power = 1.;
uniform float light_up = 0.;  // the sun flies past
uniform vec3 source = vec3(.5,.2,.3);
uniform float hit = 0.;
uniform float charge = 0.;
varying vec3 place;
varying flat vec3 eye;

void vertex() {
	place = VERTEX;
	eye = (inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz;
}
vec4 dice(vec3 c) {
	vec4 q = fract(vec4(dot(c,vec3(12.7,31.1,7.4)),dot(c,vec3(26.9,18.3,24.6)),dot(c,vec3(9.1,27.8,41.2)),dot(c,vec3(33.4,5.9,17.7)))*.1031);
	q += dot(q,q.wzxy+33.33);
	return fract((q.xxyz+q.yzzw)*q.zywx);
}
// Air bubbles on their way up, in three layers under the skin.
float fizz(vec3 p, vec3 ray) {
	float sum = 0.;
	for (int i=0;i<3;i++) {
		float k = float(i);
		vec3 q = p+ray*(.045+.085*k);
		q.y -= TIME*(.050+.022*k);
		q = q*(3.7+1.9*k)+k*7.3;
		vec3 c = floor(q);
		vec4 h = dice(c);
		if (h.w > .42) { continue; }
		vec3 f = q-c-.5-(h.xyz-.5)*.40;
		float r = .10+.19*h.w/.42;
		float t = length(f)/r;
		float ring = smoothstep(1.02,.90,t)*smoothstep(.45,.96,t);
		float spark = smoothstep(.34,.18,length(f.xy/r-vec2(-.38,.40)));
		sum += (.80*ring+1.1*spark*step(t,1.)+.14*step(t,1.))*(1.-.27*k);
	}
	return sum;
}
// Warm blobs that drift, melt together and part again.
float lamp(vec3 p, vec3 ray) {
	float sum = 0.;
	for (int i=0;i<7;i++) {
		float k = float(i);
		vec3 c = vec3(.36*sin(k*2.4+TIME*.13),-.10+.42*sin(TIME*(.21+.03*k)+k*1.9),.36*cos(k*2.4+TIME*.11));
		vec3 to = c-p;
		float d = length(to-ray*max(0.,dot(to,ray)));
		float r = .15+.06*sin(k*3.1);
		sum += r*r/(d*d+.004);
	}
	return smoothstep(.75,2.6,sum);
}
void fragment() {
	vec3 paint = texture(tone,UV).rgb;
	vec3 form = texture(shade,UV).rgb;
	vec3 n = normalize(NORMAL);
	n = normalize(n+VIEW*max(0.,.10-dot(n,VIEW)));
	NORMAL = n;
	float open = .30+.70*form.r;
	float edge = 1.-clamp(dot(n,VIEW),0.,1.);
	float v = paint.r;
	vec3 body = v < .5 ? mix(dark,middle,v*2.) : mix(middle,bright,v*2.-1.);
	body = mix(body,deep,paint.g*.75);
	body = mix(body,pale,paint.b);
	// Thin at the outline, where more light comes through.
	body = mix(body,mix(middle,bright,.62),.45*edge*edge);
	// It reddens before it strikes.
	body = mix(body,body*vec3(1.35,.42,.30)+vec3(.05,0.,0.),charge*(1.-molten));
	vec3 ray = normalize(place-eye);
	float air = fizz(place,ray)*(1.-.75*edge)*(1.-paint.b);
	body = mix(body,mix(bright,pale,.6),clamp(air,0.,1.)*.75);
	vec3 own = body*inner*(.55+.45*open)*(.62+.9*edge*edge);
	own += form.g*form.g*power*mix(cool,hot,smoothstep(.35,.95,form.g))*.55;
	float blob = molten > 0. ? lamp(place,ray)*(1.-paint.b) : 0.;
	own += molten*(1.+1.2*charge)*blob*mix(cool,hot,blob*blob*.62)*.95;
	// The sun shines right through it.
	float cast = pow(max(0.,dot(n,normalize(source+vec3(.01,0.,.2)))),3.);
	own += (body*.9+vec3(.55,.22,.03))*(cast+.25*edge)*light_up;
	own += mix(bright,film(edge,n),.45)*pow(edge,4.)*.42*open;
	ALBEDO = body;
	EMISSION = own+mix(bright,vec3(1.),.72)*window_light(n,VIEW)*.80+hit*(body*.7+vec3(1.,.50,.24)*(.06+1.2*edge*edge*edge));
	ROUGHNESS = rough+.10;
	SPECULAR = .5;
	AO = open;
	AO_LIGHT_AFFECT = .35;
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
void light() {
	float d = dot(NORMAL,LIGHT);
	float round_ = smoothstep(-.42,.92,d);
	float seen = LIGHT_IS_DIRECTIONAL ? mix(.42,1.,ATTENUATION) : ATTENUATION;
	vec3 warm = mix(mix(middle,vec3(1.),.35)*1.15,vec3(1.),round_);
	// From behind it lights up from inside.
	float through = pow(clamp(dot(VIEW,-normalize(LIGHT+NORMAL*.35)),0.,1.),2.5);
	DIFFUSE_LIGHT += LIGHT_COLOR/PI*seen*(round_*warm+.45*through*warm);
	vec3 h = normalize(VIEW+LIGHT);
	float g = ROUGHNESS*ROUGHNESS;
	SPECULAR_LIGHT += LIGHT_COLOR/PI*ATTENUATION*SPECULAR_AMOUNT*.10*pow(max(0.,dot(NORMAL,h)),2./max(.004,g*g))/max(.03,g);
}
