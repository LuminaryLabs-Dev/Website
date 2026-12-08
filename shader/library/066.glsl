vec2 vortex(vec2 p,vec2 center,float strength,float radius){
    vec2 d=p-center;
    float falloff=exp(-dot(d,d)*radius);
    return strength*falloff*vec2(-d.y,d.x);
}
vec2 streamCurl(vec2 p,float t){
    float a=2.48*p.x+.68*sin(1.24*p.y+t*.041);
    float daDy=.68*1.24*cos(1.24*p.y+t*.041);
    float dPsiDy=cos(a)*daDy;
    float dPsiDx=cos(a)*2.48;
    return vec2(dPsiDy,-dPsiDx);
}
vec2 current(vec2 p,float t){
    vec2 ca=vec2(-.58,.16)+.018*vec2(sin(t*.035),cos(t*.029));
    vec2 cb=vec2(.54,-.23)+.016*vec2(cos(t*.031),sin(t*.027));
    vec2 v=.078*streamCurl(p*.94,t);
    v+=vortex(p,ca,.38,1.75);
    v+=vortex(p,cb,-.32,2.15);
    v+=vec2(.078*sin(p.x*1.85+t*.066)*cos(p.y*1.3-t*.052),-.109*cos(p.x*1.85+t*.066)*sin(p.y*1.3-t*.052));
    return v;
}
vec2 advect(vec2 p,float t){
    vec2 v0=current(p,t);
    vec2 midpoint=p-v0*.052;
    return p-current(midpoint,t-.052)*.104;
}
void mainImage(out vec4 color,in vec2 pixel){
    float t=uTime;
    float quality=sat(uQuality);
    vec2 p=uvp(pixel);
    vec2 q=advect(p*1.035,t);
    vec2 n=rot(.58)*q;
    float warpA;
    if(uQuality>.5) warpA=fb(q*1.16+vec2(1.8,t*.007));
    else warpA=noise2(q*1.16+vec2(1.8,t*.007));
    float warpB=noise2(n*4.8+vec2(-t*.007,3.4));
    q+=(vec2(warpA,warpB)-.5)*.142;

    vec2 da=q-vec2(-.31,.11),db=q-vec2(.56,-.23),dc=q-vec2(.02,.72);
    float ra=length(da)+.035,rb=length(db)+.045,rc=length(dc)+.05;
    float aa0=atan(da.y,da.x),aa1=atan(db.y,db.x),aa2=atan(dc.y,dc.x);
    // Integer angular winding keeps each polar field continuous across its branch cut.
    float ringA=9.8*ra+2.0*aa0+.30*sin(3.0*aa0+t*.022)+t*.030;
    float ringB=7.7*rb-3.0*aa1+.23*sin(2.0*aa1-t*.019)-t*.024;
    float ringC=11.4*rc+aa2+.18*sin(2.2*rc-t*.016)+t*.018;
    float spiralA=4.0*aa0-6.8*log(ra)+t*.044;
    float spiralB=3.0*aa1-5.6*log(rb)-t*.038;
    float shear=q.x*3.82+q.y*1.28
              +.84*sin(q.y*1.98-q.x*.69+t*.029)
              +.52*sin(q.x*2.08+q.y*1.82-t*.026)
              +.22*sin((q.x+q.y)*2.95+t*.018);
    float phase=shear+.40*sin(spiralA)+.29*sin(spiralB)
                +.34*sin(ringA)+.25*sin(ringB)+.13*sin(ringC);
    phase*=1.25;
    float field=sin(phase+.18*sin(phase*.47+q.y*2.3));
    float aa=max(fwidth(field),.0025);
    float ink=1.-smoothstep(-.09-aa,.09+aa,field);
    float edge=exp(-abs(field)*28.);
    float vein=1.-smoothstep(.021,.071+aa,abs(sin(phase*4.25+.23*sin(spiralA-spiralB))));
    float contour=1.-smoothstep(.014,.048+aa,abs(sin(ringA*1.9+.20*sin(ringB))));
    float micro=(1.-smoothstep(.031,.096+aa,abs(sin(phase*8.0+.25*sin(ringC+spiralA)))))*mix(.78,1.,quality);
    float hair=(1.-smoothstep(.012,.041+aa,abs(sin(phase*11.8+.18*sin(ringB+ringC)))))*mix(.38,1.,quality);

    // Paper grain remains fixed while pigment and current continue to move.
    float paperGrain=noise2(pixel*.29);
    float pigment=noise2(q*19.0+vec2(t*.002,-t*.0015));
    vec3 paper=vec3(.949,.904,.821)+(paperGrain-.5)*.036;
    vec3 sumi=vec3(.006,.016,.026);
    vec3 indigo=vec3(.018,.059,.087);
    vec3 blueBlack=vec3(.010,.035,.049);
    vec3 inkTone=mix(sumi,indigo,.18+.43*pigment);
    inkTone=mix(inkTone,blueBlack,.10+.13*(1.-pigment));
    inkTone*=.92+.11*pigment;
    vec3 c=mix(paper,inkTone,ink);
    c=mix(c,vec3(.15,.43,.42),vein*ink*.73);
    c=mix(c,vec3(.36,.61,.57),contour*ink*.32);
    c=mix(c,vec3(.45,.66,.61),micro*ink*.20);
    c=mix(c,vec3(.68,.50,.31),edge*.15);
    c=mix(c,vec3(.67,.79,.70),hair*ink*.12);
    c+=vec3(.008,.012,.010)*(paperGrain-.5);
    color=vec4(clamp(c,0.,1.),1.);
}
