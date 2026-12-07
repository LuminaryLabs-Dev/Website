float wcBox(vec2 p,vec2 b){return max(abs(p.x)-b.x,abs(p.y)-b.y);}
float wcMask(float d,float aa){return 1.-smoothstep(-aa,aa,d);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y),t=uTime*.16;
 vec3 c=mix(vec3(.97,.70,.41),vec3(.23,.34,.49),smoothstep(-.3,1.,p.y));
 float sun=length(p-vec2(-.57,.42));c=mix(c,vec3(1.,.91,.68),wcMask(sun-.22,aa));
 float cloud=fb(vec2(p.x*2.6-t*.9,p.y*9.));c=mix(c,vec3(.96,.77,.57),smoothstep(.48,.72,cloud)*.42*smoothstep(.05,.35,p.y));
 float farHill=-.23+.06*sin(p.x*3.+1.)+.03*cos(p.x*8.);c=mix(c,vec3(.64,.49,.43),wcMask(p.y-farHill,aa));
 float hill=-.34+.08*sin(p.x*4.)+.035*sin(p.x*13.);c=mix(c,vec3(.51,.36,.35),wcMask(p.y-hill,aa));
 c=mix(c,vec3(.60,.37,.24),wcMask(p.y+.64,aa));
 for(int i=-2;i<=2;i++){float j=float(i);vec2 q=p-vec2(j*.40,-.21+.06*cos(j));float hh=.39+.20*cos(j*1.25);float body=wcMask(wcBox(q,vec2(.145,hh)),aa);vec3 plaster=mix(vec3(.70,.40,.23),vec3(.94,.71,.43),smoothstep(-.17,.17,q.x));c=mix(c,plaster,body);float side=wcMask(wcBox(q-vec2(.11,0.),vec2(.035,hh)),aa);c=mix(c,vec3(.48,.27,.20),side);for(int k=-1;k<=1;k++){float slot=wcMask(wcBox(q-vec2(float(k)*.065,hh-.13),vec2(.022,.083)),aa);c=mix(c,vec3(.20,.15,.16),slot);}c=mix(c,vec3(.95,.73,.48),wcMask(wcBox(q-vec2(0.,hh),vec2(.16,.025)),aa));}
 float wall=wcMask(wcBox(p-vec2(0.,-.56),vec2(.93,.09)),aa);c=mix(c,vec3(.73,.43,.28),wall);float gate=wcMask(max(abs(p.x)-.16,abs(p.y+.61)-.12),aa);c=mix(c,vec3(.28,.18,.17),gate);float trim=wcMask(wcBox(p-vec2(0.,-.49),vec2(.94,.018)),aa);c=mix(c,vec3(.88,.59,.34),trim);for(int j=-4;j<=4;j++){float x=float(j)*.205;float slit=wcMask(wcBox(p-vec2(x,-.535),vec2(.021,.027)),aa);c=mix(c,vec3(.38,.25,.20),slit*(1.-gate));}
 float path=abs(p.x+.18*sin(p.y*4.));c=mix(c,vec3(.83,.59,.36),wcMask(path-(.24+.38*max(0.,-p.y-.65)),aa)*wcMask(p.y+.64,aa));
 for(int k=0;k<3;k++){float kk=float(k);vec2 b=p-vec2(.45+.16*sin(t*.9+kk*.7)+kk*.075,.58+kk*.045+.025*sin(t+kk));float wings=min(seg(b,vec2(-.027,.012),vec2(0.,0.)),seg(b,vec2(0.,0.),vec2(.027,.012+.008*sin(t*8.+kk))));c=mix(c,vec3(.17,.20,.25),wcMask(wings-.0015,aa));}
 float dust=exp(-pow((p.y+.72+.03*sin(p.x*6.+t))*42.,2.))*(.4+.6*noise2(vec2(p.x*6.-t,p.y*20.)));c+=dust*vec3(.22,.13,.06);c*=.96+.04*noise2(pixel*.35);color=vec4(c,1.);
}
