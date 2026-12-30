import "./styles/fonts.css";
import "./styles/depth.css";
import "./styles/process.css";
import { mount } from "svelte";
import App from "./App.svelte";

for (const face of document.fonts ?? []) face.load().catch(() => {});

export default mount(App, { target: document.getElementById("app") });

if (import.meta.env.DEV) import("./lib/mock.js").then((mock) => mock.play());
