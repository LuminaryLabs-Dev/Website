void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float r=length(p),a=atan(p.y,p.x+1e-8)/(2.*PI)+.5;vec3 c=vec3(.018,.028,.052)+vec3(.035,.05,.07)*exp(-r*r*1.5);float b=uTime*uBpm/60.;
 for(int j=0;j<5;j++){float k=float(j),rad=.2+k*.14,n=5.+k*2.;float x=fract(a*n),idx=floor(a*n),phase=fract(b*(.5+k*.125)-idx/n);float pulse=exp(-phase*5.);float arc=(1.-smoothstep(.36,.48,abs(x-.5)))*exp(-pow(abs(r-rad)/.042,4.));vec3 ink=.5+.45*cos(k*.95+vec3(0.,2.,4.));c+=arc*ink*(.25+1.05*pulse);c+=ink*.10*exp(-abs(r-rad-.052)*130.);float dotD=length(vec2((x-.5)*2.*PI*rad/n,r-rad));c+=ink*.75*pulse*exp(-dotD*dotD*12000.);}
 float tick=1.-smoothstep(.09,.24,abs(fract(a*60.)-.5));c+=vec3(.19,.22,.27)*tick*(1.-smoothstep(.012,.03,abs(r-.92)));c+=vec3(.10,.13,.16)*exp(-abs(r-.98)*130.);c+=vec3(.9,.7,.35)*exp(-r*r*180.)*(.3+.7*beat(uBpm,1.));color=vec4(clamp(c,0.,1.),1.);
}
