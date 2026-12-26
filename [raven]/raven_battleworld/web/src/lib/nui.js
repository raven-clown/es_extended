export const inGame = typeof window.GetParentResourceName === "function";
const resource = inGame ? window.GetParentResourceName() : "raven_battleworld";

export async function fetchNui(name, body = {}) {
  if (!inGame) {
    window.mock?.asked?.(name, body);
    return null;
  }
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
  const listener = (event) => {
    if (event.data && typeof event.data.action === "string") handler(event.data);
  };
  window.addEventListener("message", listener);
  return () => window.removeEventListener("message", listener);
}
