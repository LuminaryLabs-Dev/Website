// Original procedural 3D brass orrery, analytic sphere and cylinder intersections.
float orHit(vec3 ro,vec3 rd,vec3 pos,float r){vec3 d=ro-pos;float b=dot(d,rd),h=b*b-dot(d,d)+r*r;return h<0.?-1.:-b-sqrt(max(h,0.));}
float orPlane(vec3 ro,vec3 rd,float y){return abs(rd.y)>.00001?(y-ro.y)/rd.y:-1.;}
float orCyl(vec3 ro,vec3 rd,float r,float lo,float hi,out vec3 normal){float a=dot(rd.xz,rd.xz),b=dot(ro.xz,rd.xz),h=b*b-a*(dot(ro.xz,ro.xz)-r*r);if(h<0.||a<.00001)return -1.;float t=(-b-sqrt(h))/a;vec3 q=ro+rd*t;if(t<=0.||q.y<lo||q.y>hi)return -1.;normal=normalize(vec3(q.x,0.,q.z));return t;}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 ro=vec3(2.5,2.5,3.4);ro.xz=rot(.18*sin(uTime*.12))*ro.xz;vec3 fw=normalize(vec3(0.,-.15,0.)-ro),rt=normalize(cross(fw,vec3(0,1,0))),up=cross(rt,fw);vec3 rd=normalize(fw*3.42+rt*p.x+up*p.y);
 vec3 bg=vec3(.008,.014,.021),c=bg;float best=100.;vec3 n=vec3(0,1,0),base=vec3(0);float metal=0.,rough=.45,amb=1.;
 float g=orPlane(ro,rd,-.64);if(g>0.){vec3 q=ro+rd*g;best=g;float r=length(q.xz);base=vec3(.006,.017,.029);amb=.20+.80*smoothstep(1.05,2.2,r);}
 vec3 cn;float side=orCyl(ro,rd,1.15,-.63,-.43,cn);if(side>0.&&side<best){best=side;n=cn;float band=exp(-abs((ro+rd*side).y+.60)*90.)+exp(-abs((ro+rd*side).y+.46)*90.);base=mix(vec3(.10,.047,.015),vec3(.62,.33,.07),sat(band));metal=.90;rough=.27;amb=1.;}
 float plate=orPlane(ro,rd,-.43);if(plate>0.&&plate<best){vec3 q=ro+rd*plate;float r=length(q.xz);if(r<1.15){best=plate;n=vec3(0,1,0);float edge=1.-smoothstep(.012,.02,abs(r-1.09));float groove=1.-smoothstep(.006,.012,abs(r-.91));float angle=atan(q.z,q.x+1e-6);float ticks=(1.-smoothstep(.10,.30,abs(sin(angle*36.))))*smoothstep(.98,1.00,r)*(1.-smoothstep(1.06,1.07,r));base=mix(vec3(.045,.065,.066),vec3(.61,.31,.073),max(max(edge,groove),ticks));metal=.92;rough=.29;amb=1.;}}
 float shaft=orCyl(ro,rd,.065,-.43,.03,cn);if(shaft>0.&&shaft<best){best=shaft;n=cn;base=vec3(.68,.36,.08);metal=.96;rough=.24;amb=1.;}
 for(int i=0;i<5;i++){float f=float(i),rad=.28+.205*f,y=-.12+.07*f,a=uTime*(.35-.045*f)+f*2.1;vec3 pos=vec3(rad*cos(a),y,rad*sin(a));float size=.065+.012*f;float h=orHit(ro,rd,pos,size);if(h>0.&&h<best){best=h;n=normalize(ro+rd*h-pos);base=mix(vec3(.035,.26,.42),vec3(.75,.29,.09),f/4.);metal=.58;rough=.23;amb=1.;}
  float t=orPlane(ro,rd,y);if(t>0.&&t<best){vec3 q=ro+rd*t;float r=length(q.xz),d=r-rad;float arm=seg(q.xz,vec2(0),pos.xz);if(abs(d)<.032||arm<.021){best=t;n=normalize(vec3(q.x/rad*clamp(d/.032,-.95,.95),.8,q.z/rad*clamp(d/.032,-.95,.95)));if(arm<.021)n=vec3(0,1,0);base=vec3(.76,.42,.10);metal=.96;rough=.31;amb=1.;}}}
 float sun=orHit(ro,rd,vec3(0,.06,0),.17);bool emissive=false;if(sun>0.&&sun<best){best=sun;n=normalize(ro+rd*sun-vec3(0,.06,0));base=vec3(.91,.47,.075);metal=.8;rough=.2;amb=1.;emissive=true;}
 if(best<99.){c=studio(base,metal,rough,n,-rd)*amb;c+=base*metal*.12*(.5+.5*max(0.,n.y));if(emissive)c+=base*.8;}c*=1.-.28*smoothstep(.7,1.8,length(p));color=vec4(tone(c),1.);
}
