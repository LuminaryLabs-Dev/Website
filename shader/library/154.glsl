// Wavefront rings drift while a detector scan crosses the spectral orders.
float softBell(float x,float width){
    return 1.0-smoothstep(0.72,1.55,abs(x)/max(width,0.0001));
}
float sincSafe(float x){
    float x2=x*x;
    return abs(x)<0.045 ? 1.0-x2/6.0+x2*x2/120.0 : sin(x)/x;
}
float sevenSlitFactor(float alpha){
    float c=cos(alpha),c2=c*c,c4=c2*c2,c6=c4*c2;
    float amplitude=(64.0*c6-80.0*c4+24.0*c2-1.0)/7.0;
    return amplitude*amplitude;
}
vec3 spectralColor(float wavelength01){
    vec3 d=(vec3(wavelength01)-vec3(0.84,0.51,0.13))*vec3(4.15,4.75,5.10);
    return exp(-d*d);
}
void mainImage(out vec4 color,in vec2 pixel){
    float t=uTime;
    vec2 p=uvp(pixel);
    float aspect=uResolution.x/uResolution.y;
    float alignment=0.0065*sin(t*0.24)+0.0020*sin(t*0.071+1.2);
    p=rot(0.018*sin(t*0.18))*p;
    float angle=atan(p.x*0.56)+alignment;
    float sinTheta=sin(angle);
    vec3 diffraction=vec3(0.0);
    float transverse=exp(-p.y*p.y*4.15);
    for(int i=0;i<10;i++){
        if(i>=7&&uQuality<0.5)break;
        float w=float(i)/9.0;
        float lambda=mix(0.405,0.705,w);
        float alpha=PI*3.10*sinTheta/lambda;
        float beta=PI*0.46*sinTheta/lambda;
        float aperture=sincSafe(beta);
        float array=sevenSlitFactor(alpha);
        float spectralPower=array*aperture*aperture;
        diffraction+=spectralColor(w)*spectralPower*transverse;
    }
    float sourceX=mix(-0.82,-1.30,smoothstep(0.82,1.45,aspect));
    float radial=length(p-vec2(sourceX,0.0));
    float wavePhase=radial*24.0-t*0.28;
    float wavefront=smoothstep(0.91,0.999,cos(wavePhase));
    float waveMask=1.0-smoothstep(sourceX+0.15,sourceX+0.75,p.x);
    float vignette=1.0-smoothstep(0.55,2.35,length(p*vec2(0.58,0.92)));
    vec3 c=vec3(0.0018,0.0032,0.0075);
    c+=vec3(0.0035,0.0070,0.0140)*vignette;
    c+=diffraction*0.49;
    c+=vec3(0.030,0.065,0.105)*wavefront*waveMask*0.52;
    float bloom=softBell(p.y,0.72)*(1.0-smoothstep(0.0,1.75,abs(p.x)));
    c+=vec3(0.025,0.050,0.085)*bloom*0.17;
    float slit=softBell(p.y,0.13);
    c+=vec3(0.010,0.017,0.029)*slit;
    float railDistance=abs(abs(p.y)-0.835);
    float rail=softBell(railDistance,0.0075);
    float minor=1.0-smoothstep(0.025,0.10,abs(fract(p.x*18.0+0.5)-0.5));
    float major=1.0-smoothstep(0.022,0.080,abs(fract(p.x*4.0+0.5)-0.5));
    c+=vec3(0.040,0.067,0.105)*rail*(0.16+minor*0.24+major*0.62);
    for(int m=1;m<=3;m++){
        float orderX=float(m)*0.34;
        float marker=softBell(abs(p.x)-orderX,0.011)*softBell(abs(p.y)-0.835,0.027);
        vec3 tint=mix(vec3(0.12,0.34,0.54),vec3(0.50,0.22,0.46),float(m-1)/2.0);
        c+=tint*marker*0.26;
    }
    float center=softBell(p.x,0.010)*softBell(p.y,0.64);
    c+=vec3(0.34,0.48,0.66)*center*0.12;
    float scanExtent=mix(0.38,0.72,smoothstep(0.65,1.60,aspect));
    float scanX=scanExtent*sin(t*0.21);
    float scanHalo=softBell(p.x-scanX,0.045)*softBell(p.y,0.78);
    float scanCore=softBell(p.x-scanX,0.008)*softBell(p.y,0.72);
    c+=vec3(0.025,0.080,0.135)*scanHalo*0.38;
    c+=vec3(0.055,0.165,0.235)*scanCore*0.48;
    float scanMarker=softBell(p.x-scanX,0.016)*softBell(abs(p.y)-0.835,0.026);
    c+=vec3(0.10,0.32,0.46)*scanMarker*0.42;
    c*=0.95+0.05*sin(t*0.32);
    color=vec4(clamp(c,0.0,1.0),1.0);
}