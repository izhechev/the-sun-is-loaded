shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform int finish = 0;
uniform float light_up = 0.;
uniform vec3 reel_center;
varying vec3 location;

void vertex() {
    location = (MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
    vec3 n=normalize(NORMAL);
    vec3 eye=normalize(VIEW);
    vec3 key=normalize(vec3(-.69,.75,.49));
    vec3 top=normalize(vec3(.32,.68,-.34));
    float diffuse = smoothstep(-.49,.89,dot(n,key));
    float rim = pow(1.-clamp(dot(n,eye),0.,1.),3.);
    vec3 ink=clamp(COLOR.rgb,0.,1.);
    vec3 reflected=reflect(-eye,n);
    float slant=reflected.y + .17*reflected.x;
    float band=smoothstep(.09,.22,slant)*(1.-smoothstep(.24,.56,slant));
    float horizon=smoothstep(-.28,-.20,slant)*(1.-smoothstep(-.20,-.11,slant));
    float enamel_light=smoothstep(.66,.93,reflected.x)*smoothstep(.1,.64,reflected.y);
    float sky=smoothstep(.1,.85,reflected.y);
    float high=pow(max(0.,dot(n,normalize(eye+key))),78.);
    float back=pow(max(0.,dot(n,top)),3.);
    vec3 ray=reel_center-location;
    float falloff=1.-smoothstep(.038,.161,length(ray));
    float side=max(dot(normalize(ray),n),0.);
    float bounce=pow(max(dot(normalize(ray),reflected),.0),5.);
    vec3 color=ink*mix(vec3(.32,.25,.38),vec3(1.17,1.10,1.04),diffuse);
    vec3 honey=vec3(1.,.51,.107);
    if(finish<=1){
        float metal=finish==1 ? 1. : 0.;
        vec3 reflection=mix(vec3(.19,.35,.47),vec3(1.,.55,.18),metal);
        float occlusion=clamp(sqrt(dot(ink,vec3(.83,1.72,.56)))*1.71,.13,1.);
        color=ink*(.23+.46*diffuse+.78*sky+.34*band);
        color*=mix(vec3(.79,1.,1.02),vec3(1.05,.80,.52),metal);
        color+=reflection*(.37*band+.136*sky+.064*rim+.095*horizon+.21*enamel_light)*occlusion;
        color+=vec3(.69,.85,.98)*(.91*high+.24*back)*occlusion;
        color+=vec3(.02,.031,.023)*smoothstep(.7,1.,n.x);
        color+=light_up*falloff*honey*(.43*side+.68*bounce+.119*rim);
    }else if(finish==2){
        color+=vec3(.076,.056,.046)*(high+rim);
        color+=light_up*falloff*honey*(.33*side+.009);
    }else if(finish==3){
        color=ink*(1.37+.69*light_up+.074*sin(TIME*3.1))+.29*high;
        color+=vec3(1.,.58,.22)*.056*diffuse;
        color+=vec3(.97,.47,.12)*light_up*pow(max(ink.r,0.),3.)*.28;
    }else{
        color=ink*2.6;
    }
    ALBEDO=color;
}
