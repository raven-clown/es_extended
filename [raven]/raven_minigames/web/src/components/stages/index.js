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

export const STAGES = {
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

// The game on the left, the words next to it
export const SIDE = ["ring", "align", "hold", "stack"];
