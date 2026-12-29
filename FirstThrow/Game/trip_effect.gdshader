shader_type canvas_item;
render_mode unshaded;
uniform sampler2D frame : hint_screen_texture, repeat_disable, filter_linear;
uniform float strength = 0.;
uniform int kind = 0;       // by number in pills.gd; 6 is every MDMA and 7 the comedown
uniform float clock = 0.;
uniform float blend = 0.;
uniform float dark = 0.;    // it went the wrong way
uniform vec3 hue = vec3(1.,.5,.8);

vec3 rainbow(float t) { return .5+.5*cos(6.2831853*(t+vec3(0.,.33,.67))); }
float grey(vec3 c) { return dot(c,vec3(.30,.59,.11)); }

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 p = uv-.5;
	float r = length(p);
	// Around the crosshair you always see clearly.
	float edge = smoothstep(.13,.60,r);
	float t = clock;
	vec3 base = texture(frame,uv).rgb;
	vec3 color = base;
	if (kind == 0) {
		// Everything has a rainbow around it, and the walls flow. On a bad one the picture is torn into mirrors.
		vec2 flow = .016*edge*vec2(sin(17.*uv.y+t*1.7),cos(12.*uv.x-t*1.2));
		float a = atan(p.y,p.x);
		flow += .010*edge*dark*vec2(sign(sin(a*6.+t*.6)),0.);
		color.r = texture(frame,uv+flow*1.4).r;
		color.g = texture(frame,uv+flow*.3).g;
		color.b = texture(frame,uv-flow*1.4).b;
		color = mix(color,color*(.55+.95*rainbow(r*2.2-t*.22+grey(color)*.8)),edge*.75);
		color *= 1.-.35*dark*edge;
	} else if (kind == 1) {
		// The room breathes, and something grows in from its corners.
		float a = atan(p.y,p.x);
		float petals = sin(8.*a+t*.5+3.*sin(16.*r-t));
		vec2 drift = p*edge*(.055*sin(2.1*t+9.*r)+petals*.020);
		color = texture(frame,uv+drift).rgb;
		vec3 grown = mix(vec3(.95,.62,.25),vec3(.30,.85,.40),.5+.5*sin(a*3.+t*.4));
		color = mix(color,grown,edge*edge*smoothstep(.25,.95,petals)*.55*(1.-.5*dark));
		color *= 1.-.45*dark*edge;
	} else if (kind == 2) {
		// Slow and far away, with a second room behind the first.
		vec2 lag = vec2(.030*sin(t*.7),.018*cos(t*.55));
		vec3 ghost = texture(frame,uv+p*.10+lag).rgb;
		vec3 other = texture(frame,uv-p*.05-lag).rgb;
		color = mix(base,max(ghost,other),.22+.38*edge);
		color = mix(color,mix(vec3(.70,.95,1.05),vec3(.45,.50,.85),dark)*grey(color)*1.15,.60);
		color *= 1.-(.18+.25*dark)*edge;
	} else if (kind == 3) {
		// Your heart, and a picture that is too sharp.
		float beat = pow(.5+.5*sin(9.*t+.6*sin(2.*t)),3.);
		vec3 blur = .25*(texture(frame,uv+vec2(.0022,0.)).rgb+texture(frame,uv-vec2(.0022,0.)).rgb+texture(frame,uv+vec2(0.,.0035)).rgb+texture(frame,uv-vec2(0.,.0035)).rgb);
		color = clamp(base+(base-blur)*1.4,0.,1.4);
		color = mix(vec3(grey(color)),color,.70)*1.10;
		color *= 1.-edge*(.25+.35*beat);
		color.r += edge*(.10+.30*beat)*(.5+.5*dark);
	} else if (kind == 5) {
		// Soft and green, with smoke that never quite leaves.
		float mist = .5+.5*sin(p.y*9.+t*.6+sin(6.*p.x-t*.5)*1.6);
		vec3 blur = .25*(texture(frame,uv+vec2(.004,.003)*edge).rgb+texture(frame,uv-vec2(.004,.003)*edge).rgb+texture(frame,uv+vec2(-.004,.003)*edge).rgb+texture(frame,uv+vec2(.004,-.003)*edge).rgb);
		color = mix(base,blur,.8);
		color = mix(color,mix(vec3(.42,.95,.45),vec3(.95,.72,.30),dark),edge*(.16+.34*mist));
	} else if (kind == 6) {
		// MDMA: everything shines in the colour of the stamp, and it goes with the beat.
		float beat = pow(1.-fract(t/.46875),2.6);
		vec2 pull = p*(.010*beat+.010*edge*sin(t*1.3));
		color = texture(frame,uv-pull).rgb;
		vec3 glow = .25*(texture(frame,uv+vec2(.010,.0)).rgb+texture(frame,uv-vec2(.010,.0)).rgb+texture(frame,uv+vec2(0.,.016)).rgb+texture(frame,uv-vec2(0.,.016)).rgb);
		color = mix(vec3(grey(color)),color,1.28);
		// A bright room must not turn white.
		float calm = 1.-.72*smoothstep(.45,.95,grey(base));
		color += smoothstep(.45,1.1,glow)*.24*calm;
		float a = atan(p.y,p.x);
		float beams = pow(.5+.5*sin(a*9.+t*.8),6.)*smoothstep(.22,.75,r);
		color = mix(color,color*.62+hue*.45,edge*(1.-calm)*.55);
		color += hue*(edge*(.16+.34*beat)+beams*(.20+.30*beat))*calm;
	} else if (kind == 7) {
		// And then the lights go on.
		color = texture(frame,uv+vec2(.004*sin(t*1.1),.006*sin(t*.8))*edge).rgb;
		color = mix(color,vec3(grey(color))*vec3(.92,.96,1.04),.78)*(.86-.42*edge);
	} else {
		// Pink, and a different kind of wrong every time.
		float drift = sin(14.*r-t*(1.1+blend))*.026;
		vec2 off = p*drift*edge+vec2(edge*.020*sin(t*2.3+blend*9.),0.);
		color = vec3(texture(frame,uv+off).r,texture(frame,uv+off*.4).g,texture(frame,uv-off).b);
		color = mix(color,vec3(1.,.42,.76)*(.35+grey(color)),edge*(.30+.22*sin(t*3.1+blend*7.)));
	}
	COLOR = vec4(mix(base,color,strength),1.);
}
