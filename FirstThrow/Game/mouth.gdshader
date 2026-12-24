shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
// Teeth, gums, tongue and throat. The mesh is wrapped onto the face, the lower half drops with the jaw,
// and only what you could really see between the lips is drawn.
#include "res://mouth.gdshaderinc"
uniform vec3 room = vec3(.46,.44,.62); // what the wet surfaces reflect
uniform vec3 stain = vec3(.40,.215,.075);
varying flat float kind;
varying flat vec3 eye;
varying flat mat4 to_view;
varying vec3 place;
varying vec3 seat;

void vertex() {
	kind = floor(UV2.x*8.);
	float low = 1.-UV2.y;
	vec3 m = VERTEX;
	vec3 n = NORMAL;
	// The jaw swings down and out.
	float a = .26*jaw*low;
	mat2 swing = mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
	vec2 hinge = vec2(-.30,-.16);
	m.yz = hinge+swing*(m.yz-hinge);
	n.yz = swing*n.yz;
	seat = m;
	m.y += curve*m.x*m.x-.90*jaw*gape*low;
	vec2 p = spot+m.xy*size;
	const float s = .008;
	vec2 slope = vec2(face_z(p+vec2(s,0.))-face_z(p-vec2(s,0.)),face_z(p+vec2(0.,s))-face_z(p-vec2(0.,s)))/(2.*s);
	place = vec3(p,face_z(p)+stand+m.z*size);
	NORMAL = normalize(vec3(n.xy-slope*n.z,n.z));
	VERTEX = place;
	eye = (inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz;
	to_view = VIEW_MATRIX*MODEL_MATRIX;
}

vec3 surroundings(vec3 r) {
	vec3 c = mix(vec3(.045,.022,.030),room,smoothstep(-.45,.85,r.y));
	float pane = smoothstep(.10,.0,abs(r.x+.40)-.15)*smoothstep(.10,.0,abs(r.y-.52)-.19)*step(0.,r.z);
	float strip = smoothstep(.10,.0,abs(r.x-.62)-.05)*smoothstep(.2,.0,abs(r.y-.30)-.30)*step(0.,r.z);
	return c+vec3(6.2,5.9,5.4)*pane+vec3(1.5,1.4,1.5)*strip;
}

void fragment() {
	// Follow the line of sight to the point where it enters the mouth.
	vec3 ray = place-eye;
	vec3 q = place;
	float t = 1.;
	for (int i=0;i<4;i++) {
		t = (face_z(q.xy)+stand-eye.z)/ray.z;
		q = eye+ray*t;
	}
	vec2 lipline = (q.xy-spot)/size;
	float reach = length(ray);
	float deep = (1.-t)*reach/size;
	vec2 e = edges(lipline.x);
	float above = e.x-lipline.y;
	float below = lipline.y-e.y;
	bool fang = kind > 4.5 && kind < 5.5;
	bool tusk = kind > 5.5;
	float inside = fang ? above : (tusk ? below : min(above,below));
	if (abs(lipline.x) > half_width() || inside < -.012) { discard; }
	bool drool = kind > 3.5 && kind < 4.5;
	if (drool && jaw < .14) { discard; }
	// Draw it just in front of the skin, in the right order. The body needs no hole,
	// so any creature can wear any mouth. Long teeth also pass in front of the opposite lip.
	float over = 0.;
	if (fang) { over = 1.-smoothstep(-.005,.075,below); }
	if (tusk) { over = 1.-smoothstep(-.005,.075,above); }
	// The upper fangs close outside the lower row, as they do in a cat.
	float crown = fang || tusk ? .0030*smoothstep(.36,.52,1.-UV.y) : 0.;
	float layer = min(t,1.)+max(0.,1.-t)*.012-(over*.105*size+crown)/reach;
	vec4 clip = PROJECTION_MATRIX*(to_view*vec4(eye+ray*layer,1.));
	DEPTH = clip.z/clip.w;

	vec3 n = normalize(NORMAL);
	vec3 l = normalize(vec3(-.40,.60,.69));
	float ao = clamp(COLOR.a,0.,1.);
	vec3 tint = clamp(COLOR.rgb,0.,1.);
	tint *= tint;
	// The lips keep the light out: dark under the upper one, darker the further back you look.
	float shade = mix(.34,1.,smoothstep(.0,.24,above))*mix(.62,1.,smoothstep(-.02,.09,below));
	shade *= exp(-1.55*max(0.,deep-.13));
	shade = max(shade,.92*over);
	shade *= mix(.16,1.,ao);
	vec3 col;
	float wet = 1.;
	float shine = .045;
	float gloss = 0.;
	if (kind < .5 || kind > 4.5) {
		// Enamel: ivory, stained at the gum, cooler and see-through at the tip.
		float along = clamp((1.-UV.y)*1.46-.46,0.,1.);
		float across = UV.x;
		float id = hash(floor(COLOR.rg*97.));
		float lines = noise(vec2(across*22.+id*40.,along*1.6+id*9.));
		float bands = noise(vec2(across*2.+id*7.,along*15.+id*31.));
		float blotch = noise(vec2(across*3.+id*13.,along*4.+id*3.));
		vec3 bone = tint*vec3(1.,.935,.79);
		bone *= .955+.05*lines+.05*bands;
		bone = mix(bone,stain*(.8+.4*bands),exp(-along/.075)*.60+.14*smoothstep(.60,.95,blotch));
		bone = mix(bone,vec3(.55,.585,.60),smoothstep(.58,1.,along)*.40);
		float crack = noise(vec2(across*6.+id*51.,along*1.4+id*17.));
		bone *= 1.-.13*(1.-smoothstep(.0,.022,abs(crack-.52)))*smoothstep(.15,.5,along);
		n = normalize(n+vec3((lines-.5)*.05,(bands-.5)*.04,0.));
		float wrap = .5+.5*dot(n,l);
		wrap *= wrap;
		col = bone*(vec3(.24,.20,.23)+vec3(1.02,.97,.88)*wrap);
		// Light soaks into a tooth and comes out warm on the dark side.
		col += bone*vec3(.42,.17,.09)*(1.-wrap)*.42;
		col *= shade;
		col *= mix(.46,1.,smoothstep(.0,.66,dot(n,VIEW)));
		gloss = 1.;
	} else if (kind < 1.5) {
		vec2 g = seat.xy;
		float pores = noise(g*64.)+.5*noise(g*131.);
		float vein = abs(noise(g*vec2(9.,6.)+3.)-.5)+abs(noise(g*vec2(19.,11.)+8.)-.5)*.5;
		n = normalize(n+vec3(noise(g*46.)-.5,noise(g*46.+31.)-.5,0.)*.30);
		float wrap = .5+.5*dot(n,l);
		vec3 meat = tint*mix(vec3(.62,.50,.56),vec3(1.05),smoothstep(.0,.10,vein));
		meat *= .86+.13*pores;
		col = meat*(vec3(.24,.17,.21)+vec3(1.0,.90,.84)*wrap*wrap)*shade;
		col += vec3(.30,.022,.020)*pow(1.-max(0.,dot(n,VIEW)),2.2)*.45*shade;
		wet = 1.25;
		gloss = .6;
	} else if (kind < 2.5) {
		vec2 g = vec2(UV.x*34.,UV.y*74.);
		float bumps = noise(g)+.6*noise(g*2.1);
		n = normalize(n+vec3(noise(g+vec2(.6,0.))-noise(g-vec2(.6,0.)),noise(g+vec2(0.,.6))-noise(g-vec2(0.,.6)),0.)*.40);
		float wrap = .5+.5*dot(n,l);
		vec3 meat = tint*(.72+.30*bumps);
		meat = mix(meat,vec3(.62,.36,.34),.16*smoothstep(.75,1.25,bumps));
		col = meat*(vec3(.22,.15,.18)+vec3(1.0,.88,.82)*wrap*wrap)*shade;
		wet = .9;
		gloss = .35;
	} else if (kind < 3.5) {
		float wrap = .5+.5*dot(n,l);
		float folds = .75+.35*sin(deep*21.+2.*noise(lipline*5.));
		col = tint*vec3(1.25,.80,.75)*(.34+.75*wrap)*exp(-1.05*deep)*folds*mix(.35,1.,smoothstep(.0,.4,above));
		wet = .5*exp(-1.1*deep);
	} else {
		col = vec3(.20,.16,.16)*shade;
		shine = .20;
		wet = 1.6;
	}
	float edge = 1.-max(0.,dot(n,VIEW));
	float fres = shine+.60*edge*edge*edge*edge*edge;
	col += surroundings(reflect(-VIEW,n))*fres*wet*mix(.10,1.,shade);
	float high = max(0.,dot(n,normalize(l+VIEW)));
	col += vec3(1.,.97,.93)*gloss*(.62*pow(high,120.)+.12*pow(high,18.))*shade;
	ALBEDO = mix(col,vec3(1.5,1.05,.80)*(.35+.65*shade),flash*.55);
}
