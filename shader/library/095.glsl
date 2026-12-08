float cross2(vec2 a,vec2 b){return a.x*b.y-a.y*b.x;}
float sdTri2(vec2 p,vec2 a,vec2 b,vec2 c){
 float d0=seg(p,a,b),d1=seg(p,b,c),d2=seg(p,c,a);
 float s0=cross2(b-a,p-a),s1=cross2(c-b,p-b),s2=cross2(a-c,p-c);
 float inside=(s0>=0.&&s1>=0.&&s2>=0.)||(s0<=0.&&s1<=0.&&s2<=0.)?1.:0.;
 return mix(min(d0,min(d1,d2)),-min(d0,min(d1,d2)),inside);
}
vec3 sunLight(vec3 base,vec3 n,vec3 v,vec3 sun,float rough){
 float ndl=max(0.,dot(n,sun));
 vec3 h=normalize(sun+v+vec3(.00001));
 float spec=pow(max(0.,dot(n,h)),mix(96.,14.,rough))*(1.-rough)*.34;
 vec3 ambient=base*vec3(.22,.25,.29);
 return ambient+base*(.72*ndl)+vec3(1.,.73,.43)*spec;
}
vec3 filmic(vec3 x){x=max(x,0.);return clamp((x*(2.51*x+.03))/(x*(2.43*x+.59)+.14),0.,1.);} 
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);
 vec3 ro=vec3(0.,1.72,-1.55);
 vec3 rd=normalize(vec3(p.x*.92,p.y-.10,1.68));
 float phase=uTime*.055;
 vec3 sun=normalize(vec3(.78*cos(phase),.70+.10*sin(phase*.55),.78*sin(phase)));
 vec3 sky=mix(vec3(.018,.055,.12),vec3(.17,.39,.62),smoothstep(-.18,.70,rd.y));
 sky=mix(sky,vec3(.96,.48,.22),exp(-abs(rd.y)*11.)*.28);
 float solar=pow(max(0.,dot(rd,sun)),180.);
 sky+=vec3(1.,.68,.34)*solar*3.4;
 sky+=vec3(1.,.43,.18)*pow(max(0.,dot(rd,sun)),22.)*.32;
 vec3 c=sky;
 float t=1e5;
 vec3 v=-rd;

 if(rd.y<-.0005){
  float h=-ro.y/rd.y;
  if(h>0.&&h<t){
   vec3 hit=ro+rd*h;vec2 q=hit.xz;
   t=h;
   vec2 tile=abs(fract(q*1.25)-.5);
   float seam=1.-smoothstep(.008,.024,min(tile.x,tile.y));
   float grain=fb(q*.22)*.10+noise2(q*2.1)*.035;
   float shadow=1.;
   for(int i=0;i<6;i++){
    float z=3.7+float(i)*4.0;
    for(int j=0;j<2;j++){
     float x=j==0?-3.15:3.15;
     vec2 base=vec2(x,z),tip=base-sun.xz*(4.05/max(.22,sun.y));
     float d=seg(q,base,tip);
     float occ=1.-smoothstep(.13,.31,d);
     shadow=min(shadow,1.-occ*.68);
    }
   }
   vec2 dial=q-vec2(0.,6.6);
   vec2 shadowTip=-sun.xz*(.72/max(.22,sun.y));
   float gShadow=1.-smoothstep(-.012,.075,sdTri2(dial,vec2(-.12,0.),vec2(.12,0.),shadowTip));
   shadow*=1.-gShadow*.42;
   float ring0=1.-smoothstep(.008,.024,abs(length(dial)-1.70));
   float ring1=1.-smoothstep(.008,.022,abs(length(dial)-2.00));
   float radial=1.-smoothstep(.008,.022,abs(length(dial)-2.38));
   float diffuse=.38+.62*max(0.,sun.y);
   float tileTone=mod(floor(q.x*1.25)+floor(q.y*1.25),2.);
   vec3 stone=vec3(.62,.31,.16)*(1.+grain)*mix(.94,1.06,tileTone);
   stone=mix(stone,stone*.48,seam*.52);
   stone=mix(stone,vec3(.83,.66,.43),max(ring0,ring1)*.55);
   stone=mix(stone,vec3(.34,.23,.16),radial*.42);
   stone*=diffuse*shadow;
   stone*=1.-.08*noise2(q*4.8+vec2(3.1,7.2));
   c=stone;
  }
 }

 // The paired limestone columns and their projected shadows.
 for(int i=0;i<6;i++){
  float z=3.7+float(i)*4.0;
  for(int j=0;j<2;j++){
   float x=j==0?-3.15:3.15;
   vec2 o=ro.xz-vec2(x,z),d=rd.xz;
   float A=dot(d,d),B=dot(o,d),C=dot(o,o)-.265*.265;
   float disc=B*B-A*C;
   if(disc>0.&&A>.0001){
    float h=(-B-sqrt(disc))/A;
    float y=ro.y+rd.y*h;
    if(h>0.&&h<t&&y>.28&&y<3.86){
     t=h;vec3 hit=ro+rd*h;
     vec3 n=normalize(vec3(o.x+d.x*h,0.,o.y+d.y*h));
     float a=atan(n.z,n.x);
     float flute=.96+.04*cos(a*20.);
     float band=max(1.-smoothstep(.018,.06,abs(y-.38)),1.-smoothstep(.025,.07,abs(y-3.62)));
     vec3 base=vec3(.77,.55,.34)*flute*(1.-band*.12);
     float rough=.72+.08*noise2(vec2(a*3.,y*4.));
     c=sunLight(base,n,v,sun,rough);
     c*=.91+.09*noise2(vec2(a*2.5,y*1.8));
    }
   }
   // Broad plinth and capital rings.
   for(int k=0;k<2;k++){
    float cy=k==0?.22:3.94,ry=k==0?.22:.20,rad=k==0?.39:.38;
    float cc=dot(o,o)-rad*rad,dd=B*B-A*cc;
    if(dd>0.&&A>.0001){
     float h=(-B-sqrt(dd))/A,y=ro.y+rd.y*h;
     if(h>0.&&h<t&&abs(y-cy)<ry){
      t=h;vec3 n=normalize(vec3(o.x+d.x*h,0.,o.y+d.y*h));
      float edge=1.-smoothstep(.015,.055,abs(y-cy));
      c=sunLight(vec3(.78,.68,.52)*(1.-edge*.08),n,v,sun,.58);
     }
    }
   }
  }
 }

 // The central sundial pedestal.
 vec2 so=ro.xz-vec2(0.,6.6),sv=rd.xz;
 float sA=dot(sv,sv),sB=dot(so,sv),sC=dot(so,so)-1.52*1.52;
 float sD=sB*sB-sA*sC;
 if(sD>0.&&sA>.0001){
  float h=(-sB-sqrt(sD))/sA,y=ro.y+rd.y*h;
  if(h>0.&&h<t&&y>.08&&y<.86){
   t=h;vec3 n=normalize(vec3(so.x+sv.x*h,0.,so.y+sv.y*h));
   float band=max(1.-smoothstep(.018,.06,abs(y-.18)),1.-smoothstep(.018,.06,abs(y-.67)));
   vec3 base=vec3(.48,.31,.17)*(1.-band*.25);
   c=sunLight(base,n,v,sun,.34);
  }
 }

 // Circular dial face, engraved rings and hour divisions.
 if(rd.y<-.0005){
  float h=(.88-ro.y)/rd.y;
  if(h>0.&&h<t){
   vec3 hit=ro+rd*h;vec2 q=hit.xz-vec2(0.,6.6);float r=length(q);
   if(r<1.49){
    t=h;
    float edge=1.-smoothstep(.012,.045,abs(r-1.43));
    float ring=1.-smoothstep(.009,.025,abs(r-1.19));
    float inner=1.-smoothstep(.008,.022,abs(r-.18));
    float marks=0.;
    for(int i=0;i<24;i++){
     float a=float(i)*PI/12.;float len=(i%2==0)?.26:.12;
     vec2 a0=vec2(cos(a),sin(a))*(1.03-len),a1=vec2(cos(a),sin(a))*1.03;
     marks=max(marks,1.-smoothstep(.008,.022,seg(q,a0,a1)));
    }
    for(int i=0;i<12;i++){
     float a=float(i)*PI/6.;vec2 mark=vec2(cos(a),sin(a))*1.25;
     marks=max(marks,1.-smoothstep(.018,.038,length(q-mark))*.88);
    }
    vec2 tip=-sun.xz*(.95/max(.22,sun.y));
    float shadowWedge=1.-smoothstep(-.012,.065,sdTri2(q,vec2(-.16,0.),vec2(.16,0.),tip));
    float shadowLine=1.-smoothstep(.035,.11,seg(q,vec2(0.),tip));
    float shade=max(shadowWedge*.68,shadowLine*.98);
    float grain=noise2(q*5.)*.08+noise2(q*23.)*.025+uQuality*.018*noise2(q*39.);
    vec3 dial=vec3(.37,.22,.11)*(1.+grain);
    dial=mix(dial,vec3(.91,.66,.34),max(ring,inner)*.76);
    dial=mix(dial,vec3(.075,.045,.025),marks*.94);
    dial=mix(dial,vec3(.14,.075,.035),edge*.78);
    dial*=1.-shade*.82;
    c=sunLight(dial,vec3(0,1,0),v,sun,.42);
   }
  }
 }

 // The triangular bronze gnomon is a vertical fin on the dial axis.
 if(rd.z>.0001){
  float h=(6.6-ro.z)/rd.z;
  if(h>0.&&h<t){
   vec3 hit=ro+rd*h;float width=.18,base=.89,top=1.84;
   float cap=base+(1.-abs(hit.x)/width)*(top-base);
   if(abs(hit.x)<width&&hit.y>base&&hit.y<cap){
    t=h;vec3 n=vec3(0.,0.,-1.);
    float edge=1.-smoothstep(.002,.018,min(width-abs(hit.x),min(hit.y-base,cap-hit.y)));
    vec3 bronze=vec3(.39,.20,.065)*(1.-edge*.26);
    float spec=pow(max(0.,dot(reflect(-sun,n),v)),64.)*.85;
    c=bronze*(.35+.65*max(0.,dot(n,sun)))+vec3(1.,.73,.39)*spec;
   }
  }
 }

 // Lintel beams repeat the colonnade rhythm overhead.
 if(rd.y>.0005){
  float h=(4.12-ro.y)/rd.y;
  if(h>0.&&h<t){
   vec3 hit=ro+rd*h;float zCell=abs(fract((hit.z-3.7)/4.0+.5)-.5)*4.0;
   if(abs(hit.x)<3.42&&zCell<.18&&hit.z>3.4&&hit.z<25.){
    t=h;float grain=noise2(hit.xz*3.)*.08;
    c=vec3(.57,.43,.29)*(1.+grain)*(.58+.42*max(0.,sun.y));
   }
  }
 }

 // A distant enclosure closes the court without hiding its vanishing point.
 if(rd.z>.0001){
  float h=(25.5-ro.z)/rd.z;
  if(h>0.&&h<t){
   vec3 hit=ro+rd*h;
   if(abs(hit.x)<4.35&&hit.y>0.&&hit.y<4.8){
    t=h;float door=step(abs(hit.x),.92)*step(hit.y,2.65);
    float arch=1.-smoothstep(.02,.08,abs(length(vec2(hit.x,hit.y-2.65))-.92));
    vec3 wall=vec3(.64,.53,.40)*(1.+noise2(hit.xy*3.)*.06);
    wall=mix(wall,vec3(.10,.13,.13),door*.92);
    wall=mix(wall,vec3(.82,.67,.46),arch*.45);
    c=wall*(.46+.54*max(0.,sun.y));
   }
  }
 }

 float fog=t<1e4?1.-exp(-min(t,80.)*.016):0.;
 c=mix(c,vec3(.55,.59,.58),fog*.28);
 float vignette=1.-.16*smoothstep(.55,1.65,length(p*vec2(.78,.92)));
 c=pow(filmic(c*1.42),vec3(1./2.2))*vignette;
 color=vec4(clamp(c,0.,1.),1.);
}
