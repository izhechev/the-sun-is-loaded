shader_type spatial;
render_mode unshaded;
void fragment(){
	vec2 p=(UV-.5)*60.;
	float r=length(p);
	float a=atan(p.y,p.x);
	float t=TIME*.75;
	float w=sin(p.x*3.+t+sin(p.y*4.))+cos(p.y*3.-t+cos(p.x*5.+t));
	vec3 stone=mix(vec3(.016,.075,.14),vec3(.049,.34,.34),.5+.25*w);
	float arc=abs(fract(a*3.8197+.5)-.5);
	float seams=smoothstep(.475,.499,arc)+smoothstep(.48,.5,abs(fract(r+.5)-.5));
	stone*=1.-.55*clamp(seams,0.,1.);
	float trim=min(abs(r-3.57),abs(r-3.86));
	float petal=length(vec2((r-2.27)*.9,arc*2.35));
	trim=min(trim,abs(petal-1.)*.39);
	stone=mix(stone,vec3(.89,.51,.155),1.-smoothstep(.013,.029,trim));
	stone+=vec3(.11,.67,.6)*pow(1.-abs(sin(w*2.+t*.7)),6.)*.45;
	stone+=vec3(.2,.8,.9)*(1.-smoothstep(.009,.029,abs(r-3.74)));
	ALBEDO=mix(stone,vec3(.018,.19,.25),smoothstep(4.,8.,r));
}
