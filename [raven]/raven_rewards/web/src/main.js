import "./styles/fonts.css";
import "./styles/motion.css";
import "./styles/raven.css";
import "./styles/depth.css";
import "./styles/rewards.css";
import { mount } from "svelte";
import App from "./App.svelte";
import { follow } from "./lib/follow.js";

follow();
addEventListener("load", follow);

for (const face of document.fonts ?? []) face.load().catch(() => {});

export default mount(App, { target: document.getElementById("app") });
