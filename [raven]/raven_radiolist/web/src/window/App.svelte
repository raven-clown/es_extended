<script>
  import Face from "./Face.svelte";
  import Home from "./Home.svelte";
  import Icon from "./Icon.svelte";
  import JoinForm from "./JoinForm.svelte";
  import Mine from "./Mine.svelte";
  import RoomForm from "./RoomForm.svelte";
  import Swap from "./Swap.svelte";
  import Words from "./Words.svelte";
  import { closes, create, handle, toggle } from "./state.js";
  import { fromLink } from "./picture.js";
  import { fill } from "../dom.js";

  // send(name, data) reaches the client script
  let { setup, send } = $props();
  const known = $state(create());
  const texts = $derived(setup.texts);
  const features = $derived(setup.window.features);

  let page = $state("home");
  let busy = $state(false);
  let loading = $state(false);
  let error = $state(null);
  let editing = $state(0);
  let home = $state(null);
  let forms = $state({});
  let frame = $state(null);
  let timer = 0;
  // Counts how often the window opened. An answer to a question from before says nothing any more
  let visit = 0;

  const PAGES = ["home", "create", "join", "settings", "mine"];
  const heads = $derived({
    home: ["radio", texts.window_title, texts.window_about],
    create: ["plus", texts.create, texts.create_about],
    join: ["wave", texts.enter, texts.enter_about],
    settings: ["gear", texts.settings, room ? fill(texts.mhz, room.text) : ""],
    mine: ["person", texts.mine, texts.mine_about],
  });
  // The room of the settings stays while the page slides away, also when the room is gone
  let room = $state(null);
  $effect(() => {
    const now = known.rooms.find((one) => one.key === editing);
    if (now) room = now;
    else if (editing && page === "settings") go("home");
  });

  const on = $derived(known.here.channel > 0);
  const nameOf = (here) => (here.room ? fill(texts.mhz, here.text) : fill(texts.channel, here.text));
  const where = $derived(on ? [nameOf(known.here), known.here.label ?? known.rooms.find((one) => one.channel === known.here.channel)?.label].filter(Boolean).join("  ") : texts.off);

  function complain(text) {
    clearTimeout(timer);
    error = text || null;
    if (error) timer = setTimeout(() => (error = null), 6000);
  }

  const ask = async (action, data = {}) => {
    try {
      return (await send("ask", { action, ...data })) || {};
    } catch {
      return { why: texts.room_no_answer };
    }
  };

  // One thing at a time. gives true when it was done
  async function act(action, data) {
    if (busy) return { why: null, busy: true };
    busy = true;
    complain(null);
    const mine = visit;
    const got = await ask(action, data);
    if (mine !== visit) return { why: null, busy: true };
    busy = false;
    if (got.why) complain(got.why);
    return got;
  }

  function go(next, text) {
    if (next === page) return;
    complain(null);
    if (next !== "home") forms[next]?.fresh?.(text);
    page = next;
    // Not before the page can be reached
    requestAnimationFrame(() => (page === "home" ? frame?.focus({ preventScroll: true }) : forms[page]?.focus?.()));
  }

  async function fold(one) {
    if (!features.people) return;
    const channel = toggle(known, one.channel);
    const got = await ask("look", { channel });
    if (got.why && known.at === channel && channel) {
      toggle(known, channel);
      complain(got.why);
    }
  }

  async function join(one, plain) {
    if (plain) {
      complain(null);
      return send("join", { channel: one.channel });
    }
    const got = await act("enter", { frequency: one.text, password: false });
    if (got.code === "room_password" && page === "home") go("join", one.text);
  }

  async function enter(data) {
    const got = await act("enter", data);
    if (got.busy) return;
    if (!got.why) back("join");
    else if (["room_password", "room_wrong"].includes(got.code)) forms.join?.wrong();
  }

  async function save(action, data) {
    const from = page;
    const got = await act(action, data);
    if (!got.busy && !got.why) back(from);
  }

  // Whoever went to another page meanwhile stays there
  function back(from) {
    if (page === from) go("home");
  }

  function edit(one) {
    editing = one.key;
    room = one;
    requestAnimationFrame(() => go("settings"));
  }

  async function picture(value) {
    const got = await act("picture", { value });
    if (!got.busy && !got.why) known.me.picture = got.value ?? value;
  }

  async function link(url) {
    if (busy) return false;
    busy = loading = true;
    complain(null);
    const mine = visit;
    const got = await fromLink(url, setup.window, ask);
    if (mine !== visit) {
      if (!got.why) known.me.picture = got.url;
      return false;
    }
    busy = loading = false;
    if (got.why) complain(texts[got.why] ?? got.why);
    else known.me.picture = got.url;
    return !got.why;
  }

  function clicks() {
    known.clicks = !known.clicks;
    send("clicks", { on: known.clicks });
  }

  export function receive(message) {
    if (message?.action === "error" || message?.action === "failed") complain(message.text);
    if (message?.action === "window") {
      page = "home";
      visit += 1;
      busy = loading = false;
      complain(null);
      home?.reset();
      requestAnimationFrame(() => frame?.focus({ preventScroll: true }));
    }
    if (message?.action === "close") document.activeElement?.blur?.();
    handle(known, message);
  }

  function key(event) {
    if (!known.open) return;
    const own = closes(event, setup.key);
    if (event.key !== "Escape" && !own) return;
    event.preventDefault();
    if (event.repeat) return;
    if (page !== "home" && !own) go("home");
    else send("close");
  }
