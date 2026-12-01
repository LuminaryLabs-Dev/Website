import fs from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { REGISTRY_PIN, publicGameUrl } from "../nexus-arcade/config.mjs";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const arcade = path.join(root, "arcade");
const canonical = "/nexus-arcade/";

export function redirectPage(slug) {
  const destination = slug
    ? ((url) => url.pathname + url.search + url.hash)(new URL(publicGameUrl(slug)))
    : canonical;
  const js = slug ? "" : `<script>
    const game = new URLSearchParams(location.search).get("game");
    const destination = /^(?:NXA-[0-9]{6}|[a-z0-9]+(?:-[a-z0-9]+)*)$/.test(game || "")
      ? "/nexus-arcade/?game=" + encodeURIComponent(game) + "#library"
      : "/nexus-arcade/" + (location.hash === "#library" ? "#library" : "");
    location.replace(destination);
  </script>`;
  return `<!-- generated:arcade-redirect -->
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="robots" content="noindex">
  <title>Nexus Arcade has moved</title>
  <link rel="canonical" href="https://luminarylabs.dev${canonical}">
${js}
  <meta http-equiv="refresh" content="0;url=${destination}">
</head>
<body><p>Nexus Arcade has moved. <a href="${destination}">Continue to Nexus Arcade</a>.</p></body>
</html>
`;
}

async function writeRoute(dir, slug) {
  await fs.mkdir(dir, { recursive: true });
  await fs.writeFile(path.join(dir, "index.html"), redirectPage(slug));
}

async function main() {
  const response = await fetch(`https://cdn.jsdelivr.net/gh/LuminaryLabs-Dev/NexusArcade-Games@${REGISTRY_PIN}/registry/index.json`, { signal: AbortSignal.timeout(15000) });
  if (!response.ok) throw new Error(`Registry index: HTTP ${response.status}`);
  const index = await response.json();
  if (!Array.isArray(index.games) || !index.games.length) throw new Error("Registry index has no games");
  const slugs = new Set(index.games.map(({slug}) => { publicGameUrl(slug); return slug; }));
  // Keep all recognized historical bookmarks, including former catalog titles.
  for (const entry of await fs.readdir(arcade, { withFileTypes: true })) {
    if (!entry.isDirectory() || !/^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(entry.name)) continue;
    const html = await fs.readFile(path.join(arcade, entry.name, "index.html"), "utf8").catch(() => "");
    if (html.startsWith("<!-- generated:arcade-game-route -->") || html.startsWith("<!-- generated:arcade-redirect -->")) slugs.add(entry.name);
  }
  await writeRoute(arcade);
  await writeRoute(path.join(root, "nexus-arcade", "play"));
  for (const slug of slugs) await writeRoute(path.join(arcade, slug), slug);
  console.log(`Wrote ${slugs.size + 2} compatibility redirects to /nexus-arcade/.`);
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) await main();
