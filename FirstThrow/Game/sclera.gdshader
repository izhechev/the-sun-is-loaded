shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// A bloodshot eyeball. It turns black from the edge in when its owner is furious.
uniform float hollow = 0.;
uniform vec3 white = vec3(.86,.80,.70);
uniform vec3 blood = vec3(.52,.035,.03);
varying vec3 place;
float hash(vec2 p) { return fract(sin(dot(p,vec2(41.3,289.1)))*4375.5); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void vertex() { place = VERTEX; }
void fragment() {
	vec2 p = place.xy/vec2(.17,.196);
	float r = length(p);
	// Vessels creep in from the rim and thin out.
	float line = abs(noise(p*6.+2.*noise(p*3.))-.5)+.6*abs(noise(p*13.)-.5);
	float red = smoothstep(.16,.02,line)*smoothstep(.45,1.,r)+.45*smoothstep(.72,1.05,r);
	vec3 tone = mix(white,blood,clamp(red,0.,1.));
	float dark = clamp(hollow*1.35-.35*(1.-r),0.,1.);
	ALBEDO = mix(tone,vec3(.012,.001,.008),dark);
	ROUGHNESS = .14;
	SPECULAR = .6;
}
