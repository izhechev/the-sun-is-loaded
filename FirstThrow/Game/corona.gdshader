shader_type spatial;
render_mode unshaded, fog_disabled, blend_add, cull_disabled, depth_draw_never;
uniform float homebound = 0.;

void fragment() {
    vec2 p = (UV-.5)*2.;
    float radius = length(p);
    float core = pow(max(0.,1.-radius),3.);
    float angle = atan(p.y,p.x) - TIME*.91;
    float sparkle=pow(max(0.,cos(8.*angle)),13.)*smoothstep(.28,.37,radius)*(1.-smoothstep(.38,.60,radius));
    float glint=pow(max(0.,cos(4.*angle)),29.)*smoothstep(.27,.44,radius)*(1.-smoothstep(.45,.68,radius));
    vec3 halo=mix(vec3(1.,.345,.04),vec3(.2,.94,.71),homebound);
    ALBEDO=halo*(1.14*core+.67*sparkle+.88*glint);
    ALPHA=1.-smoothstep(.74,1.,radius);
}
