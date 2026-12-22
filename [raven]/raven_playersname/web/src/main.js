import "@fontsource/bai-jamjuree/600.css";
import "@fontsource/noto-sans-thai/600.css";
import "./names.css";
import { createSheet } from "./sheet.js";

const params = new URLSearchParams(location.search);
const resource = params.get("resource");
const sheet = createSheet(document.getElementById("sheet"));

window.addEventListener("message", (event) => {
  if (event.data?.action === "label") sheet.put(event.data);
});

async function start() {
  // Without the fonts the first labels would be drawn with the wrong letters
  await Promise.allSettled(["600 15px 'Bai Jamjuree'", "600 15px 'Noto Sans Thai'"].flatMap((font) => [document.fonts.load(font, "A1"), document.fonts.load(font, "ก")]));
  const res = await fetch(`https://${resource}/ready`, {
    method: "POST",
    headers: { "Content-Type": "application/json; charset=UTF-8" },
    body: "{}",
  });
  sheet.configure(await res.json());
}

if (resource) start();
else import("./mock.js").then((mock) => mock.start(sheet, params));
