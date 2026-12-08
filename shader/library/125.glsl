
// Per-track constants are baked once so the fragment loop does not repeat
// hash, trigonometric, and procedural-noise work for every pixel.
const vec4 TRACK_A[14]=vec4[14](
    vec4(-0.1676482, 0.0760303, 0.6729992, -0.7396433),
    vec4(-0.2176722, 0.1038015, 0.6840913, -0.7293964),
    vec4(-0.1689925, 0.1245979, -0.9460572, 0.3239997),
    vec4(-0.1809208, 0.1217078, 0.3194387, 0.9476069),
    vec4(-0.1705048, 0.1074264, -0.8832635, -0.4688769),
    vec4(-0.1856333, 0.1299578, 0.8253391, -0.5646374),
    vec4(0.3289168, -0.1969495, 0.2770190, 0.9608644),
    vec4(0.3250713, -0.1911053, 0.9796387, -0.2007688),
    vec4(0.3193386, -0.1991105, 0.8383119, -0.5451910),
    vec4(0.3269258, -0.1874573, -0.9580280, 0.2866746),
    vec4(0.1947474, -0.2520381, 0.4881482, 0.8727608),
    vec4(0.1166345, 0.2099479, 0.9331015, -0.3596131),
    vec4(-0.2295444, -0.0232332, -0.8023574, 0.5968439),
    vec4(0.3399174, 0.1633801, 0.5616063, -0.8274046)
);
const vec4 TRACK_B[14]=vec4[14](
    vec4(0.0541318, 0.5015121, 0.5489928, 0.1788146),
    vec4(0.0616463, 0.6315701, -0.7108428, -0.2213778),
    vec4(0.0530132, 0.4821510, 0.5248991, 0.1680600),
    vec4(0.0606243, 0.6138829, 0.6888320, 0.0726332),
    vec4(0.0589614, 0.5851006, -0.6530141, 0.1559616),
    vec4(0.0676583, 0.7356251, -0.8403335, 0.0349335),
    vec4(0.0744452, 0.8530899, -0.9865118, 0.2698900),
    vec4(0.0517350, 0.4600295, -0.4973700, 0.2339988),
    vec4(0.0692105, 0.7624897, 0.8737650, 0.1804933),
    vec4(0.0715542, 0.8030534, -0.9242443, 0.2513075),
    vec4(0.0593067, 0.5910782, -0.6604529, 0.1398186),
    vec4(0.0733978, 0.8349614, -0.9639520, 0.0837376),
    vec4(0.0669675, 0.7236679, -0.8254534, -0.1648011),
    vec4(0.0564857, 0.5422529, 0.5996924, 0.2440433)
);
const vec4 TRACK_C[14]=vec4[14](
    vec4(0.5974170, -0.0434545, 14.4302419, 0.0055106),
    vec4(0.3226639, -0.0017978, 17.0314028, 0.0054186),
    vec4(0.7580990, 0.0293968, 14.0430205, 0.0053646),
    vec4(0.5090971, 0.0250617, 16.6776572, 0.0078695),
    vec4(0.0560526, 0.0036397, 16.1020123, 0.0056309),
    vec4(0.1075135, 0.0374367, 19.1125028, 0.0084816),
    vec4(0.6638195, 0.0140884, 21.4617974, 0.0103646),
    vec4(0.3033462, 0.0243158, 13.6005897, 0.0048781),
    vec4(0.4181780, 0.0103067, 19.6497948, 0.0092225),
    vec4(0.6204608, 0.0306997, 20.4610688, 0.0080152),
    vec4(0.4784623, -0.0441067, 16.2215638, 0.0053800),
    vec4(0.3458093, 0.0367409, 21.0992282, 0.0098989),
    vec4(0.9944030, -0.0040658, 18.8733586, 0.0091701),
    vec4(0.8683361, 0.0285915, 15.2450571, 0.0070275)
);
const vec4 TRACK_D[14]=vec4[14](
    vec4(0.7082407, 0.5542948, 0.0000000, 0.0000000),
    vec4(0.9257052, 0.8636140, 0.0000000, 0.0000000),
    vec4(0.8601717, 0.6539571, 0.0000000, 0.0000000),
    vec4(0.7616204, 0.6949686, 1.0000000, 0.0000000),
    vec4(0.9982831, 0.8777178, 0.0000000, 0.0000000),
    vec4(0.9914945, 1.0442091, 0.0000000, 0.0000000),
    vec4(0.8824274, 1.0491213, 0.0000000, 0.0000000),
    vec4(0.6859461, 0.5039651, 0.0000000, 0.0000000),
    vec4(0.9719838, 1.0538349, 1.0000000, 0.0000000),
    vec4(0.8404161, 0.9505812, 0.0000000, 0.0000000),
    vec4(0.9351226, 0.8286447, 0.0000000, 0.0000000),
    vec4(0.6998277, 0.8173676, 0.0000000, 0.0000000),
    vec4(0.7608484, 0.7907875, 1.0000000, 0.0000000),
    vec4(0.7481503, 0.6207511, 0.0000000, 0.0000000)
);

