// Nexus Arcade — infinite upright-cabinet corridor.
// WebGL 1 / GLSL ES 1.00. Host supplies iTime, iResolution, iMouse and uDetail.
// The 40.8-unit camera path contains exactly 12 cabinet pitches (12 * 3.4),
// so the complete camera + cabinet + light animation repeats every 30 seconds.
uniform float uDetail;

const float PI = 3.14159265359;
const float CABINET_PITCH = 3.4;
const float LOOP_LENGTH = 40.8;
const float LOOP_SECONDS = 30.0;

float box3(vec3 p, vec3 b) {
    vec3 q = abs(p) - b;
    return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0);
}

float sdTrapezoid(vec2 p, float bottomRadius, float topRadius, float halfHeight) {
    vec2 k1 = vec2(topRadius, halfHeight);
    vec2 k2 = vec2(topRadius - bottomRadius, 2.0 * halfHeight);
    p.x = abs(p.x);
    vec2 ca = vec2(p.x - min(p.x, (p.y < 0.0) ? bottomRadius : topRadius),
                   abs(p.y) - halfHeight);
    vec2 cb = p - k1 + k2 * clamp(dot(k1 - p, k2) / dot(k2, k2), 0.0, 1.0);
    float signValue = (cb.x < 0.0 && ca.y < 0.0) ? -1.0 : 1.0;
    return signValue * sqrt(min(dot(ca, ca), dot(cb, cb)));
}

float sdCylinderY(vec3 p, vec2 h) {
    vec2 d = abs(vec2(length(p.xz), p.y)) - h;
    return min(max(d.x, d.y), 0.0) + length(max(d, 0.0));
}

float sdSphere(vec3 p, float r) {
    return length(p) - r;
}

mat2 turn(float a) {
    float c = cos(a), s = sin(a);
    return mat2(c, -s, s, c);
}

vec2 route(float z) {
    float a = 2.0 * PI * z / LOOP_LENGTH;
    return vec2(0.55 * sin(a), 0.28 * sin(2.0 * a));
}

vec2 closer(vec2 a, vec2 b) {
    return a.x < b.x ? a : b;
}

float cabinetCell(float z) {
    return mod(floor((z + 1.7) / CABINET_PITCH), 12.0);
}

