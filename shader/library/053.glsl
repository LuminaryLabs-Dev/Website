float paperTree(vec2 p,float h){
 float d=max(abs(p.x)-h*.035,max(-p.y,p.y-h*.50));
 for(int j=0;j<3;j++){float k=float(j),y=p.y-h*(.12+.21*k),height=h*(.55-.04*k),w=h*(.23-.047*k);
 d=min(d,max(max(abs(p.x)-w*(1.-y/height),-y),y-height));}return d;
}
float paperHill(float x,float k){return -.09-k*.19+.20*sin(x*(1.35+k*.22)+k*2.)+.075*sin(x*(3.4+k*.6)-k);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime*.12,aa=2./min(uResolution.x,uResolution.y);
 vec3 c=mix(vec3(.98,.73,.49),vec3(.12,.31,.43),smoothstep(-.55,1.,p.y));
 vec2 sun=p-vec2(.31+.12*sin(t),.43+.04*cos(t));c=mix(c,vec3(1.,.90,.64),1.-smoothstep(.25-aa,.25+aa,length(sun)));
 float cloud=abs(p.y-.70-.04*sin(p.x*2.+t));c=mix(c,vec3(.90,.77,.63),.28*exp(-cloud*45.)*smoothstep(.44,.78,noise2(vec2(p.x*1.7-t*.2,2.))));
 for(int i=0;i<5;i++){float k=float(i),x=p.x+.085*k*sin(t),d=p.y-paperHill(x,k);
 if(i>0){float spacing=.43-.045*k;float id=floor(x/spacing+.5);
 for(int j=-1;j<=1;j++){float z=id+float(j),cx=(z+.38*(h2(vec2(z,k))-.5))*spacing;
 float by=paperHill(cx,k),h=(.20+.20*h2(vec2(z+21.,k)))*(.5+.22*k);
 d=min(d,paperTree(vec2(x-cx,p.y-by+.022),h));}}
 vec3 paper=mix(vec3(.65,.70,.57),vec3(.04,.14,.17),k/4.);
 c=mix(c,c*.65,1.-smoothstep(0.,.036,d-.009));c=mix(c,paper,1.-smoothstep(-aa,aa,d));
 c+=vec3(.10,.085,.055)*exp(-abs(d)*130.)*.35;}
 c*=.96+.08*noise2(pixel*.65);color=vec4(clamp(c,0.,1.),1.);
}
