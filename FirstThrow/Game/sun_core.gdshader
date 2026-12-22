shader_type spatial;
render_mode unshaded, fog_disabled;

uniform float brass = 0.;
uniform float homebound = 0.;

void fragment() {
    vec3 n = normalize(NORMAL);
    float face = clamp(dot(n,VIEW),0.,1.);
    float shine = max(0.,dot(n,normalize(vec3(-.5,.57,.72))));
    float heat = smoothstep(.08,1.0,face);
    vec3 hot = mix(vec3(2.8,.091,.002),vec3(3.4,1.38,.021),heat);
    hot += vec3(1.,1.5,.81)*pow(face,7.);
    hot += vec3(2.,2.,2.)*smoothstep(.971,.979,shine);
    hot += vec3(1.7,.58,.035)*smoothstep(.93,.99,face);
    vec3 gold = mix(vec3(.42,.094,.004),vec3(2.15,1.19,.21),smoothstep(.03,.71,face));
    gold += vec3(3.6,2.,.84)*pow(shine,6.);
    gold = mix(gold,vec3(.29,1.92,1.25)*(.55+.6*face),homebound);
    ALBEDO = mix(hot, gold, brass);
}
