// Nested brass gimbals turn around their supported axes.
mat3 goX(float a){float c=cos(a),s=sin(a);return mat3(1,0,0,0,c,s,0,-s,c);}
mat3 goY(float a){float c=cos(a),s=sin(a);return mat3(c,0,-s,0,1,0,s,0,c);}
mat3 goZ(float a){float c=cos(a),s=sin(a);return mat3(c,s,0,-s,c,0,0,0,1);}
float goRod(vec3 p,vec3 a,vec3 b,float r){vec3 v=b-a;return length(p-a-v*sat(dot(p-a,v)/dot(v,v)))-r;}
void goMin(inout vec2 d,float b,float id){if(b<d.x)d=vec2(b,id);}
vec2 goMap(vec3 p,float t){
 vec3 a=goX(.83)*goY(.18)*p;vec2 d=vec2(sdTorus(a,vec2(.89,.056)),1.);
 vec3 b=goX(.35+t*.33)*a;goMin(d,sdTorus(b,vec2(.66,.048)),2.);
 vec3 c=goZ(-.6+t*.48)*b;goMin(d,sdTorus(c,vec2(.45,.050)),3.);
 for(int j=0;j<2;j++){float s=float(j)*2.-1.;goMin(d,goRod(a,vec3(s*.64,0,0),vec3(s*.91,0,0),.045),1.);goMin(d,goRod(b,vec3(0,0,s*.43),vec3(0,0,s*.68),.042),2.);goMin(d,goRod(c,vec3(.24*s,0,0),vec3(.45*s,0,0),.035),3.);}
 float r=length(c);goMin(d,r-.25,4.);return d;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 ro=vec3(0.,0.,3.7),rd=normalize(vec3(p*.62,-2.));float t=uTime;float travel=0.,id=0.;vec3 pos=ro;
 int steps=uQuality>.5?80:56;
 for(int i=0;i<80;i++){if(i>=steps)break;pos=ro+rd*travel;vec2 d=goMap(pos,t);if(d.x<.0016){id=d.y;break;}travel+=d.x;if(travel>6.)break;}
 float r=length(p),ang=atan(p.y,p.x+1e-7);float ticks=(1.-smoothstep(.02,.065,abs(sin(ang*24.))))*smoothstep(.91,.94,r)*(1.-smoothstep(.98,1.,r));ticks+=.28*(1.-smoothstep(.002,.006,abs(r-.96)));
 vec3 col=vec3(.005,.009,.018)+vec3(.025,.041,.064)*exp(-2.*dot(p,p))+ticks*vec3(.035,.05,.065);
 if(id>0.){vec2 e=vec2(.002,0);vec3 n=normalize(vec3(goMap(pos+e.xyy,t).x-goMap(pos-e.xyy,t).x,goMap(pos+e.yxy,t).x-goMap(pos-e.yxy,t).x,goMap(pos+e.yyx,t).x-goMap(pos-e.yyx,t).x));vec3 base=id==1.?vec3(.60,.30,.10):id==2.?vec3(.36,.44,.54):id==3.?vec3(.72,.45,.15):vec3(.025,.16,.42);
 vec3 outer=goX(.83)*goY(.18)*pos;vec3 middle=goX(.35+t*.33)*outer;vec3 inner=goZ(-.6+t*.48)*middle;
 if(id==1.){float aa=atan(outer.z,outer.x+1e-7);float engrave=1.-smoothstep(.06,.20,abs(sin(aa*24.)));base*=1.-.35*engrave*smoothstep(.008,.035,outer.y);}
 if(id==4.){float band=exp(-pow(abs(inner.y)/.026,2.));base=mix(base,vec3(.32,.46,.50),band*.80);base*=.85+.15*cos(atan(inner.z,inner.x+1e-7)*12.+t*2.);}
 col=studio(base,id==4.?.25:.8,id==4.?.19:.28,n,-rd);}
 color=vec4(tone(col),1.);
}
