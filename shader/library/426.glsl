// Wang Tile Aqueduct: deterministic edge-matching tile network. Neighboring tiles share edge labels.
#define PASS 3
float edgeLabel(vec2 k,float axis){return step(.5,h2(k+vec2(axis*131.,axis*73.)));}
void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px);vec2 q=rot(.08*sin(uTime*.11))*p*(PASS==1?4.8:3.25)+vec2(uTime*.055,0.);vec2 id=floor(q),f=fract(q);float a=edgeLabel(id,0.),b=edgeLabel(id+vec2(1,0),0.),c=edgeLabel(id,1.),d=edgeLabel(id+vec2(0,1),1.);float aa=2.*(PASS==1?4.8:3.25)/min(uResolution.x,uResolution.y);
 float dl=seg(f,vec2(0.,.26+.48*a),vec2(.5,.5)),dr=seg(f,vec2(1.,.26+.48*b),vec2(.5,.5)),db=seg(f,vec2(.26+.48*c,0.),vec2(.5,.5)),dt=seg(f,vec2(.26+.48*d,1.),vec2(.5,.5));float e=min(min(dl,dr),min(db,dt));float wall=min(min(f.x,1.-f.x),min(f.y,1.-f.y));float joint=length(f-.5);float salt=noise2(q*68.);vec3 clay=mix(vec3(.12,.21,.21),vec3(.60,.24,.075),h2(id));if(PASS==1)clay=mix(vec3(.08,.19,.23),vec3(.31,.43,.37),h2(id));vec3 col=clay*(.84+.16*salt);
 float path=1.-smoothstep(.061,.061+aa,e);float lip=1.-smoothstep(.091,.091+aa,e);col=mix(col,vec3(.04,.055,.053),lip);col=mix(col,vec3(.08,.53,.56),path);if(PASS>=2){float water=sin(18.*(q.x+q.y)-uTime*2.);col+=path*vec3(.05,.20,.23)*(.5+.5*water);col+=vec3(.75,.45,.16)*exp(-abs(e-.097)*65.)*.55;col=mix(col,vec3(.042,.043,.035),(1.-smoothstep(.018,.018+aa,wall))*(PASS>=3?1.-.92*path:1.));}
 if(PASS>=3){float edgeLight=exp(-abs(wall-.026)*110.);col+=vec3(.18,.12,.07)*edgeLight*(1.-path);float basin=1.-smoothstep(.107,.107+aa,joint);col=mix(col,vec3(.024,.16,.19),basin*.92);col+=vec3(.23,.65,.58)*exp(-abs(joint-.105)*95.)*.6;col*=.88+.12*noise2(q*12.);col+=path*vec3(.012,.08,.09)*pow(.5+.5*cos(28.*e-uTime*1.7),3.);}
 col*=.65+.35*exp(-dot(p,p)*.2);color=vec4(tone(col*1.4),1.);
}
