import { createPeople } from "./people.js";
import { el, icon, number, fill } from "./dom.js";

const LEAVE_MS = 260;

export function createPanel(stage) {
  const panel = el("section", "panel", stage);
  const head = el("header", "head", panel);
  el("i", "r-disc", head).append(icon("radio"));
  const channel = el("span", "channel", head);
  const label = el("span", "label", head);
  const count = el("span", "count", head);
  count.append(icon("person"));
  const total = el("span", "", count);
  const list = el("div", "list", panel);
  const more = el("div", "more", panel);

  const people = createPeople();
  const rows = new Map();
  let look = {};
  let texts = {};
  let mode = "all";

  function build(person) {
    const row = el("div", "row", list);
    const meter = el("span", "meter", row);
    for (let i = 0; i < 3; i++) el("i", "", meter);
    const entry = { row, tag: el("span", "tag", row), name: el("span", "name", row), id: el("span", "id", row) };
    entry.id.textContent = person.id;
    rows.set(person.id, entry);
    return entry;
  }

  function write(entry, person) {
    entry.name.textContent = person.name;
    entry.tag.textContent = person.tag?.text || "";
    entry.tag.hidden = !person.tag?.text;
    entry.tag.style.color = person.tag?.color || "";
    entry.id.hidden = look.playerId === false;
    entry.row.classList.toggle("talking", person.talking === true);
  }

  function remove(id, entry) {
    rows.delete(id);
    entry.row.classList.remove("in");
    setTimeout(() => entry.row.remove(), LEAVE_MS * number(look.motion, 1));
  }

  // still: a new list takes its places at once, only changes in it move
  function render(still = false) {
    const perColumn = Math.max(1, Math.floor(number(look.rows, 12)));
    const columns = Math.max(1, Math.floor(number(look.columns, 1)));
    const view = people.view({ places: perColumn * columns, onlyTalking: mode === "talking" });
    panel.classList.toggle("still", still);
    if (still) {
      for (const entry of rows.values()) entry.row.remove();
      rows.clear();
    }

    const staying = new Set(view.rows.map((person) => person.id));
    for (const [id, entry] of rows) if (!staying.has(id)) remove(id, entry);
    view.rows.forEach((person, i) => {
      const known = rows.get(person.id);
      const entry = known || build(person);
      write(entry, person);
      entry.row.style.setProperty("--x", Math.floor(i / perColumn));
      entry.row.style.setProperty("--y", i % perColumn);
      if (!known) {
        // The start has to be drawn once, or there is nothing to move from
        void entry.row.offsetWidth;
        entry.row.classList.add("in");
      }
    });

    list.style.setProperty("--rows", Math.min(view.rows.length, perColumn));
    panel.classList.toggle("empty", view.rows.length === 0);
    panel.style.setProperty("--columns", Math.max(1, Math.min(columns, Math.ceil(view.rows.length / perColumn))));
    more.textContent = fill(texts.more, view.more);
    more.hidden = view.more === 0;
    total.textContent = view.count;
    if (still) {
      void panel.offsetWidth;
      panel.classList.remove("still");
    }
  }

  return {
    configure(setup) {
      look = setup.look || {};
      texts = setup.texts || {};
      const style = stage.style;
      const offset = look.offset || {};
      stage.dataset.position = look.position || "right";
      for (const side of ["top", "right", "bottom", "left"]) style.setProperty(`--${side}`, `${number(offset[side], 2)}vh`);
      style.setProperty("--scale", number(look.scale, 1));
      style.setProperty("--width", number(look.width, 216));
      style.setProperty("--opacity", number(look.opacity, 0.88));
      stage.classList.toggle("bare", number(look.opacity, 0.88) <= 0);
      head.hidden = look.header === false;
      channel.hidden = look.channel === false;
      label.hidden = look.channel === false;
      count.hidden = look.count === false;
    },
    handle(message) {
      switch (message?.action) {
        case "list":
          channel.textContent = fill(texts.channel, message.channel);
          label.textContent = message.label || "";
          people.set(Array.isArray(message.rows) ? message.rows : []);
          return render(true);
        case "change":
          people.change(Array.isArray(message.rows) ? message.rows : [], Array.isArray(message.gone) ? message.gone : []);
          return render();
        case "talk":
          people.talk(message.id, message.on);
          return render();
        case "mode": {
          const shown = panel.classList.contains("in");
          // On the way out the names stay as they are
          if (message.visible && mode !== message.mode) {
            mode = message.mode;
            render(!shown);
          }
          panel.classList.toggle("in", message.visible === true);
        }
      }
    },
  };
}
