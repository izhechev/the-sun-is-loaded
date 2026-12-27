shader_type spatial;
render_mode specular_schlick_ggx;
#include "res://space.gdshaderinc"
// A round floor of fat tiles: a sun with sixteen rays around the treasure, a ring of diamonds, then checks out to the wall.
#include "res://floor.gdshaderinc"
uniform float night = 0.;
const vec3 CREAM = vec3(1.,.78,.48);
const vec3 PEACH = vec3(1.,.50,.22);
const vec3 BLUE = vec3(.045,.17,.88);
const vec3 SKY = vec3(.26,.48,1.);
const vec3 GOLD = vec3(1.,.52,.045);
const vec3 GROOVE = vec3(.26,.075,.030);

void fragment() {
	vec2 p = world.xz-vec2(0.,2.42);
	float r = length(p);
	vec3 tone; float d; float wide = .14;
	if (r < 3.72) {
		vec2 s = round_table(p,16.);
		bool long_ = mod(s.y,2.) == 0.;
		float along = clamp(r*cos(s.x),1.9,long_ ? 3.25 : 2.85);
		float ray = mix(.27,.10,(along-1.9)/1.35)-length(vec2(r*cos(s.x)-along,r*sin(s.x)));
		tone = ray > 0. ? (long_ ? GOLD : PEACH) : CREAM;
		d = ray > 0. ? ray : min(-ray,3.70-r);
	} else if (r < 4.62) {
		vec2 s = round_table(p,30.);
		float gem = (.34-abs(r-4.17)-abs(r*sin(s.x))*.92)*.72;
		tone = gem > 0. ? SKY : BLUE;
		d = gem > 0. ? gem : min(min(r-3.74,4.60-r),-gem);
	} else {
		vec2 q = world.xz*mat2(vec2(.7071,-.7071),vec2(.7071,.7071))/1.05;
		vec2 id = floor(q);
		d = min(-rbox((q-id-.5)*1.05,vec2(.50),.15),r-4.64);
		tone = mod(id.x+id.y,2.) < .5 ? CREAM : PEACH;
	}
	vec3 groove = GROOVE;
	if (night > .5) {
		// The same floor in the dark: violet, with light in every joint.
		float value = dot(tone,vec3(.30,.55,.15));
		tone = mix(vec3(.050,.016,.20),vec3(.50,.17,.86),value);
		if (r < 3.72 && tone.r > .0 && abs(value-dot(GOLD,vec3(.30,.55,.15))) < .02) { tone = vec3(1.,.16,.52); }
		groove = vec3(1.,.13,.62);
	}
	LAY(tone,d,wide,.34,groove)
	if (night > .5) { EMISSION += vec3(1.,.10,.55)*smoothstep(.055,.0,d)*(.50+.28*sin(TIME*1.7-r*1.9)); }
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
#include "res://soft_light.gdshaderinc"
