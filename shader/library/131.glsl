// Velvet Theatre — sculpted crimson velvet, gilt braid and a warm stage reveal.
float theatreEdge(float y,float t,float aspect){
 float fit=mix(.305,.415,smoothstep(.55,1.65,aspect));
 return fit+.052*sin(t*.20-.35)+.022*sin(y*2.35+t*.14);
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime;float aspect=uResolution.x/uResolution.y;
 float yExtent=uResolution.y/min(uResolution.x,uResolution.y);
 vec2 q=vec2(p.x,p.y/yExtent);float x=abs(p.x);
 float edge=theatreEdge(q.y,t,aspect);float aa=1.25/min(uResolution.x,uResolution.y);
 vec3 c=vec3(.0035,.004,.012);
 float recess=max(0.,1.-p.x*p.x*1.8-(q.y+.08)*(q.y+.08)*2.0);recess*=recess;
 c+=recess*vec3(.10,.041,.017);
 float portalX=max(.10,edge-.072);
 float pillar=(1.-smoothstep(.012,.038,abs(x-portalX)))*smoothstep(-.50,.68,q.y);
 c+=pillar*vec3(.13,.052,.014);
 float archY=.86-.15*(x/portalX)*(x/portalX);
 float arch=(1.-smoothstep(.009,.028,abs(q.y-archY)))*step(x,portalX);
 c+=arch*vec3(.23,.098,.022);
 float beamWidth=.07+.32*max(0.,.92-q.y);
 float beam=(1.-smoothstep(beamWidth,beamWidth*1.8,abs(p.x)))*smoothstep(-.58,.72,q.y);
 c+=beam*vec3(.17,.105,.041)*(.92+.08*sin(q.y*8.+t*.12));
 float floorMask=1.-smoothstep(-.565,-.535,q.y);
 vec2 floorUV=vec2(p.x/max(.12,-q.y+.18),1./max(.12,-q.y+.18));
 float plank=1.-smoothstep(.008,.022,abs(fract(floorUV.x*8.)-.5));
 float grain=.5+.5*sin(floorUV.y*52.+floorUV.x*9.);
 vec3 wood=vec3(.042,.017,.007)*(1.+.42*grain);
 wood*=1.-.42*plank;
 float poolLen=length(vec2(p.x/.49,(q.y+.705)/.115));
 float pool=1.-smoothstep(.66,1.12,poolLen);
 wood+=pool*vec3(.29,.145,.050);
 c=mix(c,wood,floorMask);
 float dust=star(vec2(p.x*28.,q.y*31.)+vec2(t*.061,-t*.12));
 c+=dust*beam*vec3(.66,.42,.16)*(1.-floorMask);
 // Analytic curtain displacement; the gradient supplies the velvet fold normals.
 float cloth=smoothstep(edge-aa,edge+aa,x);
 float lx=x-edge;
 float warp=sin(q.y*2.35+t*.14);
 float phase=lx*30.0+.74*warp+.12*sin(q.y*5.7-t*.22);
 float fold=sin(phase),foldCos=cos(phase);
 float fineFold=sin(phase*2.0);
 float hx=30.0*.050*foldCos;
 float hy=.050*foldCos*(.74*2.35*cos(q.y*2.35+t*.14)-.12*5.7*sin(q.y*5.7-t*.22));
 vec3 n=normalize(vec3(-sign(p.x)*hx,-hy,1.));
 vec3 l=normalize(vec3(-.56,.78,.78));vec3 v=vec3(0.,0.,1.);
 float ndl=max(0.,dot(n,l)),ndv=max(.035,dot(n,v));
 float grazing=1.-ndv;grazing*=grazing;
 float retro=max(0.,dot(reflect(-l,n),v));retro*=retro;retro*=retro;
 float ridge=.5+.5*fold;
 float sculpt=.025+.975*ridge*ridge;
 float velvetLight=.18+.78*ndl+.34*grazing*(.25+.75*ndl);
 float weave=1.;
 if(uQuality>.75){float w=noise2(vec2(lx*205.,q.y*158.));weave=.94+.12*w;}
 vec3 velvet=mix(vec3(.005,.0004,.0025),vec3(.49,.006,.043),sculpt);
 velvet*=velvetLight*weave;
 velvet+=vec3(.15,.012,.041)*grazing+vec3(.12,.020,.041)*retro;
 velvet+=vec3(.025,.0025,.010)*max(0.,fineFold)*(.55+.45*ndl);
 c=mix(c,velvet,cloth);
 // Woven gold valance and raised inner-edge piping.
 float valanceY=.842+.032*cos(p.x*2.55+t*.04);
 float band=(1.-smoothstep(.012,.031,abs(q.y-valanceY)))*cloth;
 float thread=.5+.5*sin(p.x*132.+q.y*18.);
 float diamond=.5+.5*sin(p.x*74.+q.y*52.);
 vec3 gold=vec3(.28,.116,.022)+vec3(.22,.115,.026)*thread+vec3(.10,.052,.010)*diamond;
 c=mix(c,gold,band);
 float cord=(1.-smoothstep(.005,.014,abs(q.y-valanceY-.026)))*cloth;
 c+=cord*vec3(.14,.057,.012);
 float pipe=(1.-smoothstep(.006,.016,abs(x-edge-.012)))*cloth;
 float bead=(1.-smoothstep(.006,.019,abs(x-edge-.024)))*cloth*(.55+.45*sin(q.y*86.));
 c+=pipe*vec3(.40,.18,.039)*.78+bead*vec3(.23,.10,.020);
 float hem=(1.-smoothstep(.008,.022,abs(q.y+.975)))*cloth;
 c+=hem*vec3(.085,.011,.016);
 color=vec4(tone(c),1.);
}
