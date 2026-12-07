// Original: emission/transmittance integration through a falling sand curtain.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime;vec3 bg=mix(vec3(.09,.038,.025),vec3(.47,.23,.10),exp(-p.x*p.x*1.7)*smoothstep(-1.,1.,p.y));
 float wall=abs(p.x)-(.58+.13*sin(p.y*3.+sign(p.x))+.06*fb(p*5.));
 bg=mix(bg,vec3(.20,.082,.038)*(.5+.9*fb(vec2(p.x*9.,p.y*30.))+.16*sin(p.y*52.+fb(p*6.)*5.)),smoothstep(-.02,.015,wall));
 vec3 accum=vec3(0.);float tr=1.;int steps=uQuality>.5?18:12;
 for(int i=0;i<18;i++){if(i>=steps)break;float z=(float(i)+.5)/float(steps);vec3 q=vec3(p*(1.+z*.6),z*2.);
  float bend=.11*sin(q.y*2.+z*4.);float dist=(q.x-bend)/(.19+.07*sin(z*5.)+.08*(1.-smoothstep(-.9,.1,q.y)));float strand=exp(-dist*dist);
  float g=noise3(vec3(q.x*32.,q.y*9.+t*4.,q.z*5.));float plumeY=(q.y+.82)*5.;float plume=exp(-q.x*q.x*5.-plumeY*plumeY);float den=strand*(.25+g*g*1.8)*smoothstep(-1.15,-.5,q.y)+.23*plume*g;
  float alpha=1.-exp(-den*2./float(steps));vec3 light=mix(vec3(.54,.24,.075),vec3(1.,.82,.49),(.38+.62*smoothstep(-.7,.6,q.y))*(.55+.45*g));
  accum+=tr*alpha*light;tr*=1.-alpha;
 }
 vec3 c=accum+tr*bg;float vignette=1.-.20*sat(dot(p,p)*.3);color=vec4(c*vignette,1.);
}
