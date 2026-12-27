shader_type spatial;
render_mode unshaded, fog_disabled;
#include "res://space.gdshaderinc"
// The fire in the stove: three rows of fat tongues in front of a red glow.
uniform mat3 dye = mat3(1.);
void fragment() {
	vec2 p = (UV-.5)*2.;
	p.y = -p.y;
	float t = TIME;
	vec3 c = mix(vec3(.30,.012,.030),vec3(.80,.065,.018),smoothstep(.75,-.7,p.y));
	for (int i=0;i<3;i++) {
		float k = float(i);
		float x = p.x*(1.45+.35*k)+.37*k+.10*sin(t*1.1+k*2.);
		float n = floor(x), f = fract(x)-.5;
		float tip = -1.05+(1.62-.50*k)*(.74+.26*sin(t*(1.7+.4*k)+n*2.4+k*1.3));
		float up = clamp((p.y+1.1)/(tip+1.1),0.,1.);
		float wide = .60*pow(1.-up,.62)*(1.+.35*up);
		float edge = wide-abs(f-.15*sin(t*1.3+n*1.7+k)*up*up);
		vec3 tone = i==0 ? vec3(1.0,.115,.016) : (i==1 ? vec3(1.25,.36,.030) : vec3(1.6,.92,.17));
		c = mix(c,tone,smoothstep(0.,.05,edge)*step(p.y,tip));
	}
	ALBEDO = max(dye*c,vec3(0.))*mix(.50,1.,smoothstep(1.,.70,length(p)));
	ALBEDO = to_screen(ALBEDO);
}
