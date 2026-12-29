import "@fontsource/bai-jamjuree/500.css";
import "@fontsource/bai-jamjuree/600.css";
import "@fontsource/noto-sans-thai/400.css";
import "@fontsource/noto-sans-thai/600.css";
import "./depth.css";
import "./menu.css";
import { createApp } from "./app.js";
import { follow } from "./lit.js";

follow();
window.addEventListener("load", follow);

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

const app = createApp(document.getElementById("app"), send);

// The first menu shall not change its letters while it opens
async function fonts() {
  const wanted = ['600 16px "Bai Jamjuree"', '400 16px "Noto Sans Thai"', '600 16px "Noto Sans Thai"'];
  const loaded = Promise.all(wanted.flatMap((font) => [document.fonts.load(font, "Aa1"), document.fonts.load(font, "\u0e01\u0e49")]));
  await Promise.race([loaded, new Promise((done) => setTimeout(done, 1500))]).catch(() => {});
}

window.addEventListener("message", (event) => app.handle(event.data));

async function start() {
  await fonts();
  if (inGame) return send("ready");
  if (import.meta.env.DEV) {
    mock = await import("./mock.js");
    mock.start(app, new URLSearchParams(location.search));
  }
}

start();
