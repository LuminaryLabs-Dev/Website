// Analytic architectural perspective of a sunlit colonnade.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 ro=vec3(0.,1.5,0.),rd=normalize(vec3(p.x,p.y-.10,1.5));float t=1e4;vec3 c=mix(vec3(.92,.72,.50),vec3(.27,.49,.65),smoothstep(-.2,.7,rd.y));
 if(rd.y<-.001){t=-ro.y/rd.y;vec3 hit=ro+rd*t;float tile=abs(fract(hit.x*.5)-.5),tz=abs(fract(hit.z*.5)-.5);float seam=smoothstep(.45,.49,max(tile,tz))*(1.-smoothstep(12.,40.,t));float shadow=1.;vec2 lightDir=normalize(vec2(.85,.4+.25*sin(uTime*.3)));for(int k=0;k<12;k++){for(int j=0;j<2;j++){vec2 center=vec2(j==0?-1.55:1.55,3.+float(k)*2.4);vec2 rel=hit.xz-center;float along=dot(rel,lightDir);float across=abs(dot(rel,vec2(-lightDir.y,lightDir.x)));shadow=min(shadow,1.-(1.-smoothstep(.21,.29,across))*smoothstep(-.05,.05,along)*(1.-smoothstep(4.3,4.7,along)));}}c=mix(vec3(.67,.47,.30),vec3(.22,.19,.18),seam*.6)*(.55+.45*shadow);}
 for(int i=0;i<12;i++){float z=3.+float(i)*2.4;for(int j=0;j<2;j++){float x=j==0?-1.55:1.55;vec2 o=ro.xz-vec2(x,z),v=rd.xz;float A=dot(v,v),B=dot(o,v),C=dot(o,o)-.24*.24,disc=B*B-A*C;if(disc>0.&&A>.0001){float h=(-B-sqrt(disc))/A;float y=ro.y+rd.y*h;if(h>0.&&h<t&&y>0.&&y<3.7){t=h;vec3 n=normalize(vec3(o.x+v.x*h,0.,o.y+v.y*h));float l=.4+.6*max(0.,dot(n,normalize(vec3(-.7,.3,.8))));c=vec3(.83,.69,.51)*l*(.94+.06*sin(y*18.));
 float bands=max(1.-smoothstep(.10,.15,abs(y-.16)),1.-smoothstep(.11,.17,abs(y-3.48)));c=mix(c,c*.73,bands);}}}}
 if(rd.y>.001){float roof=(3.6-ro.y)/rd.y;vec3 h=ro+rd*roof;float beam=abs(fract((h.z-3.)/2.4+.5)-.5)*2.4;
 if(roof<t&&h.z>2.7&&h.z<30.&&abs(h.x)<1.9&&beam<.20){t=roof;c=vec3(.55,.40,.27)*(.8+.2*noise2(h.xz*3.));}}
 c=mix(c,vec3(.80,.66,.52),1.-exp(-min(t,60.)*.018));
 if(rd.y>=-.001&&t>1000.)c=mix(vec3(.92,.72,.50),vec3(.27,.49,.65),smoothstep(-.2,.7,rd.y));
 color=vec4(clamp(c,0.,1.),1.);
}
