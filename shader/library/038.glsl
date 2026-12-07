// Bass Architecture — a beat-driven, analytically projected modular chamber.
// All motion is synthesized from the gallery BPM, not live audio.
float baPulse(float x){float ph=fract(x);return smoothstep(0.,.055,ph)*(1.-smoothstep(.085,.76,ph));}
float baLine(float d,float w,float aa){return 1.-smoothstep(w-aa,w+aa,abs(d));}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);float aspect=uResolution.x/max(1.,uResolution.y);
 p.y*=min(1.,aspect);p.y+=.10;
 // Analytic intersections with four planes of a rectangular chamber.
 float tx=1.65/max(.001,abs(p.x)),ty=1./max(.001,abs(p.y));
 bool horizontal=ty<tx;float depth=min(tx,ty);
 float crossCoord=horizontal?p.x*depth:p.y*depth;
 float face=horizontal?(p.y>0.?0.:1.):(p.x>0.?2.:3.);
 vec2 q=vec2(crossCoord*2.4,depth*2.05+.24);
 vec2 id=floor(q),g=fract(q)-.5;
 // Analytic per-plane Jacobian avoids derivative discontinuities across seams.
 float dx=2./max(1.,min(uResolution.x,uResolution.y)),dy=dx*min(1.,aspect);
 float axis=max(.001,horizontal?abs(p.y):abs(p.x));
 float dCross=horizontal?dx:dy, dAxis=horizontal?dy:dx;
 float footprint=max(2.4*depth*dCross,length(vec2(2.4*crossCoord,2.05*depth))*dAxis/axis);
 float aa=clamp(footprint*.62,.0018,.16);
 float fade=(1.-smoothstep(.10,.46,footprint))*exp(-.027*depth);
 float t=uTime*uBpm/60.;
 float impulse=baPulse(t-.115*id.y-.033*abs(id.x+.5));
 float phrase=baPulse(t*.25-.075*floor(id.y/4.));
 float radius=.235+.095*impulse;
 float a=max(abs(g.x),abs(g.y)),d=a-radius,outer=a-.452;
 float rng=h2(vec2(abs(id.x+.5),id.y));
 vec3 ink=mix(vec3(.016,.35,.80),vec3(.83,.095,.26),smoothstep(.35,.80,rng));
 ink=mix(ink,vec3(1.,.42,.085),smoothstep(.88,.98,rng));
 float panel=1.-smoothstep(-aa,aa,outer);
 float lip=baLine(outer,.009,aa);
 float bevel=baLine(outer+.026,.008,aa)*(.38+.62*step(g.x+g.y,0.));
 vec2 off=vec2(.024,-.028);float dBack=max(abs(g.x+off.x),abs(g.y+off.y))-radius;
 float fill=1.-smoothstep(-aa,aa,d),back=1.-smoothstep(-aa,aa,dBack);
 float rim=baLine(d,.011,aa),inner=baLine(d+.046,.005,aa);
 float halo=exp(-abs(d)*27.);
 float rails=baLine(abs(g.x)-.475,.007,aa)+baLine(abs(g.y)-.475,.006,aa);
 float node=1.-smoothstep(.018-aa,.018+aa,length(abs(g)-vec2(.401)));
 float activity=.42+1.65*impulse+.23*phrase;
 vec3 module=panel*vec3(.005,.011,.021)+lip*vec3(.018,.034,.052)+bevel*vec3(.027,.040,.061);
 module+=back*(1.-fill)*ink*.20+fill*ink*.022;
 module+=rim*ink*activity+inner*ink*.19+halo*ink*(.045+.13*impulse);
 module+=rails*vec3(.015,.027,.044)+node*ink*(.12+.34*phrase);
 // Periodic structural trusses, lit by the same traveling four-beat phrase.
 float ribD=abs(fract(q.y*.25)-.5);
 float rib=1.-smoothstep(.022,.047,ribD);
 float ribEdge=baLine(ribD-.037,.005,aa*.25);
 vec3 truss=vec3(.010,.022,.044)*(1.+rib)+ribEdge*vec3(.09,.19,.31)*(.65+.65*phrase);
 module=mix(module,truss,rib*.91);
 float wall=horizontal?(face<.5?1.:.47):.68;
 vec3 c=vec3(.0015,.003,.008)+fade*module*wall;
 // A distant luminous convergence, with the plane seams intentionally restrained.
 float focal=exp(-length(p*vec2(1.,1.25))*6.5);
 c+=vec3(.008,.026,.060)*focal*(.75+.25*baPulse(t*.25));
 float seam=1.-smoothstep(.001,.025,abs(tx-ty)/max(.01,depth));
 c=mix(c,vec3(.004,.010,.022)+fade*vec3(.016,.038,.070)*(.55+.45*phrase),seam*fade);
 c*=1.-.24*smoothstep(.65,2.1,length(p));
 color=vec4(tone(c),1.);
}
