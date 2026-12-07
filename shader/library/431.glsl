// Depth-integrated mist illuminated by a broad, low-saturation fogbow phase approximation.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);vec3 rd=normalize(vec3(p*.72,1.));vec3 ro=vec3(0.,0.,-2.);float t=uTime*.22;vec3 sun=normalize(vec3(.025*sin(t*.31),-.35,1.));float ang=acos(clamp(dot(rd,sun),-1.,1.));
 vec3 phase=vec3(exp(-pow(abs((ang-.55)/.075),2.)),exp(-pow(abs((ang-.53)/.080),2.)),exp(-pow(abs((ang-.51)/.085),2.)));vec3 sum=vec3(0.);float tr=1.;int count=uQuality<.5?12:20;float ds=5./float(count);
 for(int i=0;i<20;i++){if(i>=count)break;vec3 q=ro+rd*(float(i)+.5)*ds;float den=(.025+.40*pow(noise3(q*1.45+vec3(t,.12*t,0.)),2.))*(.55+.45*exp(-q.y*q.y*.5));float alpha=1.-exp(-den*ds);vec3 light=vec3(.055,.10,.12)+phase*vec3(1.8,1.9,2.0);sum+=tr*alpha*light;tr*=1.-alpha;}
 vec3 base=mix(vec3(.08,.17,.20),vec3(.24,.34,.38),sat(p.y*.45+.45));float horizon=-.48+.07*sin(p.x*2.1)+.06*(noise2(vec2(p.x*5.,2.))-.5);base=mix(base,vec3(.025,.085,.088),1.-smoothstep(horizon,horizon+.02,p.y));float foreground=-.80+.09*sin(2.3*p.x+1.)+.08*noise2(vec2(p.x*4.,1.)); vec3 result=tone(sum+tr*base); result=mix(result,vec3(.025,.055,.062),1.-smoothstep(foreground,foreground+.012,p.y)); color=vec4(result,1.);
}
