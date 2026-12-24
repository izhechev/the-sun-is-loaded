// Lips: a soft rim that follows the opening and fades into the skin around it.
#include "res://mouth.gdshaderinc"
uniform vec3 skin = vec3(.98,.20,.27);
uniform vec3 inner = vec3(.27,.018,.040);

vec3 lip_at(float a, float b) {
	float w = half_width();
	float t = a*6.2831853;
	float x = -w*cos(t);
	vec2 e = edges(x);
	float up = sin(t);
	vec2 at = vec2(x,up >= 0. ? e.x : e.y);
	vec2 out_way = normalize(vec2(-cos(t)/w,up/max(.12,(e.x-e.y)*.62)));
	float full = 1.-.28*jaw;
	// Fine creases gather the lip as it stretches.
	float crease = .008*sin(x*64.)*sin(x*23.+1.)*(1.-abs(cos(t)))*(.3+grin);
	at += out_way*mix(-.026,.21,pow(b,1.25))*full;
	float height = (.070*full+crease)*sin(3.14159*pow(b,.60));
	vec2 p = spot+at*size;
	return vec3(p,face_z(p)+stand+.003+height*size);
}
