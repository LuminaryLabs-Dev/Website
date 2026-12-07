// Axicon Nocturne: scalar interference approximation of a conical beam.
float axJ(float x){float s=0.;for(int k=0;k<12;k++){float a=(float(k)+.5)*PI/12.;s+=cos(x*cos(a));}return s/12.;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.38,aa=2./min(uResolution.x,uResolution.y);
 vec2 q=(uResolution.x<uResolution.y?vec2(-p.y,p.x):p)*.93;float z=q.x+.64,r=abs(q.y);float gate=smoothstep(0.,.16,z)*(1.-smoothstep(1.12,1.48,z));
 float wid=.25*(1.-smoothstep(0.,1.5,z))+.045;float j=axJ(r*48.);float beam=j*j*exp(-r*r/(wid*wid))*gate;
 vec3 c=vec3(.002,.005,.012)+vec3(.009,.021,.035)*exp(-dot(p,p)*.7);
 float wave=.20+.80*pow(.5+.5*cos(13.*z-t*7.),3.);c+=vec3(.11,1.6,3.6)*beam*(.20+.80*wave);
 float ray=abs(r-(.27-.21*z));c+=vec3(.025,.60,1.8)*exp(-ray*85.)*smoothstep(.0,.1,z)*(1.-smoothstep(1.0,1.3,z));
 float prism=abs(q.x+.64)-(.06+.36*max(0.,.36-r));float body=max(prism,r-.36);float mask=1.-smoothstep(-aa,aa,body);
 vec3 glass=vec3(.045,.19,.25)+.22*exp(-abs(prism)*120.)+vec3(.1,.4,.65)*exp(-abs(r-.34)*50.);glass+=vec3(.05,.22,.25)*exp(-abs(q.x+.64)*27.)*(.3+.7*cos(r*11.)*cos(r*11.));glass+=vec3(.3,.55,.72)*exp(-abs(body)*160.);c=mix(c,glass,mask);
 c+=vec3(.09,.26,.56)*(.65+.35*cos(t*4.+q.x*8.))*exp(-(q.y/.25)*(q.y/.25))*smoothstep(-1.6,-1.2,q.x)*(1.-smoothstep(-.82,-.75,q.x));
 float axis=exp(-abs(q.y)*180.)*(.25+.75*step(.65,fract(q.x*18.)));c+=vec3(.08,.17,.20)*axis*(1.-mask)*.2;float rings=exp(-abs(length(q-vec2(.87,.0))-.16)*110.);float disk=1.-smoothstep(.157,.164,length(q-vec2(.87,0.)));float jj=axJ(length(q-vec2(.87,0.))*78.);c+=disk*jj*jj*(.45+.55*(.5+.5*sin(t*4.)))*vec3(.08,.6,1.5)+rings*vec3(.04,.19,.30);color=vec4(tone(c),1.);
}
