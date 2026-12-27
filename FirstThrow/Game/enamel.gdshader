shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform float brass = 0.0;
uniform float stone = 0.0;
uniform float plant = 0.0;
uniform float glow = 0.0;
// Copies of the planting only show inside this box, and never across the path.
uniform vec3 plot_from = vec3(-999.);
uniform vec3 plot_to = vec3(999.);
uniform float path = 0.;
uniform mat3 dye = mat3(1.);   // turns every colour of the room
uniform float snow = 0.;       // lies on whatever faces up
uniform float aura = 0.;       // light along the edges of leaves, and in spots on them
uniform vec3 aura_tone = vec3(.08,.85,.72);
varying vec3 world;

float grain(vec2 p) {
    vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
    q+=dot(q,q.yzx+33.33);
    return fract((q.x+q.y)*q.z);
}
float noise2(vec2 q) {
    vec2 k=floor(q), f=fract(q);
    f=f*f*(3.-2.*f);
    return mix(mix(grain(k),grain(k+vec2(1,0)),f.x),mix(grain(k+vec2(0,1)),grain(k+vec2(1)),f.x),f.y);
}
void vertex() {
    world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    if(plant>.0){
        float phase = TIME*1.35 + world.x*1.28 + world.z*.78;
        VERTEX.x += .014*sin(phase)*sin(world.y*.85+.28);
        VERTEX.z += .007*cos(phase*1.4);
    }
}
void fragment() {
    if (any(lessThan(world,plot_from)) || any(greaterThan(world,plot_to)) || (path>0. && world.y<2.6 && abs(world.x)<path)) { discard; }
    // Clamped, because a leaf seen exactly edge-on stretches its painted colour far past white, and the glow then flares.
    vec3 tone=max(dye*clamp(COLOR.rgb,0.,1.),vec3(0.));
    vec2 tile=world.xz+world.y*vec2(.34,1.);
    float patina = noise2(tile*3.7)*.53+noise2(tile*13.)*.32+noise2(tile*67.)*.15;
    vec3 base=mix(tone*.77,tone*1.14,patina);
    vec3 normal_world=mat3(INV_VIEW_MATRIX)*NORMAL;
    float height_shade=.68+.32*smoothstep(-.15,1.7,world.y);
    float warmth = smoothstep(.08,.38,base.r-base.b);
    if(stone>0.){
        float variation = noise2(tile*2.7+patina*.58);
        base *= mix(.49,.78,variation);
        base *= .75+.25*smoothstep(.0,1.3,3.54-abs(world.x));
        base += vec3(.033,.014,.006)*smoothstep(.97,1.,sin(tile.x*3.4+tile.y*7.9+patina*17.))*variation;
    }
    if (plant>0.){
        float sunlit = smoothstep(-.1,.94,normal_world.y)*.65+.35;
        base*=mix(vec3(.30,.5,.65),vec3(.78,1.03,.86),sunlit);
        base *= mix(.93,.59,smoothstep(.0,2.9,world.z));
        EMISSION=base*vec3(.17,.14,.12)*sunlit;
    }
    ALBEDO=base*height_shade;
    METALLIC=brass*mix(.47,.75,warmth);
    ROUGHNESS=clamp(.68-.21*brass-.08*stone-.02*plant+.3*(patina-.5),.19,.9);
    SPECULAR=.34-.14*plant;
    EMISSION += glow*tone+brass*warmth*base*.18;
    if (aura>0.) {
        float rim=pow(clamp(1.-abs(dot(NORMAL,VIEW)),0.,1.),2.4);
        float spots=smoothstep(.74,.84,noise2(tile*11.+world.zy*5.))*smoothstep(.45,.65,noise2(tile*2.1+7.));
        EMISSION+=aura_tone*aura*(rim*.34+spots*.95*(.7+.3*sin(TIME*1.1+world.x*3.+world.z*2.)));
    }
    if (snow>0.) {
        float lies=snow*smoothstep(.10,.58,normal_world.y+.55*(patina-.5));
        float rime=snow*plant*.42*(.5+patina);
        lies=clamp(max(lies,rime),0.,1.);
        ALBEDO=mix(ALBEDO,vec3(.70,.80,.92)*(.86+.22*patina),lies);
        METALLIC*=1.-lies;
        ROUGHNESS=mix(ROUGHNESS,.92,lies);
        EMISSION=mix(EMISSION,vec3(.07,.10,.15),lies);
    }
}
