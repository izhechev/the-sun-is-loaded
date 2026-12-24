shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform float wetness : hint_range(0.,1.) = 1.;
uniform float light_up = 0.;
uniform float moon = 0.;
uniform float hit = 0.;
uniform float charge = 0.;
uniform vec3 source = vec3(.5,.2,.3);
uniform float flat_color = 0.;
uniform float shadow = 1.;
uniform float detail = 0.;
uniform float hollow = 0.;
varying vec3 local_pos;

void vertex() {
    local_pos = VERTEX;
}

void fragment() {
    vec3 n = normalize(NORMAL);
    vec3 light = normalize(vec3(-.62,.72,.44));
    vec3 half_vec = normalize(light + VIEW);
    float diffuse = smoothstep(-.8, .89, dot(n,light));
    float high = max(0.,dot(n,half_vec));
    float view_dot = max(0.,dot(n,VIEW));
    float fresnel = pow(1.-view_dot,2.4);
    float back = max(0.,dot(n,normalize(vec3(.79,.49,-.41))));
    vec3 ink = clamp(COLOR.rgb,0.,1.);
    vec3 result = ink * mix(vec3(.50,.225,.59),vec3(1.20,.95,.94),diffuse);
    result += vec3(.065,.015,.046)*wetness*max(0.,-n.y);
    result += wetness*(vec3(.31,.14,.088)*fresnel + vec3(1.25,.68,.26)*pow(back,3.8));
    result += wetness*(.067*pow(high,13.) + 1.05*pow(high,202.))*vec3(1.,.88,.8);
    vec3 cast=normalize(source+vec3(.01,.0,.2));
    float glow=pow(max(0.,dot(n,cast)),3.0);
    result += vec3(1.55,.59,.056)*(glow+.22*fresnel)*light_up;
    result += vec3(.45,.24,.093)*smoothstep(.76,1.,n.x)*smoothstep(-.10,.66,n.y);
    if (detail>.5) {
        vec2 uv=local_pos.xy;
        uv.x = abs(uv.x);
        float eye = length((uv-vec2(.285,.109))*vec2(1.04,.93));
        result *= mix(vec3(.69,.31,.52),vec3(1.),smoothstep(.145,.245,eye));
        result += vec3(.25,.029,.006)*(1.-smoothstep(.155,.28,length((uv-vec2(.515,-.07))*vec2(.83,1.79))));
    }
    result = mix(result,vec3(.024,.20,.46)*result.r+vec3(.04,.77,.94)*result.rrr+result.ggb*.48,moon);
    result = mix(result,result*mix(vec3(1.42,.39,.2),vec3(1.12,.13,.34),moon)+vec3(.39,.085,.007)*fresnel,charge);
    ALBEDO = mix(mix(result*shadow,ink,flat_color),vec3(1.75,1.08,.72)+result*.32,hit*.78);
    ALBEDO = mix(ALBEDO,vec3(.030,.002,.022),hollow);
}
