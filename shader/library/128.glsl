// Binary stellar images orbit through a spectrally resolved square-aperture PSF.
// Each star contributes incoherent intensity; the displayed RGB bands are illustrative.
const float ORBIT_E = 0.18;
const float ORBIT_A = 0.32;
const float ORBIT_RATE = 0.145;
const float TAU = 6.28318530718;

vec3 sincStable3(vec3 x) {
    vec3 x2 = x * x;
    vec3 series = vec3(1.0) - x2 / 6.0 + x2 * x2 / 120.0;
    vec3 safeX = mix(vec3(1e-4), x, step(vec3(1e-4), abs(x)));
    vec3 direct = sin(x) / safeX;
    return mix(direct, series, step(abs(x), vec3(0.035)));
}

vec3 squareAperturePSF(vec2 p, vec3 wavelength, float bandwidth) {
    vec3 phaseX = PI * 7.3 * p.x / wavelength;
    vec3 phaseY = PI * 7.3 * p.y / wavelength;
    vec3 sx = sincStable3(phaseX);
    vec3 sy = sincStable3(phaseY);
    vec3 intensity = sx * sx * sy * sy;
    if (uQuality > 0.5) {
        intensity *= exp(-0.5 * bandwidth * bandwidth
                        * (phaseX * phaseX + phaseY * phaseY));
    }
    return intensity;
}

vec3 keplerOrbit(float timeSeconds) {
    float meanAnomaly = mod(timeSeconds * ORBIT_RATE, TAU);
    float eccentricAnomaly = meanAnomaly;
    for (int i = 0; i < 5; ++i) {
        float f = eccentricAnomaly - ORBIT_E * sin(eccentricAnomaly) - meanAnomaly;
        float fp = max(1.0 - ORBIT_E * cos(eccentricAnomaly), 0.75);
        eccentricAnomaly -= f / fp;
    }
    vec2 position = ORBIT_A * vec2(cos(eccentricAnomaly) - ORBIT_E,
                                    sqrt(1.0 - ORBIT_E * ORBIT_E) * sin(eccentricAnomaly));
    return vec3(position, eccentricAnomaly);
}

float ringAA(float radiusFromCenter, float radius, float width, float aa) {
    return 1.0 - smoothstep(width - aa, width + aa, abs(radiusFromCenter - radius));
}

