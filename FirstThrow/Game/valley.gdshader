shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

void fragment() {
    vec3 dir = normalize((INV_VIEW_MATRIX * vec4(-VIEW,0.)).xyz);
    float sun = max(0.,dot(dir, normalize(vec3(-.382,.29,-1.))));
    ALBEDO = clamp(COLOR.rgb,0.,1.) * .81 + vec3(.34,.119,.024)*pow(sun,36.);
}
