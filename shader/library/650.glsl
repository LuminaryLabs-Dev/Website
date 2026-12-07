// Original analytic illustration of five articulated ophiuroid arms.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y),t=uTime*.6;vec2 center=.07*vec2(sin(t*.45),cos(t*.52));vec2 q=p-center;
 float n=fb(p*4.),r=length(q);vec3 c=mix(vec3(.025,.07,.085),vec3(.18,.31,.26),n);c+=.035*noise2(p*110.);vec2 grit=p*52.;vec2 gcell=floor(grit);float peb=length(fract(grit)-.5);float grain=h2(gcell);c+=step(.82,grain)*(1.-smoothstep(.08,.24,peb))*vec3(.07,.08,.055);
 float light=pow(.5+.5*sin(p.x*13.+p.y*8.+4.*fb(p*3.)+t*.8),9.);c+=light*vec3(.028,.055,.035);
 float d=10.,ridge=0.,section=0.;
 for(int j=0;j<5;j++){float a=float(j)*2.*PI/5.+.16*sin(t*.3);vec2 v=vec2(cos(a),sin(a));if(dot(q,v)<-.10||abs(dot(q,vec2(-v.y,v.x)))>.43)continue;vec2 prev=v*.12;for(int k=1;k<=12;k++){float s=float(k)/12.;float b=a+.66*sin(t+float(j)*1.7+s*4.)*s;vec2 next=prev+(.058)*vec2(cos(b),sin(b));float w=mix(.052,.009,s);vec2 delta=next-prev;float u=sat(dot(q-prev,delta)/dot(delta,delta));float ds=length(q-prev-u*delta);float w2=w*(.88+.12*sin(PI*u));if(ds-w2<d){d=ds-w2;ridge=1.-sat(ds/w2);section=u;}prev=next;}}
 c*=1.-.48*exp(-max(0.,d)*34.);vec3 arm=mix(vec3(.36,.12,.07),vec3(.95,.67,.37),ridge);arm*=.71+.29*sin(PI*section);arm+=.13*ridge*vec3(1.,.78,.45);c=mix(c,arm,1.-smoothstep(-aa,aa,d));
 float a=r>1e-5?atan(q.y,q.x):0.,disk=r-(.151+.009*cos(5.*a));float gran=pow(.5+.5*cos(a*25.),6.)*pow(.5+.5*cos(r*125.),4.);vec3 core=mix(vec3(.30,.12,.07),vec3(.80,.47,.21),.3+.3*cos(5.*a+r*24.)+.25*noise2(q*130.));core+=gran*vec3(.37,.25,.13);core+=vec3(.13,.07,.025)*exp(-abs(r-.108)*65.);core*=.8+.2*smoothstep(.02,.14,r);c*=1.-.35*exp(-abs(disk-.02)*42.);c=mix(c,core,1.-smoothstep(-aa,aa,disk));
 color=vec4(clamp(c,0.,1.),1.);
}
