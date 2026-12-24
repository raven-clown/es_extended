<script>
  import { onMount } from "svelte";
  import Defs from "./components/Defs.svelte";
  import Game from "./components/Game.svelte";
  import { applyLook } from "./lib/look.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";

  let setup = $state.raw({ texts: {} });
  // The newest one is played, the ones before it are on their way out
  let cards = $state.raw([]);
  let gallery = $state(false);

  function room(position) {
    const own = setup.margin?.[position];
    const px = (axis) => Number(own?.[axis] ?? setup.margin?.[axis]);
    const [x, y] = [px("x"), px("y")];
    return `${Number.isFinite(x) ? `--mx:${x};` : ""}${Number.isFinite(y) ? `--my:${y}` : ""}`;
  }

  const close = (match) => (cards = cards.map((card) => (match(card) ? { ...card, closed: true } : card)));

  const handlers = {
    start({ serial, note }) {
      if (!gallery) close(() => true);
      cards = [...cards, { serial, note, closed: false }];
    },
    stop: ({ serial }) => close((card) => card.serial === serial),
    gallery: () => (gallery = true),
  };

  function configure(next) {
    if (!next?.texts) return;
    setup = next;
    applyLook(next.look, next.margin);
  }

  onMount(() => {
    const off = onNuiMessage((message) => handlers[message.action]?.(message));
    if (inGame) fetchNui("ready").then(configure);
    else import("./lib/mock.js").then((mock) => mock.start(configure, handlers));
    return off;
  });
</script>

<Defs />
<div class="screen" class:gallery>
  {#each cards as card (card.serial)}
    {@const [y, x] = card.note.position.split("-")}
    <div class="zone" data-x={x} data-y={y} style={room(card.note.position)}>
      <Game
        note={card.note}
        closed={card.closed}
        {setup}
        onsound={(name) => fetchNui("sound", { serial: card.serial, name })}
        onover={(end) => fetchNui("over", { serial: card.serial, ...end })}
        ongone={() => (cards = cards.filter((one) => one.serial !== card.serial))}
      />
    </div>
  {/each}
</div>
