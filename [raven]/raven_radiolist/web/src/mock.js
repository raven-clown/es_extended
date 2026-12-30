// Browser preview only: npm run dev, or the built page opened outside the game.
// ?position=top-left &people=30 &columns=2 &opacity=0 &mode=talking &open &off &civilian &still
// With the rooms: ?rooms=8 (or none, or 100) &open &off &still &slow &civilian &phone &nofixed

const TAGS = [{ text: "PD", color: "#5aa9ff" }, { text: "EMS", color: "#5fd3a2" }, { text: "MECH", color: "#f5b545" }, null];
const NAMES = ["สมชาย ใจดี", "Ryan Cole", "ปิ่นมณี ที่อยู่ไกล", "Mali Johnson", "Devil Hunter", "Alexander Montgomery-Smithson", "ก้อง", "Lena Park"];
const LABELS = { 1: "Police", 2: "Police 2", 4: "Emergency" };
const TEXTS = {};

let app;
let channel = 0;
let mode = "all";
let people = [];
let rooms = null;

const make = (id) => ({ id, name: id <= NAMES.length ? NAMES[id - 1] : `Player ${id}`, tag: TAGS[id % 4], own: id === 1, talking: id === 2 });
const show = () => app.handle({ action: "mode", visible: channel > 0 && mode !== "hidden", mode });

function tune(next) {
  channel = next;
  app.handle({ action: "tuned", channel, label: LABELS[channel] });
  if (channel) app.handle({ action: "list", channel, label: LABELS[channel], rows: people });
  show();
}

const buttons = (params) => (params.has("civilian") ? [] : Object.entries(LABELS).map(([number, label]) => ({ number: Number(number), label })));

export function answer(name, data) {
  if (rooms) return rooms.answer(name, data);
  if (name === "join") {
    if (data.channel > 999) return app.handle({ action: "error", text: "Choose a channel from 1 to 999" });
    if (data.channel === 3) return app.handle({ action: "error", text: "You have no access to this channel" });
    tune(data.channel);
    app.handle({ action: "close" });
  } else if (name === "leave") tune(0);
  else if (name === "close") app.handle({ action: "close" });
  else if (name === "mode") {
    mode = data.mode;
    show();
  }
}

export async function start(target, params) {
  app = target;
  const lua = (await import("@locale?raw")).default;
  for (const [, key, text] of lua.matchAll(/^\s*(\w+) = "((?:[^"\\]|\\.)*)"/gm)) TEXTS[key] = text;
  document.body.style.background = "linear-gradient(170deg,#7fa3c4 0%,#a9b7bf 45%,#6d7466 46%,#4b4f45 100%)";
  const look = { position: params.get("position") || "right", columns: Number(params.get("columns")) || 1 };
  if (params.has("opacity")) look.opacity = Number(params.get("opacity"));
  const setup = { look, texts: TEXTS, min: 1, max: 999, key: "F3" };
  if (params.has("rooms")) {
    rooms = (await import("./window/mock.js")).create(app, setup, params);
    return;
  }
  app.configure(setup);
  const count = Number(params.get("people")) || 6;
  people = Array.from({ length: count }, (_, i) => make(i + 1));
  mode = params.get("mode") || "all";
  if (!params.has("off")) tune(4);
  const open = () => app.handle({ action: "open", channel, label: LABELS[channel], value: channel || 27, buttons: buttons(params), clicks: true });
  if (params.has("open")) open();
  window.addEventListener("keydown", (event) => event.key === "F3" && !document.querySelector(".desk.in") && open());
  if (params.has("still")) return;
  let turn = 0;
  setInterval(() => {
    turn += 1;
    app.handle({ action: "talk", id: (turn % count) + 1, on: turn % 3 !== 0 });
    if (turn % 5 === 0) app.handle({ action: "change", rows: [], gone: [4] });
    if (turn % 5 === 2) app.handle({ action: "change", rows: [make(4)], gone: [] });
  }, 900);
}
