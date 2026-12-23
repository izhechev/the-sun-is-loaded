shader_type sky;
void sky(){
	vec3 d = EYEDIR;
	float elevation = max(d.y,0.);
	vec3 deep = vec3(.005,.047,.142);
	vec3 water = mix(deep,vec3(.008,.44,.55),smoothstep(-.15,.42,d.y));
	float beam = d.x+.28*d.y+.008*sin(d.y*11.+TIME*.8);
	float rays = .46+.29*sin(beam*31.+d.z*3.)+.15*sin(beam*83.)+.1*cos(beam*179.);
	water += vec3(.18,.49,.42)*rays*smoothstep(-.14,.59,d.y);
	vec2 uv = d.xz/max(elevation,.035);
	float surface = sin(uv.x*6.+sin(uv.y*4.+TIME)) + cos(uv.y*5.+sin(uv.x*4.+TIME*.42));
	water += vec3(.51,.89,.76)*(.3+.7*pow(1.-abs(sin(surface)),3.))*smoothstep(.19,.95,elevation);
	COLOR=water;
}
