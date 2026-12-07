// Stylized overhead pool-and-weir fishway, not hydraulic simulation.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(-.50)*p;float t=uTime*.65;float n=fb(q*5.);
 vec3 c=mix(vec3(.11,.20,.12),vec3(.27,.40,.23),n);float w=.48;
 float inside=1.-smoothstep(w,w+.035,abs(q.x));float row=floor((q.y+.12)*3.);float yy=fract((q.y+.12)*3.);float gate=.19*cos(row*PI);
 vec3 water=mix(vec3(.025,.20,.22),vec3(.13,.52,.48),.5+.5*sin(q.y*29.+sin(q.x*12.)-t));c=mix(c,water,inside);
 float wall=(1.-smoothstep(.04,.065,abs(yy-.5)))*step(.085,abs(q.x-gate))*inside;c=mix(c,vec3(.56,.51,.39),wall);
 float side=1.-smoothstep(.018,.035,abs(abs(q.x)-w));c=mix(c,vec3(.58,.53,.39),side);
 float gx=(q.x-gate)*18.,gy=(yy-.60)*7.;float foam=exp(-gx*gx-gy*gy)*(.5+.5*sin(q.y*88.-t*5.));c+=foam*vec3(.38,.58,.53)*inside;
 float gravel=smoothstep(.61,.74,noise2(q*48.));c=mix(c,vec3(.42,.40,.27),gravel*.3*(1.-inside));
 float lip=exp(-abs(abs(q.x)-w-.05)*40.);float wx=(q.x-gate)*9.;float wake=exp(-wx*wx)*smoothstep(.50,.57,yy)*(1.-smoothstep(.75,.98,yy));c+=vec3(.035,.09,.09)*wake*(.5+.5*sin(yy*50.-t*7.))*inside;c*=1.-.33*lip;
 for(int j=0;j<5;j++){float fi=float(j);float fy=mod(fi*.47+t*.13,2.4)-1.2;float phase=(fy+.12)*3.;float fx=.19*sin(PI*phase);vec2 fish=vec2(fx,fy);vec2 z=q-fish;z.x+=.025*sin(z.y*25.+t*4.);float b=1.-smoothstep(.8,1.1,length(z*vec2(70.,26.)));c=mix(c,vec3(.71,.48,.22),b*inside*(1.-wall)*.85*smoothstep(0.,.13,1.2-abs(fy)));}
 c+=.035*(noise2(pixel*.38)-.5);color=vec4(clamp(c,0.,1.),1.);
}
