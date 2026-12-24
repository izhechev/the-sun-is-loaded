shader_type sky;
render_mode use_half_res_pass;

float hash(vec2 p){
    vec3 p3=fract(p.xyx*vec3(.1031,.1021,.0973));
    p3+=dot(p3,p3.yzx+33.33);
    return fract((p3.x+p3.y)*p3.z);
}
float noise2(vec2 q){
    vec2 k=floor(q), f=fract(q);
    f=f*f*(3.-2.*f);
    return mix(mix(hash(k),hash(k+vec2(1,0)),f.x),mix(hash(k+vec2(0,1)),hash(k+vec2(1)),f.x),f.y);
}
float pillows(vec2 p){
    float cloud = 0.;
    mat2 shift=mat2(vec2(1.81,1.12),vec2(-1.12,1.81));
    float strength=.54;
    for(int k=0;k<5;k++){
        cloud+=strength*noise2(p);
        p=shift*p+vec2(3.21,17.4);
        strength*=.49;
    }
    return cloud;
}
// The cloud map is flat, so behind you its two ends did not meet. Cross-fade into a second one there.
float clouds(vec2 st, vec2 shift, vec3 d){
    float ahead=pillows(st*vec2(6.3,12.4)+vec2(20.3,6.6)+shift);
    float turn=smoothstep(1.75,2.45,abs(st.x));
    if (turn<=0.) { return ahead; }
    float behind=pillows(vec2(atan(-d.x,d.z),st.y)*vec2(6.3,12.4)+vec2(71.7,31.2)+shift);
    return mix(ahead,behind,turn);
}
void sky(){
    if (AT_HALF_RES_PASS || AT_CUBEMAP_PASS) {
        vec3 d=EYEDIR;
        vec2 st = vec2(atan(d.x,-d.z),d.y);
        float beam=clamp(dot(d,normalize(vec3(-.382,.29,-1.))),0.,1.);
        vec3 blue=mix(vec3(1.68,.814,.32),vec3(.083,.52,.89),smoothstep(.08,.31,d.y));
        blue=mix(blue,vec3(.018,.19,.46),smoothstep(.26,.64,d.y));
        float p=clouds(st,vec2(0.),d);
        float light=clouds(st,vec2(-.15,.42),d);
        float a=smoothstep(.509,.547,p);
        float tops=clamp((p-light)*2.65+.6,0.,1.);
        vec3 cumulus=mix(vec3(.427,.612,.91),vec3(1.72,1.26,.866),tops);
        blue=mix(blue,cumulus,a*smoothstep(0.,.11,d.y));
        blue+=vec3(.58,.266,.059)*pow(beam,28.)+vec3(2.84,1.26,.42)*pow(beam,390.)+vec3(3.9,3.8,2.1)*smoothstep(.9994,.99955,beam);
        COLOR=blue;
    }else{
        COLOR=HALF_RES_COLOR.rgb;
    }
}
