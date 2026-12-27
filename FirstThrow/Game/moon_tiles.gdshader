shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
// The carved floor of the dais and the paving of the causeway. Everything else is left open for the lake.
#include "res://heavens.gdshaderinc"
uniform mat3 dye = mat3(1.);
uniform vec3 inlay = vec3(.84,.46,.17);
uniform vec3 spark = vec3(.074,.49,.59);
uniform vec3 lamplight = vec3(.62,.22,.05);
uniform float litter = 0.;                        // petals that have fallen on the stone
uniform float bed = 0.;                           // 1 when the crescent in the middle is a trap: a dark hole to lie in
uniform vec3 litter_dark = vec3(.5,.10,.20);
uniform vec3 litter_light = vec3(1.,.62,.74);
varying vec3 world;
void vertex() { world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float line(float d, float w) { float aa = max(fwidth(d),.001); return 1.-smoothstep(w,w+aa,abs(d)); }
void fragment() {
	vec2 p = world.xz-vec2(0.,1.4);
	float r = length(p), a = atan(p.y,p.x);
	bool dais = r < 4.05;
	if (!dais && (abs(world.x) > 2.36 || world.z < 3.)) { discard; }
	float worn = mist(world.xz*2.2+40.,4096.);
	float speckle = haze(world.xz*41.+9.,4096.);
	vec3 stone = vec3(.030,.072,.130)+vec3(.016,.038,.06)*cos(a*16.)*sin(r*2.);
	stone += vec3(.02,.07,.07)*smoothstep(2.4,3.8,r);
	stone *= .72+.42*worn+.16*speckle;
	float arc = abs(fract(a*8./3.14159265+.5)-.5);
	float petal = length(vec2((r-2.23)/1.50,arc*2.35));
	// Each petal is slightly dished, so it catches the moon on one side.
	float dish = smoothstep(1.,.2,petal)*smoothstep(1.13,1.35,r);
	stone *= mix(1.,.62,dish);
	stone += vec3(.05,.09,.15)*dish*smoothstep(-.2,1.,-sin(a));
	float gold = max(line(r-3.98,.039),line(r-3.81,.011));
	gold = max(gold,line(r-1.10,.024));
	gold = max(gold,line(r-.96,.009));
	gold = max(gold,line((petal-1.)*1.1,.009)*smoothstep(1.08,1.15,r));
	gold = max(gold,line(abs(r-3.36)+arc*1.3-.24,.014));
	// In the middle, the moon and its phases.
	float rose = r < .93 ? 1. : 0.;
	float moonlet = 1.-smoothstep(.40,.405,r);
	float bite = 1.-smoothstep(.36,.365,length(p-vec2(.16,-.02)));
	gold = max(gold,max(moonlet*(1.-bite)*.95*(1.-bed),line(r-.62,.006)*rose*(1.-bed)));
	for (int i=0;i<8;i++) {
		float k = float(i)*.7853982;
		vec2 c = p-.62*vec2(cos(k),sin(k));
		gold = max(gold,(1.-smoothstep(.058,.064,length(c)))*rose);
		gold *= 1.-(1.-smoothstep(.050,.056,length(c-vec2(.034*cos(k*.5),0.))))*rose*step(.5,mod(float(i),4.));
	}
	if (!dais || (world.z > 5.35 && r > 4.02)) {
		// Paving: long slabs in two staggered rows.
		vec2 q = vec2(world.x/1.18,world.z/.92+.5*mod(floor(world.x/1.18),2.));
		vec2 f = fract(q);
		vec2 id = floor(q);
		float seam = max(line(min(f.x,1.-f.x)*1.18,.012),line(min(f.y,1.-f.y)*.92,.012));
		stone = mix(vec3(.050,.066,.125),vec3(.088,.108,.185),speck(id))*(.70+.45*worn+.16*speckle);
		stone = mix(stone,vec3(.008,.012,.030),seam);
		gold = line(abs(world.x)-2.12,.014);
	}
	stone = max(dye*stone,vec3(0.));
	vec3 metal = inlay*(.60+.55*worn+.21*cos(a*7.));
	if (bed > 0.) {
		// The phases of the moon make room for the blade. Its bed is black, with a worn gold lip.
		float pit = (1.-smoothstep(.635,.66,r))*bed;
		stone = mix(stone,vec3(.004,.003,.008)+metal*.05*smoothstep(.45,.64,r),pit);
		gold = mix(gold,0.,pit);
		gold = max(gold,line(r-.66,.020)*bed);
	}
	stone = mix(stone,metal,clamp(gold,0.,1.));
	stone += spark*line(r-3.89,.016)*(dais ? 1. : 0.);
	stone += spark*vec3(.81,.61,.73)*line(petal-.82,.002)*smoothstep(1.13,1.35,r)*(dais ? 1. : 0.);
	// Polished stone: a soft moon and warm lamplight from the edges.
	vec3 v = normalize(world-CAMERA_POSITION_WORLD);
	vec3 n = normalize(vec3((worn-.5)*.10,1.,(speckle-.5)*.06));
	vec3 bounce = reflect(v,n);
	float fres = .04+.55*pow(1.-clamp(-dot(v,n),0.,1.),4.);
	stone += min(heavens(bounce,false),vec3(.6))*fres*.30;
	stone += vec3(1.,.72,.48)*(.10*pow(max(0.,dot(bounce,MOON_DIR)),40.)+.16*pow(max(0.,dot(bounce,MOON_DIR)),400.));
	float lamp = exp(-1.1*length(world.xz-vec2(4.1,2.8)))+exp(-1.1*length(world.xz-vec2(-4.1,2.8)))+exp(-1.3*length(world.xz-vec2(4.3,.4)))+exp(-1.3*length(world.xz-vec2(-4.3,.4)));
	stone += lamplight*lamp*(.7+.6*worn);
	stone *= mix(1.,.55,smoothstep(3.55,4.0,r)*(dais ? 1. : 0.)*step(world.z,3.));
	// Three layers of fallen petals, thickest against the rim.
	for (int i=0;i<3 && litter>0.;i++) {
		float k = float(i);
		vec2 q = world.xz*(5.2+k*1.7)+k*17.3;
		vec2 id = floor(q)+k*31.;
		vec2 f = fract(q)-.5-.30*(vec2(speck(id+2.),speck(id+5.))-.5);
		float w = speck(id+9.)*6.2831853;
		f = mat2(vec2(cos(w),sin(w)),vec2(-sin(w),cos(w)))*f;
		f.x /= .24; f.y /= .15;
		float shape = 1.-smoothstep(.82,1.,length(vec2(f.x,f.y/(.75+.25*f.x))));
		shape *= step(speck(id+13.),litter*(.35+.65*smoothstep(1.2,3.9,r)*(.5+worn)));
		stone = mix(stone,mix(litter_dark,litter_light,speck(id+21.)*.6+.4*smoothstep(-1.,1.,f.x))*(.55+.45*worn),shape);
	}
	ALBEDO = stone;
}
