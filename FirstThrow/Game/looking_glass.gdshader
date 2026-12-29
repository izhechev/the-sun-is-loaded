shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://space.gdshaderinc"
// The glass of the mirror monster: a cold, wavy light, and in it somebody who stands where you stand, holding a sun.
uniform vec2 you = vec2(0.,.3);      // where your reflection stands: to the side, and how close (0 far, 1 near)
uniform float charge = 0.;           // 0 calm, 1 about to shoot
uniform float hit = 0.;

float dot_(vec2 p, float r, float s) { return 1.-smoothstep(r-s,r+s,length(p)); }

void fragment() {
	vec2 p = (UV-.5)*2.;
	p.y = -p.y;
	float inside = length(p);
	float t = TIME;
	vec2 q = p+vec2(sin(p.y*7.+t*1.4),cos(p.x*6.-t*1.1))*(.018+.035*charge);
	vec3 deep = mix(vec3(.10,.05,.38),vec3(.20,.34,.86),smoothstep(-1.,1.,q.y+q.x*.25));
	// Two bright bands, like on any mirror in a picture book.
	float band = q.x*.8+q.y;
	deep += vec3(.32,.42,.62)*(smoothstep(.10,.0,abs(band-.42)-.09)+.6*smoothstep(.06,.0,abs(band-.12)-.03));
	// You.
	float near = mix(.55,1.05,clamp(you.y,0.,1.));
	vec2 b = (q-vec2(clamp(you.x,-1.,1.)*.52,-.62))/near;
	float body = dot_(b/vec2(.95,1.35)-vec2(0.,-.02),.30,.03);
	float head = dot_(b-vec2(0.,.58),.17,.025);
	float figure = max(body,head);
	deep = mix(deep,vec3(.05,.02,.20),figure*.92);
	float sun = dot_(b-vec2(-.30,.22),.10,.03);
	deep += vec3(1.8,1.0,.22)*(sun+.55*exp(-dot(b-vec2(-.30,.22),b-vec2(-.30,.22))*26.));
	// It lights up around your reflection before it shoots.
	float aim = exp(-pow((q.x-clamp(you.x,-1.,1.)*.52)*(7.-3.*charge),2.));
	deep += vec3(2.2,.18,.62)*charge*charge*(aim*(.55+.25*sin(t*18.))+.20);
	deep += hit*vec3(1.,.5,.3)*.6;
	ALBEDO = to_screen(deep);
	ALPHA = 1.-smoothstep(.985,1.0,inside);
}
