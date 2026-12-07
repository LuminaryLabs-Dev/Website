vec2 mMul(vec2 a,vec2 b){return vec2(a.x*b.x-a.y*b.y,a.x*b.y+a.y*b.x);}
vec2 mDiv(vec2 a,vec2 b){return mMul(a,vec2(b.x,-b.y))/max(dot(b,b),1e-10);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec2 c=vec2(1.12,0.)+p*2.42; c+=vec2(.09*cos(uTime*.21),.10*sin(uTime*.21));
 vec2 z=vec2(0.);float iter=0.,trap=10.,prev=1.;int limit=uQuality>.5?90:65;bool escape=false,converged=false;
 for(int i=0;i<90;i++){if(i>=limit)break;vec2 z2=mMul(z,z);vec2 den=2.*z+c-vec2(2.,0.);if(dot(den,den)<1e-9){escape=true;iter=float(i+1);break;}vec2 a=mDiv(z2+c-vec2(1.,0.),den);z=mMul(a,a);iter=float(i+1);float dd=length(z-vec2(1.,0.));trap=min(trap,dd);if(dot(z,z)>144.){escape=true;iter-=sat(log(max(length(z),12.)/12.)/3.);break;}if(dd<.003){converged=true;iter-=sat(log(.003/max(dd,1e-9))/max(.01,log(max(prev, .0031)/max(dd,1e-9))));break;}prev=dd;}
 vec3 abyss=vec3(.012,.022,.054),jade=vec3(.035,.51,.56),gold=vec3(.98,.72,.29);float f=log(1.+iter);float wave=.5+.5*cos(f*3.0);vec3 ink=mix(abyss,jade,smoothstep(.05,.95,wave));ink=mix(ink,gold,pow(.5+.5*cos(f*5.1+1.4),7.)*.83);if(escape)ink=mix(ink,abyss,.36);else if(!converged)ink=abyss+vec3(.035,.075,.10)*exp(-trap*3.);ink*=.70+.30*exp(-.25*dot(p,p));float rim=exp(-abs(length(p)-.9)*7.);ink+=vec3(.005,.012,.016)*rim;color=vec4(ink,1.);
}
