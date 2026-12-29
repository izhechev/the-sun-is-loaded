shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// A mirror across from other mirrors: arch behind arch, as far as you can see, and the sun in your hand somewhere between them.
// The first arch is the frame itself (Sculpt/fairground.py, outline).
uniform vec2 size = vec2(2.2,3.9);
uniform int kind = 0;                 // an arch, an egg, or a wave
uniform vec3 one = vec3(.42,.30,1.0);
uniform vec3 two = vec3(.86,.74,1.0);
uniform vec3 wall = vec3(.16,.07,.52);
uniform vec3 gilt = vec3(1.,.50,.08);
uniform vec3 far = vec3(.34,.17,.86);
varying vec3 spot;
varying vec3 eye;

void vertex() {
	spot = VERTEX+vec3(0.,size.y*.5,0.);
	eye = (inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz+vec3(0.,size.y*.5,0.);
}
// How far inside the frame.
float room(vec2 p) {
	float k = size.x*.5;
	if (kind == 0) {
		float y = p.y-(size.y-k);
		return y > 0. ? k-length(vec2(p.x,y)) : k-abs(p.x);
	}
	if (kind == 1) {
		float c = clamp(1.-2.*p.y/size.y,-1.,1.);
		return (1.-length(vec2(p.x/(k*(1.+.12*c)),c+(p.y < 0. ? 1. : 0.)-(p.y > size.y ? 1. : 0.))))*k;
	}
	float t = p.y/(size.y*.93);
	return min(k*(1.+.16*sin(9.42478*clamp(t,0.,1.)))-abs(p.x),(size.y-p.y)*1.4);
}
void fragment() {
	if (room(spot.xy) < -.03) { discard; }
	vec3 ray = normalize(spot-eye);
	vec2 p = spot.xy;
	// Two of the three kinds bend what they show.
	if (kind == 2) { p.x += .13*sin(p.y*3.1+TIME*.35); }
	if (kind == 1) { p = mix(p,vec2(0.,size.y*.5),.16*(1.-length((p-vec2(0.,size.y*.5))/size))); }
	vec2 lean = ray.xy/max(.16,-ray.z);
	float floor_at = lean.y < -.002 ? -p.y/lean.y : 99.;
	vec3 c = far;
	float reached = 11.;
	for (int i=0;i<7;i++) {
		float depth = .55+1.55*float(i);
		if (floor_at < depth) {
			vec2 q = vec2(p.x+lean.x*floor_at,floor_at)*.7071;
			q = vec2(q.x+q.y,q.x-q.y)/.62;
			c = mod(floor(q.x)+floor(q.y),2.) < .5 ? one : two;
			reached = floor_at;
			break;
		}
		vec2 q = p+lean*depth;
		float d = room(q);
		if (d < .16) {
			if (d > -.10) {
				float bead = smoothstep(.055,.035,length(vec2(d-.03,(fract(q.y*1.55)-.5)/1.55)));
				c = mix(gilt*mix(.55,1.25,smoothstep(-.10,.16,d)),vec3(1.7,1.35,.95),bead);
			} else {
				c = wall*(.75+.35*smoothstep(0.,size.y,q.y));
			}
			reached = depth;
			break;
		}
	}
	c = mix(far,c,exp(-reached*.115));
	// The sun that you carry.
	vec2 you = p+lean*max(.4,eye.z)-(eye.xy+vec2(.34,-.52));
	float near = length(you);
	c += vec3(1.9,1.05,.30)*exp(-near*near*9.)*.9+vec3(1.,.5,.2)*exp(-near*1.9)*.28;
	// And the light along the edge of the glass.
	float rim = smoothstep(.24,.02,room(spot.xy));
	c = mix(c,c*.62+vec3(.18,.22,.45),rim*.55);
	c += vec3(.55,.62,.85)*smoothstep(.03,.0,abs(fract((spot.x*.8-spot.y*.5)*.55+.13)-.5)-.055)*.16;
	ALBEDO = to_screen(c);
}
