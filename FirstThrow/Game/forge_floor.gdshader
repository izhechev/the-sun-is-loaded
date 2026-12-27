shader_type spatial;
render_mode specular_schlick_ggx, fog_disabled;
#include "res://space.gdshaderinc"
// A round platform with a fat sun on it, floating on lava.
#include "res://floor.gdshaderinc"
#include "res://lava.gdshaderinc"
const vec3 PLUM = vec3(.085,.035,.32);
const vec3 VIOLET = vec3(.20,.075,.62);
const vec3 LILA = vec3(.43,.26,.92);
const vec3 GOLD = vec3(1.,.52,.045);
const vec3 CORAL = vec3(1.,.15,.045);
const vec3 GROOVE = vec3(.022,.009,.10);

void fragment() {
	vec2 p = world.xz-vec2(0.,4.35);
	float r = length(p);
	if (r > 5.30) {
		vec3 hot = lava(p,TIME);
		// It cools against the rim and the ledges, and far away.
		hot *= mix(.45,1.,smoothstep(5.4,6.2,r))*mix(1.,.55,smoothstep(14.,30.,r));
		ALBEDO = vec3(0.); SPECULAR = 0.; ROUGHNESS = 1.;
		EMISSION = max(dye*hot,vec3(0.));
	} else {
		vec3 tone; float d; float wide = .14;
		if (r > 4.42) {
			vec2 s = round_table(p,30.);
			float bead = .20-length(vec2(r-4.86,r*sin(s.x)));
			tone = bead > 0. ? GOLD : CORAL;
			d = bead > 0. ? bead : min(min(r-4.44,5.28-r),-bead);
		} else {
			vec2 s = round_table(p,12.);
			float disc = 1.02-r;
			float along = clamp(r,1.42,mod(s.y,2.) == 0. ? 2.85 : 2.20);
			float ray = mix(.27,.09,(along-1.42)/1.43)-length(vec2(r*cos(s.x)-along,r*sin(s.x)));
			if (disc > 0.) { tone = GOLD; d = disc; wide = .30; }
			else if (ray > 0.) { tone = mod(s.y,2.) == 0. ? GOLD : CORAL; d = ray; }
			else {
				// Fat six-sided tiles.
				vec2 g2 = vec2(1.,1.7320508);
				vec2 q = p*1.18;
				vec4 c = floor(vec4(q,q-vec2(.5,.8660254))/g2.xyxy)+.5;
				vec4 h = vec4(q-c.xy*g2,q-(c.zw+.5)*g2);
				bool one = dot(h.xy,h.xy) < dot(h.zw,h.zw);
				vec2 g = abs(one ? h.xy : h.zw);
				vec2 id = one ? c.xy : c.zw+37.;
				float a = dot(g,g2*.5), b = g.x;
				float hex = .485-max(max(a,b),(a+b)*.5+.030)-.0;
				float pick = dice(id);
				tone = pick < .45 ? PLUM : (pick < .82 ? VIOLET : LILA);
				d = min(min(hex/1.18,min(-disc,-ray)),4.42-r);
			}
		}
		LAY(tone,d,wide,.36,GROOVE)
		// The fire lies on the floor.
		EMISSION += max(dye*vec3(1.,.22,.03),vec3(0.))*(.16*smoothstep(1.,-5.2,p.y)+.10*smoothstep(4.2,5.3,r))*(.4+ALBEDO);
	}
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
#include "res://soft_light.gdshaderinc"
