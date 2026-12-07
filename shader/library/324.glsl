void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec2 q=rot(.025*sin(uTime*.18))*p;vec3 c=vec3(.028,.041,.044);float aa=2./min(uResolution.x,uResolution.y);
 q=(q+1.)*2.;float scale=2.;
 for(int j=0;j<4;j++){
  vec2 id=floor(q),v=fract(q);float h=h2(id+float(j)*19.);float border=min(min(v.x,1.-v.x),min(v.y,1.-v.y));
  if(h>.45||j==3){if(h2(id+8.)>.5)v.x=1.-v.x;float d0=abs(length(v)-.5),d1=abs(length(v-1.)-.5),d=min(d0,d1);float w=.088;
  float edge=1.-smoothstep(w,w+aa*scale,d);float center=1.-smoothstep(.022,.022+aa*scale,d);
  vec3 tile=mix(vec3(.025,.10,.12),vec3(.08,.22,.22),h);vec2 arc=d0<d1?v:1.-v;float theta=atan(arc.y,max(.00001,arc.x));float glint=pow(.5+.5*cos(5.*theta-uTime*1.1+dot(id,vec2(.3,.5))),5.);
  vec3 metal=mix(vec3(.62,.30,.09),vec3(.96,.73,.35),.25+.75*glint);c=mix(tile,metal,edge);c=mix(c,vec3(.99,.88,.58),center*.48);c*=.84+.16*smoothstep(0.,.035,border);break;}
  q*=2.;scale*=2.;
 }
 float vign=1.-.25*smoothstep(.65,1.85,length(p));c*=vign;color=vec4(c,1.);
}
