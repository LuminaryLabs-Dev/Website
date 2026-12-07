// Finite illuminated rectangle and complementary double slit: analytic Fraunhofer fields.
float bsinc(float x){return abs(x)<.0001?1.:sin(x)/x;}
float bmask(float d,float aa){return 1.-smoothstep(0.,aa,d);}
float bfield(vec2 f,bool complement){float slit=.153*bsinc(f.x*.63)*bsinc(f.y*.12)*cos(f.y*.48);float full=bsinc(f.x)*bsinc(f.y);float v=complement?full-slit:slit;return v*v;}
void mainImage(out vec4 color,in vec2 pixel){
 float zoom=mix(1.,.87,smoothstep(1.,1.7,uResolution.x/uResolution.y));vec2 p=uvp(pixel)*zoom;float aa=2.*zoom/min(uResolution.x,uResolution.y);float spread=1.+.12*sin(uTime*.55);vec3 c=vec3(.012,.021,.035)+vec3(.025,.035,.05)*exp(-dot(p,p));vec2 q=p;bool right=q.x>0.;q.x-=right?.49:-.49;
 float frame=bmask(max(abs(q.x)-.44,abs(q.y+.05)-.57),aa);vec2 f=vec2(q.x*26.,(q.y+.05)*30.)*spread;
 vec3 I=vec3(bfield(f*.82,right),bfield(f,right),bfield(f*1.18,right));vec3 ink=vec3(.85,.94,1.)*(1.-exp(-11.*sqrt(I)));float luma=dot(ink,vec3(.2126,.7152,.0722));ink=mix(vec3(luma)*vec3(.83,.93,1.),ink,.68);c=mix(c,vec3(.018,.035,.055)+ink,frame);
 float outline=bmask(abs(max(abs(q.x)-.45,abs(q.y+.05)-.58))-.002,aa);c=mix(c,vec3(.24,.35,.40),outline);float grid=min(abs(fract((q.x+.05)*10.)-.5),abs(fract((q.y+.05)*10.)-.5));c+=vec3(.018,.028,.033)*bmask(grid-.013,aa*10.)*frame;
 vec2 top=q-vec2(0.,.72);float plate=bmask(max(abs(top.x)-.20,abs(top.y)-.14),aa);float slits=bmask(max(abs(top.x)-.126,abs(abs(top.y)-.067)-.017),aa);float aperture=right?plate*(1.-slits):plate*slits;c=mix(c,vec3(.12,.19,.25),plate);c=mix(c,vec3(.92,.77,.40),aperture);float border=bmask(abs(max(abs(top.x)-.20,abs(top.y)-.14))-.002,aa);c=mix(c,vec3(.48,.43,.32),border);float ray=bmask(abs(q.x)-.002,aa)*bmask(max(.61-q.y,q.y-.66),aa);c+=vec3(.32,.25,.12)*ray;
 color=vec4(clamp(c,0.,1.),1.);
}
