shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
// The corona of a total eclipse: a white-hot rim and long, uneven streamers, on a card behind the boss's head.
uniform float disc = 1.60;   // radius of the black disc, in metres
uniform float span = 7.;     // half the width of the card
uniform float power = 1.;
uniform float blood = 0.;    // 0 silver, 1 red
uniform float gold = 0.;     // and 1 for the sun itself
uniform float swell = 0.;    // it flares when the boss is angry
float hash(vec3 p) { p = fract(p*.3183099+vec3(.1,.2,.3)); p *= 17.; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float noise(vec3 x) {
	vec3 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(mix(hash(i),hash(i+vec3(1,0,0)),f.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),f.x),mix(hash(i+vec3(0,1,1)),hash(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void fragment() {
	vec2 p = (UV-.5)*2.*span;
	float r = length(p);
	vec2 way = p/max(r,.001);
	float gap = max(0.,(r-disc)/disc);
	float t = TIME*.10;
	// Streamers: long at some angles, short at others, slowly wandering.
	float reach = .16+.95*pow(noise(vec3(way*1.9+7.,t)),2.2)+.30*noise(vec3(way*4.3,t*1.6+4.));
	reach *= 1.+.55*swell;
	float hair = noise(vec3(way*9.,gap*.7-t*2.))*.55+noise(vec3(way*23.,gap*.4-t*3.))*.45;
	float rays = exp(-gap/reach)*(.30+1.05*smoothstep(.30,.78,hair));
	float rim = 1.6*exp(-gap*17.)+.55*exp(-gap*5.);
	vec3 silver = mix(vec3(1.05,1.12,1.42),vec3(1.5,1.46,1.42),exp(-gap*6.));
	vec3 red = mix(vec3(1.35,.07,.075),vec3(2.2,.75,.50),exp(-gap*7.));
	vec3 tone = mix(mix(silver,red,blood),mix(vec3(1.5,.62,.10),vec3(2.3,1.7,.75),exp(-gap*6.)),gold);
	vec3 c = tone*(rays*.62+rim);
	// Flames that lick over the edge.
	float tongue = smoothstep(.60,.80,noise(vec3(way*6.5,t*2.6+20.)))*exp(-gap*(20.-7.*swell));
	c += mix(vec3(2.6,.22,.30),vec3(2.4,1.0,.16),gold)*tongue;
	c *= smoothstep(-.06,.02,(r-disc)/disc);
	ALBEDO = c*power;
	ALPHA = 1.-smoothstep(span*.62,span*.98,r);
}
