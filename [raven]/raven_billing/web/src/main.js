import "./styles/fonts.css";
import "./styles/motion.css";
import "./styles/raven.css";
import "./styles/depth.css";
import "./styles/billing.css";
import { mount } from "svelte";
import App from "./App.svelte";

for (const face of document.fonts ?? []) face.load().catch(() => {});

export default mount(App, { target: document.getElementById("app") });
