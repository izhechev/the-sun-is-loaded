shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "res://lava.gdshaderinc"
varying vec3 p;
uniform float ice = 0.;
uniform mat3 dye = mat3(1.);
void vertex(){
    p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 ray=p-CAMERA_POSITION_WORLD;
    vec2 a=p.xz*4.6;
    float t=TIME;
    float swell=sin(a.y*1.52+sin(a.x*.6+t*.47)+.77*t);
    float r=sin(a.y*3.15+sin(a.x-.6*t)*1.6+t*.9)+sin(a.y*5.45+cos(a.x*1.68+t*.71)*1.77-.91*t);
    float shore = smoothstep(.0,1.35,max(abs(p.x)-3.60,-p.z-2.75));
    shore *= smoothstep(0.,1.0,7.85-abs(p.x))*.75+.25;
    float rear = smoothstep(.0,2.50,p.z+7.5);
    // Follow the reflected sightline back to the piers, then break it with tiny waves.
    vec3 reflection = vec3(ray.x,-ray.y,ray.z);
    // Whichever wall it meets first, front, back or side, has a pier every 3.75.
    float to_end = ((reflection.z<0. ? -7.55 : 11.20)-p.z)/(abs(reflection.z)<.001 ? .001 : reflection.z);
    float to_side = ((reflection.x<0. ? -11.25 : 11.25)-p.x)/(abs(reflection.x)<.001 ? .001 : reflection.x);
    vec3 wall = p+reflection*max(0.,min(to_end,to_side));
    float u=(to_end<to_side ? wall.x : wall.z+7.55)+.052*r+.048*swell+.087*sin(a.y-1.6*t);
    float v=wall.y+.048*swell+.039*r;
    float pier=abs(mod(u+1.875,3.75)-1.875);
    float depth=mix(.25,1.,smoothstep(.2,.82,pier))*mix(.56,1.,smoothstep(.1,.66,v));
    vec3 tint=mix(vec3(.002,.038,.06),vec3(.006,.189,.196),depth*rear);
    float glint=smoothstep(.15,.55,cos(a.x*.32+sin(a.y*.94+t))+.36*swell);
    tint+=vec3(.006,.033,.031)*(swell*.3+r*.38);
    tint+=vec3(.43,.29,.097)*(1.-smoothstep(.003,.051,abs(v-.19)))*glint;
    tint+=vec3(.1,.066,.028)*(1.-smoothstep(.0,.088,abs(pier-.19)))*glint;
    float sun=smoothstep(.77,1.,dot(normalize(reflection),normalize(vec3(-.382,.29,-1.))));
    float shimmer=smoothstep(1.38,1.89,r)*smoothstep(-.45,.65,sin(a.y*1.3-a.x*.15+.22*t));
    tint+=vec3(.15,.19,.175)*shimmer+vec3(1.9,1.13,.37)*shimmer*pow(sun,4.);
    ALBEDO=max(dye*(max(tint,vec3(.001,.012,.017))*mix(.34,.95,shore)),vec3(0.));
    if (ice>0.) {
        // Frozen: deep blue where it is clear, white cracks through it, and snow blown over the rest.
        vec2 q=p.xz;
        float cloud=smooth_noise(q*.9)*.6+smooth_noise(q*2.7+4.)*.4;
        vec3 frozen=mix(vec3(.030,.150,.250),vec3(.30,.55,.70),smoothstep(.25,.85,cloud));
        frozen+=vec3(.05,.10,.14)*smooth_noise(q*17.);
        frozen=mix(frozen,vec3(.80,.92,1.),.75*exp(-plates(q*.62+3.,0.)*70.)+.38*exp(-plates(q*1.7+9.,0.)*60.)*smoothstep(.4,.7,cloud));
        float blown=smoothstep(.52,.74,smooth_noise(q*.62+11.)*.65+smooth_noise(q*2.1)*.35+.30*(1.-shore));
        frozen=mix(frozen,vec3(.74,.84,.95)*(.92+.12*smooth_noise(q*23.)),blown);
        frozen+=vec3(.55,.36,.26)*pow(sun,5.)*(1.-blown)*.8;
        ALBEDO=mix(ALBEDO,dye*frozen*mix(.62,1.,shore),ice);
    }
}
