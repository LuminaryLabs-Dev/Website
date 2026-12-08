// Jacquard Loom — dimensional silk brocade with woven gold medallions.
vec3 jlYarn(vec2 q, vec2 cell, float axis, vec3 dye, vec2 clothSlope, float aa, float footprint, float phase){
 vec2 f=fract(q)-.5;
 float x=mix(f.x,f.y,axis), a=mix(q.y,q.x,axis);
 float weavePhase=PI*(a-.5+mix(cell.x,cell.y,axis)+axis);
 float crimp=.205*cos(weavePhase), dz=-.205*PI*sin(weavePhase);
 float r=clamp(x/.465,-.995,.995), h=sqrt(max(.008,1.-r*r));
 float crossSlope=-.39*r/(.465*h);
 vec2 grad=mix(vec2(crossSlope,dz),vec2(dz,crossSlope),axis)+clothSlope;
 vec3 n=normalize(vec3(-grad,1.));
 vec3 light=normalize(vec3(-.56,.72,.92)), view=vec3(0.,0.,1.);
 vec3 halfway=normalize(light+view);
 float ndl=max(0.,dot(n,light)), ndv=max(.04,dot(n,view));
 float diffuse=.48+.72*ndl;
 vec3 tangent=normalize(mix(vec3(0.,1.,dz),vec3(1.,0.,dz),axis));
 float nh=max(0.,dot(n,halfway));
 float th=abs(dot(tangent,halfway));
 float anisotropy=pow(max(0.,1.-th),6.);
 float spec=pow(nh,18.)*(.34+.66*anisotropy)*.42;
 float rim=pow(1.-ndv,5.)*.10;
 float fiberBand=clamp(1.-5.6*footprint,0.,1.);
 float fiberPhase=6.2831853*(x*5.0+a*.78+.055*sin(a*6.2831853+phase));
 float fiber=1.+.12*cos(fiberPhase)*fiberBand;
 fiber*=.965+.035*cos(6.2831853*(a*.19+mix(cell.x,cell.y,axis)*.13));
 if(uQuality>.5){
  float fineA=6.2831853*(x*12.0+a*1.7+.075*sin(a*6.2831853*1.55-phase));
  float fineB=6.2831853*(x*7.4-a*2.2+.045*cos(a*6.2831853+2.0*phase));
  fiber+=.042*cos(fineA)*clamp(1.-12.6*footprint,0.,1.);
  fiber+=.022*cos(fineB)*clamp(1.-7.8*footprint,0.,1.);
 }
 float edge=1.-smoothstep(.442-aa,.468+aa,abs(x));
 vec3 c=dye*diffuse*fiber+(spec+rim)*vec3(1.,.84,.60);
 c*=.90+.10*smoothstep(-.205,.205,crimp);
 return mix(vec3(.008,.014,.017),c,edge);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);
 float phase=6.2831853*uTime/32.;
 float a=2.05*p.x+.62*sin(2.25*p.y)-phase;
 float b=2.85*p.y-1.08*p.x+phase;
 float cPhase=5.7*p.x+1.55*p.y-2.0*phase;
 float fold=.31*sin(a)+.155*sin(b)+.034*sin(cPhase);
 vec2 clothSlope=.31*cos(a)*vec2(2.05,1.395*cos(2.25*p.y))
              +.155*cos(b)*vec2(-1.08,2.85)
              +.034*cos(cPhase)*vec2(5.7,1.55);
 vec2 q=rot(.18)*p*21.;
 q+=.58*vec2(sin(2.15*p.y+phase),cos(2.0*p.x-phase));
 q+=.18*vec2(sin(4.8*p.y-2.0*phase),cos(4.35*p.x+2.0*phase));
 vec2 cell=floor(q), f=fract(q)-.5;
 vec2 motif=abs(fract(cell/20.+.5)-.5);
 float d=motif.x+motif.y;
 float medallion=1.-smoothstep(.275,.335,d);
 float outerRing=smoothstep(.345,.365,d)*(1.-smoothstep(.395,.425,d));
 float innerRing=smoothstep(.075,.09,d)*(1.-smoothstep(.13,.15,d));
 float fineRing=1.-smoothstep(.012,.025,abs(d-.405));
 float rosette=1.-smoothstep(.055,.095,abs(motif.x-motif.y)+.32*abs(motif.x+motif.y-.22));
 float inter=1.-smoothstep(.045,.09,abs(motif.x-.5)+abs(motif.y-.5));
 float gold=clamp(medallion*.88+outerRing*.78+innerRing*.84+fineRing*.52+rosette*.42+inter*.72,0.,1.);
 vec3 warp=mix(vec3(.045,.22,.235),vec3(.86,.51,.19),gold);
 vec3 weft=mix(vec3(.060,.185,.205),vec3(1.,.77,.39),gold);
 warp=mix(warp,vec3(.43,.23,.075),outerRing*.42);
 weft=mix(weft,vec3(.76,.45,.15),outerRing*.35);
 warp=mix(warp,vec3(.035,.28,.25),innerRing*.58);
 weft=mix(weft,vec3(.07,.39,.32),innerRing*.56);
 warp=mix(warp,vec3(.72,.42,.13),fineRing*.46);
 weft=mix(weft,vec3(.94,.62,.25),fineRing*.44);
 float footprint=max(fwidth(q.x),fwidth(q.y));
 float aa=clamp(footprint*.50,.008,.16);
 float z0=.39*sqrt(max(0.,1.-(f.x/.465)*(f.x/.465)))+.205*cos(PI*(q.y-.5+cell.x));
 float z1=.39*sqrt(max(0.,1.-(f.y/.465)*(f.y/.465)))+.205*cos(PI*(q.x-.5+cell.y+1.));
 float overWeft=smoothstep(-aa,aa,z1-z0);
 float m0=1.-smoothstep(.442-aa,.468+aa,abs(f.x));
 float m1=1.-smoothstep(.442-aa,.468+aa,abs(f.y));
 vec3 warpYarn=jlYarn(q,cell,0.,warp,clothSlope,aa,footprint,phase);
 vec3 weftYarn=jlYarn(q,cell,1.,weft,clothSlope,aa,footprint,phase);
 vec3 c=mix(mix(weftYarn,warpYarn,m0),mix(warpYarn,weftYarn,m1),overWeft);
 float crossing=m0*m1;
 c*=1.-.13*crossing*exp(-abs(z1-z0)*5.2);
 vec3 surfaceNormal=normalize(vec3(-clothSlope,1.));
 vec3 keyLight=normalize(vec3(-.56,.72,.92));
 float drapeLight=clamp(.64+.66*dot(surfaceNormal,keyLight),.54,1.30);
 float foldOcclusion=.90+.10*cos(fold*4.2);
 c*=drapeLight*foldOcclusion;
 float travellingSheen=pow(max(0.,cos(2.1*p.x+1.1*p.y-phase)),12.);
 c+=travellingSheen*.055*vec3(.36,.48,.43);
 vec2 screenUv=pixel/uResolution;
 float edgeDistance=min(screenUv.x,1.-screenUv.x);
 float selvedge=1.-smoothstep(.012,.024,edgeDistance);
 float goldCord=exp(-pow((edgeDistance-.030)/.0028,2.));
 float tealCord=exp(-pow((edgeDistance-.039)/.0035,2.));
 float stitch=1.-smoothstep(.12,.42,abs(fract(p.y*32.+.12*sin(phase))-.5));
 c=mix(c,c*vec3(.66,.74,.70),selvedge*.34);
 c+=goldCord*vec3(.17,.095,.032)+tealCord*vec3(.025,.10,.09);
 c+=selvedge*stitch*.055*vec3(.70,.44,.18);
 float vignette=1.-.045*smoothstep(.85,2.45,length(p*vec2(.66,1.)));
 c*=vignette;
 color=vec4(clamp(c,0.,1.),1.);
}