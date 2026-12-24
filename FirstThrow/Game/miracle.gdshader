shader_type canvas_item;
render_mode unshaded;
// The two big powers, seen through your own eyes.
// Supernova: a white-hot heart, a ring of bent air and long rays. Solar Eclipse: the light goes out and the edges freeze.
uniform sampler2D frame : hint_screen_texture, repeat_disable, filter_linear;
uniform float nova = -1.;   // 0 to 1 while it bursts
uniform float ice = 0.;     // how frozen the room is
uniform float dusk = 0.;    // the moment the moon covers the sun
uniform float shape = 1.6;

float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }

// Distance to the nearest crystal edge, and which way that edge faces.
vec3 crystal(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = p-cell;
	float near = 9.;
	float next = 9.;
	vec2 way = vec2(0.);
	for (int y=-1;y<=1;y++) for (int x=-1;x<=1;x++) {
		vec2 o = vec2(float(x),float(y));
		vec2 q = o+vec2(hash(cell+o),hash(cell+o+17.3))-f;
		float d = dot(q,q);
		if (d < near) { next = near; near = d; way = q; }
		else if (d < next) next = d;
	}
	return vec3(sqrt(next)-sqrt(near),way);
}

void fragment() {
	vec2 p = (SCREEN_UV-.5)*vec2(shape,1.);
	float r = length(p);
	vec2 way = p/max(r,.0001);
	vec2 bend = vec2(0.);
	float ring = 0.;
	if (nova >= 0.) {
		float reach = .04+1.45*(1.-pow(1.-nova,2.4));
		float wide = .05+.16*nova;
		float x = (r-reach)/wide;
		ring = exp(-x*x)*(1.-nova);
		bend -= way*x*exp(-x*x)*.075*(1.-nova);
	}
	float rime = 0.;
	float glint = 0.;
	if (ice > 0.) {
		vec3 big = crystal(p*7.);
		vec3 small = crystal(p*19.+4.);
		float grow = length(p/vec2(shape,1.)*vec2(1.12,1.))+.055*big.x-.07*small.x;
		rime = smoothstep(.56-.15*ice,.70-.10*ice,grow)*ice;
		glint = (1.-smoothstep(.0,.10,big.x))*.55+(1.-smoothstep(.0,.13,small.x))*.35;
		bend += (big.yz*.018+small.yz*.010)*rime;
	}
	vec2 uv = SCREEN_UV+bend/vec2(shape,1.);
	vec3 c = texture(frame,uv).rgb;
	if (ice > 0. || dusk > 0.) {
		float grey = dot(c,vec3(.30,.59,.11));
		c = mix(c,grey*vec3(.60,.86,1.22)+vec3(.0,.012,.03),.46*ice);
		c = mix(c,vec3(.70,.90,1.)*(.55+.45*grey)+glint*vec3(.26,.30,.30),rime*.74);
		c *= 1.-.74*dusk*smoothstep(-.1,.75,1.-abs(r-.10));
	}
	if (nova >= 0.) {
		float fade = 1.-nova;
		float turn = atan(p.y,p.x);
		float rays = pow(.5+.5*sin(turn*9.+1.3*sin(turn*4.)),7.)+.7*pow(.5+.5*sin(turn*23.+2.),9.);
		float heart = exp(-r*r*mix(7.,20.,nova));
		vec3 light = vec3(1.,.90,.70)*heart*pow(fade,1.4)*1.02;
		light += vec3(1.,.66,.28)*rays*exp(-r*1.7)*pow(fade,1.7)*.62;
		light += vec3(1.,.74,.38)*ring*.80;
		c = mix(c,c*vec3(1.12,1.01,.86),fade*.8);
		// Light added the way film adds it: it glows to white without burning yellow.
		c = 1.-(1.-min(c,vec3(1.)))*(1.-clamp(light,0.,1.));
	}
	COLOR = vec4(c,1.);
}
