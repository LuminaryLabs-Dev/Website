// Original: front-to-back density integration of ice crystals in a slanted light shaft.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float shaft=p.x+.34+.30*p.y;float broad=exp(-shaft*shaft*2.4);float edge=exp(-pow(abs(shaft-.13)*8.,2.));
 vec3 c=vec3(.006,.014,.033)+broad*vec3(.026,.045,.075)+edge*vec3(.022,.015,.008);float tr=1.;
 float n=mix(24.,36.,step(.5,uQuality));
 for(int i=0;i<36;i++){
  if(float(i)>=n)break;float z=(float(i)+.5)/n;
  vec2 xy=rot(.37)*p*(.78+z*1.15)+vec2(.32*z,-.23*z+uTime*.055);vec3 q=vec3(xy*7.,z*11.);vec3 cell=floor(q);
  float id=h3(cell);vec3 jitter=vec3(h3(cell+vec3(1.3,2.1,4.7)),h3(cell+vec3(5.7,1.9,2.3)),h3(cell+vec3(3.8,9.1,7.2)))-.5;
  vec3 f=fract(q)-.5-jitter*.48;vec2 r=rot(id*6.283+uTime*.21)*f.xy;float hex=max(abs(r.x),dot(abs(r),vec2(.5,.866)));float dist=length(vec2(hex*1.15,f.z*1.65));
  float den=exp(-dist*dist*76.)*step(.73,id)*3.8;float al=1.-exp(-den*11./n);
  float beam=exp(-pow(abs(shaft-.23*z)*3.5,2.));float sparkle=.55+1.7*pow(.5+.5*cos(id*90.+uTime*.8+z*3.),12.);
  vec3 light=mix(vec3(.13,.38,.85),vec3(2.3,1.55,.62),beam)*sparkle*(.65+.35*(1.-z));c+=tr*al*light;tr*=1.-al;
 }
 float vign=exp(-dot(p,p)*.075);color=vec4(tone(c*vign),1.);
}
