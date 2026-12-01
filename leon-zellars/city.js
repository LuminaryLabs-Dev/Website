// The skyline is built from seeded city blocks. A second pass splits only the city's color channels.
(() => {
  const canvas = document.querySelector('#city');
  const stage = canvas.parentElement;
  const gl = canvas.getContext('webgl', { alpha: false, antialias: false });
  if (!gl) return;
  const motion = matchMedia('(prefers-reduced-motion: reduce)');
  const pointer = [0, 0];
  let scheduled = 0;
  const levels = { bass: 0, highs: 0 };
  function program(vertex, fragment) {
    const p = gl.createProgram();
    for (const [type, source] of [[gl.VERTEX_SHADER, vertex], [gl.FRAGMENT_SHADER, fragment]]) {
      const shader = gl.createShader(type);
      gl.shaderSource(shader, source);
      gl.compileShader(shader);
      if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS)) throw Error(gl.getShaderInfoLog(shader));
      gl.attachShader(p, shader);
    }
    gl.linkProgram(p);
    if (!gl.getProgramParameter(p, gl.LINK_STATUS)) throw Error(gl.getProgramInfoLog(p));
    return p;
  }
  // Blend the portrait and widescreen camera rigs. The post pass uses the same depth convention.
  const BuildingType = Object.freeze({
    DECO: 0, CURTAIN_WALL: 1, BRICK_LOFT: 2, BALCONY: 3, BRUTALIST: 4, INDUSTRIAL: 5
  });
  const typeCount = Object.keys(BuildingType).length;
  const cameraModel = `float wideView(float aspect){return smoothstep(.65,1.50,aspect);}
    float setback(float aspect){return mix(15.,20.,wideView(aspect));}
    const float impactZ=20.;
    // These viewport-relative dimensions also position the flying sparks and the control.
    float discDiameter(float aspect){return min(.40*aspect,.56);}
    vec3 discCameraCenter(float aspect){
      float lens=mix(1.30,1.42,wideView(aspect));
      float depth=setback(aspect)+impactZ;
      float fromTop=max(.18,.035+.425*discDiameter(aspect));
      return vec3(aspect/3.,1.-2.*fromTop-.24,0.)*depth/lens+vec3(0.,0.,depth);
    }
    vec3 impactPoint(float aspect){
      return vec3(discCameraCenter(aspect).x,.32,impactZ);
    }`;
  const avenueHalf=7.5, sideHalf=1.9, crossHalf=2.3;
  const blockWidth=4*6.8+5., streetOrigin=avenueHalf+1.-sideHalf;
  const crossPeriod=30, crossOrigin=1, nearRows=26, totalRows=72;
  const travelLength=720, tileWidth=2*blockWidth, boundary=streetOrigin+tileWidth;
  function crossDistance(z){
    return Math.abs(z-crossOrigin-Math.round((z-crossOrigin)/crossPeriod)*crossPeriod);
  }
  function rowFront(row){return 4+8*row+6*Math.floor(row/3);}
  function columnFront(i){return sideHalf+.55+blockWidth*Math.floor(i/4)+6.8*(i%4);}
  // Close surfaces keep fine depth precision for occluding the CD and shafts.
  const sceneDepth=`float packDepth(float z){return z<240.?z/300.:.8+.2*clamp((z-240.)/800.,0.,1.);}
    float unpackDepth(float a){return a<.8?a*300.:240.+(a-.8)*4000.;}`;
  const atmosphere=`vec3 skyAir(vec2 uv){
    float haze=exp(-abs(uv.y-.62)*7.);
    vec3 c=mix(vec3(.030,.044,.11),vec3(.55,.455,.535),haze);
    c+=vec3(.26,.14,.085)*exp(-length((uv-vec2(.72,.59))*vec2(3.2,6.)));
    return c;
  }`;
  // Orthographic light space shared by the caster and receiver shaders.
  const sunSpace=`const vec3 sunDirection=vec3(-.612,.381,-.693);
    vec3 projectSun(vec3 world){
      vec3 p=world-vec3(0.,6.,64.);
      vec3 right=normalize(cross(sunDirection,vec3(0.,1.,0.)));
      vec3 up=normalize(cross(right,sunDirection));
      return .5+vec3(dot(p,right)/194.,dot(p,up)/90.,-dot(p,sunDirection)/230.);
    }`;
  // Distance changes amplitude only. Every parcel uses the disc's current beat envelope.
  const pulseGain = `float localGain(vec2 location,vec2 footprint){
    return .70+1.30*exp(-distance(location,footprint)/45.);
  }`;
  // Scroll a smoothly interpolated random field through fixed world-space light positions.
  const lightField = `float cellLight(vec2 cell){
    vec3 p=fract(vec3(cell.xyx)*vec3(.1031,.1030,.0973));
    p+=dot(p,p.yzx+33.33);
    return fract((p.x+p.y)*p.z);
  }
  float lightGain(vec2 position,float seconds){
    vec2 p=position*.082+seconds*vec2(.31,-.19);
    vec2 cell=floor(p), f=fract(p);
    f=f*f*(3.-2.*f);
    float a=mix(cellLight(cell),cellLight(cell+vec2(1.,0.)),f.x);
    float b=mix(cellLight(cell+vec2(0.,1.)),cellLight(cell+vec2(1.)),f.x);
    return mix(.34,1.55,mix(a,b,f.y));
  }`;
  const districtVertex=`attribute vec3 point, lot, surfaceNormal;
attribute vec4 facade;
uniform float aspect, trafficTime, districtOffset, impact;
uniform vec4 look;
uniform vec2 eye;
uniform float spectrum[8], lightBands[8];
varying vec4 face;
varying float distanceZ;
varying vec4 musicLight;
varying vec4 geometry;
varying vec3 worldPoint,toEye;

${cameraModel}
${sunSpace}
${pulseGain}
${lightField}
// The two traffic phases share one clock. Each platoon advances one block
// per cycle; smooth acceleration leaves the junction clear at phase changes.
float blockProgress(float clock,float phase){
  float cycles=(clock-phase)/14.;
  float u=clamp(fract(cycles)*14./6.75,0.,1.);
  return floor(cycles)+u*u*(3.-2.*u);
}
void main(){
  vec3 pos=point;
  float wide=wideView(aspect), back=setback(aspect), lens=mix(1.30,1.42,wide);
  vec2 origin=impactPoint(aspect).xz;
  pos.x+=districtOffset;
  musicLight=vec4(0.,0.,0.,1.);
  geometry=vec4(surfaceNormal,step(.001,lot.z));
  if(lot.z>0.){
    vec2 parcel=lot.xy+vec2(districtOffset,0.);
    // Rest height selects two neighboring registers, consistently across all districts.
    float registerIndex=clamp(7.-2.45*log2(max(1.,lot.z/2.5)),0.,7.);
    int reg=int(registerIndex);
    float drive=mix(spectrum[reg],spectrum[int(min(7.,float(reg+1)))],fract(registerIndex));
    float pulse=3.*drive*(.76+.24*impact)*localGain(parcel,origin);
    float vertical=2.*smoothstep(2.,5.,registerIndex)-1.;
    float lift=pulse*vertical*min(1.35+.10*lot.z,.29*lot.z);
    // Ease extreme downward hits so a tower keeps its silhouette and upright normals.
    if(lift<-.5*lot.z){
      float excess=-lift/lot.z-.5;
      lift=-lot.z*(.5+.32*excess/(.32+excess));
    }
    float lean=.72*pulse*(1.-abs(vertical));
    float weight=min(pos.y/lot.z,1.2);
    if(pos.y<1.2*lot.z) geometry.y=(geometry.y-geometry.x*lean/lot.z)/(1.+lift/lot.z);
    pos.xy+=vec2(lean,lift)*weight;
    float screenX=.5+.5*lens*(lot.x+districtOffset-eye.x)/((lot.y+back)*aspect);
    float band=min(7.,floor(clamp((screenX-.04)/.92,0.,1.)*8.));
    float energy=lightBands[int(band)];
    vec3 tint=.61+.39*cos(6.283*(look.x+.66-.94*band/7.+vec3(0.,.667,.333)));
    musicLight=vec4(tint*energy,lightGain(parcel,trafficTime));
  }else{
    vec2 road=pos.xz;
    if(lot.z<0.){
      bool lateral=lot.z<=-3.;
      float direction=lateral?(lot.z== -4.?1.:-1.):sign(lot.x);
      if(lateral){
        // Anchor encodes lane center and start position within a repeating tile.
        float phase=7.+.5*fract(sin(floor((lot.y+2.)/30.)*7.3)*53.);
        float x=mod(lot.x+direction*${blockWidth.toFixed(2)}*blockProgress(trafficTime,phase)+${blockWidth.toFixed(2)},${tileWidth.toFixed(2)})-${blockWidth.toFixed(2)};
        pos.x+=x-lot.x;
        road=vec2(x+districtOffset,lot.y);
      }else{
        float phase=.38*fract(abs(lot.x)*.37);
        float z=mod(lot.y+direction*${crossPeriod.toFixed(1)}*blockProgress(trafficTime,phase)+8.,${travelLength.toFixed(1)})-8.;
        pos.z+=z-lot.y;
        road=vec2(lot.x,z);
      }
    }
    float pulse=impact*localGain(road,origin);
    float bend=pulse*(1.-smoothstep(${avenueHalf.toFixed(1)},${(avenueHalf+4).toFixed(1)},abs(road.x)));
    pos.x+=.56*bend;
    pos.y+=.77*bend;
    if(lot.z<0.) pos.y+=1.05*pulse;
  }
  float z=pos.z+back;
  vec2 view=pos.xy-vec2(eye.x,mix(21.5,31.5,wide)+eye.y);
  worldPoint=pos;toEye=vec3(-view,-z);
  #ifdef CASTING
  gl_Position=vec4(projectSun(pos)*2.-1.,1.);
  #else
  gl_Position=vec4(view.x*lens/aspect,view.y*lens+z*.24,z*.997-.7,z);
  #endif
  face=facade;
  if(facade.w==3.)face.xy=point.xz;
  distanceZ=z;
}`;
  const shadowCaster=program('#define CASTING\n'+districtVertex,`precision highp float;
    void main(){
      float depth=gl_FragCoord.z;
      gl_FragColor=vec4(floor(depth*255.)/255.,fract(depth*255.),0.,1.);
    }`);
  const ground=program(districtVertex,`precision highp float;
    varying vec4 face; varying float distanceZ; varying vec4 musicLight;
varying vec4 geometry;
varying vec3 worldPoint,toEye;
    ${sunSpace}
    uniform sampler2D shadowMap;
    uniform bool shadowsReady;
    float sunTap(vec2 uv,float depth){
      return step(depth,dot(texture2D(shadowMap,uv).rg,vec2(1.,1./255.)));
    }
    float sunVisibility(vec3 world,vec3 normal){
      if(!shadowsReady || world.z>170. || abs(world.x)>72.)return 1.;
      vec3 sc=projectSun(world+.12*normal);
      vec2 border=min(sc.xy,1.-sc.xy);
      float weight=smoothstep(.008,.06,min(border.x,border.y))*
        (1.-smoothstep(59.,72.,abs(world.x)))*(1.-smoothstep(136.,170.,world.z));
      vec2 texel=vec2(1./1024.);
      float depth=sc.z-.0012;
      float pcf=.25*(sunTap(sc.xy+vec2(-.8,-.4)*texel,depth)+sunTap(sc.xy+vec2(.4,-.8)*texel,depth)+
        sunTap(sc.xy+vec2(.8,.4)*texel,depth)+sunTap(sc.xy+vec2(-.4,.8)*texel,depth));
      return mix(1.,pcf,weight);
    }
    uniform vec2 pixel; uniform sampler2D cityProbe,signAtlas,wallColor,wallSurface; uniform bool masonryReady; uniform bool probeReady;
    ${atmosphere}
    ${sceneDepth}
    const float avenueHalf=${avenueHalf.toFixed(2)}, sideHalf=${sideHalf.toFixed(2)}, crossHalf=${crossHalf.toFixed(2)};
    float crossing(float z){return abs(mod(z-${crossOrigin.toFixed(1)}+15.,${crossPeriod.toFixed(1)})-15.);}
    vec3 streets(vec2 world){
      float x=abs(world.x), z=world.y;
      float cross=crossing(z),side=abs(mod(x-${streetOrigin.toFixed(2)}+${(blockWidth/2).toFixed(2)},${blockWidth.toFixed(2)})-${(blockWidth/2).toFixed(2)});
      if(x<avenueHalf+4.)side=100.;
      float arterial=x-avenueHalf, local=side-sideHalf, lateral=cross-crossHalf;
      float edge=min(arterial,min(local,lateral));
      float aa=clamp(distanceZ*.00055,.035,.55);
      vec3 asphalt=mix(vec3(.128,.130,.158),vec3(.083,.089,.118),1.-smoothstep(-aa,aa,arterial));
      vec3 paving=vec3(.18,.175,.19)+.025*step(.91,fract(z*.67));
      vec3 c=mix(asphalt,paving,smoothstep(-aa,aa,edge));
      // Brass-rimmed terrazzo stars run along both theatre-district sidewalks.
      vec2 starPoint=vec2(arterial-.84,mod(z+.1,1.72)-.86);
      float ang=atan(starPoint.y,starPoint.x)+1.5708;
      float sector=mod(ang+.628319,1.256637)-.628319;
      float radius=.35*.382*cos(.314159)/cos(1.256637-abs(sector));
      float outline=length(starPoint)-radius;
      float terrazzo=(1.-smoothstep(-.025,.030+aa*.32,outline))*smoothstep(crossHalf+.2,crossHalf+.5,cross);
      c=mix(c,mix(vec3(.61,.29,.29),vec3(.83,.62,.35),smoothstep(-.065,-.022,outline)),terrazzo);
      float curb=1.-smoothstep(.06,.18+aa,abs(edge-.12));
      c+=vec3(.34,.32,.30)*curb;
      float openJunction=smoothstep(crossHalf+.45,crossHalf+.85,cross);
      float dash=smoothstep(.16,.25,fract(z/4.8))*(1.-smoothstep(.66,.76,fract(z/4.8)));
      float stripe=1.-smoothstep(.055,.10+aa,abs(x-avenueHalf*.5));
      float yellow=1.-smoothstep(.040,.080+aa,abs(x-.13));
      c+=openJunction*(vec3(.40,.37,.34)*stripe*dash+vec3(.68,.49,.19)*yellow);
      float crossDash=1.-smoothstep(.045,.10+aa,cross);
      c+=vec3(.48,.37,.24)*crossDash*step(.60,fract(world.x/4.6))*smoothstep(.35,.85,min(arterial,local));
      float localDash=(1.-smoothstep(.04,.10+aa,side))*step(.61,fract(z/4.2));
      c+=vec3(.34,.32,.28)*localDash*openJunction;
      float stopBar=(1.-smoothstep(.065,.13+aa,abs(arterial-1.05)))*(1.-smoothstep(-.28,-.1,lateral));
      c+=vec3(.48,.46,.42)*stopBar;
      float zebras=(1.-smoothstep(.42,.55+aa,abs(cross-crossHalf-.93)))*step(.33,fract((world.x+.11)/.94));
      c+=vec3(.47,.44,.40)*zebras*(1.-smoothstep(-.35,-.1,arterial));
      for(int i=0;i<2;i++){
        float signX=float(i)*2.-1.;
        float dz=mod(z+3.-float(i)*6.,12.)-6.;
        vec2 delta=vec2(world.x-signX*(avenueHalf-1.15),dz);
        float pool=exp(-dot(delta*vec2(.53,.42),delta*vec2(.53,.42)));
        if(crossing(z-dz)>crossHalf+1.)c+=vec3(.39,.225,.10)*pool;
      }
      return c;
    }
    float hash(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
    struct Surface {
      vec3 albedo, normal, emission;
      float metal, rough, ao;
    };
    vec3 probe(vec3 dir,float level){
      if(!probeReady){
        return mix(vec3(.075,.065,.09),vec3(.39,.37,.49),smoothstep(-.4,.65,dir.y));
      }
      vec2 uv=vec2(atan(dir.z,dir.x)*.159154943+.5,asin(clamp(dir.y,-1.,1.))*.318309886+.5);
      vec2 coord=(vec2(1.,1.+66.*level)+uv*vec2(128.,64.))/vec2(130.,462.);
      vec4 tap=texture2D(cityProbe,coord);
      return tap.rgb*(4.*tap.a);
    }
    vec3 fresnel(vec3 f0,float cosine){
      float m=1.-clamp(cosine,0.,1.),m2=m*m;
      return f0+(1.-f0)*m2*m2*m;
    }
    vec3 directLight(Surface m,vec3 v,vec3 l,vec3 radiance,vec3 f0){
      float nl=max(dot(m.normal,l),0.),nv=max(dot(m.normal,v),.001);
      if(nl<=0.)return vec3(0.);
      vec3 h=normalize(l+v),F=fresnel(f0,dot(v,h));
      float nh=max(dot(m.normal,h),0.),alpha=m.rough*m.rough,a2=alpha*alpha;
      float den=nh*nh*(a2-1.)+1.;
      float D=a2/max(.000001,3.14159*den*den);
      float smith=.5/max(.0001,nl*sqrt(nv*nv*(1.-a2)+a2)+nv*sqrt(nl*nl*(1.-a2)+a2));
      return radiance*nl*((1.-F)*(1.-m.metal)*m.albedo*.318309886+D*smith*F);
    }
    vec3 indirectLight(Surface m,vec3 v,vec3 f0){
      float nv=max(.001,dot(m.normal,v)), level=m.rough*5.;
      vec3 r=reflect(-v,m.normal);
      vec3 env=mix(probe(r,floor(level)),probe(r,min(5.,floor(level)+1.)),fract(level));
      // Split-sum GGX environment BRDF fit, multiplied by filtered incident radiance.
      vec4 c=m.rough*vec4(-1.,-.0275,-.572,.022)+vec4(1.,.0425,1.04,-.04);
      float a004=min(c.x*c.x,exp2(-9.28*nv))*c.x+c.y;
      vec2 ab=vec2(-1.04,1.04)*a004+c.zw;
      vec3 diffuse=probe(m.normal,6.)*m.albedo*(1.-m.metal)*(1.-fresnel(f0,nv));
      return m.ao*diffuse+mix(m.ao,1.,m.rough)*env*max(vec3(0.),f0*ab.x+ab.y);
    }
    // Four tileable scanned materials. Wrapped gutters keep bilinear samples
    // within their material; filtering fades microdetail down the boulevard.
    void masonry(inout Surface m,inout vec2 bump,vec2 local,float tile,float weight){
      if(!masonryReady || weight<.015)return;
      vec2 uv=(vec2(mod(tile,2.),floor(tile*.5))+(8.+496.*fract(local))/512.)*.5;
      vec3 raw=texture2D(wallColor,uv).rgb,channels=texture2D(wallSurface,uv).rgb;
      vec3 linear=raw*raw;
      m.albedo=mix(m.albedo,linear,weight*.79);
      m.rough=mix(m.rough,clamp(channels.b,.33,.97),weight*.76);
      bump+=(channels.rg*2.-1.)*weight*.73;
    }
    Surface buildingSurface(float kind,float seed,float tag){
      vec3 n=normalize(geometry.xyz);
      if(dot(n,toEye)<0.)n=-n;
      vec3 tangent=abs(n.y)>.95?vec3(1.,0.,0.):normalize(cross(vec3(0.,1.,0.),n));
      vec3 bitangent=normalize(cross(n,tangent));
      float detail=1.-smoothstep(48.,158.,distanceZ);
      float variation=fract(seed*.271);
      Surface m;
      m.albedo=vec3(.29,.245,.19);m.metal=0.;m.rough=.73;m.ao=.94;
      m.normal=n;m.emission=vec3(0.);
      bool deco=kind==${BuildingType.DECO}.,glass=kind==${BuildingType.CURTAIN_WALL}.;
      bool brick=kind==${BuildingType.BRICK_LOFT}.,balcony=kind==${BuildingType.BALCONY}.;
      bool concrete=kind==${BuildingType.BRUTALIST}.;
      bool roof=tag== -1., trim=tag< -1.5, tank=tag>=10.;
      vec2 bump=vec2(0.);
      if(tag>=30. && tag<=36.){
        if(tag==30. || tag==31.){
          m.albedo=vec3(.285,.31,.295);m.metal=.70;m.rough=.52;
          if(tag==30.){
            float vents=step(.23,fract(face.y*15.))*step(.15,fract(face.x*1.6));
            m.albedo*=1.-.49*vents*detail;
          }else{
            vec2 fan=(face.xy-.5)*vec2(1.30,1.);
            float radius=length(fan);
            float blade=.5+.5*cos(7.*atan(fan.y,fan.x)+radius*11.);
            m.albedo*=mix(1.,.17+.20*blade+.26*step(.70,fract(radius*19.)),(1.-smoothstep(.37,.41,radius))*detail);
          }
        }else if(tag==36.){
          m.albedo=vec3(.54,.28,.075);m.metal=.82;m.rough=.34;
        }else if(tag==34.){
          vec2 shop=fract(face.xy*vec2(.59,.62));
          float frame=step(.055,shop.x)*step(.08,shop.y);
          m.albedo=mix(vec3(.20,.18,.15),vec3(.022,.043,.053),frame);
          m.metal=.32*(1.-frame);m.rough=mix(.48,.15,frame);
          m.emission=frame*(vec3(.38,.205,.084)*(.27+.73*shop.y)+musicLight.rgb*.23);
        }else if(tag==35.){
          float tile=fract(face.x*4.5),row=fract(face.y*4.);
          m.albedo=mix(vec3(.23,.058,.029),vec3(.46,.156,.074),.5+.5*cos(tile*6.283));
          m.albedo*=.74+.26*smoothstep(0.,.13,row);m.rough=.72;
          bump.x=.24*sin(tile*6.283)*detail;
        }else{
          m.albedo=vec3(.40,.335,.25);m.rough=.83;
          masonry(m,bump,face.xy*.37,1.,detail*.65);
        }
      }else if(tag>=21. && tag<=27.){
        m.metal=.37;m.rough=.34;m.ao=.91;
        if(tag<24.){
          vec2 uv=clamp(face.xy,vec2(.003),vec2(.997));
          vec3 signColor=texture2D(signAtlas,vec2(uv.x,(tag-21.+1.-uv.y)*.25)).rgb;
          m.albedo=signColor*signColor*.57;m.emission=signColor*signColor*1.60;
        }else if(tag==27.){
          m.albedo=mix(vec3(.30,.12,.085),vec3(.74,.52,.32),step(.52,fract(face.x*1.25)));
          m.metal=.02;m.rough=.84;
        }else if(tag==25.){
          float tile=fract(face.x*3.1),overlap=fract(face.y*3.6);
          m.albedo=mix(vec3(.026,.092,.078),vec3(.11,.24,.19),.5+.5*cos(tile*6.283));
          m.albedo*=.70+.30*smoothstep(0.,.16,overlap);
          m.metal=.09;m.rough=.38;
          bump.x=.40*detail*sin(tile*6.283);
        }else{
          m.albedo=tag==24.?vec3(.48,.052,.027):vec3(.84,.61,.33);
          m.emission=tag==24.?vec3(.60,.036,.010):vec3(1.55,.91,.37);
        }
      }else if(roof){
        bool sheet=glass || (!deco && !brick && !concrete && !balcony);
        m.albedo=sheet?vec3(.41,.46,.51):mix(vec3(.071,.073,.085),vec3(.16,.137,.126),variation);
        m.metal=sheet?.90:0.;m.rough=sheet?.39:.88;
        masonry(m,bump,worldPoint.xz*.47,2.,detail*(sheet?.27:.64));
        m.albedo*=sheet?.92:.65;
        vec2 seams=fract(face.xy*vec2(1.12,.43));
        float rib=1.-smoothstep(.015,.075,abs(seams.x-.5));
        m.ao-=detail*.22*rib;
        bump.x=detail*(sheet?.19:.045)*rib*sign(seams.x-.5);
      }else if(trim || tank){
        bool alloy=glass || tank || (!brick && !concrete && !balcony && !deco);
        bool brass=deco && variation>.48;
        m.albedo=alloy?vec3(.54,.60,.67):brass?vec3(.68,.435,.16):
          brick?vec3(.34,.18,.11):concrete?vec3(.33,.31,.29):vec3(.38,.34,.275);
        m.metal=(alloy || brass)?.94:0.;
        m.rough=alloy?(.27+.19*variation):brass?.29:.71;
        float seam=1.-smoothstep(.025,.10,abs(fract(face.y*2.3)-.5));
        m.ao-=detail*.19*seam;
        bump.y=detail*seam*.10;
      }else{
        float floorHeight=glass?1.64:brick?1.55:balcony?1.62:1.56;
        float bayWidth=glass?1.15:brick?1.53:concrete?2.07:1.46;
        vec2 pitch=1./vec2(bayWidth,floorHeight);
        vec2 grid=face.xy*pitch,cell=floor(grid),uv=fract(grid);
        vec2 center=uv-.5;
        vec2 halfPane=glass?vec2(.465,.43):concrete?vec2(.36,.185):vec2(.305,.33);
        float edge=max(abs(center.x)-halfPane.x,abs(center.y)-halfPane.y);
        if(brick)edge=max(edge,length(vec2(center.x,max(0.,center.y-.09)))-.31);
        float softness=clamp(distanceZ*.00045,.023,.15);
        float pane=1.-smoothstep(-softness,softness,edge);
        float sill=(1.-smoothstep(.015,.052,abs(center.y+halfPane.y+.045)))*
          (1.-smoothstep(.01,.055,abs(center.x)-halfPane.x));
        float frame=1.-smoothstep(.024,.075,abs(edge));
        float noise=hash(cell+seed);
        if(brick){
          vec2 bond=face.xy*vec2(2.35,5.1);bond.x+=.5*mod(floor(bond.y),2.);
          vec2 joint=fract(bond)-.5;
          float mortar=smoothstep(.38,.49,max(abs(joint.x),abs(joint.y)))*detail;
          m.albedo=mix(vec3(.26,.084,.052)*(.69+.66*hash(floor(bond)+seed)),vec3(.235,.19,.15),mortar);
          bump+=joint*mortar*.29;
        }else if(glass){
          m.albedo=vec3(.32,.38,.46);m.metal=.86;m.rough=.34;
        }else if(concrete || balcony){
          float joint=1.-smoothstep(.015,.075,abs(fract(face.y*.60)-.5));
          m.albedo=mix(vec3(.215,.218,.225),vec3(.37,.335,.30),variation)*(1.-.26*detail*joint);
          m.rough=.85;bump.y=detail*.12*joint;
        }else if(deco){
          m.albedo=mix(vec3(.295,.235,.17),vec3(.49,.41,.30),variation);
          bump.x=.085*detail*sin(face.x*19.);
        }else{
          m.albedo=mix(vec3(.17,.21,.22),vec3(.32,.215,.16),variation);
          m.metal=.64;m.rough=.53;bump.x=.20*detail*sin(face.x*16.);
        }
        if(!glass){
          float tile=brick?(variation>.48?3.:0.):(concrete?2.:1.);
          masonry(m,bump,face.xy*(brick?.40:.27)+variation,tile,detail*(1.-pane));
        }
        m.albedo=mix(m.albedo,vec3(.021,.049,.069)*(.78+.40*variation),pane);
        m.albedo+=vec3(.13,.103,.076)*sill*detail;
        m.metal=mix(m.metal,0.,pane);
        m.rough=mix(m.rough,.12+.09*noise,pane);
        m.ao=clamp(.94-.30*frame*detail-.10*(1.-smoothstep(0.,2.2,worldPoint.y)),.50,1.);
        bump=mix(bump,vec2(noise-.5,hash(cell.yx+seed+4.)-.5)*.062,pane);
        bump+=detail*frame*.18*(abs(center.x)-halfPane.x>abs(center.y)-halfPane.y?
          vec2(sign(center.x),0.):vec2(0.,sign(center.y)));
        // View-dependent interior reveal, sash, blinds and ceiling light. Dark
        // bays still reflect the sky; occupancy varies by floor and by room.
        vec3 view=normalize(toEye);
        vec2 offset=.12*vec2(dot(view,tangent),dot(view,bitangent))/max(.34,dot(view,n));
        vec2 room=center-offset;
        vec2 backWall=halfPane*.88-abs(room);
        float inner=smoothstep(-.02,.06,min(backWall.x,backWall.y));
        float sash=(1.-smoothstep(.018,.044,abs(center.x)))*step(.3,noise);
        float transom=1.-smoothstep(.014,.032,abs(center.y-halfPane.y*.42));
        float glazing=1.-max(sash*.90,transom*.76)*detail;
        float blinds=step(.55,noise)*step(.32-noise*.51,room.y)*
          (.34+.46*smoothstep(.26,.75,fract(room.y*16.)))*detail;
        float rowLight=hash(vec2(cell.y,floor(seed)));
        float occupied=smoothstep(.49,.65,noise*.68+rowLight*.32);
        vec3 tungsten=mix(vec3(.64,.285,.097),vec3(1.18,.77,.38),rowLight);
        vec3 lamp=mix(tungsten,vec3(.44,.64,.72),step(.78,variation));
        float ceiling=smoothstep(.10,.28,room.y)*.27;
        m.ao*=1.-pane*(1.-inner)*.27*detail;
        m.albedo+=pane*(1.-glazing)*vec3(.062,.069,.071);
        m.emission=pane*glazing*(lamp*occupied*(.09+.43*inner+ceiling)*(1.-blinds)+musicLight.rgb*(.14+.66*occupied));
      }
      m.normal=normalize(n+tangent*bump.x+bitangent*bump.y);
      return m;
    }
    vec3 shadeBuilding(float kind,float seed,float tag){
      Surface m=buildingSurface(kind,seed,tag);
      vec3 v=normalize(toEye),f0=mix(vec3(.04),m.albedo,m.metal);
      float sun=sunVisibility(worldPoint,m.normal);
      vec3 color=indirectLight(m,v,f0)*mix(.73,1.,sun);
      color+=directLight(m,v,sunDirection,vec3(2.21,1.39,.94)*sun,f0);
      color+=directLight(m,v,normalize(vec3(.79,.47,.39)),vec3(.37,.51,.82),f0);
      // Nearest avenue luminaire. Use the same stagger and intersection clearances as its mesh.
      float signX=worldPoint.x<0.?-1.:1.;
      float dz=mod(worldPoint.z+3.-(signX>0.?6.:0.),12.)-6.;
      vec3 lamp=vec3(signX*(avenueHalf-1.15)-worldPoint.x,3.28-worldPoint.y,-dz);
      float d2=dot(lamp,lamp);
      if(d2<625. && crossing(worldPoint.z-dz)>crossHalf+1.){
        color+=directLight(m,v,lamp*inversesqrt(max(.001,d2)),vec3(18.,9.7,3.8)/(1.+d2),f0);
      }
      color+=directLight(m,v,normalize(vec3(-signX*.48,-.72,-.34)),musicLight.rgb*(1.85*musicLight.a),f0);
      color+=m.emission*musicLight.a;
      // Map linear scene radiance to the display-referred dusk and fog palette.
      color=color/(1.+color);
      return mix(12.92*color,1.055*pow(color,vec3(1./2.4))-.055,step(vec3(.0031308),color));
    }
    void main(){
      float kind=floor(face.z/128.),seed=mod(face.z,128.),side=face.w;
      // Perspective interpolation can move a constant material tag by a few ULPs.
      float nearest=floor(side+.5);
      if(abs(side-nearest)<.0001)side=nearest;
      vec3 c;
      if(geometry.w>.5){
        c=shadeBuilding(kind,seed,side);
      }else if(side==3.)c=streets(face.xy)*mix(vec3(.62,.68,.80),vec3(1.),sunVisibility(worldPoint,vec3(0.,1.,0.)));
      else if(side>=5. && side<6.)c=mix(vec3(.09,.25,.35),vec3(.78,.22,.09),fract(seed*.73))*(side-4.);
      else if(side==6.)c=vec3(.18,.32,.40);
      else if(side==7.)c=vec3(.032,.038,.052);
      else if(side==8.)c=vec3(1.,.97,.70);
      else if(side==9.)c=vec3(1.,.075,.04);
      else if(side==17.)c=mix(vec3(.18,.13,.12),vec3(.37,.26,.19),smoothstep(.30,.64,fract(face.y*2.8)));
      else if(side==18. || side==19.){
        float rim=max(0.,dot(normalize(geometry.xyz),normalize(vec3(-.65,.3,-.5))));
        c=vec3(.065,.115,.105)+vec3(.19,.16,.072)*(rim*.72+.28*step(18.5,side));
      }
      else if(side==13.)c=vec3(.20,.22,.25);
      else if(side==14.)c=vec3(1.,.84,.55);
      else c=vec3(.12,.125,.14);
      float mist=max(distanceZ-28.,0.);
      float visibility=exp(-.000033*mist*mist);
      vec3 color=mix(skyAir(gl_FragCoord.xy*pixel),c,visibility);
      // Keep the idle horizon in fog, but let music-driven light scatter into it.
      if(geometry.w>.5)color+=musicLight.rgb*musicLight.a*(1.-visibility)*(.12+.18*max(geometry.y,0.));
      gl_FragColor=vec4(color,packDepth(distanceZ));
    }`);
  const quadVertex='attribute vec2 point; varying vec2 uv; void main(){uv=point*.5+.5;gl_Position=vec4(point,0.,1.);}';
  const sky=program(quadVertex,`precision highp float; varying vec2 uv;
    uniform vec2 horizonView; uniform sampler2D signAtlas;
    ${atmosphere}
    float noise(vec2 p) {
      vec2 cell=floor(p), f=fract(p); f=f*f*(3.-2.*f);
      vec4 v=fract(sin(dot(cell,vec2(37.,17.))+vec4(0.,37.,17.,54.))*4375.23);
      return mix(mix(v.x,v.y,f.x),mix(v.z,v.w,f.x),f.y);
    }
    void main(){
      vec3 c=skyAir(uv);
      c+=vec3(.09,.10,.16)*noise(uv*vec2(7.,29.))*smoothstep(.69,.84,uv.y);
      // A wide saddle beyond the avenue, with the tallest ridges off axis.
      float x=(uv.x-.5)*horizonView.x+horizonView.y*.003;
      float farRidge=.71+.034*sin(5.*x+1.0)+.018*sin(15.*x-.4)+.008*sin(38.*x+.4);
      float nearRidge=.684+.079*exp(-19.*(x+.27)*(x+.27))+.019*sin(13.*x+.2)+.008*sin(41.*x+2.);
      float jag=.006*(noise(vec2(x*85.,1.))-.5);
      float farMask=1.-smoothstep(-.0015,.0015,uv.y-farRidge-jag);
      float nearMask=1.-smoothstep(-.0015,.0015,uv.y-nearRidge-jag);
      float fold=.56*noise(vec2(x*30.+uv.y*10.,uv.y*28.))+.44*noise(vec2(x*71.-uv.y*18.,uv.y*40.));
      c+=vec3(.11,.045,.009)*exp(-abs(uv.y-.73)*10.);
      c=mix(c,mix(vec3(.40,.335,.435),vec3(.55,.435,.46),fold),farMask);
      vec3 slope=mix(vec3(.225,.216,.31),vec3(.40,.315,.345),fold);
      float crease=.5+.5*sin(x*220.+noise(vec2(x*42.,uv.y*28.))*12.+uv.y*77.);
      slope*=.93+.12*crease;
      // Sparse hillside streets emerge below the crest and dissolve into the basin.
      vec2 homes=vec2(x*345.,uv.y*520.);
      float district=noise(vec2(x*33.,uv.y*68.));
      float house=step(.88,noise(floor(homes)))*(1.-smoothstep(.07,.38,length(fract(homes)-.5)));
      slope+=vec3(.62,.36,.14)*house*smoothstep(.43,.68,district)*smoothstep(.007,.024,nearRidge-uv.y);
      slope=mix(skyAir(uv),slope,smoothstep(.608,nearRidge-.006,uv.y));
      c=mix(c,slope,nearMask);
      vec2 letters=vec2((x+.254)/.145,(uv.y-.703+.12*(x+.182))/.020);
      if(all(greaterThan(letters,vec2(0.))) && all(lessThan(letters,vec2(1.)))){
        float ink=texture2D(signAtlas,vec2(letters.x,1.-.25*letters.y)).r;
        c=mix(c,vec3(.90,.82,.76),ink*.88*nearMask);
      }
      gl_FragColor=vec4(c,1.);
    }`);
  const finish=program(quadVertex,`precision highp float;
    varying vec2 uv; uniform sampler2D city; uniform vec2 pixel, eye;
    uniform float highs, show, impact;
    uniform vec4 look;
    ${pulseGain}
    ${cameraModel}
    ${sceneDepth}
    vec3 musicBeam(vec3 ray,vec3 camera,float surfaceZ,float aspect){
      vec3 top=discCameraCenter(aspect)+camera;
      vec3 touchdown=impactPoint(aspect);
      float lengthY=top.y-touchdown.y;
      float base=min(7.2,(top.z-camera.z)*aspect*.26)*look.z;
      float slope=(base-.24)/lengthY, h0=top.y-camera.y;
      // Intersect the eye ray with the widening cone, then clip it against the city.
      vec2 offset=camera.xz-top.xz;
      float r0=.24+slope*h0, dr=-slope*ray.y;
      float a=dot(ray.xz,ray.xz)-dr*dr;
      float b=dot(offset,ray.xz)-r0*dr;
      float c=dot(offset,offset)-r0*r0, discriminant=b*b-a*c;
      if(discriminant<=0.)return vec3(0.);
      float root=sqrt(discriminant);
      float entry=max(.1,(-b-root)/a), leave=min(surfaceZ,(-b+root)/a);
      if(abs(ray.y)>.0001){
        vec2 caps=vec2(h0,h0-lengthY)/ray.y;
        entry=max(entry,min(caps.x,caps.y));leave=min(leave,max(caps.x,caps.y));
      }else if(h0<0. || h0>lengthY)return vec3(0.);
      if(leave<=entry)return vec3(0.);
      float stride=(leave-entry)/6., glow=0.;
      for(int i=0;i<6;i++){
        float z=entry+(float(i)+.5)*stride;
        float t=clamp((h0-ray.y*z)/lengthY,0.,1.);
        float radius=mix(.24,base,t);
        float radial=length(offset+ray.xz*z)/radius;
        float edge=1.-smoothstep(.82,1.,radial);
        float shell=smoothstep(.51,.85,radial);
        glow+=stride/radius*edge*(.19+.15*shell+.48*impact);
      }
      vec3 surface=camera+ray*surfaceZ;
      float footprint=(1.-smoothstep(.65,1.,length(surface.xz-touchdown.xz)/base))*
        (1.-smoothstep(.3,1.9,abs(surface.y-touchdown.y)));
      vec3 tint=.64+.36*cos(6.283*(look.x+vec3(.55,.32,.12)));
      return tint*(1.-exp(-glow)+footprint*(.13+.62*impact));
    }
    void main(){
      float aspect=pixel.y/pixel.x;
      float surfaceDepth=unpackDepth(texture2D(city,uv).a);
      float architecture=1.-smoothstep(95.,210.,surfaceDepth);
      vec2 d=pixel*vec2(2.2+abs(eye.x)*3.5+highs*8.,.6+highs*1.3);
      d*=mix(1.,.24+.76*max(show,highs),architecture);
      float distant=smoothstep(.29,.62,uv.y)*(1.-smoothstep(.62,.78,uv.y));
      d*=(.62+length((uv-.5)*1.5))*(1.-.40*distant*(1.-show));
      if(impact>0. && surfaceDepth<1020.){
        float wide=wideView(aspect), lens=mix(1.30,1.42,wide);
        vec3 ray=vec3((uv.x*2.-1.)*aspect/lens,(uv.y*2.-1.-.24)/lens,1.);
        vec3 world=vec3(eye.x,mix(21.5,31.5,wide)+eye.y,-setback(aspect))+ray*surfaceDepth;
        if(world.y<32.) d.x+=pixel.x*3.*impact*localGain(world.xz,impactPoint(aspect).xz);
      }
      vec3 c=vec3(texture2D(city,uv+d).r,texture2D(city,uv).g,texture2D(city,uv-d).b);
      if(abs(eye.x)+abs(eye.y)>.02){
        vec3 bloom=.5*(texture2D(city,uv+2.8*d).rgb+texture2D(city,uv-2.8*d).rgb);
        c=mix(c,bloom,.12*length(eye));
      }
      if(show>.001){
        float wide=wideView(aspect), lens=mix(1.30,1.42,wide);
        vec3 ray=vec3((uv.x*2.-1.)*aspect/lens,(uv.y*2.-1.-.24)/lens,1.);
        vec3 camera=vec3(eye.x,mix(21.5,31.5,wide)+eye.y,-setback(aspect));
        c+=show*musicBeam(ray,camera,surfaceDepth,aspect);

      }
      gl_FragColor=vec4(c,1.);
    }`);
  // Draw just the projected bounds of each shaft. Geometry and the CD share a
  // sampled depth texture, so the atmosphere ends at the first opaque surface.
  const shafts=program(`attribute vec2 corner;
    attribute vec4 emitter;
    uniform float aspect, clock, show;
    uniform vec2 eye;
    uniform float lightBands[8];
    uniform vec4 look;
    varying vec3 origin, axis, radiance;
    varying vec2 limits;
    varying float phase;
    ${cameraModel}
    ${lightField}
    vec4 projectedBounds(vec3 p,float radius,vec2 lens){
      // A near shaft can sweep across the eye plane as its head turns.
      if(p.z<=radius+.5)return vec4(-1.,-1.,1.,1.);
      vec2 slope=p.xy/p.z;
      vec2 center=slope*lens+vec2(0.,.24);
      vec2 extent=radius*(1.+abs(slope))*lens/max(.5,p.z-radius);
      return vec4(center-extent,center+extent);
    }
    void main(){
      float wide=wideView(aspect),f=mix(1.30,1.42,wide);
      vec3 camera=vec3(eye.x,mix(21.5,31.5,wide)+eye.y,-setback(aspect));
      origin=vec3(emitter.x,.45,emitter.y)-camera;
      float id=emitter.z, head=emitter.w, group=mod(id*5.,8.);
      float power=lightBands[int(group)];
      phase=id*2.39996+head*.81;
      float angle=phase*.8+clock*(.13+.012*group);
      float spread=.24+.23*sin(phase+clock*.42);
      axis=normalize(vec3(head*spread*cos(angle),1.,head*spread*sin(angle)));
      limits=vec2(66.+28.*fract(id*.618),.026+.018*power);
      vec3 color=.50+.50*cos(6.283*(look.x+group*.115+.012*head+vec3(.63,.31,.04)));
      // Distant rows overlap in projection. Keep their timing legible as a softer horizon.
      float haze=mix(.84,.27,smoothstep(60.,430.,origin.z));
      radiance=(.15+.85*color)*power*show*lightGain(emitter.xy,clock)*haze;
      vec2 lens=vec2(f/aspect,f);
      vec3 tip=origin+axis*limits.x;
      float tipRadius=(.20+limits.x*limits.y)*3.4;
      float slope=aspect/f,sideNormal=length(vec2(1.,slope));
      // Reject cones outside a side plane before expanding near-plane bounds.
      vec2 sides=vec2(1.,-1.);
      vec2 baseOutside=sides*origin.x-origin.z*slope-sideNormal;
      vec2 tipOutside=sides*tip.x-tip.z*slope-tipRadius*sideNormal;
      if(power*show<.003 || max(min(baseOutside.x,tipOutside.x),min(baseOutside.y,tipOutside.y))>0.){
        gl_Position=vec4(2.,2.,0.,1.);return;
      }
      vec4 base=projectedBounds(origin,1.,lens);
      vec4 top=projectedBounds(tip,tipRadius,lens);
      gl_Position=vec4(mix(min(base.xy,top.xy),max(base.zw,top.zw),corner),0.,1.);
    }`,`precision highp float;
    uniform sampler2D city;
    uniform vec2 pixel;
    uniform float clock;
    varying vec3 origin,axis,radiance;
    varying vec2 limits;
    varying float phase;
    ${cameraModel}
    ${sceneDepth}
    float integral(float x){return x*inversesqrt(1.+x*x);}
    void main(){
      vec2 uv=gl_FragCoord.xy*pixel;
      float aspect=pixel.y/pixel.x, f=mix(1.30,1.42,wideView(aspect));
      vec3 ray=vec3((uv.x*2.-1.)*aspect/f,(uv.y*2.-1.-.24)/f,1.);
      float surface=unpackDepth(texture2D(city,uv).a);
      float along=dot(ray,axis),start=dot(-origin,axis);
      vec3 v=ray-axis*along, offset=-origin-axis*start;
      float v2=max(.0001,dot(v,v));
      float center=-dot(offset,v)/v2;
      float z=clamp(center,0.,surface),height=start+z*along;
      if(height<=0. || height>=limits.x)discard;
      float width=.20+limits.y*height;
      vec3 delta=offset+center*v;
      float r2=dot(delta,delta)/(width*width);
      if(r2>12.)discard;
      float invSpan=sqrt(v2)/width;
      float capNear=0., capFar=surface;
      if(abs(along)>.001){
        float t0=-start/along,t1=(limits.x-start)/along;
        capNear=max(capNear,min(t0,t1));capFar=min(capFar,max(t0,t1));
      }
      if(capNear>=capFar)discard;
      float visible=.5*(integral((capFar-center)*invSpan)-integral((capNear-center)*invSpan));
      float fade=(1.-smoothstep(limits.x*.53,limits.x,height))/(1.+.018*height);
      // Slowly drifting density bands scatter more light in pockets of haze.
      float mist=.77+.15*sin(height*.43+clock*.37+phase)+.08*sin(height*.81-clock*.21+phase);
      float forward=.77+.45*pow(max(0.,dot(-normalize(ray),axis)),3.);
      float scatter=(1.28*exp(-1.5*r2)+.19*exp(-.26*r2))*visible*fade*mist*forward;
      gl_FragColor=vec4(radiance*scatter,0.);
    }`);
  // The model shares the city's camera and depth attachment. Its material reflects a dusk
  // environment and has no emissive term or associated scene light.
  const discProgram=program(`attribute vec3 position, normal; attribute vec2 texcoord;
    uniform float aspect, spin, impact; varying vec3 N,V; varying vec2 st; varying float distanceZ;
    ${cameraModel}
    void main(){
      float lens=mix(1.30,1.42,wideView(aspect)), depth=setback(aspect)+impactZ;
      float angle=spin*.78, tilt=1.02+.035*sin(spin*.46);
      mat3 yaw=mat3(cos(angle),0.,-sin(angle), 0.,1.,0., sin(angle),0.,cos(angle));
      mat3 pitch=mat3(1.,0.,0., 0.,cos(tilt),sin(tilt), 0.,-sin(tilt),cos(tilt));
      mat3 roll=mat3(.9997,.024,0., -.024,.9997,0., 0.,0.,1.);
      mat3 rot=roll*pitch*yaw;
      float size=discDiameter(aspect)*depth/lens;
      vec3 center=discCameraCenter(aspect);
      vec3 local=rot*position*size*(1.+.105*impact);
      vec3 pos=center+local;
      N=rot*normal; V=-pos; st=texcoord;
      // Project the recording surface around its hub, preserving its round outline
      // at the off-axis composition point. Retain mesh depth for city occlusion.
      vec2 ndc=vec2(1./3.,.24+center.y*lens/depth)+local.xy*lens/(depth*vec2(aspect,1.));
      gl_Position=vec4(ndc*pos.z,pos.z*.997-.7,pos.z);
      distanceZ=pos.z;
    }`,`precision highp float; varying vec3 N,V; varying vec2 st; varying float distanceZ;
    ${sceneDepth}
    uniform vec3 baseColor; uniform float metallic,roughness,film,ior,thickness,reveal;
    vec3 environment(vec3 r,float rough){
      float horizon=exp(-abs(r.y+.12)*(6.-3.*rough));
      vec3 sky=mix(vec3(.14,.165,.195),vec3(.42,.55,.68),smoothstep(-.4,.74,r.y));
      sky+=vec3(.55,.26,.17)*horizon;
      sky+=vec3(1.6,1.55,1.42)*exp(-abs(dot(r,normalize(vec3(.48,.76,.35))))/(.063+rough*.21));
      return sky;
    }
    void main(){
      vec3 n=normalize(N),v=normalize(V);
      if(dot(n,v)<0.)n=-n;
      float nv=max(.015,dot(n,v));
      vec2 radial=st-.5;
      // Assemble the chrome in arcs at full diameter as the travelling shards land.
      float sweep=fract(atan(radial.y,radial.x)/6.283185+.5+length(radial)*.82);
      if(sweep>reveal)discard;
      // Shallow grooves perturb the reflection without emitting light.
      n=normalize(n+film*.075*vec3(radial.x,.08*cos(length(radial)*90.),radial.y));
      vec3 refl=reflect(-v,n);
      vec3 f0=mix(vec3(.04),baseColor,metallic);
      float optical=2.*ior*thickness*sqrt(max(.01,1.-(1.-nv*nv)/(ior*ior)));
      vec3 interference=.5+.5*cos(6.283*(optical/vec3(650.,535.,455.)+.35*dot(normalize(radial),vec2(.83,.56))));
      f0=mix(f0,f0*(.43+.57*interference),film);
      // Split-sum GGX environment BRDF approximation (scale and bias).
      vec4 r=roughness*vec4(-1.,-.0275,-.572,.022)+vec4(1.,.0425,1.04,-.04);
      float a004=min(r.x*r.x,exp2(-9.28*nv))*r.x+r.y;
      vec2 ab=vec2(-1.04,1.04)*a004+r.zw;
      vec3 diffuse=baseColor*(1.-metallic)*(1.-f0)*environment(n,1.)*.5;
      vec3 color=diffuse+environment(refl,roughness)*max(vec3(0.),f0*ab.x+ab.y);
      // Circular grooves throw narrow spectral reflections across the metallic face.
      vec2 groove=radial/max(length(radial),.001);
      float alignment=dot(groove,normalize(vec2(.92,-.38)+v.xy*.24));
      float fan=exp(-4.*alignment*alignment),glint=exp(-48.*alignment*alignment);
      vec3 spectrum=.55+.45*cos(6.283*(1.35*alignment+length(radial)*.56+vec3(.01,.67,.34)));
      vec3 reflectedStrip=environment(refl,.55)+vec3(.68,.78,.89);
      color+=film*metallic*reflectedStrip*(.14+fan*(.14+.83*spectrum)+glint*.90);
      color*=1.+film*.055*cos(length(radial)*320.);
      gl_FragColor=vec4(pow(color/(1.+.38*color),vec3(1./2.2)),packDepth(distanceZ));
    }`);
  let compactDisc=null;
  async function loadDisc(){
    const response=await fetch('assets/compact-disc.glb');
    if(!response.ok) throw Error('CD model unavailable');
    const bytes=await response.arrayBuffer(), header=new DataView(bytes);
    const jsonSize=header.getUint32(12,true);
    const model=JSON.parse(new TextDecoder().decode(new Uint8Array(bytes,20,jsonSize)));
    const meshData=gl.createBuffer();
    gl.bindBuffer(gl.ARRAY_BUFFER,meshData);
    gl.bufferData(gl.ARRAY_BUFFER,new Uint8Array(bytes,28+jsonSize),gl.STATIC_DRAW);
    // WebGL 1 requires separate index and vertex buffer bindings.
    const indices=gl.createBuffer();
    gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,indices);
    gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,new Uint8Array(bytes,28+jsonSize),gl.STATIC_DRAW);
    const access=id=>{
      const a=model.accessors[id],view=model.bufferViews[a.bufferView];
      return {offset:(view.byteOffset||0)+(a.byteOffset||0),count:a.count,type:a.componentType};
    };
    const primitives=model.meshes[0].primitives.map(p=>({index:access(p.indices),material:model.materials[p.material]}));
    const attributes=model.meshes[0].primitives[0].attributes;
    compactDisc={meshData,indices,primitives,attributes:[access(attributes.POSITION),access(attributes.NORMAL),access(attributes.TEXCOORD_0)]};
    canvas.dataset.disc='ready';queue();
  }
  function drawDisc(aspect,impact){
    if(!compactDisc || intensity<.001)return;
    gl.useProgram(discProgram);gl.bindBuffer(gl.ARRAY_BUFFER,compactDisc.meshData);
    gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,compactDisc.indices);
    const attrs=compactDisc.attributes;
    const locs=[attribute(discProgram,'position',3,0,attrs[0].offset),attribute(discProgram,'normal',3,0,attrs[1].offset),attribute(discProgram,'texcoord',2,0,attrs[2].offset)];
    const set=(name,value)=>gl.uniform1f(gl.getUniformLocation(discProgram,name),value);
    set('aspect',aspect);set('spin',spin);set('reveal',intensity);set('impact',impact);
    for(const {index,material} of compactDisc.primitives){
      const m=material.pbrMetallicRoughness,irid=material.extensions?.KHR_materials_iridescence;
      gl.uniform3fv(gl.getUniformLocation(discProgram,'baseColor'),m.baseColorFactor.slice(0,3));
      set('roughness',m.roughnessFactor);set('metallic',m.metallicFactor);
      set('film',irid?.iridescenceFactor||0);set('ior',irid?.iridescenceIor||1.5);
      set('thickness',irid?(irid.iridescenceThicknessMinimum+irid.iridescenceThicknessMaximum)/2:0);
      gl.drawElements(gl.TRIANGLES,index.count,index.type,index.offset);
    }
    for(const loc of locs)gl.disableVertexAttribArray(loc);
  }
  let vertices=[];
  const coreAlleys=new Map(), wingAlleys=new Map();
  const previousBack=[];
  function recordAlley(cells,column,row,midX,front,depth){
    const back=previousBack[column];
    previousBack[column]=front+depth;
    if(row===0 || row%3===0 || front-back<=1.6)return;
    if(cells===coreAlleys && Math.abs(midX)<=avenueHalf+1.)return;
    // Each adjacent pair of columns has four depth bands. Use the same zoning
    // in the core and every wing so light density follows the building grid.
    const depthBand=Math.floor((row-1)*4/25);
    const key=Math.floor(column/2)+":"+depthBand;
    if(!cells.has(key))cells.set(key,[]);
    cells.get(key).push([midX,(front+back)/2]);
  }
  let lot=[0,0,0], activeType=0;
  let state=83521;
  const random=()=>((state=(Math.imul(state,1664525)+1013904223)>>>0)/4294967296);
  function quad(points, width, height, seed, side, offset=0) {
    if(lot[2]>0 && side>0 && side<1)offset=points[0][1];
    const uv=[[0,offset],[width,offset],[width,height+offset],[0,height+offset]];
    const [p,q,r]=points;
    const ux=q[0]-p[0],uy=q[1]-p[1],uz=q[2]-p[2];
    const vx=r[0]-p[0],vy=r[1]-p[1],vz=r[2]-p[2];
    const nx=vy*uz-vz*uy,ny=vz*ux-vx*uz,nz=vx*uy-vy*ux;
    const len=Math.hypot(nx,ny,nz)||1;
    for(const i of [0,1,2,0,2,3]){
      vertices.push(...points[i],...uv[i],lot[2]>0?128*activeType+seed:seed,side,...lot,nx/len,ny/len,nz/len);
    }
  }
  function block(x,y,z,w,h,d,seed,trim=false,material=0) {
    const a=x+w,b=y+h,c=z+d;
    quad([[x,y,z],[a,y,z],[a,b,z],[x,b,z]],w,h,seed,material || (trim ? -2.65 : .95));
    quad([[x,y,c],[x,y,z],[x,b,z],[x,b,c]],d,h,seed,material || (trim ? -2.2 : .4));
    quad([[a,y,z],[a,y,c],[a,b,c],[a,b,z]],d,h,seed,material || (trim ? -2.42 : .58));
    quad([[x,b,z],[a,b,z],[a,b,c],[x,b,c]],w,d,seed,material || (trim ? -3 : -1));
  }
  function tank(x,y,z,r,h,seed){
    for(let i=0;i<8;i++){
      const a=i*Math.PI/4, b=(i+1)*Math.PI/4;
      const ax=x+r*Math.cos(a), az=z+r*Math.sin(a), bx=x+r*Math.cos(b), bz=z+r*Math.sin(b);
      quad([[ax,y,az],[bx,y,bz],[bx,y+h,bz],[ax,y+h,az]],r,h,seed,10.1+.7*(1+Math.cos(a))/2);
      quad([[ax,y+h,az],[bx,y+h,bz],[x,y+h+r*.55,z],[x,y+h+r*.55,z]],r,r,seed,11.5);
    }
  }
  // The parapet is hollow: the lower membrane, curb and roof plant remain visible
  // from the rooftop camera. Every piece inherits the containing lot's pulse.
  function serviceRoof(x,y,z,w,d,seed){
    const curb=.14, parapet=.24+(seed%1)*.16;
    const part=(dx,dy,dz,sx,sy,sz,material)=>block(x+dx,y+dy,z+dz,sx,sy,sz,seed,false,material);
    part(0,0,0,w,parapet,curb,32);part(0,0,d-curb,w,parapet,curb,32);
    part(0,0,curb,curb,parapet,d-2*curb,32);part(w-curb,0,curb,curb,parapet,d-2*curb,32);
    const plantX=w*(.17+.28*(seed%1)),plantZ=d*.56;
    const units=w>7?2:1;
    for(let i=0;i<units;i++){
      const dx=plantX+i*1.55;
      part(dx-.07,0,plantZ-.06,1.3,.14,.93,32);
      part(dx,.14,plantZ,1.17,.49,.81,30);
      quad([[x+dx,y+.64,z+plantZ],[x+dx+1.17,y+.64,z+plantZ],
        [x+dx+1.17,y+.64,z+plantZ+.81],[x+dx,y+.64,z+plantZ+.81]],1,1,seed,31);
    }
    if(w>6){
      part(.48,0,.5,1.42,.88,1.23,32);part(.40,.88,.42,1.58,.12,1.39,30);
      part(2,.04,.62,w*.37,.10,.15,30);
    }
  }
  function shopfront(x,z,w,h,d,seed){
    const facingLeft=x>0, lobby=1.75, recess=.70;
    const outer=facingLeft?x:x+w-recess;
    block(x+(facingLeft?recess:0),0,z,w-recess,lobby,d,seed,false,34);
    block(x,lobby,z,w,h-lobby,d,seed);
    for(let i=0;i<4;i++){
      const dz=i*(d-.21)/3;
      block(outer,0,z+dz,recess,lobby,.21,seed,false,32);
    }
    block(x-.07,h-.26,z-.10,w+.14,.28,d+.20,seed,true);
    serviceRoof(x,h+.02,z,w,d,seed);
    const canopy=facingLeft?x-.54:x+w-.14;
    block(canopy,lobby-.04,z-.12,.68,.18,d+.24,seed,false,27);
  }
  function tiledRoof(x,y,z,w,d,seed){
    const eave=y+.12,ridge=y+Math.min(1.12,d*.38);
    const a=x-.13,b=x+w+.13,c=z-.19,e=z+d+.19,mid=(c+e)*.5;
    quad([[a,eave,c],[b,eave,c],[b,ridge,mid],[a,ridge,mid]],w,d*.59,seed,35);
    quad([[b,eave,e],[a,eave,e],[a,ridge,mid],[b,ridge,mid]],w,d*.59,seed,35);
    for(const end of [a,b])quad([[end,eave,c],[end,eave,e],[end,ridge,mid],[end,ridge,mid]],d,ridge-eave,seed,32);
  }
  function courtyardHotel(x,z,w,h,d,seed){
    activeType=BuildingType.BALCONY;lot=[x+w*.5,z+d*.5,h];
    const side=w*.245, back=d*.38, hall=d-back;
    // A rear range and two projecting wings enclose a real open court.
    block(x,0,z+hall,w,h,back,seed);
    tiledRoof(x,h,z+hall,w,back,seed);
    for(const dx of [0,w-side]){
      block(x+dx,0,z,side,h-.70,hall,seed);
      tiledRoof(x+dx,h-.70,z,side,hall,seed);
    }
    const span=w-2*side,arc=span/3, spring=1.0,apex=1.78;
    const yy=Math.min(h-.50,2.08),front=z+hall-.70;
    // An open three-bay arcade, with masonry intrados under each arch.
    for(let bay=0;bay<3;bay++){
      const left=x+side+bay*arc,opening=arc*.41,center=left+arc*.50;
      block(left,0,front,arc*.09,yy,.54,seed,false,32);
      block(left+arc*.91,0,front,arc*.09,yy,.54,seed,false,32);
      for(let j=0;j<8;j++){
        const aa=Math.PI*j/8,bb=Math.PI*(j+1)/8;
        const a=[center+opening*Math.cos(aa),spring+(apex-spring)*Math.sin(aa),front];
        const b=[center+opening*Math.cos(bb),spring+(apex-spring)*Math.sin(bb),front];
        quad([a,b,[b[0],yy,front],[a[0],yy,front]],arc/8,yy-spring,seed,32);
        quad([a,[a[0],a[1],front+.53],[b[0],b[1],front+.53],b],.53,arc/8,seed,32);
      }
    }
    block(x+side,yy,front,span,.16,.80,seed,false,32);
  }
  function building(x,z,w,h,d,seed,detail){
    activeType=Math.floor(seed)%typeCount;
    // Same street grid, different lot coverage and height by use.
    const widthScale=[.84,.77,1.,.87,.95,1.][activeType];
    const heightScale=[1.30,1.44,.69,1.07,.92,.49][activeType];
    x+=w*(1-widthScale)*.5;w*=widthScale;h*=heightScale;
    lot=[x+w/2,z+d/2,h];
    const variant=Math.floor((seed%1)*3);
    function body(dx,y,dz,width,height,depth){
      block(x+dx,y,z+dz,width,height,depth,seed);
    }
    function trim(dx,y,dz,width,height,depth){
      block(x+dx,y,z+dz,width,height,depth,seed,true);
    }
    function cornice(y,overhang,thickness){
      trim(-overhang,y,-overhang,w+2*overhang,thickness,d+2*overhang);
    }
    switch(activeType){
      case BuildingType.DECO: {
        const shoulder=h*(.68+.045*variant);
        body(0,0,0,w,shoulder,d);
        body(w*.11,shoulder,d*.1,w*.78,h-shoulder,d*.8);
        const crown=.72+variant*.52;
        body(w*.25,h,d*.22,w*.5,crown,d*.56);
        if(variant===2)trim(w*.48,h+crown,d*.49,.13,1.8,.13);
        for(let i=0;i<(detail?3:1);i++){
          const dx=w*(detail ? .24+i*.235 : .46);
          trim(dx,0,-.15,.18+.09*variant,h*(.82+.13*Number(i===1)),d*.16);
        }
        cornice(shoulder-.25,.13,.22);
        break;
      }
      case BuildingType.CURTAIN_WALL: {
        body(0,0,0,w,h,d);
        const fins=detail?3+variant:2;
        for(let i=0;i<fins;i++)
          trim(i*(w-.12)/(fins-1),.08,-.21,.12,h+.4+variant*.26,.35);
        trim(-.16,h,d*.08,w+.32,.24,d*.85);
        if(detail)serviceRoof(x,h+.06,z,w,d,seed);
        if(variant!==0)body(w*.15,h,d*.27,w*.66,.67+variant*.4,d*.52);
        break;
      }
      case BuildingType.BRICK_LOFT: {
        body(0,0,0,w,h,d);
        cornice(h-.52,.14,.20); cornice(h-.08,.29,.25);
        const teeth=detail?4+variant:2;
        for(let i=0;i<teeth;i++)trim(i*(w-.36)/(teeth-1),h-.35,-.25,.36,.45,.31);
        if(detail)serviceRoof(x,h+.17,z,w,d,seed);
        if(variant===0)tank(x+w*.69,h+.15,z+d*.54,w*.18,1.42,seed);
        else trim(w*.14,h,d*.28,w*(.18+.07*variant),.84+variant*.24,d*.22);
        break;
      }
      case BuildingType.BALCONY: {
        body(0,0,0,w,h,d);
        const spacing=(detail?1.58:3.1)+variant*.24, width=w*(.63+variant*.10);
        let i=0;
        for(let y=1.05;y<h-.25;y+=spacing){
          const dx=i++%2?w-width:0;
          trim(dx-.13,y,-.51,width+.26,.17,d*.31);
          if(detail){
            trim(dx-.13,y+.53,-.51,width+.26,.057,.065);
            for(let rail=0;rail<=4;rail++)trim(dx-.10+width*rail/4,y+.17,-.51,.045,.38,.06);
          }
        }
        trim(w*.09,h,d*.13,w*.82,.3,d*.74); break;
      }
      case BuildingType.BRUTALIST: {
        const podium=h*(.34+.06*variant);
        body(0,0,0,w,podium,d);
        body(w*.12,podium,d*.12,w*.76,.62,d*.76);
        body(0,podium+.62,0,w,Math.max(.3,h-podium-.62),d);
        cornice(podium-.45,.27,.44);
        cornice(h-.44,.24+variant*.08,.50);
        if(detail)serviceRoof(x,h+.07,z,w,d,seed);
        if(detail)trim(w*.15,0,-.2,.47,h+.35,.43);
        break;
      }
      case BuildingType.INDUSTRIAL: {
        body(0,0,0,w,h,d);
        const bays=2+variant, span=w/bays;
        for(let i=0;i<bays;i++){
          const a=x+i*span, top=h+.74+variant*.17;
          quad([[a,h,z],[a+span,h,z],[a+span,top,z],[a+span,top,z]],span,top-h,seed,-2.45);
          quad([[a,h,z],[a+span,top,z],[a+span,top,z+d],[a,h,z+d]],span,d,seed,-1);
          quad([[a+span,top,z],[a+span,h,z],[a+span,h,z+d],[a+span,top,z+d]],d,top-h,seed,-2.8);
        }
        if(detail){
          trim(w*.17,0,-.16,.24,h,.32);
          const stackX=x+w*.82, stackZ=z+d*.73, stackBase=h+.4;
          tank(stackX,stackBase,stackZ,.27,.96+variant*.53,seed);
        }
        break;
      }
    }
  }
  // Street furniture occupies the sidewalk. Palm trunks taper and lean towards
  // open sky; each fan has a ridged central fold and a split, drooping tip.
  function palm(x,z,height,phase){
    const lean=.55*Math.sin(phase), crown=[x+lean,height,z+.28*Math.cos(phase)];
    const ring=(t,i)=>{
      const a=i*Math.PI/3,r=.105+.105*(1-t)+.075*t**8;
      return [x+lean*t*t+r*Math.cos(a),height*t,z+(crown[2]-z)*t+r*Math.sin(a)];
    };
    for(const t of [0,.56])for(let i=0;i<6;i++){
      const end=t===0?.56:1;
      quad([ring(t,i),ring(t,i+1),ring(end,i+1),ring(end,i)],.4,height*(end-t),phase,17,height*t);
    }
    for(let i=0;i<16;i++){
      const a=i*2.39996+phase,upper=i%3===0,reach=upper?1.40:2.10+.28*Math.sin(i+phase);
      const blade=(r,w,dy)=>[crown[0]+Math.cos(a)*r-Math.sin(a)*w,crown[1]+dy,crown[2]+Math.sin(a)*r+Math.cos(a)*w];
      const hub=blade(0,0,0),base=blade(.49,0,upper?.75:.36),peak=upper?1.35:.57;
      quad([hub,blade(.49,-.055,upper?.72:.33),base,base],1,1,phase,18);
      for(let j=0;j<6;j++){
        const q=(j-2.5)/3,spread=q*.69;
        const left=blade(reach*.74,spread-.115,peak-.28*q*q);
        const mid=blade(reach*.79,spread,peak+.08-.28*q*q);
        const right=blade(reach*.74,spread+.115,peak-.28*q*q);
        const tip=blade(reach*(1-.16*q*q),spread*1.42,peak-(upper?.42:1.01)-.14*Math.cos(j));
        quad([base,left,tip,mid],1,1,i,18);
        quad([base,mid,tip,right],1,1,i,19);
      }
    }
  }
  // Each marquee and roof shares its building's pulse anchor. Its face graphics
  // use local UVs so the signs remain attached throughout the bass deformation.
  function pictureHouse(x,z,w,h,d,seed,style){
    activeType=BuildingType.DECO;
    lot=[x+w/2,z+d/2,h];
    const slab=(dx,y,dz,sx,sy,sz,tag)=>block(x+dx,y,z+dz,sx,sy,sz,seed,false,tag);
    const tag=21+style, left=x<0;
    const entrance=left?w:0, streetward=left?1:-1;
    slab(0,0,0,w,h,d,0);
    const center=x+w*.5;
    if(style===0){
      // A deep tiled roof with kicked eaves and a second, narrower ridge.
      for(let level=0;level<2;level++){
        const radius=w*(level?.32:.54),half=d*(level?.30:.53),rise=level?1.3:2.0;
        const floor=h+level*1.95;
        const ring=(scale,y)=>[[-1,-1],[1,-1],[1,1],[-1,1]].map(([a,b])=>[center+a*radius*scale,y,z+d*.5+b*half*scale]);
        const outer=ring(1,floor+1.04),hip=ring(.71,floor+.56),top=ring(.35,floor+rise);
        for(let k=0;k<4;k++){
          const n=(k+1)%4;
          const valley=outer[k].map((v,j)=>(v+outer[n][j])*.5);
          valley[1]=floor+.14;
          const middle=hip[k].map((v,j)=>(v+hip[n][j])*.5);
          quad([outer[k],valley,middle,hip[k]],w*.5,.6,seed,25);
          quad([valley,outer[n],hip[n],middle],w*.5,.6,seed,25);
          quad([hip[k],hip[n],top[n],top[k]],w,rise,seed,25);
        }
        quad(top,w,d,seed,25);
        for(let k=0;k<4;k++){
          const n=(k+1)%4,rimA=outer[k].slice(),rimB=outer[n].slice();
          const val=outer[k].map((v,j)=>(v+outer[n][j])*.5);val[1]=floor+.14;
          const low=val.slice();low[1]-=.14;rimA[1]-=.14;rimB[1]-=.14;
          quad([rimA,low,val,outer[k]],w*.5,.14,seed,36);
          quad([low,rimB,outer[n],val],w*.5,.14,seed,36);
        }
      }
    }else if(style===1){
      // Offset tower and tiled penthouse leave a usable roof terrace around them.
      serviceRoof(x,h,z,w,d,seed);
      const tx=w*.50,tw=w*.35,tz=d*.18,td=d*.64;
      slab(tx,h,tz,tw,2.75,td,0);
      slab(tx-.12,h+2.57,tz-.12,tw+.24,.22,td+.24,32);
      tiledRoof(x+tx,h+2.79,z+tz,tw,td,seed);
      for(const f of [.12,.74])slab(w*f,h,.56,.13,2.18,.18,30);
      const signX=x+w*.075,signW=w*.72,signY=h+.77,signH=1.40,signZ=z+.53;
      slab(w*.075,signY+.02,.54,signW,signH,.19,30);
      quad([[signX,signY,signZ-.1],[signX+signW,signY,signZ-.1],
        [signX+signW,signY+signH,signZ-.1],[signX,signY+signH,signZ-.1]],1,1,seed,22);
    }else{
      for(let k=0;k<3;k++){
        const inset=(k+1)*.12;
        slab(w*inset,h+k*.75,d*inset,w*(1-2*inset),.8,d*(1-2*inset),-2.65);
      }
    }
    const bladeX=x+entrance+streetward*.23;
    const baseY=h*.60,bladeH=style===1?8.5:6.8,bladeW=1.48;
    block(bladeX-bladeW/2,baseY,z+.15,bladeW,bladeH,.38,seed,false,24);
    // Separate enamel faces from their backing at the far end of the 16-bit depth buffer.
    const bladeFace=z-.18;
    const bx=bladeX-bladeW*.41,bw=bladeW*.82,by=baseY+.14,bh=bladeH-.28;
    // Rotate the graphic into the tall enamel blade from the bottom upwards.
    quad([[bx,by,bladeFace],[bx,by+bh,bladeFace],[bx+bw,by+bh,bladeFace],[bx+bw,by,bladeFace]],1,1,seed,tag);
    // The projecting reader board wraps the corner; its front catches the
    // elevated axial view while its long side addresses pedestrians below.
    const frontWidth=w*.86,frontX=x+(w-frontWidth)*.5;
    block(frontX,2.9,z-.95,frontWidth,.95,1.,seed,false,26);
    block(frontX-.09,3.85,z-.99,frontWidth+.18,.18,1.1,seed,false,24);
    const x0=frontX+.12,x1=frontX+frontWidth-.12,zz=z-1.22;
    quad([[x0,3.01,zz],[x1,3.01,zz],[x1,3.72,zz],[x0,3.72,zz]],1,1,seed,tag);
    for(const factor of [.08,.21,.79,.92])
      slab(w*factor,3.99,-.22,.17,Math.max(.4,h-3.72),.40,-2.65);
    const projection=1.45,ax=Math.min(entrance,entrance+streetward*projection);
    slab(ax,2.2,-.30,projection,.40,d+.48,24);
    slab(ax,2.63,-.28,projection,.34,d+.44,26);
    slab(ax,2.97,-.30,projection,.11,d+.48,24);
  }
  function roundTower(x,z,w,h,d,seed){
    activeType=BuildingType.CURTAIN_WALL;lot=[x+w*.5,z+d*.5,h];
    const cx=lot[0],cz=lot[1],n=16;
    function drum(y,r,height,tag){
      const pt=(i,dy)=>[cx+Math.cos(i*2*Math.PI/n)*r,y+dy,cz+Math.sin(i*2*Math.PI/n)*r];
      for(let i=0;i<n;i++){
        quad([pt(i,0),pt(i+1,0),pt(i+1,height),pt(i,height)],2*Math.PI*r/n,height,seed,tag);
        quad([pt(i,height),pt(i+1,height),[cx,y+height,cz],[cx,y+height,cz]],r,r,seed,-1);
      }
    }
    const radius=Math.min(w,d)*.47,step=h/9;
    drum(0,radius*.86,h,.95);
    for(let j=1;j<=9;j++)drum(j*step-.21,radius,.21,-2.65);
    drum(h,radius*.56,1.03,-2.65);drum(h+1.03,.12,2.9,-2.65);
  }
  function makeLot(row,column,wing){
    const z=rowFront(row)+random()*1.4;
    const w=3.9+random()*2,d=4+random()*2,seed=random()*99;
    const col=wing?column:column-8, i=col<0?-col-1:col;
    let x=(wing?0:streetOrigin)+columnFront(i)+random()*.55;
    if(col<0)x=-x-w;
    // Low corner lots reveal the side-street mouths; taller buildings sit behind them.
    const corner=(row%3===2 && (i<2 || i%4===3)) ? .53 : 1.;
    // Long two-to-four-storey street walls open views to the larger hotels.
    const mass=random(),rise=random();
    const frontage=!wing && i===0;
    const h=frontage ? 2.9+mass*3.0 :
      (3.1+mass*4.8+Math.min(row/7,1)*rise**3*12)*corner;
    recordAlley(wing?wingAlleys:coreAlleys,column,row,x+w*.5,z,d);
    if(!wing && i<2 && row<nearRows){
      const schedule=col<0?[2,8,16,22]:[4,11,19];
      const landmark=schedule.indexOf(row);
      if(landmark>=0){
        const style=(landmark+(col<0?0:1))%3;
        if(i===0){
          const extension=5.6;
          pictureHouse(x-(col<0?extension:0),z,w+extension,h+(style===1?7:1.5),d,seed,style);
        }
        return;
      }
    }
    if(frontage && row<nearRows){
      activeType=row%3===0?BuildingType.BRICK_LOFT:BuildingType.DECO;
      lot=[x+w*.5,z+d*.5,h];
      shopfront(x,z,w,h,d,seed);
      return;
    }
    if(!wing && col===3 && row===6){
      roundTower(x,z,w,18,d,seed);
      return;
    }
    // Combine selected adjacent parcels within a block to vary street-wall length.
    // The reserved circular tower and cross-street clearances take precedence.
    const paired=i%4>=2 && row<nearRows && !(row===6 && col>=2 && col<=3) &&
      (row+(col<0?2:0)+Math.floor(i/4))%4!==0;
    if(paired){
      if(i%4===3)return;
      const extra=6.35,wideX=col<0?x-extra:x,width=w+extra;
      if(!wing && (row+(col<0?1:0))%3===0){
        courtyardHotel(wideX,z,width,Math.max(3.8,h),d,seed);
      }else{
        const family=row%3===0?BuildingType.CURTAIN_WALL:row%3===1?BuildingType.BRICK_LOFT:BuildingType.DECO;
        const baySeed=6*Math.floor(seed/6)+family+seed%1;
        building(wideX,z,width,h,d,baySeed,row<12 && !wing);
      }
      return;
    }
    if(row<nearRows){
      building(x,z,w,h,d,seed,row<12 && Math.abs(col)<6);
    }else{
      // Simple roof silhouettes and facade windows carry the street grid into haze.
      activeType=Math.floor(seed)%typeCount;lot=[x+w/2,z+d/2,h];
      block(x,0,z,w,h,d,seed);
    }
  }
  let casterCount=0;
  for(let row=0;row<totalRows;row++){
    if(row===19)casterCount=vertices.length/13;
    for(let col=0;col<16;col++)makeLot(row,col,false);
  }
  lot=[0,0,0];
  // The continuous street surface deforms on both sides of each intersection.
  // Beyond visible blocks it meets a fully opaque layer of distance fog.
  const pavementEdges=[-16000,-avenueHalf-4,-avenueHalf,avenueHalf,avenueHalf+4,16000];
  for(let z=-14;z<1100;){
    const step=z<260?1.5:12;
    for(let i=1;i<pavementEdges.length;i++){
      const x=pavementEdges[i-1],end=pavementEdges[i];
      quad([[x,0,z],[end,0,z],[end,0,z+step],[x,0,z+step]],end-x,step,0,3,z);
    }
    z+=step;
  }
  for(let z=3;z<travelLength;z+=12){
    for(const edge of [-1,1]){
      const pole=edge*(avenueHalf-.22),head=edge*(avenueHalf-1.15),station=z+(edge>0?6:0);
      if(crossDistance(station)<=crossHalf+1.)continue;
      block(pole-.14,0,station-.16,.28,.34,.32,0,false,13);
      block(pole-.065,.34,station-.065,.13,3.20,.13,0,false,13);
      block(Math.min(head,pole)-.065,3.43,station-.08,Math.abs(head-pole)+.13,.14,.16,0,false,13);
      block(head-.22,3.30,station-.34,.44,.17,.68,0,false,13);
      block(head-.25,3.23,station-.37,.50,.12,.74,0,false,14);
    }
  }
  for(let row=0;row<21;row++){
    for(const edge of [-1,1]){
      const z=rowFront(row)+2.4+1.15*Math.sin(row*7+edge);
      palm(edge*(avenueHalf+.72),z,9.1+2.9*Math.sin(row*2.15+edge)+3.1*(row%4===0),row*1.72+edge);
    }
  }
  function vehicle(x,z,direction,lateral,seed,detailed){
    // -1 is avenue traffic; -3/-4 are west/east. Body, glass and lamps
    // use one anchor so every piece bends, wraps and lands together.
    lot=[x,z,lateral?(direction>0?-4:-3):-1];
    function part(side,y,along,width,height,length,material){
      if(lateral)block(x+along,y,z+side,length,height,width,seed,false,material);
      else block(x+side,y,z+along,width,height,length,seed,false,material);
    }
    part(-.52,.16,-1.08,1.04,.37,2.16,5.85);
    part(-.42,.53,-.56,.84,.28,1.05,6);
    for(const side of [-1,1]){
      if(detailed)for(const axle of [-.65,.65])part(side*.51-.065,.02,axle-.17,.13,.27,.34,7);
      for(const end of [-1,1]){
        const along=end*1.087,center=side*.34;
        const light=(offset,y)=>lateral?[x+along,y,z+center+offset]:[x+center+offset,y,z+along];
        quad([light(-.11,.28),light(.11,.28),light(.11,.43),light(-.11,.43)],1,1,0,end===direction?8:9);
      }
    }
  }
  for(let row=0;row<travelLength/crossPeriod;row++){
    // Draw six paint/spacing pairs per block, retaining the district seed sequence.
    const platoon=Array.from({length:6},()=>({gap:random()*.72,paint:random()*20}));
    for(const direction of [-1,1])for(const lane of [.25,.75]){
      const lead=platoon[(direction>0?2:0)+(lane>.5?1:0)],follower=platoon[direction>0?5:4];
      const x=direction*avenueHalf*lane,stop=crossOrigin+row*crossPeriod;
      const z=stop-direction*(crossHalf+2.2+lane*1.3+lead.gap);
      vehicle(x,z,direction,false,lead.paint,row<9);
      if((row+(direction>0?1:2)+(lane>.5?1:0))%3===0)
        vehicle(x,z-direction*(4.1+follower.gap),direction,false,follower.paint,row<9);
    }
  }
  function buffer(data){let b=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,b);gl.bufferData(gl.ARRAY_BUFFER,new Float32Array(data),gl.STATIC_DRAW);return b;}
  const coreCount=vertices.length/13, mesh=buffer(vertices);
  // Repeat a low-detail lateral district until even the far corners of the viewport are covered.
  vertices=[];
  const wingRows=[];
  for(let row=0;row<totalRows;row++){
    wingRows.push(vertices.length/13);
    for(let col=0;col<8;col++)makeLot(row,col,true);
  }
  wingRows.push(vertices.length/13);
  const wing=buffer(vertices),wingCount=vertices.length/13;
  vertices=[];
  // Crossroads repeat on their own grid, centered on the avenue. Repeating
  // both adjacent tiles makes a car crossing a tile boundary continuous.
  const crossingRows=[];
  for(let row=0;row<travelLength/crossPeriod;row++){
    crossingRows.push(vertices.length/13);
    const center=crossOrigin+row*crossPeriod;
    for(const direction of [-1,1]){
      const z=center-direction*crossHalf*.5;
      for(const start of [0,blockWidth]){
        const x=start-direction*(avenueHalf+2.7+.55*Math.sin(row+direction));
        vehicle(x,z,direction,true,row*.73+start+direction,row<7);
      }
    }
  }
  const crossingCount=vertices.length/13,crossingMesh=buffer(vertices);
  vertices=[];lot=[0,0,0];
  const screen=buffer([-1,-1,1,-1,-1,1,-1,1,1,-1,1,1]);
  const target=gl.createFramebuffer(),texture=gl.createTexture(),depth=gl.createRenderbuffer();
  gl.bindTexture(gl.TEXTURE_2D,texture);
  for(const [key,val] of [[gl.TEXTURE_MIN_FILTER,gl.LINEAR],[gl.TEXTURE_MAG_FILTER,gl.LINEAR],[gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE],[gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE]]) gl.texParameteri(gl.TEXTURE_2D,key,val);
  // Six GGX-prefiltered roughness levels plus cosine-weighted diffuse irradiance.
  // The linear RGBM atlas uses a wrapped gutter around each equirectangular slice.
  const probeTexture=gl.createTexture();
  let probeLoaded=false;
  function bindProbe(){
    gl.activeTexture(gl.TEXTURE1);gl.bindTexture(gl.TEXTURE_2D,probeTexture);
  }
  bindProbe();
  gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,1,1,0,gl.RGBA,gl.UNSIGNED_BYTE,new Uint8Array([0,0,0,255]));
  for(const [key,val] of [[gl.TEXTURE_MIN_FILTER,gl.LINEAR],[gl.TEXTURE_MAG_FILTER,gl.LINEAR],
    [gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE],[gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE]])gl.texParameteri(gl.TEXTURE_2D,key,val);
  gl.activeTexture(gl.TEXTURE0);
  const probeImage=new Image();
  probeImage.onload=()=>{
    bindProbe();
    const conversion=gl.getParameter(gl.UNPACK_COLORSPACE_CONVERSION_WEBGL);
    gl.pixelStorei(gl.UNPACK_COLORSPACE_CONVERSION_WEBGL,gl.NONE);
    gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,probeImage);
    gl.pixelStorei(gl.UNPACK_COLORSPACE_CONVERSION_WEBGL,conversion);
    gl.activeTexture(gl.TEXTURE0);
    probeLoaded=true;queue();
  };
  probeImage.src='assets/city-radiance.png';
  const signs=gl.createTexture();
  gl.activeTexture(gl.TEXTURE2);gl.bindTexture(gl.TEXTURE_2D,signs);
  gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,1,1,0,gl.RGBA,gl.UNSIGNED_BYTE,new Uint8Array([0,0,0,255]));
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR);
  gl.activeTexture(gl.TEXTURE0);
  const signImage=new Image();
  signImage.onload=()=>{
    gl.activeTexture(gl.TEXTURE2);gl.bindTexture(gl.TEXTURE_2D,signs);
    gl.texImage2D(gl.TEXTURE_2D,0,gl.RGB,gl.RGB,gl.UNSIGNED_BYTE,signImage);
    gl.generateMipmap(gl.TEXTURE_2D);
    gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR_MIPMAP_LINEAR);
    gl.activeTexture(gl.TEXTURE0);queue();
  };
  signImage.src='assets/boulevard-signs.png';
  let masonryImages=0;
  function loadMasonryMap(unit,file){
    const tex=gl.createTexture();
    gl.activeTexture(gl.TEXTURE0+unit);gl.bindTexture(gl.TEXTURE_2D,tex);
    gl.texImage2D(gl.TEXTURE_2D,0,gl.RGB,1,1,0,gl.RGB,gl.UNSIGNED_BYTE,new Uint8Array([128,128,192]));
    gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR);
    gl.activeTexture(gl.TEXTURE0);
    const image=new Image();
    image.onload=()=>{
      gl.activeTexture(gl.TEXTURE0+unit);gl.bindTexture(gl.TEXTURE_2D,tex);
      const conversion=gl.getParameter(gl.UNPACK_COLORSPACE_CONVERSION_WEBGL);
      gl.pixelStorei(gl.UNPACK_COLORSPACE_CONVERSION_WEBGL,gl.NONE);
      gl.texImage2D(gl.TEXTURE_2D,0,gl.RGB,gl.RGB,gl.UNSIGNED_BYTE,image);
      gl.pixelStorei(gl.UNPACK_COLORSPACE_CONVERSION_WEBGL,conversion);
      gl.generateMipmap(gl.TEXTURE_2D);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR_MIPMAP_LINEAR);
      gl.activeTexture(gl.TEXTURE0);masonryImages++;queue();
    };
    image.src='assets/'+file;
  }
  loadMasonryMap(3,'masonry-color.webp');loadMasonryMap(4,'masonry-surface.webp');
  const shadowTarget=gl.createFramebuffer(),shadowTexture=gl.createTexture(),shadowDepth=gl.createRenderbuffer();
  gl.activeTexture(gl.TEXTURE5);gl.bindTexture(gl.TEXTURE_2D,shadowTexture);
  gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,1024,1024,0,gl.RGBA,gl.UNSIGNED_BYTE,null);
  for(const [key,value] of [[gl.TEXTURE_MIN_FILTER,gl.NEAREST],[gl.TEXTURE_MAG_FILTER,gl.NEAREST],
    [gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE],[gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE]])gl.texParameteri(gl.TEXTURE_2D,key,value);
  gl.bindFramebuffer(gl.FRAMEBUFFER,shadowTarget);
  gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,shadowTexture,0);
  gl.bindRenderbuffer(gl.RENDERBUFFER,shadowDepth);gl.renderbufferStorage(gl.RENDERBUFFER,gl.DEPTH_COMPONENT16,1024,1024);
  gl.framebufferRenderbuffer(gl.FRAMEBUFFER,gl.DEPTH_ATTACHMENT,gl.RENDERBUFFER,shadowDepth);
  const shadowsReady=gl.checkFramebufferStatus(gl.FRAMEBUFFER)===gl.FRAMEBUFFER_COMPLETE;
  gl.bindFramebuffer(gl.FRAMEBUFFER,null);gl.activeTexture(gl.TEXTURE0);
  let lastShadowAspect=0,lastShadowMoving=false;
  function updateShadows(aspect,impact){
    const moving=impact>0 || spectrum.some(value=>value>.0001);
    if(!shadowsReady || (!moving && !lastShadowMoving && lastShadowAspect===aspect))return;
    lastShadowMoving=moving;lastShadowAspect=aspect;
    gl.bindFramebuffer(gl.FRAMEBUFFER,shadowTarget);gl.viewport(0,0,1024,1024);
    gl.clearColor(1.,1.,1.,1.);gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);gl.enable(gl.DEPTH_TEST);
    gl.useProgram(shadowCaster);gl.bindBuffer(gl.ARRAY_BUFFER,mesh);
    const point=attribute(shadowCaster,'point',3,52),anchor=attribute(shadowCaster,'lot',3,52,28);
    gl.uniform1f(gl.getUniformLocation(shadowCaster,'aspect'),aspect);
    gl.uniform1f(gl.getUniformLocation(shadowCaster,'impact'),impact);
    gl.uniform1fv(gl.getUniformLocation(shadowCaster,'spectrum[0]'),spectrum);
    gl.drawArrays(gl.TRIANGLES,0,casterCount);
    gl.disableVertexAttribArray(anchor);gl.disableVertexAttribArray(point);
  }
  function attribute(p,name,size,stride=0,offset=0){
    const loc=gl.getAttribLocation(p,name);gl.enableVertexAttribArray(loc);gl.vertexAttribPointer(loc,size,gl.FLOAT,false,stride,offset);return loc;
  }
  function fullscreen(p){gl.useProgram(p);gl.bindBuffer(gl.ARRAY_BUFFER,screen);attribute(p,'point',2);gl.drawArrays(gl.TRIANGLES,0,6);}
  let performing=false, changedAt=0, startShow=0, intensity=0, spin=0, lastTime=0, onscreen=true;
  const look = [0, 1, 1, 1];
  let trafficTime = 10.4;
  const shaftMesh=gl.createBuffer();
  const corners=[[0,0],[1,0],[0,1],[0,1],[1,0],[1,1]];
  let layoutSeed=0, bufferedPairs=-1, shaftVertices=0;
  function scatterRigs(){
    layoutSeed=Math.floor(Math.random()*4294967296);
    bufferedPairs=-1;
  }
  function bufferRigs(wingPairs){
    if(bufferedPairs===wingPairs)return;
    const data=[];
    let rigId=0;
    function addDistrict(cells,offset,district){
      // Seed each district independently so resizing retains existing placements.
      let seed=(layoutSeed^Math.imul(district,0x9e3779b1))>>>0;
      for(const sites of cells.values()){
        seed=(Math.imul(seed,1664525)+1013904223)>>>0;
        const [x,z]=sites[Math.floor((seed/4294967296)*sites.length)];
        for(const head of [-1,1]){
          for(const uv of corners)data.push(...uv,x+offset,z,rigId,head);
        }
        rigId++;
      }
    }
    addDistrict(coreAlleys,0,0);
    for(let tile=0;tile<wingPairs;tile++){
      const edge=boundary+tile*tileWidth;
      addDistrict(wingAlleys,edge,tile+1);
      addDistrict(wingAlleys,-edge-tileWidth,-tile-1);
    }
    gl.bindBuffer(gl.ARRAY_BUFFER,shaftMesh);
    gl.bufferData(gl.ARRAY_BUFFER,new Float32Array(data),gl.DYNAMIC_DRAW);
    shaftVertices=data.length/6;
    bufferedPairs=wingPairs;
  }
  function drawShafts(w,h,wingPairs){
    if(intensity<.001 || !lightBands.some(value=>value>.003))return;
    bufferRigs(wingPairs);
    gl.useProgram(shafts);gl.bindBuffer(gl.ARRAY_BUFFER,shaftMesh);
    const corner=attribute(shafts,'corner',2,24,0), emitter=attribute(shafts,'emitter',4,24,8);
    const u=name=>gl.getUniformLocation(shafts,name);
    gl.uniform1f(u('aspect'),w/h);gl.uniform2f(u('pixel'),1/w,1/h);
    gl.uniform1f(u('clock'),trafficTime*look[3]);gl.uniform1f(u('show'),intensity);
    gl.uniform2fv(u('eye'),pointer);gl.uniform4fv(u('look'),look);
    gl.uniform1fv(u('lightBands[0]'),lightBands);
    gl.enable(gl.BLEND);gl.blendFunc(gl.ONE,gl.ONE);
    gl.drawArrays(gl.TRIANGLES,0,shaftVertices);
    gl.disable(gl.BLEND);gl.disableVertexAttribArray(corner);gl.disableVertexAttribArray(emitter);
  }
  scatterRigs();
  const spectrum=new Float32Array(8);
  const lightBands=new Float32Array(8);
  function balanceLights(){
    const peak=Math.max(...spectrum);
    const floor=Math.max(.095,peak*.52);
    let total=0;
    for(let i=0;i<lightBands.length;i++){
      const accent=Math.max(0,(spectrum[i]-floor)/(1.-floor));
      lightBands[i]=accent*accent*(3.-2.*accent);
      total+=lightBands[i];
    }
    // A dense chorus shares a fixed brightness budget across its active fixtures.
    const gain=Math.min(1,1.65/Math.max(total,.001));
    for(let i=0;i<lightBands.length;i++)lightBands[i]*=gain;
  }
  let beatStrength=0, beatTime=null;
  function render(now){
    scheduled=0;
    const newHit=beatStrength>0 && beatTime===null;
    if(!motion.matches && !newHit && now-lastTime<(performing?30:55)){ queue(); return; }
    const elapsed=Math.max(0,now-changedAt);
    const fade=motion.matches ? 1 : Math.min(1,Math.max(0,(elapsed-(performing?690:0))/(performing?460:160)));
    intensity=startShow+((performing?1:0)-startShow)*fade;
    if(performing && !motion.matches) spin=(spin+Math.min(.08,(now-lastTime)/1000)*(.92+.62*levels.bass))%(Math.PI*20);
    if(!motion.matches) trafficTime+=Math.min(.1,(now-lastTime)/1000);
    lastTime=now;
    if(newHit) beatTime=now;
    const age=now-beatTime;
    const impact=beatStrength && age<760 ? beatStrength*Math.exp(-age/125) : 0;
    const scale=Math.min(1.25,devicePixelRatio,1600/canvas.clientWidth);
    const w=Math.max(1,Math.round(canvas.clientWidth*scale)),h=Math.max(1,Math.round(canvas.clientHeight*scale));
    updateShadows(w/h,impact);
    gl.bindFramebuffer(gl.FRAMEBUFFER,target);
    if(canvas.width!==w||canvas.height!==h||!canvas.dataset.ready){
      canvas.width=w;canvas.height=h;gl.bindTexture(gl.TEXTURE_2D,texture);
      gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,w,h,0,gl.RGBA,gl.UNSIGNED_BYTE,null);
      gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,texture,0);
      gl.bindRenderbuffer(gl.RENDERBUFFER,depth);gl.renderbufferStorage(gl.RENDERBUFFER,gl.DEPTH_COMPONENT16,w,h);
      gl.framebufferRenderbuffer(gl.FRAMEBUFFER,gl.DEPTH_ATTACHMENT,gl.RENDERBUFFER,depth);
      if(gl.checkFramebufferStatus(gl.FRAMEBUFFER)!==gl.FRAMEBUFFER_COMPLETE)return;
    }
    gl.viewport(0,0,w,h);gl.clear(gl.DEPTH_BUFFER_BIT);gl.disable(gl.DEPTH_TEST);
    gl.useProgram(sky);gl.uniform2f(gl.getUniformLocation(sky,'horizonView'),w/h,pointer[0]);
    gl.uniform1i(gl.getUniformLocation(sky,'signAtlas'),2);fullscreen(sky);
    gl.enable(gl.DEPTH_TEST);gl.useProgram(ground);gl.bindBuffer(gl.ARRAY_BUFFER,mesh);
    function bindDistrict(buf){
      gl.bindBuffer(gl.ARRAY_BUFFER,buf);attribute(ground,'point',3,52);
      attribute(ground,'facade',4,52,12);attribute(ground,'lot',3,52,28);
      attribute(ground,'surfaceNormal',3,52,40);
    }
    bindDistrict(mesh);
    gl.uniform1i(gl.getUniformLocation(ground,'shadowMap'),5);
    gl.uniform1i(gl.getUniformLocation(ground,'shadowsReady'),shadowsReady);
    gl.uniform1i(gl.getUniformLocation(ground,'wallColor'),3);
    gl.uniform1i(gl.getUniformLocation(ground,'wallSurface'),4);
    gl.uniform1i(gl.getUniformLocation(ground,'masonryReady'),masonryImages===2);
    gl.uniform1i(gl.getUniformLocation(ground,'signAtlas'),2);
    gl.uniform1i(gl.getUniformLocation(ground,'cityProbe'),1);
    gl.uniform1i(gl.getUniformLocation(ground,'probeReady'),probeLoaded?1:0);
    const district=gl.getUniformLocation(ground,'districtOffset');
    gl.uniform1f(district,0);gl.uniform4fv(gl.getUniformLocation(ground,'look'),look);
    gl.uniform1f(gl.getUniformLocation(ground,'aspect'),w/h);
    gl.uniform2f(gl.getUniformLocation(ground,'pixel'),1/w,1/h);
    gl.uniform1f(gl.getUniformLocation(ground,'trafficTime'),trafficTime);
    gl.uniform1f(gl.getUniformLocation(ground,'impact'),impact);
    gl.uniform1fv(gl.getUniformLocation(ground,'lightBands[0]'),lightBands);
    gl.uniform1fv(gl.getUniformLocation(ground,'spectrum[0]'),spectrum);
    gl.uniform2fv(gl.getUniformLocation(ground,'eye'),pointer);gl.drawArrays(gl.TRIANGLES,0,coreCount);
    bindDistrict(wing);
    const halfWidth=(w/h)*(rowFront(totalRows)+24)/1.30+5;
    const wingPairs=Math.max(0,Math.ceil((halfWidth-boundary)/tileWidth));
    for(let tile=0;tile<wingPairs;tile++){
      const edge=boundary+tile*tileWidth;
      // Rows before the near edge of this tile's view frustum never enter the frame.
      // Include a row of margin for camera sway, overhanging trim and both tile edges.
      const firstRow=Math.min(totalRows,Math.max(0,Math.floor((((edge-4)*1.30*h/w)-20)/10)-2));
      const start=wingRows[firstRow];
      gl.uniform1f(district,edge);gl.drawArrays(gl.TRIANGLES,start,wingCount-start);
      gl.uniform1f(district,-edge-tileWidth);gl.drawArrays(gl.TRIANGLES,start,wingCount-start);
    }
    bindDistrict(crossingMesh);
    const lateralTiles=Math.ceil((halfWidth+blockWidth)/tileWidth);
    for(let tile=-lateralTiles;tile<=lateralTiles;tile++){
      const nearestX=Math.max(0.,Math.abs(tile)*tileWidth-blockWidth-2.);
      const first=Math.max(0,Math.floor((nearestX*1.30*h/w-24.)/crossPeriod));
      if(first>=crossingRows.length)continue;
      gl.uniform1f(district,tile*tileWidth);
      gl.drawArrays(gl.TRIANGLES,crossingRows[first],crossingCount-crossingRows[first]);
    }
    gl.disableVertexAttribArray(gl.getAttribLocation(ground,'facade'));
    gl.disableVertexAttribArray(gl.getAttribLocation(ground,'lot'));
    gl.disableVertexAttribArray(gl.getAttribLocation(ground,'surfaceNormal'));
    drawDisc(w/h,impact);
    gl.bindFramebuffer(gl.FRAMEBUFFER,null);gl.disable(gl.DEPTH_TEST);gl.useProgram(finish);gl.bindTexture(gl.TEXTURE_2D,texture);
    gl.uniform2f(gl.getUniformLocation(finish,'pixel'),1/w,1/h);
    gl.uniform4fv(gl.getUniformLocation(finish,'look'),look);
    gl.uniform1f(gl.getUniformLocation(finish,'impact'),impact);
    gl.uniform1f(gl.getUniformLocation(finish,'highs'),levels.highs);
    gl.uniform1f(gl.getUniformLocation(finish,'show'),intensity*intensity);
    gl.uniform2fv(gl.getUniformLocation(finish,'eye'),pointer);fullscreen(finish);
    drawShafts(w,h,wingPairs);
    canvas.dataset.ready='true';
    if(!motion.matches) queue();
  }
  canvas.addEventListener('jam-show', event => {
    performing=event.detail; if(performing){pointer.fill(0);scatterRigs();} startShow=intensity; changedAt=performance.now(); queue();
  });
  if ('IntersectionObserver' in window) new IntersectionObserver(([entry])=>{
    onscreen=entry.isIntersecting; if(onscreen) queue();
  }).observe(stage);
  document.addEventListener('visibilitychange',queue);
  function queue(){if(!scheduled && onscreen && !document.hidden)scheduled=requestAnimationFrame(render);}
  canvas.addEventListener('jam-spectrum', event => {
    if(!event.detail.bands || !performing || motion.matches){
      beatStrength=0; beatTime=null; spectrum.fill(0);
    }else{
      spectrum.set(event.detail.bands);
      if(event.detail.hit>0){
        beatStrength=event.detail.hit;
        beatTime=null;
      }
    }
    balanceLights();
    levels.bass = motion.matches ? 0 : event.detail.bass;
    levels.highs = motion.matches ? 0 : event.detail.highs;
    queue();
  });
  function aim(x,y){pointer[0]=x;pointer[1]=y;queue();}
  stage.addEventListener('pointermove',e=>{if(!performing && !motion.matches && e.pointerType==='mouse'){const r=stage.getBoundingClientRect();aim((e.clientX-r.left)/r.width*2-1,.5-(e.clientY-r.top)/r.height);}});
  stage.addEventListener('pointerleave',()=>{if(!performing)aim(0,0);});
  motion.addEventListener('change',()=>aim(0,0));
  canvas.addEventListener('webglcontextlost',()=>{delete canvas.dataset.ready;});
  new ResizeObserver(queue).observe(stage);queue();
  loadDisc().catch(()=>{delete canvas.dataset.disc;});
})();
