import "@fontsource/bai-jamjuree/500.css";
import "@fontsource/bai-jamjuree/600.css";
import "@fontsource/noto-sans-thai/500.css";
import "@fontsource/noto-sans-thai/600.css";
import "./depth.css";
import "./base.css";
import "./list.css";
import "./desk.css";
import { litOf, read } from "./colors.js";
import { createPanel } from "./panel.js";
import { createDesk } from "./desk.js";
import { number } from "./dom.js";

const inGame = typeof window.GetParentResourceName === "function";
let mock = null;

async function send(name, data = {}) {
  if (!inGame) return mock?.answer(name, data);
  const res = await fetch(`https://${window.GetParentResourceName()}/${name}`, {
    method: "POST",
    headers: { "Content-Type": "application/json; charset=UTF-8" },
    body: JSON.stringify(data),
  });
  return res.json();
}

const panel = createPanel(document.getElementById("list"));
const desk = createDesk(document.getElementById("desk"), send);

const app = {
  configure(setup) {
    const root = document.documentElement.style;
    const look = setup.look || {};
    root.setProperty("--radius", number(look.radius, 16));
    root.setProperty("--motion", number(look.motion, 1));
    for (const name of ["accent", "panel", "text", "muted"]) if (look.colors?.[name]) root.setProperty(`--${name}`, look.colors[name]);
    const accent = look.colors?.accent && read(look.colors.accent);
    if (accent) {
      root.setProperty("--accent-rgb", accent.join(", "));
      root.setProperty("--lit", litOf(accent));
    }
    panel.configure(setup);
    desk.configure(setup);
  },
  handle(message) {
    panel.handle(message);
    desk.handle(message);
  },
};

async function start() {
  // The first list comes after this answer
  window.addEventListener("message", (event) => app.handle(event.data));
  app.configure(await send("ready"));
}

if (inGame) start();
else {
  mock = await import("./mock.js");
  mock.start(app, new URLSearchParams(location.search));
}
