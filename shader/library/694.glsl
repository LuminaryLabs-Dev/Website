// Kelvin–Helmholtz Billows — illustrative advected shear-cloud density, not fluid simulation.
#define REV 4
float khDensity(vec3 q,float t){
 float x=sin((q.x*1.35+t*.23)*PI/2.3)*.94; vec2 z=vec2(x,(q.y-.12-.14*sin(q.z*1.1))*1.3);
 float r=length(z); float a=atan(z.y,z.x+1e-6); float curl=a+4.2*exp(-r*1.6)+.15*sin(q.z*3.);
 float roll=exp(-pow(abs((r-.43)*3.7),2.))*smoothstep(-.12,.16,sin(curl*1.35-r*4.5));
 float sheet=exp(-pow(abs((q.y+.28+.13*sin(q.x*2.73+t*.63))*4.8),2.));
 float detail=noise2(q.xy*4.5+vec2(q.z*.85+t*.1,q.z*.56));
 if(REV>=2)detail=mix(detail,noise2(q.xy*10.5+q.z),.23);
 return max(0.,(roll*.92+sheet*.42)*(.20+1.1*detail)-.22);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.5;vec3 rd=vec3(p.x*.92,p.y*.78,0.);
 vec3 c=mix(vec3(.035,.11,.24),vec3(.18,.31,.46),(1.-smoothstep(-.8,.7,p.y)));
 float sun=exp(-dot(p-vec2(-.65,.55),p-vec2(-.65,.55))*1.8);c+=sun*vec3(.28,.14,.055);
 vec3 scatter=vec3(0);float tr=1.;int n=uQuality>.5?18:12;float ds=4./float(n);
 for(int i=0;i<18;i++){if(i>=n)break;float z=1.5+(float(i)+.5)*ds;vec3 q=vec3(rd.xy*1.9+vec2(z*.12,z*.035),z);float den=khDensity(q,t);float alpha=1.-exp(-den*ds*2.0);float lit=sat(.40+den*.74+.18*sin(q.x*2.3+q.y*4.));vec3 col=mix(vec3(.035,.085,.17),vec3(1.45,.88,.43),lit);if(REV>=3)col+=vec3(.26,.37,.49)*pow(lit,5.);scatter+=tr*alpha*col;tr*=1.-alpha;if(tr<.015)break;}
 c=c*tr+scatter;if(REV>=2)c*=.89+.11*exp(-dot(p,p)*.45);color=vec4(tone(c),1.);
}
