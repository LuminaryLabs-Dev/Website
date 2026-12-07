// Roche Lobes — five-point rotating-frame Roche atlas.
// Units: G = separation = total mass = orbital angular speed = 1; mu = M2/(M1+M2) = 0.34.
// The slow display rotation is a presentation phase, not a dimensional orbital clock.
// L1/L2/L3 are numerical roots of d(Phi)/dx; L4/L5 are the triangular equilibria.
const float RL_MU=.34;
const float RL_L1=.22775234;
const float RL_L2=1.24738251;
const float RL_L3=-1.13896975;
const float RL_L4X=.16;
const float RL_L4Y=.86602540;
const float RL_PHI_L1=-1.97500036;
float rlStroke(vec2 p,vec2 a,vec2 b,float w){return 1.-smoothstep(w,w*1.8,seg(p,a,b));}
float rlDigit(vec2 q,int n){
    float w=.095,v=0.;
    if(n==1){v=max(rlStroke(q,vec2(.28,.48),vec2(.28,-.48),w),rlStroke(q,vec2(-.12,.48),vec2(.28,.48),w));}
    if(n==2){v=max(rlStroke(q,vec2(-.3,.48),vec2(.3,.48),w),v);v=max(rlStroke(q,vec2(.3,.48),vec2(.3,0.),w),v);v=max(rlStroke(q,vec2(.3,0.),vec2(-.3,0.),w),v);v=max(rlStroke(q,vec2(-.3,0.),vec2(-.3,-.48),w),v);v=max(rlStroke(q,vec2(-.3,-.48),vec2(.3,-.48),w),v);}
    if(n==3){v=max(rlStroke(q,vec2(-.3,.48),vec2(.3,.48),w),v);v=max(rlStroke(q,vec2(.3,.48),vec2(.3,-.48),w),v);v=max(rlStroke(q,vec2(-.3,0.),vec2(.3,0.),w),v);v=max(rlStroke(q,vec2(-.3,-.48),vec2(.3,-.48),w),v);}
    if(n==4){v=max(rlStroke(q,vec2(-.3,.48),vec2(-.3,0.),w),v);v=max(rlStroke(q,vec2(-.3,0.),vec2(.3,0.),w),v);v=max(rlStroke(q,vec2(.3,.48),vec2(.3,-.48),w),v);}
    if(n==5){v=max(rlStroke(q,vec2(.3,.48),vec2(-.3,.48),w),v);v=max(rlStroke(q,vec2(-.3,.48),vec2(-.3,0.),w),v);v=max(rlStroke(q,vec2(-.3,0.),vec2(.3,0.),w),v);v=max(rlStroke(q,vec2(.3,0.),vec2(.3,-.48),w),v);v=max(rlStroke(q,vec2(.3,-.48),vec2(-.3,-.48),w),v);}
    return v;
}
float rlLabel(vec2 p,vec2 anchor,int n,float scale,float angle){
    vec2 q=rot(-angle)*(p-anchor)/scale;
    float l=max(rlStroke(q,vec2(-.72,.48),vec2(-.72,-.48),.095),rlStroke(q,vec2(-.72,-.48),vec2(-.22,-.48),.095));
    return max(l,rlDigit(q-vec2(.42,0.),n));
}
float rlMarker(vec2 p,vec2 c,float radius,float px){
    vec2 d=p-c;float r=length(d);
    float ring=1.-smoothstep(px*.65,px*1.55,abs(r-radius));
    float crossH=(1.-smoothstep(px*.45,px*1.15,abs(d.y)))*step(abs(d.x),radius*1.9);
    float crossV=(1.-smoothstep(px*.45,px*1.15,abs(d.x)))*step(abs(d.y),radius*1.9);
    float core=1.-smoothstep(px*.7,px*1.5,r);
    return max(ring,max(core,max(crossH,crossV)));
}
float rlArrow(vec2 p,vec2 center,float angle,float len,float px){
    vec2 q=rot(-angle)*(p-center);
    float w=px*.85;
    float shaft=rlStroke(q,vec2(-len*.48,0.),vec2(len*.34,0.),w);
    float headA=rlStroke(q,vec2(len*.34,0.),vec2(len*.08,len*.24),w*1.15);
    float headB=rlStroke(q,vec2(len*.34,0.),vec2(len*.08,-len*.24),w*1.15);
    return max(shaft,max(headA,headB));
}
void mainImage(out vec4 color,in vec2 pixel){
    float aspect=uResolution.x/max(1.,uResolution.y);
    float portrait=1.-smoothstep(.72,1.15,aspect);
    float viewAngle=portrait*1.5707963;
    float orbitalPhase=uTime*.035;
    float systemAngle=orbitalPhase+viewAngle;
    float cA=abs(cos(systemAngle)),sA=abs(sin(systemAngle));
    float extentX=cA*1.2474+sA*.8661;
    float extentY=sA*1.2474+cA*.8661;
    float zoom=1.08*max(extentX/max(aspect,.4),extentY);
    vec2 screen=uvp(pixel);
    vec2 p=rot(orbitalPhase)*rot(viewAngle)*screen*zoom;
    vec2 a=p+vec2(RL_MU,0.),b=p-vec2(1.-RL_MU,0.);
    float d1=max(dot(a,a),.000324),d2=max(dot(b,b),.000324);
    float r1=sqrt(d1),r2=sqrt(d2);
    float inv1=inversesqrt(d1),inv2=inversesqrt(d2);
    float phi=-(1.-RL_MU)*inv1-RL_MU*inv2-.5*dot(p,p);
    float px=2.*zoom/max(1.,min(uResolution.x,uResolution.y));
    float aa=max(fwidth(phi),.0012),delta=phi-RL_PHI_L1;
    float inside=1.-smoothstep(-.24,.025,delta);
    float maskA=1.-smoothstep(.78,.98,r1),maskB=1.-smoothstep(.58,.78,r2);
    float lobeMask=max(maskA,maskB);
    float fillA=inside*maskA,fillB=inside*maskB;
    float field=log2(1.+max(0.,RL_PHI_L1-phi)*3.2);
    float bands=abs(fract(field*2.65)-.5);
    float bandAA=max(fwidth(field)*2.65,.018);
    float contours=(1.-smoothstep(bandAA,bandAA*2.25,bands))*inside*lobeMask;
    float critical=(1.-smoothstep(aa*1.05,aa*2.8,abs(delta)))*lobeMask;

    vec3 c=mix(vec3(.0012,.0028,.009),vec3(.003,.009,.021),smoothstep(-1.2,1.5,screen.y));
    vec2 cell=floor(screen*31.);
    float twinkle=.78+.22*sin(uTime*.62+h2(cell)*6.28318);
    float stars=star(screen*31.)*.72+star(screen*73.+vec2(17.,9.))*.28;
    c+=stars*twinkle*vec3(.13,.21,.34);
    vec2 gridF=abs(fract(screen*14.)-.5);
    float grid=1.-smoothstep(.012,.035,min(gridF.x,gridF.y));
    c+=grid*vec3(.002,.005,.010);
    float centerCross=max((1.-smoothstep(px*.45,px*1.5,abs(p.x)))*step(abs(p.y),px*4.),(1.-smoothstep(px*.45,px*1.5,abs(p.y)))*step(abs(p.x),px*4.));
    c+=centerCross*vec3(.010,.022,.035);

    float orbitA=1.-smoothstep(px*.4,px*1.35,abs(length(p)-RL_MU));
    float orbitB=1.-smoothstep(px*.4,px*1.35,abs(length(p)-(1.-RL_MU)));
    c+=orbitA*vec3(.045,.024,.012)+orbitB*vec3(.009,.032,.048);
    c+=fillA*vec3(.052,.019,.007)+fillB*vec3(.0035,.032,.058);
    vec2 grad=(1.-RL_MU)*a*(inv1*inv1*inv1)+RL_MU*b*(inv2*inv2*inv2)-p;
    float tidal=clamp(log(1.+length(grad))*.22,0.,.34);
    vec3 contourTint=mix(vec3(1.0,.47,.19),vec3(.22,.78,1.0),smoothstep(-.35,.55,p.x));
    float shimmer=.82+.18*sin(uTime*1.15+p.x*2.1+p.y*1.4);
    c+=contours*contourTint*(.11+.08*tidal);
    c+=critical*contourTint*(1.05+.34*tidal)*shimmer;

    // Sparse arrows show the effective-force direction, -grad(Phi), at representative points.
    float arrows=0.;
    arrows=max(arrows,rlArrow(p,vec2(-.78,.34),-.7566,.095,px));
    arrows=max(arrows,rlArrow(p,vec2(-.78,-.34),.7566,.095,px));
    arrows=max(arrows,rlArrow(p,vec2(.88,.25),-2.2021,.082,px));
    arrows=max(arrows,rlArrow(p,vec2(.88,-.25),2.2021,.082,px));
    c+=arrows*vec3(.28,.43,.56)*.72;

    float coronaA=exp(-r1*7.2),coronaB=exp(-r2*8.8);
    c+=coronaA*vec3(.24,.078,.018)+coronaB*vec3(.012,.11,.23);
    vec2 sa=a/.078,sb=b/.061;
    float coreA=1.-smoothstep(.94,1.03,length(sa));
    float coreB=1.-smoothstep(.94,1.03,length(sb));
    float limbA=sqrt(max(0.,1.-dot(sa,sa))),limbB=sqrt(max(0.,1.-dot(sb,sb)));
    float specA=exp(-dot(sa-vec2(-.32,.38),sa-vec2(-.32,.38))*19.);
    float specB=exp(-dot(sb-vec2(-.3,.38),sb-vec2(-.3,.38))*19.);
    vec3 surfaceA=mix(vec3(.78,.25,.055),vec3(1.0,.88,.66),pow(limbA,.72))+specA*vec3(.42,.25,.11);
    vec3 surfaceB=mix(vec3(.045,.22,.55),vec3(.52,.82,1.0),pow(limbB,.72))+specB*vec3(.10,.22,.42);
    float pulse=.985+.015*sin(uTime*1.7);
    c=mix(c,surfaceA,coreA*pulse);
    c=mix(c,surfaceB,coreB*pulse);

    float l1=rlMarker(p,vec2(RL_L1,0.),px*4.6,px);
    float l2=rlMarker(p,vec2(RL_L2,0.),px*3.4,px);
    float l3=rlMarker(p,vec2(RL_L3,0.),px*3.4,px);
    float l4=rlMarker(p,vec2(RL_L4X,RL_L4Y),px*3.0,px);
    float l5=rlMarker(p,vec2(RL_L4X,-RL_L4Y),px*3.0,px);
    c+=l1*vec3(1.45,1.08,.48)+l2*vec3(.18,.76,1.25)+l3*vec3(1.05,.57,.22)+l4*vec3(.62,.48,1.15)+l5*vec3(.62,.48,1.15);
    float labels=0.;
    if(length(p-vec2(RL_L1+.05,.075))<px*20.)labels=max(labels,rlLabel(p,vec2(RL_L1+.05,.075),1,px*11.,systemAngle));
    if(length(p-vec2(RL_L2+.07,.05))<px*20.)labels=max(labels,rlLabel(p,vec2(RL_L2+.07,.05),2,px*11.,systemAngle));
    if(length(p-vec2(RL_L3-.13,.05))<px*20.)labels=max(labels,rlLabel(p,vec2(RL_L3-.13,.05),3,px*11.,systemAngle));
    if(length(p-vec2(RL_L4X+.055,RL_L4Y-.11))<px*20.)labels=max(labels,rlLabel(p,vec2(RL_L4X+.055,RL_L4Y-.11),4,px*11.,systemAngle));
    if(length(p-vec2(RL_L4X+.055,-RL_L4Y+.11))<px*20.)labels=max(labels,rlLabel(p,vec2(RL_L4X+.055,-RL_L4Y+.11),5,px*11.,systemAngle));
    c+=labels*vec3(.62,.79,.98);

    float neck=exp(-dot(p-vec2(RL_L1,0.),p-vec2(RL_L1,0.))*1800.);
    c+=neck*vec3(1.2,.78,.36);
    float vignette=1.-smoothstep(1.35,2.25,length(screen));
    c*=.78+.22*vignette;
    color=vec4(tone(c),1.);
}