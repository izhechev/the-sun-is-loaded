shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Eyelids: old leather that folds along the edge of the eye. evil_face.gd colours them by vertex.
uniform vec3 tint = vec3(1.);
varying vec3 place;
float hash(vec2 p) { return fract(sin(dot(p,vec2(41.3,289.1)))*4375.5); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
// Folds run along the rim, bumps lie between them.
float height(vec3 p) {
	float up = clamp(p.y,-1.,1.)*1.35;
	vec2 q = p.xz*vec2(1.,.8);
	float wave = up*12.+1.3*noise(q*3.+vec2(0.,up*2.));
	float fold = 1.-abs(sin(wave));
	return -.9*pow(max(0.,fold),7.)*smoothstep(1.30,1.02,up)+.45*noise(q*13.+up*7.)+.25*noise(q*31.-up*17.);
}
void vertex() { place = VERTEX; }
void fragment() {
	const float e = .012;
	float h = height(place);
	vec3 slope = vec3(height(place+vec3(e,0,0))-h,height(place+vec3(0,e,0))-h,height(place+vec3(0,0,e))-h)/e*.030;
	vec3 local = normalize(place);
	slope -= local*dot(slope,local);
	vec3 lean = mat3(VIEW_MATRIX)*(MODEL_NORMAL_MATRIX*slope);
	vec3 n = normalize(NORMAL-normalize(lean+vec3(1e-5))*min(.75,length(slope)));
	// A bump that faces away from the camera makes the highlight overflow.
	n = normalize(n+VIEW*max(0.,.12-dot(n,VIEW)));
	NORMAL = n;
	vec3 tone = pow(clamp(COLOR.rgb,0.,1.),vec3(2.2)); // at an edge the colour can dip below zero
	ALBEDO = tone*tint*mix(.40,1.18,smoothstep(-.75,.45,h));
	ROUGHNESS = mix(.62,.36,smoothstep(-.2,.6,h));
	SPECULAR = .42;
}
