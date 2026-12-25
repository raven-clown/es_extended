<script>
  import Badge from "../Badge.svelte";
  import { app } from "../../lib/store.svelte.js";
  import { pair } from "../../lib/shade.js";
  import { glideOut, reduced } from "../../lib/motion.js";
  import { fill } from "../../lib/text.js";

  // Which side, and the password when there is one
  let { room, sides, L, busy, onjoin, onclose } = $props();

  let password = $state("");
  // svelte-ignore state_referenced_locally
  let side = $state(sides[0]);
  let first = $state();
  const shade = $derived(pair(room.a.color, room.b.color, app.config.colors));

  $effect(() => first?.focus({ preventScroll: true }));

  const come = () => ({ duration: reduced() ? 0 : 250, easing: glideOut, css: (t) => `opacity:${t};transform:scale(${0.96 + 0.04 * t})` });
  const go = () => ({ duration: reduced() ? 0 : 150, css: (t) => `opacity:${t}` });

  function key(e) {
    if (e.key === "Escape") {
      e.stopPropagation();
      onclose();
    } else if (e.key === "Enter" && !(room.password && !password)) onjoin(side, password);
  }
</script>

<!-- svelte-ignore a11y_no_static_element_interactions -->
<div class="veil" in:go out:go onpointerdown={(e) => e.target === e.currentTarget && onclose()} onkeydown={key}>
  <div class="box" in:come out:go>
    <b>{sides.length > 1 ? L.pick_side : L.password_ask}</b>
    {#if sides.length > 1}
      <div class="sides">
        {#each sides as number (number)}
          {@const one = number === 1 ? room.a : room.b}
          <button type="button" class:on={side === number} onclick={() => (side = number)}><Badge side={one} size={64} tone={shade[number - 1].main} /><b>{one.name}</b><span>{fill(L.count_of, number === 1 ? room.countA : room.countB, room.size)}</span></button>
        {/each}
      </div>
    {/if}
    {#if room.password}<input class="field" type="password" bind:this={first} bind:value={password} placeholder={L.password} maxlength="24" />{/if}
    <footer><button type="button" class="act" onclick={onclose}>{L.back}</button><button type="button" class="act go" disabled={busy || (room.password && !password)} onclick={() => onjoin(side, password)}>{L.join_room}</button></footer>
  </div>
</div>

<style>
  .veil {
    position: absolute;
    inset: 0;
    z-index: 10;
    display: grid;
    place-items: center;
    background: rgba(6, 8, 13, 0.62);
  }
  .box {
    width: calc(460 * var(--u));
    display: grid;
    gap: calc(16 * var(--u));
    padding: calc(22 * var(--u)) calc(24 * var(--u)) calc(24 * var(--u));
    border-radius: calc(11 * var(--u));
    background: #171b26;
    box-shadow: 0 0 0 1px var(--line-strong), 0 calc(24 * var(--u)) calc(60 * var(--u)) calc(-16 * var(--u)) rgba(0, 0, 0, 0.85);
  }
  .box > b {
    font: 600 calc(19 * var(--u)) / 1.5 var(--font-head);
  }
  .sides {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: calc(12 * var(--u));
  }
  .sides button {
    display: grid;
    justify-items: center;
    gap: calc(4 * var(--u));
    min-width: 0;
    padding: calc(18 * var(--u)) calc(10 * var(--u)) calc(14 * var(--u));
    border: 0;
    border-radius: calc(9 * var(--u));
    background: rgba(255, 255, 255, 0.045);
    color: var(--text);
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .sides button:hover {
    background-color: rgba(255, 255, 255, 0.09);
  }
  .sides .on,
  .sides .on:hover {
    background: linear-gradient(180deg, #1f4866, #17344b);
  }
  .sides b {
    max-width: 100%;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(17 * var(--u)) / 1.5 var(--font-head);
  }
  .sides span {
    font: 400 calc(14.5 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  footer {
    display: flex;
    justify-content: flex-end;
    gap: calc(10 * var(--u));
  }
</style>
