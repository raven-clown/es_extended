import { el, icon, number, fill } from "./dom.js";
import { createTuner } from "./tuner.js";

const MODES = ["all", "talking", "hidden"];

// send(name, data) reaches the client script
export function createDesk(root, send) {
  const desk = el("section", "desk r-win r-cap", root);

  const head = el("header", "desk-head", desk);
  const tile = el("span", "r-disc", head);
  tile.append(icon("radio"));
  const words = el("div", "words", head);
  const title = el("div", "desk-title", words);
  const status = el("div", "status", words);
  const shut = el("button", "cap", head, "Esc");

  const tuner = el("div", "tuner r-well", desk);
  const less = el("button", "step r-knob", tuner);
  less.append(icon("minus"));
  const dial = el("div", "dial", tuner);
  const scale = el("div", "scale", dial);
  el("div", "needle", dial);
  const field = el("input", "field", dial);
  field.inputMode = "numeric";
  field.autocomplete = "off";
  field.spellcheck = false;
  const under = el("div", "under", dial);
  const plus = el("button", "step r-knob", tuner);
  plus.append(icon("plus"));

  const buttons = el("div", "buttons", desk);

  const actions = el("div", "actions", desk);
  const leave = el("button", "act", actions);
  const join = el("button", "act main r-go", actions);
  const joinWord = el("span", "", join);
  const enter = el("span", "cap", join, "Enter");

  const foot = el("div", "foot", desk);
  const listRow = el("div", "set", foot);
  const listWord = el("span", "", listRow);
  const seg = el("div", "seg", listRow);
  const pill = el("span", "pill", seg);
  const tabs = MODES.map((name) => {
    const tab = el("button", "tab", seg);
    tab.addEventListener("click", () => {
      setMode(name);
      send("mode", { mode: name });
    });
    return tab;
  });
  const clickRow = el("button", "set clicks", foot);
  const clickWord = el("span", "", clickRow);
  el("span", "switch", clickRow);

  let texts = {};
  let key = null;
  let min = 1;
  let max = 999;
  let tune = createTuner(min, max);
  let state = { open: false, channel: 0, label: null, mode: "all", clicks: true, error: null, buttons: [] };

  function movePill() {
    const tab = tabs[MODES.indexOf(state.mode)];
    if (!tab) return;
    pill.style.width = `${tab.offsetWidth}px`;
    pill.style.transform = `translateX(${tab.offsetLeft}px)`;
  }

  function setMode(name) {
    state.mode = name;
    tabs.forEach((tab, i) => tab.classList.toggle("on", MODES[i] === name));
    movePill();
  }

  function labelOf(value) {
    const known = state.buttons.find((one) => one.number === value);
    return known?.label || (value === state.channel && state.label) || null;
  }

  function draw() {
    const value = tune.value();
    if (field.value !== tune.text()) field.value = tune.text();
    scale.style.setProperty("--shift", tune.shift());
    under.textContent = state.error || labelOf(value) || fill(texts.range, min, max);
    under.classList.toggle("bad", state.error !== null);
    const on = state.channel > 0;
    status.textContent = on ? [fill(texts.channel, state.channel), state.label].filter(Boolean).join("  ") : texts.off;
    status.classList.toggle("on", on);
    leave.hidden = !on;
    const same = on && value === state.channel;
    join.disabled = same || value === null;
    joinWord.textContent = same ? texts.joined_already : texts.join;
    enter.hidden = join.disabled;
    for (const node of buttons.children) node.classList.toggle("on", Number(node.dataset.number) === state.channel);
  }

  function change(act) {
    state.error = null;
    act();
    draw();
  }

  // After a step the next digit starts a new number
  function step(by) {
    change(() => tune.step(by));
    if (document.activeElement === field) field.select();
  }

  function go(channel) {
    if (channel === null) return;
    if (channel === state.channel) return send("close");
    send("join", { channel });
  }

  // Held down it runs on by itself
  function hold(node, by) {
    let timer = null;
    const stop = () => clearTimeout(timer);
    node.addEventListener("pointerdown", (event) => {
      if (event.button !== 0) return;
      const size = event.shiftKey ? 10 : 1;
      const run = (wait) => {
        step(by * size);
        timer = setTimeout(() => run(70), wait);
      };
      stop();
      run(380);
    });
    for (const name of ["pointerup", "pointerleave", "pointercancel"]) node.addEventListener(name, stop);
    window.addEventListener("blur", stop);
    return stop;
  }
  const stops = [hold(less, -1), hold(plus, 1)];

  field.addEventListener("input", () => change(() => tune.type(field.value)));
  dial.addEventListener("wheel", (event) => step(event.deltaY < 0 ? 1 : -1), { passive: true });
  dial.addEventListener("click", () => field.focus());
  join.addEventListener("click", () => go(tune.value()));
  leave.addEventListener("click", () => send("leave"));
  shut.addEventListener("click", () => send("close"));
  clickRow.addEventListener("click", () => {
    state.clicks = !state.clicks;
    clickRow.classList.toggle("on", state.clicks);
    send("clicks", { on: state.clicks });
  });

  // The field keeps the keys whatever is clicked, so Enter always joins
  desk.addEventListener("mousedown", (event) => event.target !== field && event.preventDefault());

  window.addEventListener("keydown", (event) => {
    if (!state.open) return;
    if (event.key === "Escape" || (key && event.key.toUpperCase() === key)) {
      event.preventDefault();
      if (!event.repeat) send("close");
    } else if (event.key === "Enter") {
      if (event.target instanceof HTMLButtonElement && event.target !== join) return;
      event.preventDefault();
      if (!event.repeat) go(tune.value());
    } else if (event.key === "ArrowUp" || event.key === "ArrowDown") {
      event.preventDefault();
      step((event.key === "ArrowUp" ? 1 : -1) * (event.shiftKey ? 10 : 1));
    } else if (/^\d$/.test(event.key) && document.activeElement !== field) {
      field.focus();
      field.select();
    }
  });

  return {
    configure(setup) {
      texts = setup.texts || {};
      key = setup.key ? String(setup.key).toUpperCase() : null;
      min = number(setup.min, 1);
      max = number(setup.max, 999);
      tune = createTuner(min, max);
      const look = setup.look?.radio || {};
      root.dataset.position = look.position || "center";
      root.style.setProperty("--scale", number(look.scale, 1));
      title.textContent = texts.title;
      leave.textContent = texts.leave;
      listWord.textContent = texts.list;
      tabs.forEach((tab, i) => (tab.textContent = texts[`list_${MODES[i]}`]));
      clickWord.textContent = texts.clicks;
      setMode(state.mode);
      document.fonts?.ready.then(movePill);
      window.addEventListener("resize", movePill);
      draw();
    },
    handle(message) {
      switch (message?.action) {
        case "open":
          state = { ...state, open: true, error: null, channel: message.channel || 0, label: message.label || null, clicks: message.clicks !== false };
          state.buttons = Array.isArray(message.buttons) ? message.buttons : [];
          tune.set(message.value);
          buttons.replaceChildren(
            ...state.buttons.map((one) => {
              const node = el("button", "choice");
              node.dataset.number = one.number;
              el("span", "no", node, one.number);
              el("span", "what", node, one.label);
              node.addEventListener("click", () => {
                change(() => tune.set(one.number));
                go(one.number);
              });
              return node;
            }),
          );
          buttons.hidden = state.buttons.length === 0;
          clickRow.classList.toggle("on", state.clicks);
          draw();
          movePill();
          desk.classList.add("in");
          field.focus();
          field.select();
          return;
        case "close":
          state.open = false;
          for (const stop of stops) stop();
          desk.classList.remove("in");
          field.blur();
          return;
        case "tuned":
          state = { ...state, channel: message.channel || 0, label: message.label || null };
          // Taken off a channel, the reason stays to be read
          if (state.channel > 0) state.error = null;
          return draw();
        case "error":
          state.error = message.text || null;
          draw();
          field.select();
          return;
        case "mode":
          return setMode(message.mode);
      }
    },
  };
}
