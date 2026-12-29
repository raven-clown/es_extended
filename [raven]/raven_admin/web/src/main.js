import "./styles/motion.css";
import "./styles/tokens.css";
import "./styles/fonts.css";
import "./styles/depth.css";
import "./styles/admin.css";
import { mount } from "svelte";
import App from "./App.svelte";

export default mount(App, { target: document.getElementById("app") });
