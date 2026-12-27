shader_type spatial;
render_mode unshaded, fog_disabled;
// The fire behind the grate: deep red at the back, white-hot only at the bottom, so the moth stays readable in front of it.
#include "res://lava.gdshaderinc"
uniform mat3 dye = mat3(1.);
void fragment() {
	vec2 p = (UV-.5)*2.;
	p.y = -p.y;
	float t = TIME;
	float r = length(p);
	vec2 q = p*vec2(2.2,1.5);
	q.y -= t*.85;
	q.x += .35*(smooth_noise(vec2(p.x*2.,p.y*2.-t*.8))-.5)*(1.+p.y);
	float body = smooth_noise(q)*.5+smooth_noise(q*2.1+3.)*.3+smooth_noise(q*4.3-t*.4)*.2;
	float lift = 1.05-.62*(p.y+1.);
	float heat = clamp(body*1.25+lift*.72-.45,0.,1.);
	vec3 c = mix(vec3(.045,.005,.010),vec3(.46,.032,.010),smoothstep(.05,.45,heat));
	c = mix(c,vec3(1.10,.17,.018),smoothstep(.45,.80,heat));
	c = mix(c,vec3(1.9,.72,.12),smoothstep(.86,1.,heat));
	ALBEDO = max(dye*c,vec3(0.))*mix(.35,1.,smoothstep(1.,.55,r));
}
