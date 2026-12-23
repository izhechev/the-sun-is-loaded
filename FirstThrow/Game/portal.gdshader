shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, blend_mix, depth_prepass_alpha;
uniform int tint=2;
uniform float age=0.;
void fragment(){
	vec2 p=(UV-.5)*2.12;
	float r=length(p);
	float a=atan(p.y,p.x);
	float t=age;
	float curl=sin(5.*a+19.*r-4.*t+1.6*sin(3.*a+8.*r-t));
	float streak=cos(9.*a+32.*r-5.*t+curl*2.);
	float w=.79+.012*curl+.009*streak;
	vec3 c=mix(vec3(.015,.014,.15),vec3(.012,.41,.62),r*r);
	c+=vec3(.018,.28,.39)*smoothstep(.15,.96,curl)*r;
	c+=vec3(.05,.52,.61)*smoothstep(.83,1.,streak)*r*r;
	c+=vec3(.67,1.58,1.65)*exp(-27.*abs(r-w));
	c+=vec3(2.6,1.27,.33)*exp(-69.*abs(r-.866));
	c+=vec3(2.1,1.32,.56)*exp(-112.*abs(r-.95))*(.6+.4*sin(48.*a+t));
	c+=vec3(.84,.72,.36)*exp(-8.*r);
	if(tint==7){c=vec3(c.r*.25,c.b*1.12,c.b*1.21);}
	if(tint==6){c=vec3(c.g*.74,c.b*1.25,c.r*.28);}
	if(tint==5){c=vec3(c.b*1.6,c.g*.43,c.r*.14);}
	if(tint==3){c=vec3(c.b*1.35,c.g*.79,c.r*.48);}
	if(tint==4){c=vec3(c.b*.89,c.r*.38,c.b*1.17);}
	if(tint==1){c=vec3(c.r*.43,c.b,c.g*.91);}
	ALBEDO=c;
	ALPHA=(1.-smoothstep(.948,1.,r))*(1.-smoothstep(.868,.90,r)*.8+smoothstep(.92,.948,r)*.8);
}
