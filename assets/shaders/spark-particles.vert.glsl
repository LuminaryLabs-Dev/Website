precision highp float;
attribute vec3 aSpawn;
attribute float aBirthTime;
attribute vec3 aVelocity;
attribute float aLifetime;
attribute float aDrag;
attribute float aSizeMix;
attribute float aType;
attribute float aColorClass;

uniform vec2 uResolution;
uniform float uTime;          // seconds since click

varying vec2 vDirection;
varying float vAge;
varying float vAlpha;
varying float vSizeMix;
varying float vType;
varying float vColorClass;

vec3 projectBulbPoint(vec3 point)
{
    // The bulb and the embers share one orthographic camera.
    float aspect=uResolution.x/max(uResolution.y,1.0);
    float zoom=1.0+0.033*exp(-uTime*8.0)*sin(uTime*25.0)+0.11*smoothstep(0.8,2.1,uTime);
    return vec3(point.xy*2.0*min(1.0/3.58,aspect/2.18)*zoom,3.75-point.z);
}

void main()
{
    // One-shot 3D ballistic particles; no modulo or camera-aligned radial burst.
    float ageSeconds=uTime-aBirthTime;
    float t=max(ageSeconds,0.0);
    float alive=step(0.0,ageSeconds)*(1.0-step(aLifetime,t));
    float drag=max(aDrag,0.05);
    float travel=(1.0-exp(-drag*t))/drag;
    vec3 point=aSpawn+aVelocity*travel;
    float gravity=aType>1.5 ? 0.58 : (aType>0.5 ? 1.30 : 1.74);
    point.y-=0.5*gravity*t*t;
    // Let the last embers drift as drag slows the burst.
    point.x+=0.018*sin(t*8.0+aSpawn.x*25.0)*t;
    point.z+=0.012*cos(t*6.0+aSpawn.z*17.0)*t;
    vec3 projected=projectBulbPoint(point);
    vec2 velocity=aVelocity.xy*exp(-drag*t)-vec2(0.0,gravity*t);
    vDirection=normalize(velocity*vec2(1.0,-1.0)+vec2(0.00001));
    float aspect=uResolution.x/max(uResolution.y,1.0);
    gl_Position=alive>0.5&&projected.z>0.2
        ? vec4(projected.x/aspect,projected.y,0.0,1.0)
        : vec4(2.0,2.0,0.0,1.0);
    float perspective=clamp(3.75/max(projected.z,0.4),0.55,2.5);
    gl_PointSize=clamp(mix(4.0,12.0,aSizeMix)
                 *perspective*(aType>0.5&&aType<1.5?1.35:1.0),2.0,18.0);
    vAge=clamp(t/max(aLifetime,0.001),0.0,1.0);
    vAlpha=alive*clamp((projected.z-0.2)*4.0,0.0,1.0)
          *smoothstep(0.0,0.055,t)
          *(1.0-smoothstep(0.64,1.0,vAge))
          *mix(1.0,0.62,aSizeMix);
    vSizeMix=aSizeMix;
    vType=aType;
    vColorClass=aColorClass;
}
