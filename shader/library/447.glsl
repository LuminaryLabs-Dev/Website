// Six silk-like rays sweep over a polished blue cabochon.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel); p.x*=1.18;vec3 ro=vec3(0,0,3.3),rd=normalize(vec3(p,-2.65));float t=sphereHit(ro,rd,1.);
 vec3 c=vec3(.007,.009,.021)+vec3(.035,.041,.08)*exp(-dot(p,p)*.8);
 if(t>0.){vec3 n=normalize(ro+t*rd),v=-rd;
 vec2 q=n.xy-vec2(.18*sin(uTime*.35),.16*cos(uTime*.31));q=rot(.22+.12*sin(uTime*.17))*q;
 float r=length(q),line=0.;for(int i=0;i<3;i++){vec2 a=vec2(cos(float(i)*PI/3.),sin(float(i)*PI/3.));float d=abs(dot(q,a)); float along=dot(q,vec2(-a.y,a.x));float width=.006+.016*abs(along);line+=.88*exp(-d/width)+.22*exp(-d/(width*3.));}
 vec3 base=mix(vec3(.005,.008,.045),vec3(.018,.085,.38),sat(n.z));float grain=fb3(n*8.);base*=.52+.85*grain; base+=vec3(.009,.016,.045)*(.5+.5*sin(48.*n.y+6.*fb3(n*6.))); c=studio(base,.02,.43,n,v)+base*.24; float rim=pow(1.-sat(dot(n,v)),4.);c+=vec3(.025,.09,.2)*rim;
 c+=vec3(.48,.68,1.)*line*exp(-r*2.8)*sat(n.z)*2.5; c+=vec3(.9,.95,1.)*exp(-r*r*220.)*.7;
 }
 color=vec4(tone(c),1.);
}
