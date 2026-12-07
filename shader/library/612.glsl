// A stylized light echo: equal-delay paraboloid traverses a finite dust cloud.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)*.88;float delay=.34+.36*(.5+.5*sin(uTime*.31));vec3 c=vec3(.004,.008,.019);float tr=1.;int n=uQuality>.5?24:16;
 float z0=(dot(p,p)-delay*delay)/(2.*delay);float rr=max(.15,z0+delay);float width=min(1.15,.16*rr/delay);float lo=max(-1.35,z0-width),hi=min(1.35,z0+width);float dz=max(0.,hi-lo)/float(n);
 for(int i=0;i<24;i++){if(i>=n||dz<=0.)break;float z=hi-(float(i)+.5)*dz;vec3 q=vec3(p,z);float r=length(q),d=r-z-delay;float shell=exp(-d*d*420.);float cloud=noise3(q*2.4+vec3(3,8,0));float grain=noise3(q*vec3(8.,8.,4.)+vec3(0,0,cloud*3.));float dust=smoothstep(.18,.75,.62*cloud+.38*grain)*exp(-r*r*.52);float a=1.-exp(-shell*dust*dz*7.5);vec3 tint=mix(vec3(.035,.24,1.),vec3(1.,.29,.05),sat(.42+.54*z));c+=tr*a*tint*2.6;tr*=1.-a;}
 c+=vec3(.20,.32,.55)*star(p*72.);c+=vec3(.12,.17,.28)*star(rot(.35)*p*117.);c+=vec3(2.,1.6,1.1)*exp(-dot(p,p)*1700.);c+=vec3(.20,.30,.60)*exp(-abs(p.x)*190.-abs(p.y)*8.)*.22;color=vec4(tone(c),1.);
}
