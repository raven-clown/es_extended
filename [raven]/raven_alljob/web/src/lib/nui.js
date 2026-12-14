export const inGame = typeof window.GetParentResourceName === "function";
const resource = inGame ? window.GetParentResourceName() : "raven_alljob";

export async function fetchNui(name, body = {}) {
  if (!inGame) return { ok: true };
  try {
    const res = await fetch(`https://${resource}/${name}`, {
      method: "POST",
      headers: { "Content-Type": "application/json; charset=UTF-8" },
      body: JSON.stringify(body),
    });
    return await res.json();
  } catch {
    return { ok: false };
  }
}

export function onNuiMessage(handler) {
  const listener = (event) => {
    if (event.data && typeof event.data.action === "string") handler(event.data);
  };
  window.addEventListener("message", listener);
  return () => window.removeEventListener("message", listener);
}

export function emit(data) {
  window.postMessage(data, "*");
}
