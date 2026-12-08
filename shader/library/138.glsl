// Seahorse Filigree — P03
// Final candidate: a closer, quieter seahorse-valley study with six orbit traps,
// distance-estimated nacre edges, and a deterministic 60-second harmonic motion cycle.
void mainImage(out vec4 color, in vec2 pixel) {
    const float TAU = 6.28318530718;
    float phase = TAU * uTime / 60.0;
    float aspect = uResolution.x / max(1.0, uResolution.y);
    float portrait = 1.0 - smoothstep(0.78, 1.28, aspect);

    vec2 p = uvp(pixel);
    vec2 focus = mix(vec2(0.035, -0.035), vec2(-0.018, 0.095), portrait);
    p -= focus;
    p *= vec2(mix(1.0, 0.96, portrait), mix(1.0, 1.02, portrait));
    p = rot(0.018 * sin(phase) + 0.006 * cos(phase)) * p;

    // The exact seahorse-valley center remains the mathematical anchor.
    // A restrained breathing zoom and harmonic drift form a seamless 60s cycle.
    float zoom = 0.00130 * exp(0.055 * sin(phase) + 0.020 * cos(phase));
    vec2 center = vec2(-0.743643887, 0.131825904)
                + vec2(0.000009 * sin(phase), 0.000008 * cos(phase) + 0.000003 * sin(2.0*phase));
    vec2 c = center + p * zoom;

    vec2 z = vec2(0.0);
    vec2 dz = vec2(0.0);
    float m = 0.0;
    float iterations = 0.0;
    float trapRing = 10.0;
    float trapCross = 10.0;
    float trapPetal = 10.0;
    float trapKnot = 10.0;
    float trapLobe = 10.0;
    float trapCubic = 10.0;
    float ringRadius = 0.675 + 0.004 * sin(2.0*phase + 0.35) + 0.002 * cos(phase);
    float ringRadius2 = ringRadius * ringRadius;
    int limit = uQuality < 0.5 ? 80 : 112;

    for (int i = 0; i < 112; i++) {
        if (i >= limit) break;
        float oldX = z.x;
        float oldY = z.y;
        float oldDx = dz.x;
        float oldDy = dz.y;
        dz = vec2(2.0*(oldX*oldDx - oldY*oldDy) + 1.0,
                  2.0*(oldX*oldDy + oldY*oldDx));
        z = vec2(oldX*oldX - oldY*oldY, 2.0*oldX*oldY) + c;
        float x2 = z.x*z.x;
        float y2 = z.y*z.y;
        float xy = z.x*z.y;
        float x2MinusY2 = x2 - y2;
        m = x2 + y2;
        float cubicReal = z.x * (x2 - 3.0*y2);

        // Orbit traps are complementary projections of the same complex orbit.
        trapRing = min(trapRing, abs(m - ringRadius2));
        trapCross = min(trapCross, abs(xy));
        trapPetal = min(trapPetal, abs(x2MinusY2));
        trapKnot = min(trapKnot, abs(xy*x2MinusY2));
        trapLobe = min(trapLobe, abs(m - 0.42));
        trapCubic = min(trapCubic, abs(cubicReal - 0.24));
        iterations = float(i) + 1.0;
        if (m > 64.0) break;
    }

    float radius = sqrt(max(m, 1.0001));
    float smoothIter = iterations;
    if (m > 64.0) {
        smoothIter = iterations + 1.0 - log2(max(1.0, log2(max(2.0, radius))));
    }
    float distanceEstimate = 0.0;
    if (m > 64.0) {
        distanceEstimate = 0.5 * log(radius) * radius / max(length(dz), 1e-7);
    }
    float pixelWorld = 2.0 * zoom / max(1.0, min(uResolution.x, uResolution.y));
    float distancePixels = distanceEstimate / max(pixelWorld, 1e-9);
    float edgeCore = m > 64.0 ? exp(-distancePixels * 9.0) : 0.0;
    float edgeHalo = m > 64.0 ? exp(-distancePixels * 1.75) : 0.0;

    // Narrow, fixed orbit-trap widths suppress the long bands without erasing lace.
    float ringLine = 1.0 - smoothstep(0.000055, 0.00024, trapRing);
    float crossLine = 1.0 - smoothstep(0.000018, 0.00011, trapCross);
    float petalLine = 1.0 - smoothstep(0.000055, 0.00036, trapPetal);
    float knotLine = 1.0 - smoothstep(0.00000016, 0.00000105, trapKnot);
    float lobeLine = 1.0 - smoothstep(0.00004, 0.00018, trapLobe);
    float cubicLine = 1.0 - smoothstep(0.000075, 0.00034, trapCubic);
    float filigree = clamp(0.20*ringLine + 0.20*crossLine + 0.18*petalLine
                         + 0.20*knotLine + 0.08*lobeLine + 0.14*cubicLine, 0.0, 1.0);

    float band = 0.5 + 0.5*cos(smoothIter*0.29 + filigree*0.85);
    float contour = 0.5 + 0.5*cos(smoothIter*0.115 + filigree*1.25);
    vec3 abyss = vec3(0.0015, 0.0050, 0.0120);
    vec3 midnight = vec3(0.0035, 0.0180, 0.0380);
    vec3 blue = vec3(0.0080, 0.0430, 0.0780);
    vec3 teal = vec3(0.0100, 0.0950, 0.1180);
    vec3 exterior = mix(midnight, blue, 0.24 + 0.44*band);
    exterior = mix(exterior, teal, 0.16*pow(contour, 2.0));
    vec3 interior = abyss + vec3(0.0025, 0.0100, 0.0180)*filigree;
    vec3 col = m > 64.0 ? exterior : interior;

    // The boundary carries the light; orbit accents stay secondary and precise.
    vec3 nacre = vec3(0.50, 0.82, 0.80);
    vec3 copper = vec3(0.82, 0.34, 0.15);
    vec3 champagne = vec3(0.98, 0.73, 0.43);
    vec3 blueSilver = vec3(0.18, 0.48, 0.62);
    float shimmer = 0.5 + 0.5*sin(smoothIter*0.12 + filigree*2.2 + phase);
    vec3 rim = mix(nacre, champagne, smoothstep(0.34, 0.84, shimmer));
    float interference = 0.5 + 0.5*cos(atan(z.y, z.x)*3.0 + smoothIter*0.16 + phase*2.0);
    vec3 iridescent = mix(nacre, mix(blueSilver, champagne, interference), 0.34);
    rim = mix(rim, iridescent, 0.28);
    col += rim * (edgeCore*1.62 + edgeHalo*0.018);
    col += copper * ringLine * 0.045;
    col += nacre * crossLine * 0.145;
    col += blueSilver * petalLine * 0.105;
    col += champagne * knotLine * 0.205;
    col += vec3(0.025, 0.30, 0.37) * lobeLine * 0.028;
    col += vec3(0.48, 0.74, 0.70) * cubicLine * 0.12;

    float engraving = pow(max(0.0, 0.5 + 0.5*cos(smoothIter*0.47 + filigree*1.3)), 17.0);
    col += vec3(0.012, 0.085, 0.115) * engraving * 0.06;
    float pearlFlash = pow(max(0.0, 0.5 + 0.5*cos(smoothIter*0.18 + phase*2.0)), 12.0);
    col += vec3(0.045, 0.19, 0.22) * pearlFlash * (0.045 + 0.08*filigree);

    float haze = exp(-dot(p*0.46, p*0.46) * 1.05);
    col += vec3(0.0035, 0.014, 0.024) * haze;
    float vignette = 1.0 - smoothstep(1.72, 2.95, length(p));
    col *= 0.91 + 0.09*vignette;
    col = col / (1.0 + col);
    col = pow(max(col, 0.0), vec3(0.69));
    color = vec4(clamp(col, 0.0, 1.0), 1.0);
}
