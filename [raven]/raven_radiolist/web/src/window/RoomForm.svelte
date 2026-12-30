<script>
  // Makes a room, or changes one when it gets a room
  import Dial from "./Dial.svelte";
  import Icon from "./Icon.svelte";
  import Secret from "./Secret.svelte";
  import Seg from "./Seg.svelte";
  import { read } from "./frequency.js";
  import { fill } from "../dom.js";

  let { room = null, edit = false, state: known, setup, busy, onsave, ondelete, onback } = $props();
  const texts = $derived(setup.texts);
  const features = $derived(setup.window.features);

  let frequency = $state("");
  let password = $state("");
  let gone = $state(false);
  let lock = $state(false);
  let sure = $state(false);
  let dial = $state(null);
  let secret = $state(null);
  let timer = 0;

  const job = $derived((room?.job && room.label) || known.job);
  const good = $derived(read(frequency, setup.window.min, setup.window.max) !== null);

  export function fresh() {
    frequency = room?.text ?? "";
    password = "";
    gone = false;
    lock = room?.job === true;
    sure = false;
    secret?.hide();
  }
  export const focus = () => dial?.focus();

  function save(event) {
    event.preventDefault();
    if (!good || busy) return;
    if (!edit) return onsave({ frequency, password: password || false, lock: lock && !!job });
    const changes = { channel: room.channel };
    if (Number(frequency) !== Number(room.text)) changes.frequency = frequency;
    // What was not touched is not sent, the page does not know the password
    if (password) changes.password = password;
    else if (gone) changes.password = false;
    if (lock !== room.job) changes.lock = lock;
    onsave(changes);
  }

  function remove() {
    if (busy) return;
    clearTimeout(timer);
    if (sure) {
      sure = false;
      return ondelete(room.channel);
    }
    sure = true;
    timer = setTimeout(() => (sure = false), 3000);
  }
</script>

<form class="form" onsubmit={save}>
  <h4>{texts.frequency}</h4>
  <Dial bind:this={dial} bind:value={frequency} {setup} label={texts.frequency} />
  {#if features.password}
    <h4>{texts.password}</h4>
    <Secret bind:this={secret} bind:value={password} bind:gone taken={room?.password === true} hint={texts.password_optional} {setup} />
  {/if}
  {#if features.jobRooms && job}
    <h4>{texts.kind}</h4>
    <Seg label={texts.kind} value={lock ? "job" : "open"} onchange={(id) => (lock = id === "job")} items={[{ id: "open", icon: "wave", text: texts.kind_open }, { id: "job", icon: "lock", text: fill(texts.kind_job, job) }]} />
  {/if}
  <div class="ends">
    <button class="r-pill back" type="button" onclick={onback}>{texts.back}</button>
    {#if edit}
      <button class="r-go red" type="button" class:sure disabled={busy} aria-label={sure ? texts.delete_sure : texts.delete} onclick={remove}>
        <span class="either" class:second={sure}><span>{texts.delete}</span><span>{texts.delete_sure}</span></span>
      </button>
    {/if}
    <button class="r-go does" type="submit" disabled={!good || busy}>{#if !edit}<Icon name="plus" size={18} />{/if}{edit ? texts.save : texts.create}</button>
  </div>
</form>
