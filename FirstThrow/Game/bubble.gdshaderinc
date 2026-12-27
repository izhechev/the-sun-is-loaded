// What makes a monster look like a balloon: soft light that wraps around it, a bright bow and a dot where a window
// would be mirrored, a light edge, and a thin film of colour like on a soap bubble.
uniform float puff = 1.;      // how strong the mirrored window is
uniform vec3 blush = vec3(1.,.30,.34); // the colour light takes on where it fades out

// The bend of the surface as a flat disc: 0 looks at you, .5 is the outline.
vec2 disc(vec3 n, vec3 view) {
	vec3 r = reflect(-view,n);
	return r.xy/max(1e-3,2.*sqrt(dot(r.xy,r.xy)+(r.z+1.)*(r.z+1.)));
}
float bow(vec2 p, float at, float wide, float from, float to) {
	float r = length(p);
	float a = degrees(atan(p.y,p.x));
	float s = max(fwidth(r),.002)*1.6+.004;
	float ends = clamp((abs(a-.5*(from+to))-.5*(to-from))/57.3*r,0.,1.);
	float d = length(vec2(max(0.,abs(r-at)),ends));
	return 1.-smoothstep(wide-s,wide+s,d);
}
float window_light(vec3 n, vec3 view) {
	vec2 p = disc(n,view);
	float big = bow(p,.335,.030,112.,150.);
	float dot_ = 1.-smoothstep(.016,.028,length(p-.340*vec2(cos(radians(171.)),sin(radians(171.)))));
	float low = .16*bow(p,.400,.022,-68.,-22.);
	return max(max(big,dot_),low)*puff;
}
vec3 film(float edge, vec3 n) {
	return .55+.45*cos(6.2831853*(vec3(.02,.36,.70)+edge*.9+n.y*.25+n.x*.15));
}
