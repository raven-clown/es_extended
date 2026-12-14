import "./styles/tokens.css";
import "./styles/fonts.css";
import "./styles/economy.css";
import { mount } from "svelte";
import App from "./App.svelte";

const dev = typeof window.GetParentResourceName !== "function";
const params = dev ? new URLSearchParams(window.location.search) : null;

function fit() {
  const forced = params && Number(params.get("fit"));
  document.documentElement.style.setProperty("--fit", String(forced || Math.min(window.innerHeight / 1080, window.innerWidth / 1920)));
}
fit();
window.addEventListener("resize", fit);

if (dev) {
  document.documentElement.classList.add("dev");
  const q = params.get("q");
  if (q) document.documentElement.style.setProperty("--place", { tl: "start start", tr: "start end", bl: "end start", br: "end end" }[q] ?? "center");
}

export default mount(App, { target: document.getElementById("app") });
