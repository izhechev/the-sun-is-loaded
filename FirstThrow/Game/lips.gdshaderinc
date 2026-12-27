// Lips: a fat, smooth roll that follows the opening and fades into the skin around it.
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
	float full = 1.-.22*jaw;
	at += out_way*mix(-.030,.24,pow(b,1.15))*full;
	float height = .115*full*sin(3.14159*pow(b,.62));
	vec2 p = spot+at*size;
	return vec3(p,face_z(p)+stand+.003+height*size);
}
