import "./styles/fonts.css";
import "./styles/motion.css";
import "./styles/recipes.css";
import "./styles/raven.css";
import "./styles/depth.css";
import "./styles/bank.css";
import { mount } from "svelte";
import App from "./App.svelte";
import { follow } from "./lib/lit.js";

follow();
addEventListener("load", follow);

export default mount(App, { target: document.getElementById("app") });
