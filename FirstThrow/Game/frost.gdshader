shader_type canvas_item;
// The room behind the pause menu: out of focus, darker and a little blue.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
void fragment() {
	vec3 c = vec3(0.);
	for (int i=0;i<8;i++) {
		float a = float(i)*.7853982;
		c += textureLod(screen,SCREEN_UV+vec2(cos(a),sin(a))*SCREEN_PIXEL_SIZE*7.,2.6).rgb;
	}
	c *= .125;
	float grey = dot(c,vec3(.30,.59,.11));
	c = mix(vec3(grey),c,.72)*vec3(.40,.47,.58);
	float edge = length((UV-.5)*vec2(1.15,1.));
	COLOR = vec4(c*mix(1.,.45,smoothstep(.2,.8,edge)),1.);
}
