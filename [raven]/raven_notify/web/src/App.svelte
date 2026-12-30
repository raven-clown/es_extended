<script>
  import { onMount } from "svelte";
  import Announcement from "./components/Announcement.svelte";
  import Compose from "./components/Compose.svelte";
  import Countdown from "./components/Countdown.svelte";
  import EdgeBar from "./components/EdgeBar.svelte";
  import Note from "./components/Note.svelte";
  import Progress from "./components/Progress.svelte";
  import Prompt from "./components/Prompt.svelte";
  import { designOf } from "./lib/designs.js";
  import { applyLook, atEdge } from "./lib/look.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";
  import { createPanels } from "./lib/panels.js";
  import { createSounds } from "./lib/sound.js";
  import { createStack } from "./lib/stack.js";

  // In this order from the edge of the screen
  const PARTS = [
    ["announce", Announcement],
    ["countdown", Countdown],
    ["progress", Progress],
    ["prompt", Prompt],
    ["text", Note],
    ["items", Note],
  ];

  let setup = $state.raw({ kinds: {}, items: {} });
  let entries = $state.raw([]);
  let shown = $state.raw([]);
  let hidden = $state(false);
  let form = $state.raw({ open: false, allowed: [], start: "" });
  let answer = $state.raw(null);

  const stack = createStack({
    changed: () => (entries = stack.view()),
    gone: (list) => fetchNui("gone", list),
  });
  const panels = createPanels({
    changed: () => (shown = panels.view()),
    announceGone: (list) => fetchNui("announceGone", list),
  });
  const sounds = createSounds({ gone: (id) => fetchNui("soundGone", id) });
  // Where a script moved a position, and the margins that hold in a vehicle
  let moved = $state.raw({});
  let driving = $state(false);

  function room(position) {
    const from = [moved[position], driving && setup.marginInVehicle?.[position], setup.margin?.[position]];
    const px = (axis) => {
      const own = from.find((margin) => Number.isFinite(Number(margin?.[axis] ?? NaN)));
      return own ? Number(own[axis]) : null;
    };
    const x = px("x");
    const y = px("y");
    return `${x === null ? "" : `--mx:${x};`}${y === null ? "" : `--my:${y}`}`;
  }

  // The prompt that floats over a place. The game says where it is on every frame, so that goes straight to the element
  let afloat;
  let holding = $state(false);
  const floating = $derived(shown.filter(({ part, entry }) => part === "prompt" && entry.note.world));

  function float({ x, y, s }) {
    if (!afloat) return;
    afloat.classList.toggle("out", x < 0);
    if (x >= 0) afloat.style.transform = `translate3d(${x * window.innerWidth}px, ${y * window.innerHeight}px, 0) scale(${s})`;
  }

  const zones = $derived.by(() => {
    const map = new Map();
    const put = (part, entry) => {
      const { position } = entry.note;
      if (!map.has(position)) {
        const [y, x] = position.split("-");
        map.set(position, { position, x, y, room: room(position) });
      }
      const zone = map.get(position);
      (zone[part] ||= []).push(entry);
    };
    for (const { part, entry } of shown) if (!(part === "prompt" && entry.note.world)) put(part, entry);
    for (const entry of entries) put(entry.note.item ? "items" : "text", entry);
    return [...map.values()];
  });

  const designs = $derived(Object.fromEntries(PARTS.map(([part]) => [part, designOf(setup, part)])));
  const bars = $derived(shown.filter(({ part, entry }) => part === "progress" && atEdge(designs.progress, entry.note.position)));

  // The shade behind a position goes with the last thing that needs it
  const shadeOf = (zone) => {
    const list = PARTS.flatMap(([part]) => (designs[part].shade && zone[part]) || []);
    return list.length ? (list.some((entry) => entry.open) ? "on" : "off") : "";
  };
  const narrow = (part, list) => part === "progress" && designs.progress.panel && list.some((entry) => entry.note.style === "ring");

  const handlers = {
    show: ({ note, serial, own }) => stack.push(note, serial, own),
    remove: ({ serial }) => stack.remove(serial),
    hidden: ({ value }) => {
      hidden = value;
      stack.pause(value);
      panels.pause(value);
    },
    move: ({ position, x, y }) => (moved = { ...moved, [position]: { x, y } }),
    driving: ({ value }) => (driving = value),
    sound: (message) => sounds.play(message),
    soundStop: ({ id }) => sounds.stop(id),
    soundVolume: ({ list }) => sounds.volume(list),
    announce: ({ note }) => panels.announce(note),
    countdown: ({ note }) => panels.countdown(note),
    countdownStop: ({ id }) => panels.countdownStop(id),
    prompt: ({ note }) => {
      holding = false;
      panels.prompt(note);
    },
    promptAt: float,
    promptHold: ({ on }) => (holding = on),
    progress: ({ note }) => panels.progress(note),
    progressEnd: ({ serial, done }) => panels.progressEnd(serial, done),
    compose: ({ allowed, text }) => (form = { open: true, allowed, start: text || "" }),
    composeAnswer: ({ key }) => (answer = { key }),
    composeEnd: () => (form = { ...form, open: false }),
  };

  function closeForm() {
    if (!form.open) return;
    form = { ...form, open: false };
    fetchNui("composeClose");
  }

  function configure(next) {
    if (!next?.kinds) return;
    setup = next;
    stack.configure({ max: next.max, maxWaiting: next.maxWaiting, whenFull: next.whenFull, group: next.group, items: next.items });
    panels.configure(next.panels);
    applyLook(next.look, next.margin);
  }

  onMount(() => {
    const off = onNuiMessage((message) => handlers[message.action]?.(message));
    if (inGame) fetchNui("ready").then(configure);
    else import("./lib/mock.js").then((mock) => mock.start(configure, handlers));
    return off;
  });
</script>

<div class="screen" class:is-hidden={hidden}>
  {#each zones as zone (zone.position)}
    <div class="zone" data-x={zone.x} data-y={zone.y} style={zone.room}>
      {#if shadeOf(zone)}<div class="shade {shadeOf(zone)}"></div>{/if}
      {#each PARTS as [part, Card] (part)}
        {#if zone[part]}
          <div
            class="lane {part} d-{designs[part].name}"
            class:narrow={narrow(part, zone[part])}
            class:empty={!zone[part].some((entry) => entry.open)}
            class:up={(zone.y === "bottom") !== !!setup.newestAtEdge}
          >
            {#each zone[part] as entry (entry.key)}
              <Card {entry} {setup} design={designs[part]} down={holding} />
            {/each}
          </div>
        {/if}
      {/each}
    </div>
  {/each}
  <div class="afloat-at out" bind:this={afloat}>
    <div class="lane prompt d-{designs.prompt.name}">
      {#each floating as { entry } (entry.key)}
        <Prompt {entry} {setup} design={designs.prompt} down={holding} />
      {/each}
    </div>
  </div>
  {#each bars as { entry } (entry.key)}
    <EdgeBar {entry} {setup} at={atEdge(designs.progress, entry.note.position)} />
  {/each}
</div>

<Compose
  {setup}
  open={form.open}
  allowed={form.allowed}
  start={form.start}
  {answer}
  onsend={(entry) => fetchNui("compose", entry)}
  onclose={closeForm}
/>