</script>

<svelte:window onkeydown={key} />

<section class="walkie r-win r-cap" class:in={known.open} role="dialog" aria-label={texts.window_title} tabindex="-1" bind:this={frame} inert={!known.open}>
  <header class="top">
    <span class="r-disc" style:--size={44}>
      {#each PAGES as name (name)}<span class="sign" class:on={page === name}><Icon name={heads[name][0]} size={21} /></span>{/each}
    </span>
    <div class="top-words">
      <h2><Words text={heads[page][1]} /></h2>
      <p><Words text={heads[page][2]} /></p>
    </div>
    <button class="r-pill esc" type="button" onclick={() => (page === "home" ? send("close") : go("home"))}>Esc</button>
  </header>

  <div class="pages">
    {#each PAGES as name (name)}
      <div class="page {name}" class:on={page === name} inert={page !== name}>
        {#if name === "home"}
          <Home bind:this={home} state={known} {setup} onpage={(next) => go(next)} onfold={fold} onjoin={join} onedit={edit} />
        {:else if name === "create"}
          <RoomForm bind:this={forms.create} state={known} {setup} {busy} onsave={(data) => save("create", data)} onback={() => go("home")} />
        {:else if name === "join"}
          <JoinForm bind:this={forms.join} {setup} {busy} onsave={enter} onback={() => go("home")} />
        {:else if name === "settings"}
          <RoomForm bind:this={forms.settings} edit {room} state={known} {setup} {busy} onsave={(data) => save("change", data)} ondelete={(channel) => save("delete", { channel })} onback={() => go("home")} />
        {:else}
          <Mine bind:this={forms.mine} state={known} {setup} {busy} {loading} onpicture={picture} onlink={link} onmode={(mode) => { known.mode = mode; send("mode", { mode }); }} onclicks={clicks} onback={() => go("home")} />
        {/if}
      </div>
    {/each}
    <p class="complaint" class:on={error !== null} role="status"><Words text={error ?? ""} /></p>
  </div>

  <div class="strip r-card">
    <span class="r-disc light" class:off={!on} style:--size={36}><Icon name="signal" size={19} /></span>
    <span class="both"><b class:good={on}><Words text={on ? texts.connected : texts.not_connected} /></b><i><Words text={where} /></i></span>
    <button class="round red hang" class:gone={!on} type="button" disabled={!on} aria-label={texts.hang_up} title={texts.hang_up} onclick={() => send("leave")}><Icon name="hang" size={20} /></button>
  </div>

  <div class="strip r-card">
    <button class="self" type="button" onclick={() => go(page === "mine" ? "home" : "mine")} aria-label={texts.mine} title={texts.mine}>
      <Face picture={known.me.picture} name={known.me.name} size={36} />
      <span class="both"><b>{known.me.name}</b><i>{fill(texts.id, known.me.id)}</i></span>
    </button>
    {#if features.mute}
      <button class="round" class:red={known.muted} type="button" aria-pressed={known.muted} aria-label={known.muted ? texts.unmute : texts.mute} title={known.muted ? texts.unmute : texts.mute} onclick={() => send("quiet", { muted: !known.muted })}><Swap a="mic" b="mic-off" on={known.muted} size={19} /></button>
    {/if}
    {#if features.deafen}
      <button class="round" class:red={known.deaf} type="button" aria-pressed={known.deaf} aria-label={known.deaf ? texts.undeafen : texts.deafen} title={known.deaf ? texts.undeafen : texts.deafen} onclick={() => send("quiet", { deaf: !known.deaf })}><Swap a="ear" b="ear-off" on={known.deaf} size={19} /></button>
    {/if}
  </div>
</section>
