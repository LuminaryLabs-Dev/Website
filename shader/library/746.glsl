void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec2 q=p*.48+.5;float aa=2./min(uResolution.x,uResolution.y);
 vec3 c=vec3(.025,.038,.052)+vec3(.022,.027,.027)*exp(-dot(p,p)*.7);float mass=1.,border=1.,depth=0.;vec2 f=q;float angle=.22*sin(uTime*.18);
 for(int i=0;i<7;i++){if(i>=6&&uQuality<.5)break;float k=float(i);vec2 cell=floor(f*2.);f=fract(f*2.);float quadrant=cell.x+2.*cell.y;float r=h2(floor(q*exp2(k))+vec2(k*3.7,7.));float w=.10+.10*mod(quadrant+floor(r*4.),4.)+.030*sin(angle+k*1.4+quadrant*PI*.5);mass*=w*4.;float ed=min(min(f.x,1.-f.x),min(f.y,1.-f.y))/exp2(k+1.);border=min(border,ed);depth+=exp(-ed*600.)*(1.-k*.09);}
 float m=sat(.47+.17*log(max(mass,.0001)));vec3 pig=mix(vec3(.025,.12,.19),vec3(.97,.52,.15),smoothstep(.22,.83,m));pig=mix(pig,vec3(.94,.89,.70),smoothstep(.75,1.,m));pig*=.90+.10*noise2(pixel*.7);pig*=.75+.25*exp(-depth*.7);pig+=.045*exp(-border*1600.)*vec3(.8,.65,.3);float mask=1.-smoothstep(.465,.465+aa,max(abs(p.x),abs(p.y))*.5);c+=vec3(.07,.055,.035)*exp(-abs(max(abs(p.x),abs(p.y))-.945)*160.);float frame=1.-smoothstep(.008,.008+aa,abs(max(abs(p.x),abs(p.y))-.959));c=mix(c,vec3(.40,.29,.14),frame);c=mix(c,pig,mask);color=vec4(c,1.);
}
