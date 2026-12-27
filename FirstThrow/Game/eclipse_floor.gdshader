shader_type spatial;
render_mode specular_schlick_ggx, cull_disabled, fog_disabled;
#include "res://space.gdshaderinc"
// Fat dark tiles with the course of an eclipse in silver. The light around the boss's head lies on them.
#include "res://floor.gdshaderinc"
uniform float dawn = 1.;
uniform float blood = 0.;
uniform float corona = 1.;
uniform vec3 head = vec3(0.,2.46,-1.85);
const vec3 INK = vec3(.018,.018,.085);
const vec3 SLATE = vec3(.060,.060,.235);
const vec3 LILA = vec3(.185,.18,.47);
const vec3 SILVER = vec3(.62,.64,.90);
const vec3 GOLD = vec3(.92,.50,.13);
const vec3 GROOVE = vec3(.006,.005,.030);

void fragment() {
	vec2 p = world.xz-vec2(0.,4.8);
	float r = length(p);
	if (r > 5.62) { discard; }
	vec3 metal = mix(mix(SILVER,vec3(1.1,.10,.10),blood*(1.-dawn)*.85),GOLD,dawn);
	vec3 tone; float d; float wide = .14;
	if (r > 4.44) {
		vec2 s = round_table(p,26.);
		d = min(min(r-4.46,5.50-r),(3.14159265/26.-abs(s.x))*r-.012);
		tone = mod(s.y,2.) == 0. ? LILA : SLATE;
	} else if (r > 2.50) {
		// Twelve suns, each a little more covered than the last, then free again.
		vec2 s = round_table(p,12.);
		vec2 c = vec2(r*sin(s.x),r*cos(s.x)-3.46);
		float n = mod(s.y+6.,12.)-6.;
		float away = length(c);
		float cover = .40-length(c-vec2((n < 0. ? -1. : 1.)*abs(n)/6.*.86,0.));
		float disc = .44-away, rim = .60-away;
		if (disc > 0.) { bool dark = cover > 0.; tone = dark ? INK : metal; d = min(disc,abs(cover)); }
		else if (rim > 0.) { tone = SLATE; d = min(rim,-disc); }
		else { tone = INK*1.6; d = min(min(r-2.52,4.42-r),-rim); }
	} else {
		vec2 s = round_table(p,16.);
		bool long_ = mod(s.y,2.) == 0.;
		float along = clamp(r*cos(s.x),1.12,long_ ? 2.12 : 1.78);
		float ray = mix(.19,.065,(along-1.12)/1.0)-length(vec2(r*cos(s.x)-along,r*sin(s.x)));
		float hole = .62-r, lip = .16-abs(r-.79);
		if (hole > 0.) { tone = INK*.5; d = hole; }
		else if (lip > 0.) { tone = metal; d = lip; }
		else if (ray > 0.) { tone = long_ ? metal : LILA; d = ray; }
		else { tone = SLATE; d = min(min(-ray,2.48-r),-lip); }
	}
	LAY(tone,d,wide,.32,GROOVE)
	// Follow the mirrored line of sight past the head.
	vec3 v = normalize(world-CAMERA_POSITION_WORLD);
	vec3 m = vec3(v.x,-v.y,v.z);
	float seen = .10+.60*pow(1.-clamp(-v.y,0.,1.),3.);
	vec3 to = head-world;
	float miss = length(world+m*max(0.,dot(to,m))-head);
	vec3 shine = mix(vec3(.62,.66,1.15),vec3(1.3,.16,.16),blood);
	vec3 night = shine*(.75*smoothstep(2.5,1.9,miss)+.35*smoothstep(3.6,2.6,miss))*smoothstep(1.45,1.62,miss)*corona;
	vec3 morning = vec3(1.7,.95,.38)*(.55*smoothstep(.16,.02,length(m.xy-vec2(0.,.06)))+.20);
	EMISSION += mix(night,morning,dawn)*seen*.55;
	ALBEDO *= mix(1.,.55,smoothstep(5.2,5.6,r));
	ALBEDO = to_screen(ALBEDO);
	EMISSION = to_screen(EMISSION);
}
#include "res://soft_light.gdshaderinc"
