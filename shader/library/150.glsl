// Tensegrity Specimen — Pass 03: perspective-correct members, polished alloys and travelling tension.
// A rotating triangular tensegrity prism; motion is illustrative, not a physics simulation.
vec3 tgNode(int i,float side,float t){
    float a=2.*PI*float(i)/3.+side*.52;
    vec3 p=vec3(.60*cos(a),side*.48,.60*sin(a));
    p.xz=rot(t)*p.xz;
    p.yz=rot(.49+.035*sin(t*.65))*p.yz;
    p.xy=rot(.025*sin(t*.43))*p.xy;
    return p;
}
vec2 tgProject(vec3 p){return p.xy*(1.52/(1.55-.36*p.z));}
float tgWorldT(vec3 a,vec3 b,float screenT){
    float ia=1.0/(1.55-.36*a.z);
    float ib=1.0/(1.55-.36*b.z);
    return clamp(screenT*ia/max((1.-screenT)*ib+screenT*ia,.0001),0.,1.);
}
vec3 tgCylinderNormal(vec2 offset,vec2 tangent,float radius){
    vec2 side=vec2(-tangent.y,tangent.x);
    float x=clamp(dot(offset,side)/max(radius,.0001),-1.,1.);
    return normalize(vec3(side*x,sqrt(max(0.,1.-x*x))));
}
void tgCable(vec2 p,vec3 a,vec3 b,float radius,float seed,inout vec3 color,inout float zbuf){
    vec2 A=tgProject(a),B=tgProject(b),v=B-A;
    float vv=max(dot(v,v),.00001);
    float h=sat(dot(p-A,v)/vv);
    float worldH=tgWorldT(a,b,h);
    vec2 offset=p-(A+h*v);
    float d=length(offset);
    float z=mix(a.z,b.z,worldH);
    float projectScale=1.52/(1.55-.36*z);
    float r=radius*projectScale;
    float aa=max(fwidth(d),.0008);
    float cover=1.-smoothstep(r-aa,r+aa,d);
    if(z+.014>zbuf){
        float halo=exp(-d*d/max(r*r*20.,.000001));
        float pulse=pow(.5+.5*cos(worldH*6.28318-uTime*1.25+seed),12.);
        float pulsePos=fract(uTime*.12+seed*.19);
        float pulseDot=exp(-pow((worldH-pulsePos)*18.,2.));
        color+=vec3(.003,.024,.033)*halo*(.55+.85*pulseDot);
        if(cover>0.){
            vec3 n=tgCylinderNormal(offset,normalize(v),r);
            vec3 base=studio(vec3(.018,.36,.43),.54,.25,n,vec3(0,0,1))*1.12;
            float filament=exp(-d*d/max(r*r*.075,.000001));
            float glint=pow(max(0.,n.z),22.);
            float tension=pow(.5+.5*cos(worldH*6.28318-uTime*1.25+seed),16.);
            base+=vec3(.018,.17,.21)*filament;
            base+=vec3(.12,.52,.64)*tension+vec3(.07,.18,.22)*glint+vec3(.10,.42,.54)*pulseDot;
            color=mix(color,base,cover);
            zbuf=z+.014*n.z;
        }
    }
}
void tgStrut(vec2 p,vec3 a,vec3 b,float radius,float seed,inout vec3 color,inout float zbuf){
    vec2 A=tgProject(a),B=tgProject(b),v=B-A;
    float vv=max(dot(v,v),.00001);
    float h=sat(dot(p-A,v)/vv);
    float worldH=tgWorldT(a,b,h);
    vec2 offset=p-(A+h*v);
    float d=length(offset);
    float z=mix(a.z,b.z,worldH);
    float projectScale=1.52/(1.55-.36*z);
    float r=radius*projectScale;
    float aa=max(fwidth(d),.001);
    float cover=1.-smoothstep(r-aa,r+aa,d);
    if(cover>0.&&z+.028>zbuf){
        vec3 n=tgCylinderNormal(offset,normalize(v),r);
        float grain=noise2(vec2(worldH*82.+seed*9.,seed*13.));
        vec3 copper=mix(vec3(.48,.085,.022),vec3(.94,.31,.065),.38+.13*sin(worldH*8.));
        copper*=.965+.07*grain;
        vec3 metal=studio(copper,.54,.28,n,vec3(0,0,1))*1.18+copper*.16;
        float edge=pow(max(0.,1.-n.z),3.);
        float ferrule=smoothstep(.045,.065,worldH)*(1.-smoothstep(.13,.15,worldH))
                     +smoothstep(.85,.87,worldH)*(1.-smoothstep(.935,.955,worldH));
        vec3 brass=studio(vec3(.78,.40,.10),.52,.21,n,vec3(0,0,1))*1.12;
        metal=mix(metal,brass,ferrule*.76);
        float sweep=pow(max(0.,cos(worldH*7.-uTime*.72+seed)),18.);
        metal+=vec3(.11,.040,.010)*sweep;
        metal+=vec3(.22,.085,.022)*edge*.22;
        color=mix(color,metal,cover);
        zbuf=z+.028*n.z;
    }
}
void tgJoint(vec2 p,vec3 node,float seed,inout vec3 color,inout float zbuf){
    vec2 q=p-tgProject(node);
    float radius=.036*(1.0-.08*node.z);
    float d=length(q);
    float aa=max(fwidth(d),.001);
    float cover=1.-smoothstep(radius-aa,radius+aa,d);
    float zside=sqrt(max(0.,1.-d*d/max(radius*radius,.000001)));
    float z=node.z+.041*zside;
    if(cover>0.&&z>zbuf){
        vec3 n=normalize(vec3(q/max(radius,.0001),zside));
        vec3 alloy=studio(vec3(.43,.54,.57),.50,.22,n,vec3(0,0,1))*1.20+vec3(.025,.035,.040);
        float inset=1.-smoothstep(.0025,.0045,abs(d-radius*.58));
        alloy=mix(alloy,vec3(.035,.095,.12),inset*.48);
        float collar=1.-smoothstep(.0018,.0035,abs(d-radius*.82));
        alloy=mix(alloy,studio(vec3(.83,.39,.095),.52,.20,n,vec3(0,0,1))*1.12,collar*.68);
        float bolt=1.-smoothstep(.0035,.0055,d);
        alloy=mix(alloy,vec3(.92,.94,.88),bolt*.78);
        float pin=1.-smoothstep(.0012,.0023,abs(d-radius*.20));
        alloy=mix(alloy,vec3(.12,.25,.28),pin*.72);
        color=mix(color,alloy,cover);
        zbuf=z;
    }
}
void mainImage(out vec4 fragColor,in vec2 pixel){
    vec2 p=uvp(pixel);
    float t=uTime*.24;
    vec2 back=p-vec2(.02,.10);
    float vignette=exp(-dot(p*vec2(.76,.92),p*vec2(.76,.92))*.72);
    vec3 color=vec3(.0010,.0018,.0028)+vec3(.0020,.0035,.0048)*vignette;
    color+=vec3(.0020,.0065,.0080)*exp(-dot(back*vec2(1.10,.92),back*vec2(1.10,.92))*1.65);
    float floorMask=1.-smoothstep(-1.0,-.48,p.y);
    vec2 gridP=vec2(p.x*7.5,(p.y+.48)*20.);
    vec2 gridF=fract(gridP);
    float gx=1.-smoothstep(.0,.018,min(gridF.x,1.-gridF.x));
    float gy=1.-smoothstep(.0,.018,min(gridF.y,1.-gridF.y));
    float grid=max(gx,gy)*floorMask;
    color+=vec3(.003,.009,.012)*grid*.22;
    float horizon=exp(-pow((p.y+.48)*11.,2.));
    color+=vec3(.002,.006,.008)*horizon*.34;
    float radius=length(p*vec2(.92,1.02));
    float reticle=exp(-pow((radius-.94)*46.,2.));
    float reticleFine=exp(-pow((radius-1.015)*90.,2.));
    color+=vec3(.002,.008,.010)*(reticle*.36+reticleFine*.18);
    float sweepLight=.5+.5*sin(uTime*.42+p.x*2.4);
    color+=vec3(.0010,.0030,.0042)*sweepLight*exp(-dot(back*vec2(1.0,.65),back*vec2(1.0,.65))*1.8);
    vec2 floorDelta=(p-vec2(.04,-.79))*vec2(1.35,8.0);
    float floorShadow=exp(-dot(floorDelta,floorDelta));
    color*=1.-.38*floorShadow;

    float depth=-100.;
    for(int i=0;i<3;i++){
        vec3 a=tgNode(i,-1.,t),b=tgNode(i,1.,t);
        vec3 an=tgNode((i+1)%3,-1.,t),bn=tgNode((i+1)%3,1.,t);
        tgCable(p,a,an,.0064,float(i)*1.7,color,depth);
        tgCable(p,b,bn,.0064,float(i)*1.7+1.,color,depth);
        tgCable(p,a,b,.0064,float(i)*1.7+2.,color,depth);
        tgStrut(p,a,bn,.0245,float(i)*2.1,color,depth);
    }
    for(int i=0;i<6;i++){
        vec3 n=tgNode(i%3,i<3?-1.:1.,t);
        tgJoint(p,n,float(i),color,depth);
    }
    fragColor=vec4(tone(color),1.);
}
