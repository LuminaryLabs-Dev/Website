// Kinetic Ribbon Sculpture — a continuously framed, depth-ranked Lissajous band.
const float KR_TAU=6.28318530718;
vec3 krCurve(float a,float t){
    float phase=t*.34;
    float x=.73*sin(3.*a+phase)+.035*sin(4.*a+t*.13);
    float y=.64*sin(2.*a)+.055*sin(5.*a-t*.19);
    float z=.53*cos(3.*a+phase);
    vec2 xz=rot(t*.23)*vec2(x,z);
    return vec3(xz.x,y,xz.y);
}
vec3 krDerivative(float a,float t){
    float phase=t*.34;
    float dx=2.19*cos(3.*a+phase)+.14*cos(4.*a+t*.13);
    float dy=1.28*cos(2.*a)+.275*cos(5.*a-t*.19);
    float dz=-1.59*sin(3.*a+phase);
    vec2 xz=rot(t*.23)*vec2(dx,dz);
    return vec3(xz.x,dy,xz.y);
}
vec2 krProject(vec3 p){return p.xy*(2.4/max(1.65,2.4-p.z))*1.08;}
vec2 krProjectDerivative(vec3 p,vec3 d){
    float den=max(1.65,2.4-p.z);
    float k=2.4/den;
    float k1=2.4*d.z/(den*den);
    return (d.xy*k+p.xy*k1)*1.08;
}
float krRefine(float a,vec2 pixel,float t){
    int steps=uQuality>.5?3:2;
    for(int j=0;j<3;j++){
        if(j>=steps)break;
        vec3 c=krCurve(a,t),d=krDerivative(a,t);
        vec2 q=krProject(c),dq=krProjectDerivative(c,d);
        float eps=.001;
        vec2 dq2=krProjectDerivative(krCurve(mod(a+eps,KR_TAU),t),krDerivative(mod(a+eps,KR_TAU),t));
        vec2 dq0=krProjectDerivative(krCurve(mod(a-eps+KR_TAU,KR_TAU),t),krDerivative(mod(a-eps+KR_TAU,KR_TAU),t));
        vec2 ddq=(dq2-dq0)/(2.*eps);
        float f=dot(q-pixel,dq);
        float fp=dot(dq,dq)+dot(q-pixel,ddq);
        if(abs(fp)>.0005)a=mod(a-clamp(f/fp,-.30,.30),KR_TAU);
    }
    return a;
}
float krHitInfo(float a,vec2 p,float t,float aa,out float mask,out float distance){
    vec3 c=krCurve(a,t),d=krDerivative(a,t);
    vec2 q=krProject(c),dq=krProjectDerivative(c,d);
    distance=length(p-q);
    float halfWidth=(.054+.009*sin(2.*a+t*.27))*(2.4/max(1.65,2.4-c.z));
    mask=1.-smoothstep(halfWidth-aa,halfWidth+aa,distance);
    return c.z;
}
vec4 krShade(float a,vec2 p,float t,float aa,out float mask,out float distance){
    vec3 c=krCurve(a,t),d=krDerivative(a,t);
    vec2 q=krProject(c),dq=krProjectDerivative(c,d);
    vec2 tangent2=normalize(dq+vec2(.000001));
    vec2 side2=vec2(-tangent2.y,tangent2.x);
    distance=length(p-q);
    float halfWidth=(.054+.009*sin(2.*a+t*.27))*(2.4/max(1.65,2.4-c.z));
    mask=1.-smoothstep(halfWidth-aa,halfWidth+aa,distance);
    float sideCoord=clamp(dot(p-q,side2)/max(.0001,halfWidth),-1.,1.);
    vec3 tangent=normalize(d+vec3(.000001));
    vec3 side=normalize(vec3(side2,0.));
    side=normalize(side-tangent*dot(side,tangent)+vec3(.000001));
    vec3 face=normalize(cross(tangent,side)+vec3(.000001));
    if(face.z<0.)face=-face;
    float u=a/KR_TAU;
    float twist=u*KR_TAU+.24*sin(2.*KR_TAU*u-t*.52)+.14*sin(3.*KR_TAU*u+t*.20);
    vec3 binormal=normalize(side*cos(twist)+face*sin(twist));
    vec3 normal=normalize(-side*sin(twist)+face*cos(twist));
    float bevel=smoothstep(.62,.96,abs(sideCoord));
    vec3 n=normalize(mix(normal,binormal*sign(sideCoord),bevel));
    if(n.z<0.)n=-n;
    vec3 v=normalize(vec3(-p*.13,2.25));
    float thermal=.5+.5*sin(a*2.0+t*.15);
    vec3 blue=vec3(.006,.105,.36);
    vec3 amber=vec3(.70,.115,.018);
    vec3 base=mix(blue,amber,smoothstep(.18,.82,thermal));
    vec3 cyan=vec3(.004,.43,.58);
    base=mix(base,cyan,.19*(.5+.5*sin(2.*a-t*.22)));
    float film=.5+.5*sin(7.*sideCoord+2.0*a-t*.35);
    vec3 interference=pal(.55+.11*film+.025*sin(a*2.0+t*.12));
    base=mix(base,interference,.12);
    float brush=.985+.015*cos(a*84.+sideCoord*17.+t*.55);
    base*=brush;
    vec3 l0=normalize(vec3(-.52,.78,1.));
    vec3 l1=normalize(vec3(.82,-.22,.62));
    float ndl=.22+.78*max(dot(n,l0),0.);
    float spec0=pow(max(dot(n,normalize(l0+v)),0.),58.);
    float spec1=pow(max(dot(n,normalize(l1+v)),0.),34.);
    vec3 pbr=studio(base,.72,.19,n,v);
    vec3 lit=base*(.42+.92*ndl)+pbr*.18+vec3(1.,.86,.68)*spec0*.50+vec3(.12,.68,1.)*spec1*.24;
    float edge=smoothstep(.76,1.,abs(sideCoord));
    lit+=edge*vec3(.035,.68,1.)*.42;
    float glint=pow(max(0.,sin(a*3.0-t*.58+sideCoord*2.)),22.);
    lit+=glint*vec3(.80,.94,1.)*.50;
    lit+=pow(1.-sat(abs(dot(n,v))),3.)*vec3(.06,.24,.48)*.42;
    float depth=c.z+binormal.z*sideCoord*halfWidth;
    return vec4(tone(lit*1.12),depth);
}
void mainImage(out vec4 color,in vec2 pixel){
    float aspect=uResolution.x/max(1.,uResolution.y);
    float fit=mix(.94,1.08,smoothstep(.65,1.1,aspect));
    vec2 p=uvp(pixel)*fit;
    float t=uTime;
    float r=dot(p,p);
    vec3 bg=vec3(.005,.008,.019);
    bg+=vec3(.015,.026,.047)*exp(-r*.62);
    bg+=vec3(.018,.052,.074)*exp(-dot(p-vec2(-.12,.08),p-vec2(-.12,.08))*3.2);
    float aa=1.35*fit/max(1.,min(uResolution.x,uResolution.y));
    if(abs(p.x)>1.05||abs(p.y)>1.05){color=vec4(bg,1.);return;}
    int sampleCount=uQuality>.5?48:32;
    float distances[64];
    for(int i=0;i<64;i++){
        if(i>=sampleCount)break;
        float a=KR_TAU*(float(i)+.5)/float(sampleCount);
        vec2 q=krProject(krCurve(a,t));
        distances[i]=dot(p-q,p-q);
    }
    float bestD0=1.e6,bestD1=1.e6,bestD2=1.e6,bestD3=1.e6;
    float bestA0=0.,bestA1=0.,bestA2=0.,bestA3=0.;
    for(int i=0;i<64;i++){
        if(i>=sampleCount)break;
        int prev=(i+sampleCount-1)%sampleCount;
        int next=(i+1)%sampleCount;
        float d=distances[i];
        if(d<=distances[prev]&&d<=distances[next]){
            float a=KR_TAU*(float(i)+.5)/float(sampleCount);
            float sep0=abs(a-bestA0);sep0=min(sep0,KR_TAU-sep0);
            float sep1=abs(a-bestA1);sep1=min(sep1,KR_TAU-sep1);
            float sep2=abs(a-bestA2);sep2=min(sep2,KR_TAU-sep2);
            float sep3=abs(a-bestA3);sep3=min(sep3,KR_TAU-sep3);
            if(bestD0<999.&&sep0<.45){if(d<bestD0){bestD0=d;bestA0=a;}}
            else if(bestD1<999.&&sep1<.45){if(d<bestD1){bestD1=d;bestA1=a;}}
            else if(bestD2<999.&&sep2<.45){if(d<bestD2){bestD2=d;bestA2=a;}}
            else if(bestD3<999.&&sep3<.45){if(d<bestD3){bestD3=d;bestA3=a;}}
            else if(d<bestD0){bestD3=bestD2;bestA3=bestA2;bestD2=bestD1;bestA2=bestA1;bestD1=bestD0;bestA1=bestA0;bestD0=d;bestA0=a;}
            else if(d<bestD1){bestD3=bestD2;bestA3=bestA2;bestD2=bestD1;bestA2=bestA1;bestD1=d;bestA1=a;}
            else if(d<bestD2){bestD3=bestD2;bestA3=bestA2;bestD2=d;bestA2=a;}
            else if(d<bestD3){bestD3=d;bestA3=a;}
        }
    }
    bestA0=krRefine(bestA0,p,t);
    bestA1=krRefine(bestA1,p,t);
    bestA2=krRefine(bestA2,p,t);
    bestA3=krRefine(bestA3,p,t);
    float mask0,mask1,mask2,mask3,dist0,dist1,dist2,dist3;
    float depth0=krHitInfo(bestA0,p,t,aa,mask0,dist0);
    float depth1=krHitInfo(bestA1,p,t,aa,mask1,dist1);
    float depth2=krHitInfo(bestA2,p,t,aa,mask2,dist2);
    float depth3=krHitInfo(bestA3,p,t,aa,mask3,dist3);
    float bestDepth=-10.,bestA=bestA0,bestMask=0.;
    if(mask0>.001&&depth0>bestDepth){bestDepth=depth0;bestA=bestA0;bestMask=mask0;}
    if(bestD1<999.&&mask1>.001&&depth1>bestDepth){bestDepth=depth1;bestA=bestA1;bestMask=mask1;}
    if(bestD2<999.&&mask2>.001&&depth2>bestDepth){bestDepth=depth2;bestA=bestA2;bestMask=mask2;}
    if(bestD3<999.&&mask3>.001&&depth3>bestDepth){bestDepth=depth3;bestA=bestA3;bestMask=mask3;}
    float halo=max(exp(-max(0.,dist0-.054)*22.),max(max(exp(-max(0.,dist1-.054)*22.),exp(-max(0.,dist2-.054)*22.)),exp(-max(0.,dist3-.054)*22.)))*.018;
    vec3 c=bg+halo*vec3(.10,.30,.48);
    if(bestMask>.001){float finalMask,finalDistance;vec4 hit=krShade(bestA,p,t,aa,finalMask,finalDistance);c=mix(c,hit.rgb,finalMask);}
    color=vec4(clamp(c,0.,1.),1.);
}
