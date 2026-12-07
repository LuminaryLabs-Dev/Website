// A candlelit binary-tree labyrinth reveals a continuous route from corner to corner.
vec2 vmParent(vec2 cell){if(cell.x<.5)return vec2(0,-1);if(cell.y<.5)return vec2(-1,0);return h2(cell)>.5?vec2(-1,0):vec2(0,-1);}
void mainImage(out vec4 color,in vec2 pixel){
 vec2 p=uvp(pixel),q=(p/.84*.5+.5)*15.;vec2 cell=floor(q),f=fract(q);float aa=max(.012,fwidth(q.x));
 vec3 c=vec3(.87,.78,.59)+.055*(noise2(pixel*.7)-.5)+.12*(fb(p*4.)-.5);
 float frame=max(abs(p.x),abs(p.y));float inside=1.-smoothstep(.84,.85,frame);float d=10.;vec2 a=vmParent(cell);
 if(a.x==0.||cell.x<.5)d=min(d,f.x);if(a.y==0.||cell.y<.5)d=min(d,f.y);
 if(vmParent(cell+vec2(1,0)).x==0.||cell.x>13.5)d=min(d,1.-f.x);
 if(vmParent(cell+vec2(0,1)).y==0.||cell.y>13.5)d=min(d,1.-f.y);
 float ink=(1.-smoothstep(.033,.033+aa,d))*inside;c=mix(c,vec3(.12,.19,.17),ink); float edgeShade=exp(-d*18.)*inside; c*=1.-.08*edgeShade;
 vec2 cur=vec2(14,14);float route=10.,head=10.;float progress=mod(uTime*1.1,36.);
 for(int i=0;i<28;i++){vec2 next=cur+vmParent(cur);float amount=clamp(progress-float(i),0.,1.);float di=seg(q,cur+.5,mix(cur+.5,next+.5,amount));if(amount>0.)route=min(route,di);if(float(i)<=progress&&progress<float(i+1))head=min(head,length(q-mix(cur+.5,next+.5,fract(progress))));cur=next;}
 c=mix(c,vec3(.64,.12,.055),(1.-smoothstep(.065,.065+aa,route))*inside*.9*(1.-smoothstep(29.,35.8,progress)));float seals=min(length(q-vec2(.5)),length(q-vec2(14.5)));c=mix(c,vec3(.65,.17,.065),(1.-smoothstep(.17,.17+aa,abs(seals-.22)))*inside);c+=vec3(.22,.10,.025)*exp(-head*3.)*inside;
 c*=.79+.21*exp(-dot(p,p)*.7); float margin=1.-smoothstep(.02,.025,abs(frame-.96));c=mix(c,vec3(.55,.36,.16),margin*.6);c=mix(c,vec3(.29,.21,.10),exp(-abs(frame-.89)*130.));c=mix(c,vec3(.50,.34,.17),exp(-abs(frame-.92)*160.)*.8);
 color=vec4(clamp(c,0.,1.),1.);
}
