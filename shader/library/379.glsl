// Stylized atmospheric backscatter glory, not a Mie solver.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec2 center=vec2(.12*sin(uTime*.18),.07*cos(uTime*.19));vec2 d=p-center;float r=length(d);float t=uTime*.10;
 float cloud=fb(p*3.+vec2(t,-t*.3));float detail=fb(p*10.+vec2(t*.7,2.));vec3 c=mix(vec3(.29,.40,.50),vec3(.86,.88,.88),smoothstep(.23,.75,cloud));c*=.82+.25*detail;
 vec3 ring=vec3(0.);for(int i=0;i<4;i++){float k=float(i);vec3 a=vec3(.34,.30,.26)+k*.17;vec3 x=(vec3(r)-a)/(.030+k*.006);ring+=exp(-x*x)*exp(-k*.7)*vec3(.95,.8,.92);}
 float shadow=exp(-dot(d*vec2(1.2,.85),d*vec2(1.2,.85))*19.);float head=exp(-dot(d-vec2(0.,.075),d-vec2(0.,.075))*175.);vec2 body=d-vec2(0.,-.10);float torso=exp(-dot(body*vec2(1.5,.8),body*vec2(1.5,.8))*37.);c*=1.-.18*shadow-.46*max(head,torso);c+=ring*(.22+.55*smoothstep(.20,.75,cloud));color=vec4(clamp(c,0.,1.),1.);
}
