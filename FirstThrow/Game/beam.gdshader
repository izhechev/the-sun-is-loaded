shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
// A soft shaft of light with drifting dust.
uniform vec3 tint = vec3(1.,.72,.34);
uniform float power = .20;
varying vec3 world;
varying float along;
float hash(vec2 p) { return fract(sin(dot(p,vec2(12.98,78.23)))*4375.5); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	along = UV.y;
}
void fragment() {
	float face = abs(dot(NORMAL,VIEW));
	float soft = pow(clamp(face,0.,1.),2.2);
	float drift = .62+.38*noise(vec2(world.x*1.6+world.z*1.1+TIME*.06,world.y*.55-TIME*.09));
	float near = smoothstep(.6,3.,-VERTEX.z);
	ALBEDO = tint*power*soft*drift*near*smoothstep(1.,.55,along)*smoothstep(0.,.12,along);
	ALPHA = 1.;
}
