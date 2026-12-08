// Split-Flap Relay — Pass 3: a polished relay board with weighted flap motion and warm machined detail.
float sfBox(vec2 p,vec2 b,float r){
 vec2 q=abs(p)-b+vec2(r);
 return length(max(q,0.))+min(max(q.x,q.y),0.)-r;
}
float sfBar(vec2 p,vec2 center,vec2 halfSize,float radius){
 float d=sfBox(p-center,halfSize,radius),aa=max(fwidth(d),.0011);
 return 1.-smoothstep(-aa,aa,d);
}
float sfIs(float n,float v){return 1.-step(.5,abs(n-v));}
float sfDigit(vec2 p,float n,out float tracks){
 float a=1.-max(sfIs(n,1.),sfIs(n,4.));
 float b=1.-max(sfIs(n,5.),sfIs(n,6.));
 float c=1.-sfIs(n,2.);
 float d=a*(1.-sfIs(n,7.));
 float e=(1.-step(.5,mod(n,2.)))*(1.-sfIs(n,4.));
 float f=1.-max(max(sfIs(n,1.),sfIs(n,2.)),max(sfIs(n,3.),sfIs(n,7.)));
 float g=1.-max(sfIs(n,0.),max(sfIs(n,1.),sfIs(n,7.)));
 float A=sfBar(p,vec2(0.,.305),vec2(.192,.029),.022);
 float B=sfBar(p,vec2(.211,.155),vec2(.029,.125),.022);
 float C=sfBar(p,vec2(.211,-.155),vec2(.029,.125),.022);
 float D=sfBar(p,vec2(0.,-.305),vec2(.192,.029),.022);
 float E=sfBar(p,vec2(-.211,-.155),vec2(.029,.125),.022);
 float F=sfBar(p,vec2(-.211,.155),vec2(.029,.125),.022);
 float G=sfBar(p,vec2(0.,0.),vec2(.192,.029),.022);
 tracks=max(max(max(A,B),max(C,D)),max(max(E,F),G));
 return max(max(max(A*a,B*b),max(C*c,D*d)),max(max(E*e,F*f),G*g));
}
float sfCircle(vec2 p,float radius,float blur){
 float d=length(p)-radius;
 return 1.-smoothstep(-blur,blur,d);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);
 float aspect=uResolution.x/max(uResolution.y,1.);
 vec2 screenHalf=vec2(max(aspect,1.),max(1./aspect,1.));
 float cellSize=.42;
 float longCells=floor((2.*max(screenHalf.x,screenHalf.y)*.86)/cellSize);
 float cols=aspect>=1.?longCells:4.;
 float rows=aspect>=1.?4.:longCells;
 vec2 gridSize=vec2(cols,rows),boardHalf=.5*cellSize*gridSize;
 float outerD=sfBox(p,boardHalf+vec2(.112),.118);
 float innerD=sfBox(p,boardHalf+vec2(.076),.088);
 float outer=1.-smoothstep(-.008,.013,outerD);
 float inner=1.-smoothstep(-.008,.013,innerD);
 float frame=max(outer-inner,0.);
 float board=1.-smoothstep(-.006,.010,sfBox(p,boardHalf+vec2(.036),.048));
 float quality=clamp(uQuality,0.,1.);
 float grain=noise2(vec2(p.x*mix(36.,74.,quality),p.y*8.))-.5;
 vec3 bg=vec3(.003,.006,.011)+vec3(.012,.015,.019)*exp(-dot(p,p)*.24);
 if(outerD>.035){color=vec4(bg,1.);return;}
 vec3 metal=vec3(.045,.057,.066)*(1.+.15*p.y)+vec3(.010,.012,.014)*grain;
 vec3 c=mix(bg,metal,outer);
 c=mix(c,vec3(.007,.011,.016),board);
 float outerBevel=exp(-abs(outerD)*105.);
 float innerBevel=exp(-abs(innerD)*125.);
 c+=vec3(.24,.28,.30)*outerBevel*.22;
 c+=vec3(.40,.25,.12)*innerBevel*.22;
 c=mix(c,vec3(.062,.043,.026),frame*.52);
 float trim=exp(-abs(innerD+.010)*190.)*outer;
 c+=vec3(.58,.36,.16)*trim*.52;
 float lowerRail=exp(-abs(p.y+boardHalf.y+.092)*180.)*step(abs(p.x),boardHalf.x+.06);
 c+=vec3(.23,.15,.075)*lowerRail*.15;
 vec2 q=p/cellSize+.5*gridSize;
 vec2 id=floor(q),f=fract(q)-.5;
 float inside=step(0.,q.x)*step(q.x,cols)*step(0.,q.y)*step(q.y,rows);
 float bodyD=sfBox(f,vec2(.478),.038);
 float faceD=sfBox(f,vec2(.438),.026);
 float tileBody=1.-smoothstep(-.004,.010,bodyD);
 float tileFace=1.-smoothstep(-.004,.010,faceD);
 float tileRim=max(tileBody-tileFace,0.)*inside;
 float tileGrain=noise2(id*8.7+vec2(f.x*21.,f.y*55.))-.5;
 vec3 housing=vec3(.039,.051,.059)*(1.+.13*f.y)+vec3(.008,.009,.010)*tileGrain;
 c=mix(c,housing,tileBody*inside);
 vec3 inset=vec3(.020,.029,.035)*(1.+.12*f.y)+vec3(.004,.006,.008)*tileGrain;
 c=mix(c,inset,tileFace*inside);
 float topEdge=exp(-abs(f.y-.438)*112.)*tileBody;
 float leftEdge=exp(-abs(f.x+.438)*112.)*tileBody;
 float bottomEdge=exp(-abs(f.y+.438)*112.)*tileBody;
 c+=vec3(.28,.31,.32)*(topEdge*.20+leftEdge*.13)*inside;
 c+=vec3(.007,.010,.013)*bottomEdge*inside;
 c+=vec3(.10,.067,.032)*tileRim*.58;
 float phase=uTime*.49+id.x*.155+id.y*.118+.055*sin(id.y*.72+id.x*.19+uTime*.12);
 float k=fract(phase),n=mod(floor(phase)+floor(h2(id+vec2(cols,rows))*10.),10.),next=mod(n+1.,10.);
 float topProgress=smoothstep(.345,.655,k);
 float bottomProgress=smoothstep(.565,.875,k);
 float progress=mix(bottomProgress,topProgress,step(0.,f.y));
 float angle=PI*progress,cosine=cos(angle),sine=sin(angle);
 float scale=max(abs(cosine),.042);
 float flap=1.-smoothstep(.408*scale,.408*scale+.012,abs(f.y));
 float faceSide=step(0.,cosine),shown=mix(next,n,faceSide);
 float depth=.035*sine*abs(f.y);
 vec2 local=vec2(f.x/(1.+.13*depth),f.y/scale);
 float tracks=0.;
 float glyph=sfDigit(local,shown,tracks)*flap*tileFace*inside;
 vec3 front=vec3(.050,.064,.070)*(1.+.12*f.y);
 vec3 reverse=vec3(.025,.034,.041)*(1.-.10*f.y);
 vec3 flapSurface=mix(reverse,front,faceSide);
 vec3 normal=normalize(vec3(0.,-sine*(faceSide*2.-1.),abs(cosine)));
 vec3 light=normalize(vec3(-.48,.72,.96));
 vec3 view=vec3(0.,0.,1.);
 float diffuse=.50+.50*max(dot(normal,light),0.);
 vec3 halfVector=normalize(light+view);
 float spec=pow(max(dot(normal,halfVector),0.),mix(24.,54.,quality));
 float faceReflect=pow(max(0.,1.-abs(f.x*.72+f.y*.18)),8.)*.035;
 c=mix(c,flapSurface,tileFace*flap*inside);
 c=mix(c,vec3(.17,.135,.078),tracks*flap*tileFace*inside*.62);
 vec3 amber=mix(vec3(1.0,.78,.43),vec3(.88,.53,.23),1.-faceSide*.22);
 c=mix(c,amber*(diffuse+.12)+vec3(.16,.10,.04)*spec,glyph);
 c+=amber*glyph*(.08+.08*spec);
 c+=vec3(.12,.09,.05)*faceReflect*flap*tileFace*inside;
 float edgeY=.408*scale;
 float movingEdge=exp(-abs(abs(f.y)-edgeY)*145.)*sine*flap*inside;
 c+=vec3(.43,.27,.12)*movingEdge*.72;
 float castShadow=exp(-abs(abs(f.y)-(edgeY+.014*sine))*95.)*sine*inside;
 c*=1.-castShadow*.20;
 float seam=exp(-abs(f.y)*205.)*tileFace*inside;
 c*=1.-.24*seam;
 c+=vec3(.22,.16,.085)*exp(-abs(f.y-.010)*180.)*flap*inside*.25;
 float pinL=sfCircle(f-vec2(-.405,0.),.012,.0035);
 float pinR=sfCircle(f-vec2(.405,0.),.012,.0035);
 float pin=(pinL+pinR)*tileFace*inside;
 c=mix(c,vec3(.014,.019,.023),pin*.74);
 c+=vec3(.42,.31,.18)*(exp(-abs(length(f-vec2(-.405,0.))-.012)*190.)+exp(-abs(length(f-vec2(.405,0.))-.012)*190.))*tileFace*inside*.18;
 // Four status lamps and engraved index marks identify the relay enclosure.
 for(int i=0;i<4;i++){
   float x=(float(i)-1.5)*.075;
   float lamp=sfCircle(p-vec2(x,boardHalf.y+.057),.010,.0028);
   float blink=.32+.68*step(.16,fract(uTime*.16+float(i)*.21));
   vec3 lampColor=i==0?vec3(.18,.62,.38):(i==3?vec3(.75,.22,.12):vec3(1.0,.50,.16));
   c+=lampColor*lamp*blink*.88;
 }
 for(int i=0;i<7;i++){
   float x=(float(i)-3.)*.145;
   float tick=1.-smoothstep(.0015,.0045,sfBox(p-vec2(x,boardHalf.y+.087),vec2(.002,.010),.001));
   c+=vec3(.38,.27,.15)*tick*.42;
 }
 for(int i=0;i<4;i++){
   float y=(float(i)-1.5)*.15;
   float tickL=1.-smoothstep(.0015,.0045,sfBox(p-vec2(-boardHalf.x-.086,y),vec2(.010,.002),.001));
   float tickR=1.-smoothstep(.0015,.0045,sfBox(p-vec2(boardHalf.x+.086,y),vec2(.010,.002),.001));
   c+=vec3(.30,.22,.13)*max(tickL,tickR)*.34;
 }
 float corner=0.;
 for(int i=0;i<4;i++){
   vec2 s=vec2((i==0||i==2)?-1.:1.,(i<2)?-1.:1.);
   corner=max(corner,sfCircle(p-s*(boardHalf+vec2(.056)),.018,.0035));
 }
 c=mix(c,vec3(.15,.18,.20),corner*.82);
 c+=vec3(.48,.35,.20)*exp(-abs(length(p-vec2(boardHalf.x+.056,boardHalf.y+.056))-.018)*135.)*.10;
 float vignette=1.-.27*smoothstep(.55,2.25,length(p));
 float glow=exp(-abs(outerD)*22.)*outer;
 c+=vec3(.14,.075,.028)*glow*.11;
 color=vec4(clamp(c*vignette,0.,1.),1.);
}
