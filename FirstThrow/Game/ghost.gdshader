shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
// Cold light in the shape of somebody. The hollows and the end of the tail are painted black, so nothing glows there.
uniform vec3 tint = vec3(.16,.62,1.);
uniform float power = 1.;
varying vec3 local;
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
	// The tail streams behind it.
	float back = smoothstep(.0,1.,-VERTEX.z);
	VERTEX.x += .16*back*sin(TIME*1.6+VERTEX.z*4.5);
	VERTEX.y += .10*back*sin(TIME*1.2+VERTEX.z*3.5+1.);
	local = VERTEX;
}
void fragment() {
	float paint = clamp(COLOR.r,0.,1.);
	paint *= paint;
	float rim = pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),1.7);
	float cloud = noise(local*vec3(5.,5.,3.)+vec3(0.,TIME*.4,TIME*.9));
	ALBEDO = tint*power*paint*(.16+1.05*rim)*(.45+.85*cloud);
	ALPHA = 1.;
}
