shader_type sky;
// Never seen directly. Gives brass and glass indoors something warm to reflect.
uniform vec3 warm = vec3(1.6,.86,.32);
uniform vec3 cool = vec3(.03,.06,.08);
void sky() {
	vec3 d = EYEDIR;
	float lamps = smoothstep(.62,.86,d.y)*.9+smoothstep(.93,.99,abs(d.x))*smoothstep(.35,.0,abs(d.y-.15))*1.4+smoothstep(.95,.99,d.z)*.7;
	COLOR = mix(cool,cool*2.4,smoothstep(-.4,.5,d.y))+warm*lamps;
}
