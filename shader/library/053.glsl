// Paperwood: layered die-cut card landscape. Single pass, no external inputs.
float pwHill(float x,float k){
 float b=.11-.205*k;
 return b+.115*sin(x*(1.46+.13*k)+k*1.71)+.056*sin(x*(3.35+.25*k)-k*.87)+.018*sin(x*7.1+k*1.3);
}
float pwTree(vec2 p,float h,float seed){
 vec2 q=p/h; q.x-=.075*q.y*sin(seed*6.28);
 float d=max(abs(q.x)-.028,max(-q.y,q.y-.35));
 for(int j=0;j<4;j++){
  float k=float(j),y=q.y-(.10+.18*k),height=.43-.025*k,w=(.28-.046*k)*( .88+.24*seed);
  float edge=(abs(q.x)-w*(1.-y/height))/sqrt(1.+(w/height)*(w/height));
  d=min(d,max(edge,max(-y,y-height)));
 }
 return d*h;
}
float pwLayer(vec2 p,float k,float t){
 float d=p.y-pwHill(p.x,k);
 if(k>.5 && d>-.04 && p.y<.11-.205*k+.189+.45*(.52+.21*k)+.13){
  float spacing=.49-.047*k,id=floor(p.x/spacing+.5);
  for(int j=-1;j<=1;j++){
   float z=id+float(j),r=h2(vec2(z,k+17.)),cx=(z+.55*(r-.5))*spacing;
   float h=(.17+.28*h2(vec2(z+21.,k)))*(.52+.21*k);
   if(abs(p.x-cx)>.36*h+.13) continue;
   d=min(d,pwTree(vec2(p.x-cx,p.y-pwHill(cx,k)+.035),h,r));
  }
 }
 return d;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)*min(1.,uResolution.x/uResolution.y);
 float t=uTime*.12,aa=2./uResolution.y;
 vec2 sun=vec2(min(1.,uResolution.x/uResolution.y)*(.31+.10*sin(t)),.46+.025*cos(t));
 vec3 c=mix(vec3(.95,.64,.39),vec3(.11,.29,.40),smoothstep(-.1,1.,p.y));
 c=mix(c,vec3(.99,.88,.64),1.-smoothstep(.235-aa,.235+aa,length(p-sun)));
 // Flattened, overlapping die-cut cloud ribbons, kept subordinate to the sun.
 for(int j=0;j<2;j++){
  float l=float(j);vec2 v=p-vec2(-.76+1.82*l+.045*sin(t*.65+l),.72+.09*l);
  float dc=length((v-vec2(0.,.008*sin(v.x*14.+l)))/vec2(.43+.06*l,.038+.009*l))-1.;
  dc=min(dc,length((v-vec2(-.12,.019))/vec2(.17,.047))-1.);
  dc=min(dc,length((v-vec2(.06,.023))/vec2(.19,.054))-1.);
  float cover=1.-smoothstep(-.05,.05,dc);
  c=mix(c,c*.86, .28*exp(-max(dc,0.)*6.)*(1.-cover));
  c=mix(c,vec3(.69,.70,.61),cover*.26);
 }
 vec3 accumulated=vec3(0.);float transmission=1.;
 for(int i=4;i>=0;i--){
  float k=float(i);vec2 q=p+vec2(.042*k*sin(t)+.009*k*sin(t*.55+.6*k),0.);
  float d=pwLayer(q,k,t),a=aa*1.25;
  if(d>.13) continue;
  float opacity=1.-smoothstep(-a,a,d);
  // Shift the actual cut silhouette to project a directional contact shadow.
  float shifted=d;
  if(d>-.012-aa) shifted=pwLayer(q+vec2(-.014,.021),k,t);
  float shadow=exp(-max(shifted,0.)/(.008+.002*k));

  vec3 paper=mix(vec3(.71,.71,.51),vec3(.035,.15,.17),k/4.);
  paper=mix(paper,vec3(.22,.36,.34),.20*sin(k*PI/4.));
  paper*=.89+.11*smoothstep(-.9,.45,p.y);
  paper*=.98+.04*noise2(q*vec2(8.,3.)+k*8.);
  float fold=pwHill(q.x,k)-q.y;
  paper+=vec3(.033,.031,.023)*exp(-abs(fold-.055-.014*sin(q.x*4.+k))*42.)*smoothstep(.012,.04,fold);
  // Subtle directional thickness along the cut edge.
  float edge=(1.-smoothstep(0.,.009+aa,abs(d)))*(.56+.44*sat((shifted-d)/.024));
  paper=mix(paper,paper+vec3(.14,.115,.07),edge*.8);
  accumulated+=transmission*opacity*paper;
  transmission*=(1.-opacity)*(1.-shadow*(.26+.04*k));
  if(transmission<.0001) break;
 }
 c=accumulated+transmission*c;
 // Fine laid-paper fibers: low contrast, material scale tied to the view.
 float fiber=mix(.5,noise2(p*vec2(160.,420.)),smoothstep(0.,1.,uQuality));
 c*=.977+.028*noise2(pixel*.65)+.018*fiber;
 color=vec4(clamp(c,0.,1.),1.);
}
