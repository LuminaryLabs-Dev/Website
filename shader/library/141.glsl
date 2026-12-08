// Hyperbolic Mosaic — pass 03
// Final refinement: legible recursive boundary, enamel relief, a richer center seal,
// and an instrument-like gold bezel around the original sevenfold hyperbolic mosaic.
const float HM_TAN_SECTOR = 0.4815746188;
const vec2 HM_INVERSION_CENTER = vec2(1.32, 0.0);
const float HM_INVERSION_R2 = 0.7424;

vec2 hmMobiusDisk(vec2 z, vec2 a) {
    // Complex (z-a)/(1-conjugate(a)*z); this is an isometry of the Poincare disk.
    vec2 numerator = z - a;
    vec2 denominator = vec2(1.0 - dot(a, z), a.y * z.x - a.x * z.y);
    float d2 = max(dot(denominator, denominator), 0.0001);
    return vec2(dot(numerator, denominator),
                numerator.y * denominator.x - numerator.x * denominator.y) / d2;
}

vec2 hmFoldSeven(vec2 z) {
    float a = atan(z.y, z.x);
    float sector = 2.0 * PI / 7.0;
    float folded = mod(a + PI / 7.0, sector) - PI / 7.0;
    z = length(z) * vec2(cos(folded), sin(folded));
    z.y = abs(z.y);
    return z;
}

vec2 hmUnfoldToCell(vec2 p, out float depth) {
    vec2 z = p;
    depth = 0.0;
    for (int i = 0; i < 20; ++i) {
        z = hmFoldSeven(z);
        vec2 v = z - HM_INVERSION_CENTER;
        float d2 = dot(v, v);
        if (d2 > HM_INVERSION_R2 || d2 < 0.00001) break;
        // The inversion circle is orthogonal to the unit disk boundary:
        // |center|^2 - radius^2 = 1.0, so its arcs are Poincare geodesics.
        z = HM_INVERSION_CENTER + v * (HM_INVERSION_R2 / d2);
        depth += 1.0;
    }
    return z;
}

