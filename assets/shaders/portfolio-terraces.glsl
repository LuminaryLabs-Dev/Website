precision highp float;

// Luminary website host adapter. Original GLSL Shader Studio scene math is preserved.
#define u_resolution iResolution.xy
#define u_time iTime
#define u_mouse (iMouse.xy / max(iResolution.xy, vec2(1.0)))
#define u_intensity 1.0


// 2D rotation matrix helper
mat2 rot(float a) {
  float s = sin(a), c = cos(a);
  return mat2(c, -s, s, c);
}

// Vibrant synthwave cosine palette
vec3 neonPalette(float t) {
  vec3 a = vec3(0.5, 0.5, 0.5);
  vec3 b = vec3(0.5, 0.5, 0.5);
  vec3 c = vec3(1.0, 1.0, 1.0);
  vec3 d = vec3(0.263, 0.416, 0.557);
  return a + b * cos(6.28318 * (c * t + d));
}

// 3D box SDF
float sdBox(vec3 p, vec3 b) {
  vec3 q = abs(p) - b;
  return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0);
}

// 3D KIFS (Kaleidoscopic Iterated Function System) Neon Fractal
float map(vec3 p, out float orbitTrap) {
  // Repeat infinitely in 3D space
  vec3 q = p;
  q.z = mod(q.z + 2.2, 4.4) - 2.2;
  q.xy = mod(q.xy + 2.4, 4.8) - 2.4;

  float scale = 1.0;
  orbitTrap = 1e5;

  // 5-iteration 3D fractal folding
  for (int i = 0; i < 5; i++) {
    q = abs(q) - vec3(0.72, 0.72, 0.65);
    q.xy *= rot(0.45 + sin(u_time * 0.15) * 0.08);
    q.yz *= rot(0.32);

    float s = 1.68;
    q *= s;
    scale *= s;

    // Track minimum distance to origin for neon coloring
    orbitTrap = min(orbitTrap, length(q.xy));
  }

  // Hollow fractal beams
  float fractal = sdBox(q, vec3(0.65, 0.65, 1.45)) / scale;

  // Carve a clean central flight corridor along the camera path
  float corridor = 0.78 - length(p.xy);
  return max(fractal, corridor);
}

// Estimate surface normal via tetrahedron gradient
vec3 calcNormal(vec3 p) {
  vec2 e = vec2(0.002, -0.002);
  float trap;
  return normalize(
    e.xyy * map(p + e.xyy, trap) +
    e.yyx * map(p + e.yyx, trap) +
    e.yxy * map(p + e.yxy, trap) +
    e.xxx * map(p + e.xxx, trap)
  );
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
  vec2 uv = (fragCoord * 2.0 - u_resolution.xy) / u_resolution.y;
  vec2 mouse = (u_mouse - 0.5) * 1.1;

  // Camera flying continuously forward through the 3D fractal
  vec3 ro = vec3(sin(u_time * 0.45) * 0.22, cos(u_time * 0.35) * 0.22, u_time * 2.4);
  vec3 rd = normalize(vec3(uv, 1.35));

  // Gentle roll + interactive mouse look
  rd.xy *= rot(u_time * 0.12);
  rd.xz *= rot(mouse.x * 0.6);
  rd.yz *= rot(-mouse.y * 0.5);

  float t = 0.0;
  float trap = 0.0;
  bool hit = false;
  vec3 neonGlow = vec3(0.0);

  // Volumetric neon raymarching loop
  for (int i = 0; i < 84; i++) {
    vec3 p = ro + rd * t;
    float d = map(p, trap);

    // Accumulate glowing neon energy near fractal edges
    vec3 stepCol = neonPalette(trap * 0.35 + p.z * 0.08 + u_time * 0.25);
    neonGlow += stepCol * (0.0075 / (0.025 + abs(d))) * exp(-t * 0.09);

    if (d < 0.0018) {
      hit = true;
      break;
    }
    if (t > 28.0) break;
    t += d * 0.72;
  }

  vec3 col = neonGlow * 0.48 * u_intensity;

  // Crisp glowing surface highlights where the ray strikes the fractal
  if (hit) {
    vec3 p = ro + rd * t;
    vec3 n = calcNormal(p);
    float fresnel = pow(1.0 - max(dot(n, -rd), 0.0), 2.5);
    vec3 edgeCol = neonPalette(trap * 0.45 + p.z * 0.1 + u_time * 0.3);
    float fade = exp(-t * 0.085);

    col += edgeCol * (0.25 + 1.35 * fresnel) * fade * u_intensity;
  }

  // Tone mapping to prevent harsh clipping
  col = col / (1.0 + col * 0.45);
  col = pow(max(col, 0.0), vec3(0.4545));
  fragColor = vec4(col, 1.0);
}