vec2 scene(vec3 p, float phase) {
    p.x -= route(p.z).x;

    // Room shell: floor, ceiling and side walls.
    vec2 hit = vec2(min(p.y, 5.4 - p.y), 1.0);
    hit = closer(hit, vec2(5.3 - abs(p.x), 2.0));

    // Both cabinet rows share one local model; the mirrored X coordinate
    // makes their fronts face the central aisle.
    vec3 q = vec3(abs(p.x) - 3.55, p.y, p.z);
    float cell = cabinetCell(p.z);
    float style = mod(cell, 4.0);
    q.z = mod(q.z + 1.7, CABINET_PITCH) - 1.7;

    // Subtle deterministic cabinet proportions, repeated exactly every loop.
    float bodyWidth = style < 0.5 ? 0.52 :
                      style < 1.5 ? 0.49 :
                      style < 2.5 ? 0.54 : 0.50;
    float hoodBottom = style < 0.5 ? 0.61 :
                       style < 1.5 ? 0.58 :
                       style < 2.5 ? 0.63 : 0.57;
    float hoodTop = style < 1.5 ? 0.49 : 0.52;
    float hoodHalfHeight = style < 2.5 ? 0.62 : 0.58;
    float hoodAngle = style < 0.5 ? -0.29 :
                      style < 1.5 ? -0.23 :
                      style < 2.5 ? -0.33 : -0.25;

    // Main lower cabinet: tapered upright carcass with a real control-deck
    // recess cut into its upper front instead of a solid kiosk-shaped block.
    vec2 bodyProfile = q.xy - vec2(0.0, 1.00);
    float lowerBody = max(sdTrapezoid(bodyProfile, 0.62, 0.53, 0.90),
                          abs(q.z) - bodyWidth) - 0.025;
    // The deck cavity reaches forward beyond the monitor face, exposing the
    // complete sloped control surface and the player's joystick/button row.
    float controlRecess = box3(q - vec3(-0.42, 1.75, 0.0),
                               vec3(0.53, 0.265, bodyWidth - 0.005));
    lowerBody = max(lowerBody, -controlRecess);
    hit = closer(hit, vec2(lowerBody, 3.0));

    // Angled upper monitor hood. Its wedge profile is separate from the
    // lower cabinet so the classic arcade silhouette reads clearly.
    vec3 hood = q - vec3(0.0, 2.42, 0.0);
    hood.xy = turn(hoodAngle) * hood.xy;
    float hoodBody = max(sdTrapezoid(hood.xy, hoodBottom, hoodTop, hoodHalfHeight),
                         abs(hood.z) - 0.485) - 0.035;
    hit = closer(hit, vec2(hoodBody, 3.0));

    // Deep bezel and inset CRT glass. The screen plane follows the hood angle.
    float bezelWidth = style < 1.5 ? 0.385 : 0.365;
    float bezelHeight = style < 2.5 ? 0.485 : 0.455;
    float bezel = box3(hood - vec3(-0.555, 0.0, 0.0),
                       vec3(0.060, bezelHeight + 0.055, bezelWidth + 0.055)) - 0.012;
    hit = closer(hit, vec2(bezel, 11.0));
    float glass = box3(hood - vec3(-0.615, 0.0, 0.0),
                       vec3(0.014, bezelHeight, bezelWidth));
    hit = closer(hit, vec2(glass, 12.0));

    // Integrated marquee housing and inset illuminated sign.
    float marqueeHousing = box3(q - vec3(-0.015, 3.015, 0.0),
                                vec3(0.535, 0.135, 0.505)) - 0.022;
    hit = closer(hit, vec2(marqueeHousing, 5.0));
    float marqueeFace = box3(q - vec3(-0.565, 3.015, 0.0),
                             vec3(0.012, 0.088, 0.385));
    hit = closer(hit, vec2(marqueeFace, 6.0));

    // Sloped control deck, now visible because the front of the carcass is
    // recessed beneath it. Its top faces the player rather than being flat.
    vec3 deck = q - vec3(-0.42, 1.755, 0.0);
    deck.xy = turn(-0.30) * deck.xy;
    float deckBody = box3(deck, vec3(0.555, 0.075, bodyWidth + 0.012)) - 0.022;
    hit = closer(hit, vec2(deckBody, 13.0));
    float deckFrontLip = box3(q - vec3(-0.955, 1.615, 0.0),
                              vec3(0.018, 0.050, bodyWidth - 0.025));
    hit = closer(hit, vec2(deckFrontLip, 13.0));

    // Ball-top joystick, shaft and collar. Controls are positioned on the
    // exposed forward portion of the deck and raised above its top surface.
    float joystickCollar = sdCylinderY(q - vec3(-0.805, 1.655, -0.235),
                                       vec2(0.068, 0.028));
    hit = closer(hit, vec2(joystickCollar, 14.0));
    float joystickShaft = sdCylinderY(q - vec3(-0.805, 1.715, -0.255),
                                      vec2(0.030, 0.065));
    hit = closer(hit, vec2(joystickShaft, 14.0));
    float joystickBall = sdSphere(q - vec3(-0.805, 1.805, -0.255), 0.078);
    hit = closer(hit, vec2(joystickBall, 15.0));

    // Four large, individually colored button caps on the same control plane.
    float buttonA = sdSphere(q - vec3(-0.655, 1.690, 0.015), 0.066);
    float buttonB = sdSphere(q - vec3(-0.655, 1.690, 0.155), 0.066);
    float buttonC = sdSphere(q - vec3(-0.655, 1.690,  0.295), 0.066);
    float buttonD = sdSphere(q - vec3(-0.655, 1.690,  0.435), 0.066);
    hit = closer(hit, vec2(buttonA, 16.0));
    hit = closer(hit, vec2(buttonB, 16.0));
    hit = closer(hit, vec2(buttonC, 16.0));
    hit = closer(hit, vec2(buttonD, 16.0));

    // Front coin door, coin slot, indicator and lower access panel.
    float coinDoor = box3(q - vec3(-0.665, 0.68, 0.0),
                          vec3(0.018, 0.245, 0.255)) - 0.008;
    hit = closer(hit, vec2(coinDoor, 17.0));
    float coinSlot = box3(q - vec3(-0.690, 0.825, 0.0),
                          vec3(0.008, 0.018, 0.092));
    hit = closer(hit, vec2(coinSlot, 18.0));
    float coinLamp = sdSphere(q - vec3(-0.690, 0.575, 0.155), 0.026);
    hit = closer(hit, vec2(coinLamp, 18.0));
    float lowerAccess = box3(q - vec3(-0.665, 0.245, 0.0),
                             vec3(0.012, 0.105, 0.34));
    hit = closer(hit, vec2(lowerAccess, 8.0));

    // Side service panels sit on the cabinet's actual +/-Z side faces.
    // The corridor camera sees these long side profiles as the machines recede.
    if (uDetail > 0.5) {
        float sidePanelA = box3(q - vec3(0.0, 1.08, bodyWidth + 0.008),
                                vec3(0.475, 0.455, 0.014));
        float sidePanelB = box3(q - vec3(0.0, 1.08, -bodyWidth - 0.008),
                                vec3(0.475, 0.455, 0.014));
        hit = closer(hit, vec2(min(sidePanelA, sidePanelB), 9.0));

        // Raised perimeter rails give the side panel a molded 3D border.
        float railTopA = box3(q - vec3(0.0, 1.545, bodyWidth + 0.027),
                              vec3(0.49, 0.018, 0.010));
        float railTopB = box3(q - vec3(0.0, 1.545, -bodyWidth - 0.027),
                              vec3(0.49, 0.018, 0.010));
        float railBottomA = box3(q - vec3(0.0, 0.615, bodyWidth + 0.027),
                                 vec3(0.49, 0.018, 0.010));
        float railBottomB = box3(q - vec3(0.0, 0.615, -bodyWidth - 0.027),
                                 vec3(0.49, 0.018, 0.010));
        hit = closer(hit, vec2(min(min(railTopA, railTopB),
                                   min(railBottomA, railBottomB)), 9.0));

        // Side-art stripe and three recessed ventilation slots.
        float sideStripeA = box3(q - vec3(-0.02, 1.39, bodyWidth + 0.030),
                                 vec3(0.39, 0.032, 0.008));
        float sideStripeB = box3(q - vec3(-0.02, 1.39, -bodyWidth - 0.030),
                                 vec3(0.39, 0.032, 0.008));
        hit = closer(hit, vec2(min(sideStripeA, sideStripeB), 9.0));
        float ventA = box3(q - vec3(0.25, 0.88, bodyWidth + 0.029),
                           vec3(0.13, 0.010, 0.007));
        float ventB = box3(q - vec3(0.25, 0.95, bodyWidth + 0.029),
                           vec3(0.13, 0.010, 0.007));
        float ventC = box3(q - vec3(0.25, 1.02, bodyWidth + 0.029),
                           vec3(0.13, 0.010, 0.007));
        float ventD = box3(q - vec3(0.25, 0.88, -bodyWidth - 0.029),
                           vec3(0.13, 0.010, 0.007));
        float ventE = box3(q - vec3(0.25, 0.95, -bodyWidth - 0.029),
                           vec3(0.13, 0.010, 0.007));
        float ventF = box3(q - vec3(0.25, 1.02, -bodyWidth - 0.029),
                           vec3(0.13, 0.010, 0.007));
        hit = closer(hit, vec2(min(min(ventA, ventB), min(ventC, min(ventD, min(ventE, ventF)))), 9.0));
    }

    // Lower base trim and four leveling feet.
    float baseTrim = box3(q - vec3(0.0, 0.115, 0.0),
                          vec3(0.675, 0.045, bodyWidth + 0.01)) - 0.008;
    hit = closer(hit, vec2(baseTrim, 10.0));
    float footA = sdCylinderY(q - vec3(-0.40, 0.035, -0.43), vec2(0.052, 0.075));
    float footB = sdCylinderY(q - vec3(-0.40, 0.035,  0.43), vec2(0.052, 0.075));
    float footC = sdCylinderY(q - vec3( 0.40, 0.035, -0.43), vec2(0.052, 0.075));
    float footD = sdCylinderY(q - vec3( 0.40, 0.035,  0.43), vec2(0.052, 0.075));
    hit = closer(hit, vec2(footA, 20.0));
    hit = closer(hit, vec2(footB, 20.0));
    hit = closer(hit, vec2(footC, 20.0));
    hit = closer(hit, vec2(footD, 20.0));

    // Repeating overhead light bars preserve the full continuous corridor.
    vec3 beam = vec3(p.x, p.y - 5.12, mod(p.z + 1.7, CABINET_PITCH) - 1.7);
    hit = closer(hit, vec2(box3(beam, vec3(4.5, 0.06, 0.10)), 7.0));

    return hit;
}

