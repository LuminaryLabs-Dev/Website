float xrCapsule(vec2 p,vec2 a,vec2 b,float r){vec2 v=b-a;float h=clamp(dot(p-a,v)/max(dot(v,v),.00001),0.,1.);return length(p-a-v*h)-r;}
float xrEllipse(vec2 p,vec2 r){float k0=length(p/r);float k1=length(p/(r*r));return k0*(k0-1.)/max(k1,.0001);}
float xrBone(vec2 p,vec2 a,vec2 b,float r){vec2 v=b-a;float t=clamp(dot(p-a,v)/max(dot(v,v),.00001),0.,1.);vec2 q=p-a-v*t;float flare=1.+.16*(1.-smoothstep(0.,.18,t))+.16*smoothstep(.82,1.,t);float d=length(q)/(r*flare);float cortex=smoothstep(.62,.77,d)*(1.-smoothstep(.77,1.04,d));float core=1.-smoothstep(.38,.90,d);float canal=1.-smoothstep(.06,.24,d);return cortex*1.08+core*.62-canal*.13;}
float xrCarpal(vec2 p,vec2 c,vec2 r){vec2 q=(p-c)/r;float d=length(q);float cortex=smoothstep(.60,.76,d)*(1.-smoothstep(.76,1.03,d));float core=1.-smoothstep(.28,.88,d);return cortex*.96+core*.58;}
void mainImage(out vec4 color,in vec2 pixel){
 float aspect=uResolution.x/uResolution.y;float wide=smoothstep(1.,1.78,aspect);float tall=smoothstep(.56,1.,aspect);
 vec2 p=uvp(pixel);p*=1.+.16*(1.-tall);p=rot(.008*sin(uTime*.30))*p;
 vec2 plateHalf=vec2(mix(.76,1.50,wide),mix(1.52,.92,tall));float plateD=max(abs(p.x)-plateHalf.x,abs(p.y)-plateHalf.y);float plate=1.-smoothstep(0.,.018,plateD);
 float skinD=9.;skinD=min(skinD,xrEllipse(p-vec2(0.,-.015),vec2(.294,.31)));skinD=min(skinD,xrEllipse(p-vec2(0.,-.34),vec2(.215,.245)));
 float bone=0.;bone+=xrBone(p,vec2(-.108,-.37),vec2(-.155,-.87),.071);bone+=xrBone(p,vec2(.092,-.37),vec2(.125,-.87),.061);
 skinD=min(skinD,xrCapsule(p,vec2(-.108,-.37),vec2(-.155,-.87),.104));skinD=min(skinD,xrCapsule(p,vec2(.092,-.37),vec2(.125,-.87),.094));
 for(int i=0;i<4;i++){
  float f=float(i);float s=f-1.5;float reach=.72-.055*abs(s)-.11*max(f-2.,0.);
  vec2 base=vec2(s*.085,-.22);vec2 mcp=vec2(s*.125,.105);vec2 pip=vec2(s*.165,.105+reach*.39);vec2 dip=vec2(s*.19,.105+reach*.71);vec2 tip=vec2(s*.205,.105+reach);
  bone+=xrBone(p,base,mcp-vec2(0.,.014),.038-.002*f);bone+=xrBone(p,mcp+vec2(0.,.018),pip-vec2(0.,.014),.031-.0015*f);bone+=xrBone(p,pip+vec2(0.,.016),dip-vec2(0.,.012),.025-.001*f);bone+=xrBone(p,dip+vec2(0.,.014),tip,.020-.0008*f);
  skinD=min(skinD,xrCapsule(p,base,tip,.056-.001*f));
 }
 bone+=xrBone(p,vec2(-.15,-.22),vec2(-.34,-.035),.045);bone+=xrBone(p,vec2(-.365,-.015),vec2(-.49,.145),.034);bone+=xrBone(p,vec2(-.515,.17),vec2(-.59,.315),.026);
 skinD=min(skinD,xrCapsule(p,vec2(-.15,-.22),vec2(-.59,.315),.067));
 for(int i=0;i<4;i++){float f=float(i);float x=(f-1.5)*.071;bone+=xrCarpal(p,vec2(x,-.285),vec2(.033,.046));bone+=xrCarpal(p,vec2(x*1.06,-.375),vec2(.034,.043));}
 float trabecula=noise2(p*34.+vec2(17.,4.));bone*=.92+.14*trabecula;
 float tissue=(1.-smoothstep(-.03,.07,skinD))*(.31+.045*trabecula);float tissueEdge=1./(1.+abs(skinD)*abs(skinD)*2500.);
 float boneValue=bone/(1.+bone);
 float scanY=(plateHalf.y-.12)*sin(uTime*.43);float scanD=abs(p.y-scanY);float scan=1./(1.+scanD*scanD*150.);float scanLine=1./(1.+scanD*scanD*9000.);float scanTrail=1./(1.+(p.y-scanY-.05)*(p.y-scanY-.05)*650.);
 float grain=h2(floor(pixel*.85))-.5;float vignette=1.-.17*smoothstep(.30,1.18,max(abs(p.x)/plateHalf.x,abs(p.y)/plateHalf.y));
 float tickPhase=fract((p.y+plateHalf.y)*14.);float tickMask=1.-smoothstep(.025,.075,min(tickPhase,1.-tickPhase));float tickSide=exp(-abs(abs(p.x)-(plateHalf.x-.045))*150.);float ticks=tickMask*tickSide;
 vec3 c=vec3(.003,.010,.016);c+=tissue*vec3(.095,.18,.20)+tissueEdge*vec3(.009,.024,.030);c+=boneValue*vec3(.63,.81,.86);c+=boneValue*(.04+.10*trabecula)*vec3(.34,.49,.52);c+=scan*vec3(.014,.038,.046)+scanTrail*vec3(.009,.022,.028)+scanLine*vec3(.045,.115,.13);c+=ticks*vec3(.010,.026,.031)+grain*.0035;
 c*=vignette*(.98+.02*sin(uTime*.58));c*=plate;c+=exp(-abs(plateD)*74.)*vec3(.022,.057,.067);c+=exp(-abs(plateD+.027)*72.)*vec3(.005,.014,.019);
 color=vec4(max(c,0.),1.);
}
