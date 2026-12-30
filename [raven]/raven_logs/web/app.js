(function () {
  "use strict";

  var KEY = "raven_logs_key";
  var THEME = "raven_logs_theme";
  var state = { key: sessionStorage.getItem(KEY) || "", rows: [], oldest: null, newest: null, live: null, category: "" };
  var $ = function (id) { return document.getElementById(id); };

  var COLORS = {
    anticheat: "var(--danger)", death: "var(--faint)", useractions: "#f48fb1", paycheck: "var(--ok)",
    connection: "var(--accent)", garage: "var(--accent)", expire: "var(--warn)",
    banking: "var(--ok)", billing: "var(--ok)", market: "var(--ok)", police: "var(--accent)", council: "var(--accent)", agency: "var(--accent)",
    ambulance: "var(--accent)", gang: "var(--warn)", battleworld: "var(--warn)",
    process: "var(--ok)", garden: "var(--ok)", rewards: "var(--ok)", travel: "var(--accent)", radio: "var(--accent)", phone: "var(--accent)"
  };

  function el(tag, cls, text) {
    var node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined && text !== null) node.textContent = String(text);
    return node;
  }

  var toastTimer;
  function toast(text) {
    var t = $("toast");
    t.textContent = text;
    t.classList.add("show");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(function () { t.classList.remove("show"); }, 1600);
  }

  function api(path) {
    return fetch(path, { headers: { Authorization: "Bearer " + state.key }, cache: "no-store" }).then(function (r) {
      if (r.status === 401) { lock("Wrong key."); throw new Error("unauthorized"); }
      if (r.status === 429) { lock("Too many attempts, wait 10 minutes."); throw new Error("blocked"); }
      if (r.status === 503) { lock("The log page is closed. Set raven_logs_token in server.cfg."); throw new Error("closed"); }
      if (!r.ok) throw new Error("HTTP " + r.status);
      return r.json();
    });
  }

  // The key was turned away and lock() already said so. Anything else, also a connection that dropped, needs a word of its own
  function locked(e) { return e.message === "unauthorized" || e.message === "blocked" || e.message === "closed"; }

  function lock(message) {
    sessionStorage.removeItem(KEY);
    state.key = "";
    window.RavenCity.close();
    stopLive();
    $("app").hidden = true;
    $("gate").hidden = false;
    $("gate-error").hidden = !message;
    $("gate-error").textContent = message || "";
    $("gate-key").focus();
  }

  function pad(n) { return n < 10 ? "0" + n : "" + n; }
  function when(sec) {
    var d = new Date(sec * 1000);
    return d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate()) + " " + pad(d.getHours()) + ":" + pad(d.getMinutes()) + ":" + pad(d.getSeconds());
  }

  function who(p) {
    if (!p) return "";
    var name = p.char || p.name || p.license || p.identifier || "?";
    return p.src ? name + " [" + p.src + "]" : name;
  }

  var NS = "http://www.w3.org/2000/svg";
  function icon(cls, width, parts) {
    var s = document.createElementNS(NS, "svg");
    var attrs = { "class": cls, width: 15, height: 15, viewBox: "0 0 24 24", fill: "none", stroke: "currentColor", "stroke-width": width, "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": "true" };
    Object.keys(attrs).forEach(function (k) { s.setAttribute(k, attrs[k]); });
    parts.forEach(function (p) {
      var n = document.createElementNS(NS, p[0]);
      Object.keys(p[1]).forEach(function (k) { n.setAttribute(k, p[1][k]); });
      s.appendChild(n);
    });
    return s;
  }

  function copyButton(value) {
    var b = el("button", "copy");
    b.type = "button";
    b.setAttribute("aria-label", "Copy");
    b.appendChild(icon("icon", 2, [["rect", { x: 9, y: 9, width: 11, height: 11, rx: 2 }], ["path", { d: "M5 15V6a2 2 0 0 1 2-2h9" }]]));
    b.appendChild(icon("ok", 2.4, [["path", { d: "m5 12.5 4.5 4.5L19 7.5" }]]));
    b.addEventListener("click", function (e) {
      e.stopPropagation();
      navigator.clipboard.writeText(String(value)).then(function () {
        b.classList.add("done");
        setTimeout(function () { b.classList.remove("done"); }, 1200);
      }, function () { toast("Copy failed"); });
    });
    return b;
  }

  function kv(grid, label, value) {
    if (value === undefined || value === null || value === "") return;
    grid.appendChild(el("span", "k", label));
    var v = el("span", "v", value);
    v.title = String(value);
    grid.appendChild(v);
    grid.appendChild(copyButton(value));
  }

  function personPanel(title, p) {
    var panel = el("div", "panel");
    panel.appendChild(el("h4", null, title));
    var grid = el("div", "kv");
    kv(grid, "Character", p.char);
    kv(grid, "Name", p.name);
    kv(grid, "Server ID", p.src);
    kv(grid, "License", p.license);
    kv(grid, "Identifier", p.identifier);
    kv(grid, "Steam", p.steam);
    kv(grid, "Discord", p.discord);
    kv(grid, "FiveM", p.fivem);
    if (p.coords) {
      var c = p.coords;
      kv(grid, "Coords", "vector4(" + [c.x, c.y, c.z, c.w || 0].map(function (n) { return Number(n).toFixed(2); }).join(", ") + ")");
    }
    kv(grid, "Dimension", p.bucket);
    panel.appendChild(grid);
    var key = p.license || p.identifier;
    if (hist.on && key) panel.appendChild(jump("Everything they did", function () { openPlayer(key); }));
    return panel;
  }

  function jump(text, fn) {
    var b = el("button", "btn jump", text);
    b.type = "button";
    b.addEventListener("click", fn);
    return b;
  }

  var REF = { raven_vault: "Vault", raven_trunk: "Trunk", plate: "Plate", job: "Job", group: "Group", rank: "Rank", command: "Command", dimension: "Dimension",
    account: "Bank account", bill: "Bill", police_case: "Police case", charge: "Charge", curfew: "Curfew", service: "Community service", payroll: "Payroll",
    medic_case: "Medic case", match: "Match", gang: "Gang", order: "Order", itemset: "Item set", phone_shop: "Phone shop", post: "Post", story: "Story", chat: "Chat",
    clothes_lock: "Clothes lock", request: "Request", phone_service: "Phone service", process_place: "Processing place", process_recipe: "Recipe", plant: "Plant",
    travel_place: "Travel place" };
  // A vault or an account on the other side of an item record, and not a player
  function isPlace(peer) { return /^[\w-]+:/.test(peer) && !/^(char\d+|license2?|steam|discord|fivem|live|xbl|ip):/.test(peer); }

  function refText(ref) {
    var i = ref.indexOf(":");
    var kind = ref.slice(0, i);
    return (REF[kind] || kind) + " " + ref.slice(i + 1);
  }

  // Short enough for a row: the type of a vault and the end of its id
  function placeChip(ref) {
    var parts = ref.split(":");
    var chip = el("span", "chip place", parts[0] === "raven_vault" && parts.length > 3 ? "Vault " + parts[1] + " " + parts[parts.length - 1] : refText(ref));
    chip.title = ref;
    return chip;
  }

  function refPanel(list) {
    var panel = el("div", "panel wide");
    panel.appendChild(el("h4", null, "Around this"));
    var box = el("div", "people-chips");
    list.forEach(function (ref) { box.appendChild(jump(refText(ref), function () { openLink(ref); })); });
    panel.appendChild(box);
    return panel;
  }

  function heldPanel(held) {
    var panel = el("div", "panel wide");
    panel.appendChild(el("h4", null, "Held at that moment"));
    var box = el("div", "held");
    [["accounts", ""], ["weapons", " rounds"], ["items", ""]].forEach(function (part) {
      var list = held[part[0]] || {};
      Object.keys(list).sort().forEach(function (name) {
        var s = el("span", "chip", name + " ");
        s.appendChild(el("b", null, num(list[name]) + part[1]));
        box.appendChild(s);
      });
    });
    panel.appendChild(box);
    return panel;
  }

  function detail(r) {
    var d = el("div", "detail");
    var info = el("div", "panel");
    info.appendChild(el("h4", null, "Log"));
    var grid = el("div", "kv");
    kv(grid, "Log ID", r.id);
    kv(grid, "Event", r.event);
    kv(grid, "Category", r.category);
    kv(grid, "Time", when(r.time));
    kv(grid, "UTC", new Date(r.time * 1000).toISOString().replace("T", " ").slice(0, 19));
    kv(grid, "Discord", r.sent === 1 ? "sent" : r.sent === 2 ? "SQL only" : r.sent === 3 ? "refused" : r.sent === 4 ? "folded into a repeat count" : "waiting");
    info.appendChild(grid);
    d.appendChild(info);

    if (r.message) {
      var m = el("div", "panel wide");
      m.appendChild(el("h4", null, "Message"));
      m.appendChild(el("pre", "message", r.message));
      d.insertBefore(m, info);
    }
    if (r.actor) d.appendChild(personPanel("Player", r.actor));
    if (r.target) d.appendChild(personPanel("Target", r.target));

    if (Array.isArray(r.fields) && r.fields.length) {
      var f = el("div", "panel");
      f.appendChild(el("h4", null, "Fields"));
      var fg = el("div", "kv");
      r.fields.forEach(function (x) { kv(fg, x.name, x.value); });
      f.appendChild(fg);
      d.appendChild(f);
    }
    if (hist.on && r.refs && r.refs.length) d.appendChild(refPanel(r.refs));
    if (r.data && r.data.held) {
      d.appendChild(heldPanel(r.data.held));
    } else if (r.data && typeof r.data === "object") {
      var j = el("div", "panel wide");
      j.appendChild(el("h4", null, "Data"));
      j.appendChild(el("pre", "message", JSON.stringify(r.data, null, 2)));
      d.appendChild(j);
    }
    if (r.shot || r.clip) {
      var media = el("div", "panel wide");
      media.appendChild(el("h4", null, "Capture"));
      var box = el("div", "media");
      if (r.shot) {
        var img = el("img");
        img.loading = "lazy";
        img.alt = "Screenshot";
        img.src = r.shot;
        box.appendChild(img);
      }
      if (r.clip) {
        var v = el("video");
        v.controls = true;
        v.preload = "none";
        v.src = r.clip;
        box.appendChild(v);
      }
      media.appendChild(box);
      d.appendChild(media);
    }
    return d;
  }

  function rowNode(r, i, animate) {
    var row = el("article", "row" + (animate ? " enter" : ""));
    row.style.setProperty("--i", Math.min(i, 20));
    var head = el("button", "row-head");
    head.type = "button";
    head.setAttribute("aria-expanded", "false");
    var dot = el("span", "dot");
    dot.style.background = COLORS[r.category] || "var(--faint)";
    head.appendChild(dot);
    head.appendChild(el("span", "when", when(r.time)));
    var title = el("span", "title", r.title || r.event);
    if (r.message) title.appendChild(el("span", "said", String(r.message).replace(/\s*\n\s*/g, "  ·  ").slice(0, 300)));
    head.appendChild(title);
    head.appendChild(el("span", "who", who(r.actor) + (r.target ? "  >  " + who(r.target) : "")));
    head.appendChild(el("span", "chip event", r.event));
    var body = el("div", "row-body");
    var inner = el("div", "row-inner");
    body.appendChild(inner);
    var built = false;
    head.addEventListener("click", function () {
      if (!built) { inner.appendChild(detail(r)); built = true; void inner.offsetHeight; }
      var open = row.classList.toggle("open");
      head.setAttribute("aria-expanded", open ? "true" : "false");
    });
    row.appendChild(head);
    row.appendChild(body);
    return row;
  }

  function params(extra) {
    var p = new URLSearchParams();
    var q = $("f-q").value.trim();
    if (q) p.set("q", q);
    if (state.category) p.set("category", state.category);
    var player = $("f-player").value.trim();
    if (player) p.set("player", player);
    var ev = $("f-event").value.trim();
    if (ev) p.set("event", ev);
    var sent = $("f-sent").value;
    if (sent) p.set("sent", sent);
    var from = $("f-from").value, to = $("f-to").value;
    if (from) p.set("from", Math.floor(new Date(from).getTime() / 1000));
    if (to) p.set("to", Math.floor(new Date(to).getTime() / 1000));
    Object.keys(extra || {}).forEach(function (k) { p.set(k, extra[k]); });
    return p.toString();
  }

  function rows(data) { return data && Array.isArray(data.rows) ? data.rows : []; }

  function search() {
    return api("api/logs?" + params({ limit: 100 })).then(function (data) {
      var list = rows(data);
      var box = $("list");
      box.replaceChildren();
      list.forEach(function (r, i) { box.appendChild(rowNode(r, i, true)); });
      state.newest = list.length ? list[0].id : state.newest;
      state.oldest = list.length ? list[list.length - 1].id : null;
      $("empty").hidden = list.length > 0;
      $("more").hidden = list.length < 100;
    }).catch(function (e) { if (e.message.indexOf("HTTP") === 0) toast("Search failed"); });
  }

  function older() {
    if (!state.oldest) return;
    api("api/logs?" + params({ limit: 100, before: state.oldest })).then(function (data) {
      var list = rows(data);
      list.forEach(function (r, i) { $("list").appendChild(rowNode(r, i, true)); });
      if (list.length) state.oldest = list[list.length - 1].id;
      $("more").hidden = list.length < 100;
    }).catch(function () {});
  }

  function poll() {
    if (!state.newest) return search();
    return api("api/logs?" + params({ limit: 200, after: state.newest })).then(function (data) {
      var list = rows(data);
      var box = $("list");
      list.forEach(function (r, i) { box.insertBefore(rowNode(r, i, true), box.firstChild); });
      if (list.length) { state.newest = list[list.length - 1].id; $("empty").hidden = true; }
    }).catch(function () {});
  }

  function stopLive() {
    if (state.live) { clearInterval(state.live); state.live = null; }
    $("live").setAttribute("aria-pressed", "false");
  }

  function meta() {
    return api("api/meta").then(function (m) {
      $("server-name").textContent = m.server || "raven_logs";
      document.title = (m.server || "raven") + " logs";
      $("stat-discord").textContent = "Discord " + (m.discord || 0);
      $("stat-buffer").textContent = "SQL " + (m.buffer || 0);
      var reader = m.reader || {};
      $("stat-reader").hidden = !reader.name;
      $("stat-reader").textContent = reader.name ? reader.name + ", " + reader.role : "";
      return m;
    });
  }

  function movePill(tab, animate) {
    var pill = document.querySelector(".tabs-pill");
    if (!animate) pill.style.transition = "none";
    pill.style.transform = "translateX(" + tab.offsetLeft + "px)";
    pill.style.width = tab.offsetWidth + "px";
    if (!animate) { void pill.offsetWidth; pill.style.transition = ""; }
  }

  function buildTabs(categories) {
    var tabs = $("tabs");
    var select = $("f-category");
    tabs.querySelectorAll(".tab").forEach(function (t) { t.remove(); });
    while (select.options.length > 1) select.remove(1);
    [""].concat(categories).forEach(function (name) {
      var t = el("button", "tab", name || "all");
      t.type = "button";
      t.setAttribute("role", "tab");
      t.setAttribute("aria-selected", name === state.category ? "true" : "false");
      t.addEventListener("click", function () {
        state.category = name;
        select.value = name;
        tabs.querySelectorAll(".tab").forEach(function (x) { x.setAttribute("aria-selected", x === t ? "true" : "false"); });
        movePill(t, true);
        search();
      });
      tabs.appendChild(t);
      if (name) select.appendChild(new Option(name, name));
    });
    requestAnimationFrame(function () { movePill(tabs.querySelector('[aria-selected="true"]'), false); });
  }

  function open() {
    $("gate").hidden = true;
    $("app").hidden = false;
    meta().then(function (m) {
      buildTabs(m.categories || []);
      hist.on = !!m.history;
      $("switch-players").hidden = !hist.on;
      eco.on = !!m.economy;
      $("switch-economy").hidden = !eco.on;
      if (hist.on) dayChoices(m.history);
      if (eco.on) window.RavenEconomy.start(eco, m.economy);
      window.RavenCity.start(city, m.city);
      route();
      search();
    }).catch(function () {});
    requestAnimationFrame(function () { showView(items.view, false); });
  }

  var items = { oldest: null, loaded: false, view: "logs" };
  var hist = { on: false, loaded: false, at: null, rows: [], kind: "all", category: "", ask: 0, next: 0, days: 7 };

  function amount(r) {
    var n = Number(r.delta) || 0;
    var text = (n > 0 ? "+" : "") + n.toLocaleString() + " " + r.name;
    return el("span", "delta " + (n > 0 ? "plus" : "minus"), text);
  }

  function holder(r) { return r.char || r.identifier || "?"; }

  function itemParams(extra) {
    var p = new URLSearchParams();
    [["i-item", "item"], ["i-player", "player"], ["i-kind", "kind"], ["i-resource", "resource"], ["i-place", "place"]].forEach(function (x) {
      var v = $(x[0]).value.trim();
      if (v) p.set(x[1], v);
    });
    var from = $("i-from").value, to = $("i-to").value;
    if (from) p.set("from", Math.floor(new Date(from).getTime() / 1000));
    if (to) p.set("to", Math.floor(new Date(to).getTime() / 1000));
    Object.keys(extra || {}).forEach(function (k) { p.set(k, extra[k]); });
    return p.toString();
  }

  function itemDetail(r) {
    var d = el("div", "detail");
    var info = el("div", "panel");
    info.appendChild(el("h4", null, "Change"));
    var grid = el("div", "kv");
    kv(grid, "Record ID", r.id);
    kv(grid, "Kind", r.kind);
    kv(grid, "Name", r.name);
    kv(grid, "Change", r.delta);
    kv(grid, "Has after", r.after);
    kv(grid, "Time", when(r.time));
    info.appendChild(grid);
    d.appendChild(info);

    var src = el("div", "panel");
    src.appendChild(el("h4", null, "Done by"));
    var sg = el("div", "kv");
    kv(sg, "Script", r.resource);
    kv(sg, "Event", r.event);
    kv(sg, "Code", r.where);
    kv(sg, "Reason", r.reason);
    kv(sg, "Place", r.place);
    kv(sg, "Sent by ID", r.by);
    src.appendChild(sg);
    d.appendChild(src);

    var people = el("div", "panel");
    people.appendChild(el("h4", null, "Players"));
    var pg = el("div", "kv");
    kv(pg, "Character", r.char);
    kv(pg, "Identifier", r.identifier);
    kv(pg, r.delta > 0 ? "Got it from" : "Gave it to", r.peerChar ? r.peerChar + " (" + r.peer + ")" : r.peer);
    kv(pg, "Move ID", r.move);
    people.appendChild(pg);
    d.appendChild(people);

    var actions = el("div", "detail-actions");
    var trace = el("button", "btn btn-accent", "Trace");
    trace.type = "button";
    trace.addEventListener("click", function () { openTrace(r.id); });
    actions.appendChild(trace);
    var net = el("button", "btn", "Network");
    net.type = "button";
    net.addEventListener("click", function () { openGraph({ id: r.id }); });
    actions.appendChild(net);
    var history = el("button", "btn", "Only this item");
    history.type = "button";
    history.addEventListener("click", function () { $("i-item").value = r.name; showView("items", true); itemSearch(); });
    actions.appendChild(history);
    if (hist.on) {
      if (r.identifier && r.identifier !== r.place) actions.appendChild(jump("Everything " + holder(r) + " did", function () { openPlayer(r.identifier); }));
      if (r.peer) actions.appendChild(jump("Everything " + (r.peerChar || r.peer) + " did", function () { openPlayer(r.peer); }));
      if (r.place) actions.appendChild(jump("Around " + refText(r.place), function () { openLink(r.place); }));
    }
    d.appendChild(actions);
    return d;
  }

  function itemRow(r, i) {
    var row = el("article", "row enter");
    row.style.setProperty("--i", Math.min(i, 20));
    var head = el("button", "row-head item-head");
    head.type = "button";
    head.setAttribute("aria-expanded", "false");
    var dot = el("span", "dot");
    dot.style.background = r.delta > 0 ? "var(--ok)" : "var(--faint)";
    head.appendChild(dot);
    head.appendChild(el("span", "when", when(r.time)));
    head.appendChild(amount(r));
    var title = el("span", "title", holder(r));
    if (r.peerChar || r.peer) {
      title.appendChild(el("span", "peer", r.delta > 0 ? " from " : " to "));
      title.appendChild(document.createTextNode(r.peerChar || r.peer));
    }
    head.appendChild(title);
    head.appendChild(el("span", "who", [r.resource, r.event].filter(Boolean).join("  ·  ")));
    var tags = el("span", "tags");
    if (r.move) tags.appendChild(el("span", "chip move", "hand-over"));
    if (r.place) tags.appendChild(placeChip(r.place));
    else if (r.reason) tags.appendChild(el("span", "chip", r.reason));
    head.appendChild(tags);
    var body = el("div", "row-body");
    var inner = el("div", "row-inner");
    body.appendChild(inner);
    var built = false;
    head.addEventListener("click", function () {
      if (!built) { inner.appendChild(itemDetail(r)); built = true; void inner.offsetHeight; }
      var open = row.classList.toggle("open");
      head.setAttribute("aria-expanded", open ? "true" : "false");
    });
    row.appendChild(head);
    row.appendChild(body);
    return row;
  }

  function itemSearch() {
    items.loaded = true;
    return api("api/items?" + itemParams({ limit: 100 })).then(function (data) {
      var list = rows(data);
      var box = $("i-list");
      box.replaceChildren();
      list.forEach(function (r, i) { box.appendChild(itemRow(r, i)); });
      items.oldest = list.length ? list[list.length - 1].id : null;
      $("i-empty").hidden = list.length > 0;
      $("i-more").hidden = list.length < 100;
    }).catch(function (e) { if (e.message.indexOf("HTTP") === 0) toast("Search failed"); });
  }

  function itemOlder() {
    if (!items.oldest) return;
    api("api/items?" + itemParams({ limit: 100, before: items.oldest })).then(function (data) {
      var list = rows(data);
      list.forEach(function (r, i) { $("i-list").appendChild(itemRow(r, i)); });
      if (list.length) items.oldest = list[list.length - 1].id;
      $("i-more").hidden = list.length < 100;
    }).catch(function () {});
  }

  function linkText(a, b) {
    if (a.move && a.move === b.move) return ["Handed straight to ", holder(b), " by " + (b.resource || a.resource)];
    if (a.delta < 0 && b.delta > 0 && a.place && a.place === b.place) return ["Put into ", a.place, ", taken out by " + holder(b)];
    if (a.identifier && a.identifier === b.identifier) return ["Held by ", holder(a), ""];
    return ["", "", ""];
  }

  function pipeNode(r, i, cls, label) {
    var li = el("li", "pipe-node " + cls);
    li.style.setProperty("--i", i);
    var rail = el("span", "pipe-rail");
    rail.appendChild(el("span", "pipe-dot"));
    li.appendChild(rail);
    var card = el("div", "pipe-card");
    if (label) card.appendChild(el("div", "pipe-end-label", label));
    var top = el("div", "pipe-top");
    top.appendChild(amount(r));
    top.appendChild(el("span", "pipe-who", holder(r)));
    top.appendChild(el("span", "when", when(r.time)));
    card.appendChild(top);
    var meta = [r.resource, r.event, r.where, r.reason, r.place].filter(Boolean).join("  ·  ");
    if (meta) card.appendChild(el("div", "pipe-meta", meta));
    if (cls.indexOf("start") < 0) {
      card.title = "Trace from here";
      card.style.cursor = "pointer";
      card.addEventListener("click", function () { openTrace(r.id); });
    }
    li.appendChild(card);
    return li;
  }

  function pipeLink(a, b, i) {
    var t = linkText(a, b);
    var li = el("li", "pipe-node link");
    li.style.setProperty("--i", i);
    li.appendChild(el("span", "pipe-rail"));
    var p = el("div", "pipe-link");
    if (t[0]) {
      p.appendChild(document.createTextNode(t[0]));
      p.appendChild(el("b", null, t[1]));
      p.appendChild(document.createTextNode(t[2]));
    }
    li.appendChild(p);
    return li;
  }

  function openTrace(id) {
    api("api/trace?id=" + encodeURIComponent(id)).then(function (t) {
      var chain = (t.back || []).slice().reverse().concat([t.start], t.forward || []);
      var startAt = (t.back || []).length;
      var pipe = $("trace-pipe");
      pipe.replaceChildren();
      var first = chain[0], last = chain[chain.length - 1];
      chain.forEach(function (r, i) {
        if (i > 0) pipe.appendChild(pipeLink(chain[i - 1], r, i * 2 - 1));
        var cls = i === startAt ? "start" : "";
        var label = "";
        if (i === 0) {
          label = r.delta > 0 && !r.move && !r.place ? "Origin: made by " + (r.resource || "?") + (r.reason ? ", " + r.reason : "") : "Earliest record found";
          cls += " origin";
        }
        if (i === chain.length - 1) {
          var endLabel = r.delta < 0 && !r.move && !r.place ? "Gone: used, sold or deleted by " + (r.resource || "?") : "Latest record, still held";
          label = label ? label + "  /  " + endLabel : endLabel;
          cls += " end";
        }
        pipe.appendChild(pipeNode(r, i * 2, cls.trim(), label));
      });
      $("trace-title").textContent = "Trace: " + t.start.name;
      $("trace-sub").textContent = chain.length + " steps, from " + when(first.time) + " to " + when(last.time);
      $("trace").hidden = false;
      $("trace-close").focus();
    }).catch(function (e) { if (e.message.indexOf("HTTP") === 0) toast("Trace failed"); });
  }

  function closeTrace() { $("trace").hidden = true; }

  var G = { req: null, data: null, nodes: [], edges: [], byKey: {}, groups: [], view: { x: 0, y: 0, k: 1 }, alpha: 0, raf: 0, hover: null, sel: null, ptr: null, colors: {}, font: "", dpr: 1, w: 0, h: 0, maxAmount: 1, maxThru: 1, fitted: false, tween: null };
  var WALLET = { money: "Cash", bank: "Bank", black_money: "Black money" };

  function cssVar(name) { return getComputedStyle(document.documentElement).getPropertyValue(name).trim(); }
  function readColors() {
    G.colors = { ok: cssVar("--ok"), accent: cssVar("--accent"), warn: cssVar("--warn"), muted: cssVar("--muted"), faint: cssVar("--faint"), fg: cssVar("--fg"), s2: cssVar("--surface-2"), s3: cssVar("--surface-3"), surface: cssVar("--surface") };
    G.font = getComputedStyle(document.body).fontFamily;
    G.mono = cssVar("--mono") || "monospace";
  }
  function flowColor(name) {
    if (G.data && !G.data.money) return G.colors.accent;
    if (name === "money") return G.colors.ok;
    if (name === "bank") return G.colors.accent;
    if (name === "black_money") return G.colors.warn;
    return G.colors.muted;
  }
  function walletName(w) { return WALLET[w] || w; }
  function nodeName(n) {
    var base = n.label || n.key;
    if (n.type === "source") return "from " + base;
    if (n.type === "sink") return "to " + base;
    return base;
  }
  function short(s, n) { s = String(s); return s.length > n ? s.slice(0, n - 1) + "…" : s; }
  function num(v) { return Number(v || 0).toLocaleString(); }

  function setData(d) {
    var old = G.byKey;
    G.byKey = {};
    G.data = d;
    var owners = {}, ownerOrder = [], byDepth = {};
    d.nodes.forEach(function (n) {
      if (!owners[n.owner]) { owners[n.owner] = []; ownerOrder.push(n.owner); }
      owners[n.owner].push(n);
    });
    ownerOrder.forEach(function (o) {
      var depth = Math.min.apply(null, owners[o].map(function (n) { return n.depth || 0; }));
      (byDepth[depth] = byDepth[depth] || []).push(o);
    });
    var ownerPos = {};
    Object.keys(byDepth).forEach(function (dk) {
      var list = byDepth[dk], depth = Number(dk);
      list.forEach(function (o, i) {
        var ang = (i / list.length) * Math.PI * 2 + depth * 0.7;
        var rad = depth === 0 ? (list.length > 1 ? 60 : 0) : 150 * depth;
        ownerPos[o] = { x: Math.cos(ang) * rad, y: Math.sin(ang) * rad };
      });
    });
    G.maxThru = 1;
    G.nodes = d.nodes.map(function (n) {
      var o = {};
      Object.keys(n).forEach(function (k) { o[k] = n[k]; });
      var prev = old[n.key];
      var group = owners[n.owner], gi = group.indexOf(n);
      var base = ownerPos[n.owner];
      o.x = prev ? prev.x : base.x + (group.length > 1 ? Math.cos(gi * 2.1) * 34 : 0);
      o.y = prev ? prev.y : base.y + (group.length > 1 ? Math.sin(gi * 2.1) * 34 : 0);
      o.vx = 0; o.vy = 0;
      o.thru = (n.amountIn || 0) + (n.amountOut || 0);
      if (o.thru > G.maxThru) G.maxThru = o.thru;
      G.byKey[n.key] = o;
      return o;
    });
    G.nodes.forEach(function (n) {
      var t = Math.sqrt(n.thru / G.maxThru);
      n.r = n.type === "source" || n.type === "sink" ? 7 + 4 * t : 11 + 11 * t;
    });
    G.maxAmount = 1;
    G.edges = d.edges.map(function (e) {
      var o = {};
      Object.keys(e).forEach(function (k) { o[k] = e[k]; });
      o.a = G.byKey[e.from];
      o.b = G.byKey[e.to];
      if (e.amount > G.maxAmount) G.maxAmount = e.amount;
      return o;
    }).filter(function (e) { return e.a && e.b; });
    G.groups = ownerOrder.map(function (o) { return owners[o].map(function (n) { return G.byKey[n.key]; }); }).filter(function (g) { return g.length > 1; });
    G.groups.forEach(function (g) { g.forEach(function (n) { n.grouped = true; }); });
    if (G.sel && G.sel.a) {
      var was = G.sel;
      G.sel = G.edges.filter(function (e) { return e.from === was.from && e.to === was.to && e.name === was.name; })[0] || null;
    } else {
      G.sel = G.sel && G.byKey[G.sel.key] ? G.byKey[G.sel.key] : null;
    }
    G.hover = null;
    var warm = Object.keys(old).length > 0;
    G.nodes.forEach(function (n) { n.sx = n.x; n.sy = n.y; });
    settle(warm ? 0.5 : 1, Math.min(500, Math.max(160, Math.round(60000 / Math.max(1, G.nodes.length)))));
    G.fitted = true;
    panel(G.sel);
    fitView(warm);
    if (warm) {
      G.nodes.forEach(function (n) { n.tx = n.x; n.ty = n.y; n.x = n.sx; n.y = n.sy; });
      G.morph = performance.now();
      run();
    }
  }

  function tick() {
    var ns = G.nodes, a = G.alpha, i, j;
    for (i = 0; i < ns.length; i++) {
      var p = ns[i];
      for (j = i + 1; j < ns.length; j++) {
        var q = ns[j];
        var dx = p.x - q.x, dy = p.y - q.y;
        var d2 = dx * dx + dy * dy;
        if (d2 < 1) { dx = (i - j) * 0.5; dy = 0.5; d2 = 1; }
        var dist = Math.sqrt(d2);
        var f = Math.min((p.owner === q.owner ? 6000 : 26000) / d2, 60) * a;
        var fx = dx / dist * f, fy = dy / dist * f;
        p.vx += fx; p.vy += fy; q.vx -= fx; q.vy -= fy;
      }
    }
    G.edges.forEach(function (e) {
      var dx = e.b.x - e.a.x, dy = e.b.y - e.a.y;
      var dist = Math.sqrt(dx * dx + dy * dy) || 1;
      var same = e.a.owner === e.b.owner;
      var want = same ? e.a.r + e.b.r + 16 : (e.a.type === "source" || e.b.type === "sink" ? 110 : 170) + e.a.r + e.b.r;
      var k = (dist - want) / dist * (same ? 0.1 : 0.05) * a;
      e.a.vx += dx * k; e.a.vy += dy * k; e.b.vx -= dx * k; e.b.vy -= dy * k;
    });
    G.groups.forEach(function (g) {
      var cx = 0, cy = 0;
      g.forEach(function (n) { cx += n.x; cy += n.y; });
      cx /= g.length; cy /= g.length;
      g.forEach(function (n) { n.vx += (cx - n.x) * 0.16 * a; n.vy += (cy - n.y) * 0.16 * a; });
    });
    ns.forEach(function (n) {
      n.vx -= n.x * 0.003 * a;
      n.vy -= n.y * 0.003 * a;
      if (n.fixed) { n.vx = 0; n.vy = 0; return; }
      n.vx *= 0.6; n.vy *= 0.6;
      n.x += n.vx; n.y += n.vy;
    });
    G.alpha *= 0.99;
  }

  function settle(alpha, ticks) {
    G.alpha = alpha;
    for (var i = 0; i < ticks; i++) tick();
    G.alpha = 0;
  }

  function bounds() {
    var x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
    G.nodes.forEach(function (n) {
      x0 = Math.min(x0, n.x - n.r); y0 = Math.min(y0, n.y - n.r);
      x1 = Math.max(x1, n.x + n.r); y1 = Math.max(y1, n.y + n.r + 30);
    });
    return { x0: x0, y0: y0, x1: x1, y1: y1 };
  }

  function fitView(animate) {
    if (!G.nodes.length || !G.w) return;
    var b = bounds();
    var room = G.sel ? 340 : 0;
    var k = Math.max(0.25, Math.min(1.4, (G.w - room - 80) / Math.max(1, b.x1 - b.x0), (G.h - 80) / Math.max(1, b.y1 - b.y0)));
    var to = { k: k, x: -((b.x0 + b.x1) / 2) * k - room / 2, y: -((b.y0 + b.y1) / 2) * k };
    if (!animate) { G.view = to; draw(); return; }
    G.tween = { from: { x: G.view.x, y: G.view.y, k: G.view.k }, to: to, start: performance.now() };
    run();
  }

  function ease(t) { return 1 - Math.pow(1 - t, 3); }

  function run() {
    if (G.raf) return;
    G.raf = requestAnimationFrame(frame);
  }

  function frame(now) {
    G.raf = 0;
    var busy = false;
    if (G.alpha > 0.012) {
      tick(); tick();
      busy = true;
      if (!G.fitted && G.alpha < 0.08) { G.fitted = true; fitView(true); }
    } else if (!G.fitted && G.nodes.length) {
      G.fitted = true;
      fitView(true);
    }
    if (G.morph) {
      var mt = ease(Math.min(1, (now - G.morph) / 260));
      G.nodes.forEach(function (n) { n.x = n.sx + (n.tx - n.sx) * mt; n.y = n.sy + (n.ty - n.sy) * mt; });
      if (mt >= 1) G.morph = 0; else busy = true;
    }
    if (G.tween) {
      var t = Math.min(1, (now - G.tween.start) / 260), e = ease(t), f = G.tween.from, to = G.tween.to;
      G.view = { x: f.x + (to.x - f.x) * e, y: f.y + (to.y - f.y) * e, k: f.k + (to.k - f.k) * e };
      if (t >= 1) G.tween = null; else busy = true;
    }
    draw();
    if (busy) run();
  }

  function curve(e) {
    var ax = e.a.x, ay = e.a.y, bx = e.b.x, by = e.b.y;
    var dx = bx - ax, dy = by - ay, len = Math.sqrt(dx * dx + dy * dy) || 1;
    var sign = e.from < e.to ? 1 : -1;
    var bend = Math.min(60, len * 0.16) * sign;
    return { ax: ax, ay: ay, bx: bx, by: by, cx: (ax + bx) / 2 - dy / len * bend, cy: (ay + by) / 2 + dx / len * bend, len: len };
  }

  function lit() {
    var f = G.hover || G.sel;
    if (!f) return null;
    var nodes = {}, edges = new Set();
    if (f.a) {
      edges.add(f); nodes[f.a.key] = true; nodes[f.b.key] = true;
    } else {
      nodes[f.key] = true;
      G.edges.forEach(function (e) {
        if (e.a === f || e.b === f) { edges.add(e); nodes[e.a.key] = true; nodes[e.b.key] = true; }
      });
    }
    return { nodes: nodes, edges: edges };
  }

  function roundRect(c, x, y, w, h, r) {
    c.beginPath();
    c.moveTo(x + r, y);
    c.arcTo(x + w, y, x + w, y + h, r);
    c.arcTo(x + w, y + h, x, y + h, r);
    c.arcTo(x, y + h, x, y, r);
    c.arcTo(x, y, x + w, y, r);
    c.closePath();
  }

  function shape(c, n, grow) {
    var r = n.r + (grow || 0);
    if (n.type === "storage") { roundRect(c, n.x - r, n.y - r, r * 2, r * 2, 2); return; }
    if (n.type === "source" || n.type === "sink") { roundRect(c, n.x - r * 1.5, n.y - r * 0.85, r * 3, r * 1.7, 2); return; }
    c.beginPath();
    c.arc(n.x, n.y, r, 0, Math.PI * 2);
  }

  function brackets(c, x0, y0, x1, y1, arm) {
    c.beginPath();
    c.moveTo(x0, y0 + arm); c.lineTo(x0, y0); c.lineTo(x0 + arm, y0);
    c.moveTo(x1 - arm, y0); c.lineTo(x1, y0); c.lineTo(x1, y0 + arm);
    c.moveTo(x1, y1 - arm); c.lineTo(x1, y1); c.lineTo(x1 - arm, y1);
    c.moveTo(x0 + arm, y1); c.lineTo(x0, y1); c.lineTo(x0, y1 - arm);
    c.stroke();
  }

  function extent(n) {
    var wide = n.type === "source" || n.type === "sink" ? 1.5 : 1;
    var tall = n.type === "source" || n.type === "sink" ? 0.85 : 1;
    return { x0: n.x - n.r * wide, y0: n.y - n.r * tall, x1: n.x + n.r * wide, y1: n.y + n.r * tall };
  }

  function draw() {
    var c = G.ctx;
    if (!c) return;
    var C = G.colors, k = G.view.k, L = lit();
    c.setTransform(G.dpr, 0, 0, G.dpr, 0, 0);
    c.clearRect(0, 0, G.w, G.h);
    c.translate(G.w / 2 + G.view.x, G.h / 2 + G.view.y);
    c.scale(k, k);

    G.groups.forEach(function (g) {
      var on = !L || g.some(function (n) { return L.nodes[n.key]; });
      var x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
      g.forEach(function (n) {
        var b = extent(n);
        x0 = Math.min(x0, b.x0); y0 = Math.min(y0, b.y0); x1 = Math.max(x1, b.x1); y1 = Math.max(y1, b.y1);
      });
      x0 -= 12; y0 -= 12; x1 += 12; y1 += 12;
      c.globalAlpha = on ? 0.5 : 0.12;
      c.fillStyle = C.s3;
      c.fillRect(x0, y0, x1 - x0, y1 - y0);
      c.globalAlpha = on ? 0.9 : 0.2;
      c.strokeStyle = C.faint;
      c.lineWidth = 1;
      c.lineCap = "butt";
      c.lineJoin = "miter";
      brackets(c, x0, y0, x1, y1, 9);
    });

    G.edges.forEach(function (e) {
      var q = curve(e);
      var on = L && L.edges.has(e);
      var w = 1.6 + 3.4 * Math.log(1 + e.amount) / Math.log(1 + G.maxAmount);
      c.globalAlpha = L ? (on ? 1 : 0.08) : 0.7;
      c.strokeStyle = flowColor(e.name);
      c.lineWidth = w;
      c.lineCap = "round";
      c.setLineDash([0, w + 4]);
      c.beginPath();
      c.moveTo(q.ax, q.ay);
      c.quadraticCurveTo(q.cx, q.cy, q.bx, q.by);
      c.stroke();
      c.setLineDash([]);
      var t = Math.max(0.5, 1 - (e.b.r * (e.b.type === "source" || e.b.type === "sink" ? 1.5 : 1) + 4) / q.len);
      var px = (1 - t) * (1 - t) * q.ax + 2 * (1 - t) * t * q.cx + t * t * q.bx;
      var py = (1 - t) * (1 - t) * q.ay + 2 * (1 - t) * t * q.cy + t * t * q.by;
      var tx = 2 * (1 - t) * (q.cx - q.ax) + 2 * t * (q.bx - q.cx);
      var ty = 2 * (1 - t) * (q.cy - q.ay) + 2 * t * (q.by - q.cy);
      var tl = Math.sqrt(tx * tx + ty * ty) || 1;
      tx /= tl; ty /= tl;
      var s = 5 + w;
      c.fillStyle = flowColor(e.name);
      c.beginPath();
      c.moveTo(px, py);
      c.lineTo(px - tx * s - ty * s * 0.55, py - ty * s + tx * s * 0.55);
      c.lineTo(px - tx * s + ty * s * 0.55, py - ty * s - tx * s * 0.55);
      c.closePath();
      c.fill();
    });

    G.nodes.forEach(function (n) {
      var dim = L && !L.nodes[n.key];
      c.globalAlpha = dim ? 0.22 : 1;
      if (n.seed || G.sel === n) {
        var b = extent(n);
        c.strokeStyle = C.accent;
        c.lineWidth = G.sel === n ? 1.6 : 1.1;
        c.lineCap = "butt";
        c.lineJoin = "miter";
        brackets(c, b.x0 - 6, b.y0 - 6, b.x1 + 6, b.y1 + 6, 6);
      }
      shape(c, n, 0);
      c.fillStyle = n.type === "source" || n.type === "sink" ? C.s2 : C.s3;
      c.fill();
      c.lineWidth = n.wallet ? 2.4 : 1.6;
      c.strokeStyle = n.wallet ? flowColor(n.wallet) : (n.seed || G.sel === n ? C.accent : C.faint);
      c.stroke();
      if (n.open) {
        c.fillStyle = C.muted;
        c.fillRect(n.x + n.r * 0.74 - 2.5, n.y - n.r * 0.74 - 2.5, 5, 5);
      }
      var show = !n.grouped && (k > 0.55 || (L && L.nodes[n.key]));
      if (show) {
        c.fillStyle = n.type === "source" || n.type === "sink" ? C.muted : C.fg;
        c.font = "500 12px " + G.font;
        c.textAlign = "center";
        c.textBaseline = "top";
        var top = n.y + (n.type === "source" || n.type === "sink" ? n.r * 0.85 : n.r) + 6;
        c.lineJoin = "round";
        c.lineWidth = 4;
        c.strokeStyle = C.s2;
        var name = short(nodeName(n), 24);
        c.strokeText(name, n.x, top);
        c.fillText(name, n.x, top);
        if (n.wallet && n.type !== "source" && n.type !== "sink") {
          c.font = "600 10px " + G.mono;
          c.fillStyle = flowColor(n.wallet);
          var tag = walletName(n.wallet).toUpperCase();
          c.strokeText(tag, n.x, top + 15);
          c.fillText(tag, n.x, top + 15);
        }
      }
    });
    G.groups.forEach(function (g) {
      var on = !L || g.some(function (n) { return L.nodes[n.key]; });
      if (k <= 0.55 && !(L && on)) return;
      var x0 = Infinity, x1 = -Infinity, bottom = -Infinity;
      g.forEach(function (n) { var b = extent(n); x0 = Math.min(x0, b.x0); x1 = Math.max(x1, b.x1); bottom = Math.max(bottom, b.y1); });
      var cx = (x0 + x1) / 2;
      c.globalAlpha = on ? 1 : 0.22;
      c.font = "600 12px " + G.font;
      c.textAlign = "center";
      c.textBaseline = "top";
      c.lineJoin = "round";
      c.lineWidth = 4;
      c.strokeStyle = C.s2;
      var name = short(g[0].label || g[0].owner, 24);
      c.strokeText(name, cx, bottom + 20);
      c.fillStyle = C.fg;
      c.fillText(name, cx, bottom + 20);
    });
    c.globalAlpha = 1;
  }

  function world(ev) {
    var rect = G.canvas.getBoundingClientRect();
    var sx = ev.clientX - rect.left, sy = ev.clientY - rect.top;
    return { sx: sx, sy: sy, x: (sx - G.w / 2 - G.view.x) / G.view.k, y: (sy - G.h / 2 - G.view.y) / G.view.k };
  }

  function hitNode(p) {
    for (var i = G.nodes.length - 1; i >= 0; i--) {
      var n = G.nodes[i];
      var wide = n.type === "source" || n.type === "sink" ? 1.5 : 1;
      if (Math.abs(p.x - n.x) <= n.r * wide + 4 && Math.abs(p.y - n.y) <= n.r + 4) {
        var dx = (p.x - n.x) / wide, dy = p.y - n.y;
        if (dx * dx + dy * dy <= (n.r + 4) * (n.r + 4) || n.type !== "player") return n;
      }
    }
    return null;
  }

  function hitEdge(p) {
    var best = null, bestD = 7 / G.view.k;
    G.edges.forEach(function (e) {
      var q = curve(e), px = q.ax, py = q.ay;
      for (var i = 1; i <= 16; i++) {
        var t = i / 16;
        var x = (1 - t) * (1 - t) * q.ax + 2 * (1 - t) * t * q.cx + t * t * q.bx;
        var y = (1 - t) * (1 - t) * q.ay + 2 * (1 - t) * t * q.cy + t * t * q.by;
        var vx = x - px, vy = y - py, wx = p.x - px, wy = p.y - py;
        var l2 = vx * vx + vy * vy || 1;
        var u = Math.max(0, Math.min(1, (wx * vx + wy * vy) / l2));
        var dx = px + vx * u - p.x, dy = py + vy * u - p.y;
        var d = Math.sqrt(dx * dx + dy * dy);
        if (d < bestD) { bestD = d; best = e; }
        px = x; py = y;
      }
    });
    return best;
  }

  function stat(box, label, value) {
    var s = el("div", "stat");
    s.appendChild(el("b", null, value));
    s.appendChild(el("span", null, label));
    box.appendChild(s);
  }

  function flowItem(list, color, name, amount, onClick) {
    var li = el("li");
    var sw = el("span", "sw");
    sw.style.background = color;
    li.appendChild(sw);
    li.appendChild(el("span", "nm", name));
    li.appendChild(el("span", "am", amount));
    li.addEventListener("click", onClick);
    list.appendChild(li);
  }

  function holderOf(n) { return n.owner.replace(/^[ps]:/, ""); }

  function showRecords(n) {
    closeGraph();
    showView("items", false);
    ["i-player", "i-place", "i-item"].forEach(function (id) { $(id).value = ""; });
    if (n.type === "storage") $("i-place").value = holderOf(n);
    else $("i-player").value = holderOf(n);
    if (G.data && !G.data.money) $("i-item").value = G.data.asset;
    itemSearch();
  }

  function panel(target) {
    var p = $("g-panel");
    if (!target) { p.classList.remove("show"); return; }
    p.replaceChildren();
    if (target.a) {
      var e = target;
      p.appendChild(el("h4", null, nodeName(e.a) + "  →  " + nodeName(e.b)));
      p.appendChild(el("p", "sub", (G.data.money ? walletName(e.name) : e.name) + ", " + when(e.first) + " to " + when(e.last)));
      var st = el("div", "stats");
      stat(st, "Total", num(e.amount));
      stat(st, "Times", num(e.count));
      p.appendChild(st);
      p.appendChild(el("p", "panel-label", e.count > e.ids.length ? "Latest " + e.ids.length + " of " + e.count : "Records"));
      var box = el("div");
      p.appendChild(box);
      api("api/rows?ids=" + encodeURIComponent(e.ids.join(","))).then(function (d) {
        rows(d).forEach(function (r) {
          var rec = el("div", "rec");
          var top = el("div");
          top.appendChild(amount(r));
          top.appendChild(document.createTextNode("  " + holder(r) + "  "));
          top.appendChild(el("span", "when", when(r.time)));
          rec.appendChild(top);
          var meta = [r.resource, r.event, r.where, r.reason, r.place].filter(Boolean).join("  ·  ");
          if (meta) rec.appendChild(el("div", "meta", meta));
          rec.addEventListener("click", function () { closeGraph(); openTrace(r.id); });
          rec.style.cursor = "pointer";
          rec.title = "Trace this record";
          box.appendChild(rec);
        });
      }).catch(function () {});
    } else {
      var n = target;
      p.appendChild(el("h4", null, nodeName(n)));
      var kind = { player: "Player", storage: "Storage", source: "Script that created it", sink: "Script that took it out" }[n.type] || n.type;
      p.appendChild(el("p", "sub", kind + (n.wallet ? ", " + walletName(n.wallet) : "") + (n.type === "player" ? ", " + holderOf(n) : "")));
      var st2 = el("div", "stats");
      stat(st2, "In", num(n.amountIn));
      stat(st2, "Out", num(n.amountOut));
      p.appendChild(st2);
      if (n.type === "player" || n.type === "storage") {
        var act = el("div", "actions");
        if (n.open) {
          var more = el("button", "btn btn-accent", "Expand from here");
          more.type = "button";
          more.addEventListener("click", function () {
            G.req.seeds = [n.owner].concat(G.req.seeds.filter(function (s) { return s !== n.owner; })).slice(0, 8);
            loadGraph();
          });
          act.appendChild(more);
        }
        var recs = el("button", "btn", "Records");
        recs.type = "button";
        recs.addEventListener("click", function () { showRecords(n); });
        act.appendChild(recs);
        p.appendChild(act);
      }
      var flows = G.edges.filter(function (e) { return e.a === n || e.b === n; }).sort(function (x, y) { return y.amount - x.amount; });
      if (flows.length) {
        p.appendChild(el("p", "panel-label", "Flows"));
        var list = el("ul", "flow-list");
        flows.slice(0, 40).forEach(function (e) {
          var out = e.a === n;
          var other = out ? e.b : e.a;
          flowItem(list, flowColor(e.name), (out ? "to " : "from ") + nodeName(other).replace(/^(from|to) /, ""), (out ? "-" : "+") + num(e.amount), function () { select(e); });
        });
        p.appendChild(list);
        if (flows.length > 40) p.appendChild(el("p", "sub", (flows.length - 40) + " smaller flows not listed"));
      }
    }
    p.scrollTop = 0;
    p.classList.add("show");
  }

  function select(t) {
    G.sel = t;
    panel(t);
    draw();
  }

  function setupCanvas() {
    if (G.canvas) return;
    G.canvas = $("g-canvas");
    G.ctx = G.canvas.getContext("2d");
    readColors();
    var resize = function () {
      var r = $("g-stage").getBoundingClientRect();
      G.dpr = window.devicePixelRatio || 1;
      G.w = r.width; G.h = r.height;
      G.canvas.width = Math.round(r.width * G.dpr);
      G.canvas.height = Math.round(r.height * G.dpr);
      if (G.nodes.length && !$("graph").hidden) fitView(false); else draw();
    };
    new ResizeObserver(resize).observe($("g-stage"));
    resize();

    G.canvas.addEventListener("pointerdown", function (ev) {
      var p = world(ev), n = hitNode(p);
      G.canvas.setPointerCapture(ev.pointerId);
      G.ptr = { node: n, sx: p.sx, sy: p.sy, vx: G.view.x, vy: G.view.y, moved: false };
      G.tween = null;
      if (G.morph) { G.morph = 0; G.nodes.forEach(function (m) { m.x = m.tx; m.y = m.ty; }); }
      if (n) n.fixed = true;
      G.canvas.classList.add("dragging");
    });
    G.canvas.addEventListener("pointermove", function (ev) {
      var p = world(ev), d = G.ptr;
      if (d) {
        if (Math.abs(p.sx - d.sx) + Math.abs(p.sy - d.sy) > 3) d.moved = true;
        if (d.node) {
          d.node.x = p.x; d.node.y = p.y;
          G.alpha = Math.max(G.alpha, 0.18);
          run();
        } else {
          G.view.x = d.vx + (p.sx - d.sx);
          G.view.y = d.vy + (p.sy - d.sy);
          draw();
        }
        return;
      }
      var h = hitNode(p) || hitEdge(p);
      if (h !== G.hover) {
        G.hover = h;
        G.canvas.classList.toggle("pointing", !!h);
        draw();
      }
    });
    var up = function (ev) {
      var d = G.ptr;
      G.ptr = null;
      G.canvas.classList.remove("dragging");
      if (!d) return;
      if (d.node) d.node.fixed = false;
      if (!d.moved) {
        var p = world(ev);
        select(d.node || hitEdge(p) || null);
      }
    };
    G.canvas.addEventListener("pointerup", up);
    G.canvas.addEventListener("pointercancel", up);
    G.canvas.addEventListener("pointerleave", function () { if (!G.ptr && G.hover) { G.hover = null; draw(); } });
    G.canvas.addEventListener("wheel", function (ev) {
      ev.preventDefault();
      var p = world(ev), k = G.view.k;
      var k2 = Math.max(0.25, Math.min(3, k * Math.exp(-ev.deltaY * 0.0015)));
      G.view.x = p.sx - G.w / 2 - (p.sx - G.w / 2 - G.view.x) * (k2 / k);
      G.view.y = p.sy - G.h / 2 - (p.sy - G.h / 2 - G.view.y) * (k2 / k);
      G.view.k = k2;
      G.tween = null;
      draw();
    }, { passive: false });
  }

  function graphNote(text) {
    $("g-note").hidden = !text;
    $("g-note").textContent = text || "";
  }

  function legend(money, asset) {
    var box = $("g-legend");
    box.replaceChildren();
    var add = function (label, color, cls) {
      var s = el("span");
      var i = el("i", cls || "flow");
      if (color) i.style.setProperty("--c", color);
      s.appendChild(i);
      s.appendChild(document.createTextNode(label));
      box.appendChild(s);
    };
    if (money) {
      add("Cash", G.colors.ok);
      add("Bank", G.colors.accent);
      add("Black money", G.colors.warn);
    } else {
      add(asset, G.colors.accent);
    }
    add("Player", null, "shape");
    add("Storage", null, "shape box");
    add("Script", null, "shape pill");
  }

  function loadGraph() {
    var p = new URLSearchParams();
    var r = G.req;
    if (r.id) p.set("id", r.id);
    if (r.player) p.set("player", r.player);
    if (r.place) p.set("place", r.place);
    if (r.asset) p.set("asset", r.asset);
    if (r.seeds.length) p.set("seeds", r.seeds.join("\n"));
    p.set("depth", $("g-depth").value);
    p.set("days", $("g-days").value);
    if ($("g-min").value) p.set("min", $("g-min").value);
    graphNote(G.nodes.length ? "" : "Building the network…");
    $("graph-sub").textContent = "Building…";
    api("api/graph?" + p.toString()).then(function (d) {
      r.asset = d.asset;
      $("graph-title").textContent = "Network: " + (d.money ? "money" : d.asset);
      var notes = [];
      if (d.truncated && d.truncated.nodes) notes.push("stopped at " + d.nodes.length + " nodes");
      if (d.truncated && d.truncated.rows) notes.push("record limit reached");
      if (d.truncated && d.truncated.perNode) notes.push("busy players or storages show only their newest records, pick fewer days to see all");
      if (d.truncated && d.truncated.depth) notes.push("more beyond " + d.depth + " hops, dots mark where Expand goes further");
      $("graph-sub").textContent = d.nodes.length + " nodes, " + d.edges.length + " flows, " + when(d.from) + " to " + when(d.to) + (notes.length ? ". " + notes.join(", ") : "");
      legend(d.money, d.asset);
      graphNote(d.edges.length ? "" : "No flows in this window. Try more days or more hops.");
      setData(d);
    }).catch(function (e) {
      var m = e.message;
      $("graph-sub").textContent = "";
      graphNote(m === "HTTP 409" ? "Another network is being built. Try again in a moment." : m === "HTTP 404" ? "That record was not found." : m === "HTTP 400" ? "Pick a record, a player or a place first." : "Could not build the network.");
    });
  }

  function openGraph(req) {
    G.req = { id: req.id || "", player: req.player || "", place: req.place || "", asset: req.asset || "", seeds: [] };
    G.nodes = []; G.edges = []; G.byKey = {}; G.groups = []; G.sel = null; G.hover = null;
    G.view = { x: 0, y: 0, k: 1 };
    $("graph").hidden = false;
    setupCanvas();
    readColors();
    panel(null);
    draw();
    loadGraph();
    $("graph-close").focus();
  }

  function closeGraph() {
    $("graph").hidden = true;
    if (G.raf) { cancelAnimationFrame(G.raf); G.raf = 0; }
    G.alpha = 0;
  }

  $("graph-close").addEventListener("click", closeGraph);
  $("graph-close-bg").addEventListener("click", closeGraph);
  $("g-apply").addEventListener("click", loadGraph);
  $("g-fit").addEventListener("click", function () { fitView(true); });
  $("g-min").addEventListener("keydown", function (e) { if (e.key === "Enter") loadGraph(); });
  $("i-network").addEventListener("click", function () {
    var player = $("i-player").value.trim(), place = $("i-place").value.trim();
    if (!player && !place) { toast("Enter a player or a place first"); return; }
    openGraph({ player: player, place: place, asset: $("i-item").value.trim() });
  });

  var cars = { loaded: false };

  function hex(n) { n = Number(n) || 0; return n ? "0x" + (n >>> 0).toString(16).toUpperCase() : "?"; }
  function modelText(name, hash) { return name || hex(hash); }
  function person(id, names) { return id ? (names && names[id]) || id : "?"; }
  function cash(n) { return "$" + num(n); }

  function carParams() {
    var p = new URLSearchParams();
    [["v-plate", "plate"], ["v-player", "player"], ["v-model", "model"], ["v-name", "name"]].forEach(function (x) {
      var v = $(x[0]).value.trim();
      if (v) p.set(x[1], v);
    });
    var from = $("v-from").value, to = $("v-to").value;
    if (from) p.set("from", Math.floor(new Date(from).getTime() / 1000));
    if (to) p.set("to", Math.floor(new Date(to).getTime() / 1000));
    return p.toString();
  }

  function origin(o) {
    if (!o) return "";
    if (o.action === "found") return "owned before history";
    return ["from " + (o.resource || "?"), o.reason, o.price ? cash(o.price) : ""].filter(Boolean).join("  ·  ");
  }

  function carRow(s, i, names) {
    var row = el("article", "row enter");
    row.style.setProperty("--i", Math.min(i, 20));
    var head = el("button", "row-head car-head");
    head.type = "button";
    var dot = el("span", "dot");
    dot.style.background = s.flags && s.flags.removed ? "var(--faint)" : s.flags && (s.flags.model || s.flags.plate || s.flags.refused || s.flags.suspect || s.flags.expired) ? "var(--warn)" : "var(--ok)";
    head.appendChild(dot);
    head.appendChild(el("span", "plate", s.plate));
    head.appendChild(el("span", "model", modelText(s.modelName, s.model)));
    var title = el("span", "title", s.flags && s.flags.removed ? "removed" : person(s.owner, names));
    if (s.name) title.appendChild(el("span", "peer", "  " + s.name));
    head.appendChild(title);
    head.appendChild(el("span", "who", origin(s.origin)));
    var tags = el("span", "tags");
    tags.appendChild(el("span", "chip", s.owners + (s.owners === 1 ? " owner" : " owners")));
    if (s.flags && s.flags.plate) tags.appendChild(el("span", "chip warn", "plate changed"));
    if (s.flags && s.flags.model) tags.appendChild(el("span", "chip warn", "model changed"));
    if (s.flags && s.flags.refused) tags.appendChild(el("span", "chip warn", "store refused"));
    if (s.flags && s.flags.suspect) tags.appendChild(el("span", "chip warn", "drive check"));
    if (s.flags && s.flags.expired && !s.flags.removed) tags.appendChild(el("span", "chip warn", "expired"));
    head.appendChild(tags);
    head.addEventListener("click", function () { openStory(s.vid); });
    row.appendChild(head);
    return row;
  }

  function carSearch() {
    cars.loaded = true;
    return api("api/vehicles?" + carParams()).then(function (data) {
      var list = (data && data.vehicles) || [];
      var box = $("v-list");
      box.replaceChildren();
      list.forEach(function (s, i) { box.appendChild(carRow(s, i, data.names)); });
      $("v-empty").hidden = list.length > 0;
    }).catch(function (e) { if (e.message.indexOf("HTTP") === 0) toast("Search failed"); });
  }

  function fields(detail) {
    var out = {};
    String(detail || "").split(";").forEach(function (part) {
      var i = part.indexOf("=");
      if (i > 0) out[part.slice(0, i)] = part.slice(i + 1);
    });
    return out;
  }

  function condition(f) {
    return [
      f.f !== undefined ? "fuel " + f.f + "%" : "",
      f.e !== undefined ? "engine " + f.e + "%" : "",
      f.b !== undefined ? "body " + f.b + "%" : "",
      f.at ? "at " + f.at.split(",").join(", ") : "",
    ];
  }

  var REFUSED = {
    model: "Store refused: a different model",
    copy: "Store refused: a second copy of this plate",
    parked: "Store refused: the car is already parked",
    not_issued: "Store refused: not the car the garage spawned",
    spawn_model: "Spawned car has a different model than the saved one",
  };

  var SUSPECT = {
    model: "Driven as a different model",
    copy: "Driven, a copy the garage did not spawn",
    parked: "Driven while parked in the garage",
    pound: "Driven while in the pound",
    shell: "Driven after it expired",
  };

  var RENT_END ={ time: "time ran out", "export": "ended by a script", passed: "passed on", replaced: "replaced" };

  function story(e, names) {
    var a = person(e.owner, names), b = person(e.other, names), f = fields(e.detail);
    var actor = e.other ? b : e.by ? a : "script " + (e.resource || "?");
    switch (e.action) {
      case "created": return ["Came from " + (e.resource || "?"), [e.reason, e.price ? cash(e.price) : "", "to " + a]];
      case "found": return ["Already owned by " + a + " when history started", []];
      case "owner": return ["Passed from " + b + " to " + a, [e.reason, e.price ? "fee " + cash(e.price) : ""]];
      case "rent": return ["Rented to " + b + " by " + a, [
        f.h ? f.h + "h" : "", Number(f.until) ? "until " + when(Number(f.until)) : "", e.price ? cash(e.price) : "",
        Number(f.fee) ? "owner fee " + cash(Number(f.fee)) : "", f.g && f.g !== "-" ? "returns to " + f.g : "",
      ]];
      case "rent_end": return ["Rental by " + b + " ended", [RENT_END[e.reason] || e.reason, f.g ? "back at " + f.g : ""]];
      case "rent_move": return ["Rental passed from " + person(e.prev, names) + " to " + b, []];
      case "plate": return ["Plate changed from " + e.prev + " to " + e.plate, [e.reason]];
      case "model": return ["Model changed from " + hex(e.prev) + " to " + modelText(e.modelName, e.model), [e.reason]];
      case "name": return ["Renamed from " + (e.prev || "no name") + " to " + (e.name || "no name"), [e.price ? cash(e.price) : ""]];
      case "impound": return ["Impounded", [e.reason]];
      case "release":
        if (e.reason === "script") return ["Moved out of the pound " + (e.prev || "") + " to " + (f.g || "?") + " by " + actor, []];
        return ["Taken out of the pound " + (e.prev || "") + " by " + actor, [f.g ? "at " + f.g : "", e.price ? cash(e.price) : ""].concat(condition(f))];
      case "pound_send": return ["Sent from the pound " + (e.prev || "") + " to " + (f.g || "?") + " by " + actor, [e.price ? cash(e.price) : ""]];
      case "out": return ["Taken out of " + (f.g || "?") + " by " + actor, [e.prev ? "was parked in " + e.prev : "", e.price ? cash(e.price) : ""].concat(condition(f))];
      case "in": return ["Stored in " + (f.g || "?") + " by " + actor, [e.reason === "auto" ? "auto store" : "", e.prev ? "garage before: " + e.prev : ""].concat(condition(f))];
      case "refused": return [(REFUSED[e.reason] || "Store refused") + " (" + b + ")", [e.prev ? "tried " + hex(e.prev) : "", "saved " + modelText(e.modelName, e.model)], true];
      case "suspect": return [(SUSPECT[e.reason] || "Driven, failed the drive check") + " by " + b, [e.prev ? "driven " + hex(e.prev) : "", "saved " + modelText(e.modelName, e.model)].concat(condition(f)), true];
      case "expired": return ["Expired at " + (f.g || "?"), [f.vault ? f.vault + (f.vault === "1" ? " trunk entry" : " trunk entries") + " moved to the vault" : "", f.lost ? f.lost + (f.lost === "1" ? " trunk entry" : " trunk entries") + " could not be moved" : ""], true];
      case "expiry":
        if (e.detail === "permanent") return ["Made permanent", []];
        return [e.prev && e.prev !== "none" ? "Expiry moved from " + when(Number(e.prev)) + " to " + when(Number(f.until)) : "Expiry set to " + when(Number(f.until)), []];
      case "removed": return ["Removed from the city", [e.reason, f.trunk === "wiped" ? "trunk wiped" : ""]];
    }
    return [e.action, []];
  }

  function paidAround(e, pays) {
    return pays.filter(function (p) {
      return p.resource === e.resource && Math.abs(p.time - e.time) <= 2 && (p.identifier === e.owner || p.identifier === e.other);
    });
  }

  function storyNode(e, i, n, names, pays) {
    var cls = i === 0 ? "origin" : "";
    if (i === n - 1) cls += " end";
    if (e.action === "out" || e.action === "in") cls += " move";
    var li = el("li", "pipe-node " + cls.trim());
    li.style.setProperty("--i", i);
    var rail = el("span", "pipe-rail");
    rail.appendChild(el("span", "pipe-dot"));
    li.appendChild(rail);
    var card = el("div", "pipe-card");
    if (i === 0) card.appendChild(el("div", "pipe-end-label", "Origin"));
    else if (i === n - 1) card.appendChild(el("div", "pipe-end-label", e.action === "removed" ? "Gone" : "Latest"));
    var said = story(e, names);
    var top = el("div", "pipe-top");
    top.appendChild(el("span", said[2] ? "pipe-who warn" : "pipe-who", said[0]));
    top.appendChild(el("span", "when", when(e.time)));
    card.appendChild(top);
    var meta = said[1].concat([e.plate, modelText(e.modelName, e.model), e.resource, e.event, e.by ? "player ID " + e.by : ""]).filter(Boolean).join("  ·  ");
    card.appendChild(el("div", "pipe-meta", meta));
    if (e.plateChanged && e.action !== "plate") card.appendChild(el("div", "story-warn", "Plate was " + e.plateChanged + " before this, changed outside the garage"));
    if (e.modelChanged && e.action !== "model") card.appendChild(el("div", "story-warn", "Model was " + hex(e.modelChanged) + " before this, changed outside the garage"));
    paidAround(e, pays).forEach(function (p) {
      var line = el("div", "story-pay");
      line.appendChild(amount(p));
      line.appendChild(document.createTextNode("  " + (p.char || p.identifier)));
      card.appendChild(line);
    });
    li.appendChild(card);
    return li;
  }

  var storyState = { data: null, moves: false };

  function byId(a, b) { return a.id.length - b.id.length || (a.id < b.id ? -1 : a.id > b.id ? 1 : 0); }

  function drawPipe() {
    var d = storyState.data;
    if (!d) return;
    var events = d.events || [], moves = d.moves || [];
    var list = storyState.moves && moves.length ? events.concat(moves).sort(byId) : events;
    var pipe = $("story-pipe");
    pipe.replaceChildren();
    list.forEach(function (e, i) { pipe.appendChild(storyNode(e, i, list.length, d.names || {}, d.payments || [])); });
    var btn = $("story-moves");
    btn.textContent = storyState.moves ? "Hide take-outs and stores" : "Show take-outs and stores";
    btn.setAttribute("aria-pressed", storyState.moves ? "true" : "false");
    $("story-moves-note").textContent = moves.length + (moves.length === 1 ? " move" : " moves") + (d.summary.movesCut ? ", newest " + moves.length + " kept here" : "");
  }

  $("story-moves").addEventListener("click", function () {
    storyState.moves = !storyState.moves;
    drawPipe();
  });

  function openStory(vid) {
    api("api/vehicle?vid=" + encodeURIComponent(vid)).then(function (d) {
      var s = d.summary, names = d.names || {}, events = d.events || [];
      storyState.data = d;
      $("story-title").textContent = s.plate + "  ·  " + modelText(s.modelName, s.model);
      $("story-sub").textContent = events.length + " events, " + s.owners + (s.owners === 1 ? " owner" : " owners") + ", " + when(s.first) + " to " + when(s.last);
      var facts = $("story-facts");
      facts.replaceChildren();
      var grid = el("div", "kv");
      kv(grid, "Vehicle ID", s.vid);
      kv(grid, "Plates", s.plates.join(", "));
      kv(grid, "Models", s.models.map(function (m) { return hex(m); }).join(", "));
      kv(grid, "Name", s.name);
      kv(grid, s.flags.removed ? "Last owner" : "Owner", s.owner && person(s.owner, names) + (names[s.owner] ? " (" + s.owner + ")" : ""));
      if (s.lastMove) {
        var lf = fields(s.lastMove.detail);
        kv(grid, "Last move", (s.lastMove.action === "out" ? "out of " : "into ") + (lf.g || "?") + ", " + when(s.lastMove.time));
      }
      facts.appendChild(grid);
      if (hist.on) {
        var ways = el("div", "people-chips");
        ways.appendChild(jump("Around plate " + s.plate, function () { closeStory(); openLink("plate:" + s.plate); }));
        if (s.owner) ways.appendChild(jump("Everything " + person(s.owner, names) + " did", function () { closeStory(); openPlayer(s.owner); }));
        facts.appendChild(ways);
      }
      $("story-bar").hidden = !(d.moves && d.moves.length);
      drawPipe();
      var shared = $("story-shared");
      shared.replaceChildren();
      shared.hidden = !(d.shared && d.shared.length);
      if (!shared.hidden) {
        shared.appendChild(el("h4", null, "Other cars that used these plates"));
        d.shared.forEach(function (o) {
          var b = el("button", "btn story-other", o.plate + "  ·  ID " + o.vid + "  ·  " + when(o.first) + " to " + when(o.last));
          b.type = "button";
          b.addEventListener("click", function () { openStory(o.vid); });
          shared.appendChild(b);
        });
      }
      $("story").hidden = false;
      $("story-close").focus();
    }).catch(function (e) { if (e.message.indexOf("HTTP") === 0) toast(e.message === "HTTP 404" ? "No history for that vehicle" : "Could not load the vehicle"); });
  }

  function closeStory() { $("story").hidden = true; }

  $("v-filters").addEventListener("submit", function (e) { e.preventDefault(); carSearch(); });
  $("story-close").addEventListener("click", closeStory);
  $("story-close-bg").addEventListener("click", closeStory);

  // Players: one player, or everything around a vault, a plate or a job. The address keeps which one, so Back and a copied link work
  var KINDS = [["all", "All"], ["logs", "Logs"], ["items", "Items"], ["money", "Money"], ["weapons", "Weapons"], ["cars", "Vehicles"]];

  function openPlayer(key, char) { go("player=" + encodeURIComponent(key) + (char ? "&char=" + encodeURIComponent(char) : "")); }
  function openLink(ref) { go("link=" + encodeURIComponent(ref)); }

  // How many steps of the page lie behind this address, kept with it so the Back of the browser counts too
  function depth() { return (window.history.state && window.history.state.depth) || 0; }

  function go(hash) {
    if (location.hash === "#" + hash) { route(); return; }
    hist.next = depth() + 1;
    location.hash = hash;
  }

  function route() {
    if (!state.key) return;
    window.RavenCity.close();
    var at = new URLSearchParams(location.hash.slice(1));
    if (at.has("items")) { itemsOf(at); return; }
    var player = at.get("player"), link = at.get("link");
    if (eco.on && (at.get("economy") || items.view === "economy" && !player && !link)) {
      ["trace", "graph", "story"].forEach(function (id) { $(id).hidden = true; });
      window.RavenEconomy.route(at);
      if (items.view !== "economy") showView("economy", true);
      return;
    }
    if (!hist.on) return;
    if (!player && !link) { subject(null); return; }
    ["trace", "graph", "story"].forEach(function (id) { $(id).hidden = true; });
    subject(player ? { player: player, char: at.get("char") || "" } : { link: link });
    showView("players", true);
    window.scrollTo(0, 0);
  }

  function dayChoices(h) {
    var box = $("s-days");
    var list = [1, 3, 7, 14, 30, 90, 180, 365].filter(function (d) { return d < h.maxDays && d !== h.days; }).concat([h.days, h.maxDays]);
    list = list.filter(function (d, i) { return list.indexOf(d) === i; }).sort(function (a, b) { return a - b; });
    box.replaceChildren();
    list.forEach(function (d) { box.appendChild(new Option(d === 1 ? "Last day" : "Last " + d + " days", d)); });
    hist.days = h.days;
    box.value = h.days;
  }

  function findPeople() {
    var q = $("p-q").value.trim();
    if (/^[\w-]+:/.test(q) && !/^(license2?|steam|discord|fivem|char\d+):/i.test(q)) { openLink(q); return; }
    hist.loaded = true;
    api("api/players?q=" + encodeURIComponent(q)).then(function (data) {
      var list = rows(data), box = $("p-list");
      box.replaceChildren();
      list.forEach(function (p, i) { box.appendChild(personRow(p, i)); });
      $("p-empty").hidden = list.length > 0;
    }).catch(function (e) { if (e.message.indexOf("HTTP") === 0) toast("Search failed"); });
  }

  function personRow(p, i) {
    var row = el("article", "row enter");
    row.style.setProperty("--i", Math.min(i, 20));
    var head = el("button", "row-head person-head");
    head.type = "button";
    var dot = el("span", "dot");
    dot.style.background = p.online ? "var(--ok)" : "var(--faint)";
    head.appendChild(dot);
    var title = el("span", "title", p.char_name || p.name || p.license);
    if (p.char_name && p.name) title.appendChild(el("span", "peer", "  " + p.name));
    head.appendChild(title);
    head.appendChild(el("span", "who", p.license));
    head.appendChild(el("span", "when", "seen " + when(p.last_seen)));
    head.appendChild(el("span", "chip event", p.online ? "online, id " + p.online : "offline"));
    head.addEventListener("click", function () { openPlayer(p.license); });
    row.appendChild(head);
    return row;
  }

  function subject(at) {
    hist.at = at;
    hist.ask += 1;
    $("p-find").hidden = !!at;
    $("p-one").hidden = !at;
    if (!at) return;
    hist.kind = "all";
    hist.category = "";
    ["s-q", "s-from", "s-to"].forEach(function (id) { $(id).value = ""; });
    ["s-chars", "s-watch", "s-charts", "s-facts"].forEach(function (id) { $(id).hidden = true; });
    $("s-days").hidden = !at.player;
    $("s-q").hidden = !at.player;
    $("s-filters").classList.toggle("dates-only", !at.player);
    $("s-title").textContent = at.link ? refText(at.link) : "";
    $("s-sub").textContent = at.link ? "Every log, item and car record that names it" : "";
    kinds();
    $("s-city").hidden = true;
    if (at.player) { window.RavenCity.wait(); overview(true); }
    timeline(false);
  }

  function kinds() {
    var box = $("s-kinds");
    box.replaceChildren();
    box.hidden = !hist.at.player;
    KINDS.forEach(function (k) {
      var b = el("button", "kind", k[1]);
      b.type = "button";
      b.setAttribute("role", "tab");
      b.setAttribute("aria-selected", k[0] === hist.kind && !hist.category ? "true" : "false");
      b.addEventListener("click", function () { hist.kind = k[0]; hist.category = ""; kinds(); timeline(false); });
      box.appendChild(b);
    });
    if (hist.category) {
      var c = el("button", "kind", hist.category);
      c.type = "button";
      c.setAttribute("role", "tab");
      c.setAttribute("aria-selected", "true");
      c.title = "Show everything again";
      c.addEventListener("click", function () { hist.category = ""; hist.kind = "all"; kinds(); timeline(false); });
      box.appendChild(c);
    }
  }

  function show(kind, category, q, from, to) {
    hist.kind = kind;
    hist.category = category || "";
    $("s-q").value = q || "";
    $("s-from").value = from ? local(from) : "";
    $("s-to").value = to ? local(to) : "";
    kinds();
    timeline(false);
    $("s-filters").scrollIntoView({ block: "start", behavior: matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth" });
  }

  function local(sec) { return when(sec).replace(" ", "T").slice(0, 16); }

  function lineParams(before) {
    var p = new URLSearchParams(), at = hist.at;
    if (at.link) p.set("ref", at.link);
    else {
      p.set("player", at.player);
      if (at.char) p.set("char", at.char);
      p.set("kind", hist.kind);
      if (hist.category) p.set("category", hist.category);
      var q = $("s-q").value.trim();
      if (q) p.set("q", q);
    }
    var from = $("s-from").value, to = $("s-to").value;
    if (from) p.set("from", Math.floor(new Date(from).getTime() / 1000));
    if (to) p.set("to", Math.floor(new Date(to).getTime() / 1000));
    if (before) p.set("before", before);
    return (at.link ? "api/link?" : "api/timeline?") + p.toString();
  }

  function carLine(r, i, names) {
    var said = story(r, names);
    var row = el("article", "row enter");
    row.style.setProperty("--i", Math.min(i, 20));
    var head = el("button", "row-head");
    head.type = "button";
    var dot = el("span", "dot");
    dot.style.background = said[2] ? "var(--warn)" : "var(--accent)";
    head.appendChild(dot);
    head.appendChild(el("span", "when", when(r.time)));
    head.appendChild(el("span", "title", said[0]));
    head.appendChild(el("span", "who", said[1].filter(Boolean).join("  ·  ")));
    head.appendChild(el("span", "chip event", r.plate));
    head.addEventListener("click", function () { openStory(r.vid); });
    row.appendChild(head);
    return row;
  }

  function timeline(older) {
    var last = hist.rows[hist.rows.length - 1];
    if (older && !last) return;
    var ask = older ? hist.ask : (hist.ask += 1);
    var box = $("s-list");
    if (!older) { box.classList.add("waiting"); $("s-empty").hidden = true; $("s-more").hidden = true; }
    api(lineParams(older ? last.id : "")).then(function (data) {
      if (ask !== hist.ask) return;
      var list = rows(data), day = older ? when(last.time).slice(0, 10) : "";
      if (!older) { box.replaceChildren(); hist.rows = []; }
      box.classList.remove("waiting");
      list.forEach(function (r, i) {
        var d = when(r.time).slice(0, 10);
        if (d !== day) { day = d; box.appendChild(el("h4", "day", new Date(r.time * 1000).toLocaleDateString("en-GB", { weekday: "long", day: "numeric", month: "long", year: "numeric" }))); }
        box.appendChild(r.type === "log" ? rowNode(r, i, true) : r.type === "item" ? itemRow(r, i) : carLine(r, i, data.names || {}));
      });
      hist.rows = hist.rows.concat(list);
      $("s-empty").hidden = hist.rows.length > 0;
      $("s-more").hidden = !data.more;
    }).catch(function (e) {
      if (ask !== hist.ask) return;
      box.classList.remove("waiting");
      if (e.message.indexOf("HTTP") === 0) toast("Could not load the history");
    });
  }

  var WATCH = {
    event: function (w) { return [(w.title || w.what) + ", " + num(w.n) + (w.n === 1 ? " time, " : " times, last ") + when(w.at), function () { show("logs", "", w.what); }]; },
    anticheat: function (w) { return [num(w.n) + (w.n === 1 ? " anti-cheat log, " : " anti-cheat logs, last ") + when(w.at), function () { show("logs", "anticheat"); }]; },
    hour: function (w) { return [num(w.n) + " came in within one hour, " + when(w.at), function () { show("money", "", "", w.at, w.at + 3599); }]; },
    from: function (w) { return [num(w.n) + " came from " + (w.char || w.who), function () { openPlayer(w.who); }]; },
    same: function (w) { return [w.n + (w.n === 1 ? " other license uses" : " other licenses use") + " the same Steam, Discord, FiveM or address", null]; },
  };

  function factRows(card, list, draw, shown, note) {
    if (!list.length) { if (note) card.appendChild(el("p", "muted", note)); return; }
    var box = el("div", "fact-rows");
    var fill = function (n) { box.replaceChildren(); list.slice(0, n).forEach(function (x) { box.appendChild(draw(x)); }); };
    fill(shown);
    card.appendChild(box);
    if (list.length > shown) {
      var all = false;
      var more = el("button", "fact-more", list.length - shown + " more");
      more.type = "button";
      more.addEventListener("click", function () {
        all = !all;
        card.classList.toggle("open", all);
        fill(all ? list.length : shown);
        more.textContent = all ? "Fewer" : list.length - shown + " more";
      });
      card.appendChild(more);
    }
  }

  function factCard(title, note, list, draw) {
    var card = el("section", "fact");
    card.appendChild(el("h4", null, title));
    factRows(card, list, draw, 6, note);
    return card;
  }

  function factRow(name, parts, fn) {
    var b = el("button", "fact-row");
    b.type = "button";
    var n = el("span", "fact-name", name);
    n.title = name;
    b.appendChild(n);
    parts.forEach(function (p) { if (p) b.appendChild(el("span", "delta " + (p[1] || ""), p[0])); });
    b.addEventListener("click", fn);
    return b;
  }

  function inOut(x) { return [x.got ? ["+" + num(x.got), "plus"] : null, x.gave ? ["-" + num(x.gave), "minus"] : null]; }

  function grouped(list, key, keep) {
    var by = {}, out = [];
    list.forEach(function (x) {
      var k = x[key];
      if (!by[k]) { by[k] = { got: 0, gave: 0, n: 0 }; keep.concat(key).forEach(function (f) { by[k][f] = x[f]; }); out.push(by[k]); }
      by[k].got += x.got; by[k].gave += x.gave; by[k].n += x.n;
    });
    return out.sort(function (a, b) { return b.got + b.gave - a.got - a.gave; });
  }

  // The city belongs to one character, without a choice it is the one used last
  function cityOf(chars, one, at) {
    var c = one || chars[0] || {}, several = chars.length > 1 && !one;
    window.RavenCity.load({ char: c.identifier, name: c.char_name || $("s-title").textContent, note: several ? "As " + (c.char_name || c.identifier) + ", the character used last. Choose another one above." : "" });
  }

  function overview(fresh) {
    var at = hist.at;
    var p = new URLSearchParams({ player: at.player, days: hist.days });
    if (at.char) p.set("char", at.char);
    if (eco.on) window.RavenEconomy.player($("s-charts"), at.char || at.player, hist.days);
    api("api/player?" + p.toString()).then(function (o) {
      if (at !== hist.at) return;
      var who = o.person || {}, chars = o.characters || [];
      var one = at.char && chars.filter(function (c) { return c.identifier === at.char; })[0];
      $("s-title").textContent = (one && one.char_name) || who.char_name || (chars[0] && chars[0].char_name) || who.name || o.key;
      $("s-sub").textContent = [who.name, o.online ? "online, id " + o.online : who.last_seen ? "seen " + when(who.last_seen) : "", who.first_seen ? "first seen " + when(who.first_seen) : ""].filter(Boolean).join("  ·  ");
      characters(chars, at);
      if (fresh) cityOf(chars, one, at);
      watch(o.watch || []);
      facts(o, who);
    }).catch(function (e) {
      if (at !== hist.at || locked(e)) return;
      if (fresh) window.RavenCity.load({});
      toast("Could not load the overview");
    });
  }

  function characters(chars, at) {
    var box = $("s-chars");
    box.replaceChildren();
    box.hidden = chars.length < 2;
    if (box.hidden) return;
    [{ identifier: "", char_name: "All characters" }].concat(chars).forEach(function (c) {
      var b = el("button", "btn", c.char_name || c.identifier);
      b.type = "button";
      b.setAttribute("aria-pressed", c.identifier === (at.char || "") ? "true" : "false");
      if (c.last_seen) b.title = c.identifier + ", seen " + when(c.last_seen);
      b.addEventListener("click", function () { openPlayer(at.player, c.identifier); });
      box.appendChild(b);
    });
  }

  function watch(list) {
    var box = $("s-watch");
    box.replaceChildren();
    box.hidden = !list.length;
    list.forEach(function (w) {
      if (!WATCH[w.code]) return;
      var said = WATCH[w.code](w);
      var b = el(said[1] ? "button" : "span", "watch-line", said[0]);
      if (said[1]) { b.type = "button"; b.addEventListener("click", said[1]); }
      box.appendChild(b);
    });
  }

  function facts(o, who) {
    var box = $("s-facts");
    box.replaceChildren();
    var ids = el("section", "fact");
    ids.appendChild(el("h4", null, "Accounts"));
    var grid = el("div", "kv");
    kv(grid, "License", o.license || o.key);
    (o.characters || []).forEach(function (c, i) { if (i < 4) kv(grid, i ? "" : "Identifier", c.identifier); });
    kv(grid, "Steam", who.steam);
    kv(grid, "Discord", who.discord);
    kv(grid, "FiveM", who.fivem);
    kv(grid, "Address", who.ip);
    ids.appendChild(grid);
    (o.same || []).slice(0, 4).forEach(function (s) {
      ids.appendChild(factRow("Same account: " + (s.char_name || s.name || s.license), [], function () { openPlayer(s.license); }));
    });
    box.appendChild(ids);

    box.appendChild(factCard("What they did", "No logs in these days.", o.counts || [], function (c) {
      return factRow(c.category, [[num(c.n)]], function () { show("logs", c.category); });
    }));
    var flows = o.flows || [];
    box.appendChild(factCard("Money by script", "No money moved in these days.", grouped(flows.filter(function (f) { return f.kind === "account"; }), "resource", []), function (f) {
      return factRow(f.resource, inOut(f), function () { show("money", "", f.resource); });
    }));
    box.appendChild(factCard("Items and weapons", "No items moved in these days.", grouped(flows.filter(function (f) { return f.kind !== "account"; }), "name", ["kind"]), function (f) {
      return factRow(f.name, inOut(f), function () { show(f.kind === "weapon" ? "weapons" : "items", "", f.name); });
    }));
    var people = {}, order = [];
    (o.peers || []).forEach(function (x) {
      var q = people[x.peer];
      if (!q) { q = people[x.peer] = { peer: x.peer, char: x.char, got: 0, gave: 0, n: 0 }; order.push(q); }
      q.n += x.n;
      if (x.kind === "account") { q.got += x.got; q.gave += x.gave; }
    });
    order.sort(function (a, b) { return b.got + b.gave - a.got - a.gave || b.n - a.n; });
    box.appendChild(factCard("Who and what they traded with", "Nobody in these days.", order, function (x) {
      var place = isPlace(x.peer);
      return factRow((place ? refText(x.peer) : x.char || x.peer) + ", " + x.n + (x.n === 1 ? " time" : " times"), inOut(x), function () { (place ? openLink : openPlayer)(x.peer); });
    }));
    box.appendChild(factCard("Busiest hours for money", "No money came in.", o.hours || [], function (h) {
      return factRow(when(h.time).slice(0, 16), [["+" + num(h.got), "plus"]], function () { show("money", "", "", h.time, h.time + 3599); });
    }));
    box.hidden = false;
  }

  function saveLines() {
    var lines = [["id", "time", "kind", "what", "detail", "player", "other", "script", "around"]];
    hist.rows.forEach(function (r) {
      var line = [r.id, when(r.time)];
      if (r.type === "log") line.push(r.category, r.title, r.message, who(r.actor), who(r.target), r.event, (r.refs || []).join(" "));
      else if (r.type === "item") line.push(r.kind, r.name, r.delta, holder(r), r.peerChar || r.peer, r.resource, r.place);
      else line.push("vehicle", r.action, r.reason, r.owner, r.other, r.resource, "plate:" + r.plate);
      lines.push(line);
    });
    saveAs("history-" + ($("s-title").textContent || "player"), lines);
  }

  // The first line names the columns
  function saveAs(name, lines) {
    if (lines.length < 2) { toast("Nothing to save"); return; }
    var cell = function (v) {
      v = String(v === undefined || v === null ? "" : v).replace(/\s*\n\s*/g, " ");
      if (/^[=+\-@\t]/.test(v) && isNaN(Number(v))) v = "'" + v;
      return '"' + v.replace(/"/g, '""') + '"';
    };
    var url = URL.createObjectURL(new Blob(["\ufeff" + lines.map(function (l) { return l.map(cell).join(","); }).join("\r\n")], { type: "text/csv" }));
    var a = el("a");
    a.href = url;
    a.download = name.replace(/[^\w\u0E00-\u0E7F-]+/g, "_") + ".csv";
    a.click();
    setTimeout(function () { URL.revokeObjectURL(url); }, 5000);
    toast(lines.length - 1 + " lines saved");
  }

  // What the Economy view needs of this page
  var eco = {
    on: false, api: api, go: go, toast: toast, save: saveAs, openLink: openLink, openPlayer: openPlayer, refText: refText,
    history: function () { return hist.on; },
    showTime: function (from, to) { show("money", "", "", from, to); },
    showItems: function (f) {
      var p = new URLSearchParams({ items: f.kind });
      ["item", "player", "resource", "from", "to"].forEach(function (k) { if (f[k]) p.set(k, f[k]); });
      go(p.toString());
    },
  };

  // What the city parts of a player need of this page
  var city = {
    api: api, locked: locked, el: el, when: when, num: num, cash: cash, hex: hex, toast: toast, show: show, factRows: factRows,
    openLink: openLink, openPlayer: openPlayer, openStory: openStory,
  };

  function itemsOf(at) {
    ["item", "player", "resource", "place"].forEach(function (k) { $("i-" + k).value = at.get(k) || ""; });
    $("i-kind").value = at.get("items");
    ["from", "to"].forEach(function (k) { $("i-" + k).value = Number(at.get(k)) ? local(Number(at.get(k))) : ""; });
    items.loaded = true;
    showView("items", true);
    window.scrollTo(0, 0);
    itemSearch();
  }

  $("p-filters").addEventListener("submit", function (e) { e.preventDefault(); findPeople(); });
  $("s-filters").addEventListener("submit", function (e) { e.preventDefault(); timeline(false); });
  $("s-more").addEventListener("click", function () { timeline(true); });
  $("s-save").addEventListener("click", saveLines);
  $("s-days").addEventListener("change", function () { hist.days = Number(this.value); overview(); });
  $("s-back").addEventListener("click", function () {
    if (depth() > 0) window.history.back(); else location.hash = "";
  });
  window.addEventListener("hashchange", function () {
    if (hist.next) { window.history.replaceState({ depth: hist.next }, ""); hist.next = 0; }
    route();
    if (!hist.at && !hist.loaded && items.view === "players") findPeople();
  });

  function moveSwitch(btn, animate) {
    var pill = document.querySelector(".switch-pill");
    if (!animate) pill.style.transition = "none";
    pill.style.transform = "translateX(" + btn.offsetLeft + "px)";
    pill.style.width = btn.offsetWidth + "px";
    if (!animate) { void pill.offsetWidth; pill.style.transition = ""; }
  }

  function showView(name, animate) {
    items.view = name;
    document.querySelectorAll(".switch-btn").forEach(function (b) {
      var on = b.getAttribute("data-view") === name;
      b.setAttribute("aria-selected", on ? "true" : "false");
      if (on) moveSwitch(b, animate);
    });
    var shown;
    ["logs", "items", "vehicles", "players", "economy"].forEach(function (v) {
      var box = $(v + "-view");
      box.hidden = v !== name;
      if (v === name) shown = box;
    });
    shown.classList.remove("view-enter");
    void shown.offsetWidth;
    shown.classList.add("view-enter");
    if (name === "items") {
      stopLive();
      if (!items.loaded) itemSearch();
    } else if (name === "vehicles") {
      stopLive();
      if (!cars.loaded) carSearch();
    } else if (name === "players") {
      stopLive();
      if (!hist.at && !hist.loaded) findPeople();
    } else if (name === "economy") {
      stopLive();
      window.RavenEconomy.show();
    } else {
      var t = document.querySelector('.tab[aria-selected="true"]');
      if (t) movePill(t, false);
    }
  }

  document.querySelectorAll(".switch-btn").forEach(function (b) {
    b.addEventListener("click", function () {
      var name = b.getAttribute("data-view"), economy = name === "economy";
      showView(name, true);
      // The address belongs to the view, so Back finds it again
      if (economy || /^#(economy|items)=/.test(location.hash)) {
        window.history.replaceState(window.history.state, "", economy ? "#" + window.RavenEconomy.address() : location.pathname + location.search);
      }
    });
  });
  $("i-filters").addEventListener("submit", function (e) { e.preventDefault(); itemSearch(); });
  $("i-more").addEventListener("click", itemOlder);
  $("trace-close").addEventListener("click", closeTrace);
  $("trace-close-bg").addEventListener("click", closeTrace);
  document.addEventListener("keydown", function (e) {
    if (e.key !== "Escape") return;
    if (!$("talk").hidden) { window.RavenCity.close(); return; }
    if (!$("trace").hidden) { closeTrace(); return; }
    if (!$("story").hidden) { closeStory(); return; }
    if (!$("graph").hidden) {
      if (G.sel) select(null); else closeGraph();
    }
  });

  function setTheme(t) {
    document.documentElement.setAttribute("data-theme", t);
    $("theme").textContent = t === "dark" ? "Light" : "Dark";
    localStorage.setItem(THEME, t);
    if (G.ctx) { readColors(); draw(); if (G.data) legend(G.data.money, G.data.asset); }
  }

  $("gate-form").addEventListener("submit", function (e) {
    e.preventDefault();
    state.key = $("gate-key").value.trim();
    sessionStorage.setItem(KEY, state.key);
    $("gate-key").value = "";
    open();
  });

  $("filters").addEventListener("submit", function (e) { e.preventDefault(); search(); });
  $("f-category").addEventListener("change", function () {
    state.category = this.value;
    var match = Array.prototype.find.call(document.querySelectorAll(".tab"), function (t) { return (t.textContent === "all" ? "" : t.textContent) === state.category; });
    if (match) match.click(); else search();
  });

  var searchBox = $("f-q").parentNode;
  $("f-q").addEventListener("input", function () { searchBox.classList.toggle("has-text", this.value !== ""); });
  $("f-clear").addEventListener("click", function () {
    searchBox.classList.add("dissolve");
    setTimeout(function () {
      $("f-q").value = "";
      searchBox.classList.remove("dissolve", "has-text");
      $("f-q").focus();
      search();
    }, 180);
  });

  $("more").addEventListener("click", older);
  $("logout").addEventListener("click", function () { lock(""); });
  $("theme").addEventListener("click", function () {
    setTheme(document.documentElement.getAttribute("data-theme") === "dark" ? "light" : "dark");
  });
  $("live").addEventListener("click", function () {
    if (state.live) return stopLive();
    this.setAttribute("aria-pressed", "true");
    state.live = setInterval(function () {
      if (document.hidden) return;
      poll();
      meta().catch(function () {});
    }, 5000);
  });
  window.addEventListener("resize", function () {
    var t = document.querySelector('.tab[aria-selected="true"]');
    if (t) movePill(t, false);
    var s = document.querySelector('.switch-btn[aria-selected="true"]');
    if (s) moveSwitch(s, false);
  });

  setTheme(localStorage.getItem(THEME) || "dark");
  if (state.key) open(); else lock("");
})();
