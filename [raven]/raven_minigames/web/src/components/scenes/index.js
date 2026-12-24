import Align from "./Align.svelte";
import Balance from "./Balance.svelte";
import Bar from "./Bar.svelte";
import Code from "./Code.svelte";
import Hold from "./Hold.svelte";
import Keys from "./Keys.svelte";
import Memory from "./Memory.svelte";
import Pressure from "./Pressure.svelte";
import Pulse from "./Pulse.svelte";
import Ring from "./Ring.svelte";
import Route from "./Route.svelte";
import Stack from "./Stack.svelte";
import Targets from "./Targets.svelte";
import TwoButtons from "./TwoButtons.svelte";
import Weld from "./Weld.svelte";
import Wires from "./Wires.svelte";

export const SCENES = {
  align: Align,
  balance: Balance,
  bar: Bar,
  code: Code,
  hold: Hold,
  keys: Keys,
  memory: Memory,
  pressure: Pressure,
  pulse: Pulse,
  ring: Ring,
  route: Route,
  stack: Stack,
  targets: Targets,
  twobuttons: TwoButtons,
  weld: Weld,
  wires: Wires,
};

// Where the words and the state (mistakes, time, giving up) stand: x, y, side and width, in the units of the drawing.
// Without a place of its own the state stands below the words
const USUAL = { words: [30, 334, "left", 230], state: [572, 336, "right"] };
const OWN = {
  ring: { words: [346, 150, "left", 240], state: null },
  hold: { words: [20, 40, "left", 156], state: [580, 40, "right"] },
  balance: { words: [0, 300, "left", 158], state: [580, 300, "right"] },
  stack: { words: [16, 152, "left", 150], state: null },
  memory: { words: [30, 334, "left", 205] },
  pulse: { words: [222, 296, "left", 220], state: [572, 300, "right"] },
  align: { words: [132, 300, "left", 280], state: [572, 300, "right"] },
  pressure: { words: [30, 350, "left", 180], state: [572, 350, "right"] },
  weld: { words: [30, 350, "left", 300], state: [572, 350, "right"] },
  route: { words: [52, 350, "left", 220], state: [552, 350, "right"] },
  targets: { words: [10, 384, "left", 300], state: [590, 384, "right"] },
};
export const spotsOf = (game) => ({ ...USUAL, ...OWN[game] });
