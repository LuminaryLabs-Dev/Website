float rollNote(float lane,float row){float r=mod(row,32.);float melody=mod(floor(r*.5)+floor(r/8.)*3.,10.)+3.;float chord=mod(floor(r/8.)*3.,7.)+1.;return max(1.-step(.1,abs(lane-melody)),(1.-step(.1,mod(r,4.)))*max(1.-step(.1,abs(lane-chord)),1.-step(.1,abs(lane-chord-7.))));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float beats=uTime*uBpm/60.;vec3 c=vec3(.045,.029,.017)*(.7+.3*noise2(p*35.));float width=.88;
 if(abs(p.x)<width && p.y>-.70 && p.y<.74){
 vec2 q=vec2((p.x/width*.5+.5)*16.,(p.y+.70)*8.-beats*2.);float lane=floor(q.x);float row=floor(q.y);vec2 v=fract(q)-.5;
 float note=rollNote(lane,row);float hole=note*(1.-smoothstep(.005,.025,max(abs(v.x)-.16,abs(v.y)-.29)));
 vec3 paper=vec3(.80,.65,.40)*(.91+.09*noise2(p*100.));paper*=.85+.15*cos(p.x*1.7);paper*=.91+.09*smoothstep(.0,.10,min(p.y+.70,.74-p.y));
 float sprocket=(1.-smoothstep(.10,.20,abs(abs(p.x)-.85)*50.))*(1.-smoothstep(.15,.29,abs(v.y)));hole=max(hole,sprocket);
 c=mix(paper,vec3(.022,.014,.009),hole);c*=.94+.06*smoothstep(.0,.5,abs(v.x));
 float line=exp(-abs(p.y+.43)*100.);c=mix(c,vec3(.99,.54,.10),line*.74);
 }
 for(int i=0;i<2;i++){float y=i==0?.80:-.76;float r=abs(p.y-y)/.065;if(r<1.&&abs(p.x)<.97){float z=sqrt(max(0.,1.-r*r));c=vec3(.57,.30,.085)*(.28+.85*z)+vec3(.28,.22,.11)*pow(z,9.);c*=.72+.28*smoothstep(.0,.06,.97-abs(p.x));c*=.9+.1*cos(180.*p.x);}}
 if(abs(p.x)<width && p.y<-.84 && p.y>-.96){float k=(p.x/width*.5+.5)*16.;float lane=floor(k);float q=.27*8.-beats*2.;float row=floor(q);float hit=rollNote(lane,row)*(1.-smoothstep(.29,.39,abs(fract(q)-.5)));c=mix(vec3(.77,.75,.64),vec3(1.,.52,.09),hit);c*=smoothstep(.018,.045,min(fract(k),1.-fract(k)));}
 color=vec4(c,1.);
}
