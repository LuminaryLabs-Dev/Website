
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

void mainImage(out vec4 color,in vec2 pixel){
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/max(1.0,uResolution.y);
    vec2 frameP=p/vec2(max(1.0,aspect),max(1.0,1.0/aspect));
    float frameR2=dot(frameP,frameP);
    float r2=dot(p,p);
    float vapor=fb(p*1.35+vec2(uTime*0.008,-uTime*0.005));
    float frameMask=1.0-smoothstep(0.92*0.92,0.985*0.985,frameR2);

    vec3 c=vec3(0.0018,0.005,0.0105);
    c+=vec3(0.012,0.031,0.043)*exp(-r2*0.76);
    c+=vec3(0.012,0.033,0.046)*smoothstep(0.31,0.77,vapor)*frameMask;
    c*=1.0-0.13*smoothstep(0.70*0.70,1.12*1.12,frameR2);

    float rimDelta=frameR2-0.944*0.944;
    float glassBand=exp(-rimDelta*rimDelta*1800.0);
    float glassSoft=exp(-rimDelta*rimDelta*220.0);
    c+=vec3(0.010,0.034,0.048)*glassBand+vec3(0.0025,0.009,0.013)*glassSoft;

    vec2 vertexA=vec2(-0.19,0.105);
    vec2 vertexB=vec2(0.30,-0.205);
    vec2 va=p-vertexA;
    vec2 vb=p-vertexB;
    float pulseA=0.82+0.18*sin(uTime*1.45+0.4);
    float pulseB=0.86+0.14*sin(uTime*1.1+2.1);
    c+=vec3(0.012,0.047,0.067)*exp(-dot(va,va)*27.0);
    c+=vec3(0.008,0.028,0.042)*exp(-dot(vb,vb)*30.0);
    c+=vec3(0.07,0.27,0.34)*exp(-dot(va,va)*115.0)*pulseA;
    c+=vec3(0.035,0.13,0.18)*exp(-dot(vb,vb)*105.0)*pulseB;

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
        float growth=smoothstep(0.018,0.215,age);
        float len=B.y*growth;
        if(len<0.022)continue;
        float s=clamp(x/max(len,0.022),0.0,1.0);
        float curve=B.z*s*s+B.w*s*s*s+C.y*s*s*(1.0-s);
        float d=y-curve;
        if(x< -0.025||x>len+0.055||abs(d)>0.078)continue;

        float tail=smoothstep(0.0,0.026,x);
        float tip=1.0-smoothstep(len-0.054,len+0.018,x);
        float lifetime=smoothstep(0.012,0.092,age)*(1.0-smoothstep(0.68,0.97,age));
        float taper=tail*tip*lifetime*frameMask;
        float coreWidth=mix(0.0027,0.0045,D.x);
        float core=exp(-(d*d)/(coreWidth*coreWidth));
        float halo=exp(-abs(d)*52.0);
        float vaporTrail=exp(-abs(d)*15.0);

        float lattice=x*C.z/max(len,0.022)+C.x;
        float beadDx=(fract(lattice)-0.5)*len/C.z;
        float beadD2=beadDx*beadDx+d*d;
        float bead=exp(-beadD2/(C.w*C.w));
        float specDx=beadDx+C.w*0.20;
        float specDy=d-C.w*0.22;
        float beadSpec=exp(-(specDx*specDx+specDy*specDy)*11025.0);

        float headS=smoothstep(0.02,0.215,age);
        float headX=len*headS;
        float headY=B.z*headS*headS+B.w*headS*headS*headS+C.y*headS*headS*(1.0-headS);
        float headDx=x-headX;
        float headDy=y-headY;
        float headD2=headDx*headDx+headDy*headDy;
        float headGlow=exp(-headD2*5184.0);
        float headCore=exp(-headD2*36100.0);

        vec3 tint=mix(vec3(0.17,0.70,1.13),vec3(1.16,0.54,0.20),D.z);
        c+=tint*(vaporTrail*0.0045+halo*0.038+core*0.34+bead*0.98)*D.y*taper;
        c+=vec3(0.80,0.93,1.0)*beadSpec*0.19*D.y*taper;
        c+=tint*headGlow*0.26*lifetime*frameMask;
        c+=vec3(0.72,0.90,1.0)*headCore*0.22*lifetime*frameMask;
    }

    color=vec4(tone(c),1.0);
}
