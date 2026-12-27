shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Clear ice: dark in the middle, bright along every edge, with a glitter that comes and goes as you move.
varying vec3 world;
float hash(vec3 p) {
	p = fract(p*.3183099+vec3(.1,.2,.3));
	p *= 17.;
	return fract(p.x*p.y*p.z*(p.x+p.y+p.z));
}
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment() {
	vec4 paint = clamp(COLOR,0.,1.);
	vec3 tone = paint.rgb*paint.rgb;
	float rim = pow(clamp(1.-abs(dot(NORMAL,VIEW)),0.,1.),1.8);
	float vein = hash(floor(world*vec3(23.,9.,23.)));
	ALBEDO = tone*(.42+.25*vein)*mix(.5,1.,paint.a);
	ROUGHNESS = .06+.14*vein;
	SPECULAR = .9;
	float glitter = step(.985,hash(floor(world*42.)))*pow(clamp(dot(reflect(-VIEW,NORMAL),normalize(vec3(.2,.9,.35))),0.,1.),6.);
	EMISSION = tone*(.07+.50*rim)+vec3(.9,1.,1.1)*glitter*1.6;
}
