export const inGame = typeof window !== "undefined" && typeof window.GetParentResourceName === "function";
const resource = inGame ? window.GetParentResourceName() : "raven_phone";

let mock = null;
export const setMock = (fn) => (mock = fn);

export async function send(name, body = {}) {
  if (!inGame) return mock ? mock(name, body) : {};
  try {
    const res = await fetch(`https://${resource}/${name}`, {
      method: "POST",
      headers: { "Content-Type": "application/json; charset=UTF-8" },
      body: JSON.stringify(body),
    });
    return await res.json();
  } catch {
    return { why: "no_answer" };
  }
}

// A list with empty places does not survive the way to the game, so they travel as false
export async function ask(event, what, ...args) {
  const answer = await send("ask", { event, what, args: args.map((v) => v ?? false), count: args.length });
  return { value: answer?.value, extra: answer?.extra, why: answer?.why || (answer?.value === undefined || answer?.value === false ? "failed" : null) };
}

// Frames of apps can post messages too. Only the game and the page itself are listened to here
export function onGame(handler) {
  const listener = (event) => {
    if (event.source && event.source !== window && event.source !== window.parent) return;
    if (event.data && typeof event.data.action === "string") handler(event.data);
  };
  window.addEventListener("message", listener);
  return () => window.removeEventListener("message", listener);
}
