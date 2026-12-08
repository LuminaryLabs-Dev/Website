// Three analog traces glow as a swept relay beam passes over them.
float relayAA(float d,float w){return 1.0-smoothstep(w,w+max(fwidth(d),0.00075),d);}
float relayShape(float phase,float channel){
    if(channel<0.5) return sin(phase);
    if(channel<1.5) return tanh(2.35*sin(phase)+0.12*sin(3.0*phase));
    return (2.0/PI)*asin(clamp(sin(phase),-1.0,1.0));
}
float relaySignal(float x,float channel,float t){
    float rate=mix(1.16,1.58,channel*0.5);
    float phase=x*18.0-t*rate+channel*0.92;
    phase+=0.090*sin(x*3.8+t*0.34+channel*1.7);
    phase+=0.024*sin(x*10.5-t*0.68+channel*2.4);
    phase+=0.018*sin(x*1.7+t*0.17+channel*2.1);
    float shape=relayShape(phase,channel);
    float envelope=0.94+0.06*sin(t*0.58+channel*1.9);
    float amplitude=(0.153+0.010*sin(t*0.71+channel*1.8))*envelope;
    float center=(1.0-channel)*0.59;
    return center+amplitude*shape+0.007*sin(phase*0.5+t*0.29+channel);
}
vec3 relayHue(float channel){
    if(channel<0.5) return vec3(1.0,0.48,0.14);
    if(channel<1.5) return vec3(0.72,1.0,0.30);
    return vec3(0.055,0.92,0.65);
}
void mainImage(out vec4 color,in vec2 pixel){
    float aspect=uResolution.x/uResolution.y;
    vec2 raw=uvp(pixel);
    vec2 p=vec2(raw.x/max(aspect,1.0),raw.y*min(aspect,1.0));
    float glassRadius=dot(p,p);
    p*=1.0+0.009*glassRadius;
    float t=uTime;
    vec3 c=vec3(0.0018,0.0052,0.0065);

    float lens=exp(-dot(p*vec2(0.72,1.0),p*vec2(0.72,1.0))*1.75);
    float glareShape=max(0.0,1.0-length((p-vec2(-0.58,0.78))*vec2(0.78,1.8)));
    float glare=glareShape*glareShape*glareShape*glareShape*glareShape;
    c+=vec3(0.0030,0.0090,0.0105)*lens;
    c+=vec3(0.012,0.027,0.026)*glare;
    float sheenAxis=(p.x*0.48+p.y*0.88+0.54)*4.0;
    float glassSheen=exp(-sheenAxis*sheenAxis)*smoothstep(-0.82,0.30,p.y);
    c+=vec3(0.0025,0.010,0.009)*glassSheen;

    vec2 cell=abs(fract((p+1.0)*vec2(16.0,12.0)+0.5)-0.5);
    float gx=1.0-smoothstep(0.0,max(fwidth(cell.x)*1.2,0.001),cell.x);
    float gy=1.0-smoothstep(0.0,max(fwidth(cell.y)*1.2,0.001),cell.y);
    float minor=max(gx,gy);
    vec2 majorCell=abs(fract((p+1.0)*vec2(4.0,3.0)+0.5)-0.5);
    float mx=1.0-smoothstep(0.0,max(fwidth(majorCell.x)*1.35,0.001),majorCell.x);
    float my=1.0-smoothstep(0.0,max(fwidth(majorCell.y)*1.35,0.001),majorCell.y);
    float major=max(mx,my);
    c+=vec3(0.0042,0.015,0.016)*minor;
    c+=vec3(0.010,0.034,0.034)*major;

    float edge=min(min(0.94-abs(p.x),0.86-abs(p.y)),1.0);
    float frame=relayAA(abs(edge),0.0020);
    c+=vec3(0.035,0.105,0.095)*frame;
    for(int i=0;i<17;i++){
        float k=float(i);
        float x=-0.90+0.1125*k;
        float majorTick=1.0-step(0.5,mod(k,4.0));
        float len=mix(0.009,0.019,majorTick);
        float dx=relayAA(abs(p.x-x),0.0012);
        float top=1.0-smoothstep(0.0015,0.0045,abs(p.y-(0.815-len*0.5)));
        float bottom=1.0-smoothstep(0.0015,0.0045,abs(p.y-(-0.815+len*0.5)));
        c+=vec3(0.035,0.11,0.095)*dx*(top+bottom);
    }

    float sweepPhase=fract(t*0.115);
    float sweepEase=sweepPhase*sweepPhase*(3.0-2.0*sweepPhase);
    float sweepX=mix(-0.94,0.94,sweepEase);
    float sweepOn=smoothstep(0.0,0.035,sweepPhase)*(1.0-smoothstep(0.91,1.0,sweepPhase));
    float beam=exp(-abs(p.x-sweepX)*108.0)*sweepOn;
    float beamAura=exp(-abs(p.x-sweepX)*19.0)*sweepOn;
    float behindBeam=max(sweepX-p.x,0.0);
    float beamTrail=exp(-behindBeam*2.15);
    float beamTail=exp(-behindBeam*6.5)*smoothstep(0.0,0.025,sweepX-p.x);
    c+=vec3(0.10,0.72,0.50)*(0.52*beam+0.070*beamAura+0.025*beamTail);

    for(int i=0;i<3;i++){
        float k=float(i);
        float center=(1.0-k)*0.59;
        vec3 hue=relayHue(k);
        float axis=relayAA(abs(p.y-center),0.00135);
        c+=vec3(0.010,0.033,0.031)*axis;

        float y=relaySignal(p.x,k,t);
        float slope=clamp(dFdx(y)/max(0.0001,dFdx(p.x)),-2.0,2.0);
        float distance=abs(p.y-y)*inversesqrt(1.0+slope*slope);
        float core=relayAA(distance,0.0033);
        float bloomNear=exp(-distance*42.0);
        float bloomFar=exp(-distance*12.5);
        float memory=0.52+0.32*beamTrail+0.16*beamTail;
        c+=hue*memory*(0.98*core+0.20*bloomNear+0.058*bloomFar);

        float oldY1=relaySignal(p.x+0.092,k,t-0.12);
        float oldY2=relaySignal(p.x+0.184,k,t-0.24);
        float echo1=exp(-abs(p.y-oldY1)*51.0);
        float echo2=exp(-abs(p.y-oldY2)*57.0);
        float echoMemory=0.72*beamTrail+0.28*beamTail;
        c+=hue*(0.088*echo1+0.030*echo2)*echoMemory;

        float packetPhase=fract(t*(0.185+0.025*k)+k*0.29);
        float packetX=mix(-0.91,0.91,packetPhase);
        float packetY=relaySignal(packetX,k,t);
        vec2 packetDelta=vec2((p.x-packetX)*aspect,p.y-packetY);
        float packetD=length(packetDelta);
        float packetCore=exp(-packetD*165.0);
        float packetGlow=exp(-packetD*34.0);
        float packetRing=relayAA(abs(packetD-0.020),0.0020);
        float packetWake=exp(-max(packetX-p.x,0.0)*4.2)*exp(-abs(p.y-packetY)*46.0);
        c+=hue*(0.92*packetCore+0.22*packetGlow+0.18*packetRing+0.040*packetWake);

        float contact=exp(-abs(p.x-sweepX)*120.0)*exp(-abs(p.y-y)*74.0)*sweepOn;
        c+=hue*0.82*contact;

        for(int side=0;side<2;side++){
            float sx=side==0?-0.925:0.925;
            vec2 socketDelta=vec2((p.x-sx)*aspect,p.y-center);
            float socketD=length(socketDelta);
            float socketRing=relayAA(abs(socketD-0.015),0.0018);
            float socketCore=exp(-socketD*100.0);
            c+=hue*(0.095*socketRing+0.11*socketCore);
        }
    }

    float scan=0.978+0.022*cos(pixel.y*PI);
    float aperture=0.993+0.007*cos(pixel.x*PI);
    float vignette=1.0-0.22*smoothstep(0.50,1.40,length(p*vec2(0.92,1.0)));
    c*=scan*aperture*vignette;
    color=vec4(tone(c),1.0);
}
