vec4 roadRead(ivec2 cell){int w=int(uStateResolution.x);return texelFetch(uState,ivec2((cell.x+w)%w,cell.y),0);}
int roadSpeed(ivec2 cell){int w=int(uStateResolution.x);cell.x=(cell.x+w)%w;vec4 car=roadRead(cell);if(car.r<.5)return -1;int v=min(4,int(floor(car.g+.5))+1);for(int k=1;k<=4;k++){if(roadRead(cell+ivec2(k,0)).r>.5){v=min(v,k-1);break;}}if(v>0&&h2(vec2(cell)+vec2(float(uStep%4096)*.71,23.))<.22)v--;return v;}
vec4 stepState(vec2 uv){ivec2 cell=ivec2(floor(uv*uStateResolution));int lane=cell.y;if(lane>=8)return vec4(0.);if(uStep==0){float density=.065+.047*float(lane);return vec4(step(h2(vec2(cell)),density),2.,0.,1.);}for(int k=0;k<=4;k++){int v=roadSpeed(cell-ivec2(k,0));if(v==k)return vec4(1.,float(v),0.,1.);}return vec4(0.);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p),a=fract(atan(p.y,p.x+1e-6)/(2.*PI)+1.);float l=floor((r-.29)/.077);float center=.29+(l+.5)*.077;float v=step(0.,l)*step(l,7.);float radial=abs(r-center);float lane=1.-smoothstep(.028,.035,radial);
 vec4 car=roadRead(ivec2(int(floor(a*uStateResolution.x)),int(clamp(l,0.,7.))));float speed=car.g/4.;vec3 hue=mix(vec3(1.,.16,.055),vec3(1.,.67,.12),smoothstep(0.,.6,speed));hue=mix(hue,vec3(.12,.86,1.),smoothstep(.45,1.,speed));
 vec3 c=vec3(.006,.014,.024)+v*lane*vec3(.026,.045,.058);float cell=fract(a*uStateResolution.x);float pix=clamp(fwidth(a*uStateResolution.x),.04,.48);float angular=max(0.,abs(cell-.5)-.25)*.20;float rounded=length(vec2(angular,radial));float body=1.-smoothstep(.018,.026,rounded);c+=hue*car.r*body*v;float lamp=(1.-smoothstep(.010,.023,radial))*smoothstep(.56,.8,cell)*(1.-smoothstep(.89,.98,cell));c+=hue*.28*car.r*lamp*v;
 float roadEdge=(1.-smoothstep(.002,.006,abs(radial-.034)))*v;c+=roadEdge*vec3(.055,.09,.12);
 float outer=1.-smoothstep(.002,.007,abs(r-.945));float inner=1.-smoothstep(.002,.007,abs(r-.245));c+=(outer+inner)*vec3(.09,.17,.20);
 float ticks=(1.-smoothstep(.06,.15,abs(sin(a*PI*48.))))*smoothstep(.947,.952,r)*(1.-smoothstep(.97,.977,r));c+=ticks*vec3(.10,.21,.25);
 float hub=1.-smoothstep(.222,.234,r);c=mix(c,vec3(.014,.025,.037),hub);
 for(int i=0;i<5;i++){float k=float(i)/4.;vec3 legend=mix(vec3(1.,.16,.055),vec3(1.,.67,.12),smoothstep(0.,.6,k));legend=mix(legend,vec3(.12,.86,1.),smoothstep(.45,1.,k));vec2 b=p-vec2((float(i)-2.)*.064,-.035);float m=1.-smoothstep(.017,.022,length(b));c=mix(c,legend,m);float bar=(1.-smoothstep(.008,.012,abs(b.x)))*step(.047,b.y)*step(b.y,.047+.02+float(i)*.022);c=mix(c,legend*.65,bar);}
 color=vec4(clamp(c,0.,1.),1.);
}
