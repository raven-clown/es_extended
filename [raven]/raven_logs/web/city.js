(function () {
  "use strict";

  var $ = function (id) { return document.getElementById(id); };
  var app, may = {}, el, ask = 0;

  var CARDS = [["gang", "Gang"], ["job", "Job"], ["phone", "Phone"], ["police", "Police"], ["money", "Bank and bills"], ["vehicles", "Vehicles"]];
  var SHOWN = 4;

  function list(x) { return Array.isArray(x) ? x : []; }
  function day(sec) { return sec ? app.when(sec).slice(0, 10) : "?"; }
  function minute(sec) { return app.when(sec).slice(0, 16); }
  function count(n, one, many) { return app.num(n) + " " + (Number(n) === 1 ? one : many); }
  function joined(parts, by) { return parts.filter(Boolean).join(by || ", "); }

  function long(sec) {
    var h = Math.floor(sec / 3600), m = Math.floor(sec % 3600 / 60);
    if (h) return app.num(h) + " h" + (m ? " " + m + " min" : "");
    return m ? m + " min" + (sec % 60 && m < 5 ? " " + sec % 60 + " s" : "") : Math.floor(sec) + " s";
  }

  // The big line of a card, a button when there is something to open
  function now(card, name, note, fn, mark) {
    var box = el(fn ? "button" : "div", "city-now" + (mark ? " " + mark : ""));
    if (fn) { box.type = "button"; box.addEventListener("click", fn); }
    var top = el("span", "city-name", name);
    top.title = name;
    box.appendChild(top);
    var under = el("span", "city-note", note || "\u00a0");
    under.title = note || "";
    box.appendChild(under);
    card.appendChild(box);
    return box;
  }

  function line(name, note, side, fn, mark) {
    var b = el(fn ? "button" : "div", "city-row" + (mark ? " " + mark : ""));
    if (fn) { b.type = "button"; b.addEventListener("click", fn); }
    b.appendChild(el("span", "city-name", name));
    b.appendChild(el("span", "city-side", side || ""));
    b.appendChild(el("span", "city-note", note || "\u00a0"));
    b.title = joined([name, side, note], "\n");
    return b;
  }

  function swatch(box, color) {
    if (!/^#[0-9a-f]{6}$/i.test(color || "")) return;
    var s = el("i", "city-swatch");
    s.style.background = color;
    box.querySelector(".city-name").prepend(s);
  }

  var WHY = { left: "left", kicked: "kicked", disbanded: "the gang was disbanded", removed: "removed" };
  var draw = {};

  draw.gang = function (card, d) {
    var here = list(d.now), before = list(d.past);
    var openGang = function (g) { return g.id ? function () { app.openLink("gang:" + g.id); } : null; };
    var rank = function (g) { return joined([g.rank, g.reserve ? "reserve" : ""]); };
    var first = here[0];
    var box = first ? now(card, first.name + " [" + first.tag + "]", joined([rank(first), "since " + day(first.joined), count(first.members, "member", "members")]), openGang(first))
      : now(card, "In no gang", before.length ? "" : "And never was in one");
    if (first) swatch(box, first.color);
    app.factRows(card, here.slice(1).map(function (g) { return { g: g, here: true }; }).concat(before.map(function (g) { return { g: g }; })), function (x) {
      var g = x.g;
      var note = x.here ? joined([rank(g), "since " + day(g.joined)]) : joined([joined([WHY[g.why] || g.why, g.by ? "by " + g.by : ""], " "), g.reason], ": ");
      var row = line(g.name + " [" + g.tag + "]", note, x.here ? "now" : day(g.joined) + " to " + day(g.left), openGang(g));
      swatch(row, g.color);
      return row;
    }, SHOWN);
  };

  var HOW = { joined: "hired", rank: "new grade", kicked: "fired", left: "left", set: "set by staff" };

  function byWhom(r) {
    if (!r.how) return "the logs do not say who did it";
    if (!r.by) return r.how === "joined" ? "joined" : HOW[r.how] || r.how;
    return r.how === "set" ? "set by staff, " + r.by : (HOW[r.how] || r.how) + " by " + r.by;
  }

  draw.job = function (card, d) {
    var names = d.names || {};
    var job = function (name) { return (names[name] && names[name].label) || name || "?"; };
    var grade = function (name, n) { return (names[name] && names[name].grades && names[name].grades[n]) || (n === undefined || n === null ? "" : "grade " + n); };
    var full = function (name, n) { return joined([job(name), grade(name, n) === job(name) ? "" : grade(name, n)]); };
    var at = d.now;
    now(card, at ? full(at.job, at.grade) : "Unknown",
      list(d.duty).map(function (x, i) { return (i ? "" : "On duty ") + long(x.seconds) + " in " + count(x.days, "day", "days"); }).join(", "), at ? function () { app.openLink("job:" + at.job); } : null);
    app.factRows(card, list(d.rows), function (r) {
      var title = r.kind === "rank" ? job(r.job) + ": " + joined([r.gradeBefore === undefined ? "" : grade(r.before, r.gradeBefore), grade(r.job, r.grade)], " to ")
        : r.job ? (r.before ? job(r.before) + " to " : "") + full(r.job, r.grade) : "Out of " + job(r.before);
      return line(title, joined([byWhom(r), r.reason], ": "), minute(r.at), function () { app.show("logs", "", "", r.at - 60, r.at + 60); });
    }, SHOWN, "No change in the logs that are kept.");
  };

  draw.phone = function (card, d) {
    var before = list(d.before).filter(function (x) { return x.number; });
    now(card, d.number || "No phone", before.length ? "Before: " + before.map(function (x) { return x.number + " until " + day(x.at); }).join(", ")
      : d.number ? "Never changed in the logs that are kept" : "");
    app.factRows(card, list(d.people), function (p) {
      return line(p.name || p.number, joined([p.name ? p.number : "", p.last ? "last " + minute(p.last) : ""]),
        joined([p.messages ? count(p.messages, "message", "messages") : "", p.calls ? count(p.calls, "call", "calls") + (p.seconds ? ", " + long(p.seconds) : "") : ""]),
        p.identifier ? function () { app.openPlayer(p.identifier); } : null);
    }, SHOWN, "They talked to nobody.");
  };

  draw.police = function (card, d) {
    var wanted = list(d.wanted)[0];
    var name = d.left ? "In jail, " + long(d.left) + " left" + (wanted ? ", still wanted" : "") : wanted ? "Wanted" + (wanted.reason ? ": " + wanted.reason : "") : "Not wanted";
    now(card, name, d.times ? joined([count(d.times, "record", "records"), d.jailed ? app.num(d.jailed) + " min in jail" : "", d.fines ? app.cash(d.fines) + " in fines" : "", d.owed ? app.cash(d.owed) + " not paid" : ""]) : "Nothing on record",
      null, d.left || wanted ? "warn" : "");
    app.factRows(card, list(d.records), function (r) {
      var what = r.free ? "Released" : joined([count(r.charges, "charge", "charges"), r.fine ? app.cash(r.fine) : "", r.minutes ? app.num(r.minutes) + " min" : ""]);
      return line(what, joined([r.by ? "by " + r.by : "", r.note], ": "), day(r.at), function () { app.openLink("charge:" + r.id); });
    }, SHOWN);
  };

  draw.money = function (card, d) {
    var accounts = list(d.accounts), bills = list(d.bills);
    now(card, d.debt ? "Owes " + app.cash(d.debt) : d.bills ? "Owes nothing" : count(accounts.length, "account", "accounts"),
      joined([d.accounts && d.bills ? count(accounts.length, "account", "accounts") : "", d.bills ? count(d.open || bills.length, "open bill", "open bills") : ""]), null, d.debt ? "warn" : "");
    app.factRows(card, accounts.map(function (a) { return { account: a }; }).concat(bills.map(function (b) { return { bill: b }; })), function (x) {
      var a = x.account, b = x.bill;
      if (a) return line(a.name || "Account", "Account " + a.number, typeof a.balance === "number" ? app.cash(a.balance) : "shown while in the game", function () { app.openLink("account:" + a.number); });
      return line(b.reason || "Bill " + b.id, joined(["Bill " + b.id, b.by ? "from " + b.by : "", day(b.at)]), app.cash(b.owed || b.amount), function () { app.openLink("bill:" + b.id); });
    }, SHOWN);
  };

  draw.vehicles = function (card, d) {
    var cars = list(d.list);
    now(card, cars.length ? count(d.count, "vehicle", "vehicles") : "No vehicle", d.count > cars.length ? "The first " + cars.length + " are shown" : "");
    app.factRows(card, cars, function (c) {
      var where = c.pound ? "impounded" : c.out ? "out" : c.garage ? "in " + c.garage : "stored";
      return line(c.name || c.modelName || app.hex(c.model), joined([c.name ? c.modelName : "", c.rented ? "rented out" : "", c.expires ? "runs out " + day(c.expires) : "", where]), c.plate, function () {
        if (c.vid) app.openStory(c.vid); else app.openLink("plate:" + c.plate);
      }, c.pound ? "warn" : "");
    }, SHOWN);
  };

  function shell(name, title) {
    var card = el("section", "fact city-card");
    var head = el("div", "city-head");
    head.appendChild(el("h4", null, title));
    card.appendChild(head);
    card.setAttribute("data-part", name);
    return card;
  }

  function skeleton(card) {
    for (var i = 0; i < SHOWN + 1; i++) card.appendChild(el("span", "city-wait"));
  }

  function fill(box, build) {
    box.replaceChildren();
    CARDS.forEach(function (c) { if (seen(c[0])) box.appendChild(build(c[0], c[1])); });
  }

  // The buttons for calls and chats are on the card of the phone, also for a key that sees nothing else of it
  function seen(part) { return !!(may[part] || part === "phone" && (may.calls || may.messages)); }

  function talkButtons(card, who) {
    var tools = el("div", "city-tools");
    [["messages", "Chats"], ["calls", "Calls"]].forEach(function (t) {
      if (!may[t[0]]) return;
      var b = el("button", "btn", t[1]);
      b.type = "button";
      b.addEventListener("click", function () { openTalk(who, t[0]); });
      tools.appendChild(b);
    });
    card.querySelector(".city-head").appendChild(tools);
  }

  function cards() { return CARDS.some(function (c) { return seen(c[0]); }); }

  function wait() {
    var box = $("s-city");
    ask += 1;
    box.hidden = !cards();
    $("s-city-who").textContent = "\u00a0";
    fill($("s-city-cards"), function (name, title) { var card = shell(name, title); skeleton(card); return card; });
  }

  function load(who) {
    if (!cards() || !who.char) { $("s-city").hidden = true; return; }
    var mine = ask;
    $("s-city-who").textContent = who.note || "\u00a0";
    app.api("api/city?char=" + encodeURIComponent(who.char)).then(function (d) {
      if (mine !== ask) return;
      fill($("s-city-cards"), function (name, title) {
        var card = shell(name, title), part = d.parts[name];
        card.classList.add("city-in");
        if (name === "phone") talkButtons(card, who);
        if (part) draw[name](card, part);
        else if (!may[name]) card.appendChild(el("p", "muted", "Your key does not see the number."));
        else card.appendChild(el("p", "muted", "Could not be read, the server console says why."));
        return card;
      });
    }).catch(function (e) {
      if (mine !== ask || app.locked(e)) return;
      $("s-city").hidden = true;
      if (e.message !== "HTTP 404") app.toast("Could not load the page of the city");
    });
  }

  // Calls and chats, in one sheet that keeps its size
  var T = { who: null, tab: "", chat: null, ask: 0, rows: [], loaded: {} };

  function choose(name) {
    T.tab = name;
    ["messages", "calls"].forEach(function (t) {
      var b = $("talk-tab-" + t);
      b.hidden = !may[t];
      b.setAttribute("aria-selected", t === name ? "true" : "false");
      $("talk-" + t).hidden = t !== name;
    });
    $("talk-note").textContent = name === "messages" ? "Every chat you open is written to the log with your name." : "Also calls that were taken out of the list on the phone.";
    if (T.loaded[name]) return;
    T.loaded[name] = true;
    if (name === "messages") chats(); else calls("");
  }

  function openTalk(who, tab) {
    T = { who: who, tab: "", chat: null, ask: T.ask + 1, rows: [], loaded: {} };
    $("talk-title").textContent = "Phone of " + who.name;
    $("talk-chats").replaceChildren();
    $("talk-calls-list").replaceChildren();
    $("talk-calls-more").hidden = true;
    noChat("Choose a chat on the left.");
    choose(tab);
    $("talk").hidden = false;
    $("talk-close").focus();
  }

  // Nothing of a chat stays in the page behind the sheet
  function close() {
    if ($("talk").hidden) return;
    $("talk").hidden = true;
    T.ask += 1;
    T.rows = [];
    T.chat = null;
    ["talk-rows", "talk-chats", "talk-calls-list"].forEach(function (id) { $(id).replaceChildren(); });
  }

  function failed(mine, text) {
    return function (e) {
      if (mine === T.ask && !app.locked(e)) app.toast(e.message === "HTTP 403" ? "Your key may not read this" : text);
    };
  }

  function noChat(text) {
    $("talk-chat-name").textContent = "\u00a0";
    $("talk-chat-people").textContent = "\u00a0";
    $("talk-rows").replaceChildren(el("p", "talk-empty muted", text));
  }

  var KIND = { group: "Group", service: "Service" };

  function chats() {
    var mine = T.ask, box = $("talk-chats");
    app.api("api/chats?char=" + encodeURIComponent(T.who.char)).then(function (d) {
      if (mine !== T.ask) return;
      box.replaceChildren();
      list(d.rows).forEach(function (c) {
        var b = line(c.name || c.number || "Chat " + c.id, joined([KIND[c.kind] || (c.name ? c.number : ""), c.kind === "group" ? count(c.people, "person", "people") : "", count(c.messages, "message", "messages")]), c.last ? day(c.last) : "", function () {
          box.querySelectorAll("[aria-current]").forEach(function (x) { x.removeAttribute("aria-current"); });
          b.setAttribute("aria-current", "true");
          read(c);
        });
        box.appendChild(b);
      });
      if (!box.children.length) box.appendChild(el("p", "talk-empty muted", "No chats."));
    }).catch(failed(mine, "Could not load the chats"));
  }

  var SAID = {
    gone: function (r) { return r.unsent ? "Taken back, the text was not kept" : "Deleted"; },
    place: function (r) { return "Place: " + Number(r.x).toFixed(1) + ", " + Number(r.y).toFixed(1); },
    contact: function (r) { return "Contact: " + joined([r.name, r.number]); },
    event: function (r) { return joined([String(r.event || "").replace(/_/g, " "), r.text], ": "); },
    date: function (r) { return "Date: " + joined([r.text, r.starts ? minute(r.starts) : ""]); },
    account: function (r) { return "Bank account: " + r.account; },
    bill: function (r) { return "Bill of " + app.cash(r.amount) + (r.text ? ": " + r.text : ""); },
    paid: function (r) { return "Paid " + app.cash(r.amount) + (r.text ? ": " + r.text : ""); },
    due: function (r) { return "Bill to pay, " + app.cash(r.amount) + (r.text ? ": " + r.text : ""); },
    envelope: function () { return "Envelope with money"; },
  };

  function words(r) { return r.kind === "text" ? r.text || "" : r.kind === "picture" ? joined(["Picture", r.text], ": ") : SAID[r.kind] ? SAID[r.kind](r) : r.kind; }

  function picture(box, r) {
    if (r.image) {
      var img = el("img");
      // The size is known before the file is there, so the chat does not move when it comes or when it is gone
      var w = r.width || 240, h = r.height || 240, fit = Math.min(1, 280 / w, 320 / h);
      var sized = function (node) { node.style.width = Math.round(w * fit) + "px"; node.style.height = Math.round(h * fit) + "px"; return node; };
      img.alt = "Picture";
      img.src = r.image;
      img.addEventListener("error", function () { img.replaceWith(sized(el("span", "talk-lost", "The picture is gone"))); });
      sized(img);
      box.appendChild(img);
    } else if (/^https?:\/\//.test(r.link || "")) {
      var a = el("a", null, "Open the picture");
      a.href = r.link;
      a.target = "_blank";
      a.rel = "noreferrer noopener";
      box.appendChild(a);
    }
    if (r.text) box.appendChild(el("span", null, r.text));
  }

  function bubble(r, people, group, byId) {
    var from = people[r.from] || {}, own = from.identifier === T.who.char;
    if (r.kind === "event" || !r.from) {
      var mid = el("div", "talk-event", joined([from.name, words(r)], " "));
      mid.title = app.when(r.at);
      return mid;
    }
    var box = el("div", "talk-msg" + (own ? " own" : "") + (r.unsent ? " unsent" : ""));
    if (group && !own) {
      var name = el(from.identifier ? "button" : "span", "talk-from", joined([from.name || from.number || "?", from.left ? "left the group" : ""]));
      if (from.identifier) { name.type = "button"; name.addEventListener("click", function () { close(); app.openPlayer(from.identifier); }); }
      box.appendChild(name);
    }
    var body = el("div", "talk-body");
    if (r.ref && byId[r.ref]) body.appendChild(el("span", "talk-quote", words(byId[r.ref])));
    if (r.kind === "picture") picture(body, r); else body.appendChild(el("span", r.kind === "text" ? null : "talk-thing", words(r)));
    box.appendChild(body);
    var clock = function (sec) { return day(sec) === day(r.at) ? minute(sec).slice(11) : minute(sec); };
    var under = el("span", "talk-at", clock(r.at) + (r.unsent ? ", taken back " + clock(r.unsent) : ""));
    under.title = app.when(r.at);
    box.appendChild(under);
    return box;
  }

  function paint(c, d, keep) {
    var box = $("talk-rows"), under = box.scrollHeight - box.scrollTop, byId = {}, last = "";
    T.rows.forEach(function (r) { byId[r.id] = r; });
    box.replaceChildren();
    if (d.more) {
      var more = el("button", "btn talk-older", "Load older");
      more.type = "button";
      more.addEventListener("click", function () { more.disabled = true; read(c, T.rows[T.rows.length - 1].id); });
      box.appendChild(more);
    }
    T.rows.slice().reverse().forEach(function (r) {
      var at = day(r.at);
      if (at !== last) { last = at; box.appendChild(el("div", "talk-day", at)); }
      box.appendChild(bubble(r, d.people || {}, d.kind !== "pair", byId));
    });
    if (!T.rows.length) box.appendChild(el("p", "talk-empty muted", "No message is kept."));
    box.scrollTop = keep ? box.scrollHeight - under : box.scrollHeight;
  }

  function read(c, before) {
    var mine = T.ask, turn = T.turn = (T.turn || 0) + 1, box = $("talk-rows");
    T.chat = c.id;
    if (!before) box.classList.add("waiting");
    app.api("api/chat?char=" + encodeURIComponent(T.who.char) + "&chat=" + encodeURIComponent(c.id) + (before ? "&before=" + before : "")).then(function (d) {
      if (mine !== T.ask || turn !== T.turn) return;
      box.classList.remove("waiting");
      T.rows = before ? T.rows.concat(list(d.rows)) : list(d.rows);
      var people = Object.keys(d.people || {}).map(function (k) { return d.people[k].name || d.people[k].number; });
      $("talk-chat-name").textContent = c.name || c.number || "Chat " + c.id;
      $("talk-chat-people").textContent = people.join(", ") || "\u00a0";
      $("talk-chat-people").title = people.join(", ");
      paint(c, d, !!before);
    }).catch(function (e) {
      if (mine !== T.ask || turn !== T.turn) return;
      box.classList.remove("waiting");
      failed(mine, "Could not load the chat")(e);
      if (!before) noChat("This chat could not be opened.");
      var older = box.querySelector(".talk-older");
      if (older) older.disabled = false;
    });
  }

  var STATE = { out: "Called", "in": "Was called by", missed: "Missed a call from" };

  function calls(before) {
    var mine = T.ask, box = $("talk-calls-list"), more = $("talk-calls-more");
    more.disabled = true;
    app.api("api/calls?char=" + encodeURIComponent(T.who.char) + (before ? "&before=" + before : "")).then(function (d) {
      if (mine !== T.ask) return;
      list(d.rows).forEach(function (r) {
        T.lastCall = r.id;
        box.appendChild(line((STATE[r.state] || r.state) + " " + (r.name || r.number || "an unknown number"),
          joined([r.name ? r.number : "", r.hidden ? "number hidden" : "", r.removed ? "taken out of the list" : ""]),
          joined([minute(r.at), r.seconds ? long(r.seconds) : r.state === "missed" ? "" : "not answered"]),
          r.identifier ? function () { close(); app.openPlayer(r.identifier); } : null));
      });
      if (!box.children.length) box.appendChild(el("p", "talk-empty muted", "No calls."));
      more.disabled = false;
      more.hidden = !d.more;
    }).catch(function (e) { more.disabled = false; failed(mine, "Could not load the calls")(e); });
  }

  window.RavenCity = {
    // allowed is what the key of this reader sees, from api/meta
    start: function (page, allowed) {
      var fresh = !app;
      app = page;
      el = page.el;
      may = allowed || {};
      if (!fresh) return;
      $("talk-close").addEventListener("click", close);
      $("talk-close-bg").addEventListener("click", close);
      $("talk-calls-more").addEventListener("click", function () { calls(T.lastCall); });
      ["messages", "calls"].forEach(function (t) { $("talk-tab-" + t).addEventListener("click", function () { choose(t); }); });
    },
    wait: wait,
    load: load,
    close: close,
  };
})();
