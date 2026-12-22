// Browser preview only: npm run dev, or the built page opened outside the game.
// ?style=card &bars=below &blocks &size=1.15 shows one style, without style all four stand next to each other

import { createSheet } from "./sheet.js";

const COLORS = { text: "#eceef3", muted: "#b4b9c6", accent: "#0aaffb", success: "#3ecf8e", warning: "#f5b545", danger: "#ff5d5d" };
const part = (name, text, color = COLORS.muted) => ({ part: name, text, color });

const PEOPLE = [
  { lines: [[part("id", "11"), part("name", "Auto Tune", COLORS.text)]], health: 100, healthColor: COLORS.success, armor: 60 },
  {
    lines: [[part("id", "3"), part("name", "สมชาย ใจดีที่สุด", COLORS.accent), part("ping", "42 ms", COLORS.success)]],
    health: 45,
    healthColor: COLORS.warning,
    armor: 0,
    talking: true,
  },
  {
    lines: [
      [part("id", "128"), part("name", "Ryan Cole", COLORS.text), part("ping", "134 ms", COLORS.warning)],
      [part("tag", "VIP", COLORS.warning), part("job", "Police")],
    ],
    health: 82,
    healthColor: COLORS.success,
    armor: 100,
  },
  { lines: [[part("id", "2047"), part("name", "ผู้เล่นที่ตั้งชื่อไว้ยาวมากจนเกินป้ายที่มีอยู่", COLORS.text)], [part("tag", "Staff", COLORS.danger)]], health: 18, healthColor: COLORS.danger },
  { lines: [[part("id", "77"), part("name", "Unknown", COLORS.text)]] },
];

export function start(sheet, params) {
  const base = { bars: params.get("bars") || "above", barStyle: params.has("blocks") ? "blocks" : "bar", separator: "|", colors: COLORS, armor: "accent" };
  const size = Number(params.get("size")) || 1.15;
  const styles = params.get("style") ? [params.get("style")] : ["plain", "card", "line", "chip"];
  document.getElementById("sheet").remove();
  document.body.style.cssText = `display:grid;grid-template-columns:repeat(${styles.length},auto);justify-content:center;gap:0 12px;min-height:100vh;background:linear-gradient(170deg,#7fa3c4 0%,#a9b7bf 45%,#6d7466 46%,#4b4f45 100%)`;
  window.names = styles.map((style) => {
    const holder = document.createElement("div");
    holder.style.cssText = `width:${256 * size}px;height:${64 * size * PEOPLE.length * 1.3}px;overflow:hidden`;
    const root = document.createElement("div");
    root.id = "sheet";
    root.style.cssText = `grid-template:repeat(16,166px) / 512px;width:512px;height:auto;transform:scale(${size / 2});transform-origin:0 0`;
    holder.append(root);
    document.body.append(holder);
    const one = createSheet(root);
    one.configure({ ...base, style });
    PEOPLE.forEach((label, i) => one.put({ place: i * 2, serial: 1, label }));
    return one;
  });
}
