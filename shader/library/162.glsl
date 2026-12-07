// Burning Ship Coast — final consolidation of pass 3
// Piecewise-real Jacobian distance estimation preserves the true fold map;
// smooth escape count controls bathymetry while the distance field controls shore detail.
void mainImage(out vec4 color, in vec2 pixel){
    vec2 p = uvp(pixel);
    float t = uTime;
    float zoom = 0.0350 + 0.0017 * sin(t * 0.078);
    vec2 c = vec2(-1.755, -0.024)
            + vec2(0.00024 * sin(t * 0.052), 0.00018 * cos(t * 0.061))
            + p * zoom;

    vec2 z = vec2(0.0);
    vec2 dx = vec2(0.0), dy = vec2(0.0);
    float radius2 = 0.0;
    float orbit = 1000.0;
    float iter = 0.0;
    for (int i = 0; i < 160; ++i){
        if (i >= 104 && uQuality < 0.5) break;
        vec2 a = abs(z);
        float sx = z.x < 0.0 ? -1.0 : 1.0;
        float sy = z.y < 0.0 ? -1.0 : 1.0;
        float j00 = 2.0 * a.x * sx;
        float j01 = -2.0 * a.y * sy;
        float j10 = 2.0 * a.y * sx;
        float j11 = 2.0 * a.x * sy;
        vec2 oldDx = dx, oldDy = dy;
        dx = vec2(j00 * oldDx.x + j01 * oldDx.y + 1.0,
                  j10 * oldDx.x + j11 * oldDx.y);
        dy = vec2(j00 * oldDy.x + j01 * oldDy.y,
                  j10 * oldDy.x + j11 * oldDy.y + 1.0);
        z = vec2(a.x * a.x - a.y * a.y, 2.0 * a.x * a.y) + c;
        radius2 = dot(z, z);
        orbit = min(orbit, min(abs(z.x) + 0.28 * abs(z.y), abs(length(z) - 0.72)));
        iter = float(i + 1);
        if (radius2 > 256.0) break;
    }

    float escaped = step(256.0, radius2);
    float radius = sqrt(max(radius2, 1e-8));
    float smoothIter = iter;
    if (escaped > 0.5){
        smoothIter = iter + 1.0 - log2(max(1.0001, log2(radius)));
    }
    float aa = dot(dx, dx), ab = dot(dx, dy), bb = dot(dy, dy);
    float disc = sqrt(max((aa - bb) * (aa - bb) + 4.0 * ab * ab, 0.0));
    float sigma = sqrt(max(1e-12, 0.5 * (aa + bb + disc)));
    float de = escaped > 0.5
        ? 0.5 * radius * log(max(radius, 1.0001)) / max(sigma, 1e-8)
        : 0.0;
    float logD = log2(max(de, 1e-8));
    float logAA = max(fwidth(logD), 0.014);
    vec2 grad = vec2(dFdx(logD), dFdy(logD));
    vec2 shoreNormal = normalize(grad + vec2(1e-5));
    float sunFacing = max(0.0, dot(shoreNormal, normalize(vec2(-0.68, 0.73))));
    float shoreLight = 0.50 + 0.50 * sunFacing;

    // Smooth escape count and low-frequency flow define water depth.
    float current = fb(p * 3.8 + vec2(t * 0.017, -t * 0.009));
    float flow = fb(p * 1.9 + vec2(-t * 0.005, t * 0.003));
    float oceanNoise = fb(p * 2.4 + vec2(t * 0.004, -t * 0.002));
    float broadDepth = clamp(0.48 + 0.14 * p.y - 0.075 * p.x
                           + (oceanNoise - 0.5) * 0.16, 0.0, 1.0);
    float spectral = 0.5 + 0.5 * cos(smoothIter * 0.055 + flow * 0.7 + t * 0.025);
    vec3 abyss = vec3(0.0025, 0.008, 0.022);
    vec3 blueWater = vec3(0.006, 0.038, 0.075);
    vec3 lagoon = vec3(0.012, 0.135, 0.142);
    vec3 water = mix(abyss, blueWater, smoothstep(0.05, 0.70, broadDepth));
    water = mix(water, lagoon, smoothstep(0.56, 0.96, broadDepth) * 0.52);
    water += vec3(0.0025, 0.009, 0.014) * spectral;

    float tidePhase = p.y * 12.0 + p.x * 2.2 + current * 1.8 + flow * 1.0 + t * 0.068;
    float crest = smoothstep(0.88, 0.995, 0.5 + 0.5 * sin(tidePhase));
    water += crest * vec3(0.010, 0.052, 0.065) * (0.45 + 0.55 * broadDepth);

    // Sparse, broad logarithmic bathymetric contours.
    float contourPhase = fract(logD * 0.54 + flow * 0.028 + t * 0.010);
    float contourDistance = min(contourPhase, 1.0 - contourPhase);
    float contourWidth = 0.028 + logAA * 0.16;
    float contours = 1.0 - smoothstep(contourWidth, contourWidth + 0.050, contourDistance);
    water = mix(water, vec3(0.010, 0.075, 0.095), contours * 0.10);

    // Basalt shelves use orbit-trap relief and sparse mineral veins.
    float grain = fb(p * vec2(8.0, 11.0) + vec2(t * 0.0008, -t * 0.0005));
    float ridgePhase = orbit * 21.0 + grain * 2.4;
    float ridge = 0.5 + 0.5 * cos(ridgePhase);
    float striation = 0.5 + 0.5 * cos(p.y * 29.0 + p.x * 5.5 + grain * 3.0);
    vec3 basalt = mix(vec3(0.005, 0.010, 0.019), vec3(0.032, 0.040, 0.045),
                      clamp(grain * 0.48 + ridge * 0.12 + striation * 0.07, 0.0, 1.0));
    float mineralVein = pow(max(0.0, cos(ridgePhase * 1.30)), 18.0) * exp(-orbit * 1.7);
    basalt += vec3(0.20, 0.075, 0.022) * mineralVein * 0.22;

    float goldRim = exp(-pow((logD - log2(0.00014)) * 1.12, 2.0));
    float foam = exp(-pow((logD - log2(0.000042)) * 1.75, 2.0));
    float shelf = exp(-pow((logD - log2(0.00062)) * 0.82, 2.0));
    float foamBreakup = mix(0.52, 1.0, fb(p * 13.0 + vec2(t * 0.010, -t * 0.006)));
    float glint = pow(max(0.0, dot(shoreNormal, normalize(vec2(-0.72, 0.69)))), 5.0);
    float landMask = 1.0 - smoothstep(log2(0.000025), log2(0.000095), logD);
    vec3 coast = mix(water, basalt, landMask);
    coast += vec3(0.92, 0.44, 0.13) * goldRim * shoreLight * 0.98;
    coast += vec3(0.58, 0.88, 0.80) * foam * foamBreakup * shoreLight * 0.68;
    coast += vec3(0.08, 0.20, 0.18) * shelf * (1.0 - landMask) * 0.16;
    coast += vec3(0.15, 0.060, 0.018) * mineralVein * (1.0 - escaped) * 0.30;
    coast += vec3(0.13, 0.10, 0.045) * glint * goldRim * 0.16;

    float sunGlow = exp(-dot(p - vec2(0.82, 0.58), p - vec2(0.82, 0.58)) * 1.45);
    coast += vec3(0.10, 0.045, 0.014) * sunGlow * (0.16 + 0.06 * sin(t * 0.10));
    float vignette = 1.0 - 0.20 * smoothstep(0.78, 2.40, length(p));
    coast *= vignette;
    color = vec4(tone(coast * 1.90), 1.0);
}
