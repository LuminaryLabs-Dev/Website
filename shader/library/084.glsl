// Pendulum Canon: a set of differently paced pendulums forms a rhythmic wave.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime,aa=2./min(uResolution.x,uResolution.y);vec3 c=vec3(.025,.040,.065)+.09*exp(-dot(p,p)*1.3);
 for(int i=0;i<15;i++){float k=float(i),x=(k-7.)*.090;float theta=.31*sin(2.*PI*t*(.38+.016*k));vec2 pivot=vec2(x,.73),tip=pivot+vec2(sin(theta),-cos(theta))*(.86+.023*k);float wire=seg(p,pivot,tip);float ball=length(p-tip);float mask=1.-smoothstep(.045,.045+aa,ball);vec3 hue=mix(vec3(.22,.69,.82),vec3(.95,.46,.19),k/14.);c=mix(c,vec3(.45,.50,.55),1.-smoothstep(.002,.002+aa,wire));c+=hue*.07*exp(-ball*19.);c=mix(c,hue*(.45+.55*sqrt(max(0.,1.-ball/.045)))+vec3(.25)*exp(-length(p-tip-vec2(-.014,.014))*95.),mask);}
 float bar=seg(p,vec2(-.71,.73),vec2(.71,.73));c=mix(c,vec3(.38,.43,.48),1.-smoothstep(.009,.009+aa,bar));color=vec4(clamp(c,0.,1.),1.);
}
