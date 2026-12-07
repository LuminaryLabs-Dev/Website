float sandPetals(vec2 p){float pet=0.;for(int i=0;i<5;i++){vec2 q=rot(-float(i)*6.2831853/5.)*p;float d=length((q-vec2(0.,.38))/vec2(.099,.275));pet=max(pet,exp(-d*d*d*d*1.5));}return pet;}
float sandHeight(vec2 p){float r=length(p);float rim=1.-smoothstep(.69,.84,r);return rim*(.15*sqrt(max(0.,1.-r*r/.74))-.030*sandPetals(p)+.0012*noise2(p*92.)+.00065*sin(r*115.));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);p=rot(.13*sin(uTime*.25))*p;float r=length(p);float a=r>1e-6?atan(p.y,p.x):0.;float edge=.80+.014*cos(5.*a)+.009*cos(11.*a);float body=1.-smoothstep(edge-aa,edge+aa,r);
 float shadow=1.-smoothstep(.70,.99,length(p-vec2(.065,-.105)));vec3 bg=vec3(.033,.063,.073)+.019*noise2(p*vec2(45.,19.));bg*=1.-.72*shadow;
 if(body>.001){float e=max(.003,aa*.55);vec3 n=normalize(vec3(sandHeight(p-vec2(e,0))-sandHeight(p+vec2(e,0)),sandHeight(p-vec2(0,e))-sandHeight(p+vec2(0,e)),2.*e));vec3 l=normalize(vec3(-.55+.25*sin(uTime*.4),.65,.7));float light=.38+.72*max(0.,dot(n,l));float pet=sandPetals(p);vec3 shell=mix(vec3(.87,.80,.66),vec3(.62,.50,.32),pet*.64)*light;
 float pores=0.;for(int i=0;i<5;i++){vec2 q=rot(-float(i)*6.2831853/5.)*p;float v=(q.y-.38)/.27;float taper=sqrt(max(0.,1.-v*v));float py=fract(q.y*31.)-.5;float d=length(vec2((abs(q.x)-.081*taper)*49.,py*1.6));pores=max(pores,(1.-smoothstep(.13,.42,d))*smoothstep(.13,.20,q.y)*(1.-smoothstep(.59,.65,q.y)));}
 vec2 cell=p*86.;vec2 g=fract(cell)-.5;float grit=1.-smoothstep(.11,.33,length(g-(vec2(h2(floor(cell)),h2(floor(cell)+8.))-.5)*.40));float grain=clamp(1.-aa*36.,0.,1.);shell*=1.-.54*pores;shell+=grain*(.029*(noise2(p*170.)-.5)-.035*grit);float lip=smoothstep(.67,.80,r);shell*=1.-.30*lip;float center=1.-smoothstep(.033,.046,r);shell=mix(shell,vec3(.48,.35,.22),center*.55);bg=mix(bg,clamp(shell,0.,1.),body);}
 color=vec4(bg,1.);
}
