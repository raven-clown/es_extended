// What each design is made of. How it looks is in styles/designs.
// mark: what stands for the icon. line: the time is a line. letters: the time runs through the text
const DESIGNS = {
  medal: { mark: "ring" },
  float: { mark: "bare", line: true },
  rail: { mark: "dot", line: true, track: true },
  type: { letters: true },
  shade: { mark: "bare", line: true, shade: true },
  card: { mark: "tile", line: true, panel: true },
};

const PARTS = { text: "messages", items: "items", announce: "announce", countdown: "countdown", prompt: "prompt", progress: "progress" };

// part is the name of the lane
export function designOf(setup, part) {
  const name = setup?.designs?.[PARTS[part]];
  const known = Object.hasOwn(DESIGNS, name) ? name : "card";
  return { name: known, ...DESIGNS[known] };
}
