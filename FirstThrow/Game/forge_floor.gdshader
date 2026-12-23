shader_type spatial;
render_mode unshaded;
void fragment(){
	vec2 p=(UV-.5)*100.;
	float t=TIME;
	vec2 q=p+vec2(.34*sin(p.y*3.+t),.21*sin(p.x*4.-t));
	float heat=.58*sin(q.x*4.+t+sin(5.*q.y+t))+.29*cos(q.y*13.-t+q.x*4.)+.18*sin(22.*q.y+17.*q.x+t);
	heat+=.1*sin(q.x*54.+q.y*71.-t);
	vec3 lava=mix(vec3(.45,.012,.007),vec3(2.6,.59,.018),smoothstep(-.4,.95,heat));
	vec2 tile=abs(fract(p*vec2(.72,.94)+.5)-.5);
	float gap=max(tile.x,tile.y);
	float r=length(p);
	float edge=smoothstep(.477,.498,gap);
	float brass=1.-smoothstep(.018,.04,abs(r-3.85));
	brass+=1.-smoothstep(.02,.05,abs(r-4.1));
	brass+=1.-smoothstep(.014,.034,abs(r-1.6));
	vec3 stone=vec3(.034,.026,.057)+.012*heat+vec3(.18,.034,.01)*pow(gap*2.,7.);
	stone+=brass*vec3(.84,.34,.06)+edge*lava*.25;
	ALBEDO=mix(stone,lava,smoothstep(5.1,5.14,r));
}
