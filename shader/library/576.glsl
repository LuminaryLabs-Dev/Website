// Silver-ratio rectangle: recursively remove two squares and rotate the residual.
// The remaining rectangle is similar because (1+sqrt(2))-2 = 1/(1+sqrt(2)).
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);if(uResolution.y>uResolution.x)p=vec2(p.y,-p.x);
 float scale=max(.86,1.28*min(uResolution.x,uResolution.y)/max(uResolution.x,uResolution.y)),aa=2./min(uResolution.x,uResolution.y)*scale;vec2 q=p*scale+vec2(1.20710678,.5);vec2 frameP=q;float delta=1.+sqrt(2.);float side=1.;vec3 c=vec3(.035,.055,.075);vec2 grid=abs(fract(p*10.+.5)-.5);c+=vec3(.025,.04,.055)*(1.-smoothstep(.015,.015+aa*10.,min(grid.x,grid.y)));float t=uTime*.5;
 if(q.x>=0.&&q.x<=delta&&q.y>=0.&&q.y<=1.){
 for(int i=0;i<7;i++){float k=float(i);if(q.x<2.||i==6||side<aa*3.){float ix=floor(q.x);vec2 f=vec2(fract(q.x),q.y);float border=min(min(f.x,1.-f.x),min(f.y,1.-f.y));float edge=smoothstep(aa/side,aa*2./side,border);vec3 ink=mix(vec3(.09,.39,.46),vec3(.85,.49,.17),mod(k+ix,2.));float rad=length(f-vec2(ix>.5?1.:0.,0.));float rings=mix(.5,.5+.5*cos(rad*18.-t),1.-smoothstep(.035,.12,aa/side));float pulse=.7+.3*sin(t-k*.8);float arc=1.-smoothstep(.012,.012+aa/side,abs(rad-.73));float bevel=smoothstep(0.,.035,border);float detail=1.-smoothstep(.015,.07,aa/side);float grain=mix(.5,noise2(f*95.),detail);vec3 tile=ink*(.56+.26*rings+.18*pulse)*(.83+.17*grain);tile+=vec3(.25,.20,.09)*arc;tile*=.7+.3*bevel;c=mix(vec3(.035,.06,.075),tile,edge);break;}
 q=vec2(q.y,(delta-q.x))/(delta-2.);side*=delta-2.;}
 }
 float frame=max(abs(frameP.x-1.20710678)-1.225,abs(frameP.y-.5)-.518);c+=vec3(.27,.21,.11)*exp(-abs(frame)*180.);color=vec4(clamp(c,0.,1.),1.);
}
