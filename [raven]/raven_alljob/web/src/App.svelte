<script>
  import { onMount } from "svelte";
  import Board from "./components/Board.svelte";
  import Hud from "./components/Hud.svelte";
  import { app } from "./lib/state.svelte.js";
  import { inGame, fetchNui, onNuiMessage } from "./lib/nui.js";
  import { applyLook } from "./lib/look.js";
  import { mockBoard, mockHud } from "./lib/mock.js";

  let boardOpen = $state(false);
  let board = $state(null);
  let hud = $state(null);
  let hint = $state(null);
  let work = $state(null);
  let gains = $state([]);
  let levelUp = $state(null);
  let locked = $state(null);
  let gainId = 0;

  function addGain(items, xp, broke) {
    const id = ++gainId;
    gains = [...gains.slice(-2), { id, items, xp, broke: broke || [] }];
    setTimeout(() => (gains = gains.filter((g) => g.id !== id)), 2800);
  }

  function showLevel(level, label) {
    const at = Date.now();
    levelUp = { level, label, at };
    setTimeout(() => {
      if (levelUp?.at === at) levelUp = null;
    }, 3600);
  }

  const handlers = {
    look: (d) => applyLook(d.look),
    hud: (d) => (hud = d.show ? d : null),
    hint: (d) => (hint = d.show ? { rich: !!d.rich } : null),
    progress: (d) => (work = d.stop ? null : { duration: d.duration, at: Date.now() }),
    gain: (d) => addGain(d.items || [], d.xp || 0, d.broke),
    levelup: (d) => showLevel(d.level, d.label),
    locked: (d) => (locked = d.show ? { label: d.label, reasons: d.reasons || [] } : null),
    board: (d) => {
      boardOpen = !!d.open;
      if (d.open) board = null;
    },
    boardData: (d) => (board = d.data),
  };

  function close() {
    boardOpen = false;
    fetchNui("close");
  }

  function waypoint(id) {
    fetchNui("waypoint", { id });
    if (inGame) close();
  }

  function onKey(e) {
    if (e.key === "Escape" && boardOpen) close();
  }

  const dev = {
    board() {
      boardOpen = true;
      board = null;
      setTimeout(() => (board = structuredClone(mockBoard)), 700);
    },
    gather() {
      if (work || !hud) return;
      hint = null;
      work = { duration: hud.duration, at: Date.now() };
      setTimeout(() => {
        work = null;
        const tr = hud.trunk;
        const amount = 1 + (Math.random() < 0.3 ? 1 : 0);
        let toTrunk = 0;
        if (tr.state === "linked") {
          toTrunk = Math.min(amount, tr.capacity - tr.used);
          tr.used += toTrunk;
          tr.full = tr.used >= tr.capacity;
        }
        const items = [{ item: hud.job.item, label: hud.job.itemLabel, trunk: toTrunk, player: amount - toTrunk, lost: 0 }];
        if (Math.random() < 0.4) items.push({ item: "coin_exp", label: "EXP Coin", trunk: 0, player: 1, lost: 0 });
        addGain(items, hud.levels === false ? 0 : 12, Math.random() < 0.3 ? [{ item: "blowtorch", label: "Blowtorch" }] : []);
        hud.count += amount;
        const p = hud.progress;
        p.into += 12 * 40;
        if (p.into >= p.need) {
          p.into -= p.need;
          p.level += 1;
          p.need = Math.round(100 * Math.pow(p.level, 1.5));
          showLevel(p.level, hud.job.track);
        }
        setTimeout(() => (hint = { rich: Math.random() < 0.3 }), 600);
      }, hud.duration);
    },
    trunk(state) {
      if (!hud) return;
      if (state === "linked") hud.trunk = { state: "linked", plate: "RVN 042", used: 38, capacity: 50, mode: "count", full: false };
      else if (state === "full") hud.trunk = { state: "linked", plate: "RVN 042", used: 50, capacity: 50, mode: "count", full: true };
      else if (state === "wrong") hud.trunk = { state: "wrong", why: "boat" };
      else if (state === "garage") hud.trunk = { state: "linked", plate: "RVN 042", where: "garage", used: 12, capacity: 100, mode: "count", full: false };
      else hud.trunk = { state };
    },
    locked() {
      locked = locked ? null : { label: "Squid", reasons: [{ kind: "vip" }, { kind: "level", label: "Sea", level: 10, have: 7 }] };
    },
    hud() {
      hud = hud ? null : structuredClone(mockHud);
      hint = hud ? { rich: false } : null;
    },
    levels() {
      const on = board?.levels === false;
      if (board) board.levels = on;
      if (hud) hud.levels = on;
    },
    trunkSwitch() {
      if (hud) hud.trunkOn = hud.trunkOn === false;
      if (board) board.trunkOn = board.trunkOn === false;
    },
    bare() {
      if (!board) return;
      const off = board.usesLocks !== false;
      board.usesLocks = !off;
      board.usesVip = !off;
      for (const j of board.jobs) {
        j.locked = off ? false : j.reasons.length > 0;
      }
    },
  };

  onMount(() => {
    const off = onNuiMessage((d) => handlers[d.action]?.(d));
    window.addEventListener("keydown", onKey);
    if (inGame) {
      const handshake = async (tries) => {
        const cfg = await fetchNui("ready");
        if (!cfg?.ok) {
          if (tries > 0) setTimeout(() => handshake(tries - 1), 1000);
          return;
        }
        if (cfg.locale) app.t = { ...app.t, ...cfg.locale };
        if (cfg.images) app.images = cfg.images;
        if (cfg.key) app.key = cfg.key;
      };
      handshake(20);
    } else {
      document.body.classList.add("dev");
      hud = structuredClone(mockHud);
      hint = { rich: false };
      dev.board();
    }
    return () => {
      off();
      window.removeEventListener("keydown", onKey);
    };
  });
</script>

<Hud {hud} hint={boardOpen ? null : hint} {work} {gains} {levelUp} {locked} />
<Board open={boardOpen} data={board} onclose={close} onwaypoint={waypoint} />

{#if !inGame}
  <div class="devbar">
    <button onclick={dev.board}>Board</button>
    <button onclick={() => (boardOpen = false)}>Close</button>
    <button onclick={dev.hud}>HUD</button>
    <button onclick={dev.gather}>Gather</button>
    <button onclick={() => dev.trunk("linked")}>Trunk</button>
    <button onclick={() => dev.trunk("full")}>Full</button>
    <button onclick={() => dev.trunk("none")}>No car</button>
    <button onclick={() => dev.trunk("wrong")}>Wrong car</button>
    <button onclick={() => dev.trunk("garage")}>In garage</button>
    <button onclick={() => dev.trunk("off")}>Off</button>
    <button onclick={dev.locked}>Locked</button>
    <button onclick={dev.levels}>Levels</button>
    <button onclick={dev.trunkSwitch}>Trunk switch</button>
    <button onclick={dev.bare}>No locks</button>
  </div>
{/if}

<style>
  .devbar {
    position: fixed;
    left: 12px;
    top: 12px;
    display: flex;
    gap: 6px;
    z-index: 10;
  }
  .devbar button {
    padding: 5px 10px;
    border-radius: 6px;
    font-size: 12px;
    color: #cfd6e4;
    background: rgba(10, 12, 18, 0.8);
    box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.1);
  }
</style>
