shader_type spatial;
render_mode unshaded, fog_disabled;
// Black marble with the course of an eclipse let into it in silver. It mirrors the boss and its corona.
uniform float dawn = 1.;
uniform float blood = 0.;
uniform float corona = 1.;
uniform vec3 head = vec3(0.,2.46,-1.85);
varying vec3 world;
float hash(vec2 p) { return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453); }
float noise(vec2 x) {
	vec2 i = floor(x), f = fract(x);
	f = f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);
}
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float line(float d, float w) { float a = max(fwidth(d),.001); return 1.-smoothstep(w,w+a,abs(d)); }
float fill(float d) { float a = max(fwidth(d),.001); return 1.-smoothstep(-a,a,d); }
void fragment() {
	vec2 p = world.xz-vec2(0.,4.8);
	float r = length(p), a = atan(p.x,-p.y);
	if (r > 5.62) { discard; }
	float worn = noise(p*1.9)*.5+noise(p*6.3)*.3+noise(p*27.)*.2;
	// Marble: slabs with pale veins that stop at each joint.
	float band = step(1.55,r)+step(2.62,r)+step(4.12,r);
	float n = band < .5 ? 1. : (band < 1.5 ? 8. : (band < 2.5 ? 12. : 24.));
	float slab = floor((a/6.2831853+.5)*n)+band*41.;
	vec2 q = p*1.15+vec2(hash(vec2(slab,3.)),hash(vec2(slab,8.)))*17.;
	float vein = abs(noise(q*1.3+noise(q*2.7)*1.5)-.5);
	float thin = abs(noise(q*3.1+noise(q*4.1)*1.2+9.)-.5);
	vec3 stone = mix(vec3(.010,.010,.017),vec3(.030,.031,.046),hash(vec2(slab,1.)))*(.72+.60*worn);
	stone += vec3(.115,.120,.155)*(.55*smoothstep(.030,.0,vein)+.22*smoothstep(.022,.0,thin))*(.5+.7*worn);
	float joint = band < .5 ? 0. : line((fract((a/6.2831853+.5)*n+.5)-.5)/n*6.2831853*r,.006);
	stone *= 1.-.85*joint;
	// Silver.
	float inlay = max(max(line(r-1.55,.022),line(r-1.44,.007)),max(line(r-2.62,.016),line(r-4.12,.026)));
	inlay = max(inlay,max(line(r-4.26,.007),line(r-5.16,.020)));
	// Rays between the first two rings, straight and wavy in turn.
	float u = a/6.2831853*16.;
	float k = floor(u+.5);
	bool tall = mod(k,2.) < .5;
	float bend = tall ? 0. : .045*sin((r-1.6)*9.);
	float side = abs((u-k)/16.*6.2831853*r-bend);
	float along = clamp((r-1.62)/(tall ? .92 : .70),0.,1.);
	float wide = (tall ? .17 : .13)*(1.-along);
	if (r > 1.62 && along < 1.) { inlay = max(inlay,max(line(wide-side,.008)*step(-.01,wide-side),tall ? line(side,.004)*step(0.,wide-side) : 0.)); }
	// Twelve suns, each a little more covered than the last, then free again.
	float s = a/6.2831853*12.;
	float j = floor(s+.5);
	float b = j/12.*6.2831853;
	vec2 c = p-3.37*vec2(sin(b),-cos(b));
	c = vec2(c.x*cos(b)+c.y*sin(b),-c.x*sin(b)+c.y*cos(b));
	float cover = abs(j)/6.;
	float sun = fill(length(c)-.36);
	float bite = fill(length(c-vec2(sign(j+.01)*cover*.76,0.))-.345);
	inlay = max(inlay,sun*(1.-bite*.97));
	inlay = max(inlay,line(length(c)-.36,.007));
	inlay = max(inlay,line(length(c)-.47,.005)*step(.5,fract(atan(c.y,c.x)*3.8197)));
	// A degree scale near the edge.
	float tick = abs(fract(a/6.2831853*72.)-.5);
	float every = mod(floor(a/6.2831853*72.+.5),6.);
	inlay = max(inlay,line((.5-tick)/72.*6.2831853*r,.006)*step(every < .5 ? 4.55 : 4.88,r)*step(r,5.13));
	// In the middle, totality.
	inlay = max(inlay,line(r-.62,.030));
	float hair = noise(vec2(a*7.6394,1.))*.55+noise(vec2(a*19.0986,5.))*.45;
	hair = r > .64 && r < 1.42 ? smoothstep(.0,.06,(.50+.85*hair*hair)-(r-.62)/.62)*step(.55,fract(a*11.4592)) : 0.;
	inlay = max(inlay,hair*.55*smoothstep(1.40,.66,r));
	stone *= 1.-.80*fill(r-.60);
	vec3 metal = mix(vec3(.40,.44,.56),vec3(.86,.60,.24),dawn)*(.55+.70*worn);
	metal = mix(metal,vec3(1.5,.13,.10)*(.7+.3*sin(TIME*2.2-r*2.)),blood*(1.-dawn)*.85);
	inlay = clamp(inlay,0.,1.);
	stone = mix(stone,metal,inlay*(.55+.45*smoothstep(.25,.55,worn)));
	// Polished: follow the mirrored line of sight past the head.
	vec3 v = normalize(world-CAMERA_POSITION_WORLD);
	vec3 up = normalize(vec3((noise(p*9.)-.5)*.035,1.,(noise(p*9.+31.)-.5)*.035));
	vec3 m = reflect(v,up);
	float fres = .10+.75*pow(1.-clamp(-dot(v,up),0.,1.),3.);
	vec3 to = head-world;
	float along_ray = max(0.,dot(to,m));
	float miss = length(world+m*along_ray-head);
	vec3 shine = mix(vec3(.74,.82,1.15),vec3(1.5,.16,.14),blood);
	vec3 night = shine*(1.1*exp(-abs(miss-1.62)*4.5)+.42*exp(-max(0.,miss-1.6)*.75))*step(0.,dot(to,m))*corona;
	night *= smoothstep(1.42,1.62,miss)*.92+.08;
	night += vec3(.90,.28,.10)*.34*exp(-abs(m.y-.02)*14.);
	vec3 morning = mix(vec3(.86,.48,.24),vec3(.20,.30,.50),smoothstep(.05,.55,m.y))*.40;
	morning += vec3(2.6,1.45,.50)*(.8*pow(max(0.,dot(m,vec3(0.,.0604,-.99817))),90.)+.13*pow(max(0.,dot(m,vec3(0.,.0604,-.99817))),14.));
	stone += mix(night,morning,dawn)*fres*(.72+.35*worn)*(1.-.5*inlay);
	// Daylight also lifts the stone itself.
	stone *= 1.+dawn*.9;
	stone += vec3(.022,.015,.011)*dawn*(.6+.6*worn);
	ALBEDO = stone*mix(1.,.45,smoothstep(5.2,5.6,r));
}
