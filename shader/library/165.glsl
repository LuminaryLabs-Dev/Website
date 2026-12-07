void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 rd=normalize(vec3(p.x,p.y*.65-.12,1.)),ro=vec3(0.,.6,-2.);vec3 bg=mix(vec3(.14,.25,.35),vec3(.45,.63,.69),sat(rd.y+.25));float t=uTime*.16;
 float seaT=min(24.,-ro.y/min(-.001,rd.y));if(rd.y<0.){vec3 q=ro+rd*seaT;bg=mix(vec3(.015,.07,.11),vec3(.26,.41,.48),.25+.09*sin(q.z*11.+sin(q.x*9.)+t)*exp(-seaT*.27)+.19*noise2(q.xz*vec2(2.,7.)) * exp(-seaT*.08));}
 vec3 light=vec3(.82,.89,.87),acc=vec3(0.);float tr=1.;int count=uQuality>.5?28:20;float ds=7./float(count);
 for(int i=0;i<32;i++){if(i>=count)break;float l=.3+float(i)*ds;vec3 q=ro+rd*l;if(q.y<0.)break;float density=smoothstep(.34,.72,noise3(q*vec3(1.7,3.6,1.3)+vec3(-t,0.,0.)))*exp(-q.y*2.8)*2.5;float al=1.-exp(-density*ds);acc+=tr*al*light;tr*=1.-al;}
 color=vec4(acc+tr*bg,1.);
}