vec2 marchScene(vec3 p, float phase) {
    float x = p.x - route(p.z).x;
    vec2 room = vec2(min(p.y, 5.4 - p.y), 1.0);
    room = closer(room, vec2(5.3 - abs(x), 2.0));
    vec3 beam = vec3(x, p.y - 5.12, mod(p.z + 1.7, CABINET_PITCH) - 1.7);
    room = closer(room, vec2(box3(beam, vec3(4.5, 0.06, 0.10)), 7.0));
    if (2.35 - abs(x) > room.x) return room;
    return scene(p, phase);
}

vec3 cabinetAccent(float cell, float side) {
    float paletteIndex = mod(cell, 6.0);
    vec3 accent = vec3(0.05, 0.82, 0.92);
    if (paletteIndex < 1.0) accent = vec3(0.05, 0.82, 0.92);
    else if (paletteIndex < 2.0) accent = vec3(0.92, 0.12, 0.58);
    else if (paletteIndex < 3.0) accent = vec3(0.72, 0.88, 0.12);
    else if (paletteIndex < 4.0) accent = vec3(0.48, 0.24, 0.95);
    else if (paletteIndex < 5.0) accent = vec3(1.0, 0.54, 0.10);
    else accent = vec3(0.10, 0.42, 1.0);
    return accent * mix(1.0, 0.82, side);
}

