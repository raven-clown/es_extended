<script>
  import { drag } from "../../lib/drag.js";
  import { EASE, ms } from "../../lib/motion.js";
  import Icon from "../Icon.svelte";
  import { t } from "../../lib/phone.svelte.js";

  // Money leaves with a slide to the end, a click alone sends nothing
  let { label, disabled = false, busy = false, doing = t("bank_sending"), onsend } = $props();
  const KNOB = 60;
  let node = $state();
  let x = $state(0);
  let pulling = $state(false);
  const room = $derived(node ? node.offsetWidth - KNOB - 8 : 300);
  const at = $derived(busy ? room : x);
  const grip = {
    start: () => !disabled && !busy,
    move(by) {
      pulling = true;
      x = Math.min(room, Math.max(0, by.x));
    },
    end() {
      pulling = false;
      const there = x > room * 0.86;
      x = 0;
      if (there && !disabled) onsend();
    },
  };
  const key = (e) => e.key === "Enter" && !e.repeat && !disabled && !busy && onsend();
</script>

<div class="slide" class:disabled bind:this={node} style:--ease-now={EASE} style:--time="{pulling ? 0 : ms("normal")}ms">
  <i class="done" style:transform="translateX({at - room}px)"></i>
  <span style:opacity={busy ? 1 : 1 - at / (room * 0.7)}>{busy ? doing : label}</span>
  <button class="rnd knob" use:drag={grip} onkeydown={key} {disabled} style:transform="translateX({at}px)" aria-label={label}><Icon name={busy ? "send" : "next1"} size={25} width={2.3} /></button>
</div>

<style>
  .slide {
    position: relative;
    height: 68px;
    border-radius: 34px;
    overflow: hidden;
    background: var(--card2);
    box-shadow: inset 0 1px 3px rgba(0, 0, 0, 0.22), inset 0 0 0 1px var(--line);
    touch-action: none;
  }
  .done {
    position: absolute;
    inset: 0;
    border-radius: 34px;
    background: linear-gradient(180deg, #36bcff, #0a94ee);
    transition: transform var(--time) var(--ease-now);
  }
  span {
    position: absolute;
    inset: 0;
    display: grid;
    place-items: center;
    padding: 0 20px 0 68px;
    font: 600 calc(17px * var(--t)) / 1.4 var(--head);
    pointer-events: none;
  }
  .knob {
    position: absolute;
    left: 4px;
    top: 4px;
    width: 60px;
    height: 60px;
    color: #0a7fd6;
    background: linear-gradient(#ffffff, #e9eef5);
    box-shadow: inset 0 1px 0 #fff, 0 5px 12px -3px rgba(0, 0, 0, 0.5);
    cursor: grab;
    transition: transform var(--time) var(--ease-now);
  }
  .knob:disabled {
    opacity: 1;
    color: #8f99a8;
    background: linear-gradient(#dfe4eb, #c6cdd7);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.6);
  }
  .disabled .done {
    opacity: 0;
  }
  .disabled span {
    color: var(--tx3);
  }
</style>
