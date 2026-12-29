import "@fontsource/bai-jamjuree/600.css";
import "@fontsource/noto-sans-thai/400.css";
import "@fontsource/noto-sans-thai/600.css";
import "./styles/motion.css";
import "./styles/raven.css";
import "./styles/depth.css";
import "./styles/games.css";
import "./styles/scenes.css";
import { mount } from "svelte";
import App from "./App.svelte";

export default mount(App, { target: document.getElementById("app") });
