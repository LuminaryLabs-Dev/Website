// Apollonian Universe — analytic inversive mineral sphere packing.
// Two tangent spheres invert about their contact into parallel planes.
// A lattice of tangent spheres between those planes inverts into nested chains.
const float AP_R=.43, AP_S=.32;
vec3 apoFold(vec3 p){p=abs(p);if(p.x<p.y)p.xy=p.yx;if(p.x<p.z)p.xz=p.zx;if(p.y<p.z)p.yz=p.zy;return p;}
void apoTake(inout vec2 best,float d,float level){if(d<best.x)best=vec2(d,level);}
vec2 apoPack(vec3 p){
    vec3 q=apoFold(p);
    vec2 best=vec2(length(p)-AP_R,0.);
    apoTake(best,length(q-vec3(AP_R+AP_S,0,0))-AP_S,1.);
    const float a=-.5/AP_R,b=.5/AP_S,c=.5*(a+b),r=.5*(b-a);
    const float y=(1.+sqrt(1.-4.*AP_R*(AP_R*(c*c-r*r)+c)))/(2.*AP_R);
    for(int i=0;i<6;i++){
        float u=y+2.*r*float(i),k=1./(c*c+u*u-r*r);
        apoTake(best,length(q-vec3(AP_R+c*k,u*k,0.))-r*k,2.+float(i));
        // Diagonal interstices shrink toward the same contact under inversion.
        float v=4.25+2.*r*float(i),j=1./(c*c+v*v-r*r);
        apoTake(best,length(q-vec3(AP_R+c*j,vec2(v*j*.70710678)))-r*j,8.+float(i));
    }
    // Small secondary nucleus on each threefold axis.
    const float ir=.12;
    apoTake(best,length(q-vec3((AP_R+ir)*.57735027))-ir,14.);
    return best;
}
float scene(vec3 p){return apoPack(p).x;}
vec3 apoNormal(vec3 p,float e){
    vec2 h=vec2(e,0.);return normalize(vec3(scene(p+h.xyy)-scene(p-h.xyy),scene(p+h.yxy)-scene(p-h.yxy),scene(p+h.yyx)-scene(p-h.yyx))+vec3(1e-7));
}
float apoAO(vec3 p,vec3 n){
    float occ=0.;for(int i=1;i<=4;i++){float h=.021*float(i*i);occ+=max(0.,h-scene(p+n*h))/(h*float(i+1));}return clamp(1.-.72*occ,.32,1.);
}
vec3 surfaceColor(vec3 p,vec3 n,vec3 v){
    float level=apoPack(p).y;
    float f=28.*length(p)+4.*sin(8.*p.y+2.*sin(12.*p.z))+2.*sin(11.*p.x);
    float vein=.5+.5*sin(f),grain=.5+.5*sin(115.*p.x+3.*sin(72.*p.y))*sin(107.*p.z);
    float edge=1.-smoothstep(.02,.18,abs(sin(f)));
    vec3 amber=mix(vec3(.095,.026,.009),vec3(.67,.31,.075),smoothstep(.05,.9,vein));
    vec3 teal=mix(vec3(.025,.065,.07),vec3(.13,.36,.29),vein);
    float accent=step(1.5,level)*(.72+.22*sin(level*2.));
    vec3 base=mix(amber,teal,accent);base=mix(base,vec3(.9,.59,.23),edge*.22);
    base*=mix(.92,1.08,grain);
    float rough=mix(.23,.37,vein);
    return studio(base,.43,rough,n,v)*apoAO(p,n);
}
void mainImage(out vec4 color,in vec2 px){
    vec2 uv=uvp(px);float a=uTime*.09;
    float h=1.15+.23*sin(a*.65);
    vec3 ro=vec3(3.1*cos(a),h,3.1*sin(a)),rd=camera(ro,vec3(0),uv,2.35);
    float halo=exp(-1.45*dot(uv,uv));
    vec3 bg=vec3(.003,.007,.015)+halo*vec3(.012,.021,.027);
    float b=dot(ro,rd),c=dot(ro,ro)-1.12*1.12,disc=b*b-c;
    vec3 col=bg;
    if(disc>0.){
        float root=sqrt(disc),t=max(0.,-b-root),far=-b+root;
        for(int i=0;i<100;i++){
            if(i>=int(mix(64.,100.,uQuality))||t>far)break;
            vec3 p=ro+rd*t;float d=scene(p),eps=max(.00025,.20*t/(2.35*min(uResolution.x,uResolution.y)));
            if(d<eps){vec3 n=apoNormal(p,max(.00015,eps*.6));col=surfaceColor(p,n,-rd);break;}
            t+=max(eps*.45,d*.87);
        }
    }
    color=vec4(tone(col),1.);
}
