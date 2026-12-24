shader_type spatial;
render_mode unshaded, fog_disabled;
// Iris and slit pupil on a cap that slides over the eyeball.
uniform vec3 tone = vec3(1.,.62,.04);
uniform vec3 fury = vec3(1.,.20,.015);
uniform float slit = .46;
uniform float glow = 0.;
uniform float flash = 0.;

void fragment() {
	vec2 p = (UV-.5)*2.;
	float r = length(p);
	float a = atan(p.y,p.x);
	float soft = fwidth(r)*1.3;
	float fibres = .5+.5*sin(a*23.+sin(a*9.)*2.6);
	vec3 burn = mix(tone,fury,glow*.55);
	vec3 iris = burn*mix(.52,1.18,smoothstep(.95,.25,r))*(.80+.28*fibres*smoothstep(.2,.7,r));
	iris *= 1.-.72*smoothstep(.72,.98,r);
	iris *= 1.+1.15*glow;
	// The pupil closes to a blade as the creature gets angry.
	float reach = .86;
	float bulge = sqrt(max(0.,1.-pow(p.y/reach,2.)));
	float width = slit*.62*bulge*mix(1.,bulge,smoothstep(.8,.3,slit));
	float pupil = 1.-smoothstep(-soft,soft,abs(p.x)-width);
	pupil *= 1.-smoothstep(reach-.05,reach,abs(p.y));
	iris = mix(iris,vec3(.012,.0,.012),pupil);
	iris += burn*.8*glow*exp(-9.*max(0.,abs(p.x)-width))*(1.-pupil);
	float shine = 1.-smoothstep(.10,.10+soft*1.5,length((p-vec2(-.30,-.40))*vec2(1.,.86)));
	iris = mix(iris,vec3(1.15,1.1,1.),shine*(1.-.55*glow));
	ALBEDO = mix(iris,iris*1.2+vec3(.55,.38,.28),flash);
	ALPHA = 1.-smoothstep(1.-soft*1.5,1.,r);
	ALPHA_SCISSOR_THRESHOLD = .5;
}
