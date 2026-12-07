// Pulse Engine — phase-coherent percussion geometry.
float peLine(float d,float w,float aa){return 1.-smoothstep(w,w+aa,abs(d));}
float peBand(float r,float center,float width){float x=(r-center)/width;return exp(-x*x);}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px); float r=length(p),a=atan(p.y,p.x+1e-8),aa=2./min(uResolution.x,uResolution.y);
 float t=uTime*uBpm/60.,ph=fract(t),kick=smoothstep(0.,.13,ph)*(1.-smoothstep(.18,1.,ph));
 vec3 violet=vec3(.48,.10,1.),cyan=vec3(.025,.65,1.);
 vec3 c=vec3(.00035,.00065,.0025)*(1.+3.*exp(-r*r*3.));
 float wave=.25+.61*ph;
 float echoPhase=fract(t-.34);
 float echoEnvelope=smoothstep(0.,.15,echoPhase)*(1.-smoothstep(.20,1.,echoPhase));
 c+=violet*.23*echoEnvelope*peLine(r-(.25+.61*echoPhase),.002,aa);
 c+=violet*kick*(2.0*peLine(r-wave,.003,aa)+.31*peBand(r,wave,.025));
 float halfPhase=fract(t*2.);float h=smoothstep(0.,.17,halfPhase)*(1.-smoothstep(.22,1.,halfPhase));
 float spokes=pow(max(0.,.5+.5*cos(16.*a+.6*uTime)),12.);
 spokes*=smoothstep(.05,.20,r);
 c+=cyan*(.25+.85*h)*spokes*peBand(r,.68,.055);
 c+=violet*.12*peLine(r-.32,.002,aa)+cyan*.15*peLine(r-.72,.002,aa);
 // Sixteen coupled oscillators, each following a travelling accent.
 float angle=a+.037*uTime;
 float sector=angle*16./(2.*PI),local=fract(sector+.5)-.5;
 float cell=floor(sector+.5);
 float accent=.5+.5*cos(2.*PI*t*.25-cell*PI*.25);
 float gate=1.-smoothstep(.27,.39,abs(local));
 float rim=peLine(r-.76,.011,aa)*gate;
 c+=cyan*rim*(.12+.65*accent*accent);
 c+=violet*peLine(r-.19,.003,aa)*(.22+.5*kick);
 float petal=.155+.027*cos(8.*a-uTime*.5);
 c+=violet*peLine(r-petal,.002,aa)*(.18+.55*kick);
 c+=cyan*.3*peBand(r,.052,.017)*(1.+kick);
 float track=peLine(r-(.44+.035*cos(16.*angle)),.0015,aa);
 c+=cyan*track*(.08+.18*accent);
 float halfWidth=.006+.021*accent;
 float dr=r-.60;
 float bar=gate*peLine(dr,halfWidth,aa);
 vec3 signal=mix(violet,cyan,accent);
 float bevel=sat(.50+.50*dr/max(halfWidth,.001));
 c+=signal*bar*(.035+.24*accent)*mix(.35,1.3,bevel);
 c+=signal*gate*peLine(dr-halfWidth,.001,aa)*(.08+.32*accent);
 // Secondary traces follow the same rotating field; lower tier omits them.
 if(uQuality>.5){
   float trace=.39+.022*sin(16.*angle+2.*PI*ph);
   c+=violet*.13*peLine(r-trace,.001,aa)*(.3+.7*accent);
 }
 float hub=peLine(r-.115,.0015,aa);
 c+=cyan*hub*(.15+.28*kick);
 c+=violet*.22*peBand(r,.09+.015*kick,.028);
 c+=cyan*.09*peBand(r,.87,.012)*pow(.5+.5*cos(64.*a),8.);
 color=vec4(tone(c),1.);
}
