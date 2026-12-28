// Shared by every page on wildcard.jtlab.cc: the header (navigation and a live online indicator), the footer, the
// server status (one fetch per page, refreshed every minute) and the pieces more than one page shows (the weekly
// event, the changelog). A page names itself with <body data-page="...">.
const Wildcard = (() => {
  const STATUS = "https://join.jtlab.cc/api/status";
  // The navigation (James, 23 Dec): pages grouped by what they are for. A row is a link [id, href, label], or a menu
  // [label, [links]].
  const NAV = [
    ["home", "./", "Home"],
    ["how-to-play", "how-to-play.html", "How to play"],
    ["Server info", [
      ["server", "server.html", "Status and settings"],
      ["leaderboards", "leaderboards.html", "Leaderboards"],
      ["changes", "changes.html", "Changes"],
      ["addons", "addons.html", "Addons"],
    ]],
    ["Wiki", [
      ["wiki", "wiki.html", "Wiki home"],
      ["wiki-abilities", "wiki.html#abilities", "Abilities"],
      ["wiki-talents", "wiki.html#talents", "Talents"],
      ["wiki-enchants", "wiki.html#enchants", "Mystic Enchants"],
      ["wiki-races", "wiki.html#races", "Races"],
      ["wiki-pets", "wiki.html#pets", "Pets"],
      ["wiki-guides", "wiki.html#guides", "Guides"],
    ]],
    ["Tools", [
      ["planner", "planner.html", "Build Planner"],
      ["sim", "sim.html", "Combat sim"],
    ]],
  ];

  function el(tag, attrs = {}, ...children) {
    const node = document.createElement(tag);
    for (const [key, value] of Object.entries(attrs)) {
      if (value === false || value === null || value === undefined) continue;
      if (key === "class") node.className = value;
      else node.setAttribute(key, value === true ? "" : value);
    }
    for (const child of children.flat(Infinity)) {
      if (child !== null && child !== undefined) node.append(child.nodeType ? child : String(child));
    }
    return node;
  }

  // A menu opens on a click or a tap, and closes on Escape, on a click elsewhere and when another one opens. The group
  // holding the current page is marked even while closed.
  function navigation(page) {
    const link = ([id, href, label]) => el("a", { href, "aria-current": id === page ? "page" : null }, label);
    const menus = [];
    const close = (except) => menus.forEach((m) => { if (m !== except) toggle(m, false); });
    const toggle = (m, open) => {
      m.button.setAttribute("aria-expanded", String(open));
      m.panel.hidden = !open;
    };
    const nav = el("nav", { class: "site-nav", "aria-label": "Site" }, NAV.map((row) => {
      if (!Array.isArray(row[1])) return link(row);
      const [label, links] = row;
      const id = "menu-" + label.toLowerCase().replace(/\W+/g, "-");
      const menu = {
        button: el("button", { type: "button", "aria-expanded": "false", "aria-controls": id,
          class: links.some((l) => l[0] === page) ? "current" : null }, label),
        panel: el("div", { class: "menu", id, hidden: true }, links.map(link)),
      };
      menus.push(menu);
      menu.button.addEventListener("click", () => {
        const open = menu.panel.hidden;
        close(menu);
        toggle(menu, open);
      });
      menu.panel.addEventListener("click", (e) => { if (e.target.closest("a")) close(); });  // a link within the same page
      return el("div", { class: "nav-group" }, menu.button, menu.panel);
    }));
    nav.addEventListener("keydown", (e) => {
      const open = menus.find((m) => !m.panel.hidden);
      if (e.key !== "Escape" || !open) return;
      close();
      open.button.focus();
    });
    document.addEventListener("click", (e) => { if (!e.target.closest(".nav-group")) close(); });
    nav.addEventListener("focusout", (e) => { if (e.relatedTarget && !nav.contains(e.relatedTarget)) close(); });
    return nav;
  }

  // Header and footer. Each page builds its header from an inline script right after <body>, before any content is
  // drawn (4 Dec: built on DOMContentLoaded, the page first drew without it, then the header arrived and pushed the
  // title and everything else down, a jiggle and a flash on every load). The footer waits for the whole page.
  function header() {
    if (document.querySelector(".site-header")) return;
    const page = document.body.dataset.page;
    const nav = navigation(page);
    const pill = el("a", { class: "pill", id: "live", href: "server.html", title: "Server status" },
      el("span", { class: "dot" }), "Checking...");
    const header = el("header", { class: "site-header" },
      el("div", { class: "inner" },
        el("a", { class: "brand", href: "./" }, el("span", { class: "mark", "aria-hidden": "true" }, "W"), "Wildcard"),
        nav, pill));
    document.body.prepend(header);
    // The header's height changes with the window (its links wrap), so the things that stick below it, and the
    // place a section link lands, follow --header-h. 0 where the header does not stick (a phone).
    const measure = () => document.documentElement.style.setProperty("--header-h",
      (getComputedStyle(header).position === "sticky" ? Math.ceil(header.getBoundingClientRect().height) : 0) + "px");
    measure();
    window.addEventListener("resize", measure);
    if (window.ResizeObserver) new ResizeObserver(measure).observe(header);
  }
  function footer() {
    document.body.append(el("footer", { class: "site-footer" },
      el("div", { class: "inner" },
        el("span", {}, "Wildcard: James's World of Warcraft server."),
        el("span", {}, el("a", { href: "https://join.jtlab.cc" }, "Create an account"), " · ",
          el("a", { href: "how-to-play.html" }, "How to play"), " · Restarts nightly at 4:00 am Sydney time"))));
  }

  // Status: one request shared by everything on the page.
  let statusPromise = null;
  const listeners = [];
  function status() {
    if (!statusPromise) {
      statusPromise = fetch(STATUS, { cache: "no-store" }).then((r) => {
        if (!r.ok) throw new Error(r.status);
        return r.json();
      });
      statusPromise.catch(() => {});
    }
    return statusPromise;
  }
  function onStatus(callback) {
    listeners.push(callback);
    status().then(callback, () => callback(null));
  }
  function refresh() {
    statusPromise = null;
    status().then((s) => listeners.forEach((f) => f(s)), () => listeners.forEach((f) => f(null)));
  }

  function players(s) {
    return typeof s.players === "number" ? s.players : null;
  }
  function bots(s) {
    const real = players(s);
    return typeof s.characters === "number" && real !== null ? Math.max(0, s.characters - real) : null;
  }

  function showPill(s) {
    const pill = document.getElementById("live");
    if (!pill) return;
    pill.textContent = "";
    const dot = el("span", { class: "dot" });
    if (!s) {
      pill.append(dot, "Status unavailable");
      return;
    }
    if (s.world) {
      dot.classList.add("up");
      const n = players(s);
      pill.append(dot, el("b", {}, "Online"), n === null ? "" : ` · ${n} playing`);
    } else {
      dot.classList.add("down");
      pill.append(dot, el("b", {}, s.login ? "Restarting" : "Offline"));
    }
  }

  // The weekly event: name, countdown, the coming weeks and the bonuses. compact leaves out the timeline.
  function untilText(ms) {
    const minutes = Math.max(0, Math.floor(ms / 60000));
    const d = Math.floor(minutes / 1440), h = Math.floor(minutes / 60) % 24, m = minutes % 60;
    const s = Math.max(0, Math.floor(ms / 1000)) % 60;
    if (d) return `${d}d ${h}h ${m}m`;
    if (h) return `${h}h ${m}m ${String(s).padStart(2, "0")}s`;
    return `${m}m ${String(s).padStart(2, "0")}s`;
  }
  function whenText(ms) {
    return new Date(ms).toLocaleString(undefined, { weekday: "short", day: "numeric", month: "short",
      hour: "numeric", minute: "2-digit" });
  }

  const events = [];
  function renderEvent(box, w, { compact = false } = {}) {
    box.textContent = "";
    if (!w || !w.current) {
      box.append(el("p", { class: "note" }, "No event this week."));
      return;
    }
    const entry = { box, w, big: el("strong"), small: el("span"), fill: null, pin: null };
    box.append(el("p", { class: "event-name" }, (w.active ? "" : "Coming up: ") + w.current.title),
      el("div", { class: "countdown" }, entry.big, entry.small));
    if (!compact) {
      const weeks = w.weeks && w.weeks.length ? w.weeks : [w.current, w.next].filter(Boolean);
      box.append(el("div", { class: "timeline", role: "list" }, weeks.map((week, n) => {
        const bar = el("div", { class: "bar" });
        if (n === 0) {
          entry.fill = el("div", { class: "fill" });
          entry.pin = el("div", { class: "pin" });
          bar.append(entry.fill, entry.pin);
        }
        return el("div", { class: "week" + (n === 0 ? " now" : ""), role: "listitem" }, bar,
          el("b", {}, week.title), el("small", {}, n === 0 && w.active ? "Now" : week.friday));
      })));
    }
    box.append(el("ul", { class: "boosts" }, (w.current.boosts || []).map((b) => el("li", {}, b))));
    const old = events.findIndex((e) => e.box === box);
    if (old >= 0) events.splice(old, 1);
    events.push(entry);
    tick();
  }
  function tick() {
    const now = Date.now();
    for (const e of events) {
      const { w } = e;
      if (!w.current.endsAt) continue;
      const start = w.current.startsAt, end = w.current.endsAt;
      if (now < start) {
        e.big.textContent = "Starts in " + untilText(start - now);
        e.small.textContent = whenText(start);
      } else if (now < end) {
        e.big.textContent = untilText(end - now) + " left";
        e.small.textContent = w.next ? `then ${w.next.title}, ${whenText(w.next.startsAt || end)}` : `ends ${whenText(end)}`;
      } else {
        e.big.textContent = "Changing over...";
        e.small.textContent = "";
        if (now - end > 5000 && now - end < 7000) refresh();
      }
      const done = Math.min(100, Math.max(0, (now - start) / (end - start) * 100));
      if (e.fill) e.fill.style.width = done + "%";
      if (e.pin) { e.pin.style.left = done + "%"; e.pin.hidden = now < start; }
    }
  }

  // The changelog the publish step writes next to the pages (launcher/Changelog.ps1): the last week of changes, by
  // day, then by area (sections), then by class or group. Older changelog.json files have sections without groups, or
  // plain text items only; they become one untitled group.
  let changesPromise = null;
  const list = (x) => (Array.isArray(x) ? x : (x ? [x] : []));
  const changeEntry = (i) => ({ type: i.type || "", subject: i.subject || i.text, detail: i.detail || "",
                                note: i.note || "", change: i.change || null, condition: i.condition || "" });
  function changes() {
    if (!changesPromise) {
      changesPromise = fetch("changelog.json", { cache: "no-store" }).then((r) => r.json()).then((log) => {
        return list(log.days).map((day) => {
          const sections = day.sections ? list(day.sections).map((s) => ({ type: s.type, heading: s.heading,
            groups: s.groups ? list(s.groups).map((g) => ({ heading: g.heading || "", items: list(g.items).map(changeEntry) }))
                             : [{ heading: "", items: list(s.items).map(changeEntry) }] }))
            : [{ type: "", heading: "", groups: [{ heading: "", items: list(day.items).map((i) => changeEntry({ text: i.text || i })) }] }];
          for (const s of sections) s.items = s.groups.flatMap((g) => g.items.map((i) => Object.assign({ group: g.heading }, i)));
          return { label: day.label || day.date, sections, hidden: day.behindTheScenes || 0,
                   items: sections.flatMap((s) => s.items.map((i) => Object.assign({ area: s.type, heading: s.heading }, i))) };
        });
      });
    }
    return changesPromise;
  }

  // One change as a dot point, written the way hotfix notes are: a plain sentence, the ability or system first in
  // bold, numbers in blue, and for a balance change the new value highlighted with an arrow and the old one muted.
  function withNumbers(text) {
    const parts = String(text).split(/(\d+(?:\.\d+)?%?)/);
    return parts.map((part, i) => (i % 2 ? el("b", { class: "change-num" }, part) : part));
  }
  const sentenceEnd = (text) => (/[.!?)]$/.test(text) ? "" : ".");
  function changeItem(item) {
    const li = el("li", { class: "change" + (item.type ? " " + item.type : "") });
    const c = item.change;
    // A wiki page's own history leaves the subject out: it is the page's title.
    const lead = (subject) => (subject ? [el("b", { class: "change-subject" }, subject), ": "] : []);
    if (item.condition) li.append(el("i", { class: "change-when" }, "[" + item.condition + "]"), " ");
    if (c && c.before && c.after) {
      const arrow = c.direction === "up" ? "\u25B2 " : c.direction === "down" ? "\u25BC " : "";
      const verb = c.direction === "up" ? " increased to " : c.direction === "down" ? " reduced to " : " now ";
      const capital = (text) => text.charAt(0).toUpperCase() + text.slice(1);
      const stat = c.stat ? capital(c.stat) + verb : capital(verb.trim()) + " ";
      li.append(...lead(item.subject), stat,
                el("span", { class: "change-new" }, arrow + c.after), " ",
                el("span", { class: "change-old" }, "(was " + c.before + ")"), ".");
    } else if (item.detail) {
      li.append(...lead(item.subject), ...withNumbers(item.detail),
                sentenceEnd(item.detail));
    } else li.append(...withNumbers(item.subject), sentenceEnd(item.subject));
    if (item.note) li.append(el("div", { class: "note change-note" }, "Developers' notes: " + item.note));
    return li;
  }

  // Spell tooltips, as the game shows them: enchant-tooltips.json and pet-tooltips.json, with icons/<name>.png.
  // Made on the VM from the server's spell data and the client's icons (launcher/tooltips/build_spell_data.py).
  // Every piece of text goes in with textContent.
  const tipFiles = {};
  function tooltips(file) {
    if (!tipFiles[file]) {
      tipFiles[file] = fetch(file, { cache: "no-store" }).then((r) => {
        if (!r.ok) throw new Error(r.status);
        return r.json();
      });
      tipFiles[file].catch(() => {});
    }
    return tipFiles[file];
  }

  function icon(name, size = 36) {
    const img = el("img", { class: "spell-icon", width: size, height: size, alt: "", loading: "lazy",
                            src: "icons/" + (name || "inv_misc_questionmark") + ".png" });
    img.onerror = () => { img.onerror = null; img.src = "icons/inv_misc_questionmark.png"; };
    return img;
  }

  function tipLines(lines) {
    return lines.map((line) => {
      const p = el("p", { class: line.length ? "" : "gap" });
      for (const [text, style] of line) {
        if (!style) p.append(text);
        else if (style === "note") p.append(el("span", { class: "tip-note" }, text));
        else {
          const span = el("span", {}, text);
          span.style.color = "#" + style;
          p.append(span);
        }
      }
      return p;
    });
  }

  // A tooltip card. extra: { quality: "legendary", qualityLabel, limit: 1, rank: 2 (a talent's rank), facts: [..],
  // source: "where it comes from" }
  function tipCard(tip, extra = {}) {
    const ranks = tip.ranks || [];
    const rank = ranks.length ? Math.min(Math.max(extra.rank || ranks.length, 1), ranks.length) : 0;
    const card = el("div", { class: "tip-card" },
      el("div", { class: "tip-head" }, icon(tip.icon, 40),
        el("div", {}, el("div", { class: "tip-name " + (extra.quality || "") }, extra.name || tip.name),
          extra.qualityLabel ? el("div", { class: "tip-sub" }, extra.qualityLabel) : null,
          rank ? el("div", { class: "tip-sub" }, `Rank ${rank} of ${ranks.length}`) : null)));
    for (const fact of extra.facts || []) card.append(el("div", { class: "tip-sub" }, fact));
    for (const name of tip.req || []) card.append(el("div", { class: "tip-req" }, "Requires " + name));
    for (const name of tip.unlock || []) card.append(el("div", { class: "tip-req" }, "Unlocked by " + name));
    card.append(el("div", { class: "tip-body" }, tipLines(rank ? ranks[rank - 1] : tip.lines || [])));
    if (extra.subsLabel && (tip.subs || []).length) card.append(el("div", { class: "tip-sub tip-embed" }, extra.subsLabel));
    for (const sub of tip.subs || []) {
      card.append(el("div", { class: extra.subsLabel ? "tip-embed flat" : "tip-embed" },
        el("div", { class: "tip-head small" }, icon(sub.icon, 22), el("div", { class: "tip-name" }, sub.name)),
        ...(sub.req || []).map((name) => el("div", { class: "tip-req" }, "Requires " + name)),
        el("div", { class: "tip-body" }, tipLines(sub.lines || []))));
    }
    if (tip.change) card.append(el("div", { class: "tip-change" }, el("b", {}, "Changed on Wildcard: "), tip.change));
    if (tip.note) card.append(el("div", { class: "tip-change" }, tip.note));
    if (tip.where) card.append(el("div", { class: "tip-where" }, el("b", {}, "Ascension's hint: "), tip.where));
    if (extra.source) card.append(el("div", { class: "tip-change" }, extra.source));
    if (extra.limit) card.append(el("div", { class: "tip-limit" },
      extra.limit === 1 ? "One per character" : "Up to " + extra.limit + " per character"));
    return card;
  }

  // One floating tooltip for the page: hover or keyboard focus shows it, and a tap toggles it on a phone.
  let floating = null;
  let owner = null;
  function hideTip() {
    if (floating) floating.remove();
    floating = null;
    owner = null;
  }
  function showTip(node, make, pinned = false) {
    hideTip();
    owner = node;
    floating = el("div", { class: "tip-float" + (pinned ? " pinned" : ""), role: "tooltip" }, make());
    floating.addEventListener("click", (event) => event.stopPropagation());
    document.body.append(floating);
    const box = node.getBoundingClientRect();
    const w = floating.offsetWidth;
    const h = floating.offsetHeight;
    let left = Math.min(box.left, window.innerWidth - w - 8);
    let top = box.bottom + 6;
    if (top + h > window.innerHeight - 8 && box.top - h - 6 > 8) top = box.top - h - 6;
    floating.style.left = Math.max(8, left) + "px";
    floating.style.top = Math.max(8, top) + "px";
  }
  function attachTip(node, make) {
    node.tabIndex = 0;
    node.classList.add("has-tip");
    node.addEventListener("mouseenter", () => showTip(node, make));
    node.addEventListener("mouseleave", () => { if (floating && !floating.classList.contains("pinned")) hideTip(); });
    node.addEventListener("focus", () => showTip(node, make));
    node.addEventListener("blur", () => { if (floating && !floating.classList.contains("pinned")) hideTip(); });
    node.addEventListener("click", (event) => {
      event.stopPropagation();
      // A tap pins it, so a long one can be scrolled on a phone; tap again or anywhere else to close.
      if (owner === node && floating && floating.classList.contains("pinned")) hideTip(); else showTip(node, make, true);
    });
  }
  document.addEventListener("click", hideTip);
  document.addEventListener("scroll", hideTip, { passive: true });
  document.addEventListener("keydown", (event) => { if (event.key === "Escape") hideTip(); });

  document.addEventListener("DOMContentLoaded", () => {
    header();
    footer();
    onStatus(showPill);
    setInterval(refresh, 60000);
    setInterval(tick, 1000);
  });


  // ---- The build a player is putting together, shared by every page (kept in this browser) ------------------------
  // A Wildcard character has 4 starting abilities, 6 ability cards and 6 talent cards it chooses, and then whatever
  // abilities and talents it is lucky enough to roll. Beside the build is a planning list with no limit: whatever a
  // player likes goes there first, and anything that would go past a limit lands there instead of being refused
  // (James, 5 Dec: find what you like, then make your build). Pages add and remove picks here; the bar at the top of each page
  // shows what is chosen and what is left, and planner.html (the Build Planner) is the overview. build-rules.json (made on
  // the server each night) says what each entry is, the enchant caps and each enchant's quality.
  const BUILD_KEY = "wildcard-build";
  const QUALITY_NAMES = ["Uncommon", "Rare", "Epic", "Legendary"];
  const SLOTS = { starting: 4, abilityCards: 6, talentCards: 6 };
  const TALENT = 1, STARTER = 2, TAME = 4;
  const buildListeners = [];
  let rulesPromise = null;

  function blankBuild() {
    return { name: "", race: "", family: 0, familyName: "", starters: [0, 0, 0, 0], abilities: [], talents: [],
             luckyAbilities: [], luckyTalents: [], enchants: [], plan: [], planEnchants: [] };
  }

  function encodeBuild(b) {
    const compact = { n: b.name, r: b.race, f: b.family, fn: b.familyName || "", s: b.starters, a: b.abilities,
                      t: b.talents, xa: b.luckyAbilities, xt: b.luckyTalents, e: b.enchants, p: b.plan || [],
                      pe: b.planEnchants || [] };
    const bytes = new TextEncoder().encode(JSON.stringify(compact));
    return btoa(String.fromCharCode(...bytes)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
  }

  function decodeBuild(text) {
    try {
      const raw = atob(String(text).replace(/-/g, "+").replace(/_/g, "/"));
      const c = JSON.parse(new TextDecoder().decode(Uint8Array.from(raw, (ch) => ch.charCodeAt(0))));
      const nums = (list) => (Array.isArray(list) ? list : []).map(Number).filter((n) => n > 0);
      const ranked = (list) => (Array.isArray(list) ? list : []).filter((t) => Array.isArray(t) && Number(t[0]) > 0)
        .map((t) => [Number(t[0]), Number(t[1]) || 1]);
      const starters = (Array.isArray(c.s) ? c.s : []).slice(0, SLOTS.starting).map((n) => Number(n) || 0);
      while (starters.length < SLOTS.starting) starters.push(0);
      return { name: String(c.n || "").slice(0, 40), race: String(c.r || ""), family: Number(c.f) || 0,
               familyName: String(c.fn || "").slice(0, 40), starters, abilities: nums(c.a).slice(0, SLOTS.abilityCards),
               talents: ranked(c.t).slice(0, SLOTS.talentCards), luckyAbilities: nums(c.xa), luckyTalents: ranked(c.xt),
               enchants: nums(c.e), plan: [...new Set(nums(c.p))].slice(0, 200),
               planEnchants: [...new Set(nums(c.pe))].slice(0, 200) };
    } catch (error) {
      return null;
    }
  }

  function loadBuild() {
    let text = null;
    try { text = localStorage.getItem(BUILD_KEY); } catch (error) { /* private browsing */ }
    return (text && decodeBuild(text)) || blankBuild();
  }

  function saveBuild(b) {
    // A remembered pet family goes when the taming ability does.
    if (rulesNow && (b.family || b.familyName) && !abilityIds(b).some((a) => flagsOf(rulesNow, a) & TAME)) {
      b.family = 0;
      b.familyName = "";
    }
    delete b.note;
    try { localStorage.setItem(BUILD_KEY, encodeBuild(b)); } catch (error) { /* private browsing */ }
    for (const listener of buildListeners) listener(b);
  }

  let rulesNow = null;  // the rules once they have loaded, for the checks that cannot wait
  function buildRules() {
    if (!rulesPromise) {
      rulesPromise = fetch("build-rules.json", { cache: "no-store" }).then((r) => {
        if (!r.ok) throw new Error(r.status);
        return r.json();
      }).then((rules) => { rulesNow = rules; return rules; });
      rulesPromise.catch(() => { rulesPromise = null; });
    }
    return rulesPromise;
  }

  function flagsOf(rules, id) { return (rules.entries || {})[id] || 0; }
  function abilityIds(b) { return [...b.starters.filter(Boolean), ...b.abilities, ...b.luckyAbilities]; }

  // What the build has. rules: build-rules.json.
  function buildCounts(b, rules) {
    const counts = { starters: b.starters.filter(Boolean).length, abilityCards: b.abilities.length,
                     talentCards: b.talents.length, luckyAbilities: b.luckyAbilities.length,
                     luckyTalents: b.luckyTalents.length, enchants: b.enchants.length,
                     quality: { Uncommon: 0, Rare: 0, Epic: 0, Legendary: 0 }, worldforged: 0,
                     tame: abilityIds(b).find((id) => flagsOf(rules, id) & TAME) || 0 };
    for (const spell of b.enchants) {
      const info = (rules.enchants || {})[spell];
      if (!info) continue;
      counts.quality[QUALITY_NAMES[info[0]]]++;
      if (info[2]) counts.worldforged++;
    }
    return counts;
  }

  // Where an entry sits: "starter", "card", "lucky", "plan" (the planning list, not the build) or "".
  function placeOf(b, id) {
    if (b.starters.includes(id)) return "starter";
    if (b.abilities.includes(id) || b.talents.some(([t]) => t === id)) return "card";
    if (b.luckyAbilities.includes(id) || b.luckyTalents.some(([t]) => t === id)) return "lucky";
    if (b.plan.includes(id)) return "plan";
    return "";
  }

  // Where Add would put an entry: a starting slot (starter-card abilities), then a card slot, then the planning list.
  function nextPlace(b, rules, id) {
    const flags = flagsOf(rules, id);
    if (flags & TALENT) return b.talents.length < SLOTS.talentCards ? "card" : "plan";
    if (flags & STARTER && b.starters.includes(0)) return "starter";
    return b.abilities.length < SLOTS.abilityCards ? "card" : "plan";
  }

  // An operation that put a pick on the planning list in place of the build leaves a note for the page to show.
  function toPlan(b, id, note) {
    if (!b.plan.includes(id)) b.plan.push(id);
    b.note = note ? note + " It is on your planning list." : "";
    return "";
  }
  function toPlanEnchant(b, spell, note) {
    if (!b.planEnchants.includes(spell)) b.planEnchants.push(spell);
    b.note = note ? note + " It is on your planning list." : "";
    return "";
  }

  // The same pick in other forms (build-rules.json "forms": an ability, a talent or an enchant with the same name).
  // Returns { abilities: [ids], talents: [ids], enchants: [spells] }, the pick itself included, or null.
  const formIndex = new WeakMap();
  function formsOf(rules, kind, id) {
    if (!rules || !rules.forms) return null;
    let index = formIndex.get(rules);
    if (!index) {
      index = { entry: new Map(), enchant: new Map() };
      for (const [ids, spells] of rules.forms) {
        const group = { abilities: ids.filter((i) => !(flagsOf(rules, i) & TALENT)),
                        talents: ids.filter((i) => flagsOf(rules, i) & TALENT), enchants: spells };
        for (const i of ids) index.entry.set(i, group);
        for (const s of spells) index.enchant.set(s, group);
      }
      formIndex.set(rules, index);
    }
    return (kind === "enchant" ? index.enchant : index.entry).get(id) || null;
  }

  // Changing the build: each returns "" when done, or the reason it was refused, in plain words.
  const buildOps = {
    // Add, or take out when every allowed copy is already in (the Add button on the enchants page).
    toggleEnchant(b, rules, spell) {
      const index = b.enchants.lastIndexOf(spell);
      const info = (rules.enchants || {})[spell] || [0, 1, 0];
      if (index >= 0 && b.enchants.filter((s) => s === spell).length >= info[1]) { b.enchants.splice(index, 1); return ""; }
      return buildOps.addEnchant(b, rules, spell);
    },
    // Add only: never takes one out.
    // A planned enchant moves into the build; past a cap it goes to the planning list with a note (b.note).
    addEnchant(b, rules, spell) {
      const info = (rules.enchants || {})[spell] || [0, 1, 0];
      const copies = b.enchants.filter((s) => s === spell).length;
      if (copies >= info[1]) return info[1] > 1 ? `You already have all ${info[1]} copies of it.` : "It is already in your build.";
      const c = buildCounts(b, rules);
      const caps = rules.caps || { Slots: 17, Legendary: 1, Epic: 3, RareWorldforged: 3 };
      const quality = QUALITY_NAMES[info[0]];
      if (c.enchants >= caps.Slots) return toPlanEnchant(b, spell, `All ${caps.Slots} enchant slots are full.`);
      if (caps[quality] && c.quality[quality] >= caps[quality])
        return toPlanEnchant(b, spell, `You already have ${caps[quality]} ${quality} enchant${caps[quality] === 1 ? "" : "s"}, the most allowed.`);
      if (info[2] && c.worldforged >= caps.RareWorldforged)
        return toPlanEnchant(b, spell, `You already have ${caps.RareWorldforged} rare worldforged enchants, the most allowed.`);
      b.planEnchants = b.planEnchants.filter((s) => s !== spell);
      b.enchants.push(spell);
      return "";
    },
    // Out of the build, or off the planning list when it is not in the build.
    removeEnchant(b, spell) {
      const i = b.enchants.lastIndexOf(spell);
      if (i >= 0) b.enchants.splice(i, 1);
      else b.planEnchants = b.planEnchants.filter((s) => s !== spell);
      return "";
    },
    planEnchant(b, spell) {
      const i = b.enchants.lastIndexOf(spell);
      if (i >= 0) b.enchants.splice(i, 1);
      return toPlanEnchant(b, spell);
    },
    planEntry(b, id) {
      buildOps.removeEntry(b, id);
      return toPlan(b, id);
    },
    // place: "starter", "card", "lucky", "plan", or nothing for wherever there is room (nextPlace). A pick on the
    // planning list moves into the build. Past a limit it goes to the planning list with a note (b.note).
    add(b, rules, id, place, rank) {
      const now = placeOf(b, id);
      if (now && now !== "plan") return "It is already in your build.";
      if (now === "plan" && place === "plan") return "";
      b.plan = b.plan.filter((p) => p !== id);
      const flags = flagsOf(rules, id);
      place = place || nextPlace(b, rules, id);
      if (place === "plan") return toPlan(b, id);
      if (flags & TALENT) {
        if (place === "starter") { if (now) b.plan.push(id); return "Starting abilities are abilities, not talents."; }
        if (place === "card" && b.talents.length >= SLOTS.talentCards)
          return toPlan(b, id, `All ${SLOTS.talentCards} talent cards are used.`);
        (place === "card" ? b.talents : b.luckyTalents).push([id, rank || 1]);
        return "";
      }
      if (place === "starter" && !(flags & STARTER)) {
        if (now) b.plan.push(id);
        return "Only abilities with a starter card can be a starting ability.";
      }
      // One way to tame a pet: a new one takes the old one's place.
      const old = flags & TAME ? abilityIds(b).find((a) => flagsOf(rules, a) & TAME) : 0;
      if (old) {
        const oldPlace = placeOf(b, old);
        buildOps.removeEntry(b, old);
        b.family = 0;
        b.familyName = "";
        if (!place || place === oldPlace || (place === "starter" && !b.starters.includes(0))) place = oldPlace;
      }
      if (place === "starter" && !b.starters.includes(0)) return toPlan(b, id, "All four starting abilities are chosen.");
      if (place === "card" && b.abilities.length >= SLOTS.abilityCards)
        return toPlan(b, id, `All ${SLOTS.abilityCards} ability cards are used.`);
      if (place === "starter") b.starters[b.starters.indexOf(0)] = id;
      else (place === "card" ? b.abilities : b.luckyAbilities).push(id);
      return "";
    },
    removeEntry(b, id) {
      const i = b.starters.indexOf(id);
      if (i >= 0) b.starters[i] = 0;
      b.abilities = b.abilities.filter((a) => a !== id);
      b.luckyAbilities = b.luckyAbilities.filter((a) => a !== id);
      b.talents = b.talents.filter(([t]) => t !== id);
      b.luckyTalents = b.luckyTalents.filter(([t]) => t !== id);
      b.plan = b.plan.filter((p) => p !== id);
      return "";
    },
    // In the build (the planning list does not count).
    has(b, id) { const place = placeOf(b, id); return !!place && place !== "plan"; },
    placeOf, nextPlace,
  };

  // The bar at the top of a page: what the build has and what is left, and a link to the overview.
  // focus: which part this page is about ("race", "pet", "abilities", "enchants"), shown first.
  function buildBar(focus) {
    const bar = el("aside", { class: "build-bar", "aria-live": "polite" });
    const message = el("div", { class: "build-message" });
    let timer = null;
    async function draw(b) {
      let rules;
      try { rules = await buildRules(); } catch (error) {
        bar.textContent = "";
        bar.append(el("div", { class: "build-head" }, el("b", {}, "Your build"),
          el("span", { class: "build-label" }, "The build tools are unavailable right now. Try again in a minute.")));
        return;
      }
      const c = buildCounts(b, rules);
      const caps = rules.caps;
      const tameName = c.tame ? (rules.tameNames || {})[c.tame] || "chosen" : "";
      const lucky = c.luckyAbilities + c.luckyTalents;
      const left = (have, most) => `${have} of ${most}` + (have < most ? ` · ${most - have} left` : " · full");
      const parts = {
        race: ["Race", b.race || "none yet", !!b.race],
        pet: ["Pet", c.tame ? (b.familyName ? `${b.familyName} (${tameName})` : tameName) : "none (optional)", !!c.tame],
        starting: ["Starting abilities", left(c.starters, SLOTS.starting), c.starters === SLOTS.starting],
        abilityCards: ["Ability cards", left(c.abilityCards, SLOTS.abilityCards), c.abilityCards === SLOTS.abilityCards],
        talentCards: ["Talent cards", left(c.talentCards, SLOTS.talentCards), c.talentCards === SLOTS.talentCards],
        lucky: ["Lucky rolls", lucky ? `${c.luckyAbilities} abilit${c.luckyAbilities === 1 ? "y" : "ies"}, ` +
          `${c.luckyTalents} talent${c.luckyTalents === 1 ? "" : "s"}` : "none (as many as you roll)", false],
        planning: ["Planning", (b.plan.length + b.planEnchants.length) + " to sort", false],
        enchants: ["Mystic Enchants", `${left(c.enchants, caps.Slots)} · Legendary ${c.quality.Legendary}/${caps.Legendary}` +
          ` · Epic ${c.quality.Epic}/${caps.Epic} · worldforged ${c.worldforged}/${caps.RareWorldforged}`, c.enchants === caps.Slots],
      };
      const all = ["race", "pet", "starting", "abilityCards", "talentCards", "lucky", "enchants", "planning"];
      const first = { race: ["race"], pet: ["pet", "starting"], abilities: ["starting", "abilityCards", "talentCards", "lucky"],
                      enchants: ["enchants"] }[focus] || [];
      const items = el("div", { class: "build-items" });
      for (const key of [...first, ...all.filter((k) => !first.includes(k))]) {
        const [label, value, done] = parts[key];
        items.append(el("span", { class: "build-item" + (first.includes(key) ? " main" : "") + (done ? " done" : "") },
          el("span", { class: "build-label" }, label), " ", el("b", {}, value)));
      }
      bar.textContent = "";
      bar.append(el("div", { class: "build-head" }, el("b", {}, "Your build" + (b.name ? ": " + b.name : "")),
        el("a", { href: "planner.html", class: "build-link" }, "Open the Build Planner →")), items, message);
    }
    bar.say = (text, info = false) => {
      message.textContent = text;
      message.classList.toggle("shown", !!text);
      message.classList.toggle("info", info);
      clearTimeout(timer);
      if (text) timer = setTimeout(() => { message.textContent = ""; message.classList.remove("shown"); }, 6000);
    };
    buildListeners.push(draw);
    draw(loadBuild());
    window.addEventListener("storage", (event) => { if (event.key === BUILD_KEY) draw(loadBuild()); });
    return bar;
  }

  // Apply op(build) to the saved build; tell the bar if it was refused, or went to the planning list. Returns true
  // when it changed.
  function changeBuild(bar, op) {
    const b = loadBuild();
    const reason = op(b);
    if (reason) { if (bar) bar.say(reason); return false; }
    const note = b.note || "";
    saveBuild(b);
    if (bar) bar.say(note, true);
    return true;
  }

  // Small marks for the forms a pick comes in: Ability, Talent, and an enchant of each quality. current: the form
  // being shown ({ kind: "entry"|"enchant", id }), drawn as the pressed mark. onPick(kind, id), when given, makes the
  // other forms buttons that move the pick there, except forms inBuild(kind, id) says are already in the build.
  // always: marks for a pick that comes in one form only, too.
  const FORM_LABEL = { ability: "Ability", talent: "Talent" };
  // detailOf(kind, id): text that tells apart two forms of one kind (the class of each of two talents named Deflection).
  function formMarks(rules, forms, current, { onPick = null, nameOf = null, inBuild = null, always = false, detailOf = null } = {}) {
    const box = el("span", { class: "forms" });
    if (!forms) return box;
    const items = [...forms.abilities.map((id) => ["ability", "entry", id]), ...forms.talents.map((id) => ["talent", "entry", id]),
      ...forms.enchants.slice().sort((x, y) => ((rules.enchants || {})[y] || [0])[0] - ((rules.enchants || {})[x] || [0])[0])
        .map((spell) => ["enchant", "enchant", spell])];
    if (items.length < (always ? 1 : 2)) return box;
    for (const [form, kind, id] of items) {
      const quality = form === "enchant" ? QUALITY_NAMES[((rules.enchants || {})[id] || [0])[0]] : "";
      const twins = form === "ability" ? forms.abilities.length : form === "talent" ? forms.talents.length : 0;
      const detail = twins > 1 && detailOf ? detailOf(kind, id) : "";
      const label = form === "enchant" ? quality + " enchant" : FORM_LABEL[form] + (detail ? " · " + detail : "");
      const there = !!(inBuild && inBuild(kind, id));
      const mine = there || (current && current.kind === kind && current.id === id);
      const title = (nameOf ? nameOf(kind, id) + ": " : "") + (form === "enchant" ? quality + " Mystic Enchant" : label);
      const glyph = el("span", { class: "form-glyph " + (quality ? quality.toLowerCase() : form), "aria-hidden": "true" },
        form === "ability" ? "◆" : form === "talent" ? "▲" : "✦");
      const node = onPick && !mine
        ? el("button", { type: "button", class: "form", title: "Use the " + label.toLowerCase() + " instead",
                         "aria-label": "Use " + title + " instead" }, glyph, label)
        : el("span", { class: "form" + (mine ? " mine" : ""), title: title + (there ? " (in your build)" : "") },
          glyph, label, there ? " ✓" : "");
      if (onPick && !mine) node.onclick = (event) => { event.stopPropagation(); onPick(kind, id); };
      box.append(node);
    }
    return box;
  }

  // A toggle button for a pick: "Add" / "✓ In build".
  function pickButton(chosen, label = "Add") {
    return el("button", { type: "button", class: "pick" + (chosen ? " chosen" : ""), "aria-pressed": String(chosen) },
      chosen ? "✓ In build" : label);
  }

  return { el, header, status, onStatus, refresh, players, bots, renderEvent, changes, changeItem, tooltips, icon, tipCard, attachTip,
           build: { blank: blankBuild, encode: encodeBuild, decode: decodeBuild, load: loadBuild, save: saveBuild,
                    rules: buildRules, counts: buildCounts, ops: buildOps, bar: buildBar, change: changeBuild,
                    forms: formsOf, formMarks,
                    onChange: (f) => buildListeners.push(f), button: pickButton, slots: SLOTS,
                    flags: { TALENT, STARTER, TAME } } };
})();
