import "@fontsource/bai-jamjuree/600.css";
import "@fontsource/noto-sans-thai/400.css";
import "@fontsource/noto-sans-thai/600.css";
import "./styles/motion.css";
import "./styles/raven.css";
import "./styles/depth.css";
import "./styles/notify.css";
import "./styles/designs/base.css";
import "./styles/designs/medal.css";
import "./styles/designs/float.css";
import "./styles/designs/rail.css";
import "./styles/designs/type.css";
import "./styles/designs/shade.css";
import { mount } from "svelte";
import App from "./App.svelte";

export default mount(App, { target: document.getElementById("app") });
