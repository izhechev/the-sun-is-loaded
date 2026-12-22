shader_type sky;
float hash(vec2 p) { return fract(sin(dot(mod(p,512.),vec2(12.9898,78.233)))*43758.5453); }
float noise(vec2 p){
	vec2 i=floor(p),u=fract(p);
	u=u*u*(3.-2.*u);
	return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+1.),u.x),u.y);
}
float mist(vec2 p){
	return .58*noise(p)+.27*noise(p*2.08)+.11*noise(p*4.29)+.04*noise(p*8.6);
}
void sky(){
	vec3 ray=EYEDIR;
	vec2 p=vec2(atan(ray.x,-ray.z),asin(ray.y));
	float h=p.y;
	vec3 c=mix(vec3(.94,.28,.31),vec3(.118,.048,.29),smoothstep(-.05,.20,h));
	c=mix(c,vec3(.009,.015,.106),smoothstep(.15,.43,h));
	vec2 st=p*82.;
	float star=hash(floor(st));
	c+=vec3(.72,.93,1.)*smoothstep(.90,1.,star)*(1.-smoothstep(.015,.115,length(fract(st)-.5)))*smoothstep(.08,.26,h);
	float d=length(p-vec2(.045,.201));
	c+=vec3(.49,.37,.45)*exp(-10.*d);
	c+=vec3(1.,.72,.35)*.38*(1.-smoothstep(.0004,.0016,abs(d-.137)));
	c=mix(c,vec3(2.4,1.84,1.14)*(.86+.24*mist(p*38.)),1.-smoothstep(.106,.108,d));
	float wisps=mist(p*vec2(5.,40.)+21.);
	c=mix(c,vec3(1.3,.52,.33),smoothstep(.56,.86,wisps)*.58*(1.-smoothstep(.10,.30,h)));
	for(int i=0;i<4;i++){
		float t=float(i);
		float edge=mist(vec2(p.x*7.+t*9.,t+29.))*.29-.031*t-.035+.12*abs(p.x)-.058*exp(-abs(p.x)*10.);
		vec3 rock=mix(vec3(.27,.105,.23),vec3(.012,.018,.087),t/3.);
		rock+=vec3(.19,.084,.11)*exp(-max(0.,edge-h)*20.);
		c=mix(c,rock,1.-smoothstep(edge-.002,edge,h));
	}
	COLOR=c;
}
