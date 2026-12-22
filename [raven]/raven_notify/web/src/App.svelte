<script>
  import { onMount } from "svelte";
  import Note from "./components/Note.svelte";
  import { applyLook } from "./lib/look.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";
  import { createStack } from "./lib/stack.js";

  let setup = $state.raw({ kinds: {}, items: {} });
  let entries = $state.raw([]);
  let hidden = $state(false);

  const stack = createStack({
    changed: () => (entries = stack.view()),
    gone: (list) => fetchNui("gone", list),
  });

  function room(position) {
    const own = setup.margin?.[position];
    const px = (value) => (Number.isFinite(Number(value ?? NaN)) ? Number(value) : null);
    const x = px(own?.x);
    const y = px(own?.y);
    return `${x === null ? "" : `--mx:${x};`}${y === null ? "" : `--my:${y}`}`;
  }

  const lanes = $derived.by(() => {
    const map = new Map();
    for (const entry of entries) {
      const { position, item } = entry.note;
      const id = `${position}|${item ? "item" : "text"}`;
      if (!map.has(id)) {
        const [y, x] = position.split("-");
        map.set(id, { id, x, y, room: room(position), items: !!item, list: [] });
      }
      map.get(id).list.push(entry);
    }
    return [...map.values()];
  });

  const handlers = {
    show: ({ note, serial, own }) => stack.push(note, serial, own),
    remove: ({ serial }) => stack.remove(serial),
    hidden: ({ value }) => {
      hidden = value;
      stack.pause(value);
    },
  };

  function configure(next) {
    if (!next?.kinds) return;
    setup = next;
    stack.configure({ max: next.max, maxWaiting: next.maxWaiting, whenFull: next.whenFull, group: next.group, items: next.items });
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
  {#each lanes as lane (lane.id)}
    <div class="lane" class:items={lane.items} class:up={(lane.y === "bottom") !== !!setup.newestAtEdge} data-x={lane.x} data-y={lane.y} style={lane.room}>
      {#each lane.list as entry (entry.key)}
        <Note {entry} {setup} />
      {/each}
    </div>
  {/each}
</div>