vec3 palette(float id, vec3 p, vec3 n, vec3 rd, float aa, float travel, float phase) {
    float cell = cabinetCell(p.z);
    float style = mod(cell, 4.0);
    float side = step(0.0, p.x);
    vec3 accent = cabinetAccent(cell, side);
    vec3 base = vec3(0.10, 0.13, 0.17);
    float detail = step(0.5, uDetail);
    float detailFade = 1.0 - smoothstep(10.0, 30.0, travel);

    if (id < 1.5) {
        // Dark tiled floor with restrained, cabinet-colored reflections.
        vec2 tileUV = vec2(p.x * 0.42, p.z * (12.0 / LOOP_LENGTH));
        vec2 grid = abs(fract(tileUV) - 0.5);
        float seam = 1.0 - smoothstep(0.475 - aa, 0.495, max(grid.x, grid.y));
        base = vec3(0.075, 0.105, 0.145) * (0.78 + 0.22 * seam);
        float leftGlow = exp(-abs(abs(p.x - route(p.z).x) - 2.72) * 1.15);
        float rightGlow = exp(-abs(abs(p.x - route(p.z).x) - 3.65) * 1.0);
        float floorPulse = 0.55 + 0.45 * sin(2.0 * PI * phase + 2.0 * PI * p.z * (5.0 / LOOP_LENGTH));
        base += accent * (0.10 * leftGlow + 0.045 * rightGlow) * floorPulse;
        base += vec3(0.015, 0.035, 0.055) * seam;
        base = mix(base, vec3(0.82, 0.88, 0.96), seam * 0.46);
    } else if (id < 2.5) {
        float panel = 1.0 - smoothstep(0.008, 0.025, abs(fract(p.y * 0.34) - 0.5));
        base = vec3(0.045, 0.065, 0.09) + vec3(0.018) * panel;
        base = mix(base, vec3(0.76, 0.84, 0.94), panel * 0.24);
        base += vec3(0.018, 0.035, 0.055) * (0.5 + 0.5 * sin(2.0 * PI * p.z * (3.0 / LOOP_LENGTH)));
    } else if (id < 3.5) {
        // Graphite cabinet carcass with different side-art treatments.
        vec3 q = vec3(abs(p.x) - 3.55, p.y, mod(p.z + 1.7, CABINET_PITCH) - 1.7);
        float sideWidth = style < 0.5 ? 0.52 :
                          style < 1.5 ? 0.49 :
                          style < 2.5 ? 0.54 : 0.50;
        float sideFace = smoothstep(sideWidth - 0.10, sideWidth - 0.012, abs(q.z));
        float brushed = 0.5 + 0.5 * sin(q.x * 76.0 + sin(p.y * 19.0));
        base = mix(vec3(0.075, 0.09, 0.115), vec3(0.028, 0.040, 0.058), sideFace);
        base *= 0.93 + 0.07 * brushed;
        // Graphic stripes now run over the broad side panel, not through its depth.
        float stripe = 1.0 - smoothstep(0.012, 0.035,
                         abs(fract((p.y + q.x * 0.08) * (style < 1.5 ? 1.8 : 2.4)) - 0.5));
        float lightning = 1.0 - smoothstep(0.018, 0.055,
                            abs(q.x - 0.12 * sin(p.y * 4.0 + style)));
        float sideBadge = 1.0 - smoothstep(0.018, 0.055,
                           abs(length(vec2(q.x + 0.22, p.y - 1.30)) - 0.105));
        base += accent * detail * detailFade * sideFace *
                (0.13 * stripe + 0.14 * lightning + 0.18 * sideBadge);
        float metalRim = pow(max(dot(n, normalize(vec3(-0.35, 0.78, -0.42))), 0.0), 8.0);
        base += vec3(0.48, 0.57, 0.68) * metalRim * sideFace * 0.12;
        float edge = pow(1.0 - max(dot(n, -rd), 0.0), 3.0);
        base += accent * edge * 0.12;
    } else if (id < 5.5) {
        // Marquee housing: dark metal casing and visible top bevel.
        float metal = pow(max(dot(n, normalize(vec3(-0.35, 0.82, -0.40))), 0.0), 3.0);
        base = vec3(0.035, 0.045, 0.06) + vec3(0.16, 0.19, 0.23) * metal;
        base += accent * 0.12;
    } else if (id < 6.5) {
        // Illuminated marquee face with per-cabinet pixel motifs.
        vec3 q = vec3(abs(p.x) - 3.55, p.y, mod(p.z + 1.7, CABINET_PITCH) - 1.7);
        vec2 uv = vec2(q.z * 1.8, (q.y - 3.015) * 4.0);
        float checker = step(0.0, sin(uv.x * 9.0 + cell) * sin(uv.y * 8.0));
        float bars = 0.5 + 0.5 * sin(uv.x * (style < 1.5 ? 10.0 : 15.0) + cell);
        float pulse = 0.84 + 0.16 * sin(2.0 * PI * phase + cell * 0.7);
        float emblem = smoothstep(0.50, 0.82, checker * bars);
        return accent * (0.72 + 0.35 * emblem) * pulse + vec3(0.10, 0.12, 0.16);
    } else if (id < 7.5) {
        // Ceiling light strips alternate cyan and magenta in the loop.
        float barCell = mod(floor((p.z + 1.7) / CABINET_PITCH), 12.0);
        float tint = step(0.5, mod(barCell, 2.0));
        vec3 lightColor = mix(vec3(0.28, 0.92, 1.0), vec3(1.0, 0.30, 0.76), tint);
        float pulse = 0.94 + 0.06 * sin(2.0 * PI * phase + barCell);
        return lightColor * pulse * 1.25;
    } else if (id < 8.5) {
        base = vec3(0.045, 0.055, 0.07);
        base += accent * 0.08;
    } else if (id < 9.5) {
        vec3 q = vec3(abs(p.x) - 3.55, p.y, mod(p.z + 1.7, CABINET_PITCH) - 1.7);
        float sideWidth = style < 0.5 ? 0.52 :
                          style < 1.5 ? 0.49 :
                          style < 2.5 ? 0.54 : 0.50;
        float sideFace = smoothstep(sideWidth - 0.02, sideWidth + 0.025, abs(q.z));
        float vent = 1.0 - smoothstep(0.004, 0.012, abs(fract(q.y * 13.0) - 0.5));
        float rail = 1.0 - smoothstep(0.008, 0.025, abs(abs(q.x) - 0.475));
        base = vec3(0.025, 0.035, 0.05) + vec3(0.10, 0.13, 0.16) * vent;
        base = mix(base, vec3(0.10, 0.13, 0.17) + accent * 0.10, sideFace);
        base += accent * (0.12 * rail + 0.06 * vent);
    } else if (id < 10.5) {
        base = vec3(0.035, 0.045, 0.055) + accent * 0.18;
    } else if (id < 11.5) {
        // Deep black bezel, with a restrained metallic outer edge.
        float rim = pow(1.0 - max(dot(n, -rd), 0.0), 2.0);
        base = vec3(0.012, 0.018, 0.026) + vec3(0.15, 0.19, 0.23) * rim;
    } else if (id < 12.5) {
        // CRT artwork is authored in the monitor's local coordinates.
        vec3 q = vec3(abs(p.x) - 3.55, p.y, mod(p.z + 1.7, CABINET_PITCH) - 1.7);
        vec3 hood = q - vec3(0.0, 2.42, 0.0);
        float hoodAngle = style < 0.5 ? -0.19 :
                          style < 1.5 ? -0.14 :
                          style < 2.5 ? -0.22 : -0.16;
        hood.xy = turn(hoodAngle) * hood.xy;
        vec2 uv = hood.zy;
        float scan = 0.965 + 0.035 * sin(uv.y * 52.0 + 2.0 * PI * phase * 2.0);
        float gridX = 1.0 - smoothstep(0.012, 0.04, abs(fract(uv.x * 7.0) - 0.5));
        float gridY = 1.0 - smoothstep(0.012, 0.04, abs(fract(uv.y * 6.0) - 0.5));
        vec3 screenColor = vec3(0.008, 0.025, 0.065);
        if (style < 0.5) {
            // Pixel-invader cabinet.
            float pixels = step(0.48, sin(uv.x * 25.0 + cell) * sin(uv.y * 19.0 - cell));
            float body = pixels * step(abs(uv.x), 0.30) * step(abs(uv.y), 0.27);
            float eyes = step(0.25, sin(uv.x * 42.0 + cell)) *
                         (1.0 - smoothstep(0.025, 0.075, abs(uv.y - 0.10)));
            screenColor += accent * (0.18 + 0.75 * body) + vec3(0.12, 0.68, 0.92) * eyes * 0.45;
        } else if (style < 1.5) {
            // Side-scrolling landscape with a bright sun and layered hills.
            float sun = 1.0 - smoothstep(0.045, 0.12, length(uv - vec2(0.08, 0.16)));
            float farHill = step(uv.y, -0.06 + 0.09 * sin(uv.x * 10.0 + cell));
            float nearHill = step(uv.y, -0.20 + 0.08 * sin(uv.x * 17.0 - cell));
            screenColor = vec3(0.015, 0.055, 0.16) + vec3(0.05, 0.28, 0.46) * farHill;
            screenColor += vec3(0.04, 0.58, 0.35) * nearHill + vec3(1.0, 0.48, 0.12) * sun;
        } else if (style < 2.5) {
            // Vector racer: receding horizon and perspective road grid.
            float horizon = smoothstep(-0.12, 0.22, uv.y);
            float roadEdge = abs(uv.x) - (0.10 + 0.34 * max(uv.y + 0.35, 0.0));
            float road = 1.0 - smoothstep(0.0, 0.035, roadEdge);
            float grid = max(gridX, gridY) * horizon;
            screenColor = vec3(0.008, 0.025, 0.075) + accent * (0.22 * road + 0.42 * grid);
            screenColor += vec3(0.08, 0.45, 0.78) * grid * 0.55;
        } else {
            // Space-shooter cabinet with stars and a small player ship.
            float starSeed = fract(sin(dot(floor(uv * vec2(22.0, 16.0)) + cell,
                                           vec2(127.1, 311.7))) * 43758.5453);
            float stars = step(0.965, starSeed);
            float ship = step(abs(uv.x), 0.055 + max(uv.y, 0.0) * 0.12) *
                         step(uv.y, -0.12) * step(-0.40, uv.y);
            float bolt = step(0.0, sin(uv.x * 48.0 + cell)) * step(abs(uv.y + 0.25), 0.025);
            screenColor += vec3(0.12, 0.28, 0.65) * stars +
                           accent * ship + vec3(0.10, 0.82, 1.0) * bolt;
        }
        screenColor += vec3(0.018, 0.055, 0.095) * (gridX + gridY) *
                       detail * detailFade;
        float glassReflection = pow(max(dot(reflect(rd, n),
                                  normalize(vec3(0.28, 0.82, -0.45))), 0.0), 22.0);
        return screenColor * scan + vec3(0.38, 0.55, 0.68) * glassReflection * 0.24;
    } else if (id < 13.5) {
        float highlight = pow(max(dot(n, normalize(vec3(-0.55, 0.82, -0.2))), 0.0), 5.0);
        vec3 q = vec3(abs(p.x) - 3.55, p.y, mod(p.z + 1.7, CABINET_PITCH) - 1.7);
        float deckGrain = 0.5 + 0.5 * sin(q.z * 44.0 + p.x * 18.0);
        base = vec3(0.045, 0.065, 0.085) + vec3(0.20, 0.24, 0.29) * highlight;
        base += accent * (0.12 + 0.035 * deckGrain);
        base += vec3(0.025, 0.035, 0.05) * deckGrain;
    } else if (id < 14.5) {
        float metal = pow(max(dot(n, normalize(vec3(-0.4, 0.9, -0.3))), 0.0), 6.0);
        base = vec3(0.28, 0.32, 0.37) + vec3(0.45) * metal;
    } else if (id < 15.5) {
        return vec3(0.78, 0.06, 0.035) + vec3(0.18, 0.12, 0.08) *
               pow(max(dot(n, normalize(vec3(-0.4, 0.8, -0.3))), 0.0), 4.0);
    } else if (id < 16.5) {
        vec3 q = vec3(abs(p.x) - 3.55, p.y, mod(p.z + 1.7, CABINET_PITCH) - 1.7);
        float buttonIndex = mod(floor((q.z + 0.3) * 6.0), 4.0);
        vec3 buttonColor = buttonIndex < 1.0 ? vec3(0.95, 0.12, 0.16) :
                           buttonIndex < 2.0 ? vec3(0.10, 0.72, 0.96) :
                           buttonIndex < 3.0 ? vec3(0.98, 0.68, 0.10) :
                                               vec3(0.86, 0.90, 0.96);
        return buttonColor * 0.85 + vec3(0.08);
    } else if (id < 17.5) {
        float metal = pow(max(dot(n, normalize(vec3(-0.5, 0.8, -0.4))), 0.0), 4.0);
        base = vec3(0.055, 0.07, 0.09) + vec3(0.24, 0.29, 0.34) * metal;
    } else if (id < 18.5) {
        return vec3(1.0, 0.22, 0.055) * (0.85 + 0.15 * sin(2.0 * PI * phase + cell));
    } else if (id < 19.5) {
        return vec3(0.10, 0.15, 0.20);
    } else {
        float metal = pow(max(dot(n, normalize(vec3(-0.35, 0.9, -0.25))), 0.0), 5.0);
        base = vec3(0.16, 0.19, 0.23) + vec3(0.38) * metal;
    }

    float diff = max(dot(n, normalize(vec3(-0.48, 0.86, -0.32))), 0.0);
    float rimLight = pow(1.0 - max(dot(n, -rd), 0.0), 3.0);
    float spill = exp(-abs(p.y - 2.8) * 1.5) *
                  exp(-abs(abs(p.x - route(p.z).x) - 2.86) * 1.8);
    base += accent * 0.055 * spill;
    return base * (0.52 + 0.88 * diff) + accent * rimLight * 0.14;
}

