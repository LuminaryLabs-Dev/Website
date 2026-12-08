float terrainFbm(vec2 p){return .67*noise2(p)+.33*noise2(p*2.03+vec2(7.,13.));}
float heightField(vec2 p){
    float warp=noise2(p*.085+vec2(3.1,7.2));
    vec2 w=p+vec2((warp-.5)*2.8,0.);
    float broad=terrainFbm(w*.13);
    float mid=noise2(w*.34);
    float duneA=sin(w.x*.17+2.9*broad+w.y*.032);
    float duneB=sin(w.x*.33+2.0*mid-w.y*.055);
    float drifts=.48*(broad-.5)+.19*(mid-.5)+.17*pow(abs(duneA),1.7)+.055*pow(abs(duneB),2.3);
    float ridgeA=1.-abs(sin(p.x*.145+noise2(vec2(p.x*.062,p.y*.027)+vec2(2.3,5.1))*3.1));
    float ridgeB=1.-abs(sin(p.x*.36+noise2(vec2(p.x*.145,p.y*.078)+vec2(8.2,2.7))*2.2));
    float peaks=pow(ridgeA,1.25)*.62+pow(ridgeB,1.55)*.38;
    float rangeA=exp(-pow((p.y-24.5)*.082,2.));
    float rangeB=exp(-pow((p.y-35.5)*.105,2.));
    float mountains=rangeA*(.55+5.7*peaks)+rangeB*(.28+2.7*peaks);
    float crag=(noise2(p*1.05)-.5)*rangeA*.34+(mid-.5)*.045;
    return .43+drifts+mountains+crag;
}
float snowLayer(vec2 uv,float scale,float drift,float size,float density){
    vec2 g=uv*scale+vec2(uTime*drift,-uTime*drift*1.55);
    vec2 id=floor(g),f=fract(g)-.5;
    float seed=h2(id);
    vec2 center=vec2(h2(id+vec2(1.7,9.2)),h2(id+vec2(7.1,2.3)))-.5;
    float d=length(f-center);
    float flake=1.-smoothstep(size,size*1.8,d);
    return flake*step(1.-density,seed)*(.66+.34*sin(uTime*2.1+seed*37.));
}
float iceCells(vec2 x){
    vec2 n=floor(x),f=fract(x);
    float d1=10.,d2=10.;
    for(int y=-1;y<=1;y++)for(int x0=-1;x0<=1;x0++){
        vec2 g=vec2(float(x0),float(y));
        vec2 r=g+.5+.72*(vec2(h2(n+g),h2(n+g+vec2(19.1,7.7)))-.5)-f;
        float d=dot(r,r);
        if(d<d1){d2=d1;d1=d;}else if(d<d2){d2=d;}
    }
    return sqrt(max(d2,0.))-sqrt(max(d1,0.));
}
vec3 frozenSky(vec3 rd,vec2 q){
    vec3 c=mix(vec3(.004,.010,.028),vec3(.065,.17,.29),smoothstep(-.34,.12,rd.y));
    c=mix(c,vec3(.006,.014,.050),smoothstep(.20,.88,rd.y));
    float haze=exp(-abs(rd.y)*15.);
    c+=vec3(.045,.10,.17)*haze;
    vec3 moonDir=normalize(vec3(-.43,.23,1.));
    float moon=pow(sat(dot(rd,moonDir)),920.);
    float halo=pow(sat(dot(rd,moonDir)),58.);
    c+=vec3(1.0,.90,.78)*moon*1.25+vec3(.16,.30,.45)*halo*.075;
    float line=.68+.095*sin(q.x*2.05+uTime*.055)+.042*sin(q.x*6.8-uTime*.082);
    float band=exp(-pow((q.y-line)*7.2,2.));
    float band2=exp(-pow((q.y-(line+.15+.025*sin(q.x*4.7+uTime*.04)))*9.8,2.));
    float rays=pow(.5+.5*sin(q.x*13.+2.1*sin(q.x*2.3+uTime*.04)),5.);
    float hue=.5+.5*sin(q.x*1.55+uTime*.025);
    vec3 aurora=mix(vec3(.008,.48,.34),vec3(.16,.28,.78),hue);
    c+=aurora*(band*(.18+.82*rays)*.88+band2*.27)*smoothstep(.25,.46,q.y);
    c+=star(q*46.+vec2(uTime*.03,-uTime*.095))*.78;
    c+=star(q*102.+vec2(-uTime*.015,-uTime*.16))*.18;
    return c;
}
void mainImage(out vec4 color,in vec2 px){
    vec2 q=uvp(px),uv=px/uResolution;
    vec3 ro=vec3(0.,1.48,uTime*.24);
    vec3 rd=normalize(vec3(q.x*.88,q.y-.29,1.72));
    vec3 skyColor=frozenSky(rd,q),c=skyColor;
    float t=.04,prevT=0.,prevD=1000.;
    int steps=int(mix(30.,44.,uQuality));
    for(int j=0;j<44;j++){
        if(j>=steps)break;
        vec3 p=ro+rd*t;
        float h=heightField(p.xz),d=p.y-h;
        if(d<.014){
            if(prevD>0.&&d<0.){
                float lo=prevT,hi=t;
                for(int k=0;k<2;k++){
                    float midT=.5*(lo+hi);
                    vec3 mp=ro+rd*midT;
                    float md=mp.y-heightField(mp.xz);
                    if(md>0.)lo=midT;else hi=midT;
                }
                t=hi;p=ro+rd*t;h=heightField(p.xz);
            }
            float e=.045+t*.0006;
            float hx=heightField(p.xz+vec2(e,0.))-h;
            float hz=heightField(p.xz+vec2(0.,e))-h;
            vec3 n=normalize(vec3(-hx,e,-hz));
            float patchNoise=noise2(p.xz*.23+vec2(4.,9.));
            float iceMask=smoothstep(.38,.62,patchNoise);
            float cellWarp=noise2(p.xz*.16+vec2(6.,3.));
            vec2 iceUV=p.xz*.55+vec2(cellWarp*.42,noise2(p.xz*.14+vec2(2.,8.))*.36);
            float edge=iceCells(iceUV);
            float near=sat(1.-t/30.);
            float crackFade=1.-smoothstep(8.,18.,t);
            float fissure=(1.-smoothstep(.018,.078,edge))*iceMask*crackFade;
            float altitude=smoothstep(1.0,4.8,h);
            float grain=noise2(p.xz*2.1);
            float sparkle=pow(sat((noise2(p.xz*8.)-.78)/.22),5.)*iceMask*near;
            vec3 snow=mix(vec3(.30,.44,.59),vec3(.86,.94,1.),sat(n.y*.72+altitude*.42));
            vec3 ice=mix(vec3(.008,.045,.105),vec3(.075,.34,.54),sat(n.y));
            vec3 base=mix(snow,ice,iceMask*.96*near);
            base=mix(base,vec3(.004,.018,.044),fissure*.86*near);
            float edgeGlow=exp(-edge*52.)*iceMask*near*crackFade;
            base+=vec3(.028,.14,.24)*edgeGlow*.56;
            base+=(grain-.5)*.022;
            float striation=pow(1.-abs(sin(p.z*.62+grain*2.4)),18.)*altitude;
            base*=1.-striation*.20;
            float rough=mix(.70,.045,iceMask*near);
            float metal=iceMask*.62*near;
            vec3 l1=normalize(vec3(-.52,.77,.37));
            vec3 l2=normalize(vec3(.78,.20,-.54));
            vec3 lit=base*(.055+.64*sat(dot(n,l1)));
            lit+=brdf(base,metal,rough,n,-rd,l1,vec3(.80,1.02,1.42));
            lit+=brdf(base,metal,rough,n,-rd,l2,vec3(.16,.28,.52));
            float glint=pow(sat(dot(reflect(-l1,n),-rd)),128.);
            float fres=pow(1.-sat(dot(n,-rd)),5.);
            lit+=vec3(.46,.78,1.)*glint*(.07+iceMask*.82);
            lit+=vec3(.12,.31,.46)*fres*iceMask*.34;
            lit+=vec3(.58,.78,1.)*sparkle*.22;
            lit+=vec3(.30,.52,.70)*fissure*.17*near;
            float ridgeLight=pow(sat(dot(n,l1)),8.)*altitude;
            lit+=vec3(.20,.34,.48)*ridgeLight*.36;
            vec3 reflection=mix(vec3(.012,.035,.075),vec3(.20,.38,.56),sat(reflect(-rd,n).y*.5+.5));
            lit+=reflection*iceMask*near*.18;
            c=mix(lit,skyColor,1.-exp(-t*.036));
            break;
        }
        prevT=t;prevD=d;
        t+=clamp(d*.86,.06,1.22);
        if(t>60.)break;
    }
    float flakes=snowLayer(uv,36.,.030,.055,.060)*.54;
    flakes+=snowLayer(uv,70.,.090,.043,.065)*.34;
    flakes+=snowLayer(uv,112.,.16,.034,.040)*.19;
    c+=vec3(.76,.88,1.)*flakes;
    color=vec4(tone(c),1.);
}
