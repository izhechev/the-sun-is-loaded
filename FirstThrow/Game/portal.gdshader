shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, blend_mix, depth_prepass_alpha, shadows_disabled;
// A window into the next room. The picture sits a little way behind the ring, so it shifts as you move,
// and it winds up into light toward the rim.
uniform sampler2D view : source_color, repeat_disable, filter_linear_mipmap;
uniform vec3 hue = vec3(.45,.85,1.);
uniform float age = 0.;
varying vec3 eye;

float hash(vec2 p) { return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void vertex() {
	vec3 to = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz-CAMERA_POSITION_WORLD;
	eye = vec3(dot(to,normalize(MODEL_MATRIX[0].xyz)),dot(to,normalize(MODEL_MATRIX[1].xyz)),dot(to,normalize(MODEL_MATRIX[2].xyz)));
}
void fragment() {
	vec2 p = (UV-.5)*vec2(2.12,-2.12);
	float r = length(p);
	float a = atan(p.y,p.x);
	float t = age;
	float rim = smoothstep(.42,.93,r);
	float turn = 1.15*rim*rim+.030*sin(r*19.-t*1.7)*(.25+rim);
	vec2 q = mat2(vec2(cos(turn),sin(turn)),vec2(-sin(turn),cos(turn)))*p;
	q *= 1.+.012*sin(a*3.+t*.9);
	vec2 shift = clamp(eye.xy/max(.4,abs(eye.z)),vec2(-.7),vec2(.7));
	vec2 uv = vec2(.5,.52)+q*vec2(.375,-.395)+shift*vec2(.16,-.10);
	vec3 c = texture(view,uv).rgb*1.12;
	// Arms of light wind in from the edge.
	float arms = noise(vec2(a*1.9099+r*3.4-t*.32,r*5.-t*.35));
	arms = max(arms,noise(vec2((a+6.2831853)*1.9099+r*3.4-t*.32,r*5.-t*.35))*smoothstep(-2.2,-3.1,a));
	float spiral = .5+.5*sin(5.*a+15.*r-1.6*t+2.*arms);
	vec3 light = hue*(.35+.75*arms);
	c = mix(c,light*mix(.55,1.25,spiral),smoothstep(.55,.98,r+.16*(arms-.5)));
	c += hue*.22*smoothstep(.72,1.,spiral)*smoothstep(.30,.80,r);
	c += mix(hue,vec3(1.),.22)*(1.5*exp(-34.*abs(r-.918))+.20*exp(-8.*abs(r-.90)));
	// It blooms open from a point of light.
	float born = smoothstep(0.,.55,age);
	c = mix(mix(hue,vec3(1.),.35)*1.9,c,born);
	ALBEDO = c;
	ALPHA = 1.-smoothstep(.945,.965,r);
}
