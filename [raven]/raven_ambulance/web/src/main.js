import "./styles/fonts.css";
import "./styles/raven.css";
import "./styles/depth.css";
import "./styles/window.css";
import { mount } from "svelte";
import App from "./App.svelte";

for (const face of document.fonts ?? []) face.load().catch(() => {});

export default mount(App, { target: document.getElementById("app") });
