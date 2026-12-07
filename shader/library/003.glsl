// Obsidian Circuit — layered semiconductor packages, directional signal trains and filtered perspective.
float ocBox(vec2 p,vec2 b){vec2 d=abs(p)-b;return length(max(d,0.))+min(max(d.x,d.y),0.);}
float ocMask(float d,float aa){return 1.-smoothstep(-aa,aa,d);}
float ocLine(float d,float r,float aa){return ocMask(abs(d)-r,aa);}
void mainImage(out vec4 color,in vec2 px){
    vec2 p=(2.*px-uResolution)/max(1.,uResolution.y);
    float depth=max(.085,p.y+1.04);
    vec2 q=vec2((p.x+.10)*3.4/depth,4.8/depth+uTime*.36);
    q=rot(.09)*q;
    float aa=max(.0015,.55*max(length(dFdx(q)),length(dFdy(q))));
    float detail=1.-smoothstep(.045,.15,aa),fine=(1.-smoothstep(.018,.075,aa))*mix(.65,1.,clamp(uQuality,0.,1.));
    vec2 id=floor(q),f=fract(q)-.5;
    float h=h2(id),chip=step(.61,h);
    vec2 macro=fract(q/4.)*4.-2.;
    vec2 m=macro-vec2(.30,-.13);
    float mainChip=ocMask(ocBox(m,vec2(.64,.58)),aa);
    float mainFrame=ocMask(ocBox(m,vec2(.83,.76)),aa);
    float mainShadow=ocMask(ocBox(m-vec2(.07,-.09),vec2(.89,.81)),aa);
    float bx=ocBox(f,vec2(.29,.29));
    float die=ocMask(bx,aa)*chip*(1.-mainFrame);
    float shadow=ocMask(ocBox(f-vec2(.035,-.045),vec2(.34,.34)),aa)*chip;
    float edge=ocLine(bx,.012,aa)*chip*(1.-mainFrame)*detail;
    float core=ocMask(ocBox(f,vec2(.205,.205)),aa)*die;
    vec2 a=abs(f);
    float pinX=ocLine(fract((f.y+.5)*9.)-.5,.17,aa*9.)*ocMask(abs(a.x-.32)-.055,aa)*ocMask(a.y-.24,aa);
    float pinY=ocLine(fract((f.x+.5)*9.)-.5,.17,aa*9.)*ocMask(abs(a.y-.32)-.055,aa)*ocMask(a.x-.24,aa);
    float pins=max(pinX,pinY)*chip*fine*(1.-mainFrame);
    // Main traces meet at cell boundaries; auxiliary rails are globally continuous.
    float wire=min(abs(f.x),abs(f.y));
    float rail=min(abs(a.x-.42),abs(a.y-.42));
    float cross=ocLine(wire,.011,aa)*detail*(1.-die)*(1.-mainFrame);
    float aux=ocLine(rail,.007,aa)*fine*(1.-mainFrame);
    float glow=exp(-wire*35.)*detail*(1.-die)*(1.-mainFrame);
    float via=ocLine(length(f)-.065,.009,aa)*detail*(1.-die)*(1.-mainFrame);
    // Separate signal trains follow their respective axes, not a tile-local random flash.
    float trainV=fract(q.y*.23-uTime*.43+h2(vec2(id.x,17.))*.45);
    float trainH=fract(q.x*.18+uTime*.30+h2(vec2(29.,id.y))*.45);
    float pulseV=smoothstep(.04,.14,trainV)*(1.-smoothstep(.22,.48,trainV));
    float pulseH=smoothstep(.04,.13,trainH)*(1.-smoothstep(.18,.42,trainH));
    float axisV=ocLine(f.x,.015,aa),axisH=ocLine(f.y,.015,aa);
    float pulse=max(pulseV*axisV,pulseH*axisH)*detail*(1.-die)*(1.-mainFrame);
    float corePulse=.5+.5*cos(6.28318*(q.y*.25-uTime*.36+q.x*.0625));
    vec3 c=mix(vec3(.003,.005,.008),vec3(.009,.014,.019),h);
    c*=1.-.60*max(shadow,mainShadow);
    c+=aux*vec3(.052,.025,.009)+cross*vec3(.028,.09,.115)+glow*vec3(.005,.036,.06);
    c+=pulse*vec3(.045,.65,.96)+glow*max(pulseV,pulseH)*vec3(.006,.025,.045);
    c+=via*vec3(.22,.085,.024);
    float bevel=ocMask(ocBox(f,vec2(.29)),aa)-ocMask(ocBox(f,vec2(.265)),aa);
    c=mix(c,vec3(.012,.016,.023)+vec3(.012,.018,.025)*sat(.5+f.y-f.x),die);
    c+=bevel*chip*(1.-mainFrame)*detail*mix(vec3(.012,.015,.02),vec3(.10,.15,.19),sat(.5+2.*(f.y-f.x)));
    c+=edge*vec3(.045,.085,.11)+pins*mix(vec3(.11,.052,.02),vec3(.39,.24,.10),sat(.5+f.y-f.x));
    c=mix(c,vec3(.006,.010,.014)+vec3(.012,.022,.035)*sat(.5+f.y),core);
    float micro=ocLine(fract(f.x*21.)-.5,.07,aa*21.)*core*fine;
    c+=micro*vec3(.018,.032,.045);
    float frameBevel=mainFrame-ocMask(ocBox(m,vec2(.80,.73)),aa);
    c=mix(c,vec3(.015,.019,.026)+vec3(.013,.018,.024)*sat(.5+m.y-m.x),mainFrame);
    c+=frameBevel*detail*mix(vec3(.02,.025,.035),vec3(.14,.18,.22),sat(.5+m.y-m.x));
    c+=ocLine(ocBox(m,vec2(.82,.75)),.012,aa)*detail*vec3(.10,.18,.22);
    c=mix(c,vec3(.007,.013,.022),mainChip);
    float dieRim=ocLine(ocBox(m,vec2(.60,.54)),.015,aa)*detail;
    c+=dieRim*vec3(.08,.25,.32);
    float mPins=ocLine(fract(m.x*12.)-.5,.18,aa*12.)*ocMask(abs(abs(m.y)-.70)-.055,aa)*ocMask(abs(m.x)-.60,aa);
    mPins=max(mPins,ocLine(fract(m.y*12.)-.5,.18,aa*12.)*ocMask(abs(abs(m.x)-.75)-.05,aa)*ocMask(abs(m.y)-.54,aa));
    c+=mPins*fine*mix(vec3(.16,.07,.025),vec3(.45,.25,.085),sat(.5+m.y-m.x));
    float diePattern=ocLine(ocBox(m,vec2(.39,.30)),.009,aa)*mainChip*detail;
    float inner=ocMask(ocBox(m,vec2(.34,.26)),aa);
    c+=diePattern*vec3(.04,.14,.20)+inner*vec3(.008,.018,.025);
    c+=ocLine(fract(m.x*18.)-.5,.08,aa*18.)*inner*fine*vec3(.035,.067,.09);
    float bus=ocLine(abs(m.y)-.18,.008,aa)*inner*fine;
    float scan=exp(-abs(m.x-.29*sin(uTime*.85+floor(q.y/4.)))*22.)*inner*detail;
    c+=bus*vec3(.06,.15,.20)+scan*vec3(.025,.20,.27);
    c+=inner*corePulse*vec3(.006,.024,.038);
    // A broad anisotropic sheen differentiates the dark die from the copper pads.
    float sheen=exp(-abs(m.y+.65*m.x-.30)*9.)*mainChip*detail;
    c+=sheen*vec3(.014,.026,.038);
    float fog=exp(-.21/depth)*smoothstep(.16,.44,depth);
    c=mix(vec3(.0015,.004,.008),c,fog);
    c*=1.-.22*smoothstep(.2,1.6,abs(p.x));
    color=vec4(tone(c),1.);
}
