shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
#include "res://space.gdshaderinc"
// Teeth, gums, tongue and throat. The mesh is wrapped onto the face, the lower half drops with the jaw,
// and only what you could really see between the lips is drawn.
#include "res://bubble.gdshaderinc"
#include "res://mouth.gdshaderinc"
varying flat float kind;
varying flat vec3 eye;
varying flat mat4 to_view;
varying vec3 place;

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
	bool fang = kind > 3.5 && kind < 4.5;
	bool tusk = kind > 4.5;
	float inside = fang ? above : (tusk ? below : min(above,below));
	if (abs(lipline.x) > half_width() || inside < -.012) { discard; }
	// Draw it just in front of the skin, in the right order. The body needs no hole,
	// so any creature can wear any mouth. Long teeth also pass in front of the opposite lip.
	float over = 0.;
	if (fang) { over = 1.-smoothstep(-.005,.075,below); }
	if (tusk) { over = 1.-smoothstep(-.005,.075,above); }
	// The upper fangs close outside the lower row, as they do in a cat.
	float crown = fang || tusk ? .0030*smoothstep(.36,.52,1.-UV.y) : 0.;
	float layer = min(t,1.)+max(0.,1.-t)*.012-(over*.170*size+crown)/reach;
	vec4 clip = PROJECTION_MATRIX*(to_view*vec4(eye+ray*layer,1.));
	DEPTH = nearness(clip);

	vec3 n = normalize(NORMAL);
	vec3 l = normalize(vec3(-.40,.60,.69));
	float ao = clamp(COLOR.a,0.,1.);
	vec3 tint = clamp(COLOR.rgb,0.,1.);
	tint *= tint;
	// The lips keep the light out: dark under the upper one, darker the further back you look.
	float shade = mix(.42,1.,smoothstep(.0,.22,above))*mix(.70,1.,smoothstep(-.02,.09,below));
	shade *= exp(-1.25*max(0.,deep-.13));
	shade = max(shade,.95*over);
	shade *= mix(.38,1.,ao);
	float round_ = smoothstep(-.55,.95,dot(n,l));
	float edge = 1.-max(0.,dot(n,VIEW));
	vec3 col;
	float gloss = 0.;
	if (kind < .5 || kind > 3.5) {
		// Teeth like sugar: white at the point, warm where they grow out of the gum.
		float along = clamp((1.-UV.y)*1.46-.46,0.,1.);
		vec3 bone = mix(vec3(1.,.70,.52),vec3(1.,.985,.94),smoothstep(-.05,.42,along));
		col = bone*mix(vec3(.60,.52,.74),vec3(1.12),round_)*shade;
		col += bone*vec3(.20,.13,.24)*edge*edge*shade;
		gloss = 1.;
	} else if (kind < 1.5) {
		col = tint*mix(vec3(.50,.36,.52),vec3(1.18,1.05,1.02),round_)*shade+tint*.35*edge*edge*shade;
		gloss = .75;
	} else if (kind < 2.5) {
		// A soft line down the middle of the tongue.
		col = tint*mix(vec3(.50,.34,.50),vec3(1.20,1.06,1.04),round_)*shade;
		col *= 1.-.22*exp(-pow((UV.x-.5)/.07,2.))*smoothstep(.15,.5,UV.y);
		gloss = .7;
	} else {
		col = tint*(.42+.58*round_)*exp(-.95*deep)*mix(.45,1.,smoothstep(.0,.4,above));
	}
	col += vec3(1.,.98,.95)*gloss*shade*(.70*window_light(n,VIEW)+.16*pow(max(0.,dot(n,normalize(l+VIEW))),14.));
	ALBEDO = mix(col,vec3(1.5,1.05,.80)*(.35+.65*shade),flash*.55);
	ALBEDO = to_screen(ALBEDO);
}
