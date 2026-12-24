import "./styles/fonts.css";
import "./styles/motion.css";
import "./styles/phone.css";
import { mount } from "svelte";
import App from "./App.svelte";

export default mount(App, { target: document.getElementById("app") });
