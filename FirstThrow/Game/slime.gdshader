shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, shadows_disabled;
// Thick, wet and glowing from inside. It creeps downward.
uniform float power = 1.;
varying vec3 world;
float hash(vec3 p) {
	p = fract(p*.3183099+vec3(.1,.2,.3));
	p *= 17.;
	return fract(p.x*p.y*p.z*(p.x+p.y+p.z));
}
float noise(vec3 x) {
	vec3 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(mix(hash(i),hash(i+vec3(1,0,0)),f.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),f.x),mix(hash(i+vec3(0,1,1)),hash(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	VERTEX += NORMAL*.012*sin(world.y*9.+world.x*5.+TIME*1.7);
}
void fragment() {
	vec3 paint = clamp(COLOR.rgb,0.,1.);
	vec3 tone = paint*paint;
	float thick = noise(world*vec3(9.,6.,9.)+vec3(0.,TIME*.35,0.));
	float edge = clamp(1.-dot(NORMAL,VIEW),0.,1.);
	ALBEDO = tone*.45;
	ROUGHNESS = .10+.12*thick;
	SPECULAR = .8;
	EMISSION = tone*power*(.42+.50*thick+.55*edge*edge);
}
