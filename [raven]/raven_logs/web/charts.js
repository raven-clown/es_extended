(function () {
  "use strict";

  var NS = "http://www.w3.org/2000/svg";

  function el(tag, cls, text) {
    var node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined && text !== null) node.textContent = String(text);
    return node;
  }

  function svg(tag, attrs, parent) {
    var node = document.createElementNS(NS, tag);
    Object.keys(attrs || {}).forEach(function (k) { node.setAttribute(k, attrs[k]); });
    if (parent) parent.appendChild(node);
    return node;
  }

  function full(v) {
    var n = Math.round((Number(v) || 0) * 100) / 100;
    return n.toLocaleString("en-US");
  }

  function short(v) {
    var n = Number(v) || 0, a = Math.abs(n), out;
    if (a < 10000) return full(Math.round(n * (a < 100 ? 10 : 1)) / (a < 100 ? 10 : 1));
    var unit = a >= 999.5e9 ? [1e12, "T"] : a >= 999.5e6 ? [1e9, "B"] : a >= 999.5e3 ? [1e6, "M"] : [1e3, "K"];
    out = a / unit[0];
    out = out >= 100 ? out.toFixed(0) : out.toFixed(1).replace(/\.0$/, "");
    return (n < 0 ? "-" : "") + out + unit[1];
  }

  function signed(v) { return (v > 0 ? "+" : "") + short(v); }

  function nice(most, lines) {
    if (!(most > 0)) return 1;
    var raw = most / lines, base = Math.pow(10, Math.floor(Math.log10(raw))), m = raw / base;
    return (m <= 1 ? 1 : m <= 2 ? 2 : m <= 2.5 ? 2.5 : m <= 5 ? 5 : 10) * base;
  }

  // One tooltip for the page. Lines are [value, name, color class]
  var tip;
  function showTip(x, y, title, lines, foot) {
    if (!tip) { tip = el("div", "tip"); tip.setAttribute("role", "status"); document.body.appendChild(tip); }
    tip.replaceChildren(el("div", "tip-title", title));
    lines.forEach(function (l) {
      var row = el("div", "tip-row");
      row.appendChild(el("i", l[2] ? "key " + l[2] : "key none"));
      row.appendChild(el("b", null, l[0]));
      row.appendChild(el("span", null, l[1]));
      tip.appendChild(row);
    });
    if (foot) tip.appendChild(el("div", "tip-foot", foot));
    tip.classList.add("show");
    var w = tip.offsetWidth, h = tip.offsetHeight;
    var left = x + 16 + w > window.innerWidth - 8 ? x - w - 16 : x + 16;
    var top = Math.max(8, Math.min(y - h / 2, window.innerHeight - h - 8));
    tip.style.transform = "translate(" + Math.round(Math.max(8, left)) + "px," + Math.round(top) + "px)";
  }
  function hideTip() { if (tip) tip.classList.remove("show"); }
  window.addEventListener("scroll", hideTip, { passive: true });

  function hint(node, title, lines, foot) {
    node.addEventListener("pointermove", function (e) { showTip(e.clientX, e.clientY, title, lines, foot); });
    node.addEventListener("pointerleave", hideTip);
    node.addEventListener("focus", function () {
      if (!node.matches(":focus-visible")) return;
      var r = node.getBoundingClientRect();
      showTip(r.left + r.width / 2, r.top + r.height / 2, title, lines, foot);
    });
    node.addEventListener("blur", hideTip);
  }

  // Draws again when the box gets another width
  var drawn = new WeakMap();
  var watcher = new ResizeObserver(function (list) {
    list.forEach(function (e) {
      var d = drawn.get(e.target);
      var w = Math.floor(e.contentRect.width);
      if (d && w > 0 && w !== d.width) { d.width = w; d.draw(w); }
    });
  });
  function mount(box, draw) {
    var width = Math.floor(box.clientWidth);
    drawn.set(box, { width: width, draw: draw });
    watcher.observe(box);
    if (width > 0) draw(width);
  }

  function legend(box, series) {
    var l = el("div", "chart-legend");
    series.forEach(function (s) {
      var item = el("span", "chart-key");
      item.appendChild(el("i", "key " + s.cls));
      item.appendChild(document.createTextNode(s.name));
      l.appendChild(item);
    });
    box.appendChild(l);
  }

  function frame(box, width, height, low, high, o) {
    var step = Math.max(1, nice(high - low, 4));
    var top = Math.ceil(high / step - 1e-9) * step, bottom = Math.floor(low / step + 1e-9) * step;
    if (top === bottom) top = bottom + step;
    var labels = [];
    for (var v = bottom; v <= top + step / 2; v += step) labels.push(Math.abs(v) < step / 1000 ? 0 : v);
    var left = 14 + Math.max.apply(null, labels.map(function (x) { return short(x).length; })) * 6.6;
    var plot = { left: left, right: width - 6, top: 10, bottom: height - 26 };
    var y = function (value) { return plot.bottom - (value - bottom) / (top - bottom) * (plot.bottom - plot.top); };
    var root = svg("svg", { width: width, height: height, viewBox: "0 0 " + width + " " + height, "class": "chart-svg", role: "img", "aria-label": o.label || "" });
    labels.forEach(function (value) {
      var at = Math.round(y(value)) + 0.5;
      svg("line", { x1: plot.left, x2: plot.right, y1: at, y2: at, "class": value === 0 ? "axis" : "grid" }, root);
      svg("text", { x: plot.left - 8, y: at + 3.5, "text-anchor": "end", "class": "tick" }, root).textContent = short(value);
    });
    return { root: root, plot: plot, y: y };
  }

  function ticks(f, slots, x) {
    var room = 0;
    slots.forEach(function (s) { room = Math.max(room, s.axis.length * 6.4 + 16); });
    var marks = slots.map(function (s, i) { return i; });
    var strong = slots.some(function (s) { return s.strong; });
    var gap = slots.length > 1 ? x(1) - x(0) : room;
    var skip = Math.max(1, Math.ceil(room / gap));
    if (strong) marks = marks.filter(function (i) { return slots[i].strong || (slots[i].hour % (skip <= 2 ? 2 : skip <= 3 ? 3 : skip <= 6 ? 6 : 12) === 0); });
    var last = -Infinity;
    marks.forEach(function (i, n) {
      if (!strong && n % skip) return;
      var at = Math.max(f.plot.left + 12, Math.min(f.plot.right - 14, x(i)));
      if (at - last < room * 0.86) return;
      last = at;
      svg("text", { x: at, y: f.plot.bottom + 18, "text-anchor": "middle", "class": slots[i].strong ? "tick strong" : "tick" }, f.root).textContent = slots[i].axis;
    });
  }

  // Pointer and arrow keys walk over the slots, a click or Enter opens one
  function explore(f, slots, x, wide, o) {
    var at = -1;
    var band = svg("rect", { y: f.plot.top, height: f.plot.bottom - f.plot.top, width: Math.max(1, wide), "class": "band", rx: 2 });
    f.root.insertBefore(band, f.root.firstChild);
    var dots = o.dots ? o.dots.map(function (d) { return svg("circle", { r: 4, "class": "dot-mark " + d.cls }, f.root); }) : [];
    function pick(i, cx, cy) {
      if (i < 0 || i >= slots.length) return;
      at = i;
      band.setAttribute("x", x(i) - Math.max(1, wide) / 2);
      f.root.classList.add("exploring");
      dots.forEach(function (d, n) {
        var v = o.dots[n].values[i];
        d.setAttribute("display", v === null || v === undefined ? "none" : "inline");
        if (v !== null && v !== undefined) { d.setAttribute("cx", x(i)); d.setAttribute("cy", f.y(v)); }
      });
      showTip(cx, cy, slots[i].title, slots[i].lines, o.open ? slots[i].foot : "");
    }
    function leave() { at = -1; f.root.classList.remove("exploring"); hideTip(); }
    function slotAt(e) {
      var px = e.clientX - f.root.getBoundingClientRect().left;
      var best = 0, gap = Infinity;
      for (var i = 0; i < slots.length; i++) { var d = Math.abs(x(i) - px); if (d < gap) { gap = d; best = i; } }
      return best;
    }
    var hit = svg("rect", { x: f.plot.left, y: 0, width: Math.max(1, f.plot.right - f.plot.left), height: f.plot.bottom + 24, "class": o.open ? "hit open" : "hit" }, f.root);
    hit.addEventListener("pointermove", function (e) { pick(slotAt(e), e.clientX, e.clientY); });
    hit.addEventListener("pointerleave", leave);
    if (o.open) hit.addEventListener("click", function (e) { var i = slotAt(e); leave(); o.open(slots[i]); });
    f.root.setAttribute("tabindex", "0");
    f.root.addEventListener("keydown", function (e) {
      if (e.key === "ArrowRight" || e.key === "ArrowLeft") {
        e.preventDefault();
        var next = at < 0 ? slots.length - 1 : Math.max(0, Math.min(slots.length - 1, at + (e.key === "ArrowRight" ? 1 : -1)));
        var r = f.root.getBoundingClientRect();
        pick(next, r.left + x(next), r.top + r.height / 3);
      } else if (e.key === "Enter" && at >= 0 && o.open) { var s = slots[at]; leave(); o.open(s); }
      else if (e.key === "Escape") leave();
    });
    f.root.addEventListener("blur", leave);
  }

  function column(x, w, from, to, r) {
    var h = Math.abs(to - from);
    r = Math.min(r, w / 4, h);
    var s = to < from ? 1 : -1;
    return "M" + x + " " + from + "V" + (to + s * r) + "Q" + x + " " + to + " " + (x + r) + " " + to + "H" + (x + w - r) + "Q" + (x + w) + " " + to + " " + (x + w) + " " + (to + s * r) + "V" + from + "Z";
  }

  // What came in goes up from the line, what went out goes down. slots: { axis, strong, title, up, down, lines, foot }
  function columns(box, slots, o) {
    var enter = !o.still;
    mount(box, function (width) {
      box.replaceChildren();
      legend(box, o.series);
      var high = 0, low = 0;
      slots.forEach(function (s) { high = Math.max(high, s.up); low = Math.max(low, s.down); });
      var f = frame(box, width, o.height, -low, high || (low ? 0 : 1), o);
      var pitch = (f.plot.right - f.plot.left) / slots.length;
      var w = Math.max(1, Math.min(24, pitch - (pitch > 5 ? 2 : pitch > 2 ? 1 : 0)));
      var x = function (i) { return f.plot.left + pitch * (i + 0.5); };
      var g = svg("g", { "class": enter ? "grow" : "" }, f.root);
      g.style.transformOrigin = "0 " + f.y(0) + "px";
      slots.forEach(function (s, i) {
        var zero = f.y(0);
        if (s.up > 0) svg("path", { d: column(x(i) - w / 2, w, zero, Math.min(f.y(s.up), zero - 1), 4), "class": "fill " + o.series[0].cls }, g);
        if (s.down > 0) svg("path", { d: column(x(i) - w / 2, w, zero + 1, Math.max(f.y(-s.down), zero + 2), 4), "class": "fill " + o.series[1].cls }, g);
      });
      ticks(f, slots, x);
      explore(f, slots, x, pitch, o);
      box.appendChild(f.root);
      enter = false;
    });
  }

  // series: { name, cls, values }, a value can be null before anything was known
  function lines(box, slots, series, o) {
    mount(box, function (width) {
      box.replaceChildren();
      if (series.length > 1) legend(box, series);
      var high = -Infinity, low = Infinity;
      series.forEach(function (s) { s.values.forEach(function (v) { if (v !== null) { high = Math.max(high, v); low = Math.min(low, v); } }); });
      if (high === -Infinity) { high = 1; low = 0; }
      if (low > 0 && (o.zero || low < high * 0.5)) low = 0;
      if (high === low) { high = high * 1.1 || 1; low = low > 0 ? low * 0.9 : low; }
      var f = frame(box, width, o.height, low, high, o);
      var span = f.plot.right - f.plot.left - 12;
      var x = function (i) { return f.plot.left + 6 + (slots.length > 1 ? span * i / (slots.length - 1) : span / 2); };
      series.forEach(function (s) {
        var d = "", first = null, last = null, points = 0;
        s.values.forEach(function (v, i) {
          if (v === null) return;
          d += (first === null ? "M" : "L") + x(i).toFixed(1) + " " + f.y(v).toFixed(1);
          if (first === null) first = i;
          last = i; points++;
        });
        if (!points) return;
        if (series.length === 1 && points > 1 && low === 0) svg("path", { d: d + "L" + x(last) + " " + f.plot.bottom + "L" + x(first) + " " + f.plot.bottom + "Z", "class": "area " + s.cls }, f.root);
        svg("path", { d: d, "class": "line " + s.cls }, f.root);
        svg("circle", { cx: x(last), cy: f.y(s.values[last]), r: 4, "class": "dot-end " + s.cls }, f.root);
      });
      ticks(f, slots, x);
      o.dots = series;
      explore(f, slots, x, 1, o);
      box.appendChild(f.root);
    });
  }

  function spark(values, cls) {
    var known = values.filter(function (v) { return v !== null; });
    var root = svg("svg", { "class": "spark", viewBox: "0 0 100 28", preserveAspectRatio: "none", "aria-hidden": "true" });
    if (known.length < 2) return root;
    var high = Math.max.apply(null, known), low = Math.min.apply(null, known.concat(cls === "flat" ? [] : [0]));
    if (high === low) high = low + 1;
    var d = "";
    values.forEach(function (v, i) {
      if (v === null) return;
      d += (d ? "L" : "M") + (i / (values.length - 1) * 100).toFixed(2) + " " + (26 - (v - low) / (high - low) * 24).toFixed(2);
    });
    svg("path", { d: d, "class": "spark-line", "vector-effect": "non-scaling-stroke" }, root);
    return root;
  }

  // list: { name, value, note, title, lines, foot, open, on }
  function bars(box, list, o) {
    var SHOWN = o.shown || 8;
    var most = list.reduce(function (m, x) { return Math.max(m, Math.abs(x.value)); }, 0) || 1;
    var all = false;
    var rows = el("div", "bars");
    function row(x) {
      var b = el(x.open ? "button" : "div", "bar" + (x.on ? " on" : ""));
      if (x.open) { b.type = "button"; b.addEventListener("click", function () { hideTip(); x.open(); }); }
      b.appendChild(el("span", "bar-name", x.name));
      b.appendChild(el("span", "bar-value", short(x.value)));
      b.appendChild(el("span", "bar-note", x.note));
      var track = el("span", "bar-track"), fill = el("i", "bar-fill " + o.cls);
      fill.style.width = Math.max(0.6, Math.abs(x.value) / most * 100) + "%";
      track.appendChild(fill);
      b.appendChild(track);
      hint(b, x.title || x.name, x.lines, x.open ? x.foot : "");
      return b;
    }
    function fill(n) { rows.replaceChildren(); list.slice(0, n).forEach(function (x) { rows.appendChild(row(x)); }); }
    box.replaceChildren(rows);
    fill(SHOWN);
    if (list.length > SHOWN) {
      var more = el("button", "fact-more", list.length - SHOWN + " more");
      more.type = "button";
      more.addEventListener("click", function () {
        all = !all;
        fill(all ? list.length : SHOWN);
        more.textContent = all ? "Fewer" : list.length - SHOWN + " more";
      });
      box.appendChild(more);
    }
  }

  // cells: { row, col, value, title, lines }, darker or brighter is more
  function heat(box, names, cells, o) {
    var most = cells.reduce(function (m, c) { return Math.max(m, c.value); }, 0) || 1;
    var by = {};
    cells.forEach(function (c) { by[c.row + ":" + c.col] = c; });
    var grid = el("div", "heat");
    grid.setAttribute("role", "img");
    grid.setAttribute("aria-label", o.label);
    names.forEach(function (name, r) {
      grid.appendChild(el("span", "heat-name", name));
      for (var h = 0; h < 24; h++) {
        var c = by[r + ":" + h], cell = el("i", "cell");
        var level = c && c.value > 0 ? Math.max(1, Math.ceil(Math.sqrt(c.value / most) * 7)) : 0;
        cell.classList.add("h" + level);
        var said = o.say(r, h, c);
        hint(cell, said[0], said[1]);
        grid.appendChild(cell);
      }
    });
    grid.appendChild(el("span"));
    for (var i = 0; i < 24; i += 3) grid.appendChild(el("span", "heat-hour", (i < 10 ? "0" : "") + i));
    box.replaceChildren(grid);
    var scale = el("div", "heat-scale");
    scale.appendChild(el("span", null, "Less"));
    for (var l = 0; l <= 7; l++) scale.appendChild(el("i", "cell h" + l));
    scale.appendChild(el("span", null, "More"));
    box.appendChild(scale);
  }

  window.RavenCharts = { el: el, full: full, short: short, signed: signed, columns: columns, lines: lines, spark: spark, bars: bars, heat: heat, hint: hint, hide: hideTip };
})();
