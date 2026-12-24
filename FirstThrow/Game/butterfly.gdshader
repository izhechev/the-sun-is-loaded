shader_type spatial;
render_mode cull_disabled, diffuse_burley, shadows_disabled;
// Butterflies wander on slow loops. They glide more than they flap.
uniform vec3 span = vec3(12.,2.4,12.);
varying vec3 shade;
float dice(float n) { return fract(sin(n*91.345)*47453.5453); }
vec3 path(float id, float t) {
	float a = t*(.16+.10*dice(id))+id*2.4;
	return vec3(.5+.46*sin(a+dice(id+.2)*6.),.5+.30*sin(a*1.7+id)+.10*sin(t*1.3+id),.5+.46*cos(a*.83+dice(id+.6)*6.))*span;
}
void vertex() {
	float id = float(INSTANCE_ID)+1.;
	float t = TIME+id*7.;
	vec3 at = path(id,t);
	vec3 way = normalize(path(id,t+.12)-at+vec3(.0001));
	vec3 side = normalize(cross(vec3(0.,1.,0.),way));
	vec3 up = cross(way,side);
	// Three soft beats, then a glide.
	float beat = fract(t*.33+dice(id+.4));
	float flap = mix(.30,.35+.75*sin(beat*37.7),smoothstep(.55,.50,beat));
	vec3 v = VERTEX;
	float wing = abs(v.x);
	v.y += wing*sin(flap);
	v.x *= cos(flap);
	VERTEX = at+(side*v.x+up*v.y+way*v.z)*mix(1.5,2.3,dice(id+.8));
	NORMAL = up;
	float kind = dice(id+.55);
	shade = COLOR.rgb*COLOR.rgb;
	shade = kind < .35 ? shade.bgr*vec3(1.6,.9,.7) : (kind < .6 ? shade.ggb*1.2+vec3(.12) : shade);
}
void fragment() {
	vec3 tone = clamp(shade,0.,1.6);
	ALBEDO = tone;
	EMISSION = tone*.28;
	ROUGHNESS = .7;
}
