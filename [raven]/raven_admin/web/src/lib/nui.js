import { mockCall } from "./mock.js";

export const inGame = typeof window.GetParentResourceName === "function";
const resource = inGame ? window.GetParentResourceName() : "raven_admin";

async function post(name, body) {
  try {
    const res = await fetch(`https://${resource}/${name}`, {
      method: "POST",
      headers: { "Content-Type": "application/json; charset=UTF-8" },
      body: JSON.stringify(body),
    });
    return await res.json();
  } catch {
    return { ok: false, error: "failed" };
  }
}

export function call(name, payload = {}) {
  if (!inGame) return mockCall(name, payload);
  return post("call", { name, payload });
}

export function close() {
  if (inGame) post("close", {});
}

export function ready() {
  if (inGame) post("ready", {});
}

export function onNuiMessage(handler) {
  const listener = (event) => {
    if (event.data && typeof event.data.action === "string") handler(event.data);
  };
  window.addEventListener("message", listener);
  return () => window.removeEventListener("message", listener);
}

export function copyText(text) {
  const area = document.createElement("textarea");
  area.value = text;
  area.setAttribute("readonly", "");
  area.style.position = "fixed";
  area.style.opacity = "0";
  document.body.appendChild(area);
  area.select();
  let ok = false;
  try {
    ok = document.execCommand("copy");
  } catch {
    ok = false;
  }
  area.remove();
  return ok;
}
