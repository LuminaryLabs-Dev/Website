float ctRadius(float y,float k){float h=clamp(y/k,-2.,2.);return k*.5*(exp(h)+exp(-h));}
float ctField(vec3 p,float k){float d=abs(length(p.xz)-ctRadius(clamp(p.y,-.70,.70),k))*.40-.010;float film=max(d,abs(p.y)-.70);float rim=length(vec2(length(p.xz)-ctRadius(.70,k),abs(p.y)-.70))-.025;return min(film,rim);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.24,k=.48+.055*sin(t);vec3 ro=vec3(0.,.55,-3.8),rd=normalize(vec3(p,2.4));rd.y-=.13;rd=normalize(rd);float ang=.20*sin(t*.6);ro.xz=rot(ang)*ro.xz;rd.xz=rot(ang)*rd.xz;
 vec3 c=vec3(.018,.025,.043)+vec3(.075,.095,.12)*exp(-dot(p,p)*1.4);float z=0.;bool hit=false;vec3 q;
 for(int i=0;i<112;i++){q=ro+rd*z;float d=ctField(q,k);if(d<.0015){hit=true;break;}z+=max(d,.001);if(z>7.)break;}
 if(hit){float r=length(q.xz);vec3 n=normalize(vec3(q.x/max(r,.001),-.5*(exp(q.y/k)-exp(-q.y/k)),q.z/max(r,.001)));float face=sat(abs(dot(n,-rd)));float phase=7.*q.y+.9*sin(atan(q.z,q.x+1.e-7)*3.+t)+.55*sin(t-q.y*15.);vec3 film=.5+.5*cos(phase*vec3(1.3,1.6,2.1)+vec3(.4,1.,2.4));float rim=pow(1.-face,2.);c=mix(vec3(.035,.075,.105),film,.40+.48*rim);c+=vec3(.6,.8,1.)*pow(sat(dot(reflect(rd,n),normalize(vec3(-.3,.7,-1.)))),18.);float edge=smoothstep(.67,.695,abs(q.y));c=mix(c,vec3(.48,.29,.105)+vec3(.40,.38,.25)*face+vec3(.55,.45,.26)*pow(sat(dot(reflect(rd,n),normalize(vec3(-.3,.7,-1.)))),12.),edge);}
 color=vec4(clamp(c,0.,1.),1.);
}
