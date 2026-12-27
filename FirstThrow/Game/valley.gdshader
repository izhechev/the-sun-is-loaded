shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform mat3 dye = mat3(1.);
uniform float snow = 0.;
uniform vec3 dusk = vec3(1.);
void fragment() {
    vec3 dir = normalize((INV_VIEW_MATRIX * vec4(-VIEW,0.)).xyz);
    float sun = max(0.,dot(dir, normalize(vec3(-.382,.29,-1.))));
    ALBEDO = clamp(COLOR.rgb,0.,1.) * .81 + vec3(.34,.119,.024)*pow(sun,36.);
    ALBEDO = max(dye*ALBEDO,vec3(0.));
    if (snow > 0.) {
        float value = dot(ALBEDO,vec3(.30,.59,.11));
        ALBEDO = mix(ALBEDO,mix(vec3(.30,.40,.55),vec3(.96,.98,1.05),smoothstep(.04,.42,value))*dusk,snow);
    }
}
