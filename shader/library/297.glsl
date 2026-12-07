// Interlaced carbon-fibre tows with directional microfilament reflection.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),uv=rot(.30)*p*7.;vec2 cell=floor(uv),f=fract(uv)-.5;
 float vertical=step(2.,mod(cell.x+cell.y,4.));vec2 q=mix(f,f.yx,vertical);
 float profile=cos(q.y*PI);float ridge=max(0.,profile);float width=1.-smoothstep(.40,.49,abs(q.y));
 float detail=1.-smoothstep(.16,.60,fwidth(q.y)*36.);float fibre=.5+.5*cos(q.y*PI*36.)*detail;
 vec3 n=normalize(vec3(-.025*sin(q.x*PI*2.),.15*PI*sin(q.y*PI),1.));n.xy=mix(n.xy,n.yx,vertical);
 vec3 l=normalize(vec3(cos(uTime*.32),sin(uTime*.32),.9));
 float grain=noise2(uv*vec2(70.,3.));vec3 base=vec3(.045,.055,.063)*(.65+.35*fibre)*(.88+.24*grain);vec3 c=studio(base,.60,.32,n,vec3(0,0,1))*.3;
 c+=brdf(base,.7,.19,n,vec3(0,0,1),l,vec3(8.));float contact=1.-.25*exp(-pow((abs(q.x)-.46)/.07,2.));c*=width*(.67+.33*ridge)*contact;c+=vec3(.012,.015,.02)*(1.-width);
 color=vec4(tone(c),1.);
}
