shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, blend_mix;

void fragment() {
    float edge=abs(UV.x*2.-1.);
    float center=1.-smoothstep(.10,.51,edge);
    ALBEDO=clamp(COLOR.rgb,0.,1.)*(.96+center*1.52)+vec3(.68,.48,.12)*center;
    ALPHA=clamp(COLOR.a,0.,1.)*(1.-smoothstep(.21,1.,edge));
}