vec2 chamberFlow(vec2 q,float t,float phase){
    float ax=q.x*2.7+t*0.11+phase;
    float by=q.y*3.2-t*0.08-phase*0.7;
    float cy=q.y*5.1+t*0.05+phase*1.3;
    float dx=q.x*4.2-t*0.07+phase*0.4;
    float dPsiDx=2.7*cos(ax)*sin(by)-0.42*4.2*sin(cy)*sin(dx);
    float dPsiDy=3.2*sin(ax)*cos(by)+0.42*5.1*cos(cy)*cos(dx);
    return vec2(dPsiDy,-dPsiDx);
}

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/max(1.0,uResolution.y);
    vec2 frameP=p/vec2(max(1.0,aspect),max(1.0,1.0/aspect));
    float radius=length(frameP);
    float angle=atan(frameP.y,frameP.x);
    float chamber=1.0-smoothstep(0.960,0.998,radius);
    float innerMask=1.0-smoothstep(0.80,0.95,radius);

    // A bounded, layered screen-space vapor approximation.
    vec2 slowDrift=vec2(uTime*0.0075,-uTime*0.0048);
    float broad=fb(frameP*2.35+slowDrift+vec2(2.3,-1.7));
    float medium=noise2(frameP*8.2+vec2(-uTime*0.010,uTime*0.007)+broad*1.6);
    float fine=noise2(frameP*19.0+vec2(uTime*0.016,-uTime*0.012)+medium*2.1);
    float fogShape=broad*0.57+medium*0.29+fine*0.14;
    float fogDensity=smoothstep(0.31,0.77,fogShape)*innerMask;
    float vaporFilament=smoothstep(0.60,0.91,medium*0.68+fine*0.32)*innerMask;
    float opticalDepth=fogDensity*0.72+vaporFilament*0.10;
    float transmittance=exp(-opticalDepth);

    vec3 c=vec3(0.0011,0.0033,0.0072);
    c+=vec3(0.009,0.025,0.036)*exp(-radius*radius*1.82);
    c+=vec3(0.022,0.061,0.078)*(1.0-transmittance)*0.72;
    c+=vec3(0.007,0.023,0.032)*vaporFilament*0.38;
    c+=vec3(0.003,0.010,0.016)*fine*fogDensity*0.55;
    c*=1.0-0.29*smoothstep(0.62,1.08,radius);

    // The chamber wall reads as a thin glass seal, not a heavy graphic frame.
    float rimOuter=exp(-pow((radius-0.951)/0.0080,2.0));
    float rimInner=exp(-pow((radius-0.921)/0.0028,2.0));
    float rimSeal=exp(-pow((radius-0.887)/0.0016,2.0));
    float glassArc=0.5+0.5*cos(angle*2.0+0.6+uTime*0.026);
    float glassArc2=0.5+0.5*cos(angle*5.0-1.1-uTime*0.017);
    float glintA=exp(-pow((angle-0.72)/0.105,2.0));
    float glintB=exp(-pow((angle+2.42)/0.145,2.0));
    c+=vec3(0.014,0.048,0.064)*rimOuter*(0.40+0.60*glassArc);
    c+=vec3(0.006,0.019,0.027)*rimInner;
    c+=vec3(0.008,0.027,0.038)*rimSeal*(0.38+0.62*glassArc2);
    c+=vec3(0.052,0.14,0.17)*rimOuter*(glintA*0.46+glintB*0.31);

    float phase72=fract((angle+PI)*11.4591559);
    float phase36=fract((angle+PI)*5.72957795);
    float phase12=fract((angle+PI)*1.90985932);
    float tick72=1.0-smoothstep(0.022,0.076,min(phase72,1.0-phase72));
    float tick36=1.0-smoothstep(0.027,0.084,min(phase36,1.0-phase36));
    float tick12=1.0-smoothstep(0.033,0.096,min(phase12,1.0-phase12));
    float minorBand=smoothstep(0.881,0.886,radius)*(1.0-smoothstep(0.897,0.902,radius));
    float majorBand=smoothstep(0.870,0.879,radius)*(1.0-smoothstep(0.910,0.919,radius));
    c+=vec3(0.006,0.019,0.027)*tick72*minorBand;
    c+=vec3(0.009,0.028,0.037)*(tick36*0.30+tick12*0.68)*majorBand;

    vec2 sourceA=p-vec2(-0.19,0.105);
    vec2 sourceB=p-vec2(0.30,-0.205);
    float sourceRadiusA=length(sourceA);
    float sourceRadiusB=length(sourceB);
    float pulseA=0.91+0.09*sin(uTime*1.25+0.4);
    float pulseB=0.88+0.12*sin(uTime*1.00+2.1);
    float rippleA=exp(-abs(sin(sourceRadiusA*36.0-uTime*1.18))*19.0)*exp(-sourceRadiusA*2.8);
    float rippleB=exp(-abs(sin(sourceRadiusB*30.0-uTime*0.91+1.2))*21.0)*exp(-sourceRadiusB*3.1);
    c+=vec3(0.009,0.034,0.048)*exp(-sourceRadiusA*sourceRadiusA*17.0)*chamber;
    c+=vec3(0.007,0.024,0.035)*exp(-sourceRadiusB*sourceRadiusB*19.0)*chamber;
    c+=vec3(0.011,0.036,0.049)*(rippleA*0.29+rippleB*0.22)*chamber;
    c+=vec3(0.064,0.26,0.35)*exp(-sourceRadiusA*sourceRadiusA*88.0)*pulseA;
    c+=vec3(0.036,0.145,0.205)*exp(-sourceRadiusB*sourceRadiusB*81.0)*pulseB;

    for(int i=0;i<14;i++){
        if(i>=10&&uQuality<0.5)break;
        vec4 A=TRACK_A[i];
        vec4 B=TRACK_B[i];
        vec4 C=TRACK_C[i];
        vec4 D=TRACK_D[i];
        vec2 q=p-A.xy;
        float x=dot(q,A.zw);
        float y=dot(q,vec2(-A.w,A.z));
        float age=fract(uTime*B.x+C.x);
        float birth=smoothstep(0.0,0.085,age);
        float death=1.0-smoothstep(0.82,0.998,age);
        float life=birth*death;
        float growth=smoothstep(0.022,0.275,age);
        float len=B.y*growth;
        if(len<0.022)continue;
        float s=clamp(x/max(len,0.022),0.0,1.0);
        float curve=B.z*s*s+B.w*s*s*s+C.y*s*s*(1.0-s);
        float phase=C.x*6.28318+float(i)*1.73;
        vec2 normal=vec2(-A.w,A.z);
        vec2 fieldPoint=A.xy+A.zw*x+normal*curve;
        vec2 flow=chamberFlow(fieldPoint,uTime,phase);
        float magnetic=(0.026+0.010*sin(uTime*0.29+phase))*sin(PI*s)*sin(1.18*PI*s+phase*0.21);
        float curlBend=dot(flow,normal)*0.0065*sin(PI*s);
        float fineBend=0.0035*sin(7.0*PI*s+uTime*0.22+phase)*sin(PI*s);
        float d=y-curve-magnetic-curlBend-fineBend;
        if(x< -0.025||x>len+0.055||abs(d)>0.112)continue;

        float tail=smoothstep(0.0,0.024,x);
        float tip=1.0-smoothstep(len-0.064,len+0.018,x);
        float taper=tail*tip*life*chamber;
        float localNoise=noise2(vec2(x*24.0+phase,y*15.0+uTime*0.022));
        float modulation=0.80+0.20*localNoise;
        float width=mix(0.0021,0.0037,D.x)*(0.92+0.16*localNoise);
        float core=exp(-(d*d)/(width*width));
        float halo=exp(-abs(d)*35.0);
        float condensate=exp(-abs(d)*8.0);
        float beadPhase=x*C.z/max(len,0.022)+C.x+0.070*sin(x*10.0+phase)+0.024*sin(x*27.0-phase);
        float beadDx=(fract(beadPhase)-0.5)*len/C.z;
        float beadRadius=C.w*(0.82+0.34*noise2(vec2(x*18.0+phase,phase+uTime*0.03)));
        float beadD2=beadDx*beadDx+d*d;
        float bead=exp(-beadD2/(beadRadius*beadRadius));
        float specX=beadDx+beadRadius*0.16;
        float specY=d-beadRadius*0.18;
        float beadSpec=exp(-(specX*specX+specY*specY)*10800.0);
        float headX=len;
        float headY=B.z+B.w;
        float headDx=x-headX;
        float headDy=y-headY;
        float headD2=headDx*headDx+headDy*headDy;
        float headHalo=exp(-headD2*1850.0);
        float headGlow=exp(-headD2*4200.0);
        float headCore=exp(-headD2*29200.0);
        vec3 tint=mix(vec3(0.16,0.76,1.25),vec3(1.30,0.59,0.21),D.z);
        float vaporWake=condensate*(0.0055+0.0020*localNoise);
        float trail=(vaporWake+halo*0.039+core*0.43+bead*0.73)*D.y*taper*modulation;
        c+=tint*trail;
        c+=vec3(0.78,0.92,1.0)*beadSpec*0.17*D.y*taper;
        c+=tint*headHalo*0.065*life*chamber;
        c+=tint*headGlow*0.22*life*chamber;
        c+=vec3(0.91,0.98,1.0)*headCore*0.25*life*chamber;

        if(i==2||i==6||i==11){
            float branchStart=len*(0.46+0.09*D.x);
            float branchT=clamp((x-branchStart)/0.19,0.0,1.0);
            float branchGate=smoothstep(branchStart,branchStart+0.018,x)*(1.0-smoothstep(branchStart+0.17,branchStart+0.20,x));
            float branchCurve=curve+magnetic+curlBend+0.044*branchT+0.012*sin(branchT*PI);
            float branchD=y-branchCurve;
            float branchCore=exp(-(branchD*branchD)*17500.0);
            float branchHalo=exp(-abs(branchD)*32.0);
            c+=tint*(branchCore*0.16+branchHalo*0.026)*branchGate*life*chamber;
        }
    }

    vec2 dustCell=floor(frameP*78.0);
    vec2 dustLocal=fract(frameP*78.0)-0.5;
    float dustSeed=h2(dustCell+vec2(17.0,31.0));
    float dust=exp(-dot(dustLocal,dustLocal)*860.0)*smoothstep(0.984,0.999,dustSeed);
    float scintillation=noise2(frameP*37.0+vec2(uTime*0.014,-uTime*0.011));
    c+=vec3(0.12,0.28,0.36)*dust*chamber*0.07;
    c+=vec3(0.008,0.024,0.032)*scintillation*fogDensity*0.14;
    c+=vec3(0.005,0.015,0.021)*pow(max(0.0,1.0-radius),2.0);
    color=vec4(tone(c),1.0);
}
