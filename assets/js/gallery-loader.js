// Gallery SDK from LuminaryLabs-Dev/Shaders@6aef1edbc43e4a4c5d22e72fda459d59af696de6. Rebuild: esbuild@0.25.6 Shaders/loader/index.js --bundle --format=esm --target=es2022 --outfile=Website/assets/js/gallery-loader.js

// Shaders/runtime/variants.js
var meshUV = `
void mainImage(out vec4 color, in vec2 unused) {
 vec2 st = vMaterialUV;
 vec4 paint;
 llArtwork(paint,fract(st)*uResolution);
 vec3 n=normalize(vNormal), v=normalize(vec3(0,0,3.5)-vPosition);
 vec3 light=normalize(vec3(-.48,.76,.65));
 float h=dot(paint.rgb,vec3(.2126,.7152,.0722));
 vec3 dx=dFdx(vPosition),dy=dFdy(vPosition);
 vec3 r1=cross(dy,n),r2=cross(n,dx);
 float det=dot(dx,r1);
 vec3 slope=sign(det)*(dFdx(h)*r1+dFdy(h)*r2)/max(abs(det),1e-7);
 n=normalize(n-slope*.009);
 float fres=pow(1.-clamp(dot(n,v),0.,1.),4.);
 float spec=pow(max(dot(n,normalize(light+v)),0.),mix(22.,85.,clamp(h,0.,1.)));
 vec3 finish=paint.rgb*(.55+.6*max(dot(n,light),0.))+vec3(.85,.94,1.)*(.095*spec+.085*fres);
 color=vec4(uLight==0.?paint.rgb:finish,1.);
}`;
var flat = `
void mainImage(out vec4 color,in vec2 px){
 vec2 p=(2.*px-uResolution)/min(uResolution.x,uResolution.y);
 vObject=vec3(p*.8,.75);
 vPosition=vec3(p,0.);
 vNormal=normalize(vec3(.15*sin(p.x+uTime*.3),.16*cos(p.y),1.));
 llMaterial(color,px);
}`;
function variantFor(item, source, variant) {
  if (!item.variants && !variant) return { item, source };
  const key = variant ?? (item.renderMode === "mesh" ? "mesh" : "screen");
  const adapter = item.variants?.[key];
  if (!["screen", "mesh"].includes(key) || !adapter) throw Error("Missing " + key + " variant for " + item.id);
  const simulation = item.renderMode === "multipass";
  const mode = key === "mesh" ? "mesh" : simulation ? "multipass" : "single-pass";
  const next = { ...item, variant: key, renderMode: mode, profile: mode, simulation };
  switch (adapter) {
    case "native":
      if (mode !== item.renderMode) throw Error("Wrong native mode");
      break;
    case "material-plane":
      if (key !== "screen" || item.renderMode !== "mesh") throw Error("Invalid planar input");
      source = "vec3 vObject,vPosition,vNormal;\n" + source.replace(/void\s+mainImage\s*\(/, "void llMaterial(") + flat;
      break;
    case "uv-relief":
      if (key !== "mesh" || item.renderMode === "mesh") throw Error("Invalid relief input");
      const material = item.meshMaterial ?? { 8: "opaline", 9: "bronze", 10: "porcelain" }[item.id];
      let entry;
      if (material) {
        const code = source.replace(/\/\*[\s\S]*?\*\/|\/\/[^\n]*/g, (comment) => " ".repeat(comment.length));
        entry = code.search(/\bvoid\s+mainImage\s*\(/);
        const valid = material === "bronze" ? /\bvec3\s+bronzeMaterial\s*\(/.test(code) : ["opaline", "porcelain"].includes(material) && /\bvec3\s+material\s*\(/.test(code);
        if (!valid || entry < 0) throw Error("Missing mesh material entry for " + item.id);
      }
      if (material === "opaline") {
        source = source.replace(/void\s+mainImage\s*\(/, "void llArtwork(") + "\nvoid mainImage(out vec4 color,in vec2 px){vec3 p=vObject;p.xz=rot(uTime*.12)*p.xz;p.yz=rot(uTime*.038)*p.yz;color=vec4(tone(material(p,normalize(vNormal),normalize(vec3(0,0,3.5)-vPosition))),1.);}";
        break;
      }
      if (material === "porcelain") {
        source = "#define PB_MESH 1\n" + source.slice(0, entry) + `
void mainImage(out vec4 color,in vec2 px){
 vec2 uv=vMaterialUV;
 float lon=2.*PI*(uv.x-.5)+uTime*.137;
 float lat=PI*(uv.y-.5);
 vec3 p=vec3(cos(lon)*cos(lat),sin(lat),sin(lon)*cos(lat));
 color=vec4(tone(material(p,normalize(vNormal),normalize(vec3(0,0,3.5)-vPosition))),1.);
}`;
        break;
      }
      if (material === "bronze") {
        source = source.replace(/void\s+mainImage\s*\(/, "void llArtwork(") + "\nvoid mainImage(out vec4 color,in vec2 px){vec3 p=vObject;float a=mod(uTime*.22,2.*PI);p.xz=rot(a)*p.xz;color=vec4(tone(bronzeMaterial(p,normalize(vNormal),normalize(vec3(0,0,3.5)-vPosition),a)),1.);}";
        break;
      }
      const mapping = [11, 22, 32, 51, 60].includes(item.id) ? "vec2 llAngle=(vMaterialUV-.5)*vec2(6.283185307,3.141592654);vec2 st=.5+.485*vec2(sin(llAngle.x)*cos(llAngle.y),sin(llAngle.y))*min(uResolution.x,uResolution.y)/uResolution;" : item.id === 21 ? "vec2 st=vec2(.5+.32*sin(12.5663706*vMaterialUV.x),.5+.68*(vMaterialUV.y-.5));" : [55, 58, 63, 66, 67, 68, 69, 70, 75, 76, 85, 88, 96].includes(item.id) ? "vec2 st=.5+vec2(.335*sin(6.2831853*vMaterialUV.x),.605*(vMaterialUV.y-.5))*min(uResolution.x,uResolution.y)/uResolution;" : [4, 34, 49, 52, 53].includes(item.id) ? "vec2 st=vec2(.5-.499*cos(6.2831853*vMaterialUV.x),vMaterialUV.y);" : item.id === 5 ? "vec2 st=vec2(.5+.45*sin(6.2831853*vMaterialUV.x),vMaterialUV.y);" : item.id === 28 ? "vec2 st=vec2(.5+.30*cos(12.5663706*vMaterialUV.x),.5+.72*(vMaterialUV.y-.5));" : item.id === 24 ? "vec2 st=vec2(3.*vMaterialUV.x,vMaterialUV.y);" : item.id === 47 ? "vec2 st=vec2(3.*vMaterialUV.x+.75,2.*vMaterialUV.y+.12);" : "vec2 st = vMaterialUV;";
      source = source.replace(/void\s+mainImage\s*\(/, "void llArtwork(") + "\n// LL_DISPLAY_ONLY\n" + meshUV.replace("vec2 st = vMaterialUV;", mapping);
      break;
    case "paired":
      if (!source.includes("LL_MESH")) throw Error("Missing branch");
      source = "#define LL_MESH " + (key === "mesh" ? 1 : 0) + "\n" + source;
      break;
    default:
      throw Error("Unknown variant adapter");
  }
  return { item: next, source };
}

// Shaders/catalog/catalog.js
var categories = { procedural: "Procedural", materials: "Materials & PBR", geometry: "Geometry", environments: "Environments", volumetric: "Volumetric", fractals: "Fractals", optics: "Optics", rhythmic: "Rhythmic", storytelling: "Storytelling", simulations: "Simulations" };
function validatePair(r) {
  if (r.updateHz !== void 0 && (r.renderMode !== "multipass" || !Number.isInteger(r.updateHz) || r.updateHz < 1 || r.updateHz > 30))
    throw Error("Invalid simulation update rate " + r.id);
  const { screen, mesh } = r.variants ?? {};
  const ok = screen === "paired" && mesh === "paired" && r.renderMode === "single-pass" || screen === "native" && mesh === "uv-relief" && r.renderMode !== "mesh" || screen === "material-plane" && mesh === "native" && r.renderMode === "mesh";
  if (!ok) throw Error("Invalid shader pair " + r.id);
  return r;
}
function validateCatalog(rows) {
  if (!Array.isArray(rows) || !rows.length) throw Error("Empty catalog");
  const ids = /* @__PURE__ */ new Set();
  for (const r of rows) {
    if (!Number.isSafeInteger(r.id) || r.id < 1 || ids.has(r.id) || typeof r.name !== "string" || !r.name || !/^library\/[0-9]+\.glsl$/.test(r.source) || !Object.hasOwn(categories, r.category) || !Array.isArray(r.tags) || !r.tags.every((t) => typeof t === "string" && /^[a-z0-9-]+$/.test(t)) || !["single-pass", "multipass", "mesh"].includes(r.renderMode) || !Array.isArray(r.requires) || !r.requires.every((x) => ["ray", "volume"].includes(x)) || !["basic", "intermediate", "advanced"].includes(r.complexity)) throw Error("Invalid catalog entry " + r.id);
    if (r.variants) validatePair(r);
    ids.add(r.id);
  }
  return rows;
}

// Shaders/runtime/geometry.js
var meshVertex = `#version 300 es
layout(location=0) in vec3 aPosition;
layout(location=1) in vec3 aNormal;
layout(location=2) in vec2 aUV;
uniform vec2 uResolution,uAngles,uOffset;
uniform float uZoom,uTiling,uTurn;
out vec3 vObject,vPosition,vNormal;
out vec2 vMaterialUV;
mat2 rot(float a){return mat2(cos(a),sin(a),-sin(a),cos(a));}
vec3 orbit(vec3 p){p.xz=rot(-uAngles.x)*p.xz;p.yz=rot(uAngles.y)*p.yz;return p;}
void main(){
 vec3 p=orbit(aPosition);
 vPosition=p;vNormal=orbit(aNormal);
 vObject=aPosition*uTiling;
 vObject.xy=rot(uTurn)*vObject.xy+uOffset;
 vMaterialUV=rot(uTurn)*(aUV-.5)*uTiling+.5+uOffset;
 float z=3.5-p.z,aspect=uResolution.x/uResolution.y;
 gl_Position=vec4(p.xy*vec2(2.6/max(1.,aspect),2.6*min(1.,aspect))*uZoom,z*.8-1.,z);
}`;
var cache = /* @__PURE__ */ new Map();
function geometry(shape) {
  if (cache.has(shape)) return cache.get(shape);
  const out = [];
  function grid(n, m, fn) {
    for (let j = 0; j < m; j++) for (let i = 0; i < n; i++) {
      const at = (x, y) => [...fn(x / n, y / m), x / n, y / m];
      const a = at(i, j), b = at(i + 1, j), c = at(i + 1, j + 1), d = at(i, j + 1);
      out.push(...a, ...b, ...c, ...a, ...c, ...d);
    }
  }
  if (shape === "sphere") grid(64, 40, (u, v) => {
    const lat = Math.PI * (v - 0.5), lon = 2 * Math.PI * (u - 0.5);
    const p = [Math.sin(lon) * Math.cos(lat), Math.sin(lat), Math.cos(lon) * Math.cos(lat)];
    return [...p, ...p];
  });
  else if (shape === "plane") grid(1, 1, (u, v) => [(u - 0.5) * 2.6, (v - 0.5) * 1.8, 0, 0, 0, 1]);
  else if (shape === "cube") {
    for (let i = 0; i < 3; i++) for (const s of [-1, 1]) grid(1, 1, (u, v) => {
      const p = [0, 0, 0], n = [0, 0, 0];
      n[i] = s;
      p[i] = 0.76 * s;
      p[(i + 1) % 3] = 1.52 * s * (u - 0.5);
      p[(i + 2) % 3] = 1.52 * (v - 0.5);
      return [...p, ...n];
    });
  } else throw Error("Invalid geometry");
  const data = new Float32Array(out);
  cache.set(shape, data);
  return data;
}

// Shaders/runtime/render-core.js
var vertexSource = "#version 300 es\nvoid main(){gl_Position=vec4(float((gl_VertexID<<1)&2)*2.0-1.0,float(gl_VertexID&2)*2.0-1.0,0,1);}";
function fragmentSource(source, mode = "single-pass", update = false) {
  return `#version 300 es
precision highp float;precision highp int;
uniform vec2 uResolution,uStateResolution;
uniform float uTime,uQuality,uBpm,uDuration;
uniform int uStep;
uniform sampler2D uState;
${mode === "mesh" ? "in vec3 vObject;in vec3 vPosition;in vec3 vNormal;in vec2 vMaterialUV;uniform float uLight;" : ""}
out vec4 fragColor;
${source}
${update ? "void main(){fragColor=stepState(gl_FragCoord.xy/uStateResolution);}" : "void main(){mainImage(fragColor,gl_FragCoord.xy);}"}
`;
}
function compile(gl, type, source) {
  const s = gl.createShader(type);
  gl.shaderSource(s, source);
  gl.compileShader(s);
  if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) {
    const e = gl.getShaderInfoLog(s);
    gl.deleteShader(s);
    throw Error(e);
  }
  return s;
}
function link(gl, vertex, fragment) {
  let v, f, p;
  try {
    v = compile(gl, gl.VERTEX_SHADER, vertex);
    f = compile(gl, gl.FRAGMENT_SHADER, fragment);
    p = gl.createProgram();
    gl.attachShader(p, v);
    gl.attachShader(p, f);
    gl.linkProgram(p);
    if (!gl.getProgramParameter(p, gl.LINK_STATUS)) throw Error(gl.getProgramInfoLog(p));
    return { p, uniforms: Object.fromEntries(["uResolution", "uStateResolution", "uTime", "uQuality", "uBpm", "uDuration", "uStep", "uState", "uAngles", "uOffset", "uZoom", "uTiling", "uTurn", "uLight"].map((n) => [n, gl.getUniformLocation(p, n)])) };
  } catch (e) {
    if (p) gl.deleteProgram(p);
    throw e;
  } finally {
    if (v) gl.deleteShader(v);
    if (f) gl.deleteShader(f);
  }
}
function buildExperience(gl, item, source, program, updateProgram = null) {
  const mode = item.renderMode || "single-pass", resource = { item, source, mode, step: 0, lastTime: null, accumulator: 0, resources: [] };
  const track = (kind, obj) => {
    resource.resources.push([kind, obj]);
    return obj;
  };
  function dispose() {
    for (const [kind, obj] of resource.resources.reverse()) gl["delete" + kind](obj);
    resource.resources = [];
  }
  track("Program", program.p);
  resource.program = program;
  if (updateProgram) {
    track("Program", updateProgram.p);
    resource.update = updateProgram;
  }
  try {
    if (mode === "mesh") {
      resource.vao = track("VertexArray", gl.createVertexArray());
      const buffer = track("Buffer", gl.createBuffer());
      gl.bindVertexArray(resource.vao);
      gl.bindBuffer(gl.ARRAY_BUFFER, buffer);
      for (let i = 0; i < 3; i++) {
        gl.enableVertexAttribArray(i);
        gl.vertexAttribPointer(i, i === 2 ? 2 : 3, gl.FLOAT, false, 32, i * 12);
      }
      resource.shape = (shape) => {
        if (resource.geometry === shape) return;
        const vertices = geometry(shape);
        gl.bindBuffer(gl.ARRAY_BUFFER, buffer);
        gl.bufferData(gl.ARRAY_BUFFER, vertices, gl.STATIC_DRAW);
        gl.bindBuffer(gl.ARRAY_BUFFER, null);
        resource.count = vertices.length / 8;
        resource.geometry = shape;
      };
      gl.bindVertexArray(null);
      gl.bindBuffer(gl.ARRAY_BUFFER, null);
    }
    if (mode === "multipass" || item.simulation) {
      if (!resource.update) throw Error("Multipass update program unavailable");
      resource.size = 256;
      resource.read = 0;
      resource.targets = [];
      const floating = gl.getExtension("EXT_color_buffer_float");
      if (!floating) throw Error("Floating-point simulation buffers are unavailable");
      for (let i = 0; i < 2; i++) {
        const texture = track("Texture", gl.createTexture());
        gl.bindTexture(gl.TEXTURE_2D, texture);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.REPEAT);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.REPEAT);
        gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA16F, resource.size, resource.size, 0, gl.RGBA, gl.HALF_FLOAT, null);
        const fbo = track("Framebuffer", gl.createFramebuffer());
        gl.bindFramebuffer(gl.FRAMEBUFFER, fbo);
        gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, texture, 0);
        if (gl.checkFramebufferStatus(gl.FRAMEBUFFER) !== gl.FRAMEBUFFER_COMPLETE) throw Error("Simulation buffer incomplete");
        gl.clearColor(0, 0, 0, 1);
        gl.clear(gl.COLOR_BUFFER_BIT);
        resource.targets.push({ texture, fbo });
      }
      gl.bindFramebuffer(gl.FRAMEBUFFER, null);
      gl.bindTexture(gl.TEXTURE_2D, null);
    }
  } catch (e) {
    gl.bindFramebuffer(gl.FRAMEBUFFER, null);
    gl.bindVertexArray(null);
    dispose();
    throw e;
  }
  function uniforms(p, w, h, time, quality) {
    gl.useProgram(p.p);
    const u = p.uniforms;
    gl.uniform2f(u.uResolution, w, h);
    gl.uniform2f(u.uStateResolution, resource.size || 1, resource.size || 1);
    gl.uniform1f(u.uTime, time);
    gl.uniform1f(u.uQuality, quality);
    gl.uniform1f(u.uBpm, item.bpm || 120);
    gl.uniform1f(u.uDuration, item.duration || 32);
    gl.uniform1i(u.uStep, resource.step);
    gl.uniform1i(u.uState, 0);
  }
  function advance(time, quality) {
    const a = resource.targets[resource.read], b = resource.targets[1 - resource.read];
    gl.bindFramebuffer(gl.FRAMEBUFFER, b.fbo);
    gl.viewport(0, 0, resource.size, resource.size);
    gl.activeTexture(gl.TEXTURE0);
    gl.bindTexture(gl.TEXTURE_2D, a.texture);
    uniforms(resource.update, resource.size, resource.size, time, quality);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
    resource.read = 1 - resource.read;
    resource.step++;
  }
  const stepSeconds = 1 / (item.updateHz ?? 30);
  resource.draw = (w, h, time, quality, freeze = false, settings = {}) => {
    gl.disable(gl.BLEND);
    gl.disable(gl.DEPTH_TEST);
    gl.bindVertexArray(null);
    if (mode === "multipass" || item.simulation) {
      const delta = resource.lastTime === null ? 0 : Math.max(0, Math.min(0.15, time - resource.lastTime));
      resource.lastTime = time;
      if (resource.step === 0) {
        advance(0, quality);
        if (freeze) for (let i = 1; i <= 24; i++) advance(i * stepSeconds, quality);
      }
      if (!freeze) {
        resource.accumulator = Math.min(0.18, resource.accumulator + delta);
        for (let k = 0; k < 5 && resource.accumulator >= stepSeconds; k++) {
          resource.accumulator -= stepSeconds;
          advance(time - resource.accumulator, quality);
        }
      }
      gl.activeTexture(gl.TEXTURE0);
      gl.bindTexture(gl.TEXTURE_2D, resource.targets[resource.read].texture);
    }
    gl.bindFramebuffer(gl.FRAMEBUFFER, null);
    gl.viewport(0, 0, w, h);
    uniforms(resource.program, w, h, time, quality);
    if (mode === "mesh") {
      const { surface = "sphere", yaw = time * 0.25, pitch = 0, zoom = 1, tiling = 1, turn = 0, lighting = 1, x = 0, y = 0 } = settings;
      resource.shape(surface);
      const u = resource.program.uniforms;
      gl.uniform2f(u.uAngles, yaw, pitch);
      gl.uniform2f(u.uOffset, x, y);
      gl.uniform1f(u.uZoom, zoom);
      gl.uniform1f(u.uTiling, tiling);
      gl.uniform1f(u.uTurn, turn);
      gl.uniform1f(u.uLight, lighting);
      gl.enable(gl.DEPTH_TEST);
      gl.clearColor(0.012, 0.018, 0.028, 1);
      gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
      gl.bindVertexArray(resource.vao);
      gl.enable(gl.CULL_FACE);
      gl.cullFace(gl.BACK);
      gl.drawArrays(gl.TRIANGLES, 0, resource.count);
      gl.disable(gl.CULL_FACE);
      gl.bindVertexArray(null);
      gl.disable(gl.DEPTH_TEST);
    } else gl.drawArrays(gl.TRIANGLES, 0, 3);
    if (mode === "multipass" || item.simulation) gl.bindTexture(gl.TEXTURE_2D, null);
  };
  resource.dispose = dispose;
  return resource;
}
function createExperience(gl, item, source) {
  const mode = item.renderMode || "single-pass", program = link(gl, mode === "mesh" ? meshVertex : vertexSource, fragmentSource(source, mode));
  let updateProgram = null;
  if (mode === "multipass" || item.simulation) {
    try {
      updateProgram = link(gl, vertexSource, fragmentSource(source.split("// LL_DISPLAY_ONLY")[0], "multipass", true));
    } catch (e) {
      gl.deleteProgram(program.p);
      throw e;
    }
  }
  return buildExperience(gl, item, source, program, updateProgram);
}

// Shaders/loader/index.js
var root = new URL("../", import.meta.url);
async function sha256(buffer) {
  const bytes = new Uint8Array(await crypto.subtle.digest("SHA-256", buffer));
  return Array.from(bytes, (b) => b.toString(16).padStart(2, "0")).join("");
}
async function createLibrary({ base = root, fallback = [], limit = 48, timeout = 1e4, indexHash, signal } = {}) {
  const cache2 = /* @__PURE__ */ new Map();
  async function read(path, hash, abort, priority = "auto") {
    if (!/^(catalog\/(index|\d+)\.json|library\/[a-z0-9-]+\.glsl)$/.test(path)) throw Error("Unsafe asset path");
    abort?.throwIfAborted();
    const key = path + "@" + hash;
    if (cache2.has(key)) return cache2.get(key);
    let failure;
    for (const from of [base, ...fallback]) {
      try {
        const timer = AbortSignal.timeout(timeout);
        const r = await fetch(new URL(path, from), { signal: abort ? AbortSignal.any([timer, abort]) : timer, priority });
        if (!r.ok) throw Error(path + " HTTP " + r.status);
        const bytes = await r.arrayBuffer();
        if (hash && await sha256(bytes) !== hash) throw Error("Integrity mismatch " + path);
        const value = new TextDecoder().decode(bytes);
        if (limit > 0) {
          cache2.set(key, value);
          if (cache2.size > limit) cache2.delete(cache2.keys().next().value);
        }
        return value;
      } catch (e) {
        abort?.throwIfAborted();
        failure = e;
      }
    }
    throw failure;
  }
  const index = JSON.parse(await read("catalog/index.json", indexHash, signal));
  if (index.schema !== 1 || !index.pages.length) throw Error("Invalid library version");
  const ids = /* @__PURE__ */ new Map();
  for (const page2 of index.pages) {
    if (!/^[a-f0-9]{64}$/.test(page2.hash)) throw Error("Invalid catalog digest");
    for (const id of page2.ids) {
      if (ids.has(id)) throw Error("Duplicate ID");
      ids.set(id, page2);
    }
  }
  async function page(p, abort) {
    const rows = validateCatalog(JSON.parse(await read(p.path, p.hash, abort)));
    if (rows.length !== p.ids.length || rows.some((x, i) => x.id !== p.ids[i] || x.hash !== index.files[x.source])) throw Error("Invalid page");
    if (index.pairVersion === 1) rows.forEach(validatePair);
    return rows;
  }
  async function catalog(abort) {
    return (await Promise.all(index.pages.map((p) => page(p, abort)))).flat();
  }
  async function text(path, abort, low) {
    const hash = index.files[path];
    if (!/^[a-f0-9]{64}$/.test(hash)) throw Error("Undeclared dependency " + path);
    return read(path, hash, abort, low ? "low" : "auto");
  }
  async function load(id, { signal: signal2, variant } = {}) {
    const p = ids.get(Number(id));
    if (!p) throw Error("Unknown shader " + id);
    const item = (await page(p, signal2)).find((x) => x.id === Number(id));
    const source = (await Promise.all([...item.dependencies, item.source].map((x) => text(x, signal2)))).join("\n");
    const selected = variantFor(item, source, variant);
    return { ...selected, profile: index.profiles[selected.item.profile], create: (gl) => createExperience(gl, selected.item, selected.source) };
  }
  return { catalog, text, load, size: ids.size, clear: () => cache2.clear() };
}
export {
  createLibrary,
  sha256
};
