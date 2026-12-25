<script>
  import { codeOf, hexFrom, hsvOf, partOf, rgbOf, withPart } from "../lib/logic.js";
  import { app } from "../lib/store.svelte.js";

  // The browser of the game does not open its own colour window, so this one is drawn here
  let { value, onpick } = $props();

  const t = $derived(app.t);
  // Kept here, since black and grey have no hue to come back to
  let hsv = $state.raw({ h: 0, s: 0, v: 0 });
  let typed = $state(null);

  const now = $derived(hexFrom(hsv) === value ? hsv : { ...hsvOf(value), ...(hsvOf(value).s ? {} : { h: hsv.h }) });
  const wrong = $derived(typed !== null && !codeOf(typed));

  function set(change) {
    hsv = { ...now, ...change };
    typed = null;
    onpick(hexFrom(hsv));
  }

  const share = (n) => Math.min(1, Math.max(0, n));

  function drag(e) {
    if (e.type === "pointerdown") e.currentTarget.setPointerCapture(e.pointerId);
    else if (!e.currentTarget.hasPointerCapture(e.pointerId)) return;
    const box = e.currentTarget.getBoundingClientRect();
    set({ s: share((e.clientX - box.left) / box.width), v: 1 - share((e.clientY - box.top) / box.height) });
  }

  const STEPS = { ArrowLeft: [-0.02, 0], ArrowRight: [0.02, 0], ArrowUp: [0, 0.02], ArrowDown: [0, -0.02] };

  function step(e) {
    const by = STEPS[e.key];
    if (!by) return;
    e.preventDefault();
    set({ s: share(now.s + by[0]), v: share(now.v + by[1]) });
  }

  function write(e) {
    typed = e.currentTarget.value;
    const code = codeOf(typed);
    if (code && typed.replace("#", "").trim().length === 6) onpick(code);
  }

  function written() {
    const code = codeOf(typed ?? "");
    if (code) onpick(code);
    typed = null;
  }

  function part(e, i) {
    const text = e.currentTarget.value.replace(/\D/g, "").slice(0, 3);
    onpick(withPart(value, i, text));
    e.currentTarget.value = text === "" ? "" : partOf(withPart(value, i, text), i);
  }
</script>

<div class="own">
  <div class="left">
    <div
      class="shade"
      role="slider"
      tabindex="0"
      aria-label={t.color_shade}
      aria-valuenow={Math.round(now.v * 100)}
      aria-valuetext="#{value.toUpperCase()}"
      style="--hue:rgb({rgbOf(hexFrom({ h: now.h, s: 1, v: 1 }))})"
      onpointerdown={drag}
      onpointermove={drag}
      onkeydown={step}
    >
      <i style="left:clamp(0.9rem,{now.s * 100}%,calc(100% - 0.9rem));top:clamp(0.9rem,{(1 - now.v) * 100}%,calc(100% - 0.9rem));background:rgb({rgbOf(value)})"></i>
    </div>
    <input class="hue" type="range" min="0" max="359" aria-label={t.color_hue} value={Math.round(now.h) % 360} oninput={(e) => set({ h: Number(e.currentTarget.value) })} />
  </div>
  <div class="codes">
    <label class="field code" class:wrong>
      <span>HEX</span>
      <input type="text" maxlength="7" spellcheck="false" aria-label={t.color_code} value={typed ?? `#${value.toUpperCase()}`} oninput={write} onblur={written} onkeydown={(e) => e.key === "Enter" && written()} />
    </label>
    <div class="parts">
      {#each ["R", "G", "B"] as name, i (name)}
        <label class="field"><span>{name}</span><input type="text" inputmode="numeric" maxlength="3" value={partOf(value, i)} oninput={(e) => part(e, i)} onblur={(e) => (e.currentTarget.value = partOf(value, i))} /></label>
      {/each}
    </div>
  </div>
</div>

<style>
  .own {
    display: grid;
    grid-template-columns: minmax(0, 1fr) 25rem;
    gap: 1.4rem;
    margin-top: 1.4rem;
  }

  .left {
    display: flex;
    flex-direction: column;
    gap: 1.2rem;
  }

  .shade {
    position: relative;
    height: 7.8rem;
    border-radius: 0.6rem;
    background: linear-gradient(0deg, #000, transparent), linear-gradient(90deg, #fff, transparent), var(--hue);
    box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.1);
    touch-action: none;
    cursor: crosshair;
  }

  .shade i {
    position: absolute;
    width: 1.8rem;
    height: 1.8rem;
    margin: -0.9rem;
    border: 0.25rem solid #fff;
    border-radius: 50%;
    box-shadow: 0 0 0 1px rgba(0, 0, 0, 0.45), 0 0.2rem 0.6rem rgba(0, 0, 0, 0.5);
    pointer-events: none;
  }

  .hue {
    width: 100%;
    height: 1.2rem;
    margin: 0;
    border-radius: 0.6rem;
    background: linear-gradient(90deg, #f00, #ff0 17%, #0f0 33%, #0ff 50%, #00f 67%, #f0f 83%, #f00);
    appearance: none;
    -webkit-appearance: none;
    cursor: pointer;
  }

  .hue::-webkit-slider-thumb {
    width: 1.8rem;
    height: 1.8rem;
    border: 0.25rem solid #fff;
    border-radius: 50%;
    background: transparent;
    box-shadow: 0 0 0 1px rgba(0, 0, 0, 0.45), 0 0.2rem 0.6rem rgba(0, 0, 0, 0.5);
    appearance: none;
    -webkit-appearance: none;
  }

  .codes {
    display: flex;
    flex-direction: column;
    justify-content: space-between;
  }

  .codes .field {
    height: 4.6rem;
    padding: 0 1.2rem;
  }

  .codes span {
    color: var(--muted);
    font-size: 1.35rem;
  }

  .code.wrong {
    box-shadow: inset 0 0 0 1.5px var(--bad, #e2574c);
  }

  .parts {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 0.8rem;
  }

  .parts .field {
    gap: 0.6rem;
    padding: 0 0.9rem;
  }
</style>