// Four-band technical toon response. Emissive screens and marquees retain
// their color, while diffuse form and specular accents become graphic cel bands.
vec3 technicalToon(vec3 color, vec3 n, vec3 rd) {
    vec3 lightDir = normalize(vec3(-0.48, 0.86, -0.32));
    vec3 viewDir = normalize(-rd);
    float diffuse = max(dot(n, lightDir), 0.0);
    float band = diffuse < 0.20 ? 0.30 :
                 diffuse < 0.44 ? 0.52 :
                 diffuse < 0.72 ? 0.79 : 1.0;
    float specular = pow(max(dot(reflect(-lightDir, n), viewDir), 0.0), 28.0);
    float specularBand = step(0.72, specular);
    float rim = pow(1.0 - max(dot(n, viewDir), 0.0), 2.8);
    float rimBand = step(0.82, rim);
    color *= 0.58 + 0.52 * band;
    color += vec3(0.88, 0.93, 1.0) * specularBand * 0.13;
    color += vec3(0.08, 0.10, 0.13) * rimBand * 0.08;
    return color;
}

vec3 normalAt(vec3 p, float phase) {
    vec2 e = vec2(0.001732, -0.001732);
    return normalize(
        e.xyy * scene(p + e.xyy, phase).x +
        e.yyx * scene(p + e.yyx, phase).x +
        e.yxy * scene(p + e.yxy, phase).x +
        e.xxx * scene(p + e.xxx, phase).x
    );
}

