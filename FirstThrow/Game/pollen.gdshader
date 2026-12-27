shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, blend_add;
varying float energy;
uniform vec3 tint = vec3(1.,.712,.219);

void vertex() {
    float a=COLOR.r*6.283185;
    float t=TIME*(.27+.25*COLOR.g);
    vec3 drift=vec3(.183*sin(t*1.41+a),.17*sin(t*.99+a*2.7),.136*cos(t+a));
    energy=smoothstep(.15,.96,.5+.5*cos(t*2.7+a));
    VERTEX+=drift;
}
void fragment() {
    vec2 p=2.*UV-1.;
    float d=length(p);
    float base=1.-smoothstep(.0,.90,d);
    float gleam=1.-smoothstep(.08,.38,d);
    ALBEDO=tint*(.45*base*base+gleam*1.17);
    ALPHA=energy;
}
