// One picture with 2 by 16 places. The game cuts a place out of it and puts it over a head

const SVG = "http://www.w3.org/2000/svg";

function el(tag, name, parent) {
  const node = document.createElement(tag);
  if (name) node.className = name;
  if (parent) parent.append(node);
  return node;
}

function wave() {
  const svg = document.createElementNS(SVG, "svg");
  svg.setAttribute("viewBox", "0 0 12 12");
  svg.setAttribute("class", "wave");
  for (const d of ["M2 4.5v3", "M6 2v8", "M10 3.5v5"]) {
    for (const kind of ["edge", "ink"]) {
      const path = document.createElementNS(SVG, "path");
      path.setAttribute("d", d);
      path.setAttribute("class", kind);
      svg.append(path);
    }
  }
  return svg;
}

export function createSheet(root) {
  let setup = { style: "plain", bars: "above", barStyle: "bar", separator: "|", colors: {}, armor: "accent" };
  const places = new Map();

  function build(place, serial) {
    const old = places.get(place);
    const cell = old?.cell || el("div", "place", root);
    cell.style.gridArea = `${(place >> 1) + 1} / ${(place % 2) + 1}`;
    cell.replaceChildren();
    const label = el("div", "label", cell);
    const bars = el("div", "bars", label);
    const bar = (name) => {
      const track = el("div", `bar ${name}`, bars);
      return { track, fill: el("div", "fill", track) };
    };
    const next = { serial, cell, label, bars, health: bar("health"), armor: bar("armor"), text: el("div", "text", label), written: "" };
    places.set(place, next);
    return next;
  }

  function fill(bar, value, color) {
    bar.track.hidden = typeof value !== "number";
    if (bar.track.hidden) return;
    bar.fill.style.transform = `translateX(${Math.max(0, Math.min(100, value)) - 100}%)`;
    bar.fill.style.background = color;
  }

  function write(entry, lines, talking) {
    const written = JSON.stringify([lines, talking]);
    if (written === entry.written) return;
    entry.written = written;
    entry.text.replaceChildren(
      ...lines.map((parts) => {
        const line = el("div", "row");
        parts.forEach((part, i) => {
          if (i > 0) el("span", "between", line).textContent = setup.separator;
          const span = el("span", `part ${part.part}`, line);
          span.style.setProperty("--ink", part.color);
          if (part.part === "name" && talking) span.append(wave());
          el("span", "word", span).textContent = part.text;
        });
        return line;
      }),
    );
  }

  return {
    configure(next) {
      if (!next?.style) return;
      setup = { ...setup, ...next };
      // In the style "game" the page only writes names in letters the game has not
      root.dataset.style = setup.style === "game" ? "plain" : setup.style;
      root.classList.toggle("one-color", setup.style === "game");
      root.dataset.bars = setup.bars;
      root.dataset.barStyle = setup.barStyle;
    },
    put({ place, serial, label }) {
      if (!Number.isInteger(place) || place < 0 || place > 31 || !label) return;
      let entry = places.get(place);
      // Somebody else has the place now, their bars must not slide over from the player before
      if (!entry || entry.serial !== serial) entry = build(place, serial);
      const lines = Array.isArray(label.lines) ? label.lines : [];
      const main = lines.flat().find((part) => part.part === "name") || lines[0]?.[0];
      entry.label.style.setProperty("--mark", main?.color || setup.colors.accent);
      write(entry, lines, label.talking);
      fill(entry.health, label.health, label.healthColor);
      fill(entry.armor, label.armor, setup.colors[setup.armor] || setup.armor);
      entry.bars.hidden = entry.health.track.hidden && entry.armor.track.hidden;
      entry.text.hidden = lines.length === 0;
    },
  };
}
