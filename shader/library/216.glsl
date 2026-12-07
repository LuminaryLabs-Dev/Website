// A meromorphic map with moving poles and a luminous conformal grid.
vec2 maMul(vec2 a,vec2 b){return vec2(a.x*b.x-a.y*b.y,a.x*b.y+a.y*b.x);}
vec2 maDiv(vec2 a,vec2 b){return maMul(a,vec2(b.x,-b.y))/max(dot(b,b),1e-8);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),z=p*1.05;float t=uTime*.17;
 vec2 a=.54*vec2(cos(t),sin(t)),b=.68*vec2(cos(t+2.3),sin(t+2.3));
 vec2 f=maDiv(maMul(z-a,z+a),maMul(z-b,z+b));f=maMul(f,z-vec2(.12,.25));
 float arg=atan(f.y,f.x+1e-9),m=log(max(length(f),.00001));
 vec3 hue=.48+.32*cos(arg+vec3(.20,2.3,4.4));
 float bands=abs(sin(m*3.)),spokes=abs(sin(arg*9.));
 float aa=max(.035,fwidth(bands)),ab=max(.035,fwidth(spokes));
 float grid=max((1.-smoothstep(.035,.035+aa,bands))*(1.-smoothstep(.35,.9,aa)),(1.-smoothstep(.035,.035+ab,spokes))*(1.-smoothstep(.35,.9,ab)));
 float major=(1.-smoothstep(.035,.10+fwidth(m),abs(sin(m))))*(1.-smoothstep(.18,.65,fwidth(m)));
 vec3 c=hue*(.58+.30*cos(m*2.));c+=.045*hue*exp(-abs(m)*.65);c=mix(c,vec3(.94,.92,.79),grid*.50);c=mix(c,vec3(.98,.87,.65),major*.35);
 c*=.95-.30*sat(length(p)*.28);color=vec4(clamp(c,0.,1.),1.);
}
