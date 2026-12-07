// Regolith Fountain: analytic ballistic arc density and front-to-back transmittance.
float rfDensity(vec3 p,float t){
 float r=length(p.xz),y=p.y;float breath=.09*sin(t*.75);float h=.92+breath-1.18*(r-.28)*(r-.28);
 float shell=exp(-169.*(y-h)*(y-h))*exp(-r*r*2.5);
 float shell2=exp(-256.*(y-(.64-.88*(r-.25)*(r-.25)))*(y-(.64-.88*(r-.25)*(r-.25))))*exp(-r*r*3.5);
 float jet=exp(-r*r*115.)*exp(-max(y,0.)*1.8);
 float n=noise3(p*vec3(24.,19.,24.)+vec3(0.,-t*1.6,0.));
 float spiral=.60+.40*sin((r>.00001?atan(p.z,p.x):0.)*7.+r*19.-t*2.);
 return (shell*.84+shell2*.44+jet*.55)*smoothstep(.02,.10,y)*(.12+1.75*n*n)*spiral;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 ro=vec3(0.,.57,3.4),rd=normalize(vec3(p.x,p.y-.07,-2.9));
 vec3 bg=vec3(.004,.007,.017)+star(p*110.)*.45;float ground=(-.03-ro.y)/min(rd.y,-.0001);
 if(rd.y<0.&&ground<11.){vec3 g=ro+ground*rd;float surface=noise2(g.xz*7.);float ring=exp(-324.*(length(g.xz)-.74)*(length(g.xz)-.74));
 bg=vec3(.040,.037,.038)*(.48+.52*surface);bg+=vec3(.075,.050,.029)*ring*(.55+.45*surface);bg+=vec3(.04,.025,.012)*exp(-dot(g.xz,g.xz)*2.);}
 vec3 c=vec3(0.);float tr=1.;int steps=uQuality>.5?36:24;float dt=2.8/float(steps);
 for(int i=0;i<36;i++){if(i>=steps)break;float s=2.0+(float(i)+.5)*dt;if(s>ground&&rd.y<0.)break;vec3 v=ro+s*rd;
 float dens=rfDensity(v,uTime);float a=1.-exp(-dens*dt*3.5);c+=tr*a*mix(vec3(.12,.22,.48),vec3(1.4,.85,.36),smoothstep(-.3,.7,v.x));tr*=1.-a;if(tr<.02)break;}
 color=vec4(tone(c+tr*bg),1.);
}