void mainImage(out vec4 O, in vec2 f) {
    // Exact 30-second loop: camera position, route, cabinet variants,
    // screen animation, marquee pulses and ceiling lights all share phase.
    float phase = fract(iTime / LOOP_SECONDS);
    float cycle = 2.0 * PI * phase;
    float z = phase * LOOP_LENGTH;

    vec2 uv = (2.0 * f - iResolution.xy) / iResolution.y;
    vec3 ro = vec3(route(z) + vec2(0.0, 1.95), z);
    vec3 target = vec3(route(z + 5.0) + vec2(0.0, 0.95), z + 5.0);
    vec3 forward = normalize(target - ro);
    vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), forward));
    vec3 up = cross(forward, right);
    vec3 rd = normalize(right * uv.x + up * (uv.y + 0.035) + forward * 1.62);

    float travel = 0.0;
    vec2 hit = vec2(1.0, 0.0);
    vec3 p = ro;
    for (int i = 0; i < 88; i++) {
        p = ro + rd * travel;
        hit = marchScene(p, phase);
        if (hit.x < 0.0025 || travel > 48.0) break;
        travel += max(hit.x * 0.68, 0.001);
    }

    vec3 col = vec3(0.065, 0.095, 0.14);
    if (hit.x < 0.012 && travel < 48.0) {
        vec3 n = normalAt(p, phase);
        float aa = clamp(travel / iResolution.y, 0.001, 0.08);
        col = palette(hit.y, p, n, rd, aa, travel, phase);
        col = technicalToon(col, n, rd);
        float ao = clamp(scene(p + n * 0.16, phase).x / 0.16, 0.35, 1.0);
        col *= 0.80 + 0.20 * ao;

        // Screen-space tangent probes find the seams between cabinet parts,
        // side-panel rails, monitor bezel, controls, coin door and room surfaces.
        // Probe only the readable near/mid field; distance haze handles the rest.
        float pixelWorld = max(travel / max(iResolution.y, 1.0), 0.001);
        float silhouette = 1.0 - smoothstep(0.10, 0.29, abs(dot(n, rd)));
        float outline = silhouette;
        if (travel < 25.0) {
            vec3 tangentX = right - n * dot(right, n);
            vec3 tangentY = up - n * dot(up, n);
            float tangentXLength = length(tangentX);
            float tangentYLength = length(tangentY);
            vec2 sampleX = scene(p + tangentX / max(tangentXLength, 0.001) *
                                 (pixelWorld * 1.35), phase);
            vec2 sampleY = scene(p + tangentY / max(tangentYLength, 0.001) *
                                 (pixelWorld * 1.35), phase);
            float distanceEdge = max(abs(sampleX.x), abs(sampleY.x));
            float geometryEdge = smoothstep(pixelWorld * 0.38,
                                             pixelWorld * 1.18, distanceEdge);
            float materialEdge = max(step(0.5, abs(sampleX.y - hit.y)),
                                     step(0.5, abs(sampleY.y - hit.y)));
            outline = max(outline, max(geometryEdge * 0.88, materialEdge * 0.96));
        }
        col = mix(col, vec3(0.97, 0.985, 1.0), clamp(outline, 0.0, 1.0));
    }

    // Strong atmospheric perspective: close machines remain crisp while
    // distant rows dissolve into a cool haze at the corridor vanishing point.
    float fog = 1.0 - exp(-travel * travel * 0.0018);
    float horizonFade = smoothstep(18.0, 46.0, travel) * 0.94;
    fog = max(fog, horizonFade);
    vec3 haze = mix(vec3(0.105, 0.15, 0.22),
                    vec3(0.17, 0.205, 0.285),
                    smoothstep(-0.18, 0.48, uv.y));
    col = mix(col, haze, clamp(fog, 0.0, 0.985));

    // Gentle distance bloom without washing out the near-field cabinet detail.
    float glow = max(max(col.r, col.g), col.b);
    col += vec3(0.018, 0.025, 0.04) * smoothstep(0.42, 0.95, glow) *
           (0.35 + 0.15 * sin(cycle));
    col = col / (1.0 + col);
    O = vec4(pow(max(col, 0.0), vec3(0.78)), 1.0);
}
