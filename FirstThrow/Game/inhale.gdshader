shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
// Sparks and dust streaming into an open mouth. Every copy finds its own way in from its number.
uniform float pull = 0.;
uniform float spread = 3.4;
uniform vec3 thin = vec3(1.4,.16,.10);
uniform vec3 core = vec3(2.4,1.5,.62);
varying float glow;
float dice(float n) { return fract(sin(n*91.345)*47453.5453); }
void vertex() {
	float id = float(INSTANCE_ID)+1.;
	float t = fract(TIME*(.75+.5*dice(id+.3))+dice(id));
	float a = dice(id+.11)*6.2831853, r = spread*(.45+.55*sqrt(dice(id+.47)));
	vec3 from = vec3(cos(a)*r,sin(a)*r*.62,1.2+3.0*dice(id+.71));
	// Slow at first, then sucked in, with a twist.
	float u = t*t*(1.6-.6*t);
	float k = 1.-u;
	float w = 1.8*u;
	vec3 at = vec3(from.x*cos(w)-from.y*sin(w),from.x*sin(w)+from.y*cos(w),from.z)*k;
	vec3 way = normalize(-at);
	vec3 side = normalize(cross(way,vec3(0.,0.,1.))+vec3(.0001,0.,0.));
	glow = pull*smoothstep(0.,.25,t)*smoothstep(1.,.86,t);
	float size = .55+.9*dice(id+.9);
	VERTEX = at+way*VERTEX.y*(.30+1.1*u)*size+side*VERTEX.x*size;
}
void fragment() {
	float d = 1.-abs(UV.x-.5)*2.;
	ALBEDO = mix(thin,core,d)*d*glow*smoothstep(0.,.3,UV.y)*smoothstep(1.,.6,UV.y);
	ALPHA = 1.;
}
