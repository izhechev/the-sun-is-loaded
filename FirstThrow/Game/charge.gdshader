shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform float progress : hint_range(0.,1.) = 0.;
uniform float distance_to_player = 5.;
void fragment() {
    float x=abs(2.*UV.x-1.);
    float y=UV.y;
    float w=clamp(fwidth(x),.008,.08);
    float edge=1.-smoothstep(.043-w,.05+w,abs(x-.9));
    float flow=fract((y*distance_to_player+x*.63)*1.44-progress*1.36);
    float chevron=(1.-smoothstep(.054,.109,abs(flow-.50)))*(1.-smoothstep(.49,.65,x));
    float fade=smoothstep(.0,.12,y)*(1.-smoothstep(.78,.97,y));
    float illumination=1.-smoothstep(progress-.02,progress+.12,y);
    vec3 fill=mix(vec3(.86,.033,.026),vec3(1.34,.12,.02),illumination);
    ALBEDO=mix(fill,vec3(2.4,1.08,.22),max(chevron,edge*.65));
    ALPHA=fade*min(.92,.33+.17*illumination+.68*edge+.7*chevron)*(1.-smoothstep(.945,.99,x));
}
