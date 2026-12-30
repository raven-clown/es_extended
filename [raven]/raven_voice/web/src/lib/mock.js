// Stands in for the game while the page is open in a browser

const texts = {};
export async function mockSetup() {
  const lua = (await import("@locale?raw")).default;
  for (const [, key, text] of lua.matchAll(/^\s*(\w+) = "((?:[^"\\]|\\.)*)"/gm)) texts[key] = text;
  const now = { shown: true, hud: false, range: 2, rangeName: "Normal", ranges: 3, radio: 0, call: 0, sending: false, talking: false, muted: false };
  const wanted = new URLSearchParams(location.search).get("now");
  return {
    plate: { side: "right", edge: "bottom", x: 30, y: 30, scale: 1, range: true, radio: true, call: true, withHud: { x: 30, y: 74 }, names: ["Whisper", "Normal", "Shouting"] },
    clicks: { on: { hz: 1250, ms: 55, noise: 0.55 }, off: { hz: 820, ms: 75, noise: 0.7 } },
    texts,
    now: wanted ? { ...now, ...JSON.parse(wanted) } : now,
  };
}