void mainImage(out vec4 color, in vec2 pixel) {
    vec2 p = uvp(pixel) * 1.04;
    float screenR = length(p);
    float aa = max(fwidth(screenR), 1.0 / min(uResolution.x, uResolution.y));
    float screenAngle = atan(p.y, p.x);
    float t = uTime;

    vec3 bg = mix(vec3(0.004, 0.008, 0.014), vec3(0.014, 0.024, 0.038),
                  1.0 - smoothstep(0.12, 1.9, screenR));
    float ambientHalo = exp(-abs(screenR - 1.012) * 26.0);
    bg += vec3(0.045, 0.027, 0.011) * ambientHalo;

    if (screenR < 0.98) {
        // Bounded Möbius drift and a slow spin animate the tiling without breaking its geodesics.
        vec2 mobiusOffset = 0.058 * vec2(cos(t * 0.165), sin(t * 0.165));
        mobiusOffset += 0.016 * vec2(cos(t * 0.31 + 0.8), sin(t * 0.27 + 0.8));
        vec2 q = hmMobiusDisk(rot(t * 0.032) * p, mobiusOffset);

        float depth;
        vec2 z = hmUnfoldToCell(q, depth);
        float rz = length(z);
        float za = atan(z.y, z.x);

        float edgeA = z.y;
        float edgeB = abs(z.x * HM_TAN_SECTOR - z.y);
        float edgeC = abs(length(z - HM_INVERSION_CENTER) - sqrt(HM_INVERSION_R2));
        float edge = min(edgeA, min(edgeB, edgeC));
        float edgeAA = clamp(fwidth(edge), 0.0008, 0.0038);

        float parity = mod(depth, 2.0);
        vec3 tealDark = vec3(0.012, 0.073, 0.095);
        vec3 tealLight = vec3(0.050, 0.190, 0.198);
        vec3 redDark = vec3(0.205, 0.029, 0.021);
        vec3 redLight = vec3(0.395, 0.083, 0.033);
        float facet = 0.5 + 0.5 * cos(14.0 * rz + 1.55 * cos(7.0 * za));
        float satin = 0.5 + 0.5 * cos(24.0 * rz - 1.8 * cos(7.0 * za));
        vec3 enamel = mix(mix(tealDark, tealLight, facet * 0.62),
                          mix(redDark, redLight, facet * 0.62), parity);

        // A restrained relief field gives each ceramic tile a directional studio-light response.
        float relief = 0.5 + 0.28 * cos(9.0 * rz + 0.85 * cos(7.0 * za))
                           + 0.12 * cos(21.0 * rz - 1.4 * cos(7.0 * za));
        vec2 reliefSlope = vec2(cos(9.0 * rz + 0.85 * cos(7.0 * za)),
                                sin(7.0 * za + 2.0 * rz));
        float keyLight = 0.82 + 0.13 * relief + 0.05 * max(0.0, dot(normalize(reliefSlope + vec2(0.12, 0.2)), normalize(vec2(-0.55, 0.83))));
        enamel *= keyLight * (0.90 + 0.10 * satin);

        // Moving glaze is a smooth time function; no phase reset or discontinuous pulse.
        float glazeSweep = pow(max(0.0, cos(7.0 * za + 3.6 * rz - t * 0.12)), 24.0);
        float softSpec = pow(max(0.0, cos(screenAngle - t * 0.115 + screenR * 1.7)), 26.0);
        enamel += glazeSweep * vec3(0.105, 0.077, 0.035);
        enamel += softSpec * vec3(0.032, 0.025, 0.013) * (0.35 + 0.65 * (1.0 - parity));

        // Layered seam: recessed shadow, antique-gold body, then a narrow champagne ridge.
        float seamShadow = 1.0 - smoothstep(0.014, 0.052, edge);
        float seamBody = 1.0 - smoothstep(edgeAA * 0.70, 0.010 + edgeAA, edge);
        float seamRidge = exp(-abs(edge - 0.0060) * 360.0);
        vec3 antiqueGold = vec3(0.34, 0.185, 0.052);
        vec3 gold = vec3(0.77, 0.455, 0.135);
        vec3 champagne = vec3(1.0, 0.79, 0.43);
        enamel *= 1.0 - 0.20 * seamShadow;
        enamel += antiqueGold * seamShadow * 0.12;
        enamel = mix(enamel, gold, seamBody * 0.84);
        enamel += champagne * seamRidge * 0.15;

        // Sparse engraved arcs add fine craft detail without filling the whole cell.
        float etchWave = abs(sin(15.0 * rz + 1.1 * cos(7.0 * za)));
        float etch = 1.0 - smoothstep(0.977, 0.998, etchWave);
        enamel += vec3(0.12, 0.072, 0.025) * etch * 0.055;

        // Fade only the finest outer generations, keeping the hyperbolic fringe recognizable.
        float boundaryFade = smoothstep(0.935, 0.985, screenR);
        enamel = mix(enamel, vec3(0.013, 0.024, 0.032), boundaryFade * 0.66);

        // Sevenfold center seal: an engraved bezel, dark enamel core and small amber star.
        float centerR = length(q);
        float centerAngle = atan(q.y, q.x);
        float bezel = 1.0 - smoothstep(0.0030, 0.0070, abs(centerR - 0.086));
        float innerBezel = 1.0 - smoothstep(0.0025, 0.0060, abs(centerR - 0.057));
        float core = 1.0 - smoothstep(0.038, 0.054, centerR);
        float star = pow(max(0.0, cos(7.0 * centerAngle)), 16.0) * exp(-centerR * 6.5);
        float pin = 1.0 - smoothstep(0.010, 0.018, centerR);
        enamel = mix(enamel, vec3(0.014, 0.052, 0.061), core * 0.74);
        enamel += antiqueGold * bezel * 0.62;
        enamel += champagne * innerBezel * 0.50;
        enamel += vec3(0.95, 0.56, 0.20) * star * 0.36;
        enamel += vec3(1.0, 0.83, 0.48) * pin * 0.42;

        bg = enamel;
    }

    // A precise double bezel separates the mosaic from the dark gallery field.
    float rimAA = max(fwidth(screenR), aa);
    float outerRim = 1.0 - smoothstep(rimAA * 0.75, rimAA * 2.0, abs(screenR - 0.985));
    float innerRim = 1.0 - smoothstep(rimAA * 0.85, rimAA * 2.4, abs(screenR - 0.963));
    float hairline = 1.0 - smoothstep(rimAA * 0.8, rimAA * 2.2, abs(screenR - 1.006));
    float rimGlow = exp(-abs(screenR - 0.995) * 82.0);
    bg += vec3(0.92, 0.59, 0.24) * outerRim * 0.72;
    bg += vec3(0.36, 0.205, 0.068) * innerRim * 0.46;
    bg += vec3(0.48, 0.29, 0.105) * hairline * 0.36;
    bg += vec3(0.19, 0.11, 0.040) * rimGlow * 0.18;

    // Fourteen fine graduations and seven longer index marks echo an astronomical instrument.
    float minorTicks = 1.0 - smoothstep(0.020, 0.066, abs(sin(screenAngle * 14.0)));
    float majorTicks = 1.0 - smoothstep(0.018, 0.060, abs(sin(screenAngle * 7.0)));
    float minorBand = smoothstep(1.008, 1.013, screenR) * (1.0 - smoothstep(1.030, 1.035, screenR));
    float majorBand = smoothstep(1.008, 1.013, screenR) * (1.0 - smoothstep(1.050, 1.056, screenR));
    bg += vec3(0.43, 0.255, 0.092) * minorTicks * minorBand * 0.40;
    bg += vec3(0.70, 0.43, 0.15) * majorTicks * majorBand * 0.38;

    float vignette = 1.0 - 0.19 * smoothstep(0.72, 2.1, screenR);
    color = vec4(bg * vignette, 1.0);
}
