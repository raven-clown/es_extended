import { mount } from "svelte";
import "./motion.css";
import "./window.css";
import App from "./App.svelte";

export function createWindow(root, setup, send) {
  const look = setup.look?.radio || {};
  root.dataset.position = look.position || "center";
  root.style.setProperty("--scale", Number(look.scale) || 1);
  const app = mount(App, { target: root, props: { setup, send } });
  return { handle: app.receive };
}
