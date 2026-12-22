shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float line(float d,float w){float aa=max(fwidth(d),.001);return 1.-smoothstep(w,w+aa,abs(d));}
void fragment(){
	vec2 p=world.xz-vec2(0.,1.4);
	float r=length(p),a=atan(p.y,p.x);
	float t=TIME;
	float rip=sin(p.y*18.+sin(p.x*5.+t))+sin(p.y*32.+p.x*2.-t);
	vec3 water=mix(vec3(.015,.04,.16),vec3(.38,.095,.24),smoothstep(3.,28.,-p.y));
	water+=vec3(.98,.48,.26)*smoothstep(.5,1.8,rip)*exp(-1.3*abs(p.x+.045*p.y+.24*rip));
	water+=vec3(.014,.036,.068)*rip;
	vec3 stone=vec3(.025,.069,.126)+vec3(.016,.038,.06)*cos(a*16.)*sin(r*2.);
	stone+=vec3(.02,.07,.07)*smoothstep(2.4,3.8,r);
	float arc=abs(fract(a*8./3.14159265+.5)-.5);
	float petal=length(vec2((r-2.23)/1.50,arc*2.35));
	float gold=max(line(r-3.98,.039),line(r-3.81,.011));
	gold=max(gold,line(r-1.10,.024));
	gold=max(gold,line(r-.96,.009));
	gold=max(gold,line((petal-1.)*1.1,.009)*smoothstep(1.08,1.15,r));
	gold=max(gold,line(abs(r-3.36)+arc*1.3-.24,.014));
	stone=mix(stone,vec3(.84,.46,.17)*(.79+.21*cos(a*7.)),gold);
	stone+=vec3(.074,.49,.59)*line(r-3.89,.016);
	stone+=vec3(.06,.3,.43)*line(petal-.82,.002)*smoothstep(1.13,1.35,r);
	ALBEDO=mix(stone,water,smoothstep(4.09,4.11,r)*(1.-smoothstep(2.,3.,p.y)*(1.-smoothstep(2.25,2.4,abs(p.x)))));
}
