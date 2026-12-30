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
import { createWindow } from "./window/open.js";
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
// The window with the rooms, or the plain radio without them
let radio = null;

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
    if (setup.window) radio = createWindow(document.getElementById("window"), setup, send);
    else {
      radio = createDesk(document.getElementById("desk"), send);
      radio.configure(setup);
    }
  },
  handle(message) {
    panel.handle(message);
    radio.handle(message);
  },
};

async function start() {
  // The first list comes after this answer
  const early = [];
  window.addEventListener("message", (event) => (radio ? app.handle(event.data) : early.push(event.data)));
  app.configure(await send("ready"));
  early.forEach(app.handle);
}

if (inGame) start();
else {
  mock = await import("./mock.js");
  mock.start(app, new URLSearchParams(location.search));
}
