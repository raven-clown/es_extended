import "@fontsource/bai-jamjuree/latin-500.css";
import "@fontsource/bai-jamjuree/latin-600.css";
import "@fontsource/bai-jamjuree/latin-700.css";
import "@fontsource/bai-jamjuree/thai-500.css";
import "@fontsource/bai-jamjuree/thai-600.css";
import "@fontsource/bai-jamjuree/thai-700.css";
import "@fontsource/noto-sans-thai/latin-400.css";
import "@fontsource/noto-sans-thai/latin-500.css";
import "@fontsource/noto-sans-thai/thai-400.css";
import "@fontsource/noto-sans-thai/thai-500.css";
import "@fontsource/noto-sans-thai/thai-600.css";
import "./styles/motion.css";
import "./styles/depth.css";
import "./styles/garage.css";
import { mount } from "svelte";
import App from "./App.svelte";

export default mount(App, { target: document.getElementById("app") });
