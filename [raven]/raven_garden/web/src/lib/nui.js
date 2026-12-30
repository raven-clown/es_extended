export const inGame = typeof window.GetParentResourceName === "function";
const resource = inGame ? window.GetParentResourceName() : "raven_garden";

export async function fetchNui(name, body = {}) {
  if (!inGame) return null;
  try {
    const res = await fetch(`https://${resource}/${name}`, {
      method: "POST",
      headers: { "Content-Type": "application/json; charset=UTF-8" },
      body: JSON.stringify(body),
    });
    return await res.json();
  } catch {
    return null;
  }
}

export function onNuiMessage(handler) {
  window.addEventListener("message", (event) => {
    if (event.data && typeof event.data.action === "string") handler(event.data);
  });
}
