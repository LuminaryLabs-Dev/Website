// Original: crushed cobalt glass pigment, stylized macro reflectance.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.22;vec2 q=rot(.14)*p*10.;vec2 i=floor(q),f=fract(q);float d=1e3,e=1e3;vec2 cell=vec2(0),v=vec2(0);
 for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 g=vec2(x,y),id=i+g;vec2 r=g+vec2(h2(id),h2(id+21.7))*.77+.115-f;float k=dot(r,r);if(k<d){e=d;d=k;cell=id;v=r;}else e=min(e,k);}
 float r=h2(cell+9.3),edge=sqrt(e)-sqrt(d);float glass=smoothstep(.018,.105,edge);float micro=noise2(q*17.);float cleavage=dot(v,normalize(vec2(h2(cell+14.)-.5,h2(cell+18.)-.5)+vec2(.01)));float facet=smoothstep(-.05,-.025,cleavage);vec3 n=normalize(vec3(-v*.6+vec2(.25,-.19)*facet+vec2(h2(cell+4.)-.5,h2(cell+7.)-.5)*.9,1.));vec3 l=normalize(vec3(cos(t),.65,sin(t)*.4+1.));
 vec3 base=mix(vec3(.014,.055,.25),vec3(.09,.37,.82),r);float lit=.24+.75*max(0.,dot(n,l));float spec=pow(max(0.,dot(n,normalize(l+vec3(0,0,1)))),25.);float scatter=.5+.5*noise2(q*3.7); vec3 c=base*lit*(.72+.43*micro)+vec3(.65,.84,1.)*spec*.42; c*=.72+.36*scatter; c+=vec3(.015,.035,.072)*pow(micro,6.);
 c*=.66+.34*facet; c+=vec3(.05,.12,.25)*pow(max(0.,1.-abs(cleavage)*45.),2.); c=mix(vec3(.016,.023,.039),c,glass);c+=vec3(.07,.19,.35)*exp(-edge*32.)*glass; float pool=exp(-dot(p-vec2(.24*cos(t),.18),p-vec2(.24*cos(t),.18))*.46);c*=.68+.44*pool;color=vec4(c,1.);
}
