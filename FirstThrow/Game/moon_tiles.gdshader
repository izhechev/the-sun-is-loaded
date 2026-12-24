shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
// The carved floor of the dais and the paving of the causeway. Everything else is left open for the lake.
#include "res://heavens.gdshaderinc"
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
	gold = max(gold,max(moonlet*(1.-bite)*.95,line(r-.62,.006)*rose));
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
	vec3 metal = vec3(.84,.46,.17)*(.60+.55*worn+.21*cos(a*7.));
	stone = mix(stone,metal,clamp(gold,0.,1.));
	stone += vec3(.074,.49,.59)*line(r-3.89,.016)*(dais ? 1. : 0.);
	stone += vec3(.06,.3,.43)*line(petal-.82,.002)*smoothstep(1.13,1.35,r)*(dais ? 1. : 0.);
	// Polished stone: a soft moon and warm lamplight from the edges.
	vec3 v = normalize(world-CAMERA_POSITION_WORLD);
	vec3 n = normalize(vec3((worn-.5)*.10,1.,(speckle-.5)*.06));
	vec3 bounce = reflect(v,n);
	float fres = .04+.55*pow(1.-clamp(-dot(v,n),0.,1.),4.);
	stone += min(heavens(bounce,false),vec3(.6))*fres*.30;
	stone += vec3(1.,.72,.48)*(.10*pow(max(0.,dot(bounce,MOON_DIR)),40.)+.16*pow(max(0.,dot(bounce,MOON_DIR)),400.));
	float lamp = exp(-1.1*length(world.xz-vec2(4.1,2.8)))+exp(-1.1*length(world.xz-vec2(-4.1,2.8)))+exp(-1.3*length(world.xz-vec2(4.3,.4)))+exp(-1.3*length(world.xz-vec2(-4.3,.4)));
	stone += vec3(.62,.22,.05)*lamp*(.7+.6*worn);
	stone *= mix(1.,.55,smoothstep(3.55,4.0,r)*(dais ? 1. : 0.)*step(world.z,3.));
	ALBEDO = stone;
}
