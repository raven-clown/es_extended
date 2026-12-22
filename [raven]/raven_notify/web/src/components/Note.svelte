<script>
  import { onMount } from "svelte";
  import Icon from "./Icon.svelte";
  import ItemPic from "./ItemPic.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Text from "./Text.svelte";
  import { colorOf } from "../lib/look.js";

  let { entry, setup } = $props();

  const note = $derived(entry.note);
  const color = $derived(colorOf(setup.kinds?.[note.kind]?.color));
  const signed = (n) => `${n > 0 ? "+" : "-"}${Math.abs(n).toLocaleString("en-US")}`;

  let entered = $state(false);
  let badIcon = $state(null);
  const state = $derived(entered && entry.open ? "open" : "closed");

  onMount(() => {
    let frame = requestAnimationFrame(() => {
      frame = requestAnimationFrame(() => (entered = true));
    });
    return () => cancelAnimationFrame(frame);
  });
</script>

<div class="t-row" data-state={state} style="--kind:{color}">
  <div class="t-row-clip">
    <div class="slot">
      <div class="card t-toast" class:is-open={state === "open"} class:item={note.item}>
        <div class="pane">
          {#if note.item}
            <ItemPic item={note.item} images={setup.items} />
            <div class="name">{note.item.label}</div>
            <div class="chip"><SubtleNumber value={note.item.count} format={signed} /></div>
          {:else}
            <div class="tile">
              {#if note.icon?.includes("/") && badIcon !== note.icon}
                <img src={note.icon} alt="" onerror={() => (badIcon = note.icon)} />
              {:else}
                <Icon name={note.icon} />
              {/if}
            </div>
            <div class="body">
              {#if note.title}<div class="title"><Text text={note.title} /></div>{/if}
              {#if note.text}<div class="text"><Text text={note.text} /></div>{/if}
              {#if note.items}
                <div class="list">
                  {#each note.items as item}
                    <div class="entry" style="--kind:var({item.count > 0 ? '--ok' : '--red'})">
                      <ItemPic {item} images={setup.items} />
                      <span class="name">{item.label}</span>
                      <span class="chip">{signed(item.count)}</span>
                    </div>
                  {/each}
                </div>
              {/if}
            </div>
            {#if entry.count > 1}<div class="chip"><SubtleNumber value={entry.count} format={(n) => `x${n}`} /></div>{/if}
            {#if note.duration && setup.timeLine !== false}
              {#key entry.run}<div class="time"><div class="line" style="animation-duration:{note.duration}ms"></div></div>{/key}
            {/if}
          {/if}
        </div>
      </div>
    </div>
  </div>
</div>
