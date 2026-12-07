// Darboux frame along a latitude-modulated spherical curve. Orthographic surface projection.
vec3 dfCurve(float a){float h=.30*sin(3.*a);return vec3(cos(a)*cos(h),sin(h),sin(a)*cos(h));}
vec3 dfView(vec3 v){v.xz=rot(.4+uTime*.11)*v.xz;v.yz=rot(-.36)*v.yz;return v;}
vec3 dfInv(vec3 v){v.yz=rot(.36)*v.yz;v.xz=rot(-.4-uTime*.11)*v.xz;return v;}
vec2 dfProj(vec3 v){return dfView(v).xy*.68;}
float dfStroke(vec2 p,vec2 a,vec2 b,float w,float aa){return 1.-smoothstep(w,w+aa,seg(p,a,b));}
float dfPath(vec3 n){float a=atan(n.z,n.x+1e-6),h=asin(clamp(n.y,-1.,1.));float d=h-.30*sin(3.*a);return abs(d)/sqrt(1.+.81*pow(abs(cos(3.*a))/max(.2,cos(h)),2.));}
void mainImage(out vec4 color,in vec2 pixel){vec2 p=uvp(pixel);float aa=2./min(uResolution.x,uResolution.y);vec3 c=vec3(.012,.026,.039)+.09*exp(-dot(p,p)*2.);float r=length(p)/.68;
 if(r<1.){vec3 v=vec3(p/.68,sqrt(max(0.,1.-r*r)));vec3 n=dfInv(v),back=dfInv(vec3(v.xy,-v.z));vec3 l=normalize(vec3(-.5,.8,1.));c=mix(vec3(.025,.065,.10),vec3(.13,.24,.28),sat(dot(v,l)));float a=atan(n.z,n.x+1e-6),h=asin(clamp(n.y,-1.,1.));float grid=min(abs(sin(a*6.))*max(.15,cos(h))/6.,abs(sin(h*6.))/6.);float g=1.-smoothstep(.005,.005+min(.04,aa/max(.20,v.z)),grid);c=mix(c,vec3(.21,.35,.39),g*.38);float bd=dfPath(back),fd=dfPath(n);float dash=.4+.6*step(0.,sin(atan(back.z,back.x)*35.));c=mix(c,vec3(.32,.20,.10),dash*(1.-smoothstep(.012,.012+min(.035,aa/max(.25,v.z)),bd)));c=mix(c,vec3(1.,.70,.22),1.-smoothstep(.013,.013+min(.035,aa/max(.25,v.z)),fd));c+=vec3(.12,.25,.32)*pow(1.-v.z,4.);}
 c+=vec3(.17,.36,.45)*exp(-abs(r-1.)*140.);float ticks=abs(sin(atan(p.y,p.x+1e-6)*36.));c+=vec3(.16,.25,.28)*(1.-smoothstep(.04,.18,ticks))*(1.-smoothstep(.006,.015,abs(r-1.07)));float a=uTime*.38;vec3 x=dfCurve(a),t=normalize(dfCurve(a+.001)-dfCurve(a-.001)),n=x,g=normalize(cross(n,t));vec2 o=dfProj(x);
 for(int i=0;i<3;i++){vec3 v=i==0?t:(i==1?n:g);vec3 ink=i==0?vec3(.98,.37,.23):(i==1?vec3(.38,.96,.72):vec3(.44,.68,1.));vec2 e=dfProj(x+v*.43);vec2 dr=(e-o)/max(1e-6,length(e-o)),side=vec2(-dr.y,dr.x);float st=dfStroke(p,o,e,.009,aa);st=max(st,dfStroke(p,e,e-dr*.052+side*.028,.006,aa));st=max(st,dfStroke(p,e,e-dr*.052-side*.028,.006,aa));c=mix(c,ink,st);}
 c=mix(c,vec3(1.),1.-smoothstep(.012,.012+aa,length(p-o)));color=vec4(clamp(c,0.,1.),1.);}
