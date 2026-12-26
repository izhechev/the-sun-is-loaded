shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// The jelly's body. Its texture holds no colours but numbers: r how light the paint is, g veins, b freckles,
// alpha 1 minus the glow. The room decides what that means, see KINDS in jelly.gd.
uniform sampler2D tone : repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : repeat_disable, filter_linear_mipmap_anisotropic;
uniform vec3 dark = vec3(.10,.003,.025);
uniform vec3 middle = vec3(.76,.043,.107);
uniform vec3 light = vec3(1.,.48,.43);
uniform vec3 vein = vec3(.25,.005,.05);
uniform vec3 freckle = vec3(1.,.87,.72);
uniform vec3 cool = vec3(.9,.16,.05);  // the edge of its glow
uniform vec3 hot = vec3(2.4,1.1,.45);  // and the middle
uniform float inner = .30;    // light of its own
uniform float molten = 0.;    // it glows out of its folds, like rock that has just stopped flowing
uniform float rough = .20;
uniform float power = 1.;
uniform float light_up = 0.;  // the sun flies past
uniform vec3 source = vec3(.5,.2,.3);
uniform float hit = 0.;
uniform float charge = 0.;
varying vec3 place;

void vertex() { place = VERTEX; }
void fragment() {
	vec4 paint = texture(tone,UV);
	vec4 form = texture(relief,UV);
	vec2 bend = form.rg*2.-1.;
	vec3 n = normalize(TANGENT*bend.x+BINORMAL*bend.y+NORMAL*sqrt(max(.04,1.-dot(bend,bend))));
	// A bump that faces away from the camera makes the highlight overflow.
	n = normalize(n+VIEW*max(0.,.12-dot(n,VIEW)));
	NORMAL = n;
	float shade = .12+.88*form.b;
	float edge = 1.-clamp(dot(n,VIEW),0.,1.);
	float v = paint.r;
	vec3 body = v < .5 ? mix(dark,middle,v*2.) : mix(middle,light,v*2.-1.);
	body = mix(body,vein,paint.g);
	body = mix(body,freckle,paint.b);
	// It reddens before it strikes.
	body = mix(body,body*vec3(1.35,.42,.30)+vec3(.05,0.,0.),charge*(1.-molten));
	vec3 lit = body*mix(.45,1.,shade);
	float fire = 1.-paint.a;
	vec3 own = body*inner*(.45+.55*shade)*(.75+.9*edge*edge);
	own += fire*power*mix(cool,hot,smoothstep(.25,.95,fire));
	float fold = clamp(.85*paint.g+.75*smoothstep(.50,.10,form.b)+.35*smoothstep(.30,.08,v),0.,1.)*(1.-paint.b);
	fold *= fold*(3.-2.*fold);
	own += molten*(1.+1.2*charge)*mix(cool,hot,smoothstep(.30,.95,fold))*fold*(.85+.15*sin(TIME*2.1+place.x*7.+place.y*5.));
	// The sun shines right through it.
	float cast = pow(max(0.,dot(n,normalize(source+vec3(.01,0.,.2)))),3.);
	own += (body*.9+vec3(.55,.22,.03))*(cast+.25*edge)*light_up;
	ALBEDO = lit;
	EMISSION = own+hit*(body*.7+vec3(1.,.50,.24)*(.06+1.2*edge*edge*edge));
	ROUGHNESS = rough;
	SPECULAR = .55;
	AO = shade;
	AO_LIGHT_AFFECT = .5;
}
