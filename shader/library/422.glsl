// Polished copper mineral with turquoise and dark matrix bands.
void mainImage(out vec4 color,in vec2 pixel){
 vec3 p=vObject,n=normalize(vNormal),v=normalize(vec3(0,0,3.5)-vPosition);
 float field=fb3(p*4.5), fine=noise3(p*65.);
 float micro=noise3(p*105.);
 float band=.5+.5*sin(34.*(p.y+.76*field+.17*sin(p.x*7.)));
 float vein=abs(sin(69.*(p.y+.76*field+.17*sin(p.x*7.))));
 vec3 base=mix(vec3(.015,.045,.035),vec3(.008,.32,.24),smoothstep(.25,.72,band));
 base=mix(base,vec3(.08,.18,.34),smoothstep(.45,.75,field));
 base=mix(base,vec3(.19,.075,.025),1.-smoothstep(.06,.18,band));
 base=mix(base,vec3(.018,.035,.024),.65*(1.-smoothstep(.05,.19,vein)));
 base*=.75+.36*fine+.10*micro;
 vec3 tangent=normalize(cross(vec3(0,1,0),n)+vec3(.0001));
 n=normalize(n+tangent*(fine-.5)*.075);
 color=vec4(tone(studio(base,0.,.22+.29*(1.-band),n,v)),1.);
}
