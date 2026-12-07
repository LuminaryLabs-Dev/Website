// Amber Transit Glass — refractive leaded panes, moving transmitted light and machined bronze.
vec3 atgBacklight(vec2 p,float t){
 vec2 warmPos=vec2(.64*sin(t*.17),.42*cos(t*.13));
 vec2 coolPos=vec2(-.60*cos(t*.11),.31*sin(t*.16));
 float warm=exp(-dot(p-warmPos,p-warmPos)*2.35);
 float cool=exp(-dot(p-coolPos,p-coolPos)*3.65);
 float ribbonY=.13*sin(p.x*2.05+t*.10)+.07;
 float ribbon=exp(-pow((p.y-ribbonY)*18.,2.));
 float sweepX=.76*sin(t*.105+.8);
 float sweep=exp(-pow((p.x-sweepX)*5.5,2.))*exp(-pow((p.y+.17)*2.4,2.));
 float horizon=exp(-pow((p.y+.68)*5.5,2.));
 vec3 c=vec3(.006,.014,.019);
 c+=vec3(1.48,.61,.17)*warm+vec3(.045,.34,.50)*cool;
 c+=vec3(.19,.105,.042)*ribbon+vec3(.86,.43,.14)*sweep+vec3(.055,.085,.105)*horizon;
 return c;
}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float t=uTime;
 vec2 q=rot(.12)*p*4.55;
 q+=.032*vec2(sin(q.y*1.35+.35),cos(q.x*1.58-.25));
 vec2 cell=floor(q),f=fract(q),winner=vec2(0.),nearestSite=vec2(0.);
 float nearest=99.,second=99.;
 for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){
  vec2 o=vec2(float(x),float(y)),id=cell+o;
  vec2 site=o+.18+.64*vec2(h2(id),h2(id+19.));
  float d=length(site-f);
  if(d<nearest){second=nearest;nearest=d;winner=id;nearestSite=site;}else second=min(second,d);
 }
 float edge=.5*(second-nearest),aa=max(.0012,fwidth(edge));
 float seed=h2(winner+vec2(3.7,11.2));
 vec3 tint=seed<.34?vec3(.018,.43,.53):(seed<.70?vec3(.96,.285,.045):(seed<.88?vec3(.55,.105,.035):vec3(1.,.66,.16)));
 float thickness=.30+.58*h2(winner+17.3);
 vec3 absorption=seed<.34?vec3(1.36,.29,.40):(seed<.70?vec3(.22,.54,1.62):(seed<.88?vec3(.62,1.02,1.65):vec3(.34,.70,1.88)));
 vec2 local=f-nearestSite;
 float height=noise2(q*2.05+winner*1.3);
 vec2 bump=vec2(dFdx(height),dFdy(height))*mix(.82,1.,uQuality);
 vec2 refracted=p+bump*.30+local*.0028;
 vec3 transmittance=exp(-absorption*thickness);
 vec3 transmitted=atgBacklight(refracted,t)*transmittance;
 vec3 n=normalize(vec3(-bump*22.,1.));
 vec3 viewDir=vec3(0.,0.,1.);
 vec3 lightDir=normalize(vec3(-.42,.58,.70));
 vec3 halfDir=normalize(lightDir+viewDir);
 float fres=.04+.96*pow(1.-sat(dot(n,viewDir)),5.);
 float rough=mix(.24,.48,h2(winner+31.));
 float spec=pow(sat(dot(n,halfDir)),mix(18.,42.,1.-rough))*(.48+.52*sat(dot(n,lightDir)));
 vec3 reflected=atgBacklight(p+vec2(-bump.y,bump.x)*.78+vec2(.15,-.06),t+.22);
 float stria=.5+.5*sin(local.x*27.+local.y*5.+seed*17.+sin(t*.17+local.y*8.)*.18);
 float caustic=pow(sat(.5+.5*sin(local.x*10.+local.y*7.+.8*sin(q.x*2.4+q.y*1.7+seed*6.)+t*.28+seed*6.)),13.);
 float faceLight=.86+.14*sat(.5+dot(normalize(local+vec2(.001)),vec2(-.45,.65)));
 vec3 glass=tint*(.48+.36*transmittance)+transmitted*.48+reflected*(.075+fres*.42);
 glass+=tint*caustic*.15+vec3(1.,.82,.58)*spec*.72;
 glass*=faceLight*(.965+.035*stria);
 float lead=1.-smoothstep(.024-aa,.043+aa,edge);
 float bevelLight=exp(-abs(edge-.058)*92.);
 float bevelShade=exp(-abs(edge-.018)*145.);
 vec3 came=mix(vec3(.008,.014,.018),vec3(.20,.118,.050),.30+.38*seed);
 vec3 pane=mix(came,glass,1.-lead);
 pane+=vec3(.72,.42,.14)*bevelLight*.24;
 pane-=vec3(.030,.018,.009)*bevelShade*.48;
 pane*=.92+.08*smoothstep(.018,.15,edge);
 float r=length(p),outside=smoothstep(.91,1.18,r);
 pane=mix(pane,pane*.32,outside);
 // Turned bronze frame: raised inner and outer lips, a dark machined groove, and recessed fasteners.
 float frameBody=smoothstep(.782,.794,r)*(1.-smoothstep(.848,.861,r));
 float innerLip=exp(-abs(r-.791)*235.);
 float outerLip=exp(-abs(r-.853)*245.);
 float groove=exp(-abs(r-.823)*430.);
 float a=atan(p.y,p.x),brushed=.5+.5*sin(a*58.+sin(a*7.)*1.8);
 float radialLight=.5+.5*dot(normalize(p+vec2(.0001)),normalize(vec2(-.46,.82)));
 vec3 bronze=mix(vec3(.026,.014,.008),vec3(.62,.315,.085),.28+.42*brushed);
 bronze+=vec3(.11,.052,.014)*radialLight;
 pane=mix(pane,bronze,frameBody);
 pane+=vec3(1.,.62,.23)*innerLip*.48+vec3(.62,.31,.085)*outerLip*.43;
 pane-=vec3(.012,.008,.004)*groove*.64;
 float sectors=12.,sector=2.*PI/sectors;
 float angular=abs(mod(a+sector*.5,sector)-sector*.5);
 float tangential=angular*.82,radial=r-.823;
 float screwDist=length(vec2(radial,tangential));
 float screwHead=1.-smoothstep(.006,.010,screwDist);
 float screwRim=exp(-abs(screwDist-.009)*900.);
 float screwSlot=exp(-pow(radial*330.,2.))*exp(-pow(tangential*980.,2.));
 pane=mix(pane,vec3(.20,.105,.035),screwHead*.72);
 pane+=vec3(.96,.62,.25)*screwRim*.52;
 pane-=vec3(.018,.012,.006)*screwSlot*.85;
 pane=mix(pane,vec3(.005,.011,.015),outside*.68);
 // A restrained optical vignette preserves the stained-glass mosaic beyond the circular bezel.
 float vignette=1.-.16*smoothstep(.45,1.55,length(p));
 pane*=vignette;
 color=vec4(tone(pane),1.);
}
