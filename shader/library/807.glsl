// Bragg Hologram — pass 3: crisp interference volume, angular Bragg response and spectral diffraction orders.
float bhRoundBox(vec2 p,vec2 b,float r){vec2 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,q.y),0.)-r;}
void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);float t=uTime;
    vec2 q=vec2(p.x+p.y*.19,p.y);
    vec3 col=vec3(.003,.007,.016)+vec3(.014,.027,.046)*exp(-dot(p,p)*1.2);
    float shadow=1.-smoothstep(-.01,.055,bhRoundBox(q-vec2(.035,-.065),vec2(.78,.425),.055));
    col+=vec3(.006,.018,.030)*shadow*.82;
    float sideD=bhRoundBox(q-vec2(.012,-.044),vec2(.77,.405),.045);
    float side=1.-smoothstep(-.002,.009,sideD);
    col=mix(col,vec3(.009,.027,.043),side*.92);
    float plateD=bhRoundBox(q,vec2(.77,.405),.045);
    float plate=1.-smoothstep(-.003,.006,plateD);
    float innerD=bhRoundBox(q,vec2(.715,.352),.028);
    float inner=1.-smoothstep(-.003,.006,innerD);
    vec2 uv=q/vec2(.715,.352);
    float phaseA=34.*dot(uv,normalize(vec2(.92,.39)))+1.1*sin(uv.y*5.2+t*.24);
    float phaseB=34.*dot(uv,normalize(vec2(.92,-.39)))+1.0*sin(uv.x*4.4-t*.20);
    float phaseC=52.*dot(uv,normalize(vec2(.15,1.)))+.55*sin(uv.x*3.1+t*.16);
    float interference=.5+.5*cos(phaseA-phaseB);
    float carrier=.5+.5*cos(phaseA+phaseB);
    float cross=.5+.5*cos(phaseC);
    float bragg=pow(max(0.,.5+.5*cos(phaseA-phaseB+phaseC*.18)),11.);
    float spectral=.5+.5*cos((phaseA-phaseB)*.087+t*.11);
    vec3 spectrum=mix(vec3(.008,.42,.64),vec3(.78,.12,.52),spectral);
    spectrum=mix(spectrum,vec3(1.,.55,.17),sat(carrier*.56+interference*.44));
    float fineA=pow(max(0.,interference),7.);
    float fineB=pow(max(0.,cross),9.);
    float depth=.5+.5*sin(q.y*94.+q.x*23.+t*.40);
    float envelope=exp(-pow((uv.y-.20*sin(uv.x*2.1+t*.08))*2.2,2.));
    vec3 volume=vec3(.004,.020,.038)+spectrum*(.14+.28*interference+.12*carrier);
    volume+=vec3(.13,.31,.36)*fineA*.24+vec3(.07,.21,.28)*fineB*.19;
    volume+=vec3(.34,.56,.61)*bragg*.28;
    volume+=vec3(.04,.15,.20)*(depth-.5)*.48;
    volume+=vec3(.16,.34,.40)*envelope*(.08+.14*interference);
    float layers=1.-smoothstep(.015,.075,abs(sin(q.y*34.+q.x*10.)));
    volume+=vec3(.07,.18,.23)*layers*.075;
    volume+=(noise2(uv*125.)-.5)*.008;
    col=mix(col,volume,inner);
    float glass=1.-smoothstep(.004,.013,abs(plateD));
    float edge=1.-smoothstep(.004,.012,abs(innerD));
    col+=glass*vec3(.18,.58,.70)*.36+edge*vec3(.72,.43,.19)*.74;
    float reflection=exp(-pow((q.x+q.y*.42-.29)*38.,2.))*inner;
    col+=reflection*vec3(.30,.62,.72)*.19;
    float topEdge=exp(-abs(q.y-.395)*160.)*plate;
    float bevel=exp(-abs(q.x-.745)*130.)*plate;
    col+=topEdge*vec3(.48,.78,.83)*.22+bevel*vec3(.27,.56,.67)*.16;
    float incident=seg(p,vec2(-1.62,-.42),vec2(-.58,.12));
    float beamA=exp(-incident*210.)*step(p.x,-.58);
    col+=vec3(.025,.62,.88)*beamA*.42;
    float pulseA=exp(-pow(length(p-vec2(-1.0,-.1))-fract(t*.16)*.62,2.)*220.);
    col+=vec3(.15,.76,.92)*pulseA*.28;
    for(int i=0;i<3;i++){
        float fi=float(i)-1.;
        vec2 end=vec2(1.58,.55+fi*.105);
        float d=seg(p,vec2(.61,.18),end);
        float beam=exp(-d*205.)*step(.61,p.x);
        vec3 tint=i==0?vec3(.88,.22,.62):i==1?vec3(1.,.62,.20):vec3(.16,.62,.92);
        col+=tint*beam*.29;
    }
    float pulseB=exp(-pow(length(p-vec2(.86,.28))-fract(t*.13)*.65,2.)*220.);
    col+=vec3(1.,.52,.22)*pulseB*.25;
    float aperture=exp(-length(q-vec2(-.70,0.))*115.)+exp(-length(q-vec2(.70,0.))*115.);
    col+=aperture*vec3(.65,.88,.92)*.22;
    color=vec4(tone(col),1.);
}