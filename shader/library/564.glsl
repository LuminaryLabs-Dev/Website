// Original illustrative coffee-ring deposition timeline, not a fluid simulation.
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel);float phase=fract(uTime/max(1.,uDuration)+.12);float visible=smoothstep(0.,.06,phase)*(1.-smoothstep(.92,1.,phase));float a=atan(p.y,p.x+1e-6);float n=fb(p*5.);float grain=noise2(p*190.);float r=length(p);float border=.76+.013*sin(7.*a)+.012*sin(13.*a+1.)+.065*(fb(p*9.)-.5);
 float t=smoothstep(.06,.86,phase);float wet=1.-smoothstep(border-.015,border+.015,r);float front=border*(1.-.83*t)+.025*sin(a*9.+t*2.);float film=1.-smoothstep(front-.035,front+.035,r);
 vec3 paper=vec3(.89,.80,.65)+.065*(grain-.5);float fiber=noise2(vec2(p.x*260.,p.y*30.));paper+=.025*(fiber-.5);paper*=1.-.12*sat(dot(p,p)*.4);
 vec3 c=mix(paper,vec3(.53,.28,.105)*(1.+.45*(n-.5)),wet*(.19+.52*film)*visible);
 float ring=(exp(-pow(abs((r-border)*65.),2.))+.48*exp(-pow(abs((r-border+.035)*120.),2.)))*smoothstep(.12,.83,phase)*visible;
 c=mix(c,vec3(.24,.10,.035),sat(ring*(.52+.55*n)));float gleam=exp(-pow(abs((r-front)*90.),2.))*wet*(1.-t)*visible;c+=vec3(.32,.26,.15)*gleam;float fleck=step(.73,noise2(p*110.))*wet*t*visible;float tide=exp(-pow(abs((r-border*.82)*125.),2.))*smoothstep(.32,.65,phase)*visible; c=mix(c,vec3(.49,.26,.095),tide*.19*(.5+.5*n));c=mix(c,vec3(.36,.17,.06),fleck*.24);float dry=smoothstep(.70,.90,phase)*visible;float stain=exp(-pow(abs((r-front)*45.),2.));c=mix(c,vec3(.47,.23,.075),stain*dry*.22);
 color=vec4(clamp(c,0.,1.),1.);
}
