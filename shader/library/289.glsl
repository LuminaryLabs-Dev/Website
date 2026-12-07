float treeBox(vec2 p){vec2 d=abs(p-vec2(.5,.5))-.5;return length(max(d,0.))+min(max(d.x,d.y),0.);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel)*1.32;float angle=.70+.07*sin(uTime*.28);float co=cos(angle),si=sin(angle);
 vec2 q=(p-vec2(-.20,-.80))/.40;vec3 c=vec3(.035,.065,.071);c+=.018*(1.-smoothstep(.008,.025,min(abs(fract(p.x*8.)-.5),abs(fract(p.y*8.)-.5))));c+=vec3(.018,.045,.04)*exp(-dot(p,p)*1.8);float aa=2./min(uResolution.x,uResolution.y);
 for(int j=0;j<9;j++){
  float d=treeBox(q);float k=float(j);vec3 ink=mix(vec3(.69,.34,.13),vec3(.44,.84,.62),k/8.);ink*=.80+.22*smoothstep(.0,1.,q.y);ink+=.09*(1.-smoothstep(.01,.04,abs(d)));ink*=.94+.06*noise2(q*12.);
  c=mix(c,ink,1.-smoothstep(0.,aa*pow(1.44,k),d));
  vec2 left=rot(-angle)*(q-vec2(0.,1.))/co;
  vec2 right=rot(1.5707963-angle)*(q-vec2(co*co,1.+co*si))/si;
  float dl=length(left-vec2(.5,.9)),dr=length(right-vec2(.5,.9));q=dl<dr?left:right;
 }
 color=vec4(c,1.);
}
