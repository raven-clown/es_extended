(function () {
  "use strict";

  var C = window.RavenCharts, el = C.el, full = C.full, short = C.short, signed = C.signed;
  var $ = function (id) { return document.getElementById(id); };
  var app, M, S, data, ask = 0, asked = "", still = false, timer;

  var KINDS = [["money", "Money"], ["item", "Items"], ["weapon", "Weapons"]];
  var RANGES = [["today", "Today"], ["yesterday", "Yesterday"], ["7", "7 days"], ["30", "30 days"], ["90", "90 days"], ["all", "All"]];
  var ACCOUNTS = { money: "Cash", bank: "Bank", black_money: "Black money" };
  var COLORS = { bank: "c-2", money: "c-3", black_money: "c-4" };
  var WEEK = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
  var MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
  var THINGS = { money: "account", item: "item", weapon: "weapon" };
  var LONG_RANGE = 120;
  var picks = { people: "made", things: "made", week: "made", table: "pairs" };
  var known = { things: {}, scripts: {} };
  // The first day with a record, for each kind
  var firsts = {};

  function list(x) { return Array.isArray(x) ? x : []; }
  function pad(n) { return n < 10 ? "0" + n : "" + n; }

  // Days and hours are numbers on the clock of the server, so they are read as if they were UTC
  function date(day) { return new Date(day * 864e5); }
  function iso(day) { return date(day).toISOString().slice(0, 10); }
  function dayOf(text) { return /^\d{4}-\d\d-\d\d$/.test(text || "") ? Math.floor(Date.parse(text) / 864e5) : null; }
  function dayShort(day) { var d = date(day); return d.getUTCDate() + " " + MONTHS[d.getUTCMonth()]; }
  function dayLong(day) { var d = date(day); return WEEK[(d.getUTCDay() + 6) % 7] + " " + dayShort(day) + " " + d.getUTCFullYear(); }
  function clock(time) { var h = time + M.offset; return dayShort(Math.floor(h / 86400)) + " " + pad(Math.floor(h / 3600) % 24) + ":" + pad(Math.floor(h / 60) % 60); }
  function epoch(hour) { return hour * 3600 - M.offset; }
  function zone() { var h = M.offset / 3600; return "UTC" + (h < 0 ? "-" : "+") + Math.floor(Math.abs(h)) + (h % 1 ? ":" + pad(Math.round(Math.abs(h) % 1 * 60)) : ""); }

  function stores() { return S.kind === "money" ? "vaults, trunks and bank accounts" : "vaults and trunks"; }
  function nameOf(name) { return S.kind === "money" ? ACCOUNTS[name] || name.replace(/_/g, " ") : name; }

  function read(at) {
    var kind = at.get("economy");
    return {
      kind: THINGS[kind] ? kind : "money",
      range: at.get("range") || (at.get("from") ? "" : String(M.days)),
      from: dayOf(at.get("from")), to: dayOf(at.get("to")),
      name: at.get("thing") || "", resource: at.get("script") || "", player: at.get("who") || "",
    };
  }

  function address(s) {
    var p = new URLSearchParams({ economy: s.kind });
    if (s.range) p.set("range", s.range);
    else { p.set("from", iso(s.from)); p.set("to", iso(s.to)); }
    if (s.name) p.set("thing", s.name);
    if (s.resource) p.set("script", s.resource);
    if (s.player) p.set("who", s.player);
    return p.toString();
  }

  function span(s) {
    var today = M.today;
    if (s.range === "today") return [today, today];
    if (s.range === "yesterday") return [today - 1, today - 1];
    if (s.range === "all") return [Math.max(firsts[s.kind] || 0, today - M.maxDays + 1), today];
    if (s.range) return [today - Math.max(1, Math.min(M.maxDays, Number(s.range) || M.days)) + 1, today];
    var to = Math.min(s.to === null ? today : s.to, today), from = s.from === null ? to : s.from;
    return from <= to ? [from, to] : [to, from];
  }

  function change(more) {
    var next = {};
    Object.keys(S).forEach(function (k) { next[k] = S[k]; });
    Object.keys(more).forEach(function (k) { next[k] = more[k]; });
    app.go(address(next));
    if ($("e-filters").getBoundingClientRect().top < 0) window.scrollTo({ top: 0, behavior: matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth" });
  }

  function query(s, more) {
    var r = span(s), p = new URLSearchParams({ kind: s.kind, from: r[0], to: r[1] });
    if (s.name) p.set("name", s.name);
    if (s.resource) p.set("resource", s.resource);
    if (s.player) p.set("player", s.player);
    Object.keys(more || {}).forEach(function (k) { p.set(k, more[k]); });
    return p.toString();
  }

  function pressed(box, value) {
    Array.prototype.forEach.call(box.children, function (b) {
      var on = b.getAttribute("data-value") === value;
      b.setAttribute(b.hasAttribute("aria-pressed") ? "aria-pressed" : "aria-selected", on ? "true" : "false");
    });
  }

  function controls() {
    var r = span(S);
    pressed($("e-kinds"), S.kind);
    pressed($("e-ranges"), S.range);
    $("e-from").value = iso(r[0]);
    $("e-to").value = iso(r[1]);
    $("e-from").max = $("e-to").max = iso(M.today);
    $("e-player").value = S.player;
    $("e-script").value = S.resource;
    $("e-thing").value = S.name;
    $("e-thing").placeholder = S.kind === "money" ? "Account, e.g. bank" : S.kind === "item" ? "Item name" : "Weapon name";
    $("e-clear").hidden = !(S.player || S.resource || S.name);
    options("e-things", known.things[S.kind]);
    options("e-scripts", known.scripts);
  }

  function options(id, names) {
    var box = $(id), all = Object.keys(names || {}).sort();
    if (box.childElementCount === all.length && box.getAttribute("data-kind") === S.kind) return;
    box.setAttribute("data-kind", S.kind);
    box.replaceChildren();
    all.forEach(function (n) { box.appendChild(new Option(n)); });
  }

  // Every hour or day of the range, also the ones in which nothing happened. More than LONG_RANGE days become weeks
  function buckets(d) {
    var hours = d.step === "hour", out = [], at = {};
    var from = d.from, week = !hours && d.to - d.from + 1 > LONG_RANGE;
    if (S && S.range === "all" && d.first) from = Math.max(from, d.first);
    function add(slot, first, last) {
      var b = { slot: slot, from: first, to: last, v: [0, 0, 0, 0, 0, 0], late: false };
      if (hours) {
        var h = slot % 24;
        b.hour = h; b.strong = h === 0;
        b.axis = h ? pad(h) + ":00" : dayShort(Math.floor(slot / 24));
        b.title = dayLong(Math.floor(slot / 24)) + ", " + pad(h) + ":00 to " + pad((h + 1) % 24) + ":00";
        b.foot = "Click for the records of this hour";
        b.late = epoch(slot) > Date.now() / 1000;
      } else {
        b.axis = dayShort(first);
        b.title = week ? dayLong(first) + " to " + dayLong(last) : dayLong(slot);
        b.foot = week ? "Click for this week" : d.from === d.to ? "Click for the records of this day" : "Click for this day";
      }
      out.push(b);
      return b;
    }
    if (hours) for (var h = from * 24; h <= d.to * 24 + 23; h++) at[h] = add(h, h, h);
    else if (!week) for (var day = from; day <= d.to; day++) at[day] = add(day, day, day);
    else {
      var b;
      for (var w = from; w <= d.to; w++) {
        if (!b || (w + 3) % 7 === 0) b = add(w, w, Math.min(d.to, w + 6 - (w + 3) % 7));
        at[w] = b;
      }
    }
    list(d.series).forEach(function (s) {
      var to = at[s[0]];
      if (to) for (var i = 0; i < 6; i++) to.v[i] += s[i + 1];
    });
    out.at = at;
    return out;
  }

  function flowLines(v) {
    var out = [["+" + full(v[0]), "came in", "c-in"], ["-" + full(v[1]), "went out", "c-out"], [(v[0] > v[1] ? "+" : "") + full(v[0] - v[1]), "difference"]];
    if (v[2] || v[3]) out.push(v[2] === v[3] || !S.player ? [full(v[2]), "between players"] : [signed(v[2] - v[3]), "with other players"]);
    if (v[5]) out.push([full(v[5]), "put into " + stores()]);
    if (v[4]) out.push([full(v[4]), "taken out of them"]);
    return out;
  }

  function heldSeries(d, slots) {
    var h = d.held || {}, names = list(h.names), rows = list(h.rows);
    if (!names.length || !rows.length) return [];
    return names.map(function (name, n) {
      var values = slots.map(function () { return null; });
      var index = new Map();
      slots.forEach(function (s, i) { index.set(s, i); });
      rows.forEach(function (r) { var i = index.get(slots.at[r[0]]); if (i !== undefined) values[i] = r[n + 1]; });
      var last = values.reduce(function (m, v, i) { return v === null ? m : i; }, -1), before = null;
      for (var i = 0; i <= last; i++) { if (values[i] === null) values[i] = before; else before = values[i]; }
      return { name: nameOf(name), cls: names.length === 1 ? "c-one" : COLORS[name] || "c-4", values: values };
    });
  }

  function drawHeld(box, slots, series, o) {
    var marks = slots.map(function (s, i) {
      var sum = 0, any = false;
      var lines = series.map(function (x) { var v = x.values[i]; if (v !== null) { sum += v; any = true; } return [v === null ? "?" : full(v), x.name, x.cls]; });
      if (series.length > 1) lines.unshift([any ? full(sum) : "?", "together"]);
      return { axis: s.axis, strong: s.strong, hour: s.hour, title: s.title, lines: lines };
    });
    C.lines(box, marks, series, { height: o.height, label: o.label });
  }

  function card(title, note, cls) {
    var c = el("section", "card" + (cls ? " " + cls : ""));
    var head = el("header", "card-head"), words = el("div");
    words.appendChild(el("h4", null, title));
    if (note) words.appendChild(el("p", null, note));
    head.appendChild(words);
    c.appendChild(head);
    var body = el("div", "card-body");
    c.appendChild(body);
    return { box: c, head: head, body: body };
  }

  function picker(c, key, choices, draw) {
    var box = el("div", "pick");
    choices.forEach(function (x) {
      var b = el("button", null, x[1]);
      b.type = "button";
      b.setAttribute("data-value", x[0]);
      b.setAttribute("aria-pressed", "false");
      b.addEventListener("click", function () { picks[key] = x[0]; pressed(box, x[0]); draw(); });
      box.appendChild(b);
    });
    if (!choices.some(function (x) { return x[0] === picks[key]; })) picks[key] = choices[0][0];
    pressed(box, picks[key]);
    c.head.appendChild(box);
    draw();
  }

  function empty(box, text) { box.replaceChildren(el("p", "card-empty", text)); }

  function ranking(box, rows, measure, o) {
    var used = rows.filter(function (r) { return r[measure] > 0; }).sort(function (a, b) { return b[measure] - a[measure]; });
    if (!used.length) { empty(box, o.none || "Nothing in this time."); return; }
    var sum = o.sum || used.reduce(function (n, r) { return n + r[measure]; }, 0);
    C.bars(box, used.map(function (r) {
      var share = r[measure] / sum * 100, name = o.name(r);
      return {
        name: name, value: r[measure], note: o.plain ? "" : (share >= 9.95 ? share.toFixed(0) : share.toFixed(1)) + "%",
        title: name, lines: o.lines ? o.lines(r) : flowLines([r.made, r.used, r.got, r.gave, r.took, r.put]),
        foot: o.foot ? o.foot(r) : "", open: o.open && function () { o.open(r); }, on: o.on && o.on(r),
      };
    }), { cls: o.cls });
  }

  function scripts(d, measure, title, note, cls) {
    var c = card(title, note);
    ranking(c.body, list(d.scripts), measure, {
      cls: cls, sum: d.total[measure], name: function (r) { return r.resource; },
      open: function (r) { change({ resource: r.resource === S.resource ? "" : r.resource }); },
      foot: function () { return "Click to see only this script"; },
    });
    return c.box;
  }

  function things(d, measure, title, note, cls) {
    var c = card(title, note);
    ranking(c.body, list(d.names), measure, thing(cls, d.total[measure]));
    return c.box;
  }

  function thing(cls, sum) {
    return {
      cls: cls, sum: sum, name: function (r) { return nameOf(r.name); },
      on: function (r) { return r.name === S.name; },
      open: function (r) { change({ name: r.name === S.name ? "" : r.name }); },
      foot: function (r) { return r.name === S.name ? "Click to see all again" : "Click to see only this"; },
    };
  }

  var WORDS = {
    money: { one: "account", many: "Accounts", what: "money" },
    item: { one: "item", many: "Items", what: "items" },
    weapon: { one: "weapon", many: "Weapons", what: "weapons" },
  };

  function thingsCard(d) {
    var w = WORDS[S.kind], c = card(w.many, S.kind === "money" ? "Which wallet it was" : "The ones that moved the most");
    var choices = [["made", "In"], ["used", "Out"]];
    if (list(d.names).some(function (r) { return r.held > 0; })) choices.push(["held", "In the city"]);
    picker(c, "things", choices, function () {
      var by = picks.things, o = thing(by === "used" ? "c-out" : by === "made" ? "c-in" : "c-one", by === "held" ? d.now && d.now.amount : d.total[by]);
      ranking(c.body, list(d.names), by, o);
    });
    return c.box;
  }

  function placesCard(d) {
    var c = card("Where it is now", "Counted " + clock(d.now.time));
    var sum = d.now.amount || 1;
    if (!list(d.now.places).length) { empty(c.body, "Nobody has any."); return c.box; }
    C.bars(c.body, list(d.now.places).map(function (p) {
      return {
        name: p.place.charAt(0).toUpperCase() + p.place.slice(1), value: p.amount, note: (p.amount / sum * 100).toFixed(0) + "%",
        lines: [[full(p.amount), "in all"], [full(p.holders), p.place + " have some"]],
      };
    }), { cls: "c-one" });
    return c.box;
  }

  function flowsCard(d) {
    var t = d.total, c = card("How it moved", "Every way in and out");
    var ways = [
      ["From scripts", t.made, "c-in"], ["To scripts", t.used, "c-out"],
      [S.player ? "From other players" : "Between players", t.got, "c-in"], S.player ? ["To other players", t.gave, "c-out"] : null,
      ["Out of " + stores(), t.took, "c-in"], ["Into " + stores(), t.put, "c-out"],
    ].filter(function (x) { return x && x[1] > 0; });
    if (!ways.length) { empty(c.body, "Nothing in this time."); return c.box; }
    ["c-in", "c-out"].forEach(function (cls) {
      var part = ways.filter(function (x) { return x[2] === cls; }), box = el("div");
      if (!part.length) return;
      c.body.appendChild(box);
      var sum = part.reduce(function (n, x) { return n + x[1]; }, 0);
      C.bars(box, part.map(function (x) { return { name: x[0], value: x[1], note: (x[1] / sum * 100).toFixed(0) + "%", lines: [[full(x[1]), x[0].toLowerCase()]] }; }), { cls: cls });
    });
    return c.box;
  }

  function peopleCard() {
    var c = card("Players", "Who moved the most"), round = 0;
    picker(c, "people", [["made", "In"], ["used", "Out"], ["got", "Got"], ["gave", "Gave"]], function () {
      var by = picks.people, mine = ++round;
      c.body.classList.add("list", "waiting");
      app.api("api/economy/people?" + query(S, { by: by })).then(function (got) {
        if (mine !== round) return;
        c.body.classList.remove("waiting");
        c.people = list(got.rows);
        // Players are kept for a shorter time than the city, so the list can cover less than the charts
        c.head.querySelector("p").textContent = got.kept ? "Kept since " + dayLong(got.kept) : "Who moved the most";
        ranking(c.body, c.people, by, {
          plain: got.kept,
          cls: by === "made" || by === "got" ? "c-in" : "c-out", sum: data && data.total[by],
          name: function (r) { return r.char || r.identifier; },
          open: function (r) { change({ player: r.identifier }); },
          foot: function () { return "Click for the charts of this player"; },
        });
      }).catch(function () { if (mine === round) empty(c.body, "Could not be loaded."); });
    });
    return c.box;
  }

  function holdersCard(d) {
    var c = card(S.kind === "money" && !S.name ? "Richest" : "Who has the most", "Counted " + clock(d.now.time));
    var top = list(d.now.top);
    if (!top.length) { empty(c.body, "Nobody has any."); return c.box; }
    C.bars(c.body, top.map(function (h) {
      var player = h.place === "players", opens = player || app.history(), key = /^account:/.test(h.key) ? app.refText(h.key) : h.key.replace(/^raven_/, "");
      return {
        name: !h.char ? key : player ? h.char : h.char + ", " + h.place.replace(/s$/, ""), value: h.amount,
        note: (h.amount / d.now.amount * 100).toFixed(1) + "%", lines: [[full(h.amount), "now"]].concat(player ? [] : [["", key]]),
        foot: player ? "Click for the charts of this player" : opens ? "Click for everything around it" : "",
        open: opens && function () { if (player) change({ player: h.key }); else app.openLink(h.key); },
      };
    }), { cls: "c-one" });
    return c.box;
  }

  function weekCard(d, wide) {
    var c = card("Busiest times", "What an hour of the week sees on average", wide ? "wide" : "");
    var rows = list(d.week);
    if (!rows.length) { empty(c.body, "No hours are kept for this time."); return c.box; }
    picker(c, "week", [["made", "In"], ["used", "Out"]], function () {
      var at = picks.week === "made" ? 2 : 3;
      C.heat(c.body, WEEK, rows.map(function (r) { return { row: r[0], col: r[1], value: r[at], all: r }; }), {
        label: "Average per hour of the week",
        say: function (r, h, cell) {
          var x = cell ? cell.all : [0, 0, 0, 0];
          return [WEEK[r] + " " + pad(h) + ":00 to " + pad((h + 1) % 24) + ":00", [["+" + short(x[2]), "came in on average", "c-in"], ["-" + short(x[3]), "went out on average", "c-out"]]];
        },
      });
    });
    return c.box;
  }

  function versus(value, before) {
    if (!data.before) return null;
    if (!before) return value ? "none before" : "same as before";
    var p = (value - before) / Math.abs(before) * 100;
    return (p > 0 ? "+" : "") + (Math.abs(p) >= 1000 ? short(p) : p.toFixed(Math.abs(p) < 10 ? 1 : 0)) + "% on before";
  }

  function tiles(d, slots, held) {
    var t = d.total, b = d.before || {}, box = el("div", "tiles");
    var open = slots.filter(function (s) { return !s.late; });
    function of(fn) { return open.map(function (s) { return fn(s.v); }); }
    function tile(title, cls, value, note, about, values, flat) {
      var c = el("section", "tile"), h = el("h4");
      if (cls) h.appendChild(el("i", "key " + cls));
      h.appendChild(document.createTextNode(title));
      c.appendChild(h);
      var v = el("div", "tile-value", value === null ? "?" : typeof value === "string" ? value : short(value));
      if (typeof value === "number") v.title = full(value);
      c.appendChild(v);
      c.appendChild(el("div", "tile-note", note || about));
      c.title = about;
      c.appendChild(C.spark(values, flat));
      box.appendChild(c);
    }
    var had = open.map(function (s, i) {
      return held.reduce(function (n, x) { var v = x.values[i]; return v === null || v === undefined ? n : (n || 0) + v; }, null);
    });
    var latest = had.reduce(function (m, v) { return v === null ? m : v; }, null);
    if (S.player) tile("Had at the end", null, latest, latest === null ? "pick one " + WORDS[S.kind].one : dayShort(d.to), "What the last record says they had", had, "flat");
    else if (d.now) tile("In the city now", null, d.now.amount, list(d.now.places).map(function (p) { return short(p.holders) + " " + p.place; }).join(", "), "Everything players, " + stores() + " have, counted " + clock(d.now.time), had, "flat");
    else tile("Records", null, t.n, versus(t.n, b.n), "How often something moved", []);
    var scripted = S.resource ? "this script" : "scripts";
    tile("Came in", "c-in", t.made, versus(t.made, b.made), "Given out by " + scripted, of(function (v) { return v[0]; }));
    tile("Went out", "c-out", t.used, versus(t.used, b.used), "Taken by " + scripted + ": sold, paid, used or thrown away", of(function (v) { return v[1]; }));
    tile("Difference", null, signed(t.made - t.used), d.before ? "before " + signed(b.made - b.used) : "came in less went out", "What came in less what went out: " + full(t.made - t.used), of(function (v) { return v[0] - v[1]; }));
    if (S.player) tile("From players", null, t.got, "gave " + short(t.gave), "Handed over by other players, and what they gave away", of(function (v) { return v[2]; }));
    else tile("Between players", null, t.got, versus(t.got, b.got), "Handed from one player to another, it stays in the city", of(function (v) { return v[2]; }));
    tile(S.kind === "money" ? "Put away" : "Into vaults", null, t.put, "took out " + short(t.took), "Put into " + stores() + ", and taken out of them", of(function (v) { return v[5]; }));
    return box;
  }

  function behind(d) { return Date.now() / 1000 - d.upto > 600; }

  function about(d) {
    var box = $("e-about"), who = list(d.player);
    box.replaceChildren();
    box.appendChild(el("b", null, d.from === d.to ? dayLong(d.from) : dayLong(d.from) + " to " + dayLong(d.to)));
    if (d.kept) box.appendChild(el("span", "late", "The numbers of players are kept since " + dayLong(d.kept)));
    if (d.first && d.first > d.from && S.range !== "all") box.appendChild(el("span", "muted", "The records start on " + dayLong(d.first)));
    var nobody = who.length === 1 && !who[0].char && !d.total.n;
    if (nobody) box.appendChild(el("span", "late", "Nothing is known of " + who[0].identifier + " in this time"));
    else if (who.length) {
      var names = who.map(function (p) { return p.char || p.identifier; });
      box.appendChild(el("b", null, names.slice(0, 3).join(", ") + (names.length > 3 ? " and " + (names.length - 3) + " more" : "")));
    }
    if (d.before) {
      var n = d.to - d.from + 1;
      box.appendChild(el("span", "muted", "Before is " + (n === 1 ? dayLong(d.from - 1) : dayShort(d.from - n) + " to " + dayShort(d.from - 1)) + (d.to === d.today && !d.before.whole ? ", up to the same time" : "")));
    }
    var late = behind(d);
    box.appendChild(el("span", late ? "late" : "muted", (late ? "Still adding up older records, done until " : "Added up until ") + clock(d.upto) + ", server time " + zone()));
    if (who.length && !nobody && app.history()) {
      var b = el("button", "btn jump", "Everything they did");
      b.type = "button";
      b.addEventListener("click", function () { app.openPlayer(who[0].identifier); });
      box.appendChild(b);
    }
  }

  var COLUMNS = [["made", "Came in"], ["used", "Went out"], ["net", "Difference"], ["got", "Got from players"], ["gave", "Gave to players"], ["took", "Taken out"], ["put", "Put away"], ["n", "Records"]];

  function tableCard(d, slots) {
    var c = card("All numbers", "Everything the charts show, sorted by any column", "full");
    var tools = el("div", "eco-tools"), sort = { key: "", down: true }, now;
    c.head.appendChild(tools);
    var sets = {
      pairs: { words: [["resource", "Script"], ["name", WORDS[S.kind].one.charAt(0).toUpperCase() + WORDS[S.kind].one.slice(1)]], sort: "made",
        rows: list(d.pairs).slice(), cut: d.count.pairs - list(d.pairs).length },
      time: { words: [["title", d.step === "hour" ? "Hour" : "Day"]], sort: "title", rows: slots.filter(function (s) { return !s.late; }).map(function (s) {
        return { title: s.title, order: s.slot, made: s.v[0], used: s.v[1], got: s.v[2], gave: s.v[3], took: s.v[4], put: s.v[5], slot: s };
      }) },
    };
    function draw() {
      now = sets[picks.table];
      var key = sort.key || now.sort;
      var columns = COLUMNS.filter(function (x) { return x[0] !== "n" || picks.table === "pairs"; });
      now.rows.forEach(function (r) { r.net = r.made - r.used; });
      now.rows.sort(function (a, b) {
        var x = key === "title" ? a.order : a[key], y = key === "title" ? b.order : b[key];
        return (x < y ? 1 : x > y ? -1 : 0) * (sort.down ? 1 : -1);
      });
      var table = el("table", "eco-table"), head = el("tr"), body = el("tbody");
      now.words.concat(columns).forEach(function (x, i) {
        var th = el("th", i < now.words.length ? "words" : null), b = el("button", null, x[1]);
        b.type = "button";
        if (x[0] === key) th.setAttribute("aria-sort", sort.down ? "descending" : "ascending");
        b.addEventListener("click", function () { sort = { key: x[0], down: x[0] === key ? !sort.down : i >= now.words.length || x[0] === "title" }; draw(); });
        th.appendChild(b);
        head.appendChild(th);
      });
      var top = el("thead");
      top.appendChild(head);
      table.appendChild(top);
      now.rows.slice(0, 100).forEach(function (r) {
        var tr = el("tr");
        now.words.forEach(function (x) {
          var td = el("td", "words"), b = el("button", null, x[0] === "name" ? nameOf(r.name) : r[x[0]]);
          b.type = "button";
          b.addEventListener("click", function () { if (r.slot) open(r.slot); else if (x[0] === "name") change({ name: r.name }); else change({ resource: r.resource }); });
          td.appendChild(b);
          tr.appendChild(td);
        });
        columns.forEach(function (x) { tr.appendChild(el("td", r[x[0]] ? null : "none", r[x[0]] ? full(r[x[0]]) : "0")); });
        body.appendChild(tr);
      });
      table.appendChild(body);
      var wrap = el("div", "eco-scroll");
      wrap.appendChild(table);
      c.body.replaceChildren(wrap);
      var more = now.rows.length - 100;
      if (!now.rows.length) empty(c.body, "Nothing in this time.");
      else if (more > 0 || now.cut > 0) c.body.appendChild(el("p", "muted", (more > 0 ? more + " more lines are in the file. " : "") + (now.cut > 0 ? now.cut + " small lines are left out." : "")));
    }
    picker(c, "table", [["pairs", "By script"], ["time", "By time"]], function () { sort = { key: "", down: true }; draw(); });
    var save = el("button", "btn", "Save as file"), records = el("button", "btn", "Records");
    save.type = records.type = "button";
    save.addEventListener("click", function () {
      var columns = COLUMNS.filter(function (x) { return x[0] !== "n" || picks.table === "pairs"; });
      app.save("economy-" + S.kind + "-" + iso(d.from) + "-" + iso(d.to), [now.words.concat(columns).map(function (x) { return x[1]; })].concat(now.rows.map(function (r) {
        return now.words.concat(columns).map(function (x) { return r[x[0]]; });
      })));
    });
    records.title = "The single records behind these numbers";
    records.addEventListener("click", function () { recordsOf(epoch(d.from * 24), epoch(d.to * 24 + 24)); });
    tools.appendChild(c.head.querySelector(".pick"));
    tools.appendChild(records);
    tools.appendChild(save);
    return c.box;
  }

  function recordsOf(from, to) {
    app.showItems({ kind: THINGS[S.kind], item: S.name, resource: S.resource, player: S.player, from: from, to: to });
  }

  function open(slot) {
    if (data.step === "hour") recordsOf(epoch(slot.slot), epoch(slot.slot + 1));
    else if (slot.from === data.from && slot.to === data.to) recordsOf(epoch(slot.from * 24), epoch(slot.to * 24 + 24));
    else change({ range: "", from: slot.from, to: slot.to });
  }

  function timeChart(box, slots, o) {
    slots.forEach(function (s) { s.up = s.v[0]; s.down = s.v[1]; s.lines = flowLines(s.v); });
    if (!slots.some(function (s) { return s.up || s.down; })) { empty(box, "Nothing came in or went out in this time."); return; }
    C.columns(box, slots, {
      height: o.height, still: o.still, open: o.open, label: "What came in and went out over time",
      series: [{ name: "Came in", cls: "c-in" }, { name: "Went out", cls: "c-out" }],
    });
  }

  function render(d) {
    var body = $("e-body"), slots = buckets(d), held = heldSeries(d, slots);
    about(d);
    var out = [tiles(d, slots, held)];
    var first = el("div", "cards"), second = el("div", "cards"), third = el("div", "cards"), last = el("div", "cards");

    var per = d.step === "hour" ? "per hour" : slots.length && slots[0].to > slots[0].from ? "per week" : "per day";
    var time = card("In and out over time", (d.step === "hour" ? "Per hour, click a bar for its records" : per === "per week" ? "Per week, click a bar to open it" : d.from === d.to ? "The hours of this day are not kept any more" : "Per day, click a bar to open that day"), held.length ? "wide" : "full");
    first.appendChild(time.box);
    var had;
    if (held.length) {
      had = card(S.player ? "What they had" : S.kind === "money" && !S.name ? "Money in the city" : "In the city", S.player ? "From the records of the player" : "Players, " + stores() + " together");
      first.appendChild(had.box);
    }

    if (S.resource && !S.name) {
      second.appendChild(things(d, "made", "What it gives", S.resource, "c-in"));
      second.appendChild(things(d, "used", "What it takes", S.resource, "c-out"));
    } else {
      second.appendChild(scripts(d, "made", "Where it comes from", "Scripts that gave the most", "c-in"));
      second.appendChild(scripts(d, "used", "Where it goes", "Scripts that took the most", "c-out"));
    }
    second.appendChild(S.name && d.now ? placesCard(d) : S.name || S.resource ? flowsCard(d) : thingsCard(d));

    if (S.player) { if (!S.name && !S.resource) third.appendChild(flowsCard(d)); }
    else third.appendChild(peopleCard());
    if (d.now && (S.name || S.kind === "money")) third.appendChild(holdersCard(d));
    third.appendChild(weekCard(d, third.childElementCount === 1));
    last.appendChild(tableCard(d, slots));

    body.replaceChildren.apply(body, out.concat([first, second, third, last]));
    timeChart(time.body, slots, { height: 262, still: still, open: open });
    if (had && !S.player && held.every(function (x) { return x.values.filter(function (v) { return v !== null; }).length < 2; })) {
      empty(had.body, "Counted " + (d.now ? clock(d.now.time) : "once") + " so far. The line grows with every count.");
    } else if (had) drawHeld(had.body, slots, held, { height: 262, label: "Amount over time" });
    still = true;
  }

  function remember(d) {
    var names = known.things[S.kind] = known.things[S.kind] || {};
    list(d.names).forEach(function (r) { names[r.name] = true; });
    list(d.scripts).forEach(function (r) { known.scripts[r.resource] = true; });
  }

  function load() {
    var mine = ++ask;
    clearTimeout(timer);
    asked = address(S);
    controls();
    $("e-body").classList.add("waiting");
    C.hide();
    app.api("api/economy?" + query(S)).then(function (d) {
      if (mine !== ask) return;
      var late = S.range && M.today !== d.today || S.range === "all" && d.first && firsts[S.kind] !== d.first;
      M.today = d.today; M.offset = d.offset;
      if (d.first) firsts[S.kind] = d.first;
      if (late) { load(); return; }
      data = d;
      remember(d);
      controls();
      render(d);
      $("e-body").classList.remove("waiting");
      if (behind(d)) timer = setTimeout(function () { if (!document.hidden && !$("economy-view").hidden) load(); else asked = ""; }, 21000);
    }).catch(function (e) {
      if (mine !== ask) return;
      asked = "";
      $("e-body").classList.remove("waiting");
      if (e.message.indexOf("HTTP") === 0) app.toast("Could not load the numbers");
      else if (e.message !== "unauthorized" && e.message !== "blocked" && e.message !== "closed") { app.toast("Could not draw the charts"); throw e; }
    });
  }

  function choose(id, choices, fn) {
    var box = $(id);
    choices.forEach(function (x) {
      var b = el("button", "kind", x[1]);
      b.type = "button";
      b.setAttribute("role", "tab");
      b.setAttribute("aria-selected", "false");
      b.setAttribute("data-value", x[0]);
      b.addEventListener("click", function () { fn(x[0]); });
      box.appendChild(b);
    });
  }

  function apply() {
    var next = { player: $("e-player").value.trim(), resource: $("e-script").value.trim(), name: $("e-thing").value.trim() };
    if (next.player !== S.player || next.resource !== S.resource || next.name !== S.name) change(next);
  }

  function dates() {
    var from = dayOf($("e-from").value), to = dayOf($("e-to").value);
    if (from !== null && to !== null) change({ range: "", from: Math.min(from, to), to: Math.max(from, to) });
  }

  window.RavenEconomy = {
    // meta of the page when the view is on
    start: function (page, meta) {
      app = page;
      var fresh = !M;
      M = meta;
      if (!fresh) return;
      S = read(new URLSearchParams());
      choose("e-kinds", KINDS, function (v) { change({ kind: v, name: "" }); });
      choose("e-ranges", RANGES.filter(function (x) { return !(Number(x[0]) > M.maxDays); }), function (v) { change({ range: v }); });
      $("e-filters").addEventListener("submit", function (e) { e.preventDefault(); apply(); });
      ["e-player", "e-script", "e-thing"].forEach(function (id) { $(id).addEventListener("change", apply); });
      ["e-from", "e-to"].forEach(function (id) { $(id).addEventListener("change", dates); });
      $("e-clear").addEventListener("click", function () { change({ player: "", resource: "", name: "" }); });
    },
    route: function (at) { S = read(at); load(); },
    show: function () { if (asked !== address(S)) load(); },
    address: function () { return address(S); },
    // Two charts on the page of a player
    player: function (box, who, days) {
      if (!M) return;
      var r = [M.today - Math.max(1, Math.min(M.maxDays, days)) + 1, M.today];
      var key = "player=" + who + days;
      box.setAttribute("data-key", key);
      app.api("api/economy?" + new URLSearchParams({ kind: "money", player: who, from: r[0], to: r[1] }).toString()).then(function (d) {
        if (box.getAttribute("data-key") !== key) return;
        var kept = S;
        S = { kind: "money", range: "", from: r[0], to: r[1], name: "", resource: "", player: who };
        try { two(d); } finally { S = kept; }
      }).catch(function () { if (box.getAttribute("data-key") === key) box.hidden = true; });

      function two(d) {
        var slots = buckets(d), held = heldSeries(d, slots);
        var one = card("Money in and out", "+" + short(d.total.made + d.total.got) + " in, -" + short(d.total.used + d.total.gave) + " out, with what players handed over");
        var had = card("Money they had", "Every wallet over time");
        var more = el("button", "btn jump", "More charts"), target = address(S);
        more.type = "button";
        more.addEventListener("click", function () { app.go(target); });
        had.head.appendChild(more);
        box.replaceChildren(one.box, had.box);
        box.hidden = false;
        timeChart(one.body, slots, { height: 200, still: true, open: function (s) {
          var hour = d.step === "hour";
          app.showTime(hour ? epoch(s.slot) : epoch(s.from * 24), hour ? epoch(s.slot + 1) : epoch(s.to * 24 + 24));
        } });
        if (held.length) drawHeld(had.body, slots, held, { height: 200, label: "Money over time" });
        else empty(had.body, "No money moved in these days.");
      }
    },
  };
})();
