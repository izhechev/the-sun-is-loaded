shader_type canvas_item;
render_mode unshaded;

uniform float gate = 0.;
uniform vec3 gate_tint = vec3(1.,.86,.57);
uniform float hit = 0.;
uniform float stare = 0.;
uniform float fall : hint_range(0.,1.) = 0.;

void fragment() {
    vec2 delta=(UV-vec2(.48,.47))*vec2(1.19,.92);
    float d=length(delta);
    float outer=smoothstep(.33,.80,d);
    float floor_shade=smoothstep(.76,1.,UV.y);
    float shade=.29*outer+.158*floor_shade;
    vec3 tone=vec3(.008,.066,.094);
    if (fall>0.) {
        float weight=smoothstep(.03,.46,fall)*(1.-smoothstep(.76,.995,fall));
        float close=smoothstep(.22,.62,fall)*(1.-smoothstep(.70,.98,fall));
        float x=UV.x*2.-1.;
        float seam=.56-.07*x*x;
        float lid=UV.y<seam ? (seam-UV.y)/.58 : (UV.y-seam)/.54;
        float edge=lid+.37*x*x-1.42+1.54*close;
        float mask=smoothstep(-.10,.10,edge);
        float dusk=weight*(.17+.54*outer);
        tone=mix(tone,vec3(.045,.009,.048),weight);
        tone=mix(tone,vec3(.003,.011,.025),mask);
        shade=mix(shade,1.,max(mask,dusk));
    }
    float hurt = hit*smoothstep(.31,.77,d);
    tone=mix(tone,vec3(.86,.095,.075),hurt);
    shade+=.48*hurt;
    // You stand in the light of the eye.
    float seen=stare*smoothstep(.24,.82,d);
    tone=mix(tone,vec3(1.,.50,.05),seen);
    shade+=.46*seen;
    // Going through a portal: streaks in the colour of the next room close in from the edges.
    float flood=smoothstep(.0,1.,gate);
    if (flood>0.) {
        vec2 p=(UV-.5)*vec2(1.6,1.);
        float r=length(p);
        float a=atan(p.y,p.x);
        float streak=.5+.5*sin(a*17.+2.2*sin(a*5.+gate*2.)+r*3.);
        float half_way=flood*(1.-flood)*4.;
        flood=clamp(flood+half_way*(r*.62-.34+.22*(streak-.5)),0.,1.);
        tone=mix(tone,mix(vec3(1.),gate_tint,clamp(.52+r*.62-.16*streak*half_way,0.,1.)),flood);
    }
    COLOR=vec4(tone,mix(shade,1.,flood));
}
