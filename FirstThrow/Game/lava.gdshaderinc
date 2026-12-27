// Cartoon lava: three oranges that run into each other, and bubbles that swell and pop.
float lava_dice(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
vec3 lava(vec2 p, float t) {
	float s = sin(p.x*.80+1.2*sin(p.y*.52+t*.22)+t*.18)+sin(p.y*.95+1.1*sin(p.x*.61-t*.19)-t*.15);
	vec3 c = mix(vec3(.72,.070,.014),vec3(1.05,.21,.022),smoothstep(-1.5,-.1,s));
	c = mix(c,vec3(1.35,.52,.055),smoothstep(.60,1.15,s));
	for (int i=0;i<2;i++) {
		float size = i==0 ? 1.9 : 1.1;
		vec2 q = p/size+float(i)*.37;
		vec2 cell = floor(q), f = fract(q)-.5;
		float k = lava_dice(cell+float(i)*31.);
		if (k < .35) { continue; }
		float life = fract(t*(.09+.10*k)+k*7.);
		vec2 at = (vec2(lava_dice(cell+3.),lava_dice(cell+7.))-.5)*.36;
		float d = length(f-at), soft = .012+fwidth(q.x)+fwidth(q.y);
		float big = .19*smoothstep(0.,.75,life);
		float whole = 1.-smoothstep(.80,.83,life);
		c = mix(c,mix(vec3(1.25,.34,.030),vec3(1.7,.95,.20),smoothstep(big*.2,big,d)),smoothstep(big,big-soft,d)*whole);
		c = mix(c,vec3(2.0,1.7,.95),smoothstep(big*.24,big*.24-soft,length(f-at-vec2(-.38,-.42)*big))*whole*step(.05,big));
		float gone = (life-.80)/.20;
		c = mix(c,vec3(1.6,.80,.14),smoothstep(.022+soft,.022,abs(d-.19-.16*gone))*(1.-whole)*(1.-gone));
	}
	return c;
}
