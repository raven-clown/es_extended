export const inGame = typeof window.GetParentResourceName === "function";
const resource = inGame ? window.GetParentResourceName() : "raven_inventory";

export async function fetchNui(name, body = {}) {
  if (!inGame) {
    if (name === "keyAction" && body.action === "info") {
      const { mockKeyInfo } = await import("./mock.js");
      setTimeout(() => window.postMessage({ action: "keyInfo", data: mockKeyInfo(body.plate) }, "*"), 150);
    }
    if (["panel", "action", "moveAll"].includes(name)) {
      const { mockVaults } = await import("./mockVaults.js");
      setTimeout(() => mockVaults(name, body).forEach((m) => window.postMessage(m, "*")), 200);
    }
    if (name === "itemWorks") {
      const { mockWorks } = await import("./mock.js");
      return mockWorks(body.name);
    }
    if (name === "nearby") {
      await new Promise((r) => setTimeout(r, 300));
      return [{ id: 7, dist: 1.2 }, { id: 23, dist: 2.6 }];
    }
    return { ok: true };
  }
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
