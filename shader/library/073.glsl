vec4 tesseractVertex(int id){
 return vec4(float((id&1)*2-1),float(((id>>1)&1)*2-1),float(((id>>2)&1)*2-1),float(((id>>3)&1)*2-1));
}
vec3 lanternProjection(vec4 p,mat2 rxy,mat2 rxz,mat2 rxw,mat2 ryz,mat2 ryw,mat2 rzw){
 p.xy=rxy*p.xy;
 p.xz=rxz*p.xz;
 p.xw=rxw*p.xw;
 p.yz=ryz*p.yz;
 p.yw=ryw*p.yw;
 p.zw=rzw*p.zw;
 float perspective4=1./max(1.12,3.05-p.w);
 vec3 q=p.xyz*perspective4;
 float perspective3=1./max(1.72,3.12-q.z*.2);
 return vec3(q.xy*(3.18*perspective3),.64*q.z+.36*p.w);
}
vec3 strutColor(int axis){
 if(axis==3)return vec3(1.0,.43,.13);
 if(axis==2)return vec3(.08,.76,.91);
 if(axis==1)return vec3(.22,.86,.70);
 return vec3(.42,.68,1.0);
}
float diamondDistance(vec2 p,float radius){
 return abs(abs(p.x)+abs(p.y)-radius)*.70710678;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);
 float t=uTime*.30;
 float aa=1.25/min(uResolution.x,uResolution.y);
 float breath=.5+.5*sin(uTime*.48);
 float scale=1.0+.014*(breath-.5);
 mat2 coronaRotation=rot(t*.12);
 mat2 heartRotation=rot(t*.52);
 mat2 innerHeartRotation=rot(-t*.31);
 mat2 rxy=rot(t*.12+.22);
 mat2 rxz=rot(t*.08+.71);
 mat2 rxw=rot(t*.21+.08);
 mat2 ryz=rot(t*.15-.34);
 mat2 ryw=rot(t*.18+.92);
 mat2 rzw=rot(t*.11+.46);
 vec2 coronaUV=coronaRotation*p;
 float outerRadius=.875+.008*sin(uTime*.22+.4);
 float innerRadius=.775+.012*sin(uTime*.29);
 float outerD=abs(length(coronaUV*vec2(.98,1.08))-outerRadius);
 float innerD=abs(length(coronaUV*vec2(1.0,1.13))-innerRadius);
 vec3 c=vec3(.0028,.0065,.016)+vec3(.010,.028,.043)*exp(-dot(p*vec2(.78,1.),p*vec2(.78,1.))*1.65);
 float innerGlow=1./(1.+innerD*48.); innerGlow*=innerGlow;
 c+=vec3(.12,.42,.56)*innerGlow*.034;
 float innerAura=1./(1.+innerD*10.); innerAura*=innerAura;
 c+=vec3(.018,.12,.18)*innerAura;
 float outerGlow=1./(1.+outerD*64.); outerGlow*=outerGlow;
 c+=vec3(.72,.32,.12)*outerGlow*.012;
 float outerAura=1./(1.+outerD*11.); outerAura*=outerAura;
 c+=vec3(.012,.05,.075)*outerAura;
 vec3 v[16];
 for(int i=0;i<16;i++)v[i]=lanternProjection(tesseractVertex(i)*scale,rxy,rxz,rxw,ryz,ryw,rzw);
 for(int i=0;i<16;i++){
  vec3 a=v[i];
  for(int axis=0;axis<4;axis++){
   int bit=1<<axis;
   if((i&bit)!=0)continue;
   vec3 b=v[i|bit];
   float d=seg(p,a.xy,b.xy);
   float depth=(a.z+b.z)*.5;
   float front=.34+.66*smoothstep(-.78,.62,depth);
   float width=.00345+aa*.18;
   float line=1.-smoothstep(width,width+aa,d);
   float bloomBase=1./(1.+d*42.);
   float bloom=bloomBase*bloomBase;
   float energy=front*(.96+.04*breath);
   vec3 ink=strutColor(axis);
   c+=ink*energy*(line*.82+bloom*.19);
  }
  float nodeD=length(p-a.xy);
  float nodeDepth=.62+.38*smoothstep(-.7,.72,a.z);
  float nodeBase=1./(1.+nodeD*138.);
  c+=vec3(.86,.96,1.0)*nodeDepth*nodeBase*nodeBase*.14;
  c+=vec3(.12,.54,.70)*nodeDepth/(1.+nodeD*32.)*.075;
 }
 vec2 heart=heartRotation*p;
 float heartR=length(heart);
 float outerDiamond=diamondDistance(heart,.205);
 float innerDiamond=diamondDistance(innerHeartRotation*heart,.108);
 float outerWireBase=1./(1.+outerDiamond*140.);
 float innerWireBase=1./(1.+innerDiamond*175.);
 float outerWire=outerWireBase*outerWireBase;
 float innerWire=innerWireBase*innerWireBase;
 float heartDiskBase=1./(1.+heartR*22.);
 float heartDisk=heartDiskBase*heartDiskBase;
 float heartAura=1./(1.+heartR*5.2);
 float flameX=1./(1.+abs(heart.x)*60.);
 float flameY=1./(1.+abs(heart.y)*22.);
 float axialFlame=flameX*flameX*flameY*flameY;
 float hotCoreBase=1./(1.+heartR*110.);
 float hotCore=hotCoreBase*hotCoreBase;
 c+=vec3(1.0,.32,.085)*heartDisk*(.82+.28*breath);
 c+=vec3(1.0,.64,.25)*outerWire*(.72+.20*breath);
 c+=vec3(.20,.84,.96)*innerWire*.46;
 c+=vec3(1.0,.82,.49)*axialFlame*.12;
 c+=vec3(.10,.48,.63)*heartAura*.10;
 c+=vec3(1.0,.94,.78)*hotCore*.78;
 float vignette=1.-.26*smoothstep(1.05,2.12,length(p*vec2(.76,1.)));
 c*=vignette;
 color=vec4(tone(c),1.);
}