void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float zoom=.019+.003*cos(uTime*.16);vec2 c=vec2(-1.755,-.022)+p*zoom;vec2 z=vec2(0.);float k=0.,m=0.;
 for(int i=0;i<100;i++){if(i>=72&&uQuality<.5)break;z=abs(z);z=vec2(z.x*z.x-z.y*z.y,2.*z.x*z.y)+c;m=dot(z,z);k+=1.;if(m>256.)break;}
 float s=k;if(m>256.)s+=1.-log2(max(1.,log2(sqrt(m))));float x=.035*s;vec3 col=mix(vec3(.025,.13,.19),vec3(.80,.53,.19),.5+.5*sin(x));col+=vec3(.08,.33,.30)*exp(-abs(fract(x)-.5)*10.);col*=.82+.18*cos(s*.17);if(m<=256.)col=vec3(.014,.025,.034);col=mix(col,vec3(.06,.12,.15),smoothstep(65.,100.,k)*.25);color=vec4(col,1.);
}
