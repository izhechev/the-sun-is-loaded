// Light on toys: it wraps around, shade is soft and leans toward violet, never black.
void light() {
	float d = dot(NORMAL,LIGHT);
	float round_ = smoothstep(-.38,.90,d);
	float seen = LIGHT_IS_DIRECTIONAL ? mix(.40,1.,ATTENUATION) : ATTENUATION;
	DIFFUSE_LIGHT += LIGHT_COLOR/PI*seen*round_*mix(vec3(.72,.70,1.),vec3(1.),smoothstep(.05,.8,round_*seen));
	DIFFUSE_LIGHT += BACKLIGHT/max(ALBEDO,vec3(.01))*LIGHT_COLOR/PI*seen*.45*smoothstep(.2,-.9,d);
	float g = max(.05,ROUGHNESS*ROUGHNESS);
	SPECULAR_LIGHT += LIGHT_COLOR/PI*ATTENUATION*SPECULAR_AMOUNT*(1.+1.4*METALLIC)*.08*pow(max(0.,dot(NORMAL,normalize(VIEW+LIGHT))),2./(g*g))/g;
}
