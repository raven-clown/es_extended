import "./styles/fonts.css";
import "./styles/motion.css";
import "./styles/recipes.css";
import "./styles/raven.css";
import "./styles/depth.css";
import "./styles/gameshop.css";
import { mount } from "svelte";
import App from "./App.svelte";

export default mount(App, { target: document.getElementById("app") });
