shader_type canvas_item;
render_mode unshaded;
// The two big powers, seen through your own eyes.
// Supernova: a white heart, fat rays and a ring that bends the air. Solar Eclipse: everything turns to ice, and round heaps
// of frost grow in from the edges.
uniform sampler2D frame : hint_screen_texture, repeat_disable, filter_linear;
uniform float nova = -1.;   // 0 to 1 while it bursts
uniform float ice = 0.;     // how frozen the room is
uniform float dusk = 0.;    // the moment the moon covers the sun
uniform float shape = 1.6;

// How far it is to a row of balls that sits on the edge of the screen. `e` is the distance to that edge.
float heaps(float along, float e, float seed) {
	const float STEP = .150;
	float d = 9.;
	for (int i=-1;i<=1;i++) {
		float cell = floor(along/STEP)+float(i);
		float size = .078+.026*sin(cell*2.4+seed);
		d = min(d,length(vec2(along-(cell+.5)*STEP,e))-size*ice);
	}
	return d;
}

void fragment() {
	vec2 p = (SCREEN_UV-.5)*vec2(shape,1.);
	float r = length(p);
	vec2 way = p/max(r,.0001);
	vec2 bend = vec2(0.);
	float x = 9.;
	if (nova >= 0.) {
		float reach = .04+1.45*(1.-pow(1.-nova,2.4));
		x = (r-reach)/(.034+.07*nova);
		bend -= way*x*exp(-x*x)*.075*(1.-nova);
	}
	vec3 c = texture(frame,SCREEN_UV+bend/vec2(shape,1.)).rgb;
	if (ice > 0. || dusk > 0.) {
		float grey = dot(c,vec3(.30,.59,.11));
		vec3 cold = mix(vec3(.10,.10,.48),mix(vec3(.24,.52,1.),vec3(.88,.98,1.),smoothstep(.35,.95,grey)),smoothstep(.0,.55,grey));
		c = mix(c,cold,.84*ice);
		vec2 e = vec2(shape*.5,.5)-abs(p);
		float d = min(heaps(p.x+.4*sign(p.y),e.y,1.),heaps(p.y+.7*sign(p.x),e.x,4.));
		d = min(d,length(e)-.17*ice);
		float soft = .0035;
		c = mix(c,vec3(.66,.88,1.),smoothstep(soft,-soft,d-.030*ice)*.72*step(.01,ice));
		c = mix(c,vec3(.95,.985,1.),smoothstep(soft,-soft,d)*step(.01,ice));
		c *= mix(vec3(1.),vec3(.24,.18,.46),dusk*smoothstep(-.1,.75,1.-abs(r-.10)));
	}
	if (nova >= 0.) {
		float fade = 1.-nova;
		float turn = atan(p.y,p.x)+nova*.5;
		float rays = smoothstep(-.12,.12,sin(turn*14.));
		float heart = smoothstep(.34+.5*nova,.10,r)*pow(fade,1.4);
		c = mix(c,c*vec3(1.12,1.01,.86),fade*.8);
		c = mix(c,vec3(1.,.90,.52),rays*.62*pow(fade,1.6)*smoothstep(1.1,.1,r));
		// The ring: gold outside, white inside.
		c = mix(c,vec3(1.,.78,.22),smoothstep(1.15,.95,abs(x))*pow(fade,.8)*.92);
		c = mix(c,vec3(1.,.99,.92),smoothstep(.62,.46,abs(x))*pow(fade,.8));
		c = mix(c,vec3(1.,.98,.88),heart);
	}
	COLOR = vec4(c,1.);
}
