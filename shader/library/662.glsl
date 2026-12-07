// Bobbin lace-inspired crossing threads and open floral mesh.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);p=rot(.08*sin(uTime*.4))*p;
 vec2 q=p*2.7;q.x+=.12*sin(q.y*1.7+uTime*.5);vec2 cell=floor(q),f=fract(q)-.5;
 float a=atan(f.y,f.x),r=length(f);float pet=abs(r-(.24+.095*cos(a*6.)));float ring=abs(r-.39);
 float braid=min(abs(f.x-f.y),abs(f.x+f.y))*.707;float thread=min(min(pet,ring),braid);
 float crossing=sin(PI*(f.x+f.y)*4.)*sin(PI*(f.x-f.y)*4.);float mask=1.-smoothstep(.016,.016+aa*2.7,thread);float hil=exp(-abs(thread-.006)*100.);
 vec3 bg=vec3(.045,.073,.079)*(1.+.5*exp(-dot(p,p)));vec3 yarn=vec3(.67,.56,.39)+vec3(.26,.24,.19)*hil; yarn*=.88+.12*crossing; bg*=.8+.2*noise2(p*100.);float shadow=1.-smoothstep(.02,.07,thread);bg*=1.-.13*shadow;
 float radius=length(p);float angle=atan(p.y,p.x);float scallop=.88+.045*cos(12.*angle);float edge=abs(radius-scallop);float border=1.-smoothstep(.009,.009+aa,edge);float inner=1.-smoothstep(.005,.005+aa,abs(radius-(scallop-.045)));float picot=1.-smoothstep(.009,.009+aa,abs(radius-scallop-.014)+.023*abs(sin(angle*48.)));border=max(border,max(inner,picot));float clip=1.-smoothstep(scallop-.018,scallop+.005,radius);float rimFade=1.-smoothstep(.80,1.1,radius);bg=mix(vec3(.024,.043,.046),bg,rimFade);float center=1.-smoothstep(.11,.13,radius);float central=1.-smoothstep(.006,.006+aa,abs(radius-.088-.028*cos(8.*angle)));float lace=max(mask*clip*(1.-center),max(border,central));color=vec4(mix(bg,yarn,lace),1.);
}
