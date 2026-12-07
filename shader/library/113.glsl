void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 ro=vec3(0.,0.,3.4),rd=normalize(vec3(p*.80,-2.));
 float hit=sphereHit(ro,rd,1.);vec3 c=vec3(.009,.014,.022)+.024*exp(-dot(p,p));
 if(hit>0.){
  vec3 pos=ro+rd*hit,n=normalize(pos),v=-rd,inside=refract(rd,n,1./1.48);
  float thick=max(0.,-2.*dot(pos,inside));vec3 z=pos+inside*thick*.48;
  z.xz=rot(.65*sin(uTime*.30))*z.xz;z.xy=rot(uTime*.35)*z.xy;z*=1.22;
  float a=atan(z.y,z.x+.00001),r=length(z.xy);float shell=log(max(.025,r))*2.7-a+PI;
  float spiral=abs(fract(shell/(2.*PI)+.5)-.5)*6.283;
  float fossil=exp(-spiral*9.)*(1.-smoothstep(.68,.78,r))*exp(-abs(z.z)*1.8);
  float ribs=pow(.5+.5*cos(a*15.+r*28.),12.)*(1.-smoothstep(.65,.78,r));
  float inclusion=max(fossil,ribs*.85*exp(-abs(z.z)*3.));
  vec3 transmit=vec3(1.7,.75,.10)*exp(-thick*vec3(.12,.48,1.25));
  c=transmit*(.55+.45*fb3(z*6.))*(1.-.94*inclusion);
  float fleck=pow(noise3(z*mix(18.,25.,uQuality)),10.)*smoothstep(.12,.40,r);
  c+=vec3(.50,.22,.02)*fleck;
  c+=studio(vec3(.18,.075,.012),0.,.16,n,v)*.25;
  c+=fresnel(sat(dot(n,v)),vec3(.045))*sky(reflect(rd,n))*.9;
  c+=vec3(.60,.27,.04)*pow(1.-sat(dot(n,v)),2.)*.30;
 }
 color=vec4(tone(c),1.);
}
