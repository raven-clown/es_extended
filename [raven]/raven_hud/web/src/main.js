import "./styles/fonts.css";
import "./styles/raven.css";
import "./styles/depth.css";
import "./styles/hud.css";
import { mount } from "svelte";
import App from "./App.svelte";
import { hud, take } from "./lib/hud.svelte.js";
import { follow } from "./lib/lit.js";
import { dress } from "./lib/look.js";
import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";

for (const face of document.fonts ?? []) face.load().catch(() => {});

mount(App, { target: document.getElementById("app") });

function begin(setup) {
  dress(setup.look);
  follow();
  hud.setup = setup;
}

const loaded = document.readyState === "complete" ? Promise.resolve() : new Promise((done) => addEventListener("load", done, { once: true }));

loaded.then(async () => {
  if (inGame) {
    // The first values may be here before the answer
    onNuiMessage(take);
    const setup = await fetchNui("ready");
    if (setup) begin(setup);
  } else if (import.meta.env.DEV) {
    const { show } = await import("./lib/demo.js");
    show(begin, take);
  }
});
