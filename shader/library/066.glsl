vec2 curlWave(vec2 p,vec2 center,vec2 direction,float amount,float width,float phase){
    vec2 d=p-center;
    float envelope=exp(-dot(d,d)*width);
    float wave=dot(d,direction)+phase;
    vec2 gradient=amount*envelope*(cos(wave)*direction-2.*width*sin(wave)*d);
    return vec2(gradient.y,-gradient.x);
}
vec2 current(vec2 p,float t){
    vec2 v=curlWave(p,vec2(-.58,.16),vec2(3.6,1.25),.205,1.75,t*.12)
          +curlWave(p,vec2(.54,-.23),vec2(-1.9,3.45),-.17,2.15,-t*.1)
          +vec2(.145*sin(p.x*1.9+t*.075)*cos(p.y*1.35-t*.06),-.205*cos(p.x*1.9+t*.075)*sin(p.y*1.35-t*.06));
    return v;
}
void mainImage(out vec4 color,in vec2 pixel){
    float t=uTime;
    vec2 p=uvp(pixel);
    vec2 q=p*1.04;
    for(int i=0;i<2;i++){
        float ti=t*.066-float(i)*.013;
        vec2 v1=current(q,ti);
        vec2 v2=current(q-v1*.05,ti-.006);
        q-=v2*.21;
    }
    vec2 n=rot(.61)*q;
    float warpA=fb(q*1.34+vec2(1.8,t*.011));
    float warpB=noise2(n*5.2+vec2(-t*.012,3.4));
    q+=(vec2(warpA,warpB)-.5)*.15;
    float comb=q.x*4.95+q.y*1.72
              +1.28*sin(q.y*2.32-q.x*.82+t*.04)
              +.76*sin(q.x*2.48+q.y*2.35-t*.036)
              +.35*sin((q.x+q.y)*3.65+t*.026);
    vec2 da=q-vec2(-.59,.16),db=q-vec2(.53,-.24);
    float ra=length(da)+.055,rb=length(db)+.055;
    float spiralA=4.*atan(da.y,da.x)-7.2*log(ra)+t*.06;
    float spiralB=3.*atan(db.y,db.x)-6.1*log(rb)-t*.052;
    float drop=length(q-vec2(.02,.76))*17.+.62*sin(length(q-vec2(.02,.76))*5.1+t*.032);
    float phase=comb+.49*sin(spiralA)+.37*sin(spiralB)+.19*sin(drop);
    phase*=1.42;
    float field=sin(phase+.2*sin(phase*.52+q.y*2.7));
    float aa=max(fwidth(field),.003);
    float ink=1.-smoothstep(-.05-aa,.05+aa,field);
    float boundary=exp(-abs(field)*34.);
    float filament=1.-smoothstep(.012,.031+aa,abs(sin(phase*4.15+.32*sin(spiralA-spiralB))));
    float micro=1.-smoothstep(.018,.046+aa,abs(sin(phase*8.2+.42*sin(drop))));
    float paperGrain=noise2(pixel*.29+vec2(t*.004,-t*.0015));
    float pigment=noise2(q*24.+vec2(t*.007,-t*.005));
    vec3 paper=vec3(.938,.884,.775)+(paperGrain-.5)*.052;
    vec3 inkDark=vec3(.012,.027,.041);
    vec3 inkBlue=vec3(.028,.095,.12);
    vec3 inkTone=mix(inkDark,inkBlue,.24+.42*pigment);
    inkTone*=.88+.16*pigment;
    vec3 c=mix(paper,inkTone,ink);
    c=mix(c,vec3(.2,.46,.44),filament*ink*.78);
    c=mix(c,vec3(.43,.61,.57),micro*ink*.24);
    c=mix(c,vec3(.72,.52,.31),boundary*.14);
    c+=vec3(.012,.017,.014)*(paperGrain-.5);
    color=vec4(clamp(c,0.,1.),1.);
}
