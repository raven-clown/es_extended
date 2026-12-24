// Browser preview only: npm run dev. ?game=ring plays one, without it all of them show at once

const EVERY = { color: "accent", position: "bottom-center", cancel: true, delay: 800, pause: 380, speed: 1, faster: 1, rounds: 1, misses: 1, time: 30000, look: "scene", parts: { title: true, hint: true, rounds: true, misses: true, time: true, cancel: true } };

const GAMES = {
  bar: { label: "Hit the mark", hint: "Press the key inside the zone", icon: "bolt", keys: ["E"], rounds: 3, faster: 1.1, zone: 18, perfect: 25, pass: 1300 },
  ring: { label: "Pick the lock", hint: "Press the key when the needle is in the zone", icon: "lock", keys: ["W", "A", "S", "D"], rounds: 4, faster: 1.08, zone: 14, perfect: 30, pass: 2200, first: 0.35 },
  twobuttons: { label: "Keep going", hint: "Press the keys in turn", icon: "tool", keys: ["A", "D"], object: "jack", misses: 0, power: 5, drain: 12 },
  keys: { label: "Enter the sequence", hint: "Press the letters from left to right", icon: "key", keys: ["Q", "W", "E", "R", "A", "S", "D", "F"], rounds: 2, length: 6, grow: 1 },
  hold: { label: "Find the right pressure", hint: "Hold the key and let go inside the zone", icon: "water", keys: ["SPACE"], rounds: 3, faster: 1.1, zone: 16, perfect: 30, pass: 1500, first: 0.35 },
  balance: { label: "Keep it steady", hint: "Hold the needle inside the zone", icon: "heart", keys: ["A", "D"], zone: 34, hold: 6000, pull: 1 },
  memory: { label: "Remember the order", hint: "Repeat what you see", icon: "star", keys: ["UP", "LEFT", "DOWN", "RIGHT"], rounds: 2, length: 4, grow: 1, show: 550 },
  code: { label: "Crack the code", hint: "Stop every digit on the one above it", icon: "vault", keys: ["E"], misses: 2, length: 4, pass: 280 },
  pulse: { label: "Follow the pulse", hint: "Press the key on every beat", icon: "heart", keys: ["SPACE"], misses: 2, length: 8, zone: 11, pass: 2600, gap: 0.22 },
  stack: { label: "Stack the crates", hint: "Drop every crate on the one below", icon: "box", keys: ["SPACE"], faster: 1.1, length: 6, pass: 1500 },
  weld: { label: "Weld the seam", hint: "Keep the torch on the line", icon: "bolt", keys: ["W", "S"], zone: 22, hold: 8000, slack: 1800 },
  align: { label: "Lock the bearing", hint: "Keep the needle in the sector", icon: "radio", keys: ["A", "D"], rounds: 3, misses: 0, zone: 26, perfect: 30, hold: 900, pull: 1 },
  pressure: { label: "Hold the pressure", hint: "Let a tank off before it bursts", icon: "water", keys: ["1", "2", "3", "4"], misses: 2, length: 4, power: 55, hold: 14000 },
  route: { label: "Route the signal", hint: "Turn the tiles until both ends are connected", icon: "radio", keys: ["W", "A", "S", "D", "SPACE"], mouse: true, misses: 0, time: 60000, grid: 4 },
  wires: { label: "Splice the wires", hint: "Connect the ends with the same sign", icon: "bolt", keys: ["1", "2", "3", "4", "5"], mouse: true, length: 5 },
  pins: { label: "Pick the lock", hint: "Lift every pin to the line and let go", icon: "lock", keys: ["A", "D", "W"], misses: 2, left: "Picks left", length: 5, zone: 14, pass: 1600 },
  tension: { label: "Turn the lock", hint: "Find the angle with the mouse, then turn. Let go when it shakes", icon: "lock", keys: ["D"], mouse: true, misses: 2, left: "Picks left", zone: 8, slack: 1100, pass: 900 },
  dial: { label: "Open the safe", hint: "Turn until the line jumps, then turn back", icon: "vault", keys: ["A", "D"], misses: 2, length: 3, zone: 4, pass: 5200 },
  drill: { label: "Drill the safe", hint: "Hold to drill, let it cool before it breaks", icon: "tool", keys: ["W"], left: "Bits left", length: 3, hold: 9000, power: 26, drain: 45 },
  terminal: { label: "Guess the password", hint: "Find the word that fits every clue", icon: "key", keys: ["W", "S", "E"], misses: 3, left: "Tries left", time: 60000, length: 5, choices: 8, words: ["CABLE", "TABLE", "CARGO", "CHAIN", "CHAIR", "CLOCK", "CLOUD", "CRANE", "CRATE", "DRAIN", "TRAIN", "PLATE", "PLANE", "MODEL", "METAL"] },
  breach: { label: "Break in", hint: "Take the codes from the lit line", icon: "radio", keys: ["W", "A", "S", "D", "SPACE"], mouse: true, misses: 2, time: 60000, grid: 5, length: 4 },
  signal: { label: "Copy the signal", hint: "Bring the blue line onto the white one", icon: "radio", keys: ["A", "D", "W", "S"], rounds: 2, misses: 0, zone: 12, hold: 900, pull: 0.5 },
  print: { label: "Match the print", hint: "Slide every slice until the lines meet", icon: "user", keys: ["A", "D"], misses: 0, length: 4, zone: 12, pass: 1600 },
  targets: { label: "Clear the targets", hint: "Click every target before it closes", icon: "pin", keys: [], mouse: true, misses: 2, length: 10, show: 1300, zone: 20 },
};

export function start(configure, handlers) {
  const params = new URLSearchParams(location.search);
  configure({
    texts: { won: "Done", perfect: "Perfect", lost: "Failed", time: "Out of time", cancel: "Give up", watch: "Watch", repeatIt: "Your turn", left: "Mistakes left", seconds: "s", heat: "Heat", strength: "Strength", frequency: "Frequency", tryIt: "Try it", inPlace: "in place", wanted: "Take these" },
    margin: { x: 40, y: 120 },
    cancelKey: "ESCAPE",
    resultTime: Number(params.get("result")) || 800,
    look: { scale: Number(params.get("scale")) || 1, colors: {} },
  });
  if (!params.has("clear")) document.body.style.background = "linear-gradient(160deg, #8fa3b5 0%, #5d6b58 55%, #3a3f38 100%)";

  let serial = 0;
  const show = (game, change) => {
    serial += 1;
    handlers.start({ serial, note: { ...EVERY, game, ...GAMES[game], ...change } });
    return serial;
  };
  window.games = { show, stop: (id) => handlers.stop({ serial: id }) };

  const change = params.get("note") ? JSON.parse(params.get("note")) : {};
  const wanted = params.get("game");
  if (wanted) return show(wanted, change);
  handlers.gallery();
  const list = (params.get("list") || Object.keys(GAMES).join()).split(",");
  for (const game of list) show(game, { time: 600000, misses: 40, ...change });
}
