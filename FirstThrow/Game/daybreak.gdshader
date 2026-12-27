shader_type sky;
render_mode use_half_res_pass;

uniform mat3 dye = mat3(1.);
uniform float night = 0.;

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
// Deep blue, a river of stars, and a slow green curtain of light behind the hills.
vec3 midnight(vec3 d){
    vec2 st=vec2(atan(d.x,-d.z),d.y);
    vec3 c=mix(vec3(.020,.085,.130),vec3(.004,.014,.055),smoothstep(-.05,.42,d.y));
    c=mix(c,vec3(.002,.005,.024),smoothstep(.35,.9,d.y));
    float river=exp(-10.*pow(d.y-.42-.30*sin(st.x*.8+.9),2.));
    c+=vec3(.030,.045,.110)*river*(.4+1.1*pillows(st*vec2(5.,9.)));
    for(int k=0;k<2;k++){
        float n=k==0 ? 74. : 33.;
        vec2 cell=st*n;
        vec2 id=floor(cell);
        vec2 at=vec2(hash(id+3.1),hash(id+7.7))*.6+.2;
        float r=length((fract(cell)-at)*vec2(max(.25,cos(d.y*1.3)),1.));
        float pick=hash(id+float(k)*31.);
        c+=mix(vec3(.60,.80,1.),vec3(1.,.86,.70),hash(id+13.))*smoothstep(k==0 ? .11 : .085,0.,r)*step(.80-.22*river,pick)*smoothstep(.02,.22,d.y)*(k==0 ? 1.2 : 2.6)*(.75+.25*sin(TIME*1.7+pick*60.));
    }
    float fold=st.x*2.1+.5*sin(st.x*1.7+TIME*.05)+.35*noise2(vec2(st.x*3.,TIME*.08));
    float foot=.10+.07*sin(fold*1.3)+.05*sin(fold*2.9+1.);
    float curtain=smoothstep(foot-.012,foot+.02,d.y)*exp(-max(0.,d.y-foot)*5.2);
    float rays=.45+.55*noise2(vec2(fold*9.,TIME*.10));
    c+=mix(vec3(.05,.85,.50),vec3(.45,.12,.75),smoothstep(.05,.36,d.y-foot))*curtain*rays*.55;
    return c;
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
        COLOR=max(dye*blue,vec3(0.));
        if (night>0.) { COLOR=mix(COLOR,midnight(d),night); }
    }else{
        COLOR=HALF_RES_COLOR.rgb;
    }
}
