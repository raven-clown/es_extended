const inGame = typeof window !== "undefined" && typeof window.GetParentResourceName === "function";

export async function post(name, body = {}) {
  if (!inGame) {
    window.dispatchEvent(new CustomEvent("posted", { detail: { name, body } }));
    return;
  }
  try {
    await fetch(`https://${window.GetParentResourceName()}/${name}`, {
      method: "POST",
      headers: { "Content-Type": "application/json; charset=UTF-8" },
      body: JSON.stringify(body),
    });
  } catch {
    // The resource is stopping
  }
}
