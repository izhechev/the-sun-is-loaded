shader_type canvas_item;
render_mode unshaded;
uniform sampler2D frame : hint_screen_texture, repeat_disable, filter_linear;
uniform float strength = 0.;
uniform int kind = 0;
uniform float clock = 0.;
uniform float blend = 0.;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 p = uv - .5;
	float r = length(p);
	float edge = smoothstep(.12,.62,r);
	float t = clock;
	vec3 base = texture(frame,uv).rgb;
	vec3 color = base;
	if (kind == 0) {
		// Moving, prismatic outlines at the edges of the scene.
		vec2 shift = .009*edge*vec2(sin(17.*uv.y+t*1.6),cos(12.*uv.x-t));
		color.r = texture(frame,uv+shift).r;
		color.b = texture(frame,uv-shift).b;
		color += edge*.13*cos(vec3(0.,2.1,4.2)+r*32.-t*1.6);
	} else if (kind == 1) {
		// The perimeter breathes and a petal pattern grows around it.
		float angle = atan(p.y,p.x);
		float petals = sin(8.*angle+t*.55+3.*sin(18.*r-t));
		vec2 drift = p*edge*(.031*sin(2.4*t+12.*r)+petals*.011);
		color = texture(frame,uv+drift).rgb;
		color += edge*vec3(.09,.18,.07)*smoothstep(.20,.98,petals);
	} else if (kind == 2) {
		// A muted, drifting duplicate of the room.
		vec3 ghost = texture(frame,uv+p*.058+vec2(.02*sin(t),.012*cos(t))).rgb;
		color = mix(base,ghost,.14+.26*edge);
		color = mix(color,vec3(.77,.94,1.)*dot(color,vec3(.21,.72,.07)),.48);
	} else if (kind == 3) {
		// A dim double pulse without moving the reticle.
		float wave = sin(9.*t+.55*sin(2.*t));
		float beat = .5+.5*wave;
		color *= 1.-edge*(.11+.17*beat);
		color.r += edge*(.06+.12*beat);
	} else if (kind == 5) {
			float mist = .5+.5*sin(p.y*11.+t+sin(7.*p.x-t));
			color=mix(base,vec3(.16,.68,.39),edge*(.12+.25*mist));
	} else {
		// Vary the mix for each find.
		float drift = sin(14.*r-t*(.7+blend))*.015;
		vec3 offset = texture(frame,uv+p*drift*edge).rgb;
		color = mix(base,offset,.72);
		color += edge*vec3(.16,-.04,.135)*(.68+.32*cos(4.*uv.x+t+blend*9.));
		color.b=mix(color.b,texture(frame,uv+vec2(edge*.016*blend,.0)).b,.66);
	}
	COLOR=vec4(mix(base,color,strength),1.);
}
