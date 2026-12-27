shader_type spatial;
render_mode unshaded, fog_disabled;
// Six-sided basalt slabs with a brass sun let into them, floating on lava.
#include "res://lava.gdshaderinc"
varying vec3 world;
uniform mat3 dye = mat3(1.);
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float line(float d, float w) { float a = max(fwidth(d),.001); return 1.-smoothstep(w,w+a,abs(d)); }
void fragment() {
	vec2 p = world.xz-vec2(0.,4.35);
	float r = length(p), a = atan(p.x,-p.y);
	float t = TIME;
	vec3 tone;
	if (r > 5.36) {
		tone = lava(p,t);
		// It cools against the rim and the ledges.
		tone *= mix(.35,1.,smoothstep(5.4,6.1,r));
		tone *= mix(1.,.55,smoothstep(14.,30.,r));
	} else {
		// Hexagons.
		vec2 s = vec2(1.,1.7320508);
		vec2 q = p*1.55;
		vec4 c = floor(vec4(q,q-vec2(.5,.8660254))/s.xyxy)+.5;
		vec4 h = vec4(q-c.xy*s,q-(c.zw+.5)*s);
		vec2 g = dot(h.xy,h.xy) < dot(h.zw,h.zw) ? h.xy : h.zw;
		vec2 id = dot(h.xy,h.xy) < dot(h.zw,h.zw) ? c.xy : c.zw+37.;
		vec2 k = abs(g);
		float rim = .5-max(dot(k,s*.5),k.x);
		float worn = smooth_noise(p*2.1)*.5+smooth_noise(p*7.)*.3+smooth_noise(p*31.)*.2;
		vec3 stone = mix(vec3(.034,.030,.060),vec3(.078,.066,.110),grain(id))*(.66+.62*worn);
		// Bevelled edges catch the furnace on one side.
		float bevel = smoothstep(.085,.02,rim);
		stone += vec3(.30,.085,.022)*bevel*smoothstep(-.1,.5,-g.y)*(.4+.6*worn);
		stone *= mix(1.,.25,smoothstep(.030,.008,rim));
		// Heat finds the joints near the rim.
		float seam = smoothstep(.026,.006,rim)*smoothstep(2.6,5.2,r)*(.45+.55*smooth_noise(p*1.3+t*.25));
		stone += vec3(1.7,.34,.035)*seam;
		// The brass sun.
		float brass = max(line(r-3.85,.030),line(r-4.08,.012));
		brass = max(brass,max(line(r-1.55,.030),line(r-1.40,.010)));
		float n = 16.;
		float u = a/6.2831853*n;
		float ray = floor(u+.5);
		float across = abs(u-ray)/n*6.2831853*r;
		bool tall = mod(ray,2.) < .5;
		float reach = tall ? 3.55 : 2.75;
		float bend = tall ? 0. : .055*sin((r-1.6)*7.);
		float side = abs((u-ray)/n*6.2831853*r-bend);
		float wide = (tall ? .20 : .15)*max(0.,1.-(r-1.62)/(reach-1.62));
		if (r > 1.66 && r < reach) {
			float inside = wide-side;
			brass = max(brass,line(inside,.013)*step(-.02,inside));
			brass = max(brass,line(side,.007)*step(0.,inside)*.8);
		}
		float face = 0.;
		if (r < 1.3) {
			for (int i=0;i<12;i++) {
				float b = float(i)*.5235988;
				vec2 o = p-.98*vec2(cos(b),sin(b));
				face = max(face,line(length(o)-.27,.010));
			}
			face = max(face,line(r-.62,.018));
			face = max(face,1.-smoothstep(.10,.105,r));
			face = max(face,line(r-.24,.012));
		}
		brass = clamp(max(brass,face),0.,1.);
		vec3 metal = mix(vec3(.46,.20,.050),vec3(1.05,.58,.18),worn)*(.55+.45*smoothstep(4.,-5.,p.y));
		stone = mix(stone,metal,brass);
		// Firelight falls across the slabs from the furnace mouth.
		vec3 v = normalize(world-CAMERA_POSITION_WORLD);
		vec3 bounce = reflect(v,normalize(vec3((worn-.5)*.16,1.,(grain(id)-.5)*.05)));
		stone += vec3(1.3,.34,.055)*.34*pow(max(0.,dot(bounce,normalize(vec3(0.,.17,-1.)))),18.);
		stone += vec3(.36,.075,.015)*smoothstep(1.,-5.2,p.y)*(.4+.6*worn)*.55;
		stone += vec3(.40,.07,.012)*smoothstep(4.1,5.3,r)*.35;
		tone = stone;
	}
	ALBEDO = max(dye*tone,vec3(0.));
}