void mainImage(out vec4 color, in vec2 pixel) {
    vec2 p = uvp(pixel);
    float t = uTime;
    const float massRatio = 0.72;
    const float brightnessRatio = 0.62;
    float instrumentRoll = 0.28 + 0.026 * sin(t * 0.060);
    vec2 q = rot(instrumentRoll) * p;

    vec3 orbitState = keplerOrbit(t);
    vec2 separation = orbitState.xy;
    float eccentricAnomaly = orbitState.z;
    vec2 brightStar = -separation * (massRatio / (1.0 + massRatio));
    vec2 warmStar = separation / (1.0 + massRatio);

    vec3 blueWhiteLambda = vec3(1.04, 0.94, 0.84);
    vec3 amberLambda = vec3(1.22, 1.08, 0.94);
    vec3 psfA = squareAperturePSF(q - brightStar, blueWhiteLambda, 0.018);
    vec3 psfB = squareAperturePSF(q - warmStar, amberLambda, 0.022);
    vec3 pairIntensity = psfA * vec3(0.78, 0.91, 1.12)
                       + psfB * vec3(1.12, 0.84, 0.62) * brightnessRatio;
    vec3 diffraction = pow(vec3(1.0) - exp(-pairIntensity * 9.6), vec3(0.77));

    float coreA = exp(-dot(q - brightStar, q - brightStar) * 3300.0);
    float coreB = exp(-dot(q - warmStar, q - warmStar) * 3500.0);
    vec3 stellarCores = vec3(0.86, 0.95, 1.0) * coreA * 0.086
                      + vec3(1.0, 0.80, 0.55) * coreB * 0.070;

    // The relative orbit ellipse preserves the original binary-system framing.
    vec2 ellipsePoint = q - vec2(-ORBIT_A * ORBIT_E, 0.0);
    float ellipseY = ORBIT_A * sqrt(1.0 - ORBIT_E * ORBIT_E);
    float ellipseRadius = length(vec2(ellipsePoint.x / ORBIT_A, ellipsePoint.y / ellipseY));
    float ellipseAngle = atan(ellipsePoint.y / ellipseY, ellipsePoint.x / ORBIT_A);
    float trailDelta = mod(eccentricAnomaly - ellipseAngle + TAU, TAU);
    float orbitTrail = exp(-trailDelta * 2.6) * (1.0 - smoothstep(0.95, 1.40, trailDelta));
    float orbitDash = 0.58 + 0.42 * step(0.20, abs(sin(ellipseAngle * 24.0)));
    float orbitTrack = (1.0 - smoothstep(0.010, 0.025, abs(ellipseRadius - 1.0)))
                     * orbitDash * (0.18 + 0.82 * orbitTrail);

    float r = length(p);
    float aa = max(fwidth(r), 2.0 / min(uResolution.x, uResolution.y));
    float aperture = 1.0 - smoothstep(0.925 - aa, 0.925 + aa, r);
    float outer = ringAA(r, 0.925, 0.0022, aa);
    float rimOuter = ringAA(r, 0.944, 0.0014, aa);
    float rimInner = ringAA(r, 0.912, 0.0010, aa);
    float inner = ringAA(r, 0.765, 0.0012, aa);
    float bezel = ringAA(r, 0.788, 0.0008, aa);
    float fine = ringAA(r, 0.680, 0.00075, aa);
    float guideA = ringAA(r, 0.480, 0.0007, aa);
    float guideB = ringAA(r, 0.610, 0.00065, aa);
    float angle = atan(p.y, p.x);
    float minorTicks = (1.0 - smoothstep(0.06, 0.18, abs(sin(angle * 48.0))))
                     * (smoothstep(0.855, 0.862, r) - smoothstep(0.887, 0.894, r));
    float majorTicks = (1.0 - smoothstep(0.035, 0.13, abs(sin(angle * 12.0))))
                     * (smoothstep(0.842, 0.850, r) - smoothstep(0.895, 0.903, r));
    float axisMarks = (1.0 - smoothstep(0.015, 0.09, abs(sin(angle * 4.0))))
                    * (smoothstep(0.820, 0.830, r) - smoothstep(0.905, 0.915, r));
    float microTicks = (1.0 - smoothstep(0.025, 0.10, abs(sin(angle * 72.0))))
                     * (smoothstep(0.796, 0.802, r) - smoothstep(0.815, 0.821, r));
    float rimGlow = exp(-abs(r - 0.928) * 230.0);
    float crossX = (1.0 - smoothstep(0.0012, 0.0028, abs(q.y)))
                 * (1.0 - smoothstep(0.52, 0.58, abs(q.x)));
    float crossY = (1.0 - smoothstep(0.0012, 0.0028, abs(q.x)))
                 * (1.0 - smoothstep(0.52, 0.58, abs(q.y)));

    vec3 bg = vec3(0.0025, 0.0050, 0.0120);
    bg += vec3(0.005, 0.012, 0.024) * exp(-r * r * 2.0);
    vec3 frame = vec3(0.045, 0.105, 0.145) * (outer * 0.85 + inner * 0.30 + fine * 0.16);
    frame += vec3(0.055, 0.145, 0.190) * (rimOuter * 0.70 + rimInner * 0.55 + rimGlow * 0.055);
    frame += vec3(0.030, 0.075, 0.105) * (bezel * 0.55 + microTicks * 0.75);
    frame += vec3(0.035, 0.075, 0.105) * minorTicks;
    frame += vec3(0.075, 0.160, 0.210) * majorTicks;
    frame += vec3(0.110, 0.200, 0.250) * axisMarks;
    frame += vec3(0.018, 0.065, 0.095) * (guideA * 0.55 + guideB * 0.40);
    frame += vec3(0.035, 0.180, 0.250) * orbitTrack;

    vec3 image = bg + (diffraction + stellarCores) * aperture + frame;
    image += vec3(0.006, 0.018, 0.032) * (crossX + crossY) * 0.12;
    image *= 1.0 - 0.32 * smoothstep(0.84, 0.99, r);
    color = vec4(clamp(image, 0.0, 1.0), 1.0);
}
