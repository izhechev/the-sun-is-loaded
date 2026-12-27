shader_type spatial;
render_mode unshaded, fog_disabled;
#include "res://space.gdshaderinc"
// A cartoon iris on a cap that slides over the eyeball: one clear colour, a dark ring, a fat slit and two bright dots.
uniform vec3 tone = vec3(1.,.62,.04);
uniform vec3 fury = vec3(1.,.20,.015);
uniform float slit = .46;
uniform float glow = 0.;
uniform float flash = 0.;

void fragment() {
	vec2 p = (UV-.5)*2.; // y points down
	float r = length(p);
	float soft = fwidth(r)*1.3;
	vec3 burn = mix(tone,fury,glow*.55);
	// The lid shades the top. Light that falls in collects at the bottom, like in a marble.
	vec3 iris = burn*mix(.40,1.10,smoothstep(-.75,.55,p.y));
	iris += (burn*.75+vec3(.16,.14,.10))*smoothstep(.36,.66,r)*smoothstep(.86,.70,r)*smoothstep(.05,.75,p.y);
	iris *= 1.+1.05*glow;
	iris = mix(iris,burn*vec3(.10,.055,.07),smoothstep(.80-soft,.80+soft,r));
	// The pupil closes to a blade as the creature gets angry. Its ends are round.
	const float reach = .70;
	float width = .055+slit*.50;
	float stretch = max(0.,abs(p.y)-max(0.,reach-width));
	float thin = 1.-.55*smoothstep(0.,reach,abs(p.y))*smoothstep(.55,.12,slit);
	float away = length(vec2(p.x/thin,stretch))-width;
	float pupil = 1.-smoothstep(-soft,soft,away);
	iris = mix(iris,vec3(.020,.004,.024),pupil);
	iris += burn*.8*glow*exp(-9.*max(0.,away))*(1.-pupil);
	float big = 1.-smoothstep(.205-soft,.205+soft,length((p-vec2(-.33,-.34))*vec2(1.12,1.)*mat2(vec2(.92,.39),vec2(-.39,.92))));
	float small = 1.-smoothstep(.085-soft,.085+soft,length(p-vec2(.33,.36)));
	iris = mix(iris,vec3(1.25,1.22,1.18),max(big,small*.85)*(1.-.30*glow));
	ALBEDO = mix(iris,iris*1.2+vec3(.55,.38,.28),flash);
	ALPHA = 1.-smoothstep(1.-soft*1.5,1.,r);
	ALPHA_SCISSOR_THRESHOLD = .5;
	ALBEDO = to_screen(ALBEDO);
}
