// Meromorphic Atlas — Pass 3: residue-coded singularities and efficient conformal contours.
// f(z) = exp(.18 + .32i) * Π(z - zero) / Π(z - pole), with simple moving poles.
vec2 maMul(vec2 a,vec2 b){return vec2(a.x*b.x-a.y*b.y,a.x*b.y+a.y*b.x);}
vec2 maDiv(vec2 a,vec2 b){return maMul(a,vec2(b.x,-b.y))/max(dot(b,b),1e-6);}
vec2 maInv(vec2 z){return vec2(z.x,-z.y)/max(dot(z,z),1e-6);}
float maContour(float x,float frequency,float width){float u=x*frequency;float d=abs(fract(u)-.5);float aa=max(fwidth(u),.0008);return 1.-smoothstep(width*aa,(width+1.45)*aa,d);}
float maRing(float r,float target,float width){float aa=max(fwidth(r),.0008);return 1.-smoothstep(width*aa,(width+1.75)*aa,abs(r-target));}
float maZero(vec2 q){float d=length(q),aa=max(fwidth(d),.0008);float ring=1.-smoothstep(.003+aa,.003+2.0*aa,abs(d-.030));float core=1.-smoothstep(.006,.006+aa,d);float cross=1.-smoothstep(.002,.002+aa,min(abs(q.x),abs(q.y)));return max(ring,max(core*.75,cross*step(max(abs(q.x),abs(q.y)),.024)*.34));}
float maPole(vec2 q,float radius,float orientation){vec2 r=vec2(cos(orientation)*q.x-sin(orientation)*q.y,sin(orientation)*q.x+cos(orientation)*q.y);float d=abs(r.x)+abs(r.y),aa=max(fwidth(d),.0008);float diamond=1.-smoothstep(.003+aa,.003+1.95*aa,abs(d-.044));float core=1.-smoothstep(.000025,.000025+fwidth(radius*radius),radius*radius);return max(diamond,core*.86);}
vec2 maResidue(vec2 pole,vec2 otherA,vec2 otherB,vec2 a,vec2 b,vec2 c,vec2 d){vec2 n=maMul(maMul(pole-a,pole-b),maMul(pole-c,pole-d));vec2 q=maMul(pole-otherA,pole-otherB);return maMul(maDiv(n,q),vec2(1.1971,.3952));}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),z=p;float t=uTime*.135;
 vec2 z0=.14*vec2(cos(.85*t+.10),sin(.85*t+.10));
 vec2 z1=.28*vec2(cos(-.67*t+2.20),sin(-.67*t+2.20));
 vec2 z2=.42*vec2(cos(.51*t+4.10),sin(.51*t+4.10));
 vec2 z3=.56*vec2(cos(-.38*t+5.40),sin(-.38*t+5.40));
 vec2 p0=.68*vec2(cos(.31*t+.45),sin(.31*t+.45));
 vec2 p1=.80*vec2(cos(-.23*t+2.55),sin(-.23*t+2.55));
 vec2 p2=.92*vec2(cos(.17*t+4.62),sin(.17*t+4.62));
 vec2 d0=z-z0,d1=z-z1,d2=z-z2,d3=z-z3;
 vec2 e0=z-p0,e1=z-p1,e2=z-p2;
 float q0=max(dot(d0,d0),1e-10),q1=max(dot(d1,d1),1e-10),q2=max(dot(d2,d2),1e-10),q3=max(dot(d3,d3),1e-10);
 float v0=max(dot(e0,e0),1e-10),v1=max(dot(e1,e1),1e-10),v2=max(dot(e2,e2),1e-10);
 float r0=sqrt(q0),r1=sqrt(q1),r2=sqrt(q2),r3=sqrt(q3);
 float s0=sqrt(v0),s1=sqrt(v1),s2=sqrt(v2);
 float logM=.5*(log(q0)+log(q1)+log(q2)+log(q3)-log(v0)-log(v1)-log(v2))+.18;
 // Add principal arguments of the four zeros and subtract those of the three poles.
 float phase=atan(d0.y,d0.x)+atan(d1.y,d1.x)+atan(d2.y,d2.x)+atan(d3.y,d3.x)
             -atan(e0.y,e0.x)-atan(e1.y,e1.x)-atan(e2.y,e2.x)+.32;
 float phaseUnit=phase/6.2831853,magUnit=logM/0.69314718;
 vec3 spectral=.5+.5*cos(phase+vec3(.12,2.20,4.28));
 float magnitudeValue=.5+.5*cos(logM*1.42+.24);
 float envelope=.60+.40*exp(-abs(logM)*.22);
 vec3 c=mix(vec3(.007,.013,.031),spectral*(.23+.60*magnitudeValue),.93)*envelope;
 float detail=clamp(uQuality,0.,1.);
 float phaseFine=maContour(phaseUnit,mix(10.,14.,detail),.052);
 float phaseMajor=maContour(phaseUnit,mix(3.,4.,detail),.040);
 float magFine=maContour(magUnit,mix(.85,1.15,detail),.052);
 float magMajor=maContour(magUnit,mix(.22,.29,detail),.040);
 c=mix(c,vec3(.54,.79,.92),phaseFine*.17);
 c=mix(c,vec3(.95,.73,.49),magFine*.19);
 c=mix(c,vec3(.94,.91,.82),max(phaseMajor,magMajor)*.35);
 // Critical points satisfy f'(z)=0; show their neighborhoods as restrained violet glints.
 if(detail>.5&&dot(z,z)<.5184){vec2 L=maInv(d0)+maInv(d1)+maInv(d2)+maInv(d3)-maInv(e0)-maInv(e1)-maInv(e2);float localScale=length(L);c*=.96+.04*smoothstep(0.,1.4,localScale);}
 // Residues are evaluated only in the local pole neighborhoods where they affect the display.
 float pole0=0.,pole1=0.,pole2=0.;
 vec3 poleTint0=vec3(1.0,.70,.40),poleTint1=vec3(1.0,.70,.40),poleTint2=vec3(1.0,.70,.40);
 if(s0<.09){vec2 res=maResidue(p0,p1,p2,z0,z1,z2,z3);float strength=log(1.+length(res));float hue=atan(res.y,res.x);poleTint0=.5+.5*cos(hue+vec3(.1,2.2,4.3));pole0=maPole(e0,s0,hue);c+=poleTint0*exp(-s0*14.)*strength*.28;}
 if(s1<.09){vec2 res=maResidue(p1,p0,p2,z0,z1,z2,z3);float strength=log(1.+length(res));float hue=atan(res.y,res.x);poleTint1=.5+.5*cos(hue+vec3(.1,2.2,4.3));pole1=maPole(e1,s1,hue);c+=poleTint1*exp(-s1*14.)*strength*.28;}
 if(s2<.09){vec2 res=maResidue(p2,p0,p1,z0,z1,z2,z3);float strength=log(1.+length(res));float hue=atan(res.y,res.x);poleTint2=.5+.5*cos(hue+vec3(.1,2.2,4.3));pole2=maPole(e2,s2,hue);c+=poleTint2*exp(-s2*14.)*strength*.28;}
 c=mix(c,mix(vec3(1.0,.72,.45),poleTint0,.58),pole0*.86);
 c=mix(c,mix(vec3(1.0,.72,.45),poleTint1,.58),pole1*.86);
 c=mix(c,mix(vec3(1.0,.72,.45),poleTint2,.58),pole2*.86);
 float zeros=max(maZero(d0),max(maZero(d1),max(maZero(d2),maZero(d3))));
 c=mix(c,vec3(.40,.92,1.0),zeros*.86);
 // Two faint registration circles and a soft coordinate cross keep the plane legible.
 float radial=length(z);
 float orbit=max(maRing(radial,.21,.022),maRing(radial,.61,.020));
 c=mix(c,vec3(.18,.31,.45),orbit*.055);
 float axis=max(1.-smoothstep(.0015,.005,abs(z.x)),1.-smoothstep(.0015,.005,abs(z.y)));
 c=mix(c,vec3(.26,.39,.52),axis*.065);
 float vignette=1.-.32*smoothstep(.48,1.62,length(p));
 float pulse=.985+.015*sin(t*1.4);
 c*=vignette*pulse;
 color=vec4(clamp(c,0.,1.),1.);
}
