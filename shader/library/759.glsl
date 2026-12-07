void mainImage(out vec4 color,in vec2 px){
 vec2 p=uvp(px)*2.25;float thread=floor(p.x*36.);float edge=.105*(h2(vec2(thread,7.))-.5);float x=p.x+.08*sin(p.y*3.);float y=p.y+edge;float row=floor(y*.78);vec2 q=abs(fract(vec2(x*.78+mod(row,2.)*.5,y*.78))-.5);float d=q.x+q.y;vec3 indigo=vec3(.012,.033,.085),red=vec3(.72,.105,.035),cream=vec3(.95,.68,.30);
 vec3 c=mix(indigo,cream,1.-smoothstep(.37,.40,d));c=mix(c,red,1.-smoothstep(.31,.34,d));c=mix(c,indigo,1.-smoothstep(.22,.25,d));c=mix(c,cream,1.-smoothstep(.14,.17,d));c=mix(c,red,1.-smoothstep(.058,.082,d));
 vec2 f=p*vec2(226.,169.);vec2 atten=1.-smoothstep(vec2(.5),vec2(2.8),fwidth(f));float warp=sin(f.x)*atten.x,weft=sin(f.y)*atten.y;float w=.79+.14*warp+.07*weft;
 float fold=p.x*1.6+.4*sin(p.y*.8)-uTime*.45;float shade=.69+.31*cos(fold);c*=w*(.82+.18*noise2(p*48.))*shade;c+=vec3(.04,.023,.012)*pow(max(0.,cos(fold)),12.)*(.5+.5*warp);color=vec4(tone(c),1.);
}
