shader_type canvas_item;
// The room behind the pause menu: out of focus, softer and a little violet.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
void fragment() {
	vec3 c = vec3(0.);
	for (int i=0;i<8;i++) {
		float a = float(i)*.7853982;
		c += textureLod(screen,SCREEN_UV+vec2(cos(a),sin(a))*SCREEN_PIXEL_SIZE*7.,2.6).rgb;
	}
	c *= .125;
	COLOR = vec4(mix(c*vec3(.78,.74,.95),vec3(.27,.21,.62),.38),1.);
}
