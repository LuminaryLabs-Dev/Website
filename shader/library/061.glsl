// Phosphor Relay — synthetic analog traces, approximate glow and scanlines.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime;vec3 c=vec3(.008,.020,.020);float grid=min(abs(fract(p.x*5.+.5)-.5),abs(fract(p.y*5.+.5)-.5));c+=vec3(.035,.11,.09)*(1.-smoothstep(.018,.018+fwidth(grid),grid));
 for(int i=0;i<3;i++){float k=float(i);float x=p.x*6.+k*2.-t*(.65+k*.17);float wave=i==0?sin(x):i==1?tanh(3.*sin(x)):(2.*abs(fract(x/6.283185)-.5)-.5)*2.;float y=(k-1.)*.48+.15*wave+.018*sin(p.x*21.+t+k);float d=abs(p.y-y)/sqrt(1.+(dFdx(y)/max(.00001,dFdx(p.x)))*(dFdx(y)/max(.00001,dFdx(p.x))));vec3 hue=mix(vec3(.16,.96,.55),vec3(.95,.56,.18),k/2.);float head=.7*sin(t*.35);float beam=exp(-abs(p.x-head)*8.);c+=hue*((.65+.45*beam)*exp(-d*140.)+.21*exp(-d*24.));}
 float scan=.88+.12*cos(floor(pixel.y)*PI);float head=.7*sin(t*.35);c+=vec3(.04,.12,.07)*exp(-abs(p.x-head)*60.);c*=.7+.3*exp(-dot(p,p)*.16);c+=vec3(.018,.045,.034)*exp(-dot(p,p)*.24);color=vec4(clamp(c*scan,0.,1.),1.);
}
