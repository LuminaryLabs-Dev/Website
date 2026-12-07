void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 ro=vec3(0.,.15,-4.),rd=normalize(vec3(p*.75,1.));vec3 sum=vec3(0.);float tr=1.;int count=uQuality<.5?16:28;float ds=7./float(count);
 for(int i=0;i<28;i++){if(i>=count)break;vec3 q=ro+rd*(float(i)+.5)*ds;float dens=.025+.23*noise3(q*3.+vec3(.08*uTime,-.14*uTime,0.));float ax=q.x+.64*q.y+.16*q.z+.12*sin(uTime*.3),az=q.z-.38*q.y;float a1=(ax+.45)/.16,a2=(ax-.2)/.12,a3=(ax-.76)/.19;float beam=(exp(-a1*a1)+.8*exp(-a2*a2)+.65*exp(-a3*a3))*exp(-.15*az*az);float a=1.-exp(-dens*ds);sum+=tr*a*(vec3(.007,.02,.05)+beam*vec3(5.,2.5,.65));tr*=1.-a;}
 float col=1.-smoothstep(.055,.07,abs(abs(p.x)-.91));float base=smoothstep(-.8,-.77,p.y);sum*=mix(.13,1.,base)*(1.-.92*col);sum*=1.-.55*smoothstep(.55,1.8,length(p));vec3 c=tone(sum);float motes=star(p*40.+vec2(uTime*.12,-uTime*.06));c+=vec3(.55,.36,.11)*motes*sat(length(sum)*2.);color=vec4(clamp(c,0.,1.),1.);
}
