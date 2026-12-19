// Draws all of v5's art as SVG and renders it to PNG with sharp.
// Run: node art_src/make_art.js <sharp module dir> <output dir>
// Everything here is original art made for SNAGMAN (formerly Snake Hangman: Jungle Jam).
const path = require("path");
const fs = require("fs");
const sharp = require(process.argv[2] || "sharp");
const OUT = process.argv[3] || path.join(__dirname, "png");
fs.mkdirSync(OUT, { recursive: true });

const svg = (w, h, body, defs = "") =>
  `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}"><defs>${defs}</defs>${body}</svg>`;
const jobs = [];
const save = (name, w, h, body, defs) =>
  jobs.push(sharp(Buffer.from(svg(w, h, body, defs))).png().toFile(path.join(OUT, name + ".png")));

// ---------- Colours ----------
const C = {
  grass: "#55c42a", grassLight: "#9be84a", grassDark: "#2c8a16", grassLine: "#185a0c",
  dirt: "#6e3f1c", stone: "#b9773f", stoneLight: "#e0a86a", stoneDark: "#7a4720", mortar: "#4a2a10",
  snake: "#5cc433", snakeDark: "#1f6b12", snakeSpot: "#3f9a22", belly: "#e2f27a",
};

// ---------- Tiles (32 x 32; tile 0 is empty) ----------
function stones(seed) {
  // A cobble pattern that stays inside the tile, so tiles join cleanly.
  const sets = [
    [[8, 9, 7, 6], [23, 8, 7, 6], [7, 23, 6, 7], [21, 22, 9, 7], [16, 15, 4, 3]],
    [[9, 7, 8, 5], [24, 12, 6, 7], [10, 21, 8, 7], [24, 26, 6, 4], [3, 14, 3, 4]],
  ];
  return sets[seed % 2].map(([x, y, rx, ry]) =>
    `<ellipse cx="${x}" cy="${y}" rx="${rx}" ry="${ry}" fill="url(#st)" stroke="${C.mortar}" stroke-width="1.5"/>` +
    `<ellipse cx="${x - rx * 0.3}" cy="${y - ry * 0.35}" rx="${rx * 0.4}" ry="${ry * 0.3}" fill="${C.stoneLight}" opacity="0.7"/>`
  ).join("");
}
const stoneGrad = `<linearGradient id="st" x1="0" y1="0" x2="0.6" y2="1"><stop offset="0" stop-color="${C.stoneLight}"/><stop offset="0.5" stop-color="${C.stone}"/><stop offset="1" stop-color="${C.stoneDark}"/></linearGradient>
<linearGradient id="gr" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${C.grassLight}"/><stop offset="0.6" stop-color="${C.grass}"/><stop offset="1" stop-color="${C.grassDark}"/></linearGradient>
<linearGradient id="log" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#d89a52"/><stop offset="1" stop-color="#7a4416"/></linearGradient>
<linearGradient id="rock" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#c6c3d8"/><stop offset="1" stop-color="#6c6886"/></linearGradient>`;
const dirt = (seed) => `<rect width="32" height="32" fill="${C.dirt}"/>${stones(seed)}`;
const grassTop = (left, right) => {
  // A grass band with blades hanging over, and rounded ends where the ground stops.
  let blades = "";
  for (let x = 1; x < 32; x += 4) blades += `<path d="M${x} 9 L${x + 2} ${13 + ((x * 7) % 4)} L${x + 4} 9 Z" fill="${C.grass}" stroke="${C.grassLine}" stroke-width="0.8"/>`;
  const l = left ? `<circle cx="2" cy="7" r="6" fill="url(#gr)" stroke="${C.grassLine}" stroke-width="1.2"/>` : "";
  const r = right ? `<circle cx="30" cy="7" r="6" fill="url(#gr)" stroke="${C.grassLine}" stroke-width="1.2"/>` : "";
  return `<rect x="${left ? 2 : 0}" y="1" width="${32 - (left ? 2 : 0) - (right ? 2 : 0)}" height="10" fill="url(#gr)"/>
    <line x1="${left ? 2 : 0}" y1="1" x2="${right ? 30 : 32}" y2="1" stroke="${C.grassLine}" stroke-width="1.5"/>${blades}${l}${r}
    <path d="M4 4 q3 -2 6 0 M16 3 q3 -2 6 0" stroke="#d6ff9a" stroke-width="1.2" fill="none" opacity="0.8"/>`;
};
const tiles = [
  "",                                                   // 0 empty
  dirt(0) + grassTop(false, false),                     // 1 grass
  dirt(0),                                              // 2 dirt A
  dirt(1),                                              // 3 dirt B
  dirt(1) + grassTop(true, false),                      // 4 grass, left end
  dirt(0) + grassTop(false, true),                      // 5 grass, right end
  dirt(1) + `<rect x="0" y="22" width="32" height="10" fill="#3a1e08" opacity="0.55"/>
    <path d="M6 32 q2 -6 0 -10 M18 32 q-2 -5 1 -9 M27 32 q1 -4 -1 -8" stroke="#2a1404" stroke-width="2" fill="none"/>`, // 6 dirt underside
  `<rect x="0" y="2" width="32" height="11" rx="5" fill="url(#log)" stroke="#4a2608" stroke-width="1.5"/>
    <circle cx="5" cy="7.5" r="3" fill="none" stroke="#5a3010" stroke-width="1"/><line x1="11" y1="5" x2="28" y2="5" stroke="#f0c07a" stroke-width="1.2"/>
    <line x1="10" y1="10" x2="24" y2="10" stroke="#5a3010" stroke-width="1"/>`, // 7 log platform (one-way)
  `<rect x="1" y="1" width="30" height="30" rx="4" fill="url(#rock)" stroke="#3c3850" stroke-width="2"/>
    <path d="M8 3 L13 12 L9 18 L15 29 M24 4 L20 13 L26 19" stroke="#3c3850" stroke-width="1.6" fill="none"/>
    <path d="M5 6 L10 5" stroke="#ffffff" stroke-width="1.5" opacity="0.7"/>`, // 8 cracked block (breakable)
  `<path d="M0 32 L4 16 L8 32 L12 16 L16 32 L20 16 L24 32 L28 16 L32 32 Z" fill="url(#rock)" stroke="#33304a" stroke-width="1.5"/>
    <path d="M3 22 L4 17 M11 22 L12 17 M19 22 L20 17 M27 22 L28 17" stroke="#fff" stroke-width="1" opacity="0.8"/>`, // 9 spikes
  dirt(0) + grassTop(true, true),                       // 10 grass, single column
];
// Each tile is clipped to its own 32 x 32 square so rounded grass ends cannot spill into a neighbour.
save("spr_tiles", 32 * tiles.length, 32,
  tiles.map((t, i) => `<g transform="translate(${i * 32},0)" clip-path="url(#cell)">${t}</g>`).join(""),
  stoneGrad + `<clipPath id="cell"><rect x="0" y="0" width="32" height="32"/></clipPath>`);

// ---------- Parallax backgrounds (seamless left to right) ----------
function ridge(w, h, base, amps, periods, phase = 0) {
  // A wavy ridge whose waves all repeat exactly across the width, so the image tiles.
  let d = `M0 ${h} `;
  for (let x = 0; x <= w; x += 8) {
    let y = base;
    amps.forEach((a, i) => (y -= a * Math.sin((x / w) * Math.PI * 2 * periods[i] + phase * (i + 1))));
    d += `L${x} ${y.toFixed(1)} `;
  }
  return d + `L${w} ${h} Z`;
}
save("spr_bg_mountains", 1024, 260,
  `<path d="${ridge(1024, 260, 150, [40, 22, 9], [3, 7, 17], 0.5)}" fill="#3d3a9e"/>
   <path d="${ridge(1024, 260, 175, [26, 14, 6], [4, 9, 23], 1.7)}" fill="#2c2a7e"/>
   <path d="${ridge(1024, 260, 150, [40, 22, 9], [3, 7, 17], 0.5)}" fill="none" stroke="#7b78e0" stroke-width="3" opacity="0.6"/>`);
let trees = "";
for (let i = 0; i < 16; i++) {
  const x = i * 64 + 20 + ((i * 37) % 30);
  const y = 120 - ((i * 53) % 30);
  trees += `<rect x="${x - 3}" y="${y}" width="6" height="${200 - y}" fill="#2d5a20"/>
    <circle cx="${x}" cy="${y}" r="${22 + (i % 3) * 5}" fill="#3f8a2a"/><circle cx="${x - 8}" cy="${y - 6}" r="12" fill="#5aae38"/>`;
}
save("spr_bg_hills", 1024, 200, trees +
  `<path d="${ridge(1024, 200, 140, [22, 10], [2, 5], 0.3)}" fill="#2f7a26"/>
   <path d="${ridge(1024, 200, 160, [16, 8], [3, 8], 2.1)}" fill="#246a1c"/>`);
let clouds = "";
for (let i = 0; i < 6; i++) {
  const x = i * 170 + 60;
  const y = 40 + ((i * 29) % 50);
  clouds += `<g opacity="0.85"><ellipse cx="${x}" cy="${y}" rx="46" ry="16" fill="#ffffff"/><circle cx="${x - 18}" cy="${y - 10}" r="16" fill="#ffffff"/>
    <circle cx="${x + 12}" cy="${y - 14}" r="20" fill="#ffffff"/><ellipse cx="${x}" cy="${y + 6}" rx="44" ry="8" fill="#c8dcff"/></g>`;
}
save("spr_bg_clouds", 1024, 130, clouds);

// ---------- The snake (facing right) ----------
function head(frame) {
  const eye = frame === 1
    ? `<path d="M19 14 q5 4 10 0" stroke="#10300a" stroke-width="2.4" fill="none" stroke-linecap="round"/>`
    : frame === 3
    ? `<path d="M20 10 L28 18 M28 10 L20 18" stroke="#10300a" stroke-width="2.6" stroke-linecap="round"/>`
    : `<ellipse cx="24" cy="14" rx="6.5" ry="7.5" fill="#fff" stroke="#10300a" stroke-width="1.6"/>
       <circle cx="26.5" cy="15" r="3.2" fill="#111"/><circle cx="27.6" cy="13.6" r="1.1" fill="#fff"/>`;
  const mouth = frame === 2
    ? `<path d="M29 22 L40 18 L40 30 Z" fill="#7a0f1c" stroke="${C.snakeDark}" stroke-width="1.5"/>`
    : frame === 3
    ? `<path d="M30 27 q2 -2 4 0 q2 2 4 0" stroke="#10300a" stroke-width="1.6" fill="none"/>`
    : `<path d="M29 26 q5 3 9 -2" stroke="#10300a" stroke-width="1.8" fill="none" stroke-linecap="round"/>`;
  return `<ellipse cx="17" cy="21" rx="15" ry="12.5" fill="${C.snake}" stroke="${C.snakeDark}" stroke-width="2"/>
    <ellipse cx="29" cy="23" rx="10" ry="8" fill="${C.snake}" stroke="${C.snakeDark}" stroke-width="2"/>
    <ellipse cx="22" cy="23" rx="15" ry="9" fill="${C.snake}"/>
    <ellipse cx="22" cy="29" rx="13" ry="4.5" fill="${C.belly}"/>
    <circle cx="10" cy="22" r="2.6" fill="${C.snakeSpot}"/><circle cx="15" cy="15" r="2" fill="${C.snakeSpot}"/>
    <path d="M3 13 Q16 2 30 9" stroke="#6b3a12" stroke-width="3.5" fill="none"/>
    <circle cx="12" cy="8" r="5.2" fill="#7fe3ff" stroke="#c9ccd8" stroke-width="2"/><circle cx="10.5" cy="6.5" r="1.6" fill="#fff"/>
    <circle cx="36" cy="20" r="1" fill="#10300a"/>${eye}${mouth}`;
}
for (let f = 0; f < 4; f++) save("spr_snake_head_" + f, 42, 36, head(f));
save("spr_snake_body", 24, 24,
  `<circle cx="12" cy="12" r="10" fill="${C.snake}" stroke="${C.snakeDark}" stroke-width="2"/>
   <path d="M3 15 Q12 22 21 15 L20 19 Q12 24 4 19 Z" fill="${C.belly}"/>
   <circle cx="9" cy="8" r="2.4" fill="${C.snakeSpot}"/><circle cx="15" cy="10" r="1.6" fill="${C.snakeSpot}"/>
   <path d="M6 6 q3 -3 7 -2" stroke="#c8ff9a" stroke-width="1.5" fill="none"/>`);
save("spr_snake_tail", 18, 18,
  `<circle cx="9" cy="9" r="6.5" fill="${C.snake}" stroke="${C.snakeDark}" stroke-width="2"/><circle cx="7" cy="7" r="1.6" fill="${C.snakeSpot}"/>`);
save("spr_snake_ball", 44, 44,
  `<circle cx="22" cy="22" r="19" fill="${C.snake}" stroke="${C.snakeDark}" stroke-width="2.2"/>
   <path d="M22 22 m-3 0 a3 3 0 1 1 6 0 a7 7 0 1 1 -14 0 a11 11 0 1 1 22 0 a15 15 0 1 1 -30 0" stroke="${C.snakeDark}" stroke-width="2.2" fill="none"/>
   <path d="M8 30 a15 15 0 0 0 28 0" stroke="${C.belly}" stroke-width="3" fill="none" opacity="0.8"/>
   <ellipse cx="30" cy="12" rx="4.5" ry="5" fill="#fff" stroke="#10300a" stroke-width="1.3"/><circle cx="31.5" cy="12.5" r="2" fill="#111"/>
   <circle cx="14" cy="11" r="3.4" fill="#7fe3ff" stroke="#c9ccd8" stroke-width="1.5"/>`);

// ---------- Enemies ----------
function bug(f) {
  const legs = f === 0 ? "M10 22 L6 28 M18 23 L18 29 M26 22 L30 28" : "M10 22 L13 28 M18 23 L15 29 M26 22 L23 28";
  return `<path d="${legs}" stroke="#2a1040" stroke-width="2.5" stroke-linecap="round"/>
    <path d="M3 22 Q4 4 18 4 Q32 4 31 22 Z" fill="#8a3fd1" stroke="#2a1040" stroke-width="2"/>
    <path d="M18 5 L18 22" stroke="#2a1040" stroke-width="1.5"/>
    <ellipse cx="11" cy="10" rx="4" ry="2.5" fill="#d8b0ff" opacity="0.8"/>
    <circle cx="31" cy="18" r="6" fill="#3a1a55" stroke="#1a0828" stroke-width="1.5"/>
    <circle cx="33" cy="16" r="2.2" fill="#fff"/><circle cx="33.6" cy="16.3" r="1" fill="#111"/>
    <path d="M30 12 L35 13.5" stroke="#1a0828" stroke-width="1.6"/>`;
}
save("spr_bug_0", 38, 30, bug(0));
save("spr_bug_1", 38, 30, bug(1));
function bee(f) {
  const wing = f === 0
    ? `<ellipse cx="14" cy="5" rx="7" ry="5" fill="#cdeeff" opacity="0.85" stroke="#6aa0c8"/><ellipse cx="22" cy="4" rx="7" ry="5" fill="#cdeeff" opacity="0.85" stroke="#6aa0c8"/>`
    : `<ellipse cx="13" cy="10" rx="7" ry="3" fill="#cdeeff" opacity="0.85" stroke="#6aa0c8"/><ellipse cx="23" cy="10" rx="7" ry="3" fill="#cdeeff" opacity="0.85" stroke="#6aa0c8"/>`;
  return `${wing}<path d="M4 19 L-1 21 L4 23 Z" fill="#333"/>
    <ellipse cx="18" cy="20" rx="14" ry="11" fill="#ffd21c" stroke="#3a2a00" stroke-width="2"/>
    <path d="M11 10 Q9 20 11 30 M18 9 Q16 20 18 31" stroke="#2a2000" stroke-width="3.5" fill="none"/>
    <circle cx="26" cy="17" r="4.5" fill="#fff" stroke="#3a2a00" stroke-width="1.2"/><circle cx="27.5" cy="17.5" r="2" fill="#111"/>
    <path d="M23 12 L30 13" stroke="#3a2a00" stroke-width="1.8"/><path d="M27 25 q2 2 4 0" stroke="#3a2a00" stroke-width="1.4" fill="none"/>`;
}
save("spr_bee_0", 36, 34, bee(0));
save("spr_bee_1", 36, 34, bee(1));

// ---------- Pickups and props ----------
save("spr_carrot", 22, 32,
  `<path d="M8 6 Q4 0 2 2 M11 6 Q11 -1 14 1 M13 7 Q19 2 20 6" stroke="#2c9a1a" stroke-width="3" fill="none" stroke-linecap="round"/>
   <path d="M5 8 Q11 5 17 8 L12 31 Q11 32 10 31 Z" fill="#ff8a1c" stroke="#9a3e00" stroke-width="1.6"/>
   <path d="M7 13 L11 13 M9 19 L13 18 M10 25 L12 25" stroke="#b85000" stroke-width="1.3"/><path d="M8 10 L9 20" stroke="#ffc07a" stroke-width="1.5"/>`);
save("spr_gem", 22, 22,
  `<path d="M11 1 L21 9 L11 21 L1 9 Z" fill="#ff2e5a" stroke="#7a0020" stroke-width="1.6"/>
   <path d="M1 9 L21 9 M6 9 L11 1 L16 9 L11 21 Z" stroke="#7a0020" stroke-width="1" fill="none"/>
   <path d="M7 8 L11 3 L10 8 Z" fill="#ffd0dc"/>`);
save("spr_orb", 34, 34,
  `<circle cx="17" cy="17" r="15" fill="url(#ob)" stroke="#ffffff" stroke-width="1.8" opacity="0.95"/>
   <path d="M7 12 A11 11 0 0 1 16 5" stroke="#fff" stroke-width="3" fill="none" stroke-linecap="round"/>`,
  `<radialGradient id="ob" cx="0.4" cy="0.35" r="0.7"><stop offset="0" stop-color="#e8fbff"/><stop offset="0.6" stop-color="#64c8ff"/><stop offset="1" stop-color="#1c5fd0"/></radialGradient>`);
save("spr_heart", 20, 18,
  `<path d="M10 17 L2 9 A4.5 4.5 0 0 1 10 3 A4.5 4.5 0 0 1 18 9 Z" fill="#ff3360" stroke="#7a0020" stroke-width="1.6"/>
   <ellipse cx="6" cy="7" rx="2" ry="1.4" fill="#ffd0dc"/>`);
function spring(f) {
  const top = f === 0 ? 4 : 13;
  let coil = "";
  for (let y = top + 5, i = 0; y < 21; y += f === 0 ? 4 : 2.5, i++) coil += `L${i % 2 ? 9 : 23} ${y} `;
  return `<path d="M16 ${top + 5} ${coil}" stroke="#c9ccd8" stroke-width="2.5" fill="none"/>
    <rect x="4" y="21" width="24" height="5" rx="2" fill="#6c6886" stroke="#33304a"/>
    <rect x="2" y="${top}" width="28" height="6" rx="3" fill="#ff3d3d" stroke="#7a0010" stroke-width="1.5"/>`;
}
save("spr_spring_0", 32, 28, spring(0));
save("spr_spring_1", 32, 28, spring(1));
function door(open) {
  const inside = open
    ? `<rect x="11" y="16" width="26" height="46" rx="12" fill="#0c1a2a"/><circle cx="24" cy="36" r="10" fill="#6aff7a" opacity="0.5"/><circle cx="24" cy="36" r="5" fill="#d8ffd8"/>`
    : `<rect x="11" y="16" width="26" height="46" rx="12" fill="#a8642a" stroke="#4a2608" stroke-width="1.5"/>
       <path d="M17 20 L17 60 M24 17 L24 61 M31 20 L31 60" stroke="#6a3a12" stroke-width="1.5"/>
       <rect x="18" y="34" width="12" height="10" rx="2" fill="#ffd21c" stroke="#7a5a00" stroke-width="1.5"/>
       <path d="M20 34 V30 A4 4 0 0 1 28 30 V34" stroke="#7a5a00" stroke-width="2" fill="none"/>`;
  return `<path d="M4 63 V20 A20 20 0 0 1 44 20 V63 Z" fill="url(#rock)" stroke="#33304a" stroke-width="2"/>${inside}
    <path d="M9 24 A15 15 0 0 1 22 8" stroke="#fff" stroke-width="2" fill="none" opacity="0.6"/>`;
}
save("spr_door_0", 48, 64, door(false), stoneGrad);
save("spr_door_1", 48, 64, door(true), stoneGrad);
function flag(up) {
  const f = up ? `<path d="M12 6 L24 11 L12 16 Z" fill="#3ee07a" stroke="#0a6a2a" stroke-width="1.3"/>`
               : `<path d="M12 30 L20 35 L12 40 Z" fill="#ff4a4a" stroke="#7a0010" stroke-width="1.3"/>`;
  return `<rect x="10" y="4" width="3" height="42" fill="#c9ccd8" stroke="#33304a"/><circle cx="11.5" cy="4" r="3" fill="#ffd21c"/>
    <rect x="4" y="44" width="16" height="4" rx="2" fill="#6c6886"/>${f}`;
}
save("spr_flag_0", 26, 48, flag(false));
save("spr_flag_1", 26, 48, flag(true));
save("spr_flower", 16, 24,
  `<path d="M8 24 Q7 16 8 10" stroke="#2c8a16" stroke-width="2" fill="none"/><path d="M8 18 Q3 15 2 17" stroke="#2c8a16" stroke-width="2" fill="none"/>
   <circle cx="8" cy="6" r="3" fill="#ffd21c"/><g fill="#ff5ac8"><circle cx="8" cy="1.8" r="2.4"/><circle cx="12.2" cy="6" r="2.4"/><circle cx="8" cy="10.2" r="2.4"/><circle cx="3.8" cy="6" r="2.4"/></g>
   <circle cx="8" cy="6" r="2.2" fill="#ffd21c"/>`);
save("spr_mushroom", 22, 20,
  `<rect x="8" y="10" width="6" height="10" rx="2" fill="#f4ead2" stroke="#8a7a5a"/>
   <path d="M1 12 Q11 -6 21 12 Z" fill="#e8283a" stroke="#6a0010" stroke-width="1.5"/>
   <circle cx="7" cy="7" r="2" fill="#fff"/><circle cx="14" cy="5" r="1.6" fill="#fff"/><circle cx="16" cy="10" r="1.3" fill="#fff"/>`);
save("spr_bush", 52, 26,
  `<circle cx="12" cy="18" r="10" fill="#3f8a2a"/><circle cx="26" cy="12" r="12" fill="#55a83a"/><circle cx="40" cy="18" r="10" fill="#3f8a2a"/>
   <rect x="2" y="18" width="48" height="8" fill="#3f8a2a"/><circle cx="23" cy="8" r="4" fill="#8ad65a"/>`);
save("spr_vine", 12, 64,
  `<path d="M6 0 Q1 16 6 32 Q11 48 6 64" stroke="#2c8a16" stroke-width="3" fill="none"/>
   <ellipse cx="3" cy="14" rx="3" ry="5" fill="#55c42a"/><ellipse cx="9" cy="38" rx="3" ry="5" fill="#55c42a"/><ellipse cx="3" cy="56" rx="3" ry="4" fill="#55c42a"/>`);

// ---------- Bosses (facing right; frames: 0 stand, 1 move, 2 attack, 3 hurt) ----------
function mouse(f) {
  const grey = "#9a98ac", dark = "#34324a", pink = "#f4a3b8";
  const lean = f === 2 ? -6 : (f === 4 ? 4 : 0);
  const legs = f === 1 ? `<ellipse cx="30" cy="77" rx="9" ry="5" fill="${pink}" stroke="${dark}" stroke-width="2"/><ellipse cx="56" cy="74" rx="9" ry="5" fill="${pink}" stroke="${dark}" stroke-width="2"/>`
                       : `<ellipse cx="32" cy="76" rx="9" ry="5" fill="${pink}" stroke="${dark}" stroke-width="2"/><ellipse cx="54" cy="76" rx="9" ry="5" fill="${pink}" stroke="${dark}" stroke-width="2"/>`;
  const eyes = f === 3
    ? `<path d="M55 24 L61 30 M61 24 L55 30 M65 23 L71 29 M71 23 L65 29" stroke="${dark}" stroke-width="2.5" stroke-linecap="round"/>`
    : `<ellipse cx="58" cy="27" rx="4.5" ry="5.5" fill="#fff" stroke="${dark}" stroke-width="1.5"/><ellipse cx="68" cy="26" rx="4.5" ry="5.5" fill="#fff" stroke="${dark}" stroke-width="1.5"/>
       <circle cx="60" cy="28" r="2.2" fill="#111"/><circle cx="70" cy="27" r="2.2" fill="#111"/>
       <path d="M53 19 L63 23 M73 18 L65 22" stroke="${dark}" stroke-width="3" stroke-linecap="round"/>`;
  const glove = f === 2
    ? `<circle cx="20" cy="40" r="10" fill="#e8283a" stroke="#6a0010" stroke-width="2"/><path d="M16 36 q4 -3 8 0" stroke="#ffb0b8" stroke-width="2" fill="none"/>`
    : `<circle cx="72" cy="56" r="10" fill="#e8283a" stroke="#6a0010" stroke-width="2"/><path d="M68 52 q4 -3 8 0" stroke="#ffb0b8" stroke-width="2" fill="none"/>`;
  return `<g transform="translate(${lean} 0)">
    <path d="M18 60 Q2 56 4 40 Q6 30 12 34" stroke="${pink}" stroke-width="4" fill="none" stroke-linecap="round"/>
    ${legs}
    <ellipse cx="42" cy="56" rx="25" ry="20" fill="${grey}" stroke="${dark}" stroke-width="2.5"/>
    <ellipse cx="47" cy="61" rx="14" ry="11" fill="#dcdbe6"/>
    <circle cx="28" cy="54" r="9" fill="#e8283a" stroke="#6a0010" stroke-width="2"/>
    <circle cx="44" cy="12" r="11" fill="${grey}" stroke="${dark}" stroke-width="2"/><circle cx="44" cy="12" r="6" fill="${pink}"/>
    <circle cx="72" cy="10" r="11" fill="${grey}" stroke="${dark}" stroke-width="2"/><circle cx="72" cy="10" r="6" fill="${pink}"/>
    <circle cx="60" cy="30" r="17" fill="${grey}" stroke="${dark}" stroke-width="2.5"/>
    <path d="M47 20 L74 13 L70 5 Z" fill="#ffd21c" stroke="#9a6a00" stroke-width="2" stroke-linejoin="round"/>
    <circle cx="62" cy="13" r="1.8" fill="#d8a000"/><circle cx="68" cy="10" r="1.4" fill="#d8a000"/>
    ${f === 4
      ? `<path d="M66 30 L86 22 Q90 26 84 30 L70 36 Z" fill="${grey}" stroke="${dark}" stroke-width="2"/>
         <path d="M68 40 L86 50 Q88 46 84 42 L70 36 Z" fill="${grey}" stroke="${dark}" stroke-width="2"/>
         <path d="M70 36 L84 30 L84 42 Z" fill="#7a0f1c"/>
         <path d="M72 33 l3 4 l2 -5 l3 4 l2 -5 M72 39 l3 -3 l2 5 l3 -4 l2 5" stroke="#fff" stroke-width="2" fill="#fff" stroke-linejoin="round"/>
         <circle cx="87" cy="23" r="3" fill="${pink}" stroke="${dark}" stroke-width="1.2"/>
         <path d="M84 24 L92 18 M84 26 L93 24" stroke="${dark}" stroke-width="1"/>`
      : `<ellipse cx="74" cy="36" rx="8" ry="6" fill="${grey}" stroke="${dark}" stroke-width="2"/>
    <circle cx="81" cy="34" r="3.2" fill="${pink}" stroke="${dark}" stroke-width="1.2"/>
    <rect x="70" y="41" width="4" height="5" fill="#fff" stroke="${dark}" stroke-width="1"/><rect x="74" y="41" width="4" height="5" fill="#fff" stroke="${dark}" stroke-width="1"/>
    <path d="M76 36 L88 33 M76 38 L88 39" stroke="${dark}" stroke-width="1"/>`}
    ${f === 3 ? `<ellipse cx="72" cy="45" rx="4" ry="3" fill="#6a0010"/>` : ""}${eyes}${glove}</g>`;
}
for (let f = 0; f < 5; f++) save("spr_mouse_" + f, 92, 84, mouse(f));

function hen(f) {
  const ink = "#5a3a1a", comb = "#e8283a";
  const head = f === 2 ? `translate(6 10) rotate(18 58 26)` : "translate(0 0)";
  const wing = f === 1
    ? `<path d="M30 44 Q20 14 46 22 Q44 38 30 44 Z" fill="#f2f2f2" stroke="${ink}" stroke-width="2"/>`
    : `<ellipse cx="36" cy="52" rx="15" ry="10" fill="#efefef" stroke="${ink}" stroke-width="2"/>`;
  const eye = f === 3
    ? `<path d="M58 20 L64 26 M64 20 L58 26" stroke="#222" stroke-width="2.5" stroke-linecap="round"/>`
    : `<circle cx="61" cy="23" r="4" fill="#fff" stroke="${ink}" stroke-width="1.3"/><circle cx="62.5" cy="23.5" r="2" fill="#111"/>
       <path d="M54 16 L67 20" stroke="#222" stroke-width="3" stroke-linecap="round"/>`;
  const steam = f !== 3 ? `<path d="M48 4 q-4 -4 0 -8 M56 2 q-4 -4 0 -8" stroke="#fff" stroke-width="2.5" fill="none" opacity="0.8"/>` : "";
  return `<path d="M18 44 Q2 30 8 18 Q14 30 22 30 Q14 18 22 10 Q26 26 30 34 Z" fill="#fff" stroke="${ink}" stroke-width="2"/>
    <path d="M34 70 L32 82 M28 82 L36 82 M48 70 L50 82 M46 82 L54 82" stroke="#ff9a1c" stroke-width="3" stroke-linecap="round"/>
    <ellipse cx="42" cy="52" rx="26" ry="22" fill="#fff" stroke="${ink}" stroke-width="2.5"/>
    ${wing}
    <g transform="${head}">
      <path d="M48 12 Q50 2 55 8 Q58 0 62 8 Q67 2 67 13 Z" fill="${comb}" stroke="#7a0010" stroke-width="1.5"/>
      <circle cx="58" cy="26" r="14" fill="#fff" stroke="${ink}" stroke-width="2.5"/>
      <circle cx="56" cy="31" r="5" fill="#ff6a6a" opacity="0.7"/>
      <path d="M70 24 L84 28 L70 33 Z" fill="#ffc21c" stroke="#9a6a00" stroke-width="1.6" stroke-linejoin="round"/>
      <path d="M69 34 Q72 42 67 42 Q64 38 66 34 Z" fill="${comb}" stroke="#7a0010" stroke-width="1.2"/>
      ${eye}${steam}
    </g>
    ${f === 3 ? `<path d="M10 60 l6 -4 M76 56 l6 -6 M20 74 l-4 6" stroke="#fff" stroke-width="3"/>` : ""}`;
}
for (let f = 0; f < 4; f++) save("spr_hen_" + f, 92, 86, hen(f));

save("spr_cheese", 22, 18,
  `<path d="M2 16 L20 16 L20 4 Z" fill="#ffd21c" stroke="#9a6a00" stroke-width="1.8" stroke-linejoin="round"/>
   <path d="M2 16 L20 4 L14 1 Z" fill="#ffe680" stroke="#9a6a00" stroke-width="1.5" stroke-linejoin="round"/>
   <circle cx="14" cy="12" r="2" fill="#d8a000"/><circle cx="17" cy="8" r="1.4" fill="#d8a000"/>`);
save("spr_feather", 14, 26,
  `<path d="M7 25 Q1 14 7 1 Q13 14 7 25 Z" fill="#ffffff" stroke="#8a7a6a" stroke-width="1.3"/>
   <path d="M7 25 L7 4" stroke="#b8a890" stroke-width="1.2"/><path d="M7 10 L3 7 M7 15 L11 12 M7 19 L3 16" stroke="#c8b8a0" stroke-width="1"/>`);
// ---------- Eggs ----------
// The rare egg: a white egg with a face drawn on in black marker, in three moods
// (spr_egg_0..2 become the three frames of spr_egg). A dark outline keeps it easy to spot.
const eggShape = "M14 1.5 C22 1.5 26.5 12 26.5 20 C26.5 28 21 32.5 14 32.5 C7 32.5 1.5 28 1.5 20 C1.5 12 6 1.5 14 1.5 Z";
const eggDefs = `<radialGradient id="eg" cx="0.38" cy="0.3" r="0.75"><stop offset="0" stop-color="#ffffff"/><stop offset="0.65" stop-color="#f1eef6"/><stop offset="1" stop-color="#c9c2da"/></radialGradient>`;
const ink = `stroke="#1b1b1b" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" fill="none"`;
const eggFaces = [
  // Googly eyes, eyebrows up, a little smirk.
  `<circle cx="9.5" cy="16" r="4" fill="#ffffff" stroke="#1b1b1b" stroke-width="1.4"/>
   <circle cx="18.5" cy="15.5" r="4.6" fill="#ffffff" stroke="#1b1b1b" stroke-width="1.4"/>
   <circle cx="11" cy="17" r="1.9" fill="#1b1b1b"/><circle cx="20.2" cy="16.6" r="2.1" fill="#1b1b1b"/>
   <path d="M6 10.5 Q9 8.5 12 10" ${ink}/><path d="M15.5 9.4 Q18.5 7.4 22 9.4" ${ink}/>
   <path d="M11.5 25.6 Q14.5 27.2 17.6 24.8" ${ink}/>`,
  // A wink and a big grin.
  `<ellipse cx="9.5" cy="16.5" rx="2" ry="3" fill="#1b1b1b"/>
   <path d="M6.5 11 Q9.5 9 12.5 10.8" ${ink}/>
   <path d="M15.8 17 Q18.8 13.8 21.8 16.6" ${ink}/>
   <path d="M7.5 22.5 Q14 30 20.5 22.5" ${ink}/><path d="M6.6 21.6 L8.2 23.2 M21.4 21.6 L19.8 23.2" ${ink}/>`,
  // Eyes squeezed shut with laughing, tongue out.
  `<path d="M6.5 13 L11 15.8 L6.5 18.6" ${ink}/><path d="M21.5 13 L17 15.8 L21.5 18.6" ${ink}/>
   <path d="M14.6 25.8 Q15 31 18 30.6 Q20.6 30.1 19.7 25" fill="#ff6f96" stroke="#1b1b1b" stroke-width="1.3" stroke-linejoin="round"/>
   <path d="M17.3 26.3 L17.5 28.6" stroke="#c8406a" stroke-width="0.9" stroke-linecap="round"/>
   <path d="M8 22.5 Q14 29 20.2 22.5" ${ink}/>`,
];
eggFaces.forEach((face, i) => save("spr_egg_" + i, 28, 34,
  `<path d="${eggShape}" fill="url(#eg)" stroke="#2a2238" stroke-width="2"/>
   <ellipse cx="8.4" cy="8.6" rx="2" ry="3.3" fill="#ffffff" transform="rotate(-20 8.4 8.6)"/>
   ${face}`, eggDefs));

// The two-player super egg (32 x 40): a fat golden egg with orange spots and a heart
// (frame 0), then hatched: the bottom of the shell with the heart floating out (frame 1).
const goldDefs = `<linearGradient id="gold" x1="0.2" y1="0" x2="0.8" y2="1"><stop offset="0" stop-color="#ffe86e"/><stop offset="0.55" stop-color="#ffc21e"/><stop offset="1" stop-color="#ee9410"/></linearGradient>`;
const heartPath = (cx, cy, s) => {
  const p = (x, y) => `${(cx + x * s).toFixed(2)} ${(cy + y * s).toFixed(2)}`;
  return `M${p(0, 5)} C${p(-6, 0.5)} ${p(-6.5, -3)} ${p(-4.8, -4.5)} C${p(-3.2, -5.9)} ${p(-1, -5.1)} ${p(0, -3.3)} ` +
         `C${p(1, -5.1)} ${p(3.2, -5.9)} ${p(4.8, -4.5)} C${p(6.5, -3)} ${p(6, 0.5)} ${p(0, 5)} Z`;
};
const sparkle = (x, y, r) => `<path d="M${x} ${y - r} L${x + r * 0.28} ${y - r * 0.28} L${x + r} ${y} L${x + r * 0.28} ${y + r * 0.28} L${x} ${y + r} L${x - r * 0.28} ${y + r * 0.28} L${x - r} ${y} L${x - r * 0.28} ${y - r * 0.28} Z" fill="#ffffff"/>`;
save("spr_super_egg_0", 32, 40,
  `<path d="M16 3 C26.5 3 30.8 15 30.8 24 C30.8 33 24.5 38.2 16 38.2 C7.5 38.2 1.2 33 1.2 24 C1.2 15 5.5 3 16 3 Z" fill="url(#gold)" stroke="#3a1e08" stroke-width="2"/>
   <circle cx="8.5" cy="16" r="2.6" fill="#f08a1a"/><circle cx="23.5" cy="13.5" r="2.2" fill="#f08a1a"/>
   <circle cx="6.5" cy="27.5" r="2.4" fill="#f08a1a"/><circle cx="25.8" cy="27" r="2.8" fill="#f08a1a"/>
   <circle cx="15.5" cy="34" r="2.2" fill="#f08a1a"/>
   <path d="${heartPath(16, 23.5, 1.15)}" fill="#ff3d6e" stroke="#7a0f2c" stroke-width="1.3" stroke-linejoin="round"/>
   <ellipse cx="13" cy="20.4" rx="1.3" ry="1" fill="#ffc0d0"/>
   <ellipse cx="9.5" cy="9.8" rx="2.4" ry="3.8" fill="#fff8d0" opacity="0.9" transform="rotate(-25 9.5 9.8)"/>
   ${sparkle(27, 6, 4)}`, goldDefs);
save("spr_super_egg_1", 32, 40,
  `<path d="M1.8 24.5 L5.6 20.6 L9.4 24.6 L13 20.2 L16.6 24.6 L20.2 20.2 L23.8 24.6 L27.2 20.6 L30.2 24.5 C30.6 33 24.5 38.2 16 38.2 C7.5 38.2 1.4 33 1.8 24.5 Z" fill="url(#gold)" stroke="#3a1e08" stroke-width="2" stroke-linejoin="round"/>
   <circle cx="8.5" cy="31" r="2.3" fill="#f08a1a"/><circle cx="22" cy="30.5" r="2.6" fill="#f08a1a"/><circle cx="15.5" cy="35" r="1.7" fill="#f08a1a"/>
   <path d="${heartPath(16, 11.5, 1.75)}" fill="#ff3d6e" stroke="#3a1e08" stroke-width="1.8" stroke-linejoin="round"/>
   <ellipse cx="11.3" cy="6.8" rx="1.7" ry="2.3" fill="#ffb3c8" transform="rotate(-30 11.3 6.8)"/>`, goldDefs);

// ---------- Title logo: chunky 3D cartoon letters ----------
function logo3d(text, size, y, w) {
  let layers = "";
  for (let i = 8; i >= 1; i--) {
    layers += `<text x="${w / 2 + i}" y="${y + i}" text-anchor="middle" font-family="Comic Sans MS" font-weight="bold" font-size="${size}" fill="#1a5a0c" stroke="#0c2a06" stroke-width="6" stroke-linejoin="round">${text}</text>`;
  }
  return layers +
    `<text x="${w / 2}" y="${y}" text-anchor="middle" font-family="Comic Sans MS" font-weight="bold" font-size="${size}" fill="url(#lg)" stroke="#0c2a06" stroke-width="6" stroke-linejoin="round" paint-order="stroke"/>`.replace("/>", `>${text}</text>`) +
    `<text x="${w / 2 - 3}" y="${y - 4}" text-anchor="middle" font-family="Comic Sans MS" font-weight="bold" font-size="${size}" fill="none" stroke="#e8ffb0" stroke-width="2" opacity="0.6">${text}</text>`;
}
save("spr_logo", 640, 200, logo3d("SNAGMAN", 106, 136, 640),
  `<linearGradient id="lg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#c6ff6a"/><stop offset="0.5" stop-color="#5cd62a"/><stop offset="1" stop-color="#2e9a14"/></linearGradient>`);

// ---------- HUD font strip: one 30 x 38 cell per glyph ----------
const GLYPHS = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ!?.:x-/',%()+";
fs.writeFileSync(path.join(OUT, "font_hud_glyphs.txt"), GLYPHS);
let strip = "";
[...GLYPHS].forEach((ch, i) => {
  const esc = ch.replace("&", "&amp;").replace("<", "&lt;").replace("'", "&apos;");
  strip += `<text x="${i * 30 + 15}" y="30" text-anchor="middle" font-family="Comic Sans MS" font-weight="bold" font-size="30" fill="url(#hf)" stroke="#101a40" stroke-width="5" stroke-linejoin="round" paint-order="stroke">${esc}</text>`;
});
save("font_hud", GLYPHS.length * 30, 38, strip,
  `<linearGradient id="hf" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="0.55" stop-color="#fff6a8"/><stop offset="1" stop-color="#ffb21c"/></linearGradient>`);

// =====================================================================================
// ---------- Level 4, the cavern: brown to orange ----------
// =====================================================================================
const K = {
  rock: "#b0602a", rockLight: "#e89a52", rockDark: "#62300f", mortar: "#341604", deep: "#4a2410",
  crust: "#f0a040", crustLight: "#ffd88a", crustDark: "#b0561c", crustLine: "#4a2006",
  fur: "#7a5038", furDark: "#4a2c18", furLine: "#24120a", pink: "#f4a0ac", pinkDark: "#c85a70",
};
const caveGrad = `<linearGradient id="cst" x1="0" y1="0" x2="0.6" y2="1"><stop offset="0" stop-color="${K.rockLight}"/><stop offset="0.5" stop-color="${K.rock}"/><stop offset="1" stop-color="${K.rockDark}"/></linearGradient>
<linearGradient id="cg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${K.crustLight}"/><stop offset="0.6" stop-color="${K.crust}"/><stop offset="1" stop-color="${K.crustDark}"/></linearGradient>
<linearGradient id="crk" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#e8b080"/><stop offset="1" stop-color="#7a3a14"/></linearGradient>`;
function caveStones(seed) {
  const sets = [
    [[8, 9, 7, 6], [23, 8, 7, 6], [7, 23, 6, 7], [21, 22, 9, 7], [16, 15, 4, 3]],
    [[9, 7, 8, 5], [24, 12, 6, 7], [10, 21, 8, 7], [24, 26, 6, 4], [3, 14, 3, 4]],
  ];
  return sets[seed % 2].map(([x, y, rx, ry]) =>
    `<ellipse cx="${x}" cy="${y}" rx="${rx}" ry="${ry}" fill="url(#cst)" stroke="${K.mortar}" stroke-width="1.5"/>` +
    `<ellipse cx="${x - rx * 0.3}" cy="${y - ry * 0.35}" rx="${rx * 0.4}" ry="${ry * 0.3}" fill="${K.rockLight}" opacity="0.6"/>`
  ).join("");
}
const caveDirt = (seed) => `<rect width="32" height="32" fill="${K.deep}"/>${caveStones(seed)}`;
const caveTop = (left, right) => {
  // An orange mineral crust instead of grass, with little drips along its lower edge.
  let drips = "";
  for (let x = 2; x < 32; x += 6) drips += `<ellipse cx="${x + 1}" cy="${10 + ((x * 5) % 3)}" rx="2.4" ry="${2 + ((x * 3) % 2)}" fill="${K.crust}" stroke="${K.crustLine}" stroke-width="0.8"/>`;
  const l = left ? `<circle cx="2" cy="6" r="5.5" fill="url(#cg)" stroke="${K.crustLine}" stroke-width="1.2"/>` : "";
  const r = right ? `<circle cx="30" cy="6" r="5.5" fill="url(#cg)" stroke="${K.crustLine}" stroke-width="1.2"/>` : "";
  return `<rect x="${left ? 2 : 0}" y="1" width="${32 - (left ? 2 : 0) - (right ? 2 : 0)}" height="9" fill="url(#cg)"/>
    <line x1="${left ? 2 : 0}" y1="1" x2="${right ? 30 : 32}" y2="1" stroke="${K.crustLine}" stroke-width="1.5"/>${drips}${l}${r}
    <path d="M5 4 q3 -2 6 0 M18 3 q3 -2 6 0" stroke="#fff0c0" stroke-width="1.2" fill="none" opacity="0.8"/>`;
};
const caveTiles = [
  "",                                                   // 0 empty
  caveDirt(0) + caveTop(false, false),                  // 1 crust
  caveDirt(0),                                          // 2 rock A
  caveDirt(1),                                          // 3 rock B
  caveDirt(1) + caveTop(true, false),                   // 4 crust, left end
  caveDirt(0) + caveTop(false, true),                   // 5 crust, right end
  caveDirt(1) + `<rect x="0" y="22" width="32" height="10" fill="#1e0c02" opacity="0.6"/>
    <path d="M4 32 L7 25 L10 32 Z M17 32 L20 23 L23 32 Z M27 32 L29 27 L31 32 Z" fill="${K.rockDark}" stroke="${K.mortar}" stroke-width="1"/>`, // 6 ceiling underside
  `<rect x="0" y="2" width="32" height="11" rx="3" fill="url(#log)" stroke="#4a2608" stroke-width="1.5"/>
    <line x1="3" y1="7.5" x2="29" y2="7.5" stroke="#5a3010" stroke-width="1"/><circle cx="4" cy="5" r="1.2" fill="#3a1a06"/><circle cx="28" cy="5" r="1.2" fill="#3a1a06"/>`, // 7 wooden plank (one-way)
  `<rect x="1" y="1" width="30" height="30" rx="4" fill="url(#crk)" stroke="#3a1806" stroke-width="2"/>
    <path d="M8 3 L13 12 L9 18 L15 29 M24 4 L20 13 L26 19" stroke="#3a1806" stroke-width="1.6" fill="none"/>
    <path d="M5 6 L10 5" stroke="#fff0d0" stroke-width="1.5" opacity="0.7"/>`, // 8 cracked block (breakable)
  `<path d="M0 32 L4 16 L8 32 L12 16 L16 32 L20 16 L24 32 L28 16 L32 32 Z" fill="url(#crk)" stroke="#3a1806" stroke-width="1.5"/>
    <path d="M3 22 L4 17 M11 22 L12 17 M19 22 L20 17 M27 22 L28 17" stroke="#fff" stroke-width="1" opacity="0.8"/>`, // 9 spikes (stalagmite points)
  caveDirt(0) + caveTop(true, true),                    // 10 crust, single column
];
save("spr_tiles_cave", 32 * caveTiles.length, 32,
  caveTiles.map((t, i) => `<g transform="translate(${i * 32},0)" clip-path="url(#cell)">${t}</g>`).join(""),
  stoneGrad + caveGrad + `<clipPath id="cell"><rect x="0" y="0" width="32" height="32"/></clipPath>`);

// Decorations: stalactites hang under ceilings (instead of vines), crystals glow on the floor.
save("spr_stalactite", 20, 36,
  `<path d="M1 0 L19 0 L13 14 L11 34 L8 16 Z" fill="url(#cst)" stroke="${K.mortar}" stroke-width="1.5" stroke-linejoin="round"/>
   <path d="M6 2 L9 14" stroke="${K.rockLight}" stroke-width="1.4" opacity="0.8"/>
   <circle cx="11" cy="35" r="1.3" fill="#9adcff" opacity="0.9"/>`, caveGrad);
save("spr_crystal", 24, 24,
  `<path d="M4 24 L6 12 L9 8 L12 24 Z" fill="#ffb24a" stroke="#6a2a06" stroke-width="1.3"/>
   <path d="M9 24 L11 6 L14 1 L17 7 L17 24 Z" fill="#ffd27a" stroke="#6a2a06" stroke-width="1.3"/>
   <path d="M15 24 L18 12 L21 15 L21 24 Z" fill="#f08a2a" stroke="#6a2a06" stroke-width="1.3"/>
   <path d="M12 8 L13 18" stroke="#fffbe0" stroke-width="1.6" opacity="0.9"/>`);

// Cave parallax (same slots as the jungle's mountains, clouds and hills).
let cfar = "";
for (let i = 0; i < 18; i++) {
  const x = i * 57 + ((i * 31) % 20);
  const h = 60 + ((i * 47) % 90);
  cfar += `<path d="M${x - 22} 260 L${x - 6} ${260 - h} L${x + 6} ${260 - h + 8} L${x + 22} 260 Z" fill="#5a2c12"/>`;
}
save("spr_bg_cave_far", 1024, 260, `<rect y="150" width="1024" height="110" fill="#4a2410"/>` + cfar +
  `<path d="${ridge(1024, 260, 170, [20, 10], [3, 8], 0.9)}" fill="#3a1a08"/>`);
let ctop = "";
for (let i = 0; i < 26; i++) {
  const x = i * 40 + ((i * 17) % 14);
  const h = 30 + ((i * 53) % 70);
  ctop += `<path d="M${x - 14} 0 L${x + 14} 0 L${x + 3} ${h} L${x} ${h + 6} L${x - 3} ${h} Z" fill="${i % 2 ? "#6a3414" : "#7e4018"}" stroke="#3a1806" stroke-width="2"/>`;
}
save("spr_bg_cave_top", 1024, 130, `<rect width="1024" height="14" fill="#3a1806"/>` + ctop);
let cnear = "";
for (let i = 0; i < 9; i++) {
  const x = i * 114 + 40 + ((i * 29) % 30);
  const w = 26 + (i % 3) * 8;
  const top = 40 + ((i * 41) % 50);
  cnear += `<path d="M${x - w / 2} 200 L${x - 3} ${top} L${x + 3} ${top} L${x + w / 2} 200 Z" fill="#8a4418"/>
    <path d="M${x - w / 2 + 6} 196 L${x - 2} ${top + 14}" stroke="#c26a2a" stroke-width="3" opacity="0.7"/>`;
}
save("spr_bg_cave_near", 1024, 200, cnear +
  `<path d="${ridge(1024, 200, 150, [20, 9], [2, 6], 1.3)}" fill="#a0521c"/>
   <path d="${ridge(1024, 200, 172, [14, 6], [3, 9], 2.4)}" fill="#6e3410"/>`);

// ---------- The bat (hangs under the ceiling, then swoops) ----------
function bat(frame) {
  const body = `<ellipse cx="20" cy="15" rx="7" ry="8" fill="#6a4058" stroke="#2a1020" stroke-width="1.6"/>
    <path d="M14 9 L13 2 L17 7 Z M26 9 L27 2 L23 7 Z" fill="#6a4058" stroke="#2a1020" stroke-width="1.3" stroke-linejoin="round"/>
    <circle cx="17.5" cy="13" r="2" fill="#ffb02a"/><circle cx="22.5" cy="13" r="2" fill="#ffb02a"/>
    <circle cx="17.8" cy="13.2" r="0.8" fill="#2a1020"/><circle cx="22.8" cy="13.2" r="0.8" fill="#2a1020"/>
    <path d="M18 18 L19 20.5 L20 18 M20 18 L21 20.5 L22 18" stroke="#fff" stroke-width="0.9" fill="#fff"/>`;
  if (frame === 0) {
    // Hanging upside down, wrapped in its wings, feet hooked on the rock above.
    return `<g transform="rotate(180 20 15)">${body}</g>
      <path d="M12 6 Q8 18 14 26 Q20 30 26 26 Q32 18 28 6 Q20 10 12 6 Z" fill="#4e2c40" stroke="#2a1020" stroke-width="1.5"/>
      <path d="M17 1 L17 5 M23 1 L23 5" stroke="#2a1020" stroke-width="1.6"/>
      <circle cx="17" cy="21" r="2" fill="#ffb02a"/><circle cx="23" cy="21" r="2" fill="#ffb02a"/>
      <circle cx="17" cy="21.3" r="0.8" fill="#2a1020"/><circle cx="23" cy="21.3" r="0.8" fill="#2a1020"/>`;
  }
  const wy = frame === 1 ? -8 : 10;   // wings up, then down
  const wing = (s) => `<path d="M${20 + s * 5} 13 Q${20 + s * 12} ${8 + wy} ${20 + s * 19} ${10 + wy * 0.6} Q${20 + s * 16} ${16 + wy * 0.4} ${20 + s * 14} ${18 + wy * 0.3} Q${20 + s * 10} ${17} ${20 + s * 6} 18 Z" fill="#4e2c40" stroke="#2a1020" stroke-width="1.5" stroke-linejoin="round"/>`;
  return wing(-1) + wing(1) + body;
}
for (let f = 0; f < 3; f++) save("bat_" + f, 40, 32, bat(f));

// ---------- The mole boss: a burly digger in a miner's helmet ----------
const moleDefs = `<radialGradient id="mf" cx="0.4" cy="0.35" r="0.7"><stop offset="0" stop-color="#9a6a48"/><stop offset="1" stop-color="${K.furDark}"/></radialGradient>`;
const helmet = (x, y, rot = 0) => `<g transform="rotate(${rot} ${x} ${y})">
    <path d="M${x - 20} ${y + 4} Q${x - 18} ${y - 18} ${x} ${y - 19} Q${x + 18} ${y - 18} ${x + 20} ${y + 4} Z" fill="#f0a020" stroke="${K.furLine}" stroke-width="2.4"/>
    <rect x="${x - 24}" y="${y + 1}" width="48" height="6" rx="3" fill="#d88410" stroke="${K.furLine}" stroke-width="2"/>
    <circle cx="${x + 10}" cy="${y - 7}" r="6" fill="#fff6a0" stroke="${K.furLine}" stroke-width="2"/>
    <path d="M${x - 10} ${y - 13} Q${x - 4} ${y - 16} ${x + 2} ${y - 15}" stroke="#ffe08a" stroke-width="2" fill="none"/></g>`;
const paw = (x, y, rot = 0) => `<g transform="rotate(${rot} ${x} ${y})">
    <ellipse cx="${x}" cy="${y}" rx="11" ry="8" fill="${K.pink}" stroke="${K.furLine}" stroke-width="2"/>
    <path d="M${x + 6} ${y - 5} l7 -2 M${x + 8} ${y} l8 0 M${x + 6} ${y + 5} l7 2" stroke="#fff4e8" stroke-width="2.6" stroke-linecap="round"/></g>`;
const moleEyes = (x, y, dizzy) => dizzy
  ? `<path d="M${x - 3} ${y} a3 3 0 1 1 3 3 a2 2 0 1 1 -2 -2" stroke="${K.furLine}" stroke-width="1.6" fill="none"/>
     <path d="M${x + 9} ${y} a3 3 0 1 1 3 3 a2 2 0 1 1 -2 -2" stroke="${K.furLine}" stroke-width="1.6" fill="none"/>`
  : `<circle cx="${x}" cy="${y}" r="2.6" fill="#120804"/><circle cx="${x + 11}" cy="${y}" r="2.6" fill="#120804"/>
     <circle cx="${x + 0.8}" cy="${y - 0.9}" r="0.9" fill="#fff"/><circle cx="${x + 11.8}" cy="${y - 0.9}" r="0.9" fill="#fff"/>
     <path d="M${x - 4} ${y - 6} L${x + 3} ${y - 3} M${x + 15} ${y - 6} L${x + 8} ${y - 3}" stroke="${K.furLine}" stroke-width="2.2" stroke-linecap="round"/>`;
const snout = (x, y) => `<ellipse cx="${x}" cy="${y}" rx="12" ry="8" fill="${K.pink}" stroke="${K.furLine}" stroke-width="2"/>
    <circle cx="${x + 9}" cy="${y - 1}" r="5" fill="${K.pinkDark}" stroke="${K.furLine}" stroke-width="1.8"/>
    <path d="M${x - 4} ${y + 2} l-14 -3 M${x - 4} ${y + 4} l-14 3 M${x + 3} ${y + 5} q3 4 8 0" stroke="${K.furLine}" stroke-width="1.3" fill="none"/>`;
function mole(f) {
  const dizzy = f === 5;
  if (f === 2) {
    // Curled up into a ball for the roll (it spins in the game).
    return `<circle cx="56" cy="54" r="26" fill="url(#mf)" stroke="${K.furLine}" stroke-width="3"/>
      <path d="M38 54 Q44 36 60 38 Q74 42 70 56 Q66 66 54 62" stroke="${K.furLine}" stroke-width="2.2" fill="none"/>
      ${paw(70, 68, 30)}${paw(40, 72, 150)}${helmet(60, 34, 20)}`;
  }
  const squash = f === 4;
  const leap = f === 3;
  const by = squash ? 60 : leap ? 46 : 52;
  const ry = squash ? 20 : leap ? 28 : 26;
  const rx = squash ? 40 : 34;
  const step = f === 1 ? 5 : f === 0 ? -5 : 0;
  const feet = leap
    ? `<ellipse cx="40" cy="78" rx="8" ry="5" fill="${K.pink}" stroke="${K.furLine}" stroke-width="2"/><ellipse cx="60" cy="79" rx="8" ry="5" fill="${K.pink}" stroke="${K.furLine}" stroke-width="2"/>`
    : `<ellipse cx="${36 + step}" cy="79" rx="9" ry="5" fill="${K.pink}" stroke="${K.furLine}" stroke-width="2"/><ellipse cx="${62 - step}" cy="79" rx="9" ry="5" fill="${K.pink}" stroke="${K.furLine}" stroke-width="2"/>`;
  const paws = leap ? paw(72, 12, -60) + paw(92, 18, -40)
    : squash ? paw(96, 74, 10) + paw(22, 74, 170)
    : paw(88, 66 + step * 0.4, 0) + paw(26, 70 - step * 0.4, 180);
  const dust = squash ? `<g fill="#e8c8a0" opacity="0.85"><circle cx="8" cy="78" r="6"/><circle cx="18" cy="74" r="5"/><circle cx="104" cy="78" r="6"/><circle cx="94" cy="73" r="5"/></g>` : "";
  const stars = dizzy ? `<path d="M40 14 l2 5 5 1 -4 3 1 5 -4 -3 -4 3 1 -5 -4 -3 5 -1 Z M80 8 l2 5 5 1 -4 3 1 5 -4 -3 -4 3 1 -5 -4 -3 5 -1 Z" fill="#ffe04a" stroke="${K.furLine}" stroke-width="1"/>` : "";
  return `${dust}${feet}
    <path d="M${56 - rx} ${by + 6} q-8 2 -10 -4" stroke="${K.furLine}" stroke-width="3" fill="none"/>
    <ellipse cx="54" cy="${by}" rx="${rx}" ry="${ry}" fill="url(#mf)" stroke="${K.furLine}" stroke-width="3"/>
    <ellipse cx="60" cy="${by + 8}" rx="${rx * 0.5}" ry="${ry * 0.55}" fill="#c89a78"/>
    ${moleEyes(72, by - 10, dizzy)}${snout(88, by - 2)}${helmet(70, by - ry + 6, 6)}${paws}${stars}`;
}
for (let f = 0; f < 6; f++) save("mole_" + f, 112, 84, mole(f), moleDefs);

// ---------- Cave hazards: a falling rock and the mole's ground shockwave ----------
save("spr_rock", 24, 24,
  `<path d="M4 9 L9 3 L17 2 L22 8 L21 17 L14 22 L6 20 L2 14 Z" fill="url(#cst)" stroke="${K.mortar}" stroke-width="1.8" stroke-linejoin="round"/>
   <path d="M7 8 L11 5 M15 12 L18 16" stroke="${K.rockLight}" stroke-width="1.5"/>`, caveGrad);
save("spr_shockwave", 48, 26,
  `<path d="M2 26 Q8 4 24 2 Q40 4 46 26 Z" fill="#e8b878" opacity="0.85" stroke="#7a3a14" stroke-width="2"/>
   <path d="M10 26 Q14 12 24 10 Q34 12 38 26" fill="#fff0d0" opacity="0.7"/>
   <circle cx="8" cy="20" r="2" fill="#7a3a14"/><circle cx="40" cy="18" r="2.4" fill="#7a3a14"/><circle cx="24" cy="6" r="1.8" fill="#7a3a14"/>`);

// =====================================================================================
// ---------- Level 5, the dark hollow: torches, boulders, little moles, the cobra ----------
// =====================================================================================

// A soft round light (white in the middle, clear at the edge): cuts holes in the darkness.
save("spr_light", 128, 128, `<circle cx="64" cy="64" r="64" fill="url(#lg)"/>`,
  `<radialGradient id="lg"><stop offset="0" stop-color="#fff" stop-opacity="1"/><stop offset="0.45" stop-color="#fff" stop-opacity="0.75"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>`);

// A wall torch: an iron bracket, a wooden stick and a flickering flame (3 frames).
function torch(f) {
  const fl = [[0, 0, 1], [-2, 2, 0.92], [2, -1, 1.06]][f];
  const [dx, dy, k] = fl;
  const fx = 12 + dx, top = 2 + dy;
  return `<path d="M5 44 L19 44 L17 50 L7 50 Z" fill="#4a4a52" stroke="#1a1a1e" stroke-width="1.5"/>
    <path d="M12 44 L12 50" stroke="#1a1a1e" stroke-width="1.2"/>
    <rect x="9.5" y="22" width="5" height="24" rx="2" fill="#8a5426" stroke="#3a1c08" stroke-width="1.4"/>
    <path d="M8 21 L16 21 L15 27 L9 27 Z" fill="#c8a070" stroke="#3a1c08" stroke-width="1.3"/>
    <path d="M${fx} ${top} Q${fx + 8 * k} ${top + 9} ${fx + 6} ${top + 15} Q${fx + 4} ${top + 20} 12 21 Q${fx - 5} ${top + 20} ${fx - 6} ${top + 14} Q${fx - 7 * k} ${top + 8} ${fx} ${top} Z" fill="#ff8a1a" stroke="#a03a06" stroke-width="1.2"/>
    <path d="M${fx} ${top + 7} Q${fx + 4} ${top + 12} ${fx + 2} ${top + 16} Q12 ${top + 19} ${fx - 2} ${top + 16} Q${fx - 4} ${top + 12} ${fx} ${top + 7} Z" fill="#ffe25a"/>
    <circle cx="${fx - 1}" cy="${top + 15}" r="2" fill="#fffbe0"/>`;
}
for (let f = 0; f < 3; f++) save("torch_" + f, 24, 52, torch(f));

// A rolling boulder (it spins in the game).
save("spr_boulder", 40, 40,
  `<circle cx="20" cy="20" r="18" fill="url(#cst)" stroke="${K.mortar}" stroke-width="2.4"/>
   <path d="M8 14 L15 18 L13 26 M24 6 L22 14 L30 18 M26 28 L31 32" stroke="${K.mortar}" stroke-width="1.8" fill="none" stroke-linecap="round"/>
   <ellipse cx="13" cy="11" rx="5" ry="3" fill="${K.rockLight}" opacity="0.7" transform="rotate(-30 13 11)"/>
   <circle cx="27" cy="25" r="2.5" fill="${K.rockDark}"/>`, caveGrad);

// The dark tunnel the boulders roll out of.
save("spr_tunnel_mouth", 80, 76,
  `<path d="M2 76 L4 40 Q8 6 40 4 Q72 6 76 40 L78 76 Z" fill="${K.rock}" stroke="${K.mortar}" stroke-width="2.5"/>
   <path d="M12 76 L13 44 Q16 16 40 14 Q64 16 67 44 L68 76 Z" fill="#120602"/>
   <path d="M18 76 L19 48 Q22 26 40 24 Q58 26 61 48 L62 76 Z" fill="#000"/>
   <g fill="url(#cst)" stroke="${K.mortar}" stroke-width="1.5"><ellipse cx="10" cy="30" rx="7" ry="6"/><ellipse cx="26" cy="10" rx="8" ry="6"/><ellipse cx="52" cy="9" rx="8" ry="6"/><ellipse cx="70" cy="28" rx="7" ry="6"/><ellipse cx="6" cy="58" rx="5" ry="7"/><ellipse cx="74" cy="58" rx="5" ry="7"/></g>`, caveGrad);

// The little moles: pop out of the ground, scurry about, dig back in (frames: walk A, walk B,
// popping out, digging in, just the mound).
const mound = (rx = 16) => `<ellipse cx="20" cy="33" rx="${rx}" ry="5" fill="#7a4420" stroke="${K.furLine}" stroke-width="1.8"/>
    <ellipse cx="16" cy="31" rx="${rx * 0.4}" ry="2" fill="#a86a3a"/><circle cx="8" cy="33" r="2" fill="#5a3014"/><circle cx="30" cy="32" r="1.8" fill="#5a3014"/>`;
function kin(f) {
  if (f === 4) return mound(15) + `<ellipse cx="20" cy="31" rx="6" ry="2" fill="#2a1408"/>`;
  const smallPaw = (x, y, r) => `<g transform="rotate(${r} ${x} ${y})"><ellipse cx="${x}" cy="${y}" rx="4.5" ry="3.2" fill="${K.pink}" stroke="${K.furLine}" stroke-width="1.3"/>
      <path d="M${x + 3} ${y - 2} l3 -1 M${x + 3.5} ${y} l3.5 0 M${x + 3} ${y + 2} l3 1" stroke="#fff4e8" stroke-width="1.3" stroke-linecap="round"/></g>`;
  const face = (by) => `<circle cx="25" cy="${by - 4}" r="1.6" fill="#120804"/><circle cx="25.5" cy="${by - 4.6}" r="0.6" fill="#fff"/>
      <ellipse cx="32" cy="${by - 1}" rx="5.5" ry="4" fill="${K.pink}" stroke="${K.furLine}" stroke-width="1.3"/>
      <circle cx="36" cy="${by - 1.5}" r="2.2" fill="${K.pinkDark}"/>
      <path d="M29 ${by + 1} l-6 -1 M29 ${by + 2.5} l-6 1.5" stroke="${K.furLine}" stroke-width="0.8"/>`;
  if (f === 2 || f === 3) {
    // Half out of the ground (2) or half in (3), throwing dirt.
    const by = f === 2 ? 22 : 27;
    const dirt = f === 2
      ? `<g fill="#9a5a2a" stroke="${K.furLine}" stroke-width="0.8"><circle cx="5" cy="18" r="2.4"/><circle cx="36" cy="14" r="2"/><circle cx="10" cy="10" r="1.6"/><circle cx="31" cy="22" r="1.8"/></g>`
      : `<g fill="#9a5a2a" stroke="${K.furLine}" stroke-width="0.8"><circle cx="4" cy="24" r="2.6"/><circle cx="35" cy="22" r="2.2"/><circle cx="8" cy="16" r="1.8"/></g>`;
    return `<ellipse cx="20" cy="${by + 6}" rx="12" ry="10" fill="url(#mf)" stroke="${K.furLine}" stroke-width="2"/>
      ${face(by + 2)}${smallPaw(10, by + 7, 200)}${smallPaw(30, by + 7, -20)}${mound(17)}${dirt}`;
  }
  const step = f === 0 ? -2 : 2;
  return `<ellipse cx="${13 + step}" cy="34" rx="4" ry="2.5" fill="${K.pink}" stroke="${K.furLine}" stroke-width="1.2"/>
    <ellipse cx="${25 - step}" cy="34" rx="4" ry="2.5" fill="${K.pink}" stroke="${K.furLine}" stroke-width="1.2"/>
    <path d="M6 27 q-5 1 -5 -3" stroke="${K.furLine}" stroke-width="1.8" fill="none"/>
    <ellipse cx="19" cy="25" rx="14" ry="9.5" fill="url(#mf)" stroke="${K.furLine}" stroke-width="2"/>
    <ellipse cx="21" cy="29" rx="7" ry="4" fill="#c89a78"/>
    ${face(25)}${smallPaw(31, 31 + step * 0.5, 10)}`;
}
for (let f = 0; f < 5; f++) save("kin_" + f, 40, 36, kin(f), moleDefs);
// A mole hole in the floor (where little moles keep coming from) and a crack in the roof (bats).
save("spr_molehole", 40, 12,
  `<ellipse cx="20" cy="6" rx="17" ry="5" fill="#7a4420" stroke="${K.furLine}" stroke-width="1.6"/><ellipse cx="20" cy="6" rx="10" ry="3" fill="#1a0a02"/>`);
save("spr_crevice", 36, 16,
  `<path d="M0 0 L36 0 L30 4 L24 3 L20 14 L15 4 L8 6 Z" fill="#100602" stroke="${K.mortar}" stroke-width="1.4" stroke-linejoin="round"/>
   <circle cx="16" cy="5" r="1.2" fill="#ffb02a"/><circle cx="21" cy="5" r="1.2" fill="#ffb02a"/>`);

// ---------- Hissandra, the cobra queen ----------
// Frames: sway A, sway B (tongue out), tail raised, tail slam, rearing to spit, dizzy.
// 300 x 152, origin (110, 92): the coil sits on the floor, the tail slams far in front.
const CB = { scale: "#d8a640", light: "#f6d77e", band: "#5e3208", line: "#241002", belly: "#fff2c0", hood: "#c48a2c", hoodIn: "#f0c060", eye: "#ff3a2a" };
const cobraDefs = `<radialGradient id="ch" cx="0.4" cy="0.35" r="0.7"><stop offset="0" stop-color="${CB.light}"/><stop offset="1" stop-color="${CB.scale}"/></radialGradient>`;
const body = (d, w, bands = true) => `
  <path d="${d}" fill="none" stroke="${CB.line}" stroke-width="${w + 5}" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="${d}" fill="none" stroke="${CB.scale}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"/>
  ${bands ? `<path d="${d}" fill="none" stroke="${CB.band}" stroke-width="${w}" stroke-dasharray="5 13" stroke-linejoin="round" opacity="0.85"/>` : ""}
  <path d="${d}" fill="none" stroke="${CB.light}" stroke-width="${Math.max(2, w * 0.22)}" stroke-linecap="round" opacity="0.75" transform="translate(-1,-3)"/>`;
const hood = (cx, cy, k = 1) => `
  <path d="M${cx} ${cy - 28 * k} Q${cx + 26 * k} ${cy - 26 * k} ${cx + 28 * k} ${cy} Q${cx + 26 * k} ${cy + 26 * k} ${cx} ${cy + 32 * k} Q${cx - 26 * k} ${cy + 26 * k} ${cx - 28 * k} ${cy} Q${cx - 26 * k} ${cy - 26 * k} ${cx} ${cy - 28 * k} Z" fill="${CB.hood}" stroke="${CB.line}" stroke-width="3"/>
  <path d="M${cx} ${cy - 20 * k} Q${cx + 18 * k} ${cy - 18 * k} ${cx + 20 * k} ${cy} Q${cx + 18 * k} ${cy + 18 * k} ${cx} ${cy + 23 * k} Q${cx - 18 * k} ${cy + 18 * k} ${cx - 20 * k} ${cy} Q${cx - 18 * k} ${cy - 18 * k} ${cx} ${cy - 20 * k} Z" fill="${CB.hoodIn}"/>
  <g fill="none" stroke="${CB.band}" stroke-width="3"><circle cx="${cx - 11 * k}" cy="${cy}" r="${6 * k}"/><circle cx="${cx + 11 * k}" cy="${cy}" r="${6 * k}"/><path d="M${cx - 6 * k} ${cy + 4 * k} Q${cx} ${cy + 9 * k} ${cx + 6 * k} ${cy + 4 * k}"/></g>
  <circle cx="${cx - 11 * k}" cy="${cy}" r="${2.2 * k}" fill="${CB.band}"/><circle cx="${cx + 11 * k}" cy="${cy}" r="${2.2 * k}" fill="${CB.band}"/>`;
function cobraHead(cx, cy, o = {}) {
  const eye = o.dizzy
    ? `<path d="M${cx + 2} ${cy - 5} a3 3 0 1 1 3 3 a2 2 0 1 1 -2 -2" stroke="${CB.line}" stroke-width="1.6" fill="none"/>`
    : `<ellipse cx="${cx + 5}" cy="${cy - 5}" rx="4.5" ry="4" fill="${CB.eye}" stroke="${CB.line}" stroke-width="1.5"/>
       <ellipse cx="${cx + 6}" cy="${cy - 5}" rx="1.1" ry="3.2" fill="#120400"/>
       <path d="M${cx - 2} ${cy - 11} L${cx + 11} ${cy - 8}" stroke="${CB.line}" stroke-width="2.6" stroke-linecap="round"/>`;
  const tongue = o.tongue ? `<path d="M${cx + 24} ${cy + 3} l10 0 l5 -4 M${cx + 34} ${cy + 3} l5 4" stroke="#e02040" stroke-width="2" fill="none" stroke-linecap="round"/>` : "";
  if (o.open) {
    // Jaws wide open: the venom is coming.
    return `<path d="M${cx - 18} ${cy + 4} Q${cx} ${cy + 22} ${cx + 22} ${cy + 16} L${cx + 20} ${cy + 10} Q${cx} ${cy + 12} ${cx - 10} ${cy + 2} Z" fill="${CB.belly}" stroke="${CB.line}" stroke-width="2.4"/>
      <path d="M${cx - 12} ${cy + 2} Q${cx + 4} ${cy + 12} ${cx + 20} ${cy + 10} Q${cx + 12} ${cy + 2} ${cx - 2} ${cy} Z" fill="#c8304a"/>
      <path d="M${cx - 20} ${cy + 4} Q${cx - 20} ${cy - 12} ${cx} ${cy - 15} Q${cx + 20} ${cy - 16} ${cx + 27} ${cy - 6} Q${cx + 26} ${cy} ${cx + 18} ${cy + 1} Q${cx} ${cy + 1} ${cx - 20} ${cy + 4} Z" fill="url(#ch)" stroke="${CB.line}" stroke-width="2.6"/>
      <path d="M${cx + 14} ${cy + 1} l2 7 l2 -7 M${cx + 4} ${cy + 1} l1.6 5 l1.6 -5" fill="#fff" stroke="${CB.line}" stroke-width="0.8"/>
      ${eye}<circle cx="${cx + 22}" cy="${cy - 7}" r="1.3" fill="${CB.line}"/>`;
  }
  return `<path d="M${cx - 20} ${cy + 2} Q${cx - 19} ${cy - 13} ${cx} ${cy - 14} Q${cx + 20} ${cy - 13} ${cx + 26} ${cy - 2} Q${cx + 26} ${cy + 5} ${cx + 16} ${cy + 7} L${cx - 14} ${cy + 9} Q${cx - 20} ${cy + 7} ${cx - 20} ${cy + 2} Z" fill="url(#ch)" stroke="${CB.line}" stroke-width="2.6"/>
    <path d="M${cx - 12} ${cy + 6} Q${cx + 4} ${cy + 3} ${cx + 22} ${cy + 3}" stroke="${CB.line}" stroke-width="1.6" fill="none"/>
    ${eye}<circle cx="${cx + 21}" cy="${cy - 4}" r="1.3" fill="${CB.line}"/>${tongue}`;
}
function cobra(f) {
  const coil = body("M68 126 Q68 110 110 110 Q152 110 152 126 Q152 140 110 138 Q68 138 68 126", 24) +
               body("M80 112 Q84 98 110 98 Q136 98 140 110", 22);
  let tail, neck, head, hd, extra = "";
  const s = f === 1 ? 4 : f === 0 ? -3 : 0;
  if (f === 2) {
    tail = body("M72 122 Q30 112 32 62 Q36 22 78 12", 15) + body("M78 12 Q98 6 108 18", 8, false);
    extra = `<path d="M18 40 q-8 10 -4 22 M10 30 q-10 14 -6 30" stroke="#fff0c0" stroke-width="2" fill="none" opacity="0.7"/>`;
    hd = [-8, 0];
  } else if (f === 3) {
    tail = body("M146 140 Q190 148 232 142", 15) + body("M232 142 Q262 137 288 142", 8, false);
    extra = `<g fill="#e8c8a0" opacity="0.9" stroke="#7a3a14" stroke-width="1.2"><circle cx="250" cy="138" r="7"/><circle cx="268" cy="134" r="8"/><circle cx="286" cy="138" r="7"/><circle cx="236" cy="142" r="5"/></g>
      <path d="M250 122 l-4 -10 M268 118 l0 -12 M286 122 l4 -10" stroke="#fff0c0" stroke-width="2.4" stroke-linecap="round"/>`;
    hd = [8, 4];
  } else {
    tail = body("M72 138 Q52 146 36 141", 15) + body("M36 141 Q22 137 16 126", 8, false);
    hd = [s, 0];
  }
  const [dx, dy] = hd;
  if (f === 4) {
    neck = body(`M138 112 Q158 80 132 58 Q114 42 128 22`, 20);
    return tail + coil + hood(124, 40, 1.22) + neck + cobraHead(144, 12, { open: true }) +
      `<g fill="#8cff3a" stroke="#1e5a06" stroke-width="1.2"><circle cx="176" cy="22" r="3.5"/><circle cx="186" cy="16" r="2.4"/><circle cx="170" cy="32" r="2"/></g>`;
  }
  if (f === 5) {
    neck = body(`M138 112 Q164 98 156 78 Q148 64 162 60`, 20);
    return tail + coil + hood(150, 76, 0.85) + neck + cobraHead(172, 64, { dizzy: true }) +
      `<path d="M140 30 l2 5 5 1 -4 3 1 5 -4 -3 -4 3 1 -5 -4 -3 5 -1 Z M184 22 l2 5 5 1 -4 3 1 5 -4 -3 -4 3 1 -5 -4 -3 5 -1 Z" fill="#ffe04a" stroke="${CB.line}" stroke-width="1"/>`;
  }
  neck = body(`M138 112 Q152 86 ${126 + dx} 70 Q${108 + dx} 58 ${120 + dx} ${42 + dy}`, 20);
  head = cobraHead(132 + dx, 32 + dy, { tongue: f === 1 });
  return extra + tail + coil + hood(118 + dx, 50 + dy) + neck + head;
}
for (let f = 0; f < 6; f++) save("cobra_" + f, 300, 152, cobra(f), cobraDefs);

// Her venom: a glob that flies in an arc, and the puddle it leaves on the floor.
save("spr_venom", 20, 22,
  `<path d="M10 2 Q17 9 16.5 14 A6.5 6.5 0 1 1 3.5 14 Q3 9 10 2 Z" fill="#8cff3a" stroke="#1e5a06" stroke-width="1.8"/>
   <ellipse cx="7.5" cy="13" rx="2" ry="3" fill="#e8ffc0" opacity="0.85"/>`);
save("spr_puddle", 52, 14,
  `<path d="M3 10 Q4 4 14 4 Q20 1 28 3 Q40 1 48 6 Q52 10 46 12 L8 12 Q2 12 3 10 Z" fill="#7aea2a" stroke="#1e5a06" stroke-width="1.6"/>
   <ellipse cx="18" cy="6" rx="6" ry="1.6" fill="#d8ffa0" opacity="0.8"/>
   <circle cx="34" cy="5" r="2.4" fill="#b8ff6a" stroke="#1e5a06" stroke-width="1"/><circle cx="42" cy="7" r="1.6" fill="#b8ff6a" stroke="#1e5a06" stroke-width="0.8"/>`);

// =====================================================================================
// ---------- Level 6, the bone pit: purple-brown rock, skeletons ----------
// =====================================================================================
// The cave tiles recoloured from orange-brown to purple-brown, with fossils in the rock.
const KP = {
  [K.rock]: "#7c5468", [K.rockLight]: "#bc90a8", [K.rockDark]: "#422438", [K.mortar]: "#1e0c1a", [K.deep]: "#2e1628",
  [K.crust]: "#a47896", [K.crustLight]: "#e2c4d6", [K.crustDark]: "#6a3c5e", [K.crustLine]: "#220c1c",
  "#e8b080": "#c8a0c0", "#7a3a14": "#4a2244", "#3a1806": "#200c1c", "#1e0c02": "#12060f", "#fff0c0": "#f4e0f0",
  "#fff0d0": "#f4e4f2",
};
const recolor = (s) => Object.entries(KP).reduce((t, [a, b]) => t.split(a).join(b), s);
const fossil = `<g stroke="#2a1424" stroke-width="1" fill="#d8ccb0" opacity="0.85">
    <path d="M6 22 L20 14 M5 20 a2 2 0 1 0 2 3 M19 12 a2 2 0 1 1 2 3" stroke-width="2.6" stroke="#d8ccb0" fill="none"/>
    <circle cx="25" cy="25" r="3.2"/><circle cx="24" cy="25" r="0.9" fill="#2a1424"/></g>`;
const boneTiles = caveTiles.map(recolor);
boneTiles[3] += fossil;
save("spr_tiles_bone", 32 * boneTiles.length, 32,
  boneTiles.map((t, i) => `<g transform="translate(${i * 32},0)" clip-path="url(#cell)">${t}</g>`).join(""),
  stoneGrad + recolor(caveGrad) + `<clipPath id="cell"><rect x="0" y="0" width="32" height="32"/></clipPath>`);

// Floor decorations: violet crystals (they glow) and little piles of bones.
save("spr_crystal_violet", 24, 24,
  `<path d="M4 24 L6 12 L9 8 L12 24 Z" fill="#b46aff" stroke="#2a0a40" stroke-width="1.3"/>
   <path d="M9 24 L11 6 L14 1 L17 7 L17 24 Z" fill="#dcb0ff" stroke="#2a0a40" stroke-width="1.3"/>
   <path d="M15 24 L18 12 L21 15 L21 24 Z" fill="#8a3ae0" stroke="#2a0a40" stroke-width="1.3"/>
   <path d="M12 8 L13 18" stroke="#f6e8ff" stroke-width="1.6" opacity="0.9"/>`);
const B = { bone: "#efe4c8", shade: "#c9b892", line: "#2a1824", glow: "#d070ff" };
const bone = (d, w) => `<path d="${d}" fill="none" stroke="${B.line}" stroke-width="${w + 3}" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="${d}" fill="none" stroke="${B.bone}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"/>`;
const glowEye = (x, y, r = 2.6) => `<circle cx="${x}" cy="${y}" r="${r * 2.2}" fill="${B.glow}" opacity="0.35"/><circle cx="${x}" cy="${y}" r="${r}" fill="#f4c8ff"/>`;
save("spr_bones", 34, 20,
  bone("M4 17 L22 12", 3.5) + bone("M10 9 L28 17", 3.5) +
  `<path d="M14 18 Q12 6 20 5 Q28 5 27 14 L25 18 Z" fill="${B.bone}" stroke="${B.line}" stroke-width="1.4"/>
   <circle cx="18" cy="11" r="2.2" fill="${B.line}"/><circle cx="23.5" cy="11" r="2.2" fill="${B.line}"/>
   <path d="M18 17 v-2 M21 17 v-2 M24 17 v-2" stroke="${B.line}" stroke-width="1"/>`);

// ---------- Little skeletons with swords (frames: walk A, walk B, sword up, slash) ----------
// 76 x 52, origin (26, 34): feet at the bottom, the sword reaches far ahead when it slashes.
function skel(f) {
  const step = f === 0 ? -4 : f === 1 ? 4 : 0;
  const legs = bone(`M24 38 L${22 + step} 50`, 3.4) + bone(`M28 38 L${30 - step} 50`, 3.4) +
    `<path d="M${18 + step} 50 h6 M${28 - step} 50 h6" stroke="${B.line}" stroke-width="2.6" stroke-linecap="round"/>`;
  const ribs = `<g>${[25, 29, 33].map((y) => bone(`M19 ${y} Q26 ${y - 3} 33 ${y}`, 2.2)).join("")}</g>`;
  const spine = bone("M26 22 L26 39", 3.2) + `<path d="M20 38 Q26 35 32 38 L30 42 L22 42 Z" fill="${B.bone}" stroke="${B.line}" stroke-width="1.4"/>`;
  const skull = `<path d="M17 15 Q16 3 27 3 Q38 4 37 15 Q36 21 32 22 L22 22 Q17 21 17 15 Z" fill="${B.bone}" stroke="${B.line}" stroke-width="1.8"/>
    <path d="M17 9 Q27 0 37 9 L38 11 L16 11 Z" fill="#7a6a78" stroke="${B.line}" stroke-width="1.6"/>
    <circle cx="25" cy="14" r="3.4" fill="${B.line}"/><circle cx="33" cy="14" r="3" fill="${B.line}"/>
    ${glowEye(25.5, 14, 1.4)}${glowEye(33, 14, 1.3)}
    <path d="M23 22 v-3 M26 22 v-3 M29 22 v-3 M32 22 v-3" stroke="${B.line}" stroke-width="1"/>`;
  const blade = (x1, y1, x2, y2) => `<path d="M${x1} ${y1} L${x2} ${y2}" stroke="${B.line}" stroke-width="5.2" stroke-linecap="round"/>
    <path d="M${x1} ${y1} L${x2} ${y2}" stroke="#d6dbe6" stroke-width="3" stroke-linecap="round"/>`;
  const hilt = (x, y, rot) => `<g transform="rotate(${rot} ${x} ${y})"><rect x="${x - 1.6}" y="${y - 6}" width="3.2" height="12" rx="1" fill="#8a5a2a" stroke="${B.line}" stroke-width="1"/></g>`;
  let arms, sword, extra = "";
  if (f === 2) {
    // Sword raised high behind the head: the slash is coming.
    arms = bone("M24 24 L18 30", 2.4) + bone("M28 24 L22 12 L18 6", 2.4);
    sword = blade(16, 4, 4, -2 + 6) + hilt(17, 5, 60);
    sword = blade(17, 5, 2, 22) + hilt(17, 5, 30);
  } else if (f === 3) {
    // The slash: arm straight out, blade far ahead, a swoosh.
    arms = bone("M24 24 L18 30", 2.4) + bone("M28 24 L38 26 L44 26", 2.4);
    sword = blade(46, 26, 74, 26) + hilt(45, 26, 90);
    extra = `<path d="M44 8 Q72 10 74 24" stroke="#f4e8ff" stroke-width="3" fill="none" opacity="0.7" stroke-linecap="round"/>
      <path d="M48 14 Q66 15 68 23" stroke="#f4e8ff" stroke-width="2" fill="none" opacity="0.5" stroke-linecap="round"/>`;
  } else {
    arms = bone("M24 24 L18 31", 2.4) + bone(`M28 24 L36 ${30 + step * 0.3} L40 ${30 + step * 0.3}`, 2.4);
    sword = blade(42, 28 + step * 0.3, 52, 12 + step * 0.3) + hilt(41, 30 + step * 0.3, 32);
  }
  return extra + (f === 2 ? sword : "") + legs + spine + ribs + skull + arms + (f === 2 ? "" : sword);
}
for (let f = 0; f < 4; f++) save("skel_" + f, 76, 52, skel(f));

// ---------- Skeleton birds (frames: wings up, wings down, diving) ----------
// 56 x 40, origin (26, 20). The bird faces right.
function bonebird(f) {
  const skull = (x, y, rot) => `<g transform="rotate(${rot} ${x} ${y})">
    <path d="M${x - 7} ${y} Q${x - 6} ${y - 8} ${x + 1} ${y - 8} Q${x + 7} ${y - 7} ${x + 8} ${y - 3} L${x + 22} ${y + 1} L${x + 7} ${y + 4} Q${x - 4} ${y + 6} ${x - 7} ${y} Z" fill="${B.bone}" stroke="${B.line}" stroke-width="1.6" stroke-linejoin="round"/>
    <circle cx="${x + 1}" cy="${y - 2}" r="3" fill="${B.line}"/>${glowEye(x + 1.5, y - 2, 1.4)}</g>`;
  const body = bone("M10 22 L16 21", 2.6) + bone("M4 25 L10 22 M6 28 L10 22", 1.8) +
    `<ellipse cx="22" cy="21" rx="8" ry="6" fill="none" stroke="${B.line}" stroke-width="3.6"/><ellipse cx="22" cy="21" rx="8" ry="6" fill="none" stroke="${B.bone}" stroke-width="1.8"/>
     <path d="M17 17 v8 M21 15.5 v11 M25 16 v10" stroke="${B.bone}" stroke-width="1.4"/>` + bone("M29 19 Q32 15 34 14", 2.4);
  const legs = bone("M20 26 L18 33 L15 35 M18 33 L20 36", 1.6);
  if (f === 2) {
    // Wings folded back, beak first: the dive.
    return bone("M22 18 L10 10 L2 12", 2.6) + bone("M10 10 L4 6", 1.8) + body + legs + skull(38, 16, 35);
  }
  const up = f === 0;
  const wing = up
    ? bone("M22 18 L18 6 L8 1", 2.8) + bone("M18 6 L12 4 M8 1 L2 2 M8 1 L4 6", 1.6)
    : bone("M22 20 L16 30 L6 37", 2.8) + bone("M16 30 L10 31 M6 37 L1 35 M6 37 L4 32", 1.6);
  return wing + body + legs + skull(38, 13, 0);
}
for (let f = 0; f < 3; f++) save("bonebird_" + f, 56, 40, bonebird(f));

// ---------- Rex Bonejaw, the dinosaur skeleton ----------
// Frames: walk A, walk B, crouch (before a long jump), leap, tail whip, roar.
// 280 x 160, origin (140, 110): feet on the floor at the bottom, facing right.
function dino(f) {
  const crouch = f === 2, leap = f === 3, whip = f === 4, roar = f === 5;
  const dy = crouch ? 16 : leap ? -6 : whip ? 6 : 0;
  const hip = [118, 86 + dy];
  // Legs: hip -> knee -> ankle -> toes; the back leg is darker and drawn first.
  const legPose = (front) => {
    if (leap) return front ? [[142, 108], [152, 126], [172, 124]] : [[132, 112], [138, 132], [158, 130]];
    if (crouch) return front ? [[150, 124], [128, 148], [154, 156]] : [[134, 126], [110, 148], [134, 156]];
    const s = (f === 1 ? 1 : -1) * (front ? 1 : -1);
    return [[128 + s * 12, 118], [118 + s * 14, 146], [142 + s * 14, 156]];
  };
  const leg = (front) => {
    const [k, a, t] = legPose(front);
    const g = bone(`M${hip[0]} ${hip[1]} L${k[0]} ${k[1]}`, 11) + bone(`M${k[0]} ${k[1]} L${a[0]} ${a[1]}`, 8) + bone(`M${a[0]} ${a[1]} L${t[0]} ${t[1]}`, 6) +
      `<path d="M${t[0]} ${t[1]} l7 -2 M${t[0] - 2} ${t[1]} l6 3" stroke="${B.line}" stroke-width="3" stroke-linecap="round"/>`;
    return front ? g : `<g opacity="0.75">${g}</g>`;
  };
  // The tail: swaying behind, or lashing low and straight in the tail whip.
  const tailD = whip ? `M${hip[0]} ${hip[1] - 2} Q80 ${110} 40 ${112} Q18 ${113} 2 ${106}`
    : leap ? `M${hip[0]} ${hip[1] - 4} Q80 ${66} 44 ${60} Q22 56 6 46`
    : `M${hip[0]} ${hip[1] - 4} Q80 ${72 + dy} 48 ${76 + dy} Q24 ${80 + dy} 6 ${72 + dy}`;
  const tail = bone(tailD, 10) + `<path d="${tailD}" fill="none" stroke="${B.line}" stroke-width="10" stroke-dasharray="2 9" opacity="0.55"/>`;
  const whipLines = whip ? `<g stroke="#f0e0ff" stroke-width="3" fill="none" opacity="0.65" stroke-linecap="round">
      <path d="M20 84 Q8 96 6 120"/><path d="M44 88 Q30 100 30 124"/><path d="M70 92 Q58 104 58 126"/></g>
      <g fill="#c8a0c0" opacity="0.8"><circle cx="16" cy="150" r="6"/><circle cx="40" cy="154" r="5"/><circle cx="64" cy="152" r="5"/></g>` : "";
  // Back, neck, ribs and the little arms.
  const lean = whip ? 8 : roar ? -8 : 0;
  const back = `M${hip[0]} ${hip[1] - 6} Q150 ${62 + dy + lean * 0.5} 186 ${58 + dy + lean}`;
  const neck = `M186 ${58 + dy + lean} Q200 ${50 + dy + lean} 206 ${46 + dy + lean}`;
  let ribs = "";
  for (let i = 0; i < 5; i++) {
    const x = 134 + i * 11;
    const y = 70 + dy - i * 2 + lean * (i / 5);
    ribs += bone(`M${x} ${y} Q${x + 12} ${y + 22} ${x + 2} ${y + 40 - i * 3}`, 4.5);
  }
  const pelvis = `<path d="M100 ${hip[1] - 10} Q118 ${hip[1] - 22} 136 ${hip[1] - 10} L128 ${hip[1] + 8} L106 ${hip[1] + 8} Z" fill="${B.bone}" stroke="${B.line}" stroke-width="2.4"/>
    <circle cx="118" cy="${hip[1] - 2}" r="5" fill="${B.line}"/>`;
  const arms = bone(`M184 ${84 + dy + lean} L194 ${96 + dy + lean} L201 ${93 + dy + lean}`, 4);
  // The skull: jaw shut, or open wide in the roar.
  const hx = 0, hy = dy + lean + (roar ? -10 : 0);
  const jawRot = roar ? 26 : crouch ? 6 : 0;
  const skull = `<g transform="translate(${hx} ${hy})">
    <g transform="rotate(${jawRot} 208 56)">
      <path d="M206 56 L266 54 Q262 68 236 70 Q214 70 206 62 Z" fill="${B.shade}" stroke="${B.line}" stroke-width="2.6"/>
      <path d="M214 56 l3 -6 l3 6 M226 56 l3 -6 l3 6 M238 56 l3 -6 l3 6 M250 55 l3 -6 l3 6" fill="#fff" stroke="${B.line}" stroke-width="1"/>
    </g>
    <path d="M200 42 Q204 22 232 24 Q262 26 272 44 L270 54 L206 57 Q198 52 200 42 Z" fill="${B.bone}" stroke="${B.line}" stroke-width="2.8"/>
    <path d="M212 56 l3 7 l3 -7 M224 56 l3 7 l3 -7 M236 56 l3 7 l3 -7 M248 55 l3 7 l3 -7 M260 54 l3 6 l3 -6" fill="#fff" stroke="${B.line}" stroke-width="1"/>
    <path d="M208 30 Q216 22 230 24" stroke="${B.shade}" stroke-width="3" fill="none"/>
    <ellipse cx="222" cy="38" rx="8" ry="7" fill="${B.line}"/>${glowEye(223, 38, 3)}
    <ellipse cx="258" cy="36" rx="3.5" ry="2.5" fill="${B.line}"/>
    <path d="M238 30 L244 42" stroke="${B.line}" stroke-width="1.6"/></g>`;
  const dust = crouch ? `<g fill="#c8a0c0" opacity="0.8"><circle cx="104" cy="154" r="7"/><circle cx="168" cy="154" r="7"/></g>` : "";
  return whipLines + leg(false) + tail + pelvis + ribs + bone(back, 10) + bone(neck, 8) + arms + leg(true) + skull + dust;
}
for (let f = 0; f < 6; f++) save("dino_" + f, 280, 160, dino(f));

// =====================================================================================
// ---------- Level 7, the sunken grotto: sand, blue-grey rock, water ----------
// =====================================================================================
const KS = {
  [K.rock]: "#5e7c8c", [K.rockLight]: "#a2c6d2", [K.rockDark]: "#2e4654", [K.mortar]: "#122028", [K.deep]: "#1a2c36",
  [K.crust]: "#e4c884", [K.crustLight]: "#fff2c4", [K.crustDark]: "#b8964e", [K.crustLine]: "#4a3410",
  "#e8b080": "#b8d0d8", "#7a3a14": "#2e4654", "#3a1806": "#102028", "#1e0c02": "#0a161c", "#fff0c0": "#fff8e0",
  "#fff0d0": "#f0fbff",
};
const recolorSea = (s) => Object.entries(KS).reduce((t, [a, b]) => t.split(a).join(b), s);
const sandTiles = caveTiles.map(recolorSea);
// Sea urchins instead of stone spikes.
sandTiles[9] = `<g stroke="#140a24" stroke-width="1.6">${[6, 16, 26].map((x) => `<path d="M${x} 32 L${x} 14 M${x} 32 L${x - 8} 18 M${x} 32 L${x + 8} 18 M${x} 32 L${x - 10} 26 M${x} 32 L${x + 10} 26" />`).join("")}</g>
  ${[6, 16, 26].map((x) => `<ellipse cx="${x}" cy="29" rx="6" ry="5" fill="#3a2060" stroke="#140a24" stroke-width="1.4"/><circle cx="${x - 2}" cy="27" r="1.5" fill="#a080e0"/>`).join("")}`;
save("spr_tiles_sand", 32 * sandTiles.length, 32,
  sandTiles.map((t, i) => `<g transform="translate(${i * 32},0)" clip-path="url(#cell)">${t}</g>`).join(""),
  stoneGrad + recolorSea(caveGrad) + `<clipPath id="cell"><rect x="0" y="0" width="32" height="32"/></clipPath>`);
save("spr_shell", 20, 14,
  `<path d="M2 13 Q2 3 10 2 Q18 3 18 13 Z" fill="#f4b8a8" stroke="#6a3030" stroke-width="1.4"/>
   <path d="M10 13 L10 3 M6 13 L5 5 M14 13 L15 5" stroke="#c87868" stroke-width="1.2"/><rect x="7" y="11" width="6" height="3" rx="1" fill="#e89888" stroke="#6a3030" stroke-width="1"/>`);
save("spr_weed", 18, 34,
  `<path d="M5 34 Q1 24 6 16 Q11 8 6 1" stroke="#1e6a52" stroke-width="5" fill="none" stroke-linecap="round"/>
   <path d="M5 34 Q1 24 6 16 Q11 8 6 1" stroke="#3aa880" stroke-width="2.6" fill="none" stroke-linecap="round"/>
   <path d="M11 34 Q16 26 12 19 Q9 13 13 8" stroke="#1e6a52" stroke-width="4.4" fill="none" stroke-linecap="round"/>
   <path d="M11 34 Q16 26 12 19 Q9 13 13 8" stroke="#52c494" stroke-width="2.2" fill="none" stroke-linecap="round"/>`);

// ---------- Piranhas (frames: leaping, biting, just the fin above the water) ----------
// 40 x 32, origin (20, 16), facing right.
function piranha(f) {
  if (f === 2) return `<path d="M12 18 Q20 4 28 18 Z" fill="#c03040" stroke="#3a0a14" stroke-width="1.8"/>
    <path d="M6 19 Q20 15 34 19" stroke="#bfefff" stroke-width="2" fill="none" opacity="0.8"/>`;
  const open = f === 1;
  const jaw = open
    ? `<path d="M26 18 L38 24 L24 24 Z" fill="#7a1420" stroke="#3a0a14" stroke-width="1.4"/><path d="M28 19 l2 3 l2 -3 M31 21 l2 3 l2 -3" fill="#fff" stroke="#3a0a14" stroke-width="0.7"/>`
    : "";
  return `<path d="M8 16 L1 8 L2 24 Z" fill="#8a2030" stroke="#3a0a14" stroke-width="1.6" stroke-linejoin="round"/>
    <path d="M14 8 Q18 1 24 6" fill="#8a2030" stroke="#3a0a14" stroke-width="1.6"/>
    <path d="M7 16 Q10 5 24 5 Q36 7 38 ${open ? 14 : 17} L24 ${open ? 18 : 19} Q32 ${open ? 18 : 21} 36 21 Q30 27 20 27 Q10 27 7 16 Z" fill="#c43c4c" stroke="#3a0a14" stroke-width="2"/>
    <path d="M10 18 Q18 25 30 22" fill="#f08a5a" opacity="0.85"/>
    ${jaw}
    <circle cx="28" cy="11" r="3.2" fill="#fff4c0" stroke="#3a0a14" stroke-width="1.2"/><circle cx="29" cy="11" r="1.4" fill="#140406"/>
    <path d="M24 7 L31 9" stroke="#3a0a14" stroke-width="1.8" stroke-linecap="round"/>
    ${open ? "" : `<path d="M27 19 l2 3 l2 -3 M31 19 l1.6 2.6 l1.6 -2.6" fill="#fff" stroke="#3a0a14" stroke-width="0.7"/>`}`;
}
for (let f = 0; f < 3; f++) save("piranha_" + f, 40, 32, piranha(f));

// ---------- The banknote the crab throws like a boomerang ----------
save("spr_banknote", 36, 20,
  `<rect x="1.5" y="1.5" width="33" height="17" rx="2" fill="#8ed08a" stroke="#1e4a1c" stroke-width="1.6"/>
   <rect x="4" y="4" width="28" height="12" rx="1" fill="none" stroke="#3a8a3a" stroke-width="1"/>
   <circle cx="18" cy="10" r="4.6" fill="#d8f4c8" stroke="#1e4a1c" stroke-width="1.2"/>
   <path d="M15 11 q3 -5 6 0 M14 9 l-2 -2 M22 9 l2 -2" stroke="#c03030" stroke-width="1.3" fill="none"/>
   <path d="M6 7 h4 M6 10 h3 M26 10 h4 M27 13 h3" stroke="#1e4a1c" stroke-width="1.2"/>`);

// ---------- Baron Clawbucks, the giant red crab ----------
// Frames: idle A, idle B, claw up with a banknote, throw, claw snap, claws up, claws smash, dizzy.
// 300 x 180, origin (150, 138): legs on the floor at the bottom; the big claw is on the right.
const CR = { red: "#e0402e", light: "#ff8a5a", dark: "#8a1c14", line: "#3a0a06", belly: "#ffd0a0" };
const crabDefs = `<radialGradient id="cs" cx="0.45" cy="0.35" r="0.7"><stop offset="0" stop-color="${CR.light}"/><stop offset="0.6" stop-color="${CR.red}"/><stop offset="1" stop-color="${CR.dark}"/></radialGradient>`;
function crabClaw(x, y, rot, open, big) {
  const k = big ? 1.25 : 1;
  const gap = open ? 16 : 3;
  return `<g transform="translate(${x} ${y}) rotate(${rot}) scale(${k})">
    <path d="M-6 0 Q10 -24 34 -${12 + gap / 2} Q40 -8 32 -4 Q20 -6 14 0 Z" fill="url(#cs)" stroke="${CR.line}" stroke-width="2.4" stroke-linejoin="round"/>
    <path d="M-6 0 Q10 ${18} 30 ${8 + gap / 2} Q36 4 28 2 Q18 4 14 0 Z" fill="url(#cs)" stroke="${CR.line}" stroke-width="2.4" stroke-linejoin="round"/>
    <path d="M20 -10 l3 3 M24 -9 l3 3 M20 6 l3 -3 M24 5 l3 -3" stroke="${CR.line}" stroke-width="1.4"/>
    <ellipse cx="-4" cy="0" rx="14" ry="12" fill="url(#cs)" stroke="${CR.line}" stroke-width="2.4"/>
    <ellipse cx="-8" cy="-4" rx="5" ry="3" fill="${CR.light}" opacity="0.7"/></g>`;
}
const crabArm = (x1, y1, x2, y2) => `<path d="M${x1} ${y1} L${x2} ${y2}" stroke="${CR.line}" stroke-width="13" stroke-linecap="round"/><path d="M${x1} ${y1} L${x2} ${y2}" stroke="${CR.red}" stroke-width="9" stroke-linecap="round"/>`;
function crab(f) {
  const step = f === 1 ? 4 : 0;
  const squash = f === 6 ? 8 : 0;
  const cy = 86 + squash;
  // Legs: four a side, jointed.
  let legs = "";
  for (let i = 0; i < 4; i++) {
    const s = (i % 2 ? step : -step);
    const lx = 96 - i * 10, rx = 164 + i * 10;
    legs += `<path d="M${lx} ${cy + 10} L${lx - 26 - i * 6} ${cy + 2 + s} L${lx - 34 - i * 8} 148" stroke="${CR.line}" stroke-width="8" fill="none" stroke-linejoin="round" stroke-linecap="round"/>
      <path d="M${lx} ${cy + 10} L${lx - 26 - i * 6} ${cy + 2 + s} L${lx - 34 - i * 8} 148" stroke="${CR.dark}" stroke-width="4.5" fill="none" stroke-linejoin="round" stroke-linecap="round"/>
      <path d="M${rx} ${cy + 10} L${rx + 26 + i * 6} ${cy + 2 - s} L${rx + 34 + i * 8} 148" stroke="${CR.line}" stroke-width="8" fill="none" stroke-linejoin="round" stroke-linecap="round"/>
      <path d="M${rx} ${cy + 10} L${rx + 26 + i * 6} ${cy + 2 - s} L${rx + 34 + i * 8} 148" stroke="${CR.dark}" stroke-width="4.5" fill="none" stroke-linejoin="round" stroke-linecap="round"/>`;
  }
  const shell = `<path d="M70 ${cy} Q74 ${cy - 46} 130 ${cy - 50} Q186 ${cy - 46} 190 ${cy} Q186 ${cy + 26} 130 ${cy + 28} Q74 ${cy + 26} 70 ${cy} Z" fill="url(#cs)" stroke="${CR.line}" stroke-width="3"/>
    <path d="M84 ${cy + 8} Q130 ${cy + 26} 176 ${cy + 8}" stroke="${CR.dark}" stroke-width="2.4" fill="none"/>
    <path d="M90 ${cy - 26} Q130 ${cy - 44} 170 ${cy - 26}" stroke="${CR.light}" stroke-width="4" fill="none" opacity="0.7"/>
    <g fill="${CR.dark}"><circle cx="100" cy="${cy - 12}" r="3"/><circle cx="160" cy="${cy - 12}" r="3"/><circle cx="130" cy="${cy - 24}" r="3.4"/><circle cx="116" cy="${cy + 6}" r="2.4"/><circle cx="144" cy="${cy + 6}" r="2.4"/></g>`;
  const dizzy = f === 7;
  const eye = (x) => `<path d="M${x} ${cy - 44} L${x} ${cy - 66}" stroke="${CR.line}" stroke-width="7" stroke-linecap="round"/><path d="M${x} ${cy - 44} L${x} ${cy - 66}" stroke="${CR.red}" stroke-width="4" stroke-linecap="round"/>
    <circle cx="${x}" cy="${cy - 70}" r="9" fill="#fffbe8" stroke="${CR.line}" stroke-width="2.2"/>
    ${dizzy ? `<path d="M${x - 4} ${cy - 70} a4 4 0 1 1 4 4 a2.6 2.6 0 1 1 -2.6 -2.6" stroke="${CR.line}" stroke-width="1.6" fill="none"/>` : `<circle cx="${x + 3}" cy="${cy - 69}" r="4" fill="#140404"/><circle cx="${x + 4}" cy="${cy - 71}" r="1.3" fill="#fff"/>`}`;
  const brow = dizzy ? "" : `<path d="M108 ${cy - 82} L124 ${cy - 76} M152 ${cy - 82} L136 ${cy - 76}" stroke="${CR.line}" stroke-width="4" stroke-linecap="round"/>`;
  const mouth = `<path d="M118 ${cy - 6} Q130 ${cy + 2} 142 ${cy - 6}" stroke="${CR.line}" stroke-width="2.6" fill="${CR.dark}"/>
    <path d="M122 ${cy - 4} v4 M130 ${cy - 2} v4 M138 ${cy - 4} v4" stroke="#fff" stroke-width="1.6"/>`;
  // Claws: the small one on the left, the big one on the right.
  let arms = "", note = "", fx = "";
  if (f === 2) {
    arms = crabArm(80, cy - 4, 60, cy - 30) + crabClaw(56, cy - 36, -120, false, false) + crabArm(182, cy - 8, 196, cy - 58) + crabClaw(198, cy - 66, -70, true, true);
    note = `<g transform="translate(212 ${cy - 102}) rotate(-20)"><rect x="-17" y="-9" width="34" height="18" rx="2" fill="#8ed08a" stroke="#1e4a1c" stroke-width="1.6"/><circle cx="0" cy="0" r="4.4" fill="#d8f4c8" stroke="#1e4a1c" stroke-width="1"/></g>`;
  } else if (f === 3) {
    arms = crabArm(80, cy - 4, 60, cy - 26) + crabClaw(56, cy - 32, -130, false, false) + crabArm(182, cy - 8, 214, cy - 30) + crabClaw(222, cy - 34, -20, true, true);
    fx = `<path d="M232 ${cy - 70} Q256 ${cy - 50} 250 ${cy - 20}" stroke="#ffffff" stroke-width="3" fill="none" opacity="0.6"/>`;
  } else if (f === 4) {
    // The snap: the big claw thrust out far ahead, pincers clacking shut.
    arms = crabArm(80, cy - 4, 62, cy - 22) + crabClaw(58, cy - 28, -140, true, false) + crabArm(182, cy, 222, cy + 4) + crabClaw(232, cy + 2, 0, false, true);
    fx = `<path d="M252 ${cy - 22} l6 -8 M256 ${cy + 2} l8 0 M252 ${cy + 24} l6 8" stroke="#ffffff" stroke-width="3" stroke-linecap="round"/>`;
  } else if (f === 5) {
    arms = crabArm(80, cy - 6, 62, cy - 56) + crabClaw(60, cy - 66, -100, true, true) + crabArm(180, cy - 6, 198, cy - 56) + crabClaw(200, cy - 66, -80, true, true);
  } else if (f === 6) {
    arms = crabArm(80, cy, 50, cy + 30) + crabClaw(40, cy + 36, 160, false, true) + crabArm(180, cy, 210, cy + 30) + crabClaw(220, cy + 36, 20, false, true);
    fx = `<g fill="#e8d4a0" opacity="0.9"><circle cx="20" cy="140" r="8"/><circle cx="44" cy="146" r="6"/><circle cx="216" cy="146" r="6"/><circle cx="240" cy="140" r="8"/></g>`;
  } else {
    const b = dizzy ? 10 : step * 0.6;
    arms = crabArm(80, cy - 2, 62, cy - 18 + b) + crabClaw(56, cy - 22 + b, -150, f === 1, false) + crabArm(182, cy - 4, 202, cy - 22 - b) + crabClaw(210, cy - 28 - b, -30, f === 0, true);
  }
  const stars = dizzy ? `<path d="M100 10 l2 5 5 1 -4 3 1 5 -4 -3 -4 3 1 -5 -4 -3 5 -1 Z M160 6 l2 5 5 1 -4 3 1 5 -4 -3 -4 3 1 -5 -4 -3 5 -1 Z" fill="#ffe04a" stroke="${CR.line}" stroke-width="1"/>` : "";
  // Drawn on a 260 x 150 grid, placed with room around it for the raised and thrust claws.
  return `<g transform="translate(20 30)">${legs + eye(116) + eye(144) + shell + brow + mouth + arms + note + fx + stars}</g>`;
}
for (let f = 0; f < 8; f++) save("crab_" + f, 300, 180, crab(f), crabDefs);

// =====================================================================================
// ---------- Level 8, the deep: octopus, jellyfish, the jellyfish queen, a sunken ship ----------
// =====================================================================================
// Glowing sea anemone (a light on the sea floor) and coral.
save("spr_anemone", 32, 30,
  `${[4, 9, 14, 19, 24, 28].map((x, i) => `<path d="M16 28 Q${x} ${16 - (i % 2) * 4} ${x + (i < 3 ? -2 : 2)} ${4 + (i % 3) * 3}" stroke="#ff6ad8" stroke-width="3.4" fill="none" stroke-linecap="round"/>
     <circle cx="${x + (i < 3 ? -2 : 2)}" cy="${4 + (i % 3) * 3}" r="2.6" fill="#fff0fc"/>`).join("")}
   <ellipse cx="16" cy="27" rx="9" ry="4" fill="#a02a8a" stroke="#3a0a30" stroke-width="1.4"/>`);
save("spr_coral", 34, 30,
  `<path d="M17 30 L17 18 L9 10 L9 3 M17 18 L25 9 L25 2 M17 22 L28 16 M13 14 L5 13" stroke="#3a0c14" stroke-width="7" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
   <path d="M17 30 L17 18 L9 10 L9 3 M17 18 L25 9 L25 2 M17 22 L28 16 M13 14 L5 13" stroke="#ff7a5a" stroke-width="4.4" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
   <g fill="#ffd0a0"><circle cx="9" cy="3" r="1.6"/><circle cx="25" cy="2" r="1.6"/><circle cx="28" cy="16" r="1.4"/><circle cx="5" cy="13" r="1.4"/></g>`);

// ---------- The octopus (frames: idle A, idle B, puffed up to squirt ink) ----------
// 60 x 56, origin (30, 24). It faces right (its eyes look that way).
function octo(f) {
  const puff = f === 2;
  const k = puff ? 1.15 : 1;
  let legs = "";
  for (let i = 0; i < 6; i++) {
    const x = 12 + i * 7.2;
    const sway = (f === 1 ? 1 : -1) * ((i % 2) ? 4 : -4);
    legs += `<path d="M${x} 32 Q${x + sway} 44 ${x - sway * 0.6} 54" stroke="#3a0c2a" stroke-width="6.6" fill="none" stroke-linecap="round"/>
      <path d="M${x} 32 Q${x + sway} 44 ${x - sway * 0.6} 54" stroke="#c4407e" stroke-width="4" fill="none" stroke-linecap="round"/>`;
  }
  return `${legs}
    <ellipse cx="30" cy="${22 - (puff ? 2 : 0)}" rx="${17 * k}" ry="${17 * k}" fill="#d85a94" stroke="#3a0c2a" stroke-width="2.4"/>
    <ellipse cx="25" cy="13" rx="6" ry="4" fill="#f4a0c8" opacity="0.8"/>
    <circle cx="20" cy="18" r="1.6" fill="#f4a0c8"/><circle cx="38" cy="12" r="1.8" fill="#f4a0c8"/>
    <ellipse cx="36" cy="25" rx="5" ry="6" fill="#fff6e0" stroke="#3a0c2a" stroke-width="1.6"/><circle cx="38" cy="26" r="2.6" fill="#140410"/>
    <ellipse cx="25" cy="25" rx="4.4" ry="5.4" fill="#fff6e0" stroke="#3a0c2a" stroke-width="1.6"/><circle cx="27" cy="26" r="2.3" fill="#140410"/>
    <path d="M21 18 L29 21 M41 17 L34 20" stroke="#3a0c2a" stroke-width="2" stroke-linecap="round"/>
    ${puff ? `<ellipse cx="46" cy="33" rx="5" ry="4" fill="#7a1a50" stroke="#3a0c2a" stroke-width="1.6"/><circle cx="52" cy="33" r="3" fill="#2a1030"/>` : `<path d="M28 33 Q32 35 36 33" stroke="#3a0c2a" stroke-width="1.6" fill="none"/>`}`;
}
for (let f = 0; f < 3; f++) save("octo_" + f, 60, 56, octo(f));
save("spr_ink", 24, 24,
  `<path d="M12 2 Q20 4 21 11 Q23 19 14 22 Q5 23 3 15 Q1 6 12 2 Z" fill="#2a1438" stroke="#0a0410" stroke-width="1.6"/>
   <ellipse cx="9" cy="9" rx="3" ry="2" fill="#6a4a8a" opacity="0.8"/>`);

// ---------- Jellyfish (frames: pulse A, pulse B, electrified) ----------
// 44 x 60, origin (22, 18).
function jelly(f) {
  if (f === 3) return jelly(0).split("#8ac8ff").join("#f6e8a0").split("#2a5a9a").join("#a08020");   // charging: yellowing, no sparks yet
  const zap = f === 2, squeeze = f === 1;
  const w = squeeze ? 15 : 18, h = squeeze ? 15 : 13;
  let tent = "";
  for (let i = 0; i < 5; i++) {
    const x = 10 + i * 6;
    const s = (squeeze ? 2 : -2) * ((i % 2) ? 1 : -1);
    tent += `<path d="M${x} 20 Q${x + s} 34 ${x - s} 44 Q${x + s} 52 ${x} 58" stroke="${zap ? "#fff6a0" : "#9ad8ff"}" stroke-width="2.2" fill="none" opacity="0.9"/>`;
  }
  const bolts = zap ? `<g stroke="#fff27a" stroke-width="2.2" fill="none" stroke-linecap="round">
      <path d="M2 8 L7 12 L3 16 L9 20"/><path d="M42 8 L37 12 L41 16 L35 20"/><path d="M22 -2 L20 3 L24 5 L21 9" transform="translate(0 2)"/></g>` : "";
  return `${tent}
    <path d="M${22 - w} 20 Q${22 - w} ${20 - h * 1.5} 22 ${20 - h * 1.5} Q${22 + w} ${20 - h * 1.5} ${22 + w} 20 Q${22 + w * 0.5} 23 22 21 Q${22 - w * 0.5} 23 ${22 - w} 20 Z"
      fill="${zap ? "#fff0a0" : "#8ac8ff"}" fill-opacity="0.8" stroke="${zap ? "#c08a10" : "#2a5a9a"}" stroke-width="1.8"/>
    <ellipse cx="17" cy="${20 - h}" rx="4" ry="2.4" fill="#ffffff" opacity="0.7"/>
    <circle cx="18" cy="15" r="1.6" fill="#16264a"/><circle cx="26" cy="15" r="1.6" fill="#16264a"/>${bolts}`;
}
for (let f = 0; f < 4; f++) save("jelly_" + f, 44, 60, jelly(f));
save("spr_spark", 22, 22,
  `<circle cx="11" cy="11" r="9" fill="#fff27a" opacity="0.45"/>
   <path d="M11 1 L13 8 L20 6 L14 11 L21 15 L13 14 L11 21 L9 14 L1 15 L8 11 L2 6 L9 8 Z" fill="#fff8c0" stroke="#c08a10" stroke-width="1.2" stroke-linejoin="round"/>`);

// ---------- Queen Voltella, the giant jellyfish ----------
// Frames: drifting, pulse, charging, zap, diving, hurt. 260 x 340, origin (130, 108): the bell.
function queen(f) {
  const zap = f === 3, charge = f === 2, dive = f === 4, hurt = f === 5, pulse = f === 1;
  const bw = dive ? 74 : pulse ? 82 : 92;
  const bh = dive ? 82 : pulse ? 66 : 70;
  const bell = zap || charge ? "#fff0a0" : "#c49aff";
  const rim = zap || charge ? "#c08a10" : "#4a2a8a";
  let tent = "";
  for (let i = 0; i < 9; i++) {
    const x = 130 - 72 + i * 18;
    const s = (pulse ? 10 : -10) * ((i % 2) ? 1 : -1);
    const len = dive ? 196 : 180 + (i % 3) * 12;
    tent += `<path d="M${x} 104 Q${x + s} ${140} ${x - s} ${170} Q${x + s} ${200} ${x + (dive ? 0 : -s * 0.5)} ${104 + len}" stroke="${rim}" stroke-width="7" fill="none" stroke-linecap="round" opacity="0.8"/>
      <path d="M${x} 104 Q${x + s} ${140} ${x - s} ${170} Q${x + s} ${200} ${x + (dive ? 0 : -s * 0.5)} ${104 + len}" stroke="${zap ? "#fff6a0" : "#e8c8ff"}" stroke-width="3.6" fill="none" stroke-linecap="round"/>`;
  }
  // Frilly mouth-arms in the middle.
  const arms = `<path d="M112 100 Q100 150 118 190 Q104 220 122 250" stroke="#ff8ad8" stroke-width="9" fill="none" stroke-linecap="round" opacity="0.85"/>
    <path d="M148 100 Q160 150 142 190 Q156 220 138 250" stroke="#ff8ad8" stroke-width="9" fill="none" stroke-linecap="round" opacity="0.85"/>`;
  const glow = (zap || charge) ? `<ellipse cx="130" cy="70" rx="${bw + 26}" ry="${bh + 20}" fill="#fff27a" opacity="${zap ? 0.35 : 0.2}"/>` : "";
  const bolts = zap ? `<g stroke="#fff27a" stroke-width="4" fill="none" stroke-linecap="round" stroke-linejoin="round">
      <path d="M22 40 L40 58 L26 70 L46 88"/><path d="M238 40 L220 58 L234 70 L214 88"/><path d="M130 -6 L122 10 L136 16 L126 30" transform="translate(0 4)"/>
      <path d="M40 120 L58 116 L52 134 L72 130"/><path d="M220 120 L202 116 L208 134 L188 130"/></g>` : "";
  const sparks = charge ? `<g fill="#fff8c0">${[[40, 30], [220, 36], [70, 120], [196, 124], [130, 6]].map(([x, y]) => `<circle cx="${x}" cy="${y}" r="3"/>`).join("")}</g>` : "";
  const eyes = hurt
    ? `<path d="M100 60 l12 12 M112 60 l-12 12 M148 60 l12 12 M160 60 l-12 12" stroke="#2a0a40" stroke-width="4" stroke-linecap="round"/>`
    : `<ellipse cx="106" cy="66" rx="9" ry="11" fill="#fffaf0" stroke="#2a0a40" stroke-width="2.4"/><circle cx="108" cy="68" r="4.6" fill="#1a0630"/>
       <ellipse cx="154" cy="66" rx="9" ry="11" fill="#fffaf0" stroke="#2a0a40" stroke-width="2.4"/><circle cx="152" cy="68" r="4.6" fill="#1a0630"/>
       <path d="M92 50 L114 56 M168 50 L146 56" stroke="#2a0a40" stroke-width="4" stroke-linecap="round"/>`;
  const mouth = hurt ? `<path d="M118 92 Q130 84 142 92" stroke="#2a0a40" stroke-width="3" fill="none"/>`
    : `<path d="M116 86 Q130 98 144 86 Z" fill="#7a1a5a" stroke="#2a0a40" stroke-width="2.4"/><path d="M122 88 l2 4 l2 -4 M134 88 l2 4 l2 -4" fill="#fff" stroke="none"/>`;
  const crown = `<g transform="translate(0 ${-bh + 70})"><path d="M108 4 L112 -14 L120 -2 L130 -20 L140 -2 L148 -14 L152 4 Z" fill="#ffb84a" stroke="#6a3a06" stroke-width="2.2" stroke-linejoin="round"/>
    <circle cx="130" cy="-8" r="3.4" fill="#ff4a8a"/><circle cx="116" cy="-2" r="2.2" fill="#6af0ff"/><circle cx="144" cy="-2" r="2.2" fill="#6af0ff"/></g>`;
  return `${glow}${tent}${arms}
    <path d="M${130 - bw} 104 Q${130 - bw} ${104 - bh * 1.45} 130 ${104 - bh * 1.45} Q${130 + bw} ${104 - bh * 1.45} ${130 + bw} 104
      Q${130 + bw * 0.75} 114 ${130 + bw * 0.5} 106 Q${130 + bw * 0.25} 116 130 106 Q${130 - bw * 0.25} 116 ${130 - bw * 0.5} 106 Q${130 - bw * 0.75} 114 ${130 - bw} 104 Z"
      fill="${bell}" fill-opacity="0.88" stroke="${rim}" stroke-width="3.4"/>
    <ellipse cx="${130 - bw * 0.45}" cy="${104 - bh * 1.05}" rx="${bw * 0.22}" ry="${bh * 0.16}" fill="#ffffff" opacity="0.6"/>
    ${crown}${eyes}${mouth}${bolts}${sparks}`;
}
for (let f = 0; f < 6; f++) save("queen_" + f, 260, 340, `<g transform="translate(0 40)">${queen(f)}</g>`);

// ---------- The sunken ship: the bow of a huge wreck, sunk in the sand ----------
// 980 x 600, origin (0, 600). Only the front shows; the rest is beyond the level's end.
function wreck() {
  const plank = "#4e3c30", plankD = "#33261e", plankL = "#6a5644", rust = "#8a5a30", algae = "#3e6a48";
  // Hull: the bow at the left, rising to a high forecastle, running off to the right.
  const hull = `M60 600 L70 470 Q90 380 150 330 L210 300 L980 286 L980 600 Z`;
  let planks = "";
  for (let y = 320; y < 600; y += 22) planks += `<path d="M${y < 380 ? 160 - (y - 320) * 0.6 : 72} ${y} L980 ${y - 8}" stroke="${plankD}" stroke-width="2.4"/>`;
  let ribs = "";
  for (let x = 260; x < 980; x += 120) ribs += `<path d="M${x} 296 L${x + 6} 600" stroke="${plankD}" stroke-width="5" opacity="0.6"/>`;
  let ports = "";
  for (let x = 420; x < 980; x += 92) ports += `<circle cx="${x}" cy="380" r="17" fill="#1a1612" stroke="${rust}" stroke-width="6"/><circle cx="${x - 4}" cy="376" r="6" fill="#3a6a7a" opacity="0.7"/>`;
  let barn = "";
  for (let i = 0; i < 40; i++) {
    const x = 90 + ((i * 97) % 880), y = 430 + ((i * 53) % 160);
    barn += `<circle cx="${x}" cy="${y}" r="${3 + (i % 3)}" fill="#c8c0a8" stroke="#4a4438" stroke-width="1.2"/>`;
  }
  let weed = "";
  for (let i = 0; i < 14; i++) {
    const x = 100 + i * 64 + ((i * 29) % 30);
    weed += `<path d="M${x} 600 Q${x - 12} ${540} ${x + 4} ${500 - (i % 3) * 20} Q${x + 14} ${470} ${x} ${440 - (i % 4) * 16}" stroke="${algae}" stroke-width="6" fill="none" stroke-linecap="round"/>`;
  }
  // The big hole in the hull (the way in) and broken planks round it.
  const hole = `<path d="M250 600 L244 520 L262 470 L292 452 L330 462 L352 500 L360 548 L366 600 Z" fill="#0a0806" stroke="${plankD}" stroke-width="5"/>
    <path d="M244 520 L226 506 M262 470 L250 446 M330 462 L346 440 M352 500 L376 494" stroke="${plankL}" stroke-width="7" stroke-linecap="round"/>`;
  // Deck rail, the broken bowsprit, the masts and a torn sail.
  const deck = `<path d="M150 330 L210 300 L980 286" stroke="${plankL}" stroke-width="8" fill="none"/>
    ${[230, 300, 370, 440, 510, 580, 650, 720, 790, 860, 930].map((x) => `<path d="M${x} ${300 - (x - 230) * 0.02} l0 -26" stroke="${plankL}" stroke-width="5"/>`).join("")}
    <path d="M200 276 L980 262" stroke="${plankL}" stroke-width="6"/>`;
  const bowsprit = `<path d="M160 318 L10 236" stroke="${plankD}" stroke-width="16" stroke-linecap="round"/><path d="M160 318 L10 236" stroke="${plank}" stroke-width="10" stroke-linecap="round"/>
    <path d="M14 238 L160 300" stroke="#8a8070" stroke-width="2" opacity="0.7"/>`;
  const mast = (x, top, broken) => `<rect x="${x - 11}" y="${top}" width="22" height="${290 - top}" fill="${plank}" stroke="${plankD}" stroke-width="3"/>
    ${broken ? `<path d="M${x - 11} ${top} L${x - 4} ${top - 22} L${x + 3} ${top - 6} L${x + 11} ${top - 18} L${x + 11} ${top}" fill="${plank}" stroke="${plankD}" stroke-width="3"/>` : ""}
    <rect x="${x - 70}" y="${top + 60}" width="140" height="12" rx="4" fill="${plank}" stroke="${plankD}" stroke-width="3" transform="rotate(-8 ${x} ${top + 66})"/>`;
  const sail = `<path d="M560 110 L700 98 L690 170 L650 150 L640 210 L600 180 L572 230 Z" fill="#c8bca0" opacity="0.65" stroke="#7a705a" stroke-width="2.4"/>
    <path d="M590 120 L610 200 M640 112 L650 150" stroke="#7a705a" stroke-width="1.6" opacity="0.7"/>`;
  const chain = `<path d="M120 380 Q110 470 140 600" stroke="#5a5048" stroke-width="5" fill="none" stroke-dasharray="8 4"/>`;
  return `${mast(330, 40, true)}${mast(640, -40, false)}${sail}${bowsprit}
    <path d="${hull}" fill="${plank}" stroke="${plankD}" stroke-width="5"/>${planks}${ribs}
    <path d="M70 470 Q90 380 150 330" stroke="${plankL}" stroke-width="6" fill="none"/>
    ${deck}${ports}${hole}${barn}${weed}${chain}
    <path d="M60 600 L70 470 Q90 380 150 330 L210 300 L980 286 L980 600 Z" fill="${algae}" opacity="0.18"/>`;
}
save("spr_wreck", 980, 600, wreck());

// =====================================================================================
// ---------- Level 9, inside the shipwreck: wood, lanterns, pirates ----------
// =====================================================================================
const W = { plank: "#7a5030", light: "#a8743e", dark: "#4a2c16", line: "#24140a", deck: "#c08a4a", deckL: "#e0aa66", iron: "#5a5a64" };
const woodWall = (seed) => {
  let s = `<rect width="32" height="32" fill="${W.plank}"/>`;
  for (let x = 0; x < 32; x += 8) s += `<rect x="${x}" y="0" width="8" height="32" fill="${(x / 8 + seed) % 2 ? W.plank : "#6e4628"}"/><path d="M${x} 0 V32" stroke="${W.line}" stroke-width="1.2"/>`;
  s += `<path d="M${2 + seed * 8} ${10 + seed * 6} q2 -3 4 0 q-2 3 -4 0" fill="${W.dark}"/>`;
  if (seed) s += `<circle cx="4" cy="4" r="1.2" fill="${W.iron}"/><circle cx="20" cy="28" r="1.2" fill="${W.iron}"/>`;
  return s;
};
const deckTop = (left, right) => `<rect x="0" y="0" width="32" height="9" fill="${W.deck}"/><path d="M0 9 H32" stroke="${W.line}" stroke-width="2"/>
  <path d="M0 1 H32" stroke="${W.deckL}" stroke-width="2"/><path d="M11 0 V9 M27 0 V9" stroke="${W.line}" stroke-width="1"/>
  <circle cx="5" cy="5" r="1" fill="${W.iron}"/><circle cx="21" cy="5" r="1" fill="${W.iron}"/>
  ${left ? `<rect x="0" y="0" width="4" height="32" fill="${W.dark}"/>` : ""}${right ? `<rect x="28" y="0" width="4" height="32" fill="${W.dark}"/>` : ""}`;
const shipTiles = [
  "",
  woodWall(0) + deckTop(false, false),
  woodWall(0),
  woodWall(1),
  woodWall(1) + deckTop(true, false),
  woodWall(0) + deckTop(false, true),
  woodWall(1) + `<rect x="0" y="20" width="32" height="12" fill="${W.dark}"/><path d="M0 20 H32" stroke="${W.line}" stroke-width="2"/><rect x="0" y="30" width="32" height="2" fill="#000" opacity="0.4"/>`,
  `<rect x="0" y="3" width="32" height="9" rx="2" fill="${W.light}" stroke="${W.line}" stroke-width="1.5"/><path d="M2 7.5 H30" stroke="${W.dark}" stroke-width="1"/>
   <path d="M6 12 q2 6 0 12 M26 12 q-2 6 0 12" stroke="#c8b080" stroke-width="2" fill="none"/>`,
  `<rect x="1" y="1" width="30" height="30" rx="2" fill="#9a6a38" stroke="${W.line}" stroke-width="2"/><path d="M3 3 L29 29 M29 3 L3 29" stroke="${W.dark}" stroke-width="3"/>
   <rect x="1" y="1" width="30" height="30" rx="2" fill="none" stroke="${W.dark}" stroke-width="3"/><path d="M12 2 L16 10 L13 16 L18 24" stroke="${W.line}" stroke-width="1.6" fill="none"/>`,
  `<rect x="0" y="26" width="32" height="6" fill="${W.dark}"/>${[4, 12, 20, 28].map((x) => `<path d="M${x - 3} 27 L${x} 12 L${x + 3} 27 Z" fill="#9aa0aa" stroke="#2a2a30" stroke-width="1.2"/>`).join("")}`,
  woodWall(0) + deckTop(true, true),
];
save("spr_tiles_ship", 32 * shipTiles.length, 32,
  shipTiles.map((t, i) => `<g transform="translate(${i * 32},0)" clip-path="url(#cell)">${t}</g>`).join(""),
  `<clipPath id="cell"><rect x="0" y="0" width="32" height="32"/></clipPath>`);

// Inside the hull: ribs and dim portholes far back, beams and ropes above, cargo in front.
let sfar = `<rect width="1024" height="260" fill="#3a2414"/>`;
for (let x = 0; x < 1024; x += 16) sfar += `<path d="M${x} 0 V260" stroke="#2a180c" stroke-width="2"/>`;
for (let x = 64; x < 1024; x += 128) sfar += `<path d="M${x - 20} 260 Q${x - 26} 120 ${x} 30 Q${x + 26} 120 ${x + 20} 260 Z" fill="#4a2e18" stroke="#1e1006" stroke-width="3"/>
  <circle cx="${x + 64}" cy="110" r="16" fill="#2e5a4a" stroke="#6a4a2a" stroke-width="5"/><circle cx="${x + 60}" cy="105" r="5" fill="#7ac0a0" opacity="0.6"/>`;
save("spr_bg_ship_far", 1024, 260, sfar);
let stop = `<rect width="1024" height="26" fill="#2a180c"/>`;
for (let x = 0; x < 1024; x += 256) stop += `<rect x="${x}" y="20" width="256" height="20" fill="#4a2e18" stroke="#1e1006" stroke-width="3"/>`;
for (let i = 0; i < 12; i++) {
  const x = 40 + i * 86;
  stop += `<path d="M${x} 40 Q${x + 18} ${70 + (i % 3) * 20} ${x + 40} 40" stroke="#8a7a5a" stroke-width="3" fill="none"/>`;
  if (i % 3 === 0) stop += `<path d="M${x + 60} 40 V${90 + (i % 2) * 20}" stroke="#8a7a5a" stroke-width="3"/><circle cx="${x + 60}" cy="${92 + (i % 2) * 20}" r="5" fill="none" stroke="#8a7a5a" stroke-width="3"/>`;
}
save("spr_bg_ship_top", 1024, 130, stop);
let snear = "";
for (let i = 0; i < 10; i++) {
  const x = 30 + i * 104;
  if (i % 3 === 0) snear += `<rect x="${x}" y="130" width="64" height="70" fill="#2e1c0e"/><path d="M${x} 130 L${x + 64} 200 M${x + 64} 130 L${x} 200" stroke="#1e1006" stroke-width="5"/>`;
  else if (i % 3 === 1) snear += `<ellipse cx="${x + 26}" cy="160" rx="26" ry="40" fill="#34200f"/><path d="M${x} 140 H${x + 52} M${x} 180 H${x + 52}" stroke="#1e1006" stroke-width="5"/>`;
  else snear += `<rect x="${x}" y="164" width="70" height="36" rx="10" fill="#2a1a0c"/><rect x="${x + 50}" y="150" width="56" height="16" rx="6" fill="#222226" transform="rotate(-10 ${x + 60} 158)"/>`;
}
save("spr_bg_ship_near", 1024, 200, snear);

// Cargo and decorations: barrels, piles of gold, hanging ropes, lanterns (they light the dark).
save("spr_barrel", 28, 32,
  `<path d="M4 2 Q1 16 4 30 L24 30 Q27 16 24 2 Z" fill="#8a5a2c" stroke="${W.line}" stroke-width="1.8"/>
   <path d="M3 8 H25 M3 24 H25" stroke="${W.iron}" stroke-width="3"/><path d="M10 3 V29 M18 3 V29" stroke="${W.dark}" stroke-width="1"/>`);
save("spr_coins", 30, 16,
  `<path d="M2 15 Q6 4 15 3 Q24 4 28 15 Z" fill="#e8b828" stroke="#6a4a06" stroke-width="1.4"/>
   ${[[8, 11], [14, 8], [20, 11], [12, 13], [18, 5]].map(([x, y]) => `<ellipse cx="${x}" cy="${y}" rx="3.4" ry="2" fill="#ffe27a" stroke="#8a6206" stroke-width="0.8"/>`).join("")}
   <path d="M22 4 l2 -3 l1 3" stroke="#fff6c0" stroke-width="1.2" fill="none"/>`);
save("spr_rope", 12, 46,
  `<path d="M6 0 Q9 12 6 24 Q3 34 6 42" stroke="#8a7a5a" stroke-width="3.4" fill="none"/><circle cx="6" cy="42" r="3" fill="#8a7a5a"/>
   <path d="M4 8 l4 2 M4 18 l4 2 M3 28 l4 2" stroke="#5a4a32" stroke-width="1"/>`);
save("spr_lantern", 24, 40,
  `<path d="M12 0 V8" stroke="${W.iron}" stroke-width="2"/><path d="M6 8 H18 L16 12 H8 Z" fill="${W.iron}" stroke="#222" stroke-width="1"/>
   <rect x="6" y="12" width="12" height="18" rx="2" fill="#ffd27a" stroke="#3a2a10" stroke-width="1.6" opacity="0.95"/>
   <path d="M12 26 Q8 21 12 16 Q16 21 12 26 Z" fill="#ff8a1a"/><path d="M9 12 V30 M15 12 V30" stroke="#3a2a10" stroke-width="1"/>
   <path d="M5 30 H19 L17 34 H7 Z" fill="${W.iron}" stroke="#222" stroke-width="1"/>`);

// ---------- Pirate skeletons: a red bandana, an eye patch, a cutlass ----------
function pskel(f) {
  let s = skel(f);
  // The helmet becomes a red bandana with a knot; the right eye gets a patch.
  s = s.replace(`<path d="M17 9 Q27 0 37 9 L38 11 L16 11 Z" fill="#7a6a78" stroke="${B.line}" stroke-width="1.6"/>`,
    `<path d="M16 11 Q16 1 27 1 Q38 1 38 11 Z" fill="#c8303a" stroke="${B.line}" stroke-width="1.6"/>
     <circle cx="21" cy="5" r="1.2" fill="#fff"/><circle cx="31" cy="4" r="1.2" fill="#fff"/><circle cx="26" cy="8" r="1.2" fill="#fff"/>
     <path d="M16 9 L9 6 L11 12 Z" fill="#c8303a" stroke="${B.line}" stroke-width="1.2"/>`);
  s += `<ellipse cx="33" cy="14" rx="3.8" ry="3.4" fill="#111"/><path d="M17 11 L37 15" stroke="#111" stroke-width="1.2"/>`;
  return s.split("#d6dbe6").join("#e8ecf4").split("#8a5a2a").join("#e0b030");
}
for (let f = 0; f < 4; f++) save("pskel_" + f, 76, 52, pskel(f));

// ---------- Captain Octavius, the octopus pirate: eight arms, eight swords ----------
// Frames: idle A, idle B, wind-up (swords drawn back), stab (three swords thrust far ahead),
// low sweep (swords along the floor both sides), high slash (swords at head height both
// sides), hurt. 860 x 340, origin (430, 210); floor at the bottom (y 330).
function octopirate(f, bodyOnly = false) {
  const P = { body: "#b84a6a", light: "#e07a96", dark: "#5a1a30", line: "#2a0814" };
  const cx = 280, hy = 150;
  // Each arm: base on the body -> hand, then a sword pointing on along the arm.
  const arm = (bx, by, hx, hy2, sx, sy, sway = 0) => {
    const mx = (bx + hx) / 2 + sway, my = (by + hy2) / 2 + 26;
    const d = `M${bx} ${by} Q${mx} ${my} ${hx} ${hy2}`;
    const len = Math.hypot(sx - hx, sy - hy2) || 1;
    const ux = (sx - hx) / len, uy = (sy - hy2) / len;
    return `<path d="${d}" stroke="${P.line}" stroke-width="15" fill="none" stroke-linecap="round"/>
      <path d="${d}" stroke="${P.body}" stroke-width="10.5" fill="none" stroke-linecap="round"/>
      <path d="M${hx - uy * 7} ${hy2 + ux * 7} L${hx + uy * 7} ${hy2 - ux * 7}" stroke="#e0b030" stroke-width="5" stroke-linecap="round"/>
      <path d="M${hx} ${hy2} L${sx} ${sy}" stroke="#2a2a30" stroke-width="7" stroke-linecap="round"/>
      <path d="M${hx} ${hy2} L${sx} ${sy}" stroke="#e8ecf4" stroke-width="4" stroke-linecap="round"/>
      <path d="M${hx + ux * 6 - uy * 2} ${hy2 + uy * 6 + ux * 2} L${sx - ux * 4 - uy * 2} ${sy - uy * 4 + ux * 2}" stroke="#ffffff" stroke-width="1.4" opacity="0.8"/>`;
  };
  // Bases round the lower body, left to right.
  const bases = [[220, 200], [236, 214], [254, 222], [272, 226], [288, 226], [306, 222], [324, 214], [340, 200]];
  let pose;
  const sw = f === 1 ? 6 : -6;
  if (f === 3) {
    // Stab: the three right arms thrust their swords far ahead; the rest hold back.
    pose = [[160, 150, 110, 120], [170, 230, 120, 250], [200, 300, 160, 325], [240, 310, 210, 330],
            [330, 160, 548, 130], [340, 220, 552, 205], [350, 280, 550, 285], [370, 300, 420, 326]];
  } else if (f === 4) {
    // Low sweep: swords flat along the floor on both sides.
    pose = [[120, 300, 24, 318], [170, 315, 70, 326], [210, 318, 130, 328], [250, 320, 200, 330],
            [310, 320, 360, 330], [350, 318, 430, 328], [390, 315, 490, 326], [440, 300, 536, 318]];
  } else if (f === 5) {
    // High slash: swords out at head height on both sides.
    pose = [[140, 120, 30, 90], [150, 160, 34, 150], [170, 200, 60, 205], [240, 300, 210, 330],
            [320, 300, 350, 330], [390, 200, 500, 205], [410, 160, 526, 150], [420, 120, 530, 90]];
  } else if (f === 2) {
    // Wind-up: swords drawn back and up.
    pose = [[180, 140, 150, 80], [190, 190, 140, 160], [210, 250, 160, 240], [240, 300, 210, 326],
            [320, 300, 350, 326], [350, 250, 400, 240], [370, 190, 420, 160], [380, 140, 410, 80]];
  } else {
    // Idle (and hurt): swords held out loosely all round.
    pose = [[170, 160, 110, 110], [170, 220, 100, 220], [200, 280, 150, 300], [240, 310, 210, 330],
            [320, 310, 350, 330], [360, 280, 410, 300], [390, 220, 460, 220], [390, 160, 450, 110]];
  }
  // The striking frames stretch the arms half as far again: a very long reach.
  if (f >= 3 && f <= 5) pose = pose.map(([hx, hy2, sx, sy]) => [280 + (hx - 280) * 1.5, hy2, 280 + (sx - 280) * 1.5, sy]);
  let arms = "";
  pose.forEach(([hx, hy2, sx, sy], i) => { arms += arm(bases[i][0], bases[i][1], hx, hy2, sx, sy, (i % 2 ? sw : -sw)); });
  const hurt = f === 6;
  const head = `<path d="M${cx - 80} 210 Q${cx - 92} ${hy - 80} ${cx} ${hy - 86} Q${cx + 92} ${hy - 80} ${cx + 80} 210 Q${cx} 236 ${cx - 80} 210 Z" fill="${P.body}" stroke="${P.line}" stroke-width="4"/>
    <ellipse cx="${cx - 40}" cy="${hy - 40}" rx="22" ry="14" fill="${P.light}" opacity="0.7"/>
    ${[[cx - 52, hy + 10], [cx + 56, hy - 6], [cx - 30, hy + 48], [cx + 40, hy + 44]].map(([x, y]) => `<circle cx="${x}" cy="${y}" r="5" fill="${P.light}" opacity="0.8"/>`).join("")}`;
  const eye = hurt
    ? `<path d="M${cx + 10} ${hy + 4} l16 16 M${cx + 26} ${hy + 4} l-16 16" stroke="${P.line}" stroke-width="5" stroke-linecap="round"/>`
    : `<ellipse cx="${cx + 20}" cy="${hy + 12}" rx="15" ry="17" fill="#fff8e8" stroke="${P.line}" stroke-width="3"/><circle cx="${cx + 24}" cy="${hy + 14}" r="7" fill="#140408"/><circle cx="${cx + 26}" cy="${hy + 11}" r="2.4" fill="#fff"/>
       <path d="M${cx + 2} ${hy - 8} L${cx + 38} ${hy - 2}" stroke="${P.line}" stroke-width="5" stroke-linecap="round"/>`;
  const patch = `<path d="M${cx - 76} ${hy - 20} L${cx + 70} ${hy + 4}" stroke="#111" stroke-width="3.4"/>
    <ellipse cx="${cx - 24}" cy="${hy + 10}" rx="16" ry="15" fill="#151515" stroke="#000" stroke-width="2"/>`;
  const mouth = `<path d="M${cx - 30} ${hy + 50} Q${cx} ${hy + 64} ${cx + 30} ${hy + 50}" stroke="${P.line}" stroke-width="4" fill="${P.dark}"/>
    <path d="M${cx - 34} ${hy + 46} Q${cx - 52} ${hy + 40} ${cx - 56} ${hy + 52} M${cx + 34} ${hy + 46} Q${cx + 52} ${hy + 40} ${cx + 56} ${hy + 52}" stroke="${P.line}" stroke-width="5" fill="none" stroke-linecap="round"/>`;
  const hat = `<path d="M${cx - 110} ${hy - 62} Q${cx - 60} ${hy - 82} ${cx} ${hy - 78} Q${cx + 60} ${hy - 82} ${cx + 110} ${hy - 62} Q${cx + 70} ${hy - 150} ${cx} ${hy - 140} Q${cx - 70} ${hy - 150} ${cx - 110} ${hy - 62} Z" fill="#1e1a20" stroke="#000" stroke-width="3"/>
    <path d="M${cx - 100} ${hy - 66} Q${cx} ${hy - 90} ${cx + 100} ${hy - 66}" stroke="#e0b030" stroke-width="4" fill="none"/>
    <circle cx="${cx}" cy="${hy - 112}" r="12" fill="#f0eadc" stroke="#000" stroke-width="2"/><circle cx="${cx - 4}" cy="${hy - 114}" r="2.6" fill="#000"/><circle cx="${cx + 4}" cy="${hy - 114}" r="2.6" fill="#000"/>
    <path d="M${cx - 16} ${hy - 96} L${cx + 16} ${hy - 86} M${cx + 16} ${hy - 96} L${cx - 16} ${hy - 86}" stroke="#f0eadc" stroke-width="4" stroke-linecap="round"/>
    ${hurt ? `<path d="M${cx - 60} ${hy - 170} l2 6 6 1 -5 4 1 6 -4 -3 -5 3 1 -6 -5 -4 6 -1 Z M${cx + 60} ${hy - 176} l2 6 6 1 -5 4 1 6 -4 -3 -5 3 1 -6 -5 -4 6 -1 Z" fill="#ffe04a" stroke="#000" stroke-width="1"/>` : ""}`;
  if (bodyOnly) return head + patch + eye + mouth + hat;
  return `<g transform="translate(150,0)">${arms + head + patch + eye + mouth + hat}</g>`;
}
for (let f = 0; f < 7; f++) save("octopirate_" + f, 860, 340, octopirate(f));

// ======================= Level 10: the Caribbean beach =======================
// ---------- Tiles: golden sand on top, packed wet sand and coral stones below ----------
const KB = {
  [C.grass]: "#f4d27a", [C.grassLight]: "#fff0b8", [C.grassDark]: "#d8a850", [C.grassLine]: "#8a5e22",
  [C.dirt]: "#c48a48", [C.stone]: "#e8c690", [C.stoneLight]: "#fff0d0", [C.stoneDark]: "#a87840", [C.mortar]: "#7a4e22",
  "#d6ff9a": "#fffbe6",
};
const recolorBeach = (s) => Object.entries(KB).reduce((t, [a, b]) => t.split(a).join(b), s);
const beachTiles = tiles.map(recolorBeach);
beachTiles[9] = sandTiles[9];       // sea urchins instead of spikes
// A tiny starfish on some sand tops.
beachTiles[1] += `<path d="M22 6 l1.4 2.6 2.8 .2 -2.2 1.8 .8 2.8 -2.8 -1.6 -2.6 1.6 .8 -2.8 -2.2 -1.8 2.8 -.2 Z" fill="#ff8a5a" stroke="#8a3a1a" stroke-width="0.6"/>`;
save("spr_tiles_beach", 32 * beachTiles.length, 32,
  beachTiles.map((t, i) => `<g transform="translate(${i * 32},0)" clip-path="url(#cell)">${t}</g>`).join(""),
  recolorBeach(stoneGrad) + `<clipPath id="cell"><rect x="0" y="0" width="32" height="32"/></clipPath>`);

// ---------- Backgrounds: a turquoise sea with islands far away, palms and dunes in front ----------
let bfar = `<circle cx="760" cy="70" r="40" fill="#fff6c8" opacity="0.9"/><circle cx="760" cy="70" r="58" fill="#fff6c8" opacity="0.25"/>`;
const isle = (x, w, h) => `<path d="M${x - w} 180 Q${x - w * 0.4} ${180 - h} ${x} ${180 - h} Q${x + w * 0.5} ${180 - h} ${x + w} 180 Z" fill="#3a9a6a"/>
  <path d="M${x - w * 0.3} ${181 - h * 0.9} q4 -30 10 -36 m0 0 q-14 -2 -22 6 m22 -6 q12 -6 22 2 m-22 -2 q-4 -10 -14 -12" stroke="#2a7a52" stroke-width="3" fill="none"/>`;
bfar += isle(150, 90, 34) + isle(520, 60, 22) + isle(900, 120, 40);
bfar += `<rect x="0" y="178" width="1024" height="82" fill="#1ab8c8"/><rect x="0" y="178" width="1024" height="6" fill="#8ae8ee"/>`;
for (let i = 0; i < 40; i++) {
  const x = (i * 97) % 1000, y = 192 + (i * 37) % 60;
  bfar += `<path d="M${x} ${y} q8 -4 16 0" stroke="#bff6f8" stroke-width="2" fill="none" opacity="0.8"/>`;
}
save("spr_bg_beach_far", 1024, 260, bfar);
// Dunes and palm trees (seamless: the palms sit well inside the picture).
const palmShape = (x, base, h, lean, s = 1) => {
  const tx = x + lean, ty = base - h;
  let p = `<path d="M${x - 7 * s} ${base} Q${x + lean * 0.3} ${base - h * 0.5} ${tx - 4 * s} ${ty} L${tx + 4 * s} ${ty} Q${x + lean * 0.3 + 10 * s} ${base - h * 0.5} ${x + 7 * s} ${base} Z" fill="#8a5a2c" stroke="#3a2008" stroke-width="2"/>`;
  [[-1, 0.2], [-0.8, -0.5], [0, -1], [0.8, -0.5], [1, 0.2], [0.5, 0.6], [-0.5, 0.6]].forEach(([dx, dy]) => {
    const ex = tx + dx * 62 * s, ey = ty + dy * 30 * s + 18 * s;
    const d = `M${tx} ${ty} Q${(tx + ex) / 2} ${ty + dy * 20 * s - 22 * s} ${ex} ${ey}`;
    p += `<path d="${d}" stroke="#1e6a2a" stroke-width="${11 * s}" fill="none" stroke-linecap="round"/>
      <path d="${d}" stroke="#3aa83a" stroke-width="${6 * s}" fill="none" stroke-linecap="round"/>`;
  });
  p += `<circle cx="${tx - 5 * s}" cy="${ty + 6 * s}" r="${6 * s}" fill="#6a4a1a" stroke="#2a1806" stroke-width="1.5"/><circle cx="${tx + 6 * s}" cy="${ty + 7 * s}" r="${6 * s}" fill="#6a4a1a" stroke="#2a1806" stroke-width="1.5"/>`;
  return p;
};
let bnear = `<path d="M0 200 L0 150 Q120 120 260 146 Q400 170 520 140 Q660 112 800 144 Q920 168 1024 150 L1024 200 Z" fill="#e8c27a"/>`;
bnear += `<path d="M0 150 Q120 120 260 146 Q400 170 520 140 Q660 112 800 144 Q920 168 1024 150" stroke="#c89a50" stroke-width="3" fill="none"/>`;
bnear += palmShape(140, 150, 120, 26, 0.9) + palmShape(430, 160, 100, -22, 0.8) + palmShape(690, 146, 112, 30, 1) + palmShape(900, 162, 96, -18, 0.75);
save("spr_bg_beach_near", 1024, 200, bnear);

// ---------- Beach decorations ----------
save("spr_palm", 150, 150, palmShape(75, 150, 112, 18, 0.8));
save("spr_starfish", 20, 14,
  `<path d="M10 1 l2 4.5 5 .4 -3.8 3.2 1.4 4.8 -4.6 -2.6 -4.6 2.6 1.4 -4.8 -3.8 -3.2 5 -.4 Z" fill="#ff7a4a" stroke="#7a2a10" stroke-width="1.1"/>
   <circle cx="10" cy="7.6" r="1" fill="#ffd0a0"/>`);
save("spr_sandcastle", 40, 34,
  `<path d="M2 33 L4 16 L12 16 L12 10 L16 10 L16 16 L24 16 L24 10 L28 10 L28 16 L36 16 L38 33 Z" fill="#f0c878" stroke="#8a5e22" stroke-width="1.5"/>
   <rect x="16" y="22" width="8" height="11" rx="4" fill="#a87840"/><path d="M14 10 V2 L20 4 L14 6" stroke="#5a3a14" stroke-width="1.2" fill="#ff4a4a"/>`);
// The big leaning palm whose frond holds the wasp hive. 560 x 424, origin at the foot of the
// trunk (400, 420); the crown (where the hive's vine is tied) is at (190, 60).
let bigPalm = "";
{
  const x = 400, base = 420, h = 360, lean = -210;
  const tx = x + lean, ty = base - h;
  bigPalm += `<path d="M${x - 16} ${base} Q${x - 30} ${base - h * 0.6} ${tx - 6} ${ty} L${tx + 8} ${ty + 8} Q${x + 0} ${base - h * 0.55} ${x + 16} ${base} Z" fill="#8a5a2c" stroke="#3a2008" stroke-width="3"/>`;
  [[-1, 0.4], [-0.85, -0.4], [-0.1, -1], [0.7, -0.6], [1, 0.3], [0.45, 0.85], [-0.55, 0.9]].forEach(([dx, dy]) => {
    const ex = tx + dx * 120, ey = ty + dy * 46 + 34;
    const d = `M${tx} ${ty} Q${(tx + ex) / 2} ${ty + dy * 30 - 40} ${ex} ${ey}`;
    bigPalm += `<path d="${d}" stroke="#1e6a2a" stroke-width="20" fill="none" stroke-linecap="round"/><path d="${d}" stroke="#3aa83a" stroke-width="12" fill="none" stroke-linecap="round"/>
      <path d="${d}" stroke="#7ad85a" stroke-width="2" fill="none"/>`;
  });
  bigPalm += `<circle cx="${tx - 10}" cy="${ty + 10}" r="11" fill="#6a4a1a" stroke="#2a1806" stroke-width="2"/><circle cx="${tx + 10}" cy="${ty + 12}" r="11" fill="#6a4a1a" stroke="#2a1806" stroke-width="2"/>
    <circle cx="${tx}" cy="${ty + 22}" r="11" fill="#6a4a1a" stroke="#2a1806" stroke-width="2"/>`;
}
save("spr_palm_big", 560, 424, bigPalm);

// ---------- Giant oysters: snap shut, open to show a pearl and spit it ----------
// Frames: shut, peeking, open with the pearl, open (pearl spat), snapping. Drawn in 60 x 46 (saved in 60 x 64, below).
function oyster(f) {
  const sh = { top: "#8a8a9a", topL: "#c8c8d8", line: "#2a2a36", in: "#f4d0dc", lip: "#e890a8" };
  const bottom = `<path d="M4 34 Q6 44 30 44 Q54 44 56 34 Q50 28 30 28 Q10 28 4 34 Z" fill="${sh.top}" stroke="${sh.line}" stroke-width="2"/>
    <path d="M10 38 q4 3 8 0 M24 40 q4 3 8 0 M38 38 q4 3 8 0" stroke="${sh.line}" stroke-width="1.2" fill="none"/>`;
  const ang = [0, -14, -38, -38, 0][f];
  const lid = `<g transform="rotate(${ang} 6 33)"><path d="M4 33 Q4 12 30 10 Q56 12 56 33 Q30 38 4 33 Z" fill="url(#oy)" stroke="${sh.line}" stroke-width="2"/>
    <path d="M30 12 L30 32 M18 15 L14 32 M42 15 L46 32 M10 22 L8 32 M50 22 L52 32" stroke="${sh.line}" stroke-width="1.3" opacity="0.7"/>
    <ellipse cx="22" cy="18" rx="8" ry="3.5" fill="${sh.topL}" opacity="0.8"/>
    ${f === 0 ? `<path d="M14 26 q4 -3 8 0 M38 26 q4 -3 8 0" stroke="${sh.line}" stroke-width="2.2" fill="none" stroke-linecap="round"/>` : ""}
    ${f === 4 ? `<path d="M16 22 l6 4 M44 22 l-6 4" stroke="${sh.line}" stroke-width="2.6" stroke-linecap="round"/>` : ""}</g>`;
  let inside = "";
  if (f >= 1 && f <= 3) {
    inside = `<path d="M6 33 Q30 ${f === 1 ? 26 : 16} 54 33 Q30 36 6 33 Z" fill="${sh.in}" stroke="${sh.lip}" stroke-width="1.5"/>`;
    if (f >= 2) inside += `<circle cx="22" cy="24" r="4" fill="#fff" stroke="${sh.line}" stroke-width="1.4"/><circle cx="23" cy="24.5" r="2" fill="#111"/>
      <circle cx="38" cy="24" r="4" fill="#fff" stroke="${sh.line}" stroke-width="1.4"/><circle cx="39" cy="24.5" r="2" fill="#111"/>
      <path d="M18 18 l7 3 M42 18 l-7 3" stroke="${sh.line}" stroke-width="1.8" stroke-linecap="round"/>`;
    if (f === 2) inside += `<circle cx="30" cy="30" r="5.5" fill="url(#pearl)" stroke="#8a8aa8" stroke-width="1"/>`;
    if (f === 3) inside += `<ellipse cx="30" cy="31" rx="5" ry="3" fill="#a02040"/>`;
  }
  const teeth = f === 4 ? `<path d="M10 33 l3 4 3 -4 3 4 3 -4 3 4 3 -4 3 4 3 -4 3 4 3 -4 3 4 3 -4" stroke="#fff" stroke-width="1.6" fill="none"/>` : "";
  return bottom + inside + lid + teeth;
}
const oysterDefs = `<linearGradient id="oy" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#b8b8c8"/><stop offset="1" stop-color="#6a6a7a"/></linearGradient>
  <radialGradient id="pearl" cx="0.35" cy="0.3" r="0.8"><stop offset="0" stop-color="#ffffff"/><stop offset="0.6" stop-color="#f0e8ff"/><stop offset="1" stop-color="#b8a8d8"/></radialGradient>`;
// On a bigger canvas (66 x 64, everything 3 px right, 18 px lower) so the open lid fits; origin
// (33, 46), the middle of its 32 px tall body, so its shell rests on the sand.
for (let f = 0; f < 5; f++) save("oyster_" + f, 66, 64, `<g transform="translate(3 18)">${oyster(f)}</g>`, oysterDefs);
save("spr_pearl", 14, 14, `<circle cx="7" cy="7" r="6" fill="url(#pearl)" stroke="#6a5a8a" stroke-width="1.2"/><circle cx="5" cy="5" r="1.6" fill="#fff"/>`, oysterDefs);

// ---------- Giant mosquitoes: wings A, wings B, aiming the needle (to dive) ----------
// 64 x 50, origin (32, 25), facing right.
function mosquito(f) {
  const w = f === 1
    ? `<ellipse cx="24" cy="20" rx="16" ry="5" fill="#d8f0ff" opacity="0.7" stroke="#6a8aa8" transform="rotate(10 24 20)"/><ellipse cx="30" cy="19" rx="14" ry="4" fill="#d8f0ff" opacity="0.6" stroke="#6a8aa8"/>`
    : `<ellipse cx="22" cy="9" rx="14" ry="6" fill="#d8f0ff" opacity="0.7" stroke="#6a8aa8" transform="rotate(-30 22 9)"/><ellipse cx="30" cy="8" rx="12" ry="5" fill="#d8f0ff" opacity="0.6" stroke="#6a8aa8" transform="rotate(-15 30 8)"/>`;
  const legs = f === 2 ? "M26 28 L14 40 L10 48 M30 29 L26 44 L24 50 M34 28 L40 42 L46 48" : "M26 28 L18 38 L18 48 M30 29 L30 42 L28 50 M34 28 L40 38 L44 46";
  const needle = f === 2 ? `<path d="M50 22 L64 22" stroke="#2a1a1a" stroke-width="2.2" stroke-linecap="round"/>` : `<path d="M50 24 L61 31" stroke="#2a1a1a" stroke-width="2.2" stroke-linecap="round"/>`;
  return `<path d="${legs}" stroke="#2a1a1a" stroke-width="1.6" fill="none" stroke-linecap="round"/>
    <path d="M24 26 Q8 30 2 24 Q8 20 24 22 Z" fill="#7a5a3a" stroke="#2a1a1a" stroke-width="1.6"/>
    <path d="M8 23 V27 M13 22 V28 M18 22 V28" stroke="#c8a070" stroke-width="1.6"/>
    ${w}
    <ellipse cx="30" cy="24" rx="9" ry="7" fill="#5a4030" stroke="#2a1a1a" stroke-width="1.8"/>
    <circle cx="44" cy="22" r="7" fill="#5a4030" stroke="#2a1a1a" stroke-width="1.8"/>
    <circle cx="46" cy="20" r="3.6" fill="#ff3a3a" stroke="#2a1a1a" stroke-width="1"/><circle cx="47" cy="19" r="1.2" fill="#fff"/>
    <path d="M42 15 L48 17" stroke="#2a1a1a" stroke-width="2"/>${needle}
    <path d="M42 16 Q40 8 46 4 M45 16 Q46 9 52 7" stroke="#2a1a1a" stroke-width="1.2" fill="none"/>`;
}
for (let f = 0; f < 3; f++) save("mosquito_" + f, 64, 50, mosquito(f));

// ---------- Beach-goers under umbrellas (bounce on the umbrella to reach high places) ----------
// Each variant: open, folded onto the head ("ouch!"), folded and dizzy, open again with a bump.
// 112 x 108, origin (56, 108); the top of the open umbrella is 96 above the origin.
const people = [
  { skin: "#f0c8a0", hair: "#5a3a1a", top: "#ff5a3a", leg: "#3a6ad8", u1: "#ff3a3a", u2: "#ffffff", hat: "glasses" },
  { skin: "#a86a40", hair: "#1a0e06", top: "#ffd23a", leg: "#2a9a6a", u1: "#2a8ae8", u2: "#ffffff", hat: "sunhat" },
  { skin: "#e8b088", hair: "#d8d8d8", top: "#ffffff", leg: "#c84a8a", u1: "#ffc81a", u2: "#2aa84a", hat: "straw" },
];
function beachgoer(v, f) {
  const P = people[v];
  const open = f === 0 || f === 3;
  const line = "#2a1a10";
  const pole = `<path d="M56 106 L56 14" stroke="#e8e8e8" stroke-width="3.4"/><path d="M56 106 L56 14" stroke="#8a8a8a" stroke-width="1.2"/>`;
  // The deck chair and the person sitting in it, facing the viewer.
  let s = pole + `<path d="M30 106 L40 78 M82 106 L72 78 M34 104 L78 104" stroke="#8a5a2c" stroke-width="3.5" stroke-linecap="round"/>
    <path d="M34 80 L78 80 L74 100 L38 100 Z" fill="#f4f0e0" stroke="${line}" stroke-width="1.6"/><path d="M38 86 H74 M38 93 H74" stroke="#e05a5a" stroke-width="3"/>`;
  s += `<path d="M46 94 L44 106 M66 94 L68 106" stroke="${P.skin}" stroke-width="7" stroke-linecap="round"/>
    <path d="M44 106 h-5 M68 106 h5" stroke="${line}" stroke-width="3" stroke-linecap="round"/>
    <path d="M42 84 Q56 80 70 84 L68 96 L44 96 Z" fill="${P.leg}" stroke="${line}" stroke-width="1.5"/>
    <path d="M44 62 Q56 56 68 62 L70 86 L42 86 Z" fill="${P.top}" stroke="${line}" stroke-width="1.6"/>`;
  // Arms: relaxing (paper / drink), flailing up when hit, holding the head when dizzy.
  if (f === 1) s += `<path d="M44 66 L32 50 M68 66 L80 50" stroke="${P.skin}" stroke-width="6" stroke-linecap="round"/>`;
  else if (f === 2) s += `<path d="M44 66 Q36 58 44 46 M68 66 Q76 58 68 46" stroke="${P.skin}" stroke-width="6" fill="none" stroke-linecap="round"/>`;
  else s += `<path d="M44 66 L40 78 L52 76 M68 66 L72 78 L62 76" stroke="${P.skin}" stroke-width="6" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
    ${v === 0 ? `<rect x="48" y="68" width="16" height="11" fill="#fff" stroke="${line}" stroke-width="1.2"/><path d="M56 68 V79 M50 71 h4 M58 71 h4 M50 74 h4 M58 74 h4" stroke="#555" stroke-width="0.8"/>` : ""}
    ${v === 1 ? `<path d="M50 70 L62 70 L60 80 L52 80 Z" fill="#e8a040" stroke="${line}" stroke-width="1.2"/><path d="M60 70 L64 62" stroke="#ff4a8a" stroke-width="1.6"/>` : ""}
    ${v === 2 ? `<circle cx="56" cy="74" r="7" fill="#7a4a1a" stroke="${line}" stroke-width="1.2"/><path d="M58 68 L62 60" stroke="#ff4a8a" stroke-width="1.6"/>` : ""}`;
  // The head.
  const hy = 50;
  s += `<circle cx="56" cy="${hy}" r="12" fill="${P.skin}" stroke="${line}" stroke-width="1.8"/>`;
  if (open) {
    s += `<path d="M44 ${hy - 4} Q46 ${hy - 16} 56 ${hy - 14} Q66 ${hy - 16} 68 ${hy - 4} Q62 ${hy - 10} 56 ${hy - 9} Q50 ${hy - 10} 44 ${hy - 4} Z" fill="${P.hair}"/>`;
    if (f === 0) {
      if (P.hat === "glasses") s += `<rect x="47" y="${hy - 3}" width="8" height="5" rx="2" fill="#111"/><rect x="57" y="${hy - 3}" width="8" height="5" rx="2" fill="#111"/><path d="M55 ${hy - 1} h2" stroke="#111" stroke-width="1.4"/>`;
      else s += `<path d="M49 ${hy - 1} q2 -2 4 0 M59 ${hy - 1} q2 -2 4 0" stroke="${line}" stroke-width="1.6" fill="none"/>`;
      s += `<path d="M51 ${hy + 5} q5 4 10 0" stroke="${line}" stroke-width="1.6" fill="none"/>`;
      if (P.hat === "sunhat") s += `<ellipse cx="56" cy="${hy - 9}" rx="20" ry="4" fill="#f4e0a0" stroke="${line}" stroke-width="1.3"/><path d="M46 ${hy - 10} Q56 ${hy - 26} 66 ${hy - 10} Z" fill="#f4e0a0" stroke="${line}" stroke-width="1.3"/><path d="M47 ${hy - 12} H65" stroke="#ff4a8a" stroke-width="2.4"/>`;
      if (P.hat === "straw") s += `<ellipse cx="56" cy="${hy - 9}" rx="17" ry="3.6" fill="#e8c860" stroke="${line}" stroke-width="1.3"/><rect x="48" y="${hy - 20}" width="16" height="11" rx="3" fill="#e8c860" stroke="${line}" stroke-width="1.3"/><path d="M48 ${hy - 12} H64" stroke="#3a6ad8" stroke-width="2.4"/>`;
    } else {
      // Back up again, with a bump and a plaster on the head, and a grumpy face.
      s += `<path d="M49 ${hy - 1} l4 1.5 M63 ${hy - 1} l-4 1.5" stroke="${line}" stroke-width="1.8"/><circle cx="51" cy="${hy + 1.5}" r="1.4" fill="${line}"/><circle cx="61" cy="${hy + 1.5}" r="1.4" fill="${line}"/>
        <path d="M51 ${hy + 7} q5 -3 10 0" stroke="${line}" stroke-width="1.6" fill="none"/>
        <ellipse cx="60" cy="${hy - 14}" rx="7" ry="5.5" fill="#ff9a9a" stroke="${line}" stroke-width="1.4"/>
        <g transform="rotate(-20 60 ${hy - 15})"><rect x="53" y="${hy - 17}" width="14" height="5" rx="2" fill="#f4dcb0" stroke="${line}" stroke-width="1"/></g>
        <g transform="rotate(40 60 ${hy - 15})"><rect x="53" y="${hy - 17}" width="14" height="5" rx="2" fill="#f4dcb0" stroke="${line}" stroke-width="1"/></g>`;
    }
    // The open canopy, in stripes.
    let c = `<path d="M4 40 Q10 14 56 12 Q102 14 108 40 Z" fill="${P.u1}" stroke="${line}" stroke-width="2"/>`;
    for (let k = 0; k < 4; k++) {
      const x1 = 4 + k * 26, x2 = x1 + 13;
      c += `<path d="M${x1 + 0.5} 40 Q${(x1 + 56) / 2} 20 56 12.5 Q${(x2 + 56) / 2} 20 ${x2} 40 Q${(x1 + x2) / 2} 44 ${x1 + 0.5} 40 Z" fill="${P.u2}"/>`;
    }
    c += `<path d="M4 40 Q10 14 56 12 Q102 14 108 40" stroke="${line}" stroke-width="2" fill="none"/>`;
    for (let i = 0; i < 8; i++) { const x = 4 + i * 13; c += `<path d="M${x} 40 Q${x + 6.5} 45 ${x + 13} 40" stroke="${line}" stroke-width="1.6" fill="${i % 2 ? P.u2 : P.u1}"/>`; }
    c += `<circle cx="56" cy="10" r="3.5" fill="#8a8a8a" stroke="${line}" stroke-width="1.2"/>`;
    s += c;
  } else {
    // Folded down over the poor person's head.
    s += `<path d="M56 18 Q66 30 70 66 Q56 72 42 66 Q46 30 56 18 Z" fill="${P.u1}" stroke="${line}" stroke-width="2"/>
      <path d="M56 19 Q60 40 60 69 M56 19 Q50 40 51 69" stroke="${P.u2}" stroke-width="4" fill="none"/>
      <path d="M56 18 Q66 30 70 66 Q56 72 42 66 Q46 30 56 18 Z" fill="none" stroke="${line}" stroke-width="2"/>
      <circle cx="56" cy="12" r="3.5" fill="#8a8a8a" stroke="${line}" stroke-width="1.2"/>`;
    if (f === 1) s += `<path d="M84 22 L88 40 M88 47 L88 49" stroke="#ff2a2a" stroke-width="4" stroke-linecap="round"/><path d="M22 30 l6 4 M20 40 l7 0 M24 50 l5 -3" stroke="${line}" stroke-width="2" stroke-linecap="round"/>`;
    else s += [[36, 20], [56, 6], [76, 20]].map(([x, y]) => `<path d="M${x} ${y - 6} l1.8 4 4.2 .4 -3.2 2.8 1 4.2 -3.8 -2.2 -3.8 2.2 1 -4.2 -3.2 -2.8 4.2 -.4 Z" fill="#ffe04a" stroke="${line}" stroke-width="1"/>`).join("");
  }
  return s;
}
for (let v = 0; v < 3; v++) for (let f = 0; f < 4; f++) save(`umbrella_${v * 4 + f}`, 112, 108, beachgoer(v, f));

// ---------- The wasp hive boss and its wasps ----------
// Hive frames: idle A, idle B, wind-up (red eyes, wasps pouring out), hurt.
// 150 x 160, origin (75, 82); hangs from the top (y 0) by a vine.
function hive(f) {
  const line = "#3a2a10";
  let s = `<path d="M75 2 Q120 10 132 58 Q142 110 110 146 Q75 162 40 146 Q8 110 18 58 Q30 10 75 2 Z" fill="url(#hv)" stroke="${line}" stroke-width="3"/>`;
  for (let k = 0; k < 7; k++) {
    const y = 20 + k * 18, w = 50 + Math.sin(((k + 1) / 8) * Math.PI) * 14;
    s += `<path d="M${75 - w} ${y + 8} Q75 ${y + 20} ${75 + w} ${y + 8}" stroke="#a88a4a" stroke-width="3" fill="none" opacity="0.8"/>`;
  }
  // The entrance at the bottom: a honeycomb round a hole.
  s += `<ellipse cx="75" cy="140" rx="22" ry="12" fill="#2a1a08" stroke="${line}" stroke-width="2"/>`;
  [[62, 136], [75, 132], [88, 136], [68, 144], [82, 144]].forEach(([x, y]) => { s += `<path d="M${x - 5} ${y} l2.5 -4.3 h5 l2.5 4.3 -2.5 4.3 h-5 Z" fill="#e8b830" stroke="${line}" stroke-width="1"/>`; });
  // The face: eye holes and a buzzing mouth.
  const red = f === 2;
  if (f === 3) s += `<path d="M42 62 l18 14 M60 62 l-18 14 M90 62 l18 14 M108 62 l-18 14" stroke="${line}" stroke-width="5" stroke-linecap="round"/>
    <path d="M56 106 Q75 94 94 106" stroke="${line}" stroke-width="5" fill="none"/><path d="M40 30 L52 44 L46 52 L58 60" stroke="${line}" stroke-width="2.5" fill="none"/>`;
  else s += `<ellipse cx="52" cy="70" rx="13" ry="11" fill="#1a0e04"/><ellipse cx="98" cy="70" rx="13" ry="11" fill="#1a0e04"/>
    <circle cx="${f === 1 ? 54 : 52}" cy="71" r="${red ? 6 : 4.5}" fill="${red ? "#ff3a1a" : "#ffd23a"}"/><circle cx="${f === 1 ? 100 : 98}" cy="71" r="${red ? 6 : 4.5}" fill="${red ? "#ff3a1a" : "#ffd23a"}"/>
    <path d="M36 52 L64 62 M114 52 L86 62" stroke="${line}" stroke-width="5" stroke-linecap="round"/>
    <path d="M52 100 Q75 ${red ? 122 : 112} 98 100 Q75 108 52 100 Z" fill="#1a0e04" stroke="${line}" stroke-width="2"/>`;
  // Little wasps crawling about on it (more pour out on the wind-up).
  const wsp = (x, y, r) => `<g transform="rotate(${r} ${x} ${y})"><ellipse cx="${x - 3}" cy="${y - 3}" rx="4" ry="2.4" fill="#e8f4ff" opacity="0.9"/><ellipse cx="${x}" cy="${y}" rx="6" ry="3.2" fill="#ffd21c" stroke="#1a1000" stroke-width="1"/><path d="M${x - 2} ${y - 3} V${y + 3} M${x + 2} ${y - 3} V${y + 3}" stroke="#1a1000" stroke-width="1.4"/></g>`;
  const spots = f === 2 ? [[30, 30, 20], [120, 40, -30], [20, 100, 60], [130, 110, -60], [60, 150, 90], [92, 154, 80], [75, 156, 95], [110, 140, 40], [40, 140, 130]]
    : (f === 1 ? [[40, 36, 30], [112, 90, -70], [70, 24, 10]] : [[36, 40, 40], [114, 84, -60], [84, 26, -10]]);
  spots.forEach(([x, y, r]) => { s += wsp(x, y, r); });
  return s;
}
const hiveDefs = `<radialGradient id="hv" cx="0.4" cy="0.35" r="0.75"><stop offset="0" stop-color="#e8d098"/><stop offset="0.6" stop-color="#c8a868"/><stop offset="1" stop-color="#8a6a32"/></radialGradient>`;
for (let f = 0; f < 4; f++) save("hive_" + f, 150, 160, hive(f), hiveDefs);
// A wasp soldier (wings A, wings B), 40 x 34, origin (20, 17), facing right.
function wasp(f) {
  const w = f === 0 ? `<ellipse cx="16" cy="6" rx="9" ry="5" fill="#e8f4ff" opacity="0.85" stroke="#7a9ab8" transform="rotate(-20 16 6)"/>`
    : `<ellipse cx="15" cy="12" rx="10" ry="3.4" fill="#e8f4ff" opacity="0.85" stroke="#7a9ab8"/>`;
  return `<path d="M14 22 L10 30 M20 23 L20 31 M25 22 L29 29" stroke="#1a1000" stroke-width="1.5"/>
    <path d="M2 18 Q2 12 12 13 L16 22 Q6 26 2 18 Z" fill="#ffd21c" stroke="#1a1000" stroke-width="1.6"/><path d="M2 18 L-1 19" stroke="#1a1000" stroke-width="2"/>
    <path d="M6 13 L6 23 M10 13 L10 24" stroke="#1a1000" stroke-width="2"/>
    ${w}<ellipse cx="20" cy="18" rx="6" ry="5" fill="#2a2000" stroke="#1a1000" stroke-width="1.4"/>
    <circle cx="30" cy="16" r="6" fill="#ffd21c" stroke="#1a1000" stroke-width="1.6"/><circle cx="32" cy="14.6" r="2.4" fill="#d01a1a"/>
    <path d="M28 9 L33 11" stroke="#1a1000" stroke-width="1.8"/><path d="M33 10 Q36 4 40 4" stroke="#1a1000" stroke-width="1.2" fill="none"/>`;
}
save("wasp_0", 40, 34, wasp(0));
save("wasp_1", 40, 34, wasp(1));
// A wasp arrow: a wasp shooting along with a speed streak (it points along +x). 50 x 20, origin (30, 10).
save("spr_wasp_arrow", 50, 20,
  `<path d="M0 10 L26 7 L26 13 Z" fill="#ffe680" opacity="0.6"/><path d="M4 10 H24" stroke="#fff" stroke-width="1.4" opacity="0.8"/>
   <ellipse cx="28" cy="6" rx="7" ry="3" fill="#e8f4ff" opacity="0.9" stroke="#7a9ab8"/>
   <ellipse cx="32" cy="10" rx="9" ry="4.6" fill="#ffd21c" stroke="#1a1000" stroke-width="1.4"/><path d="M29 6 V14 M33 5.6 V14.4" stroke="#1a1000" stroke-width="1.8"/>
   <circle cx="42" cy="10" r="4.4" fill="#ffd21c" stroke="#1a1000" stroke-width="1.4"/><circle cx="43.5" cy="9" r="1.6" fill="#d01a1a"/><path d="M46 10 L50 10" stroke="#1a1000" stroke-width="1.6"/>`);
// A whirlwind of wasps spinning along the sand (3 frames). 70 x 100, origin (35, 50).
function whirl(f) {
  let s = "";
  for (let k = 0; k < 6; k++) {
    const y = 92 - k * 16, w = 10 + k * 5.5;
    s += `<ellipse cx="${35 + Math.sin(k * 1.3 + f * 2.1) * 4}" cy="${y}" rx="${w}" ry="${4 + k * 0.6}" fill="none" stroke="#f4e6b0" stroke-width="3" opacity="0.75"/>`;
  }
  for (let k = 0; k < 10; k++) {
    const a = k * 2.4 + f * 2.1, y = 90 - k * 8.5, w = 10 + (90 - y) * 0.32;
    const x = 35 + Math.cos(a) * w, front = Math.sin(a) > 0;
    s += `<g opacity="${front ? 1 : 0.55}"><ellipse cx="${x}" cy="${y}" rx="4.6" ry="2.6" fill="#ffd21c" stroke="#1a1000" stroke-width="1"/><path d="M${x - 1.5} ${y - 2.5} V${y + 2.5}" stroke="#1a1000" stroke-width="1.4"/><ellipse cx="${x - 2}" cy="${y - 3.4}" rx="3" ry="1.6" fill="#fff" opacity="0.8"/></g>`;
  }
  s += `<ellipse cx="35" cy="96" rx="20" ry="4" fill="#c8a060" opacity="0.6"/>`;
  return s;
}
for (let f = 0; f < 3; f++) save("whirl_" + f, 70, 100, whirl(f));

// ---------- Emojis for the online chat (spr_emoji: 24 frames, 24 x 24) ----------
// The frame order matters: scr_chat's chat_emoji_list() names them in this order.
const emojiDefs = `<radialGradient id="ef" cx="0.38" cy="0.32" r="0.8"><stop offset="0" stop-color="#fff6a8"/><stop offset="0.55" stop-color="#ffd23a"/><stop offset="1" stop-color="#f09a18"/></radialGradient>
<radialGradient id="ea" cx="0.38" cy="0.32" r="0.8"><stop offset="0" stop-color="#ffb08a"/><stop offset="0.55" stop-color="#ee4a2a"/><stop offset="1" stop-color="#a81c10"/></radialGradient>
<linearGradient id="eh" x1="0" y1="0" x2="0.4" y2="1"><stop offset="0" stop-color="#ff6a82"/><stop offset="1" stop-color="#c8102e"/></linearGradient>`;
const EL = "#3a2000";
const eFace = (fill = "url(#ef)") => `<circle cx="12" cy="12" r="10.6" fill="${fill}" stroke="#7a4a00" stroke-width="1.2"/>`;
const eEyes = (ry = 1.9) => `<ellipse cx="8.4" cy="9.6" rx="1.4" ry="${ry}" fill="${EL}"/><ellipse cx="15.6" cy="9.6" rx="1.4" ry="${ry}" fill="${EL}"/>`;
const eLine = (d, w = 1.5, c = EL) => `<path d="${d}" stroke="${c}" stroke-width="${w}" fill="none" stroke-linecap="round" stroke-linejoin="round"/>`;
const eGrin = `<path d="M6.5 13 H17.5 Q17 19.5 12 19.5 Q7 19.5 6.5 13 Z" fill="#6a1a10" stroke="${EL}" stroke-width="1"/><path d="M7.1 13.4 H16.9 V14.8 H7.1 Z" fill="#fff"/>`;
const eTear = (x, y) => `<path d="M${x} ${y} Q${x - 2} ${y + 3} ${x} ${y + 4} Q${x + 2} ${y + 3} ${x} ${y} Z" fill="#5ac8ff" stroke="#1a6aa0" stroke-width="0.6"/>`;
const eHeart = (cx, cy, s, fill = "url(#eh)") => `<path transform="translate(${cx} ${cy}) scale(${s}) translate(-12 -12)" d="M12 21 C4 15.5 1.5 11 3 7 C4.6 3 9.6 2.8 12 6.6 C14.4 2.8 19.4 3 21 7 C22.5 11 20 15.5 12 21 Z" fill="${fill}" stroke="#6a0010" stroke-width="${1.2 / s}"/>`;
const eThumb = `<rect x="3" y="11" width="4.2" height="9.4" rx="1" fill="#3a7ad8" stroke="#16306a" stroke-width="1"/>
  <path d="M7.2 11.4 L9.8 10.8 L10.4 4.8 Q11 2.6 12.8 3.4 Q14 4.2 13.6 6.6 L13 10.6 H18.2 Q20 10.8 19.8 12.6 L18.8 18.8 Q18.4 20.4 16.8 20.4 H7.2 Z" fill="url(#ef)" stroke="#7a4a00" stroke-width="1.1" stroke-linejoin="round"/>
  ${eLine("M13 13.6 H19.4 M13 16.4 H19 M13 19 H18.4", 0.9, "#7a4a00")}`;
const eStar = (() => {
  let p = "";
  for (let k = 0; k < 10; k++) { const r = k % 2 ? 4.6 : 10.6, a = -Math.PI / 2 + k * Math.PI / 5; p += (k ? "L" : "M") + (12 + r * Math.cos(a)).toFixed(2) + " " + (12.6 + r * Math.sin(a)).toFixed(2) + " "; }
  return p + "Z";
})();
const emojis = [
  /* 0 smile */  eFace() + eEyes() + eLine("M7 14 Q12 18.5 17 14"),
  /* 1 grin */   eFace() + eEyes() + eGrin,
  /* 2 laugh */  eFace() + eLine("M6 10 Q8.4 7.2 10.8 10 M13.2 10 Q15.6 7.2 18 10") + eGrin + eTear(3.4, 10) + eTear(20.6, 10),
  /* 3 wink */   eFace() + `<ellipse cx="8.4" cy="9.6" rx="1.4" ry="1.9" fill="${EL}"/>` + eLine("M13.4 9.8 Q15.6 11.6 17.8 9.8") + eLine("M7 14 Q12 18.5 17 14"),
  /* 4 tongue */ eFace() + eEyes() + `<path d="M10 14.8 Q10 20.4 12.6 20.4 Q15.2 20.4 15.2 14.8 Z" fill="#ff5a7a" stroke="#8a1a30" stroke-width="0.9"/>` + eLine("M7.4 14 Q12 16.6 16.6 14"),
  /* 5 love */   eFace() + eHeart(8.2, 9.6, 0.27) + eHeart(15.8, 9.6, 0.27) + eGrin,
  /* 6 cool */   eFace() + `<path d="M4.2 7.8 H19.8 V9.4 Q19.4 13.4 15.8 13.2 Q13 13 12.6 10 H11.4 Q11 13 8.2 13.2 Q4.6 13.4 4.2 9.4 Z" fill="#1a1a2a" stroke="#000" stroke-width="0.6"/>` + eLine("M6 9.4 L8 9.4 M14 9.4 L16 9.4", 0.9, "#8aa0ff") + eLine("M8 15.6 Q12.4 18.6 16.6 14.8"),
  /* 7 wow */    eFace() + eEyes(2.3) + eLine("M6.4 5.6 Q8.4 4.4 10.4 5.6 M13.6 5.6 Q15.6 4.4 17.6 5.6", 1.1) + `<ellipse cx="12" cy="16.2" rx="2.5" ry="3.1" fill="#6a1a10" stroke="${EL}" stroke-width="1"/>`,
  /* 8 meh */    eFace() + eEyes() + eLine("M8 15.6 H16"),
  /* 9 sad */    eFace() + eEyes() + eLine("M6.4 7.6 L10 5.8 M17.6 7.6 L14 5.8", 1.1) + eLine("M7.6 17.4 Q12 13.4 16.4 17.4"),
  /* 10 cry */   eFace() + eLine("M6.4 9.4 Q8.4 11 10.4 9.4 M13.6 9.4 Q15.6 11 17.6 9.4") +
                 `<path d="M7 10.6 H9.8 V21 H7 Z M14.2 10.6 H17 V21 H14.2 Z" fill="#5ac8ff" opacity="0.9"/>` + `<ellipse cx="12" cy="16.4" rx="2.2" ry="2.6" fill="#6a1a10" stroke="${EL}" stroke-width="0.9"/>`,
  /* 11 angry */ eFace("url(#ea)") + eLine("M5.4 6.2 L10.4 8.8 M18.6 6.2 L13.6 8.8", 1.7) + `<ellipse cx="8.6" cy="11" rx="1.4" ry="1.6" fill="${EL}"/><ellipse cx="15.4" cy="11" rx="1.4" ry="1.6" fill="${EL}"/>` + eLine("M7.6 18 Q12 14.6 16.4 18", 1.7),
  /* 12 skull */ `<path d="M12 2 C6.6 2 3.4 5.8 3.4 10.4 C3.4 13.4 4.8 15.4 7 16.4 V20.4 Q7 21.6 8.2 21.6 H15.8 Q17 21.6 17 20.4 V16.4 C19.2 15.4 20.6 13.4 20.6 10.4 C20.6 5.8 17.4 2 12 2 Z" fill="#f2eee2" stroke="#5a5048" stroke-width="1.1"/>
                 <ellipse cx="8.4" cy="10.8" rx="2.5" ry="2.7" fill="#2a2420"/><ellipse cx="15.6" cy="10.8" rx="2.5" ry="2.7" fill="#2a2420"/><path d="M12 13.2 L10.8 15.6 H13.2 Z" fill="#2a2420"/>` + eLine("M10 17.6 V21.4 M12 17.6 V21.4 M14 17.6 V21.4", 0.9, "#5a5048"),
  /* 13 heart */ eHeart(12, 12, 1) + `<ellipse cx="7.4" cy="7.6" rx="2" ry="1.3" fill="#fff" opacity="0.6" transform="rotate(-35 7.4 7.6)"/>`,
  /* 14 broken heart */ eHeart(12, 12, 1) + eLine("M12 6.6 L10.4 10.2 L13.4 13.2 L11 16.6 L12 21", 1.8, "#4a0010"),
  /* 15 thumbs up */   eThumb,
  /* 16 thumbs down */ `<g transform="rotate(180 12 12)">${eThumb}</g>`,
  /* 17 fire */  `<path d="M12 1.6 C14 6 19 8.4 18.6 14.2 C18.2 19.2 15.2 22 12 22 C8.4 22 5.4 19.4 5.4 14.6 C5.4 11 7.6 9.6 8.6 7.4 C9 10 10 11 10.8 11.2 C10.4 7.6 11 4.4 12 1.6 Z" fill="#ff5a1a" stroke="#a02000" stroke-width="1"/>
                 <path d="M12 10 C13.6 13 16 14.6 15.6 17.6 C15.3 19.9 13.8 21 12 21 C10 21 8.6 19.8 8.6 17.7 C8.6 15.7 10.2 14.8 10.8 13.4 C11.6 14.6 12.4 12.6 12 10 Z" fill="#ffd23a"/>`,
  /* 18 star */  `<path d="${eStar}" fill="url(#ef)" stroke="#a06a00" stroke-width="1.1" stroke-linejoin="round"/>`,
  /* 19 party */ `<path d="M3 21.4 L8 8.4 L15.8 16.2 Z" fill="#ffb02a" stroke="#8a4a00" stroke-width="1" stroke-linejoin="round"/>` + eLine("M5 16.2 L10.6 19 M6.6 12 L13 18", 1.4, "#e83a6a") +
                 eLine("M11 7 Q12.6 3 15 4.6 M15.6 10 Q18 7.6 21 9", 1.2, "#3a8ae8") + `<rect x="17" y="2.4" width="2.4" height="2.4" fill="#5ad83a" transform="rotate(25 18 3.6)"/><circle cx="20.6" cy="13.4" r="1.3" fill="#e83a6a"/><circle cx="9.6" cy="3" r="1.2" fill="#ffd23a"/><rect x="18.4" y="17.4" width="2.2" height="2.2" fill="#3a8ae8" transform="rotate(-20 19.5 18.5)"/>`,
  /* 20 eyes */  `<ellipse cx="7.6" cy="12" rx="4.4" ry="6.6" fill="#fff" stroke="#3a3a4a" stroke-width="1.1"/><ellipse cx="16.4" cy="12" rx="4.4" ry="6.6" fill="#fff" stroke="#3a3a4a" stroke-width="1.1"/>
                 <circle cx="9.4" cy="12.8" r="2.4" fill="#1a1a2a"/><circle cx="18.2" cy="12.8" r="2.4" fill="#1a1a2a"/><circle cx="10.2" cy="12" r="0.8" fill="#fff"/><circle cx="19" cy="12" r="0.8" fill="#fff"/>`,
  /* 21 snake */ eLine("M4 19.4 Q4 15.4 8.4 15.4 H15 Q19.6 15.4 19.6 11.4 Q19.6 7.6 15.4 7.6 H11.6", 5.4, C.snakeDark) + eLine("M4 19.4 Q4 15.4 8.4 15.4 H15 Q19.6 15.4 19.6 11.4 Q19.6 7.6 15.4 7.6 H11.6", 3.6, C.snake) +
                 `<path d="M7.6 6.6 L4.4 5.8 M4.4 5.8 L3 4.6 M4.4 5.8 L3 7" stroke="#e8102a" stroke-width="0.9" fill="none" stroke-linecap="round"/><ellipse cx="10.2" cy="7.6" rx="3.8" ry="3.2" fill="${C.snake}" stroke="${C.snakeDark}" stroke-width="1"/><circle cx="9.6" cy="6.4" r="1.3" fill="#fff"/><circle cx="9.3" cy="6.4" r="0.7" fill="#000"/>`,
  /* 22 gem */   `<path d="M6.4 3.6 H17.6 L22 9 L12 21.4 L2 9 Z" fill="#5ae0ff" stroke="#1a6aa0" stroke-width="1.1" stroke-linejoin="round"/>` + eLine("M2 9 H22 M8.4 3.6 L10 9 L12 21.4 M15.6 3.6 L14 9 L12 21.4", 0.8, "#1a6aa0") + `<path d="M7 4.4 L9 8.4 H4.4 Z" fill="#fff" opacity="0.6"/>`,
  /* 23 100 */   `<g transform="skewX(-10) translate(2 0)">` + eLine("M2.6 6.6 L5 4.6 V15.4", 2.2, "#e8102a") + `<ellipse cx="10.4" cy="10" rx="2.8" ry="5.2" fill="none" stroke="#e8102a" stroke-width="2.2"/><ellipse cx="17.6" cy="10" rx="2.8" ry="5.2" fill="none" stroke="#e8102a" stroke-width="2.2"/></g>` +
                 eLine("M3 18.4 H21 M5 21.2 H19", 1.6, "#e8102a"),
];
emojis.forEach((body, i) => save("emoji_" + i, 24, 24, body, emojiDefs));

// ======================= Captain Octavius, half size: body only (arms are drawn in code) =======================
// 220 x 160, origin (110, 100) = the middle of his body; his arms grow from his lower edge.
// Frames: idle, wind-up (eye blazing), hurt.
function octobody(f) {
  let s = `<g transform="translate(-30,20) scale(0.5)">${octopirate(f === 2 ? 6 : 0, true)}</g>`;
  if (f === 1) s += `<circle cx="122" cy="106" r="9" fill="#ff3a1a" opacity="0.55"/><circle cx="122" cy="107" r="4" fill="#ffe0a0"/>`;
  return s;
}
for (let f = 0; f < 3; f++) save("octobody_" + f, 220, 160, octobody(f));
// A cutlass, hilt at the origin (4, 6), blade pointing right.
save("spr_cutlass", 46, 12,
  `<path d="M6 6 L38 4 Q45 5 44 7 L8 9 Z" fill="#e8ecf4" stroke="#2a2a30" stroke-width="1.4"/>
   <path d="M10 6 L38 5" stroke="#ffffff" stroke-width="1" opacity="0.9"/>
   <path d="M5 1 Q2 6 5 11" stroke="#e0b030" stroke-width="2.6" fill="none" stroke-linecap="round"/>
   <rect x="0" y="4.5" width="6" height="3.4" rx="1.2" fill="#6a3a1a" stroke="#2a1406" stroke-width="0.8"/>`);

// ======================= Level 11: Buccaneer Bay =======================
// ---------- Tiles: the beach tiles, then coastal rock (7 more: top, body A, body B, top-left,
// top-right, underside, single column) ----------
const RK = { rock: "#9a948a", light: "#d4cec2", dark: "#5e584e", line: "#3a342c", moss: "#5aa83a" };
const rockBody = (seed) => {
  let r = `<rect width="32" height="32" fill="${RK.dark}"/>`;
  const sets = [[[9, 9, 9, 7], [24, 10, 7, 8], [8, 24, 8, 7], [23, 25, 8, 6]], [[8, 8, 7, 7], [22, 7, 9, 6], [12, 22, 10, 8], [27, 24, 5, 7]]];
  sets[seed].forEach(([x, y, rx, ry]) => {
    r += `<path d="M${x - rx} ${y} L${x - rx * 0.4} ${y - ry} L${x + rx * 0.6} ${y - ry * 0.8} L${x + rx} ${y + ry * 0.2} L${x + rx * 0.3} ${y + ry} L${x - rx * 0.7} ${y + ry * 0.8} Z" fill="${RK.rock}" stroke="${RK.line}" stroke-width="1.4"/>
      <path d="M${x - rx * 0.4} ${y - ry * 0.6} L${x + rx * 0.4} ${y - ry * 0.6}" stroke="${RK.light}" stroke-width="1.6" opacity="0.8"/>`;
  });
  return r;
};
const rockTop = (left, right) => `<path d="M${left ? 4 : 0} 2 Q16 -1 ${right ? 28 : 32} 2 L${right ? 30 : 32} 8 L${left ? 2 : 0} 8 Z" fill="${RK.light}" stroke="${RK.line}" stroke-width="1.6"/>
  <path d="M${left ? 4 : 0} 8 H${right ? 28 : 32}" stroke="${RK.line}" stroke-width="1.4"/>
  <path d="M6 3 q3 -4 6 0 M20 2 q2 -3 5 0" stroke="${RK.moss}" stroke-width="2.4" fill="none" stroke-linecap="round"/>
  ${left ? `<rect x="0" y="0" width="3" height="32" fill="${RK.line}" opacity="0.5"/>` : ""}${right ? `<rect x="29" y="0" width="3" height="32" fill="${RK.line}" opacity="0.5"/>` : ""}`;
const rockTiles = [
  rockBody(0) + rockTop(false, false),
  rockBody(0),
  rockBody(1),
  rockBody(1) + rockTop(true, false),
  rockBody(0) + rockTop(false, true),
  rockBody(1) + `<rect x="0" y="22" width="32" height="10" fill="#2a2620" opacity="0.5"/>`,
  rockBody(0) + rockTop(true, true),
];
const beach2 = beachTiles.concat(rockTiles);
save("spr_tiles_beach2", 32 * beach2.length, 32,
  beach2.map((t, i) => `<g transform="translate(${i * 32},0)" clip-path="url(#cell)">${t}</g>`).join(""),
  recolorBeach(stoneGrad) + `<clipPath id="cell"><rect x="0" y="0" width="32" height="32"/></clipPath>`);

// ---------- A big tropical bush (pirates hide in them). Drawn in 70 x 44; saved in 110 x 64
// (everything 20 px right and down, so the leaves aren't cut off), origin (55, 64). ----------
save("spr_beachbush", 110, 64,
  `<g transform="translate(20 20)">${[[-24, 8, -40], [-14, 2, -20], [0, 0, 0], [14, 2, 20], [24, 8, 40], [-30, 18, -60], [30, 18, 60]].map(([dx, dy, r]) =>
    `<g transform="rotate(${r} ${35 + dx * 0.3} 44)"><path d="M${35 + dx * 0.3} 44 Q${35 + dx - 10} ${dy + 14} ${35 + dx} ${dy + 2} Q${35 + dx + 10} ${dy + 14} ${35 + dx * 0.3} 44 Z" fill="#2e8a3a" stroke="#14501e" stroke-width="1.4"/>
     <path d="M${35 + dx * 0.3} 44 L${35 + dx} ${dy + 4}" stroke="#7ad85a" stroke-width="1"/></g>`).join("")}
   <ellipse cx="35" cy="34" rx="30" ry="12" fill="#3aa83a" stroke="#14501e" stroke-width="1.6"/>
   <circle cx="20" cy="30" r="3" fill="#ff5a8a"/><circle cx="50" cy="28" r="3" fill="#ffd23a"/><circle cx="38" cy="36" r="2.6" fill="#ff5a8a"/></g>`);

// ---------- Pirates (alive this time): walk A, walk B, leaping, slashing, peeking out of a
// bush, hidden (empty). 60 x 58, origin (28, 34), facing right; feet at y 56. ----------
function pirate(f) {
  if (f === 5) return "";
  const line = "#2a1408";
  if (f === 4) {
    // Just the eyes and the top of the bandana, between the leaves of the bush.
    return `<path d="M14 30 Q14 20 28 20 Q42 20 42 30 Z" fill="#d8303a" stroke="${line}" stroke-width="1.4"/>
      <ellipse cx="28" cy="34" rx="13" ry="6" fill="#e8b088"/>
      <circle cx="23" cy="33" r="3" fill="#fff" stroke="${line}" stroke-width="1"/><circle cx="24" cy="33" r="1.5" fill="#111"/>
      <circle cx="33" cy="33" r="3" fill="#fff" stroke="${line}" stroke-width="1"/><circle cx="34" cy="33" r="1.5" fill="#111"/>
      <path d="M19 29 l6 2 M37 29 l-6 2" stroke="${line}" stroke-width="1.6"/>
      ${[[12, 38, -30], [22, 40, -10], [34, 40, 10], [44, 38, 30]].map(([x, y, r]) => `<g transform="rotate(${r} ${x} ${y})"><path d="M${x} ${y + 6} Q${x - 6} ${y} ${x} ${y - 8} Q${x + 6} ${y} ${x} ${y + 6} Z" fill="#2e8a3a" stroke="#14501e" stroke-width="1"/></g>`).join("")}`;
  }
  const legs = f === 0 ? "M24 44 L20 55 M32 44 L37 55" : f === 1 ? "M24 44 L27 55 M32 44 L30 55" : f === 2 ? "M24 44 L16 50 M32 44 L40 48" : "M24 44 L17 55 M32 44 L40 55";
  let s = `<path d="${legs}" stroke="#2a4a9a" stroke-width="7" stroke-linecap="round"/>`;
  const feet = f === 2 ? [[14, 50], [42, 48]] : (f === 0 ? [[19, 55], [38, 55]] : f === 1 ? [[27, 55], [30, 55]] : [[16, 55], [41, 55]]);
  feet.forEach(([x, y]) => { s += `<ellipse cx="${x + 2}" cy="${y}" rx="5" ry="3" fill="#1a1010"/>`; });
  // Striped shirt, belt.
  s += `<path d="M18 22 Q28 18 38 22 L38 44 L18 44 Z" fill="#fff" stroke="${line}" stroke-width="1.5"/>
    <path d="M18 27 H38 M18 32 H38 M18 37 H38" stroke="#d8303a" stroke-width="2.4"/>
    <rect x="17" y="40" width="22" height="4" fill="#1a1010"/><rect x="25" y="39.5" width="5" height="5" fill="#e0b030" stroke="${line}" stroke-width="0.8"/>`;
  // The arm and cutlass.
  if (f === 3) s += `<path d="M36 26 L48 28" stroke="#e8b088" stroke-width="5" stroke-linecap="round"/><path d="M48 28 L60 26" stroke="#2a2a30" stroke-width="4.5" stroke-linecap="round"/><path d="M48 28 L60 26" stroke="#e8ecf4" stroke-width="2.6" stroke-linecap="round"/><path d="M47 24 V32" stroke="#e0b030" stroke-width="2.4"/>`;
  else if (f === 2) s += `<path d="M36 24 L44 12" stroke="#e8b088" stroke-width="5" stroke-linecap="round"/><path d="M44 12 L54 1" stroke="#2a2a30" stroke-width="4.5" stroke-linecap="round"/><path d="M44 12 L54 1" stroke="#e8ecf4" stroke-width="2.6" stroke-linecap="round"/><path d="M41 10 L47 15" stroke="#e0b030" stroke-width="2.4"/>`;
  else s += `<path d="M36 25 L44 32" stroke="#e8b088" stroke-width="5" stroke-linecap="round"/><path d="M44 32 L52 18" stroke="#2a2a30" stroke-width="4.5" stroke-linecap="round"/><path d="M44 32 L52 18" stroke="#e8ecf4" stroke-width="2.6" stroke-linecap="round"/><path d="M41 31 L47 33" stroke="#e0b030" stroke-width="2.4"/>`;
  s += `<path d="M20 25 L${f === 2 ? 12 : 14} ${f === 2 ? 14 : 34}" stroke="#e8b088" stroke-width="5" stroke-linecap="round"/>`;
  // The head: red bandana, black beard, an earring, a scowl.
  s += `<circle cx="28" cy="13" r="9" fill="#e8b088" stroke="${line}" stroke-width="1.5"/>
    <path d="M19 12 Q19 3 28 3 Q37 3 37 12 Z" fill="#d8303a" stroke="${line}" stroke-width="1.4"/>
    <path d="M19 9 L12 6 L14 13 Z" fill="#d8303a" stroke="${line}" stroke-width="1.1"/>
    <circle cx="23" cy="6" r="1" fill="#fff"/><circle cx="31" cy="5" r="1" fill="#fff"/>
    <path d="M21 15 Q22 25 28 24 Q34 25 35 15 Q32 19 28 19 Q24 19 21 15 Z" fill="#1a1010"/>
    <circle cx="31" cy="12" r="2" fill="#fff" stroke="${line}" stroke-width="0.8"/><circle cx="31.6" cy="12.2" r="1" fill="#111"/>
    <path d="M28 9 L34 11" stroke="${line}" stroke-width="1.6"/><path d="M36 13 q2 1 1 3" stroke="${line}" stroke-width="1.4" fill="#e8b088"/>
    <circle cx="20" cy="16" r="1.6" fill="none" stroke="#e0b030" stroke-width="1.1"/>`;
  return s;
}
for (let f = 0; f < 6; f++) save("pirate_" + f, 60, 58, pirate(f));

// ---------- The boss: a huge maniac mosquito with a missile launcher strapped to its tail ----------
// Frames: wings up, wings down, launching, dashing, dazed, aiming. 240 x 170, origin (120, 85),
// facing right.
function skeeter(f) {
  const line = "#1e0e0a";
  const tilt = f === 3 ? 22 : 0;
  let s = "";
  // Wings (behind).
  const wingsUp = f === 0 || f === 2 || f === 5;
  if (f === 3) s += `<ellipse cx="90" cy="54" rx="60" ry="14" fill="#e0f2ff" opacity="0.55" stroke="#7a9ab8" stroke-width="2" transform="rotate(-8 90 54)"/>`;
  else if (wingsUp) s += `<ellipse cx="96" cy="30" rx="56" ry="20" fill="#e0f2ff" opacity="0.6" stroke="#7a9ab8" stroke-width="2" transform="rotate(-28 96 30)"/>
      <ellipse cx="112" cy="26" rx="46" ry="16" fill="#e0f2ff" opacity="0.5" stroke="#7a9ab8" stroke-width="2" transform="rotate(-12 112 26)"/>`;
  else s += `<ellipse cx="92" cy="92" rx="56" ry="16" fill="#e0f2ff" opacity="0.6" stroke="#7a9ab8" stroke-width="2" transform="rotate(14 92 92)"/>
      <ellipse cx="110" cy="86" rx="46" ry="13" fill="#e0f2ff" opacity="0.5" stroke="#7a9ab8" stroke-width="2" transform="rotate(4 110 86)"/>`;
  if (f === 5) s += `<ellipse cx="96" cy="30" rx="64" ry="26" fill="#ffffff" opacity="0.25" transform="rotate(-28 96 30)"/>`;
  // Legs, long and striped.
  const lg = f === 3 ? [[100, 96, 70, 130, 40, 150], [116, 98, 96, 136, 70, 160], [128, 96, 124, 132, 104, 164]] : [[100, 96, 84, 128, 80, 166], [116, 98, 118, 132, 112, 168], [128, 96, 148, 126, 152, 162]];
  lg.forEach(([x1, y1, x2, y2, x3, y3]) => {
    s += `<path d="M${x1} ${y1} L${x2} ${y2} L${x3} ${y3}" stroke="${line}" stroke-width="5" fill="none" stroke-linejoin="round"/>
      <path d="M${x1} ${y1} L${x2} ${y2} L${x3} ${y3}" stroke="#c8a070" stroke-width="2.6" fill="none" stroke-dasharray="5 4" stroke-linejoin="round"/>`;
  });
  // The abdomen, swollen with blood, and the launcher strapped to its tail.
  s += `<path d="M96 80 Q60 104 22 98 Q4 88 14 72 Q40 58 96 70 Z" fill="url(#blood)" stroke="${line}" stroke-width="3"/>
    <path d="M30 70 Q28 84 32 98 M46 66 Q44 84 48 102 M62 66 Q60 84 64 102 M78 68 Q76 84 80 98" stroke="#5a1a14" stroke-width="2.6" fill="none" opacity="0.8"/>
    <ellipse cx="44" cy="76" rx="14" ry="5" fill="#ffb0a0" opacity="0.6"/>`;
  s += `<g transform="rotate(-10 30 60)"><rect x="14" y="34" width="34" height="34" rx="4" fill="#4a6a32" stroke="${line}" stroke-width="2.4"/>
    ${[18, 28, 38].map((x) => `<rect x="${x}" y="28" width="8" height="10" rx="1" fill="#2e3e20" stroke="${line}" stroke-width="1.4"/>${f !== 2 ? `<path d="M${x + 1} 30 L${x + 4} 22 L${x + 7} 30 Z" fill="#d82a2a" stroke="${line}" stroke-width="1"/>` : ""}`).join("")}
    <path d="M14 46 H48 M14 56 H48" stroke="#2e3e20" stroke-width="2"/><path d="M20 66 L18 76 M40 66 L44 76" stroke="#8a6a3a" stroke-width="3"/>
    <circle cx="24" cy="50" r="2.4" fill="#e8d040"/><path d="M30 46 l4 6 l4 -6" stroke="#e8d040" stroke-width="1.6" fill="none"/></g>`;
  if (f === 2) s += `<g transform="rotate(-10 30 60)"><path d="M14 26 Q31 -6 48 26 Q40 12 31 14 Q22 12 14 26 Z" fill="#ffb02a" stroke="#ff6a1a" stroke-width="2"/><circle cx="20" cy="10" r="7" fill="#c8c0b8" opacity="0.7"/><circle cx="40" cy="6" r="9" fill="#c8c0b8" opacity="0.6"/></g>`;
  // Thorax and head (tilted down while dashing).
  let h = `<ellipse cx="118" cy="76" rx="26" ry="20" fill="#6a4a30" stroke="${line}" stroke-width="3"/>
    <path d="M104 64 Q118 58 132 64" stroke="#a87a50" stroke-width="3" fill="none"/>`;
  const hx = 160, hy = 70;
  h += `<circle cx="${hx}" cy="${hy}" r="22" fill="#7a5638" stroke="${line}" stroke-width="3"/>`;
  // The needle, dripping.
  if (f === 4) h += `<path d="M${hx + 16} ${hy + 12} Q${hx + 34} ${hy + 36} ${hx + 30} ${hy + 58}" stroke="${line}" stroke-width="5" fill="none" stroke-linecap="round"/><path d="M${hx + 16} ${hy + 12} Q${hx + 34} ${hy + 36} ${hx + 30} ${hy + 58}" stroke="#8a6a50" stroke-width="2" fill="none"/>`;
  else h += `<path d="M${hx + 18} ${hy + 8} L238 ${hy + (f === 5 ? 4 : 14)}" stroke="${line}" stroke-width="5" stroke-linecap="round"/><path d="M${hx + 18} ${hy + 8} L238 ${hy + (f === 5 ? 4 : 14)}" stroke="#8a6a50" stroke-width="2"/>
      <path d="M226 ${hy + 16} q2 6 0 9 q-3 -2 0 -9 Z M206 ${hy + 16} q2 7 0 11 q-3 -3 0 -11 Z" fill="#d81a1a"/>`;
  // Antennae.
  h += `<path d="M${hx - 4} ${hy - 20} Q${hx - 10} ${hy - 46} ${hx + 6} ${hy - 58} M${hx + 8} ${hy - 20} Q${hx + 14} ${hy - 44} ${hx + 32} ${hy - 50}" stroke="${line}" stroke-width="2.4" fill="none"/>`;
  // The eyes: huge, bulging and bloodshot, pupils pinned, looking two ways (or spinning).
  const eyeAt = (x, y, r, px, py) => {
    let e = `<circle cx="${x}" cy="${y}" r="${r}" fill="#fff8e8" stroke="${line}" stroke-width="2.4"/>`;
    for (let k = 0; k < 6; k++) { const a = k * 1.05 + 0.3; e += `<path d="M${x + Math.cos(a) * r * 0.95} ${y + Math.sin(a) * r * 0.95} q${-Math.cos(a) * 4} ${-Math.sin(a) * 2} ${-Math.cos(a) * r * 0.45} ${-Math.sin(a) * r * 0.45}" stroke="#e02a2a" stroke-width="1.2" fill="none"/>`; }
    if (f === 4) e += `<path d="M${x} ${y} m-5 0 a5 5 0 1 1 5 5 a8 8 0 1 1 -8 -8" stroke="${line}" stroke-width="1.8" fill="none"/>`;
    else e += `<circle cx="${x + px}" cy="${y + py}" r="${f === 5 ? 2.6 : 3.6}" fill="#d81a1a"/><circle cx="${x + px}" cy="${y + py}" r="${f === 5 ? 1.2 : 1.8}" fill="#000"/>`;
    return e;
  };
  h += eyeAt(hx - 2, hy - 8, 14, 5, -3) + eyeAt(hx + 18, hy - 4, 12, -2, 4);
  // Wild eyebrows and a manic grin of little fangs under the needle.
  if (f !== 4) h += `<path d="M${hx - 18} ${hy - 26} L${hx + 6} ${hy - 18} M${hx + 30} ${hy - 20} L${hx + 10} ${hy - 14}" stroke="${line}" stroke-width="4" stroke-linecap="round"/>
      <path d="M${hx - 12} ${hy + 10} Q${hx + 2} ${hy + 22} ${hx + 16} ${hy + 12}" stroke="${line}" stroke-width="2.4" fill="#5a0a0a"/>
      <path d="M${hx - 8} ${hy + 13} l2 4 l2 -3 l2 4 l2 -3 l2 4 l2 -3 l2 3" stroke="#fff" stroke-width="1.4" fill="none"/>`;
  else h += `<path d="M${hx - 10} ${hy + 14} q6 -4 12 0 q6 4 12 0" stroke="${line}" stroke-width="2.4" fill="none"/>
      ${[[hx - 20, hy - 40], [hx + 6, hy - 50], [hx + 30, hy - 40]].map(([x, y]) => `<path d="M${x} ${y - 6} l1.8 4 4.2 .4 -3.2 2.8 1 4.2 -3.8 -2.2 -3.8 2.2 1 -4.2 -3.2 -2.8 4.2 -.4 Z" fill="#ffe04a" stroke="${line}" stroke-width="1"/>`).join("")}`;
  s += `<g transform="rotate(${tilt} 118 76)">${h}</g>`;
  if (f === 5) s += `<circle cx="158" cy="62" r="34" fill="#ff2a2a" opacity="0.18"/>`;
  return s;
}
const skeeterDefs = `<radialGradient id="blood" cx="0.45" cy="0.4" r="0.7"><stop offset="0" stop-color="#ff7a6a"/><stop offset="0.6" stop-color="#c8281e"/><stop offset="1" stop-color="#7a0e0a"/></radialGradient>`;
for (let f = 0; f < 6; f++) save("skeeter_" + f, 240, 170, skeeter(f), skeeterDefs);
// A missile (nose pointing right), 44 x 18, origin (22, 9).
save("spr_missile", 44, 18,
  `<path d="M0 9 L8 4 L8 14 Z" fill="#ffb02a"/><path d="M2 9 L8 6.5 L8 11.5 Z" fill="#fff2a0"/>
   <path d="M8 5 H32 Q42 6 43 9 Q42 12 32 13 H8 Z" fill="#c8ccd4" stroke="#2a2a30" stroke-width="1.4"/>
   <path d="M32 5 Q42 6 43 9 Q42 12 32 13 Z" fill="#d82a2a" stroke="#2a2a30" stroke-width="1.2"/>
   <path d="M8 5 L4 0 L14 5 Z M8 13 L4 18 L14 13 Z" fill="#d82a2a" stroke="#2a2a30" stroke-width="1"/>
   <path d="M12 7 H30" stroke="#fff" stroke-width="1.2" opacity="0.8"/>`);

// =====================================================================================
// ---------- Combo moves for everyone: speed blocks, the super gem, the partner's crate ----------
// A speed block, 32 x 32: dark steel-blue stone with glowing orange chevrons. Only a snake
// flung by SNUG-ATTACK is fast enough to smash it.
save("spr_speedblock", 32, 32,
  `<rect x="1" y="1" width="30" height="30" rx="3" fill="url(#sbk)" stroke="#0e1424" stroke-width="2"/>
   <path d="M3 10 L29 10 M3 22 L29 22" stroke="#2a3654" stroke-width="1.4"/>
   <path d="M7 9 L14 16 L7 23 M16 9 L23 16 L16 23" stroke="#ff8a1c" stroke-width="4" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
   <path d="M7 9 L14 16 L7 23 M16 9 L23 16 L16 23" stroke="#ffe28a" stroke-width="1.6" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
   <circle cx="5" cy="5" r="1.6" fill="#8a9ac0"/><circle cx="27" cy="5" r="1.6" fill="#8a9ac0"/>
   <circle cx="5" cy="27" r="1.6" fill="#8a9ac0"/><circle cx="27" cy="27" r="1.6" fill="#8a9ac0"/>`,
  `<linearGradient id="sbk" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4a5a80"/><stop offset="1" stop-color="#26304e"/></linearGradient>`);

// The super gem (worth 10 gems), 34 x 34, origin centre: a big golden-pink gem.
save("spr_super_gem", 34, 34,
  `<path d="M17 2 L31 13 L17 32 L3 13 Z" fill="url(#sgm)" stroke="#7a3a00" stroke-width="2"/>
   <path d="M3 13 L31 13 M9 13 L17 2 L25 13 L17 32 Z" stroke="#7a3a00" stroke-width="1.2" fill="none"/>
   <path d="M10 12 L17 4 L15 12 Z" fill="#fff6d0"/><path d="M17 27 L23 15 L19 15 Z" fill="#ffd060" opacity="0.7"/>
   <path d="M29 3 l1 3 3 1 -3 1 -1 3 -1 -3 -3 -1 3 -1 Z" fill="#fff"/>`,
  `<linearGradient id="sgm" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#fff2a0"/><stop offset="0.45" stop-color="#ffb020"/><stop offset="1" stop-color="#ff4a8a"/></linearGradient>`);

// The partner's crate, 36 x 32, origin (18, 32): planks, a cross brace and a snake stencil.
save("spr_crate", 36, 32,
  `<rect x="1" y="1" width="34" height="30" rx="2" fill="#c08a4a" stroke="#4a2a10" stroke-width="2"/>
   <path d="M1 11 H35 M1 21 H35" stroke="#8a5a28" stroke-width="1.6"/>
   <path d="M4 4 L32 28 M32 4 L4 28" stroke="#8a5a28" stroke-width="3"/>
   <rect x="1" y="1" width="34" height="30" rx="2" fill="none" stroke="#4a2a10" stroke-width="2"/>
   <rect x="2" y="2" width="5" height="28" fill="#a87238"/><rect x="29" y="2" width="5" height="28" fill="#a87238"/>
   <circle cx="18" cy="16" r="7" fill="#fff4d8" stroke="#4a2a10" stroke-width="1.4"/>
   <path d="M14 18 Q18 11 22 15 Q20 19 16 18" fill="none" stroke="#2a8a2a" stroke-width="2"/>
   <circle cx="20.5" cy="14" r="1" fill="#111"/>`);

// A log gate, made of 44 x 32 pieces stacked up: frame 0 a log section with an iron band,
// frame 1 the sharpened tops. Origin (22, 32).
function gatePiece(top) {
  let s = "";
  for (let i = 0; i < 3; i++) {
    const x = 2 + i * 14;
    if (top) s += `<path d="M${x} 32 L${x} 12 L${x + 6} 2 L${x + 12} 12 L${x + 12} 32 Z" fill="#8a5a2c" stroke="#3a2008" stroke-width="2"/>
      <path d="M${x + 3} 30 L${x + 3} 14" stroke="#a8743c" stroke-width="2"/>`;
    else s += `<rect x="${x}" y="0" width="12" height="32" fill="#8a5a2c" stroke="#3a2008" stroke-width="2"/>
      <path d="M${x + 3} 2 L${x + 3} 30" stroke="#a8743c" stroke-width="2"/><path d="M${x + 8} 6 q2 4 0 8" stroke="#5a3a18" stroke-width="1.2" fill="none"/>`;
  }
  if (!top) s += `<rect x="0" y="12" width="44" height="7" fill="#4a4a52" stroke="#1a1a20" stroke-width="1.5"/>
    <circle cx="8" cy="15.5" r="1.6" fill="#9a9aa8"/><circle cx="22" cy="15.5" r="1.6" fill="#9a9aa8"/><circle cx="36" cy="15.5" r="1.6" fill="#9a9aa8"/>`;
  return s;
}
save("gate_0", 44, 32, gatePiece(false));
save("gate_1", 44, 32, gatePiece(true));

// A lever, drawn in 32 x 44, saved in 48 x 44 (8 px right, so the leaning lever isn't cut off),
// origin (24, 44): frame 0 off (leaning left, red light), frame 1 on.
function lever(on) {
  const a = on ? 35 : -35;
  return `<g transform="rotate(${a} 16 30)"><path d="M16 30 L16 6" stroke="#3a3a42" stroke-width="5" stroke-linecap="round"/>
      <path d="M16 30 L16 6" stroke="#9a9aa8" stroke-width="2.4" stroke-linecap="round"/>
      <circle cx="16" cy="6" r="5" fill="${on ? "#3ad83a" : "#e83030"}" stroke="#1a1a20" stroke-width="1.6"/></g>
    <rect x="3" y="28" width="26" height="16" rx="3" fill="#6a6a78" stroke="#1a1a20" stroke-width="2"/>
    <rect x="8" y="32" width="16" height="4" rx="2" fill="#2a2a30"/>
    <circle cx="16" cy="40" r="2.4" fill="${on ? "#7aff7a" : "#ff6a6a"}"/>`;
}
save("switch_0", 48, 44, `<g transform="translate(8 0)">${lever(false)}</g>`);
save("switch_1", 48, 44, `<g transform="translate(8 0)">${lever(true)}</g>`);

// ---------- Level 12, Sunset Shore: beach crabs, the bombard on the pirate ship ----------
// A beach crab, 52 x 34, origin (26, 20). Frames: walking A, walking B, claws up snapping.
function beachCrab(f) {
  const line = "#4a1008";
  const legY = f === 1 ? 2 : 0;
  let s = "";
  for (let k = 0; k < 3; k++) {
    const dy = (k % 2 === 0) ? legY : -legY;
    s += `<path d="M${16 - k * 3} ${22 + k * 2} L${6 - k * 3} ${28 + dy}" stroke="${line}" stroke-width="3.4" stroke-linecap="round"/>
      <path d="M${36 + k * 3} ${22 + k * 2} L${46 + k * 3} ${28 - dy}" stroke="${line}" stroke-width="3.4" stroke-linecap="round"/>
      <path d="M${16 - k * 3} ${22 + k * 2} L${6 - k * 3} ${28 + dy}" stroke="#e8582a" stroke-width="1.8" stroke-linecap="round"/>
      <path d="M${36 + k * 3} ${22 + k * 2} L${46 + k * 3} ${28 - dy}" stroke="#e8582a" stroke-width="1.8" stroke-linecap="round"/>`;
  }
  // Body and eyes on stalks.
  s += `<ellipse cx="26" cy="21" rx="15" ry="9" fill="url(#crb)" stroke="${line}" stroke-width="2"/>
    <path d="M14 18 q12 -6 24 0" stroke="#ffb08a" stroke-width="2" fill="none" opacity="0.8"/>
    <path d="M21 13 L20 6 M31 13 L32 6" stroke="${line}" stroke-width="2.4"/>
    <circle cx="20" cy="5" r="3.4" fill="#fff" stroke="${line}" stroke-width="1.4"/><circle cx="32" cy="5" r="3.4" fill="#fff" stroke="${line}" stroke-width="1.4"/>
    <circle cx="${f === 2 ? 20 : 19}" cy="5" r="1.6" fill="#111"/><circle cx="${f === 2 ? 32 : 31}" cy="5" r="1.6" fill="#111"/>
    <path d="M22 25 q4 3 8 0" stroke="${line}" stroke-width="1.6" fill="none"/>`;
  // Claws: low and forward when walking, raised and open when snapping.
  const claw = (cx, cy, dir, open) => `<path d="M${26 + dir * 10} 20 L${cx} ${cy + 6}" stroke="${line}" stroke-width="4" stroke-linecap="round"/>
    <path d="M${cx - 6} ${cy} Q${cx} ${cy - 9} ${cx + 6} ${cy} Q${cx} ${cy + 9} ${cx - 6} ${cy} Z" fill="#e8402a" stroke="${line}" stroke-width="1.6"
      transform="rotate(${open ? dir * -30 : 0} ${cx} ${cy})"/>
    ${open ? `<path d="M${cx + dir * 2} ${cy - 1} l${dir * 6} -6" stroke="${line}" stroke-width="2"/>` : `<path d="M${cx - 2} ${cy} h5" stroke="${line}" stroke-width="1.4"/>`}`;
  if (f === 2) s += claw(9, 8, -1, true) + claw(43, 8, 1, true);
  else s += claw(7, 17, -1, false) + claw(45, 17, 1, false);
  return s;
}
const beachCrabDefs = `<radialGradient id="crb" cx="0.45" cy="0.35" r="0.75"><stop offset="0" stop-color="#ff8a5a"/><stop offset="1" stop-color="#c8301a"/></radialGradient>`;
for (let f = 0; f < 3; f++) save("bcrab_" + f, 52, 34, beachCrab(f), beachCrabDefs);

// A bomb, 22 x 22, origin centre: an iron ball with a lit fuse.
save("spr_bomb", 22, 22,
  `<circle cx="10" cy="12" r="8.5" fill="url(#bmb)" stroke="#0a0a0e" stroke-width="1.6"/>
   <rect x="7" y="2" width="6" height="4" rx="1" fill="#4a4a52" stroke="#0a0a0e" stroke-width="1"/>
   <path d="M12 3 Q16 -1 18 3" stroke="#c8a060" stroke-width="1.6" fill="none"/>
   <circle cx="18.5" cy="3.5" r="2.6" fill="#ffd040"/><circle cx="18.5" cy="3.5" r="1.2" fill="#fff"/>
   <circle cx="7" cy="9" r="2.2" fill="#8a8a9a" opacity="0.8"/>`,
  `<radialGradient id="bmb" cx="0.35" cy="0.35" r="0.75"><stop offset="0" stop-color="#5a5a68"/><stop offset="1" stop-color="#14141a"/></radialGradient>`);

// The bombard: a big bronze cannon on a wooden carriage, pointing left (at the shore).
// 112 x 72, origin (56, 46). Frames: ready, firing (flash and recoil), hurt (cracked, smoking).
function bombard(f) {
  const line = "#2a1608";
  const rec = f === 1 ? 8 : 0;
  let s = "";
  // Carriage and wheels.
  s += `<path d="M30 52 L90 52 L96 62 L24 62 Z" fill="#7a4a24" stroke="${line}" stroke-width="2"/>
    <circle cx="38" cy="62" r="9" fill="#5a3418" stroke="${line}" stroke-width="2"/><circle cx="38" cy="62" r="3" fill="#2a1608"/>
    <circle cx="82" cy="62" r="9" fill="#5a3418" stroke="${line}" stroke-width="2"/><circle cx="82" cy="62" r="3" fill="#2a1608"/>`;
  // The barrel, tilted up a little, muzzle on the left.
  s += `<g transform="translate(${rec} 0) rotate(-14 70 40)">
      <path d="M14 30 L84 26 Q104 26 104 40 Q104 54 84 54 L14 50 Z" fill="url(#brz)" stroke="${line}" stroke-width="2.4"/>
      <rect x="8" y="26" width="10" height="28" rx="3" fill="#c88a3a" stroke="${line}" stroke-width="2"/>
      <path d="M34 29 L34 51 M60 27.5 L60 52.5" stroke="#7a4a14" stroke-width="3"/>
      <circle cx="104" cy="40" r="5" fill="#c88a3a" stroke="${line}" stroke-width="2"/>
      <path d="M22 32 L82 30" stroke="#ffe0a0" stroke-width="2" opacity="0.7"/>
      <ellipse cx="9" cy="40" rx="3" ry="9" fill="#1a1008"/>
    </g>`;
  // Angry painted eyes on the barrel (it's a pirate cannon).
  s += `<g transform="translate(${rec} 0) rotate(-14 70 40)">
      <circle cx="46" cy="38" r="5" fill="#fff" stroke="${line}" stroke-width="1.4"/><circle cx="44" cy="38" r="2.4" fill="#111"/>
      <path d="M38 31 L52 35" stroke="${line}" stroke-width="2.6" stroke-linecap="round"/></g>`;
  if (f === 1) s += `<path d="M10 22 L-4 14 L4 26 L-8 30 L6 32 L0 42 L14 34 Z" fill="#ffd040" stroke="#ff7a1a" stroke-width="2"/>
      <circle cx="16" cy="14" r="9" fill="#c8c0b8" opacity="0.8"/><circle cx="6" cy="8" r="6" fill="#d8d0c8" opacity="0.7"/>`;
  if (f === 2) s += `<path d="M58 30 L64 38 L60 44 L66 50" stroke="#1a1008" stroke-width="2" fill="none"/>
      <circle cx="80" cy="16" r="8" fill="#5a5a5a" opacity="0.6"/><circle cx="88" cy="8" r="6" fill="#6a6a6a" opacity="0.5"/>`;
  return s;
}
const bombardDefs = `<linearGradient id="brz" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#e8a84a"/><stop offset="0.5" stop-color="#b8782a"/><stop offset="1" stop-color="#7a4a14"/></linearGradient>`;
for (let f = 0; f < 3; f++) save("bombard_" + f, 112, 72, bombard(f), bombardDefs);

// The pirate ship, afloat (it sinks at the end of level 9; drawn in its own coordinates, deck top at y = 112, 288 px
// above the waterline).
function ship() {
  const plank = "#6a4a30", plankD = "#3a2618", plankL = "#8a6a4a", gold = "#e0b030";
  const hull = `M40 112 L480 112 Q500 112 498 140 L470 330 Q450 420 260 430 Q90 420 60 330 L30 150 Q26 112 40 112 Z`;
  let planks = "";
  for (let y = 140; y < 430; y += 24) planks += `<path d="M${40 + (y - 112) * 0.08} ${y} L${480 - (y - 112) * 0.08} ${y}" stroke="${plankD}" stroke-width="2.4" opacity="0.8"/>`;
  let ports = "";
  for (let x = 110; x <= 420; x += 78) ports += `<rect x="${x - 15}" y="186" width="30" height="24" rx="3" fill="#1a1008" stroke="${gold}" stroke-width="3"/>
      <rect x="${x - 11}" y="214" width="22" height="6" fill="${plankD}"/>`;
  const stern = `<path d="M380 112 L380 60 L496 52 L500 112 Z" fill="${plank}" stroke="${plankD}" stroke-width="4"/>
    <rect x="400" y="70" width="24" height="20" rx="3" fill="#ffd080" stroke="${plankD}" stroke-width="3"/><rect x="440" y="68" width="24" height="20" rx="3" fill="#ffd080" stroke="${plankD}" stroke-width="3"/>
    <path d="M376 56 L500 48" stroke="${gold}" stroke-width="5"/>`;
  const rail = `<path d="M30 104 L380 104" stroke="${plankL}" stroke-width="6"/>${[50, 90, 130, 170, 210, 250, 290, 330, 370].map((x) => `<path d="M${x} 112 l0 -10" stroke="${plankL}" stroke-width="4"/>`).join("")}`;
  const bowsprit = `<path d="M44 118 L-20 60" stroke="${plankD}" stroke-width="12" stroke-linecap="round"/><path d="M44 118 L-20 60" stroke="${plank}" stroke-width="7" stroke-linecap="round"/>`;
  const mast = (x, top) => `<rect x="${x - 9}" y="${top}" width="18" height="${112 - top}" fill="${plank}" stroke="${plankD}" stroke-width="3"/>
    <rect x="${x - 62}" y="${top + 26}" width="124" height="9" rx="3" fill="${plank}" stroke="${plankD}" stroke-width="2.4"/>`;
  const sail = (x, top, w, h) => `<path d="M${x - w / 2} ${top} Q${x} ${top - 8} ${x + w / 2} ${top} Q${x + w / 2 + 14} ${top + h / 2} ${x + w / 2} ${top + h} Q${x} ${top + h - 10} ${x - w / 2} ${top + h} Q${x - w / 2 + 12} ${top + h / 2} ${x - w / 2} ${top} Z" fill="#f4e4c0" stroke="#8a7a5a" stroke-width="2.4"/>`;
  const flag = `<path d="M300 -60 L300 -96 L346 -88 L336 -78 L346 -68 L300 -60 Z" fill="#1a1a1a" stroke="#000" stroke-width="1.4"/>
    <circle cx="318" cy="-80" r="6" fill="#f4f0e8"/><path d="M310 -70 l16 -4 M310 -74 l16 4" stroke="#f4f0e8" stroke-width="2"/>`;
  return `<g transform="translate(30 120)">
    ${mast(160, -60)}${mast(300, -100)}${sail(160, -26, 120, 90)}${sail(300, -66, 150, 120)}${flag}
    <path d="M160 -60 L-20 60 M300 -100 L480 52" stroke="#5a4a38" stroke-width="2"/>
    ${bowsprit}<path d="${hull}" fill="${plank}" stroke="${plankD}" stroke-width="5"/>${planks}
    <path d="M30 150 L498 140" stroke="${gold}" stroke-width="5"/>${ports}${stern}${rail}
    <path d="M60 330 Q90 420 260 430 Q450 420 470 330" stroke="#2a1a10" stroke-width="10" fill="none" opacity="0.4"/>
  </g>`;
}
// Drawn 30 px right and 120 px lower inside the picture, so the bowsprit and masts fit: deck top
// at 232 (x 70..510), waterline at 520. 560 x 600, origin (290, 520).
save("spr_ship", 560, 600, ship());

// ---------- Sunset backgrounds: the sun going down over the sea, islands in silhouette ----------
let sfar2 = `<circle cx="600" cy="176" r="72" fill="#ffd27a"/><circle cx="600" cy="176" r="96" fill="#ffb060" opacity="0.35"/><circle cx="600" cy="176" r="130" fill="#ff8a50" opacity="0.18"/>`;
for (let i = 0; i < 7; i++) {
  const y = 40 + i * 20, x = (i * 173) % 900;
  sfar2 += `<path d="M${x} ${y} q${80 + i * 6} -10 ${200 + i * 20} 0 q-90 8 -${200 + i * 20} 0 Z" fill="#c85a8a" opacity="0.55"/>`;
}
const isle2 = (x, w, h) => `<path d="M${x - w} 180 Q${x - w * 0.4} ${180 - h} ${x} ${180 - h} Q${x + w * 0.5} ${180 - h} ${x + w} 180 Z" fill="#3a1e3a"/>
  <path d="M${x - w * 0.3} ${181 - h * 0.9} q4 -30 10 -36 m0 0 q-14 -2 -22 6 m22 -6 q12 -6 22 2 m-22 -2 q-4 -10 -14 -12" stroke="#2a142a" stroke-width="3" fill="none"/>`;
sfar2 += isle2(150, 90, 34) + isle2(330, 50, 18) + isle2(900, 120, 40);
sfar2 += `<rect x="0" y="178" width="1024" height="82" fill="#7a3a6a"/><rect x="0" y="178" width="1024" height="5" fill="#ffb07a"/>`;
// The sun's path on the water.
for (let i = 0; i < 12; i++) {
  const y = 186 + i * 6, w = 70 - i * 3;
  sfar2 += `<rect x="${600 - w / 2 + ((i * 13) % 9) - 4}" y="${y}" width="${w}" height="3" rx="1.5" fill="#ffd27a" opacity="${0.85 - i * 0.05}"/>`;
}
for (let i = 0; i < 30; i++) {
  const x = (i * 97) % 1000, y = 196 + (i * 37) % 60;
  sfar2 += `<path d="M${x} ${y} q8 -4 16 0" stroke="#e88aa0" stroke-width="2" fill="none" opacity="0.6"/>`;
}
save("spr_bg_sunset_far", 1024, 260, sfar2);

// =====================================================================================
// ---------- Level 13, the volcano: a climb up a smoking mountain ----------
// =====================================================================================
// The meadow tiles recoloured: ash on top with embers glowing at the edges, dark basalt below
// with lava glowing in the cracks between the stones. Instead of thorns: a pool of lava.
const KV = {
  [C.grass]: "#5a4644", [C.grassLight]: "#ffa040", [C.grassDark]: "#3a2826", [C.grassLine]: "#1a0c0a",
  [C.dirt]: "#3a2622", [C.stone]: "#5e4640", [C.stoneLight]: "#8a6a5e", [C.stoneDark]: "#2a1a16", [C.mortar]: "#ff6a1a",
  "#d6ff9a": "#ffc070",
};
const recolorVolcano = (s) => Object.entries(KV).reduce((t, [a, b]) => t.split(a).join(b), s);
const volcanoTiles = tiles.map(recolorVolcano);
// The pool is sunk into the ground: its surface is level with the grass line (y 1), and it
// fills the whole cell down to the dirt below.
volcanoTiles[9] = `<rect x="0" y="2" width="32" height="30" fill="url(#lava)"/>
  <path d="M0 3 Q4 0 8 3 T16 3 T24 3 T32 3 L32 7 L0 7 Z" fill="#ffe27a"/>
  <circle cx="9" cy="16" r="2.4" fill="#ffd060"/><circle cx="22" cy="23" r="1.8" fill="#ffd060"/><circle cx="26" cy="12" r="1.4" fill="#fff0a0"/>
  <path d="M0 3 Q4 0 8 3 T16 3 T24 3 T32 3" stroke="#8a1a06" stroke-width="1.2" fill="none"/>`;
save("spr_tiles_volcano", 32 * volcanoTiles.length, 32,
  volcanoTiles.map((t, i) => `<g transform="translate(${i * 32},0)" clip-path="url(#cell)">${t}</g>`).join(""),
  recolorVolcano(stoneGrad) + `<linearGradient id="lava" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff8a1a"/><stop offset="1" stop-color="#c81e08"/></linearGradient>
   <clipPath id="cell"><rect x="0" y="0" width="32" height="32"/></clipPath>`);

// Backgrounds: far off, a smoking volcano and dark peaks against a red sky; nearer, black crags
// with glowing lava trickling down them.
let vfar = `<path d="M380 260 L470 120 Q500 96 530 98 Q560 96 590 120 L700 260 Z" fill="#4a1a22"/>
  <path d="M470 120 Q500 96 530 98 Q560 96 590 120 L572 134 Q530 116 488 134 Z" fill="#ff7a2a" opacity="0.8"/>
  <path d="M520 112 L506 180 L530 150 L540 200 L548 140 L566 176 L552 112 Z" fill="#ff8a2a" opacity="0.7"/>`;
for (let i = 0; i < 6; i++) vfar += `<circle cx="${510 + i * 9 - 20 + (i % 2) * 18}" cy="${80 - i * 14}" r="${18 + i * 6}" fill="#3a2a2e" opacity="${0.55 - i * 0.06}"/>`;
vfar += `<path d="M0 260 L0 180 L80 130 L150 170 L230 110 L320 190 L360 160 L380 260 Z" fill="#2e1018"/>
  <path d="M700 260 L760 150 L830 190 L900 120 L980 170 L1024 140 L1024 260 Z" fill="#2e1018"/>`;
save("spr_bg_volcano_far", 1024, 260, vfar);
let vnear = `<path d="M0 200 L0 120 L60 70 L120 110 L170 40 L250 120 L300 90 L360 150 L430 60 L500 130 L560 100 L640 160 L700 70 L780 120 L840 50 L920 130 L980 90 L1024 120 L1024 200 Z" fill="#1c0a0e"/>`;
[[170, 40], [430, 60], [700, 70], [840, 50]].forEach(([x, y]) => {
  vnear += `<path d="M${x} ${y + 6} Q${x + 6} ${y + 50} ${x - 4} ${y + 90} Q${x + 10} ${y + 120} ${x + 2} 200" stroke="#ff6a1a" stroke-width="4" fill="none" opacity="0.85"/>
    <path d="M${x} ${y + 6} Q${x + 6} ${y + 50} ${x - 4} ${y + 90} Q${x + 10} ${y + 120} ${x + 2} 200" stroke="#ffd060" stroke-width="1.4" fill="none" opacity="0.9"/>`;
});
save("spr_bg_volcano_near", 1024, 200, vnear);

// ---------- The monkey: orange fur, a cheeky face. 64 x 64, origin (32, 60), facing right ----------
// Frames: crouched behind its rock, peeking out, throwing honey, leaping, scared (hands over its
// eyes), happy (blowing a kiss).
function monkey(f) {
  const fur = "#e8862a", furD = "#a8541a", face = "#ffd2a0", line = "#4a2008";
  let s = "";
  const crouch = f === 0 || f === 4;
  const by = crouch ? 40 : (f === 3 ? 30 : 34);       // body centre
  // Tail.
  s += `<path d="M18 ${by + 10} Q2 ${by + 6} 6 ${by - 14} Q10 ${by - 24} 18 ${by - 18}" stroke="${line}" stroke-width="5" fill="none" stroke-linecap="round"/>
        <path d="M18 ${by + 10} Q2 ${by + 6} 6 ${by - 14} Q10 ${by - 24} 18 ${by - 18}" stroke="${fur}" stroke-width="3" fill="none" stroke-linecap="round"/>`;
  // Legs and feet.
  if (f === 3) s += `<path d="M26 ${by + 10} L14 ${by + 22} M38 ${by + 10} L48 ${by + 24}" stroke="${furD}" stroke-width="7" stroke-linecap="round"/>`;
  else s += `<path d="M24 ${by + 10} Q20 ${by + 22} 22 60 M40 ${by + 10} Q44 ${by + 22} 42 60" stroke="${furD}" stroke-width="7" stroke-linecap="round" fill="none"/>
    <ellipse cx="21" cy="60" rx="6" ry="3" fill="${face}" stroke="${line}" stroke-width="1"/><ellipse cx="43" cy="60" rx="6" ry="3" fill="${face}" stroke="${line}" stroke-width="1"/>`;
  // Body.
  s += `<ellipse cx="32" cy="${by + 2}" rx="13" ry="14" fill="${fur}" stroke="${line}" stroke-width="1.6"/>
        <ellipse cx="32" cy="${by + 5}" rx="8" ry="9" fill="${face}"/>`;
  // Arms.
  const arm = (x1, y1, x2, y2) => `<path d="M${x1} ${y1} L${x2} ${y2}" stroke="${line}" stroke-width="7" stroke-linecap="round"/><path d="M${x1} ${y1} L${x2} ${y2}" stroke="${fur}" stroke-width="5" stroke-linecap="round"/><circle cx="${x2}" cy="${y2}" r="3.6" fill="${face}" stroke="${line}" stroke-width="1"/>`;
  const hy = by - 16;      // head centre
  if (f === 2) s += arm(22, by - 4, 18, by + 8) + arm(42, by - 4, 50, hy - 16) + `<circle cx="52" cy="${hy - 22}" r="7" fill="#ffb81a" stroke="#8a5a06" stroke-width="1.4"/><circle cx="50" cy="${hy - 24}" r="2" fill="#fff4b0"/>`;
  else if (f === 3) s += arm(22, by - 4, 8, by - 14) + arm(42, by - 4, 56, by - 14);
  else if (f === 4) s += arm(22, by - 4, 26, hy - 1) + arm(42, by - 4, 38, hy - 1);
  else if (f === 5) s += arm(22, by - 4, 10, by - 12) + arm(42, by - 4, 54, by - 12);
  else s += arm(22, by - 4, 20, by + 10) + arm(42, by - 4, 44, by + 10);
  // Head: ears, face, eyes, mouth.
  s += `<circle cx="19" cy="${hy - 2}" r="6" fill="${fur}" stroke="${line}" stroke-width="1.4"/><circle cx="19" cy="${hy - 2}" r="3" fill="${face}"/>
        <circle cx="45" cy="${hy - 2}" r="6" fill="${fur}" stroke="${line}" stroke-width="1.4"/><circle cx="45" cy="${hy - 2}" r="3" fill="${face}"/>
        <circle cx="32" cy="${hy}" r="13" fill="${fur}" stroke="${line}" stroke-width="1.6"/>
        <path d="M22 ${hy + 2} Q22 ${hy - 8} 29 ${hy - 6} Q32 ${hy - 4} 35 ${hy - 6} Q42 ${hy - 8} 42 ${hy + 2} Q42 ${hy + 11} 32 ${hy + 11} Q22 ${hy + 11} 22 ${hy + 2} Z" fill="${face}"/>
        <path d="M27 ${hy - 14} q3 -5 5 0 q2 -5 5 0" stroke="${furD}" stroke-width="2" fill="none"/>`;
  if (f === 4) s += `<path d="M25 ${hy + 7} q7 -4 14 0" stroke="${line}" stroke-width="1.6" fill="none"/>`;
  else {
    const look = f === 1 ? -1 : 1;
    s += `<circle cx="28" cy="${hy - 1}" r="3.4" fill="#fff" stroke="${line}" stroke-width="1"/><circle cx="36" cy="${hy - 1}" r="3.4" fill="#fff" stroke="${line}" stroke-width="1"/>
          <circle cx="${28 + look}" cy="${hy - 1}" r="1.8" fill="#111"/><circle cx="${36 + look}" cy="${hy - 1}" r="1.8" fill="#111"/>
          <ellipse cx="32" cy="${hy + 4}" rx="2.4" ry="1.4" fill="${line}"/>`;
    if (f === 5) s += `<ellipse cx="32" cy="${hy + 8}" rx="3" ry="2.6" fill="#e83a5a" stroke="${line}" stroke-width="1"/>
          <path d="M50 ${hy - 14} l3 -3 3 3 -3 4 Z" fill="#ff4a7a"/><path d="M54 ${hy - 24} l2.4 -2.4 2.4 2.4 -2.4 3 Z" fill="#ff4a7a"/>`;
    else if (f === 2 || f === 1) s += `<path d="M27 ${hy + 7} q5 4 10 0" stroke="${line}" stroke-width="1.6" fill="none"/><path d="M26 ${hy - 6} l5 2 M38 ${hy - 6} l-5 2" stroke="${line}" stroke-width="1.6"/>`;
    else s += `<path d="M28 ${hy + 8} q4 2 8 0" stroke="${line}" stroke-width="1.6" fill="none"/>`;
  }
  return s;
}
for (let f = 0; f < 6; f++) save("monkey_" + f, 64, 64, monkey(f));

// The rock the monkey hides behind, 76 x 52, origin (38, 52).
save("spr_hide_rock", 76, 52,
  `<path d="M4 52 Q0 30 14 20 Q22 6 40 6 Q58 4 66 18 Q78 28 72 52 Z" fill="#5e4640" stroke="#1a0c0a" stroke-width="2.4"/>
   <path d="M14 22 Q24 12 38 12" stroke="#8a6a5e" stroke-width="3" fill="none"/>
   <path d="M30 30 L36 40 L32 50 M52 24 L48 36" stroke="#2a1a16" stroke-width="2" fill="none"/>
   <path d="M30 30 L36 40 L32 50" stroke="#ff6a1a" stroke-width="1" fill="none" opacity="0.8"/>`);

// A chunk of honey, 22 x 20, origin centre: a golden blob with a shine.
save("spr_honey", 22, 20,
  `<path d="M3 11 Q2 3 11 3 Q20 2 19 11 Q20 18 11 18 Q2 19 3 11 Z" fill="#ffb81a" stroke="#8a5a06" stroke-width="1.4"/>
   <path d="M7 15 q0 4 2 4 q2 0 2 -3" fill="#ffb81a" stroke="#8a5a06" stroke-width="1"/>
   <ellipse cx="8" cy="7" rx="3" ry="2" fill="#fff4b0"/>`);

// ---------- A scorpion: walks along the ledges, stings when you're close ----------
// 64 x 44, origin (32, 30), facing right. Frames: walking A, walking B, stinging.
function scorpion(f) {
  const sh = "#8a2e1a", shD = "#4a1208", shL = "#c8583a", line = "#200804";
  let s = "";
  const lg = f === 1 ? 3 : 0;
  for (let k = 0; k < 3; k++) {
    const x = 26 + k * 8, d = (k % 2 === 0) ? lg : -lg;
    s += `<path d="M${x} 34 L${x - 6 + d} 42" stroke="${line}" stroke-width="3" stroke-linecap="round"/><path d="M${x + 2} 34 L${x + 8 - d} 42" stroke="${line}" stroke-width="3" stroke-linecap="round"/>`;
  }
  // The tail: curled up over the back, or whipped forward to sting.
  const tail = f === 2
    ? `M20 30 Q8 20 14 8 Q22 -2 38 2 Q52 4 56 12`
    : `M20 30 Q6 26 6 14 Q6 2 18 4 Q26 6 24 14`;
  s += `<path d="${tail}" stroke="${line}" stroke-width="8" fill="none" stroke-linecap="round"/><path d="${tail}" stroke="${sh}" stroke-width="5.4" fill="none" stroke-linecap="round"/>`;
  s += f === 2 ? `<path d="M54 9 L63 14 L54 16 Z" fill="#f4e8c0" stroke="${line}" stroke-width="1.2"/>`
               : `<path d="M22 12 L30 16 L23 19 Z" fill="#f4e8c0" stroke="${line}" stroke-width="1.2"/>`;
  // Body segments and head.
  s += `<ellipse cx="32" cy="30" rx="14" ry="7" fill="${sh}" stroke="${line}" stroke-width="1.6"/>
        <path d="M24 26 v8 M30 24 v12 M36 24 v12" stroke="${shD}" stroke-width="1.4"/>
        <ellipse cx="46" cy="30" rx="6" ry="5" fill="${shL}" stroke="${line}" stroke-width="1.4"/>
        <circle cx="48" cy="27" r="1.4" fill="#111"/><circle cx="51" cy="28" r="1.2" fill="#111"/>`;
  // Pincers.
  s += `<path d="M48 32 Q54 36 56 32" stroke="${line}" stroke-width="3" fill="none"/>
        <path d="M54 28 Q62 24 62 30 Q62 36 55 34 Z" fill="${shL}" stroke="${line}" stroke-width="1.3"/>
        <path d="M58 30 L62 30" stroke="${line}" stroke-width="1.2"/>`;
  return s;
}
for (let f = 0; f < 3; f++) save("scorpion_" + f, 64, 44, scorpion(f));

// ---------- The boss: a hulking living boulder from the crater, magma glowing in its cracks ----------
// 180 x 160, origin (90, 108) (its feet at y 156), facing right. Frames: standing, slamming
// (fists raised), throwing (one fist back holding a rock), rolling (curled into a ball), stuck
// in honey, hurt.
function golem(f) {
  const rk = "#6a5048", rkL = "#9a7a6a", rkD = "#3a2a24", line = "#140806", mag = "#ff7a1a", magL = "#ffd060";
  let s = "";
  const crack = (d) => `<path d="${d}" stroke="${line}" stroke-width="3.4" fill="none"/><path d="${d}" stroke="${mag}" stroke-width="1.8" fill="none"/>`;
  if (f === 3) {
    // Curled into a rolling ball of rock.
    s += `<circle cx="90" cy="104" r="52" fill="url(#gol)" stroke="${line}" stroke-width="3"/>`;
    s += crack("M60 70 L76 92 L64 118") + crack("M100 60 L96 86 L118 104 L110 134") + crack("M70 140 L92 120");
    s += `<path d="M54 84 Q70 60 96 58" stroke="${rkL}" stroke-width="5" fill="none" opacity="0.6"/>`;
    s += `<ellipse cx="118" cy="98" rx="6" ry="4" fill="${magL}"/>`;
    return s;
  }
  const lift = f === 1 ? -12 : 0;      // (fists raised, but inside the 160-px frame)
  // Legs.
  s += `<path d="M64 128 L58 154 L80 154 L82 130 Z" fill="${rkD}" stroke="${line}" stroke-width="2.4"/>
        <path d="M98 130 L100 154 L122 154 L116 128 Z" fill="${rkD}" stroke="${line}" stroke-width="2.4"/>`;
  // The far arm (behind the body).
  const fist = (cx, cy, r) => `<circle cx="${cx}" cy="${cy}" r="${r}" fill="url(#gol)" stroke="${line}" stroke-width="2.6"/><path d="M${cx - r * 0.5} ${cy - r * 0.2} l${r * 0.4} ${r * 0.3} M${cx} ${cy - r * 0.5} l${r * 0.1} ${r * 0.5}" stroke="${rkD}" stroke-width="2"/>`;
  if (f === 1) s += `<path d="M58 78 L40 ${40 + lift}" stroke="${line}" stroke-width="20" stroke-linecap="round"/><path d="M58 78 L40 ${40 + lift}" stroke="${rk}" stroke-width="15" stroke-linecap="round"/>` + fist(38, 34 + lift, 20);
  else if (f === 2) s += `<path d="M58 84 L26 70" stroke="${line}" stroke-width="20" stroke-linecap="round"/><path d="M58 84 L26 70" stroke="${rk}" stroke-width="15" stroke-linecap="round"/>` + fist(22, 66, 20) + `<circle cx="14" cy="46" r="15" fill="#5a3a30" stroke="${line}" stroke-width="2.4"/><path d="M8 42 l8 6 l-4 8" stroke="${mag}" stroke-width="2" fill="none"/>`;
  else s += `<path d="M52 92 L32 118" stroke="${line}" stroke-width="20" stroke-linecap="round"/><path d="M52 92 L32 118" stroke="${rk}" stroke-width="15" stroke-linecap="round"/>` + fist(30, 122, 20);
  // The body: a great craggy boulder.
  s += `<path d="M40 100 Q34 60 60 44 Q90 26 120 42 Q148 58 142 100 Q140 132 90 136 Q42 134 40 100 Z" fill="url(#gol)" stroke="${line}" stroke-width="3"/>`;
  s += `<path d="M58 52 Q86 34 116 46" stroke="${rkL}" stroke-width="5" fill="none" opacity="0.55"/>`;
  s += crack("M52 104 L66 116 L60 130") + crack("M128 66 L118 84 L132 96") + crack("M96 118 L104 128");
  // Brows, eyes and mouth.
  if (f === 4) {
    // Stuck in honey: goo poured over its head, eyes squeezed, cross.
    s += `<path d="M72 68 l10 4 M108 68 l-10 4" stroke="${line}" stroke-width="4" stroke-linecap="round"/>
          <path d="M76 84 Q90 78 104 84" stroke="${line}" stroke-width="3" fill="none"/>`;
  } else if (f === 5) {
    s += `<path d="M70 66 l10 6 l-10 4 M110 66 l-10 6 l10 4" stroke="${line}" stroke-width="3" fill="none"/>
          <ellipse cx="90" cy="92" rx="10" ry="7" fill="#2a0a04" stroke="${line}" stroke-width="2"/>`;
  } else {
    s += `<path d="M66 60 L84 68 M114 60 L96 68" stroke="${line}" stroke-width="6" stroke-linecap="round"/>
          <ellipse cx="78" cy="74" rx="6" ry="5" fill="${magL}" stroke="${line}" stroke-width="1.6"/><circle cx="80" cy="75" r="2.6" fill="#8a1a06"/>
          <ellipse cx="102" cy="74" rx="6" ry="5" fill="${magL}" stroke="${line}" stroke-width="1.6"/><circle cx="104" cy="75" r="2.6" fill="#8a1a06"/>
          <path d="M74 92 Q90 ${f === 1 ? 108 : 100} 106 92 L102 96 L98 92 L94 97 L90 92 L86 97 L82 92 L78 96 Z" fill="#2a0a04" stroke="${line}" stroke-width="2"/>`;
  }
  // The near arm (in front).
  if (f === 1) s += `<path d="M122 78 L140 ${40 + lift}" stroke="${line}" stroke-width="20" stroke-linecap="round"/><path d="M122 78 L140 ${40 + lift}" stroke="${rk}" stroke-width="15" stroke-linecap="round"/>` + fist(142, 34 + lift, 22);
  else if (f === 2) s += `<path d="M124 90 L150 100" stroke="${line}" stroke-width="20" stroke-linecap="round"/><path d="M124 90 L150 100" stroke="${rk}" stroke-width="15" stroke-linecap="round"/>` + fist(154, 102, 22);
  else s += `<path d="M128 92 L150 118" stroke="${line}" stroke-width="20" stroke-linecap="round"/><path d="M128 92 L150 118" stroke="${rk}" stroke-width="15" stroke-linecap="round"/>` + fist(152, 122, 22);
  if (f === 4) {
    // The honey: dripping down over it.
    s += `<path d="M48 70 Q56 40 90 34 Q126 38 136 70 Q128 64 124 82 Q118 66 110 76 Q104 60 96 84 Q90 62 82 78 Q74 62 68 84 Q62 66 56 80 Q52 68 48 70 Z" fill="#ffb81a" opacity="0.9" stroke="#8a5a06" stroke-width="1.6"/>
          <ellipse cx="72" cy="46" rx="8" ry="4" fill="#fff4b0" opacity="0.9"/>`;
  }
  return s;
}
const golemDefs = `<radialGradient id="gol" cx="0.4" cy="0.35" r="0.75"><stop offset="0" stop-color="#9a7a6a"/><stop offset="0.6" stop-color="#6a5048"/><stop offset="1" stop-color="#3a2a24"/></radialGradient>`;
for (let f = 0; f < 6; f++) save("golem_" + f, 180, 160, golem(f), golemDefs);

// A chunk of glowing rock it throws, 28 x 26, origin centre.
save("spr_lavarock", 28, 26,
  `<path d="M4 14 L8 4 L20 2 L26 10 L24 22 L12 24 Z" fill="#5a3a30" stroke="#140806" stroke-width="1.8"/>
   <path d="M9 9 L14 14 L11 20 M18 6 L17 13 L22 17" stroke="#ff7a1a" stroke-width="1.8" fill="none"/>`);

// =====================================================================================
// ---------- Level 14, Cinder Canyon: red rock, pits, fire, imps and a dragon ----------
// =====================================================================================
// The meadow tiles recoloured: dusty red sandstone, ochre on top. Instead of thorns: lava.
const KC = {
  [C.grass]: "#c8642e", [C.grassLight]: "#f0a050", [C.grassDark]: "#8a3a1a", [C.grassLine]: "#3a1206",
  [C.dirt]: "#7a2e18", [C.stone]: "#a8482a", [C.stoneLight]: "#d87a4a", [C.stoneDark]: "#5a1e0e", [C.mortar]: "#2a0a04",
  "#d6ff9a": "#ffd08a",
};
const recolorCanyon = (s) => Object.entries(KC).reduce((t, [a, b]) => t.split(a).join(b), s);
const canyonTiles = tiles.map(recolorCanyon);
canyonTiles[9] = volcanoTiles[9];
save("spr_tiles_canyon", 32 * canyonTiles.length, 32,
  canyonTiles.map((t, i) => `<g transform="translate(${i * 32},0)" clip-path="url(#cell)">${t}</g>`).join(""),
  recolorCanyon(stoneGrad) + `<linearGradient id="lava" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff8a1a"/><stop offset="1" stop-color="#c81e08"/></linearGradient>
   <clipPath id="cell"><rect x="0" y="0" width="32" height="32"/></clipPath>`);

// Backgrounds: far, mesas and buttes against a smoky sky; nearer, the canyon's layered walls.
let canFar = "";
[[60, 130, 160], [300, 90, 120], [560, 150, 190], [820, 110, 140]].forEach(([x, top, w]) => {
  canFar += `<path d="M${x} 260 L${x + 10} ${top + 20} L${x + 24} ${top} L${x + w - 24} ${top} L${x + w - 10} ${top + 20} L${x + w} 260 Z" fill="#6a2a2a"/>
    <path d="M${x + 24} ${top} L${x + w - 24} ${top}" stroke="#a84a3a" stroke-width="3"/>
    <path d="M${x + 14} ${top + 50} L${x + w - 14} ${top + 50} M${x + 12} ${top + 90} L${x + w - 12} ${top + 90}" stroke="#5a2020" stroke-width="2"/>`;
});
for (let i = 0; i < 6; i++) canFar += `<circle cx="${100 + i * 170}" cy="${40 + (i % 3) * 18}" r="${30 + (i % 2) * 14}" fill="#5a3a3a" opacity="0.35"/>`;
save("spr_bg_canyon_far", 1024, 260, canFar);
let canNear = `<path d="M0 200 L0 60 Q60 50 120 70 L180 40 Q260 30 320 60 L380 50 Q470 40 520 80 L600 60 Q680 50 740 70 L820 40 Q900 30 960 60 L1024 50 L1024 200 Z" fill="#4a1810"/>`;
for (let y = 90; y < 200; y += 22) canNear += `<path d="M0 ${y} Q256 ${y - 8} 512 ${y} T1024 ${y}" stroke="#6a2618" stroke-width="3" fill="none" opacity="0.8"/>`;
save("spr_bg_canyon_near", 1024, 200, canNear);

// ---------- An imp: a little floating demon. 44 x 44, origin centre, facing right ----------
// Frames: floating A, floating B, casting (fire in its hand), shy (hands over its eyes).
function canyonImp(f) {
  const red = "#d8302a", redD = "#7a1010", line = "#2a0404";
  const bob = f === 1 ? 2 : 0;
  let s = `<g transform="translate(0 ${bob})">`;
  // Bat wings and a pointed tail.
  s += `<path d="M14 22 L2 12 L6 22 L1 28 L12 26 Z M30 22 L42 12 L38 22 L43 28 L32 26 Z" fill="${redD}" stroke="${line}" stroke-width="1.2"/>
        <path d="M22 34 Q18 42 26 42 L30 38 L24 39 Q22 38 24 34" fill="${red}" stroke="${line}" stroke-width="1"/>`;
  s += `<ellipse cx="22" cy="26" rx="9" ry="10" fill="${red}" stroke="${line}" stroke-width="1.6"/>`;
  s += `<circle cx="22" cy="16" r="10" fill="${red}" stroke="${line}" stroke-width="1.6"/>
        <path d="M14 9 L12 1 L18 7 M30 9 L32 1 L26 7" fill="#f4e0c0" stroke="${line}" stroke-width="1.2"/>`;
  if (f === 3) {
    s += `<path d="M13 15 L21 13 M31 15 L23 13" stroke="${line}" stroke-width="1"/>
          <path d="M14 22 L18 14 M30 22 L26 14" stroke="${red}" stroke-width="4" stroke-linecap="round"/>
          <ellipse cx="18" cy="14" rx="4" ry="3" fill="${red}" stroke="${line}" stroke-width="1"/><ellipse cx="26" cy="14" rx="4" ry="3" fill="${red}" stroke="${line}" stroke-width="1"/>
          <path d="M19 21 q3 2 6 0" stroke="${line}" stroke-width="1.4" fill="none"/>`;
  } else {
    s += `<ellipse cx="18" cy="15" rx="3.4" ry="3.6" fill="#ffe24a" stroke="${line}" stroke-width="1"/><ellipse cx="26" cy="15" rx="3.4" ry="3.6" fill="#ffe24a" stroke="${line}" stroke-width="1"/>
          <ellipse cx="19" cy="15.5" rx="1.2" ry="2.2" fill="#111"/><ellipse cx="27" cy="15.5" rx="1.2" ry="2.2" fill="#111"/>
          <path d="M14 11 L21 13 M30 11 L23 13" stroke="${line}" stroke-width="1.8" stroke-linecap="round"/>
          <path d="M17 20 Q22 25 27 20 L25 21 L23 20 L21 21 L19 20 Z" fill="#fff" stroke="${line}" stroke-width="1.2"/>`;
    if (f === 2) s += `<path d="M30 26 L38 22" stroke="${red}" stroke-width="4" stroke-linecap="round"/>
          <circle cx="40" cy="20" r="5" fill="#ffb020"/><circle cx="40" cy="20" r="2.6" fill="#fff4a0"/>`;
    else s += `<path d="M14 26 L10 30 M30 26 L34 30" stroke="${red}" stroke-width="4" stroke-linecap="round"/>`;
  }
  return s + `</g>`;
}
for (let f = 0; f < 4; f++) save("imp_" + f, 44, 44, canyonImp(f));

// A fireball, 22 x 22, origin centre.
save("spr_fireball", 22, 22,
  `<circle cx="11" cy="11" r="9" fill="#ff6a1a" opacity="0.6"/><circle cx="11" cy="11" r="6.5" fill="#ffa020"/>
   <circle cx="11" cy="11" r="3.4" fill="#fff2a0"/>`);
// A drop of lava, 14 x 20, origin centre.
save("spr_lavadrop", 14, 20,
  `<path d="M7 1 Q12 10 12 13 A5 5 0 0 1 2 13 Q2 10 7 1 Z" fill="#ff7a1a" stroke="#8a1a06" stroke-width="1.2"/>
   <ellipse cx="5.5" cy="12" rx="1.5" ry="2.5" fill="#ffe27a"/>`);
// A fire pipe set into the rock, nozzle pointing right, 40 x 32, origin (20, 16). Frames: cold,
// glowing (about to fire). It is a solid machine as tall as its tile: snakes stand on its top.
function firePipe(hot) {
  return `<rect x="0" y="1" width="30" height="30" rx="2" fill="#5a5a62" stroke="#1a1a20" stroke-width="2"/>
    <rect x="26" y="1" width="12" height="30" rx="2" fill="#6a6a74" stroke="#1a1a20" stroke-width="2"/>
    <path d="M3 5 L26 5" stroke="#9a9aa8" stroke-width="2"/>
    <path d="M3 26 L26 26" stroke="#3a3a42" stroke-width="2"/>
    <circle cx="8" cy="16" r="2" fill="#2a2a30"/><circle cx="20" cy="16" r="2" fill="#2a2a30"/>
    <ellipse cx="38" cy="16" rx="2" ry="8" fill="${hot ? "#ff7a1a" : "#1a1a20"}"/>
    ${hot ? `<ellipse cx="38" cy="16" rx="1" ry="5" fill="#ffe27a"/>` : ""}`;
}
save("pipe_0", 40, 32, firePipe(false));
save("pipe_1", 40, 32, firePipe(true));
// A flame jet, a piece 48 x 30, origin (0, 15), pointing right. Two frames to flicker.
function flameJet(f) {
  const w = f === 0 ? 0 : 3;
  return `<path d="M0 ${8 - w} Q20 ${2 - w} 48 ${10 + w} Q30 15 48 ${20 - w} Q20 ${28 + w} 0 ${22 + w} Z" fill="#ff5a1a" opacity="0.9"/>
    <path d="M0 11 Q18 ${7 + w} 44 13 Q26 15 44 17 Q18 ${23 - w} 0 19 Z" fill="#ffa020"/>
    <path d="M0 13 Q14 11 34 14 Q14 17 0 17 Z" fill="#fff2a0"/>`;
}
save("flame_0", 48, 30, flameJet(0));
save("flame_1", 48, 30, flameJet(1));

// ---------- The dragon, Ignaroth: a great crimson fire dragon. 300 x 200, origin (150, 100),
// facing right. Bat wings, a golden belly with embers glowing between its plates, swept-back
// ivory horns and a long spiked tail ending in a bony club (his weak spot, so it's the
// palest thing on him). Frames: flying (wings up), flying (wings down), breathing fire (jaws
// open, his chest aglow), tail slam (the tail swung down to the ground behind him), hurt.
// The game's hit spots are tied to these places: body (146, 108), head (260, 55), mouth
// (280, 60), tail club (8, 90), or (18, 190) after a slam; the tail stays left of x 88. ----------
const dragonPts = (p0, p1, p2, p3, n = 40) => {
  // A cubic Bezier sampled into n + 1 points.
  const a = [];
  for (let i = 0; i <= n; i++) {
    const t = i / n, u = 1 - t;
    a.push([u * u * u * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t * t * t * p3[0],
            u * u * u * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t * t * t * p3[1]]);
  }
  return a;
};
const dragonFrame = (pts, i) => {
  // The tangent and normal at point i (the normal is on the left of the way the points run).
  const a = pts[Math.max(0, i - 1)], b = pts[Math.min(pts.length - 1, i + 1)];
  const l = Math.hypot(b[0] - a[0], b[1] - a[1]) || 1;
  const tx = (b[0] - a[0]) / l, ty = (b[1] - a[1]) / l;
  return [tx, ty, ty, -tx];
};
const dragonRibbon = (pts, w, off = () => 0) => {
  // A band along pts, w(t) wide, its middle off(t) away along the normal.
  const L = [], R = [];
  pts.forEach((p, i) => {
    const t = i / (pts.length - 1), [, , nx, ny] = dragonFrame(pts, i), o = off(t), h = w(t) / 2;
    L.push([p[0] + nx * (o + h), p[1] + ny * (o + h)]);
    R.push([p[0] + nx * (o - h), p[1] + ny * (o - h)]);
  });
  return "M" + L.concat(R.reverse()).map(([x, y]) => x.toFixed(1) + " " + y.toFixed(1)).join(" L") + " Z";
};
const dragonSpikes = (pts, t0, t1, n, edge, h, side, fill, line) => {
  // n spikes from t0 to t1 along pts, on the side the normal points to (side 1) or away (-1),
  // raked towards the end of pts; edge(t) is how far that side's edge is from the middle.
  let s = "";
  for (let k = 0; k < n; k++) {
    const t = t0 + (t1 - t0) * k / Math.max(1, n - 1), i = Math.round(t * (pts.length - 1));
    const [tx, ty, nx0, ny0] = dragonFrame(pts, i), nx = nx0 * side, ny = ny0 * side;
    const e = edge(t) - 1, hh = h(t), p = pts[i];
    const bx = p[0] + nx * e, by = p[1] + ny * e;
    s += `<path d="M${(bx - tx * hh * 0.55).toFixed(1)} ${(by - ty * hh * 0.55).toFixed(1)} Q${(bx + nx * hh * 0.7 - tx * hh * 0.1).toFixed(1)} ${(by + ny * hh * 0.7 - ty * hh * 0.1).toFixed(1)} ${(bx + nx * hh + tx * hh * 0.6).toFixed(1)} ${(by + ny * hh + ty * hh * 0.6).toFixed(1)} Q${(bx + nx * hh * 0.25 + tx * hh * 0.35).toFixed(1)} ${(by + ny * hh * 0.25 + ty * hh * 0.35).toFixed(1)} ${(bx + tx * hh * 0.45).toFixed(1)} ${(by + ty * hh * 0.45).toFixed(1)} Z" fill="${fill}" stroke="${line}" stroke-width="1.6" stroke-linejoin="round"/>`;
  }
  return s;
};
function canyonDragon(f) {
  const line = "#1e0406", sc = "#b3221e", scD = "#6a0e10", scL = "#ff7a52", gold = "#ffd46a", seam = f === 2 ? "#ffe680" : "#b85a1c";
  const lerp = (a, b) => (t) => a + (b - a) * t;
  let s = "";
  const up = f === 0 || f === 2 || f === 4;
  // A bat wing: shoulder S, elbow E, wrist W, finger tips F (in order, outermost first), its
  // trailing edge back to the body at B. Arm and finger bones over a glowing membrane.
  const wing = (S, E, W, F, B, grad, bone) => {
    const pts = [W].concat(F);
    let m = `M${S} L${E} L${W} L${F[0]}`;
    for (let i = 1; i < F.length; i++) {
      const a = F[i - 1], b = F[i];
      m += ` Q${(a[0] + b[0]) / 2 * 0.72 + W[0] * 0.28} ${(a[1] + b[1]) / 2 * 0.72 + W[1] * 0.28} ${b}`;
    }
    const a = F[F.length - 1];
    m += ` Q${(a[0] + B[0]) / 2 * 0.7 + W[0] * 0.3} ${(a[1] + B[1]) / 2 * 0.7 + W[1] * 0.3} ${B} Q${(B[0] + S[0]) / 2} ${(B[1] + S[1]) / 2 - 4} ${S} Z`;
    let w = `<path d="${m}" fill="url(#${grad})" stroke="${line}" stroke-width="2.4" stroke-linejoin="round"/>`;
    w += F.map((p) => `<path d="M${W} L${p}" stroke="${line}" stroke-width="4.4" stroke-linecap="round"/><path d="M${W} L${p}" stroke="${bone}" stroke-width="2" stroke-linecap="round"/>`).join("");
    w += `<path d="M${S} L${E} L${W}" stroke="${line}" stroke-width="9" stroke-linecap="round" stroke-linejoin="round" fill="none"/>
          <path d="M${S} L${E} L${W}" stroke="${bone}" stroke-width="5" stroke-linecap="round" stroke-linejoin="round" fill="none"/>
          <circle cx="${E[0]}" cy="${E[1]}" r="4" fill="${bone}" stroke="${line}" stroke-width="1.6"/>`;
    // The thumb claw at the wrist, and a little claw at each finger tip.
    const tx = W[0] - E[0], ty = W[1] - E[1], tl = Math.hypot(tx, ty);
    w += `<path d="M${W[0] - 3} ${W[1] + 2} Q${W[0] + tx / tl * 10} ${W[1] + ty / tl * 10 - 2} ${W[0] + tx / tl * 14 + 4} ${W[1] + ty / tl * 14 + 3} Q${W[0] + tx / tl * 6 + 2} ${W[1] + ty / tl * 6 + 2} ${W[0] + 3} ${W[1] + 3} Z" fill="#f4e4c0" stroke="${line}" stroke-width="1.4"/>`;
    w += `<circle cx="${W[0]}" cy="${W[1]}" r="4.6" fill="${bone}" stroke="${line}" stroke-width="1.6"/>`;
    return w;
  };
  const wingUp = (grad, bone) => wing([166, 86], [140, 50], [164, 12], [[124, 2], [96, 14], [88, 42]], [122, 86], grad, bone);
  const wingDown = (grad, bone) => wing([176, 92], [150, 124], [166, 160], [[128, 188], [102, 172], [96, 140]], [122, 112], grad, bone);
  // The far wing, behind everything.
  s += `<g transform="${up ? "translate(-10 0) rotate(-5 166 86) translate(166 86) scale(0.9) translate(-166 -86)" : "translate(6 -4) rotate(-10 178 90)"}">${up ? wingUp("dgWingFar", "#7a1416") : wingDown("dgWingFar", "#7a1416")}</g>`;
  // The far legs, in shadow.
  const leg = (fill, dx, dy) => {
    const claw = (x, y, a) => `<path d="M${x} ${y} q${4 * Math.cos(a)} ${-1 + 4 * Math.sin(a)} ${7 * Math.cos(a)} ${6 * Math.sin(a) + 2} q${-3} ${-1} ${-6} ${-3} Z" fill="#f4e4c0" stroke="${line}" stroke-width="1.2"/>`;
    return `<g transform="translate(${dx} ${dy})">
      <path d="M112 132 Q106 150 100 160" stroke="${line}" stroke-width="14" stroke-linecap="round" fill="none"/>
      <path d="M112 132 Q106 150 100 160" stroke="${fill}" stroke-width="9.5" stroke-linecap="round" fill="none"/>
      <path d="M100 124 Q108 104 132 110 Q146 120 136 136 Q122 146 108 142 Q98 136 100 124 Z" fill="${fill}" stroke="${line}" stroke-width="2.2"/>
      <path d="M106 120 Q116 110 130 114" stroke="#ff8a62" stroke-width="2.4" fill="none" stroke-linecap="round" opacity="${dx ? 0 : 0.5}"/>
      <path d="M92 162 Q100 156 110 160 Q108 166 100 166 Z" fill="${fill}" stroke="${line}" stroke-width="2"/>
      ${claw(104, 164, 1.2)}${claw(97, 164, 1.6)}${claw(110, 162, 0.8)}
      <path d="M190 126 Q196 140 204 148" stroke="${line}" stroke-width="12" stroke-linecap="round" fill="none"/>
      <path d="M190 126 Q196 140 204 148" stroke="${fill}" stroke-width="8" stroke-linecap="round" fill="none"/>
      <circle cx="205" cy="149" r="5.5" fill="${fill}" stroke="${line}" stroke-width="1.8"/>
      ${claw(206, 152, 1.0)}${claw(210, 150, 0.4)}</g>`;
  };
  s += leg("#6a1012", 10, -4);
  // The tail: from the hip out behind (to the left), tapering, spiked along the top, its
  // golden underside running on from the belly, ending in the club.
  const tp = f === 3 ? dragonPts([104, 118], [70, 130], [38, 146], [24, 182]) : dragonPts([104, 114], [66, 132], [44, 76], [16, 90]);
  const club = f === 3 ? [18, 190] : [8, 90];
  const tw = lerp(30, 9);
  s += dragonSpikes(tp, 0.12, 0.86, 7, (t) => tw(t) / 2, lerp(13, 6), -1, "#3a0a0c", line);
  s += `<path d="${dragonRibbon(tp, tw)}" fill="url(#dgBody)" stroke="${line}" stroke-width="2.6" stroke-linejoin="round"/>
        <path d="${dragonRibbon(tp, lerp(11, 3), (t) => tw(t) / 2 - lerp(11, 3)(t) / 2 - 1.5)}" fill="url(#dgBelly)"/>
        <path d="${dragonRibbon(tp, lerp(4, 1.5), (t) => 5 - tw(t) / 2)}" fill="${scL}" opacity="0.55"/>`;
  // The club: a knob of bone bristling with spikes (none on the side the tail joins it).
  const last = tp[tp.length - 4], ta = Math.atan2(last[1] - club[1], last[0] - club[0]);
  let spikes = "";
  for (let k = 0; k < 8; k++) {
    const a = ta + Math.PI / 4 + k * (Math.PI * 1.5) / 7;
    const c = Math.cos(a), sn = Math.sin(a), px = -sn, py = c;
    spikes += `<path d="M${club[0] + c * 11 + px * 5} ${club[1] + sn * 11 + py * 5} L${club[0] + c * 26} ${club[1] + sn * 26} L${club[0] + c * 11 - px * 5} ${club[1] + sn * 11 - py * 5} Z" fill="url(#dgHorn)" stroke="${line}" stroke-width="1.8" stroke-linejoin="round"/>`;
  }
  s += spikes + `<circle cx="${club[0]}" cy="${club[1]}" r="15" fill="url(#dgClub)" stroke="${line}" stroke-width="2.6"/>
        <path d="M${club[0] - 8} ${club[1] - 6} Q${club[0] - 2} ${club[1] - 12} ${club[0] + 6} ${club[1] - 9}" stroke="#fff" stroke-width="2.4" fill="none" stroke-linecap="round" opacity="0.8"/>
        <path d="M${club[0] - 4} ${club[1] + 3} l4 -3 l3 5 M${club[0] + 5} ${club[1] + 4} l3 -4" stroke="#8a6a3a" stroke-width="1.6" fill="none"/>
        <circle cx="${club[0] + Math.cos(ta) * 14}" cy="${club[1] + Math.sin(ta) * 14}" r="6" fill="${scD}" stroke="${line}" stroke-width="2"/>`;
  // The body: a deep chest, the back curving down to the hips.
  const body = "M92 112 C98 84 128 74 158 78 C182 80 200 86 208 100 C216 116 208 136 188 144 C162 154 124 152 104 140 C92 132 88 122 92 112 Z";
  const back = dragonPts([204, 96], [190, 82], [130, 70], [96, 104]);
  s += dragonSpikes(back, 0.05, 0.9, 7, () => 1, (t) => 17 - 8 * Math.abs(t - 0.4), -1, "#3a0a0c", line);
  s += `<clipPath id="dgClip"><path d="${body}"/></clipPath>
        <path d="${body}" fill="url(#dgBody)" stroke="${line}" stroke-width="3"/>
        <g clip-path="url(#dgClip)">`;
  // The belly, in golden plates; the seams glow with the fire inside him.
  const bc = dragonPts([90, 118], [122, 146], [178, 142], [214, 102]);
  s += `<path d="M${bc.map(([x, y]) => x.toFixed(1) + " " + y.toFixed(1)).join(" L")} L214 170 L90 170 Z" fill="url(#dgBelly)" stroke="${line}" stroke-width="2.4"/>`;
  for (let k = 4; k < bc.length - 2; k += 4) {
    const [, , nx, ny] = dragonFrame(bc, k), p = bc[k];
    s += `<path d="M${p[0].toFixed(1)} ${p[1].toFixed(1)} l${(-nx * 34).toFixed(1)} ${(-ny * 34).toFixed(1)}" stroke="${seam}" stroke-width="${f === 2 ? 2.6 : 1.8}" ${f === 2 ? 'filter="url(#dgBlur)"' : ""}/>`;
  }
  // Scales and a sheen along his back.
  [[118, 100], [134, 92], [150, 100], [166, 92], [182, 102], [128, 112], [146, 116], [164, 112], [196, 108]].forEach(([x, y]) =>
    s += `<path d="M${x - 5} ${y} q5 6 10 0" stroke="${scD}" stroke-width="1.8" fill="none" opacity="0.7"/>`);
  s += `<path d="M104 102 Q128 82 168 84 Q192 86 202 98" stroke="${scL}" stroke-width="5" fill="none" stroke-linecap="round" opacity="0.5"/></g>`;
  // The neck, golden down the throat, spiked down the back, up to the head.
  const np = dragonPts([188, 104], [208, 96], [214, 70], [242, 58], 30);
  const nw = lerp(38, 26);
  s += dragonSpikes(np, 0.1, 0.8, 4, (t) => nw(t) / 2, lerp(13, 9), 1, "#3a0a0c", line);
  s += `<path d="${dragonRibbon(np, nw)}" fill="url(#dgBody)" stroke="${line}" stroke-width="2.6" stroke-linejoin="round"/>
        <path d="${dragonRibbon(np, lerp(15, 10), (t) => -(nw(t) / 2 - lerp(15, 10)(t) / 2 - 1.5))}" fill="url(#dgBelly)"/>`;
  for (let k = 5; k < np.length - 3; k += 5) {
    const [, , nx, ny] = dragonFrame(np, k), p = np[k], e = nw(k / (np.length - 1)) / 2;
    s += `<path d="M${(p[0] - nx * (e - 14)).toFixed(1)} ${(p[1] - ny * (e - 14)).toFixed(1)} l${(-nx * 13).toFixed(1)} ${(-ny * 13).toFixed(1)}" stroke="${seam}" stroke-width="1.6"/>`;
  }
  if (f === 2) {
    // Breathing fire: his chest and throat glow.
    s += `<ellipse cx="200" cy="108" rx="30" ry="24" fill="url(#dgGlow)"/><ellipse cx="222" cy="80" rx="16" ry="20" fill="url(#dgGlow)"/>`;
  }
  // The head. Jaw open wide to breathe fire, a little to roar when hurt.
  const ja = f === 2 ? 26 : f === 4 ? 18 : 4;
  const horn = (pts, w, fill) => `<path d="${dragonRibbon(pts, w)}" fill="${fill}" stroke="${line}" stroke-width="2" stroke-linejoin="round"/>`;
  const farHorn = dragonPts([240, 44], [228, 32], [214, 30], [198, 34], 20);
  const nearHorn = dragonPts([246, 40], [236, 22], [222, 12], [202, 12], 24);
  s += horn(farHorn, lerp(10, 1.5), "#b89868");
  // Frills behind the jaw.
  s += `<path d="M236 58 L214 56 L232 50 Z M238 66 L216 74 L236 60 Z" fill="url(#dgHorn)" stroke="${line}" stroke-width="1.6" stroke-linejoin="round"/>`;
  // Inside the mouth (only seen when it opens), then the lower jaw with its teeth.
  const jr = (x, y) => {
    const a = ja * Math.PI / 180, dx = x - 244, dy = y - 63;
    return [244 + dx * Math.cos(a) - dy * Math.sin(a), 63 + dx * Math.sin(a) + dy * Math.cos(a)];
  };
  const jt = jr(288, 62);
  s += `<path d="M244 62 L292 60 L${jt[0].toFixed(1)} ${jt[1].toFixed(1)} Z" fill="#4a0408" stroke="${line}" stroke-width="2"/>`;
  if (ja > 10) s += `<path d="M250 66 Q${(jt[0] - 14).toFixed(1)} ${(jt[1] - 6).toFixed(1)} ${(jt[0] - 6).toFixed(1)} ${(jt[1] - 10).toFixed(1)}" stroke="#d8405a" stroke-width="5" stroke-linecap="round" fill="none"/>`;
  s += `<g transform="rotate(${ja} 244 63)">
        ${[258, 268, 278].map((x) => `<path d="M${x} 62 l3 -6 l3 6 Z" fill="#fff8e8" stroke="${line}" stroke-width="1"/>`).join("")}
        <path d="M240 62 L290 61 Q292 68 284 70 L254 75 Q242 74 240 62 Z" fill="url(#dgBody)" stroke="${line}" stroke-width="2.2" stroke-linejoin="round"/>
        <path d="M252 72 L282 68" stroke="${gold}" stroke-width="2.4" opacity="0.8"/>
        <path d="M262 74 l-2 6 l6 -5 M274 72 l0 6 l5 -6" fill="#f4e4c0" stroke="${line}" stroke-width="1.2"/></g>`;
  // The skull: a long snout, a heavy brow.
  s += `<path d="M230 52 C232 36 250 30 266 37 L288 45 Q298 48 298 56 L293 61 L252 64 Q236 66 230 52 Z" fill="url(#dgBody)" stroke="${line}" stroke-width="2.6" stroke-linejoin="round"/>
        <path d="M244 38 Q262 34 286 46" stroke="${scL}" stroke-width="3" fill="none" stroke-linecap="round" opacity="0.6"/>
        ${[256, 264, 272, 281].map((x) => `<path d="M${x} 61.5 l2.5 ${x === 281 ? 9 : 5} l2.5 ${x === 281 ? -9 : -5} Z" fill="#fff8e8" stroke="${line}" stroke-width="1"/>`).join("")}
        <path d="M286 49 q4 -1 6 2" stroke="${line}" stroke-width="2.4" fill="none" stroke-linecap="round"/>
        <path d="M244 56 q4 3 8 0 M240 48 q4 3 7 0" stroke="${scD}" stroke-width="1.6" fill="none" opacity="0.8"/>`;
  s += horn(nearHorn, lerp(13, 1.5), "url(#dgHorn)");
  s += [0.25, 0.45, 0.65].map((t) => {
    const i = Math.round(t * 24), [, , nx, ny] = dragonFrame(nearHorn, i), p = nearHorn[i], h = (13 - 11.5 * t) / 2;
    return `<path d="M${(p[0] + nx * h).toFixed(1)} ${(p[1] + ny * h).toFixed(1)} L${(p[0] - nx * h).toFixed(1)} ${(p[1] - ny * h).toFixed(1)}" stroke="#8a6a3a" stroke-width="1.4"/>`;
  }).join("");
  // The eye: a glowing slit under a scowling brow (screwed shut when hurt).
  if (f === 4) {
    s += `<path d="M250 41 L264 47 L251 51" stroke="${line}" stroke-width="3.2" fill="none" stroke-linecap="round" stroke-linejoin="round"/>
          <path d="M268 34 l4 -6 M274 38 l6 -3 M262 32 l0 -6" stroke="#ffd040" stroke-width="2.4" stroke-linecap="round"/>`;
  } else {
    s += `<circle cx="259" cy="46" r="${f === 2 ? 13 : 10}" fill="url(#dgGlow)"/>
          <path d="M249 46 Q257 39 268 46 Q259 52 249 46 Z" fill="url(#dgEye)" stroke="${line}" stroke-width="1.6"/>
          <ellipse cx="260" cy="46" rx="1.6" ry="4" fill="#3a0404"/><circle cx="256" cy="44" r="1.2" fill="#fff"/>`;
  }
  s += `<path d="M244 41 Q256 31 274 44 L270 46 Q257 38 246 45 Z" fill="${line}"/>`;
  if (f === 0 || f === 1) {
    // Smoke curling up from his nostril.
    const o = f * 3;
    s += `<g fill="#6a5a58" opacity="0.55"><circle cx="${294 + o}" cy="${42 - o}" r="3.4"/><circle cx="${297 - o}" cy="${33 - o}" r="4.4"/><circle cx="${293 + o}" cy="${23 - o}" r="5"/></g>`;
  }
  if (f === 2) {
    // A gout of flame from his jaws.
    s += `<path d="M286 62 Q298 50 304 46 L304 92 Q296 86 284 70 Z" fill="#ff4a14" opacity="0.9"/>
          <path d="M286 63 Q298 56 304 55 L304 83 Q296 78 286 68 Z" fill="#ffa020"/>
          <path d="M287 64 Q298 62 304 62 L304 74 Q296 72 287 67 Z" fill="#fff4b0"/>`;
  }
  // The near legs, then the near wing over everything.
  s += leg("url(#dgBody)", 0, 0);
  s += up ? wingUp("dgWing", sc) : wingDown("dgWing", sc);
  return s;
}
const dragonDefs = `<radialGradient id="dgBody" cx="0.4" cy="0.3" r="0.8"><stop offset="0" stop-color="#f0503c"/><stop offset="0.55" stop-color="#b3221e"/><stop offset="1" stop-color="#5e0c10"/></radialGradient>
<linearGradient id="dgBelly" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffe08a"/><stop offset="0.5" stop-color="#f0a040"/><stop offset="1" stop-color="#b8601e"/></linearGradient>
<radialGradient id="dgWing" gradientUnits="userSpaceOnUse" cx="170" cy="90" r="105"><stop offset="0" stop-color="#4a080c"/><stop offset="0.55" stop-color="#8e1a1a"/><stop offset="1" stop-color="#e8603a"/></radialGradient>
<radialGradient id="dgWingFar" gradientUnits="userSpaceOnUse" cx="170" cy="90" r="105"><stop offset="0" stop-color="#2e0406"/><stop offset="0.6" stop-color="#5a0e10"/><stop offset="1" stop-color="#9a2e20"/></radialGradient>
<linearGradient id="dgHorn" x1="0" y1="1" x2="1" y2="0"><stop offset="0" stop-color="#fff6dc"/><stop offset="0.6" stop-color="#e0c08a"/><stop offset="1" stop-color="#8a6a3a"/></linearGradient>
<radialGradient id="dgClub" cx="0.38" cy="0.32" r="0.75"><stop offset="0" stop-color="#fffaf0"/><stop offset="0.55" stop-color="#ead0a0"/><stop offset="1" stop-color="#a07a44"/></radialGradient>
<radialGradient id="dgEye" cx="0.5" cy="0.5" r="0.6"><stop offset="0" stop-color="#fffbd0"/><stop offset="0.5" stop-color="#ffd02a"/><stop offset="1" stop-color="#ff7a10"/></radialGradient>
<radialGradient id="dgGlow"><stop offset="0" stop-color="#ffe060" stop-opacity="0.85"/><stop offset="0.45" stop-color="#ff9a20" stop-opacity="0.5"/><stop offset="1" stop-color="#ff5a10" stop-opacity="0"/></radialGradient>
<filter id="dgBlur" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="0.8"/></filter>`;
// (Saved 20 px wider, everything 16 px right, so the tail club fits: 320 x 200, origin (166, 100).)
for (let f = 0; f < 5; f++) save("dragon_" + f, 320, 200, `<g transform="translate(16 0)">${canyonDragon(f)}</g>`, dragonDefs);

// ---------- A firefighter's helmet: what a snake wears after hatching from a scorched egg.
// 44 x 30, origin (22, 22) (the brim), facing right.
save("spr_firehat", 44, 30,
  `<path d="M2 22 Q22 16 42 24 Q40 28 22 26 Q6 26 2 22 Z" fill="#b81818" stroke="#3a0404" stroke-width="1.6"/>
   <path d="M8 22 Q8 4 24 3 Q38 4 38 22 Z" fill="#e02828" stroke="#3a0404" stroke-width="1.8"/>
   <path d="M23 3 Q25 12 23 22" stroke="#a01010" stroke-width="3" fill="none"/>
   <path d="M12 12 Q16 6 22 5" stroke="#ff9a8a" stroke-width="2" fill="none" opacity="0.8"/>
   <path d="M27 9 L34 9 L34 16 Q30.5 19 27 16 Z" fill="#ffd040" stroke="#7a5000" stroke-width="1.2"/>
   <circle cx="30.5" cy="12.5" r="1.6" fill="#b81818"/>`);

// ---------- The ember flower: a lovely flower of the ash fields... until a snake comes close.
// 72 x 84, origin (36, 82) (her roots), facing right. Frames: swaying (two), angry (red in the
// face, petals bristling, leaves up), slapping (a leaf swung out to the right).
function emberFlower(f) {
  const line = "#2a0a18", stem = "#3a9a3a", stemD = "#1a5a1a";
  const angry = f >= 2;
  const sway = f === 1 ? 3 : (f === 0 ? -2 : 0);
  const pet = angry ? "#ff3a5a" : "#ff8ac8", petD = angry ? "#9a0a2a" : "#c8408a";
  let s = `<path d="M36 82 Q${34 + sway} 60 ${36 + sway} 40" stroke="${stemD}" stroke-width="7" fill="none"/>
           <path d="M36 82 Q${34 + sway} 60 ${36 + sway} 40" stroke="${stem}" stroke-width="4.5" fill="none"/>`;
  // Leaves: resting, raised (angry), or one swung out in a slap.
  const leaf = (x, y, ang, len) => `<g transform="translate(${x} ${y}) rotate(${ang})"><path d="M0 0 Q${len * 0.5} ${-len * 0.32} ${len} 0 Q${len * 0.5} ${len * 0.32} 0 0 Z" fill="${stem}" stroke="${stemD}" stroke-width="1.6"/><path d="M2 0 L${len - 4} 0" stroke="${stemD}" stroke-width="1"/></g>`;
  if (f === 3) s += leaf(36, 62, 190, 24) + leaf(37, 58, -8, 36);
  else if (f === 2) s += leaf(35, 64, 220, 24) + leaf(37, 62, -40, 24);
  else s += leaf(35, 68, 160, 22) + leaf(37, 64, 20, 22);
  // Petals round the face.
  const cx = 36 + sway, cy = 30;
  for (let i = 0; i < 8; i++) {
    const a = i / 8 * Math.PI * 2 + (f === 1 ? 0.1 : 0);
    const px = cx + Math.cos(a) * 15, py = cy + Math.sin(a) * 15;
    const r = angry ? 9 : 10;
    s += angry
      ? `<path d="M${cx + Math.cos(a - 0.3) * 9} ${cy + Math.sin(a - 0.3) * 9} L${cx + Math.cos(a) * 27} ${cy + Math.sin(a) * 27} L${cx + Math.cos(a + 0.3) * 9} ${cy + Math.sin(a + 0.3) * 9} Z" fill="${pet}" stroke="${petD}" stroke-width="1.4"/>`
      : `<ellipse cx="${px}" cy="${py}" rx="${r}" ry="${r * 0.7}" transform="rotate(${a * 180 / Math.PI} ${px} ${py})" fill="${pet}" stroke="${petD}" stroke-width="1.4"/>`;
  }
  s += `<circle cx="${cx}" cy="${cy}" r="12" fill="${angry ? "#ffb020" : "#ffe060"}" stroke="${line}" stroke-width="1.6"/>`;
  if (angry) {
    s += `<path d="M${cx - 8} ${cy - 6} L${cx - 2} ${cy - 3} M${cx + 8} ${cy - 6} L${cx + 2} ${cy - 3}" stroke="${line}" stroke-width="2.2" stroke-linecap="round"/>
          <circle cx="${cx - 4}" cy="${cy}" r="1.8" fill="${line}"/><circle cx="${cx + 4}" cy="${cy}" r="1.8" fill="${line}"/>
          <path d="M${cx - 5} ${cy + 7} Q${cx} ${cy + 3} ${cx + 5} ${cy + 7}" stroke="${line}" stroke-width="1.8" fill="none"/>
          <ellipse cx="${cx - 8}" cy="${cy + 4}" rx="3" ry="2" fill="#ff3020" opacity="0.7"/><ellipse cx="${cx + 8}" cy="${cy + 4}" rx="3" ry="2" fill="#ff3020" opacity="0.7"/>`;
    s += `<path d="M${cx + 14} ${cy - 14} l4 -4 m-2 6 l6 -1 m-10 -4 l1 -6" stroke="#ff2020" stroke-width="2" stroke-linecap="round"/>`;
  } else {
    s += `<path d="M${cx - 7} ${cy - 1} q3 -3 6 0 M${cx + 1} ${cy - 1} q3 -3 6 0" stroke="${line}" stroke-width="1.6" fill="none"/>
          <path d="M${cx - 4} ${cy + 5} Q${cx} ${cy + 8} ${cx + 4} ${cy + 5}" stroke="${line}" stroke-width="1.6" fill="none"/>
          <ellipse cx="${cx - 7}" cy="${cy + 4}" rx="2.6" ry="1.6" fill="#ff8a8a" opacity="0.7"/><ellipse cx="${cx + 7}" cy="${cy + 4}" rx="2.6" ry="1.6" fill="#ff8a8a" opacity="0.7"/>`;
  }
  if (f === 3) s += `<path d="M64 46 l6 -4 M66 56 l6 0 M64 66 l6 4" stroke="#fff" stroke-width="2.4" stroke-linecap="round"/>`;
  return s;
}
for (let f = 0; f < 4; f++) save("eflower_" + f, 72, 84, emberFlower(f));

// ---------- Malvira, the imp queen: a great imp in a crown, her robe trailing off into smoke.
// 180 x 170, origin (90, 85), facing right. Frames: floating (two), casting (both hands up, a
// ball of fire between them), hurt, shy (eyes covered: she fades away).
function impQueen(f) {
  const red = "#c8282a", redD = "#6a0a10", line = "#200206", robe = "#3a0a2a", robeL = "#6a1a4a", gold = "#ffc030";
  const bob = f === 1 ? 4 : 0;
  let s = `<g transform="translate(0 ${bob})">`;
  // Great bat wings.
  const wingUp = f === 1 ? 8 : 0;
  s += `<path d="M66 70 L10 ${34 + wingUp} L22 66 L4 84 L30 86 L20 104 L62 94 Z" fill="${redD}" stroke="${line}" stroke-width="2"/>
        <path d="M66 70 L22 66 M62 94 L30 86" stroke="${line}" stroke-width="1.4"/>
        <path d="M114 70 L170 ${34 + wingUp} L158 66 L176 84 L150 86 L160 104 L118 94 Z" fill="${redD}" stroke="${line}" stroke-width="2"/>
        <path d="M114 70 L158 66 M118 94 L150 86" stroke="${line}" stroke-width="1.4"/>`;
  // The robe trailing into smoke.
  s += `<path d="M64 76 Q60 120 72 150 Q80 140 86 162 Q92 142 100 158 Q108 136 116 150 Q122 118 116 76 Z" fill="${robe}" stroke="${line}" stroke-width="2"/>
        <path d="M78 90 Q76 120 82 144 M100 90 Q104 118 100 146" stroke="${robeL}" stroke-width="3" fill="none"/>
        <path d="M70 78 Q90 92 110 78" stroke="${gold}" stroke-width="3" fill="none"/>`;
  // Head, horns, crown.
  s += `<circle cx="90" cy="54" r="24" fill="${red}" stroke="${line}" stroke-width="2.4"/>
        <path d="M70 40 Q56 24 60 8 Q66 26 78 34 Z M110 40 Q124 24 120 8 Q114 26 102 34 Z" fill="#f4e0c0" stroke="${line}" stroke-width="1.8"/>
        <path d="M74 32 L76 16 L83 26 L90 12 L97 26 L104 16 L106 32 Z" fill="${gold}" stroke="#7a4a00" stroke-width="1.6"/>
        <circle cx="90" cy="24" r="3" fill="#ff3a6a"/>`;
  const arm = (x0, y0, x1, y1) => `<path d="M${x0} ${y0} L${x1} ${y1}" stroke="${line}" stroke-width="10" stroke-linecap="round"/><path d="M${x0} ${y0} L${x1} ${y1}" stroke="${red}" stroke-width="7" stroke-linecap="round"/><circle cx="${x1}" cy="${y1}" r="5" fill="${red}" stroke="${line}" stroke-width="1.4"/>`;
  if (f === 4) {
    // Shy: hands over her eyes.
    s += `<path d="M76 58 Q90 64 104 58" stroke="${line}" stroke-width="1.8" fill="none"/>`
       + arm(70, 80, 80, 50) + arm(110, 80, 100, 50)
       + `<ellipse cx="80" cy="50" rx="9" ry="7" fill="${red}" stroke="${line}" stroke-width="1.6"/><ellipse cx="100" cy="50" rx="9" ry="7" fill="${red}" stroke="${line}" stroke-width="1.6"/>`;
  } else if (f === 3) {
    s += `<path d="M76 46 l8 4 l-8 4 M104 46 l-8 4 l8 4" stroke="${line}" stroke-width="2.4" fill="none"/>
          <ellipse cx="90" cy="66" rx="7" ry="5" fill="#3a0006" stroke="${line}" stroke-width="1.4"/>`
       + arm(70, 80, 50, 70) + arm(110, 80, 130, 70);
  } else {
    s += `<ellipse cx="81" cy="50" rx="6" ry="6.5" fill="#ffe24a" stroke="${line}" stroke-width="1.4"/><ellipse cx="99" cy="50" rx="6" ry="6.5" fill="#ffe24a" stroke="${line}" stroke-width="1.4"/>
          <ellipse cx="82.5" cy="51" rx="2" ry="4" fill="#111"/><ellipse cx="100.5" cy="51" rx="2" ry="4" fill="#111"/>
          <path d="M72 42 L84 46 M108 42 L96 46" stroke="${line}" stroke-width="3" stroke-linecap="round"/>
          <path d="M78 62 Q90 74 102 62 L98 64 L95 62 L92 65 L88 62 L85 65 L82 62 Z" fill="#fff" stroke="${line}" stroke-width="1.6"/>`;
    if (f === 2) {
      s += arm(70, 80, 70, 22) + arm(110, 80, 110, 22)
         + `<circle cx="90" cy="19" r="16" fill="#ff6a1a" opacity="0.55"/><circle cx="90" cy="19" r="11" fill="#ffa020"/><circle cx="90" cy="19" r="5.5" fill="#fff4a0"/>`;
    } else s += arm(70, 80, 56, 100) + arm(110, 80, 124, 100);
  }
  return s + `</g>`;
}
for (let f = 0; f < 5; f++) save("impqueen_" + f, 180, 170, impQueen(f));

// =====================================================================================
// ---------- Level 16, the swamps: night, mud, fireflies, snails, frogs, the frog queen ----------
// =====================================================================================
// The meadow tiles recoloured: dark peat under teal moss. (The scenery is painted in pale greys:
// the level tints it from blue-green to purple as the snakes go along.)
const SW = {
  [C.grass]: "#3a8a6a", [C.grassLight]: "#6ac0a0", [C.grassDark]: "#1e5a48", [C.grassLine]: "#0a2a22",
  [C.dirt]: "#2a2a1e", [C.stone]: "#3e4c3c", [C.stoneLight]: "#5e6e58", [C.stoneDark]: "#1e2a20", [C.mortar]: "#0e140e",
  "#d6ff9a": "#a0ffd8",
};
const recolorSwamp = (s) => Object.entries(SW).reduce((t, [a, b]) => t.split(a).join(b), s);
const swampTiles = tiles.map(recolorSwamp);
save("spr_tiles_swamp", 32 * swampTiles.length, 32,
  swampTiles.map((t, i) => `<g transform="translate(${i * 32},0)" clip-path="url(#cell)">${t}</g>`).join(""),
  recolorSwamp(stoneGrad) + `<clipPath id="cell"><rect x="0" y="0" width="32" height="32"/></clipPath>`);

// Far: a big moon, stars, low hills and dead trees in the distance.
let swFar = `<circle cx="760" cy="70" r="52" fill="#f4f4e8" opacity="0.9"/><circle cx="742" cy="58" r="9" fill="#d8d8cc"/><circle cx="780" cy="86" r="13" fill="#dcdcd0"/><circle cx="770" cy="50" r="5" fill="#d8d8cc"/>
  <circle cx="760" cy="70" r="80" fill="#ffffff" opacity="0.08"/>`;
for (let i = 0; i < 40; i++) swFar += `<circle cx="${(i * 197) % 1024}" cy="${10 + (i * 71) % 120}" r="${1 + (i % 3) * 0.6}" fill="#ffffff" opacity="${0.4 + (i % 4) * 0.15}"/>`;
swFar += `<path d="M0 260 L0 190 Q120 160 240 186 Q360 210 480 176 Q600 150 720 182 Q840 206 960 178 L1024 184 L1024 260 Z" fill="#6a7a84"/>`;
const deadTree = (x, h, sc) => `<g transform="translate(${x} 200) scale(${sc})"><path d="M-6 0 L-3 ${-h} L3 ${-h} L6 0 Z" fill="#56646e"/>
  <path d="M0 ${-h * 0.6} L-28 ${-h * 0.85} M0 ${-h * 0.75} L24 ${-h * 1.0} M0 ${-h * 0.4} L22 ${-h * 0.55} M-14 ${-h * 0.72} L-20 ${-h * 0.95}" stroke="#56646e" stroke-width="4" stroke-linecap="round"/></g>`;
[[90, 110, 1], [300, 80, 0.8], [520, 130, 1.1], [880, 95, 0.9], [990, 70, 0.7]].forEach(([x, h, sc]) => swFar += deadTree(x, h, sc));
save("spr_bg_swamp_far", 1024, 260, swFar);
// Mist: soft bands drifting over the swamp.
let swMist = "";
for (let i = 0; i < 9; i++) swMist += `<ellipse cx="${60 + i * 120}" cy="${60 + (i % 3) * 18}" rx="${110 + (i % 2) * 40}" ry="${14 + (i % 3) * 5}" fill="#ffffff" opacity="0.18"/>`;
save("spr_bg_swamp_mist", 1024, 130, swMist);
// Near: twisted trees hung with moss, cattails and reeds.
let swNear = `<path d="M0 200 L0 150 Q100 140 200 150 Q320 160 440 146 Q560 136 680 152 Q800 164 920 148 L1024 150 L1024 200 Z" fill="#3a4650"/>`;
const mossTree = (x) => `<path d="M${x - 16} 200 Q${x - 8} 130 ${x - 6} 70 L${x + 6} 70 Q${x + 10} 130 ${x + 18} 200 Z" fill="#38444e"/>
  <path d="M${x} 74 Q${x - 30} 40 ${x - 80} 30 M${x} 74 Q${x + 34} 36 ${x + 86} 34 M${x - 2} 100 Q${x - 24} 84 ${x - 52} 82 M${x} 70 Q${x + 4} 40 ${x - 6} 14" stroke="#38444e" stroke-width="8" fill="none" stroke-linecap="round"/>
  <path d="M${x - 70} 32 Q${x - 74} 56 ${x - 68} 76 M${x - 50} 38 Q${x - 54} 64 ${x - 48} 88 M${x + 70} 36 Q${x + 74} 60 ${x + 68} 80 M${x + 46} 44 Q${x + 50} 72 ${x + 44} 96 M${x - 40} 84 Q${x - 44} 100 ${x - 38} 114" stroke="#5a6a6a" stroke-width="3" fill="none" opacity="0.9"/>`;
[120, 470, 830].forEach((x) => swNear += mossTree(x));
for (let i = 0; i < 26; i++) {
  const x = 20 + i * 39 + (i % 3) * 7, h = 40 + (i * 13) % 34;
  swNear += `<path d="M${x} 200 Q${x + 2} ${200 - h / 2} ${x - 2} ${200 - h}" stroke="#46545c" stroke-width="2.4" fill="none"/>`;
  if (i % 3 === 0) swNear += `<rect x="${x - 4}" y="${200 - h - 16}" width="7" height="18" rx="3.5" fill="#4a3a36"/>`;
}
save("spr_bg_swamp_near", 1024, 200, swNear);

// ---------- The swamp snail: a slug with a spiral shell. 60 x 48, origin (30, 46), facing right.
// Frames: crawling (two), spikes out (all round the shell, and straight out ahead and behind).
function swampSnail(f) {
  const body = "#c8d880", bodyD = "#6a7a30", line = "#1a1a0a", shell = "#8a5aa8", shellD = "#4a2a68", shellL = "#c09ae0";
  const st = f === 1 ? 2 : 0;
  let s = "";
  if (f === 2) {
    // The spikes, behind the shell: all round it, and flat ahead and behind along the ground.
    for (let i = 0; i < 9; i++) {
      const a = Math.PI + i / 8 * Math.PI;
      const cx = 26, cy = 26, r1 = 14, r2 = 26;
      s += `<path d="M${cx + Math.cos(a - 0.18) * r1} ${cy + Math.sin(a - 0.18) * r1} L${cx + Math.cos(a) * r2} ${cy + Math.sin(a) * r2} L${cx + Math.cos(a + 0.18) * r1} ${cy + Math.sin(a + 0.18) * r1} Z" fill="#f4f0e0" stroke="${line}" stroke-width="1.2"/>`;
    }
    s += `<path d="M48 38 L60 40 L48 43 Z M10 38 L0 40 L10 43 Z" fill="#f4f0e0" stroke="${line}" stroke-width="1.2"/>`;
  }
  // The slug body (stretching while it crawls), its head and eye stalks.
  s += `<path d="M${6 - st} 44 Q${4 - st} 36 14 34 L44 34 Q54 30 54 40 Q54 46 46 46 L8 46 Q${4 - st} 46 ${6 - st} 44 Z" fill="${body}" stroke="${line}" stroke-width="1.6"/>
        <path d="M46 34 L50 ${18 + st} M50 33 L56 ${20 + st}" stroke="${bodyD}" stroke-width="2.4" stroke-linecap="round"/>
        <circle cx="50" cy="${18 + st}" r="3" fill="#fff" stroke="${line}" stroke-width="1"/><circle cx="56" cy="${20 + st}" r="3" fill="#fff" stroke="${line}" stroke-width="1"/>
        <circle cx="51" cy="${18 + st}" r="1.4" fill="#111"/><circle cx="57" cy="${20 + st}" r="1.4" fill="#111"/>`;
  if (f === 2) s += `<path d="M47 22 l4 2 M53 24 l4 -1" stroke="${line}" stroke-width="1.4"/><path d="M48 41 q3 -2 6 0" stroke="${line}" stroke-width="1.2" fill="none"/>`;
  else s += `<path d="M48 41 q3 2 6 0" stroke="${line}" stroke-width="1.2" fill="none"/>`;
  // The shell: a spiral.
  s += `<circle cx="26" cy="26" r="15" fill="${shell}" stroke="${line}" stroke-width="1.8"/>
        <path d="M26 26 m0 -3 a3 3 0 1 1 -3 3 a6 6 0 1 1 6 6 a9 9 0 1 1 -9 -9 a12 12 0 0 1 12 -2" stroke="${shellD}" stroke-width="2" fill="none"/>
        <path d="M16 18 Q22 12 30 13" stroke="${shellL}" stroke-width="2" fill="none" opacity="0.8"/>`;
  return s;
}
for (let f = 0; f < 3; f++) save("snail_" + f, 60, 48, swampSnail(f));

// ---------- The bush frog: hides in a bush and leaps out at snakes (and eats mosquitoes).
// 60 x 50, origin (30, 48), facing right. Frames: sitting, leaping, mouth open (snapping).
function swampFrog(f) {
  const g = "#4aa83a", gD = "#1e5a16", gL = "#9ad870", line = "#0a1a06";
  let s = "";
  if (f === 3) {
    // Hiding in the bush: only the top of its head and its eyes peep out over the leaves.
    return `<path d="M14 20 Q30 8 46 20 Z" fill="${g}" stroke="${line}" stroke-width="1.4"/>
      <circle cx="22" cy="12" r="7" fill="${g}" stroke="${line}" stroke-width="1.4"/><circle cx="38" cy="12" r="7" fill="${g}" stroke="${line}" stroke-width="1.4"/>
      <circle cx="23" cy="12" r="4" fill="#fff"/><circle cx="39" cy="12" r="4" fill="#fff"/><circle cx="24.5" cy="12.5" r="2" fill="#111"/><circle cx="40.5" cy="12.5" r="2" fill="#111"/>
      <path d="M16 9 Q22 5 28 9 M32 9 Q38 5 44 9" stroke="${gD}" stroke-width="2.4" fill="none"/>`;
  }
  if (f === 1) {
    // Leaping: stretched out forward, back legs trailing.
    s += `<path d="M6 34 L-2 44 L10 40 M10 30 L2 22 L14 26" stroke="${gD}" stroke-width="5" stroke-linecap="round" fill="none"/>
          <ellipse cx="30" cy="28" rx="20" ry="11" fill="${g}" stroke="${line}" stroke-width="1.6" transform="rotate(-14 30 28)"/>
          <ellipse cx="32" cy="31" rx="13" ry="6" fill="${gL}" transform="rotate(-14 32 31)"/>
          <path d="M44 32 L54 40 M40 34 L46 44" stroke="${gD}" stroke-width="4" stroke-linecap="round"/>
          <circle cx="40" cy="15" r="6" fill="${g}" stroke="${line}" stroke-width="1.4"/><circle cx="48" cy="17" r="6" fill="${g}" stroke="${line}" stroke-width="1.4"/>
          <circle cx="41" cy="14" r="3.4" fill="#fff"/><circle cx="49" cy="16" r="3.4" fill="#fff"/><circle cx="42" cy="14" r="1.8" fill="#111"/><circle cx="50" cy="16" r="1.8" fill="#111"/>
          <path d="M44 26 Q50 28 54 24" stroke="${line}" stroke-width="1.4" fill="none"/>`;
    return s;
  }
  // Sitting: back legs folded at the sides, front feet down.
  s += `<ellipse cx="14" cy="42" rx="10" ry="6" fill="${g}" stroke="${line}" stroke-width="1.4"/><ellipse cx="46" cy="42" rx="10" ry="6" fill="${g}" stroke="${line}" stroke-width="1.4"/>
        <ellipse cx="30" cy="34" rx="18" ry="14" fill="${g}" stroke="${line}" stroke-width="1.6"/>
        <ellipse cx="32" cy="38" rx="11" ry="8" fill="${gL}"/>
        <path d="M24 46 l-3 2 M38 46 l3 2" stroke="${gD}" stroke-width="3" stroke-linecap="round"/>
        <circle cx="22" cy="20" r="7" fill="${g}" stroke="${line}" stroke-width="1.4"/><circle cx="38" cy="20" r="7" fill="${g}" stroke="${line}" stroke-width="1.4"/>
        <circle cx="23" cy="19" r="4" fill="#fff"/><circle cx="39" cy="19" r="4" fill="#fff"/><circle cx="24.5" cy="19" r="2" fill="#111"/><circle cx="40.5" cy="19" r="2" fill="#111"/>
        <circle cx="18" cy="31" r="1.6" fill="${gD}"/><circle cx="40" cy="28" r="1.6" fill="${gD}"/>`;
  if (f === 2) s += `<path d="M20 30 Q32 26 46 28 Q44 38 32 38 Q22 37 20 30 Z" fill="#7a1a2a" stroke="${line}" stroke-width="1.4"/><ellipse cx="38" cy="33" rx="6" ry="3" fill="#ff7a9a"/>`;
  else s += `<path d="M20 30 Q32 35 46 28" stroke="${line}" stroke-width="1.6" fill="none"/>`;
  return s;
}
for (let f = 0; f < 4; f++) save("frog_" + f, 60, 50, swampFrog(f));
// The bush a frog hides in: 84 x 52, origin (42, 50).
save("spr_frogbush", 84, 52,
  `<ellipse cx="22" cy="36" rx="20" ry="15" fill="#1e5a3a"/><ellipse cx="62" cy="36" rx="20" ry="15" fill="#1e5a3a"/>
   <ellipse cx="42" cy="26" rx="26" ry="20" fill="#2a7a4e"/><ellipse cx="42" cy="44" rx="40" ry="8" fill="#164a2e"/>
   <path d="M14 30 q6 -8 12 -2 M50 18 q6 -8 12 -2 M30 22 q4 -6 10 -2 M60 34 q6 -6 12 0" stroke="#5ab07a" stroke-width="2.4" fill="none"/>`);

// ---------- The slapping ivy: hangs from the trees; when a snake comes near it coils and lashes.
// 72 x 124, origin (36, 0) (where it hangs from), lashing right. Frames: swaying (two), coiled
// back (the warning), lashing out.
function swampIvy(f) {
  const st = "#2a6a3a", stD = "#123a1e", lf = "#4aa05a", lfD = "#1e5a2a";
  const leaf = (x, y, a, sc = 1) => `<g transform="translate(${x} ${y}) rotate(${a}) scale(${sc})"><path d="M0 0 Q6 -6 14 0 Q6 6 0 0 Z" fill="${lf}" stroke="${lfD}" stroke-width="1"/></g>`;
  let path, tip;
  if (f === 0) { path = "M36 0 Q30 40 38 70 Q44 96 34 118"; tip = [34, 118]; }
  else if (f === 1) { path = "M36 0 Q42 40 34 70 Q28 96 38 118"; tip = [38, 118]; }
  else if (f === 2) { path = "M36 0 Q32 40 28 70 Q20 96 8 104 Q2 96 12 92"; tip = [12, 92]; }
  else { path = "M36 0 Q38 40 40 66 Q46 96 70 106"; tip = [70, 106]; }
  let s = `<path d="${path}" stroke="${stD}" stroke-width="7" fill="none" stroke-linecap="round"/><path d="${path}" stroke="${st}" stroke-width="4.5" fill="none" stroke-linecap="round"/>`;
  const leaves = f === 3 ? [[38, 22, 160], [37, 40, 20], [40, 58, 170], [48, 86, 30], [58, 98, 10]]
                         : f === 2 ? [[34, 22, 160], [31, 44, 20], [26, 66, 170], [18, 90, 200]]
                         : [[f ? 40 : 32, 22, 160], [f ? 38 : 34, 42, 20], [f ? 34 : 38, 64, 170], [f ? 33 : 41, 88, 20]];
  leaves.forEach(([x, y, a]) => s += leaf(x, y, a));
  // The tip: a big leaf like a flat hand.
  s += `<g transform="translate(${tip[0]} ${tip[1]}) rotate(${f === 3 ? -10 : (f === 2 ? 200 : 90)})"><path d="M0 0 Q10 -12 24 -6 Q30 0 24 6 Q10 12 0 0 Z" fill="${lf}" stroke="${stD}" stroke-width="1.6"/><path d="M2 0 L22 0 M10 0 l6 -4 M10 0 l6 4" stroke="${lfD}" stroke-width="1"/></g>`;
  if (f === 3) s += `<path d="M66 92 l6 -6 M70 108 l6 2 M62 118 l4 5" stroke="#ffffff" stroke-width="2.4" stroke-linecap="round" opacity="0.9"/>`;
  return s;
}
for (let f = 0; f < 4; f++) save("ivy_" + f, 72, 124, swampIvy(f));

// ---------- The frog queen: a giant, very pleased-with-herself frog in a princess crown and a
// pink bra. 300 x 250, origin (150, 246) (her feet), facing the viewer. Frames: sitting,
// crouching (about to jump), in the air, landing (squashed), licking (mouth wide: the tongue is
// drawn by the game), hurt.
function frogQueen(f) {
  // Her hide is golden and gleaming, hard as armour: nothing gets through it.
  const g = "#c8a838", gD = "#6a5410", gL = "#f4e4a0", line = "#2a1e04", pink = "#ff7ab8", pinkD = "#c8357a", gold = "#ffd040", shine = "#fff6c8";
  const sq = [1, 0.86, 1.1, 0.8, 1, 1][f], wd = [1, 1.1, 0.92, 1.16, 1, 1][f];
  let s = `<g transform="translate(150 246) scale(${wd} ${sq}) translate(-150 -246)">`;
  // Back legs: folded at her sides (out and down while she's in the air).
  if (f === 2) s += `<path d="M90 200 L60 236 L40 244 M210 200 L240 236 L260 244" stroke="${gD}" stroke-width="22" stroke-linecap="round" fill="none"/>
                     <path d="M90 200 L60 236 L40 244 M210 200 L240 236 L260 244" stroke="${g}" stroke-width="16" stroke-linecap="round" fill="none"/>`;
  else s += `<ellipse cx="58" cy="216" rx="44" ry="30" fill="url(#fqg)" stroke="${line}" stroke-width="2.6"/><ellipse cx="242" cy="216" rx="44" ry="30" fill="url(#fqg)" stroke="${line}" stroke-width="2.6"/>
             <path d="M24 240 l-10 4 M34 242 l-6 6 M276 240 l10 4 M266 242 l6 6" stroke="${gD}" stroke-width="5" stroke-linecap="round"/>`;
  // Body, with hard, gleaming highlights (and her belly).
  s += `<path d="M56 200 Q46 120 88 82 Q150 46 212 82 Q254 120 244 200 Q234 240 150 242 Q66 240 56 200 Z" fill="url(#fqg)" stroke="${line}" stroke-width="3"/>
        <path d="M86 200 Q80 170 104 160 L196 160 Q220 170 214 200 Q200 234 150 236 Q100 234 86 200 Z" fill="${gL}"/>
        <path d="M72 120 Q80 98 98 88 M228 120 Q222 100 206 90" stroke="${shine}" stroke-width="5" fill="none" stroke-linecap="round" opacity="0.8"/>
        <path d="M66 170 Q64 190 70 206 M236 172 Q238 190 232 206" stroke="${shine}" stroke-width="3" fill="none" stroke-linecap="round" opacity="0.6"/>
        <circle cx="80" cy="112" r="5" fill="${gD}" opacity="0.6"/><circle cx="226" cy="128" r="6" fill="${gD}" opacity="0.6"/><circle cx="68" cy="160" r="4" fill="${gD}" opacity="0.6"/>`;
  // The bust (a big one), in her pink bra with a bow.
  s += `<g transform="translate(150 166) scale(1.42) translate(-150 -146)">
        <circle cx="122" cy="146" r="26" fill="url(#fqg)" stroke="${line}" stroke-width="1.6"/><circle cx="178" cy="146" r="26" fill="url(#fqg)" stroke="${line}" stroke-width="1.6"/>
        <path d="M96 146 Q98 118 122 118 Q146 118 148 146 Q146 170 122 172 Q98 170 96 146 Z" fill="${pink}" stroke="${pinkD}" stroke-width="1.6"/>
        <path d="M152 146 Q154 118 178 118 Q202 118 204 146 Q202 170 178 172 Q154 170 152 146 Z" fill="${pink}" stroke="${pinkD}" stroke-width="1.6"/>
        <path d="M104 130 Q120 122 136 128 M160 128 Q176 122 192 130" stroke="#ffc0dc" stroke-width="2.4" fill="none"/>
        <path d="M104 124 L94 100 M196 124 L206 100" stroke="${pinkD}" stroke-width="3"/>
        <path d="M144 144 L134 136 L134 154 Z M156 144 L166 136 L166 154 Z" fill="${pink}" stroke="${pinkD}" stroke-width="1.3"/><circle cx="150" cy="145" r="4.4" fill="${pinkD}"/></g>`;
  // Front arms (fists on her hips: she's cross).
  s += `<path d="M72 150 Q54 190 74 226 M228 150 Q246 190 226 226" stroke="${line}" stroke-width="16" fill="none" stroke-linecap="round"/>
        <path d="M72 150 Q54 190 74 226 M228 150 Q246 190 226 226" stroke="${g}" stroke-width="11" fill="none" stroke-linecap="round"/>
        <circle cx="76" cy="228" r="9" fill="${g}" stroke="${line}" stroke-width="2"/><circle cx="224" cy="228" r="9" fill="${g}" stroke="${line}" stroke-width="2"/>`;
  // Eyes on top of her head: narrowed under heavy, scowling brows (or screwed shut when hurt).
  const eye = (cx, side) => {
    if (f === 5) return `<circle cx="${cx}" cy="62" r="24" fill="url(#fqg)" stroke="${line}" stroke-width="2.4"/><path d="M${cx - 9} 54 l18 16 M${cx + 9} 54 l-18 16" stroke="${line}" stroke-width="4" stroke-linecap="round"/>`;
    const inner = cx + side * 16, outer = cx - side * 18;
    return `<circle cx="${cx}" cy="62" r="24" fill="url(#fqg)" stroke="${line}" stroke-width="2.4"/><circle cx="${cx}" cy="66" r="16" fill="#fff" stroke="${line}" stroke-width="1.6"/>
       <circle cx="${cx + side * 4}" cy="70" r="7" fill="#a8180a"/><circle cx="${cx + side * 4}" cy="70" r="3.4" fill="#1a0804"/>
       <path d="M${outer} 50 L${inner} 64 L${inner} 46 L${outer} 46 Z" fill="${g}"/>
       <path d="M${outer - 4} 46 L${inner + side * 2} 66" stroke="${line}" stroke-width="7" stroke-linecap="round"/>
       <path d="M${outer} 74 Q${cx} 84 ${inner} 76" stroke="${gD}" stroke-width="3" fill="none"/>`;
  };
  s += eye(104, 1) + eye(196, -1);
  // Her crown, tilted a little.
  s += `<g transform="rotate(-6 150 30)"><path d="M126 44 L130 20 L140 34 L150 12 L160 34 L170 20 L174 44 Z" fill="${gold}" stroke="#8a6000" stroke-width="2"/>
        <circle cx="150" cy="30" r="5" fill="#ff4a9a" stroke="#8a0a4a" stroke-width="1.2"/><circle cx="130" cy="22" r="3" fill="#ff4a9a"/><circle cx="170" cy="22" r="3" fill="#ff4a9a"/></g>`;
  // Angry red cheeks, a vein throbbing, and her mouth: a sour, lipsticked scowl, wide open when
  // she licks, a howl when hurt.
  s += `<ellipse cx="90" cy="104" rx="12" ry="7" fill="#ff5a5a" opacity="0.6"/><ellipse cx="210" cy="104" rx="12" ry="7" fill="#ff5a5a" opacity="0.6"/>
        <path d="M220 52 l6 -6 l2 8 l8 -2 M228 42 l2 -4" stroke="#d81818" stroke-width="3" fill="none" stroke-linecap="round"/>`;
  if (f === 4) s += `<path d="M110 92 Q150 84 190 92 Q186 128 150 130 Q114 128 110 92 Z" fill="#5a0a1e" stroke="${pinkD}" stroke-width="4"/><ellipse cx="150" cy="116" rx="22" ry="9" fill="#ff6a9a"/>`;
  else if (f === 5) s += `<path d="M118 110 Q150 88 182 110 Q150 104 118 110 Z" fill="#5a0a1e" stroke="${pinkD}" stroke-width="4"/>`;
  else s += `<path d="M112 108 Q150 88 188 108" stroke="${pinkD}" stroke-width="7" fill="none" stroke-linecap="round"/>
             <path d="M128 104 l4 6 M150 99 l0 7 M172 104 l-4 6" stroke="#fff" stroke-width="3" stroke-linecap="round"/>`;
  s += `</g>`;
  if (f === 3) s += `<ellipse cx="40" cy="244" rx="30" ry="6" fill="#c8b890" opacity="0.6"/><ellipse cx="260" cy="244" rx="30" ry="6" fill="#c8b890" opacity="0.6"/>`;
  return s;
}
const fqueenDefs = `<radialGradient id="fqg" cx="0.35" cy="0.3" r="0.8"><stop offset="0" stop-color="#fff0a0"/><stop offset="0.45" stop-color="#d8b440"/><stop offset="1" stop-color="#8a6a14"/></radialGradient>`;
for (let f = 0; f < 6; f++) save("fqueen_" + f, 300, 250, frogQueen(f), fqueenDefs);

Promise.all(jobs).then(() => console.log("made " + jobs.length + " images in " + OUT));
