shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform float fade = .2;
uniform float seed = 0.;
float hash(vec2 p) { return fract(sin(dot(p,vec2(41.3,289.1)))*4375.5); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*length(MODEL_MATRIX[0]),INV_VIEW_MATRIX[1]*length(MODEL_MATRIX[1]),INV_VIEW_MATRIX[2]*length(MODEL_MATRIX[2]),MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = (UV-.5)*2.;
	float r = length(p);
	float n = noise(p*2.3+seed*5.+TIME*.18)*.65+noise(p*5.-TIME*.25+seed)*.35;
	ALBEDO = vec3(.78,.84,.76);
	ALPHA = fade*smoothstep(1.,.15,r+(n-.5)*.9);
}
