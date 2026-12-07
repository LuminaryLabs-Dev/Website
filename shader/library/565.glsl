// Original porous aerogel specimen: depth integration of an implicit density field.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 ro=vec3(0.,0.,-3.),rd=normalize(vec3(p*.41,1.));float b=dot(ro,rd),h=b*b-dot(ro,ro)+.83*.83;
 vec3 bg=mix(vec3(.012,.017,.032),vec3(.025,.041,.075),exp(-dot(p,p)*1.2));vec3 sum=vec3(0.);float tr=1.;
 if(h>0.){float s=sqrt(h),near=-b-s,far=-b+s;int N=uQuality>.5?32:20;float stepSize=(far-near)/float(N);
 for(int i=0;i<32;i++){if(i>=N)break;vec3 x=ro+rd*(near+(float(i)+.5)*stepSize);x.xz=rot(uTime*.12)*x.xz;vec3 q=x*11.+.25*sin(x.yzx*7.);float gy=sin(q.x)*cos(q.y)+sin(q.y)*cos(q.z)+sin(q.z)*cos(q.x);float rho=exp(-gy*gy*13.)*(1.-smoothstep(.72,.83,length(x)));float alpha=1.-exp(-rho*stepSize*5.8);vec3 light=mix(vec3(.015,.12,.43),vec3(.91,.78,.48),sat(.38+.9*x.y-.6*x.x));light*=.48+.80*exp(-abs(gy)*3.);sum+=tr*alpha*light;tr*=1.-alpha;if(tr<.015)break;}
 } float vignette=.74+.26*exp(-dot(p,p)*.65);color=vec4(tone((sum+bg*tr)*vignette),1.);
}
