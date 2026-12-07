// Braille Type Plate: raised six-dot cells encode LUMINARY in uncontracted English Braille.
#define PASS 3
int letter(int i){int m[8]=int[8](7,37,13,10,29,1,23,61);return m[i];}
float emboss(vec2 p,int mask){float z=0.;for(int j=0;j<6;j++){if((mask&(1<<j))==0)continue;vec2 d=p-vec2(j<3?-.18:.18,.30-float(j%3)*.30);float rr=dot(d,d)/(PASS==1?.0144:.0196);z=max(z,.17*sqrt(max(0.,1.-rr)));}return z;}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);vec2 q=rot(.11)*p*vec2(PASS==1?4.5:3.9,PASS==1?4.2:2.8);q.x+=.09*sin(uTime*.16);vec2 id=floor(q),f=fract(q)-.5;int i=int(mod(id.x,8.));int mask=letter(i);float h=emboss(f,mask);float eps=.006;float dx=(emboss(f+vec2(eps,0),mask)-emboss(f-vec2(eps,0),mask))/(2.*eps);float dy=(emboss(f+vec2(0,eps),mask)-emboss(f-vec2(0,eps),mask))/(2.*eps);vec3 n=normalize(vec3(-dx,-dy,1.));vec3 l=normalize(vec3(.7*cos(uTime*.3),.75,.65));float brush=noise2(q*vec2(13.,120.));vec3 base=PASS==1?vec3(.45,.40,.31):vec3(.54,.36,.17);base*=.86+.14*brush;float metal=.78;float rough=PASS==1?.48:.35;vec3 col=brdf(base,metal,rough,n,vec3(0,0,1),l,vec3(4.7,3.4,2.2))+studio(base,metal,rough,n,vec3(0,0,1))*.48+base*.11;
 if(PASS>=2){float rim=0.;for(int j=0;j<6;j++){if((mask&(1<<j))==0)continue;float r=length(f-vec2(j<3?-.18:.18,.30-float(j%3)*.30));rim=max(rim,exp(-abs(r-.13)*45.));}col*=1.-.3*rim*(1.-smoothstep(.005,.05,h));float frame=abs(f.y)-.44;col+=vec3(.12,.075,.025)*exp(-abs(frame)*120.)*.4;}
 if(PASS>=3){col*=.84+.16*noise2(q*84.);float patina=fb(q*.35);col=mix(col,col*vec3(.48,.79,.80),.32*smoothstep(.35,.77,patina));col+=vec3(.15,.105,.045)*smoothstep(.08,.13,h);float groove=exp(-abs(abs(f.y)-.445)*115.);col*=1.-.2*groove;}
 col*=.55+.45*exp(-dot(p,p)*.25);color=vec4(tone(col),1.);
}
