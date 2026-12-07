float fiberField(vec2 p,float scale){
 vec2 q=p*scale,id=floor(q),f=fract(q);float m=0.;
 for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
  vec2 cell=vec2(x,y);vec2 k=id+cell;vec2 start=cell+vec2(h2(k+19.),h2(k+71.));float a=PI*h2(k+3.);vec2 d=vec2(cos(a),sin(a));float l=.36+.33*h2(k+93.);vec2 bend=start+.12*vec2(-d.y,d.x)*(h2(k+57.)-.5);float dist=min(seg(f,start-l*d,bend),seg(f,bend,start+l*d));m+=exp(-dist*dist*950.)*(.3+.7*h2(k+2.));
 }return m;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=rot(.12)*p;float t=uTime*.18;float f=fiberField(q,13.);if(uQuality>.5)f+=.45*fiberField(rot(1.4)*q,32.);float pulp=fb(q*9.);vec3 c=vec3(.79,.77,.66)+vec3(.16,.15,.12)*pulp;c-=vec3(.25,.22,.17)*min(f,1.5);float light=exp(-abs(q.x+.3*q.y-.6*sin(t))*1.9);c+=vec3(.10,.065,.018)*light*(.45+.55*pulp);c*=.70+.35*light;float edge=max(abs(q.x)-.79,abs(q.y)-.69)+.023*(noise2(q*57.)-.5);float paper=1.-smoothstep(-.004,.012,edge);c+=vec3(.11,.10,.075)*exp(-abs(edge+.014)*60.);vec3 bg=vec3(.035,.042,.047)+vec3(.025,.027,.029)*exp(-dot(p,p));bg*=1.-.6*exp(-abs(edge-.035)*32.)*step(0.,edge);color=vec4(clamp(mix(bg,c,paper),0.,1.),1.);
}
