/* Vital mock-ups: tiny helpers that draw shared components from data-attributes.
   Theme: ?theme=light, or postMessage({theme}) from the gallery. Screens with data-lock="dark" ignore it. */
(function () {
  const root = document.documentElement;
  const setTheme = (t) => { if (root.dataset.lock !== "dark") root.dataset.theme = t; };
  const q = new URLSearchParams(location.search);
  setTheme(q.get("theme") === "light" ? "light" : "dark");
  window.addEventListener("message", (e) => { if (e.data && e.data.theme) setTheme(e.data.theme); });

  /* ---------- icons (24-grid strokes, SF Symbols ".medium" feel) ---------- */
  const P = {
    moon: '<path d="M19.5 14.6A7.9 7.9 0 0 1 9.4 4.5a7.9 7.9 0 1 0 10.1 10.1z"/>',
    heart: '<path d="M12 20s-7.5-4.5-7.5-10.2A4.1 4.1 0 0 1 12 7.4a4.1 4.1 0 0 1 7.5 2.4C19.5 15.5 12 20 12 20z"/>',
    flame: '<path d="M12 21c-3.8 0-6.4-2.6-6.4-6.1 0-3.4 2.4-5.2 3.5-8.2.5 1.9 1.5 3 2.6 3.4.3-2.6 1-5 3-6.6-.2 3 3.7 5.6 3.7 11.4 0 3.5-2.6 6.1-6.4 6.1z"/>',
    wave: '<path d="M2.5 12.5h4l1.8-4.5 3 9 2.6-7 1.6 2.5h6"/>',
    lungs: '<path d="M12 3.5v8m0 0c-.8 1.2-2 1.7-3 1.8m3-1.8c.8 1.2 2 1.7 3 1.8M8.6 6.8C6.2 6.8 4 10.9 4 16.1 4 18 5 19.3 6.6 19.3S9.2 18 9.2 16V9.3c0-1.6-.2-2.5-.6-2.5zM15.4 6.8c2.4 0 4.6 4.1 4.6 9.3 0 1.9-1 3.2-2.6 3.2S14.8 18 14.8 16V9.3c0-1.6.2-2.5.6-2.5z"/>',
    drop: '<path d="M12 3.3s6.2 6.6 6.2 11.2a6.2 6.2 0 0 1-12.4 0C5.8 9.9 12 3.3 12 3.3z"/>',
    thermo: '<path d="M9.8 13.6V5.2a2.2 2.2 0 1 1 4.4 0v8.4a4.2 4.2 0 1 1-4.4 0z"/><path d="M12 9.5v7"/>',
    walk: '<circle cx="13.2" cy="4.6" r="1.6"/><path d="M10.3 21l1.9-6.2 2.6 2.6V21M8.3 11.6l2.4-3.7h2.7l2 3.1 2.4 1M11.9 8.2l-1 5.6"/>',
    run: '<circle cx="14.5" cy="4.6" r="1.6"/><path d="M6 20.5l3.6-4.4 3.1.9.7 3.6M10.2 12.3l2.1-3.7 3.2 1.6 1.8 3h2.5M12.3 8.6l-3.1.4-2.2 2.6"/>',
    vo2: '<path d="M3 9h10.5a3 3 0 1 0-3-3M3 15h14.5a3 3 0 1 1-3 3M3 12h8"/>',
    scale: '<rect x="4" y="4.5" width="16" height="15" rx="3.5"/><path d="M8.6 10.2a3.4 3.4 0 0 1 6.8 0M12 10.2l1.6-1.7"/>',
    cycle: '<circle cx="12" cy="12" r="8" stroke-dasharray="2.6 2.4"/><circle cx="12" cy="12" r="3"/>',
    sun: '<circle cx="12" cy="12" r="4.2"/><path d="M12 2.5v2.2M12 19.3v2.2M2.5 12h2.2M19.3 12h2.2M5.3 5.3l1.6 1.6M17.1 17.1l1.6 1.6M5.3 18.7l1.6-1.6M17.1 6.9l1.6-1.6"/>',
    trend: '<path d="M4 3.5v16.5h16.5M7.5 15l3.8-4 3 3 5-6"/>',
    chevR: '<path d="M9.5 6l6 6-6 6"/>', chevL: '<path d="M14.5 6l-6 6 6 6"/>', chevD: '<path d="M6 9.5l6 6 6-6"/>',
    check: '<path d="M5 12.6l4.4 4.4L19 7.4"/>', close: '<path d="M6.5 6.5l11 11M17.5 6.5l-11 11"/>',
    up: '<path d="M12 19V5.5M6.5 11 12 5.5l5.5 5.5"/>', down: '<path d="M12 5v13.5M6.5 13l5.5 5.5 5.5-5.5"/>', flat: '<path d="M5 12h13.5M13 6.5l5.5 5.5-5.5 5.5"/>',
    bed: '<path d="M3 18.5V6.5M3 13.5h18v5M21 13.5a3 3 0 0 0-3-3h-7v3"/><circle cx="7" cy="11" r="1.6"/>',
    bell: '<path d="M6 16.5V11a6 6 0 0 1 12 0v5.5l1.5 2h-15zM10 20.5h4"/>',
    lock: '<rect x="5" y="10.5" width="14" height="10" rx="2.5"/><path d="M8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5"/>',
    person: '<circle cx="12" cy="8" r="3.6"/><path d="M4.8 20c.8-3.8 3.6-5.8 7.2-5.8s6.4 2 7.2 5.8"/>',
    sparkle: '<path d="M12 3.5l1.7 5.2 5.3 1.8-5.3 1.8L12 17.5l-1.7-5.2L5 10.5l5.3-1.8z"/><path d="M18.5 16v4M16.5 18h4"/>',
    shield: '<path d="M12 3.2l7 2.6v5.6c0 4.6-3 8-7 9.4-4-1.4-7-4.8-7-9.4V5.8z"/><path d="M9 12l2.2 2.2L15.3 10"/>',
    ruler: '<rect x="2.8" y="8" width="18.4" height="8" rx="2"/><path d="M7 8v3.5M10.5 8v2.2M14 8v3.5M17.5 8v2.2"/>',
    info: '<circle cx="12" cy="12" r="8.6"/><path d="M12 11v5.5M12 7.6v.2"/>',
    star: '<path d="M12 3.8l2.5 5.2 5.6.7-4.1 3.9 1 5.6-5-2.7-5 2.7 1-5.6-4.1-3.9 5.6-.7z"/>',
    mail: '<rect x="3.5" y="5.5" width="17" height="13" rx="2.5"/><path d="M4 7l8 6 8-6"/>',
    doc: '<path d="M6.5 3.5h7l4 4v13h-11zM13.5 3.5v4h4M9 12.5h6M9 16h6"/>',
    brush: '<path d="M14.6 4.2l5.2 5.2-7.3 7.3-5.2-5.2zM7.3 11.5L4.8 14c-1 1-.6 3-2.3 4.4 2.6.3 4.4-.3 5.6-1.5l2.5-2.5"/>',
    globe: '<circle cx="12" cy="12" r="8.6"/><path d="M3.4 12h17.2M12 3.4c2.3 2.4 3.4 5.3 3.4 8.6s-1.1 6.2-3.4 8.6c-2.3-2.4-3.4-5.3-3.4-8.6s1.1-6.2 3.4-8.6z"/>',
    watch: '<rect x="6.5" y="6.5" width="11" height="11" rx="3"/><path d="M9 6.5 9.7 3h4.6l.7 3.5M9 17.5l.7 3.5h4.6l.7-3.5"/>',
    gauge: '<path d="M4 16.5a8 8 0 1 1 16 0"/><path d="M12 16.5l3.6-5"/><circle cx="12" cy="16.5" r="1.2"/>',
    pulse: '<path d="M12 20s-7.5-4.5-7.5-10.2A4.1 4.1 0 0 1 12 7.4a4.1 4.1 0 0 1 7.5 2.4C19.5 15.5 12 20 12 20z"/><path d="M6 12h3l1.5-2.5 2 5 1.5-2.5H18"/>',
    plus: '<path d="M12 5v14M5 12h14"/>', sliders: '<path d="M4 7h10M18 7h2M4 17h4M12 17h8"/><circle cx="16" cy="7" r="2"/><circle cx="10" cy="17" r="2"/>',
    calendar: '<rect x="3.8" y="5" width="16.4" height="15" rx="3"/><path d="M3.8 9.5h16.4M8.5 3v4M15.5 3v4"/>',
    leaf: '<path d="M5 19c0-8 5-13.5 14-14 .3 9-5 14-12 14zM5 19l7-7"/>',
    hand: '<path d="M8.5 12V5.8a1.4 1.4 0 0 1 2.8 0V11M11.3 10.5V4.4a1.4 1.4 0 0 1 2.8 0v6.1M14.1 10.5V5.8a1.4 1.4 0 0 1 2.8 0V14c0 4-2.6 6.5-5.6 6.5-2.3 0-3.6-1-4.8-3l-2.1-3.6a1.4 1.4 0 0 1 2.3-1.6L8.5 14"/>',
  };
  const icon = (name) => `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">${P[name] || ""}</svg>`;
  window.VitalIcon = icon;
  document.querySelectorAll("i.ico[data-i], span.ico[data-i]").forEach((el) => { el.innerHTML = icon(el.dataset.i); });

  /* ---------- status bar ---------- */
  document.querySelectorAll(".statusbar[data-time]").forEach((el) => {
    el.innerHTML = `<span>${el.dataset.time}</span><span class="icons">
      <svg width="18" height="12" viewBox="0 0 18 12" fill="currentColor"><rect x="0" y="8" width="3" height="4" rx="1"/><rect x="5" y="5.5" width="3" height="6.5" rx="1"/><rect x="10" y="3" width="3" height="9" rx="1"/><rect x="15" y="0" width="3" height="12" rx="1"/></svg>
      <svg width="16" height="12" viewBox="0 0 16 12" fill="currentColor"><path d="M8 2.2c2.4 0 4.6.9 6.2 2.5l1.2-1.2A10.3 10.3 0 0 0 8 .5 10.3 10.3 0 0 0 .6 3.5l1.2 1.2A8.7 8.7 0 0 1 8 2.2zm0 3.4c1.5 0 2.8.6 3.8 1.5L13 5.9a7 7 0 0 0-10 0l1.2 1.2c1-.9 2.3-1.5 3.8-1.5zM8 9a1.6 1.6 0 0 0-1.3.6L8 11l1.3-1.4A1.6 1.6 0 0 0 8 9z"/></svg>
      <svg width="27" height="13" viewBox="0 0 27 13" fill="none"><rect x=".5" y=".5" width="23" height="12" rx="3.8" stroke="currentColor" opacity=".4"/><rect x="2" y="2" width="17" height="9" rx="2.5" fill="currentColor"/><path d="M25 4.5v4c.8-.3 1.3-1.1 1.3-2s-.5-1.7-1.3-2z" fill="currentColor" opacity=".45"/></svg></span>`;
    const island = document.createElement("div"); island.className = "island"; el.appendChild(island);
  });

  /* ---------- rings ---------- */
  const css = (v) => getComputedStyle(document.documentElement).getPropertyValue(v).trim() || v;
  document.querySelectorAll(".ring[data-v]").forEach((el) => {
    const size = +el.dataset.size || 104, w = +el.dataset.w || Math.round(size * 0.09);
    const max = +el.dataset.max || 100, v = +el.dataset.v;
    const color = el.dataset.color || "var(--sleep)";
    const r = size / 2 - w / 2, C = 2 * Math.PI * r;
    const frac = Math.max(0, Math.min(1, v / max));
    el.style.width = el.style.height = size + "px";
    const gid = "g" + Math.random().toString(36).slice(2, 9);
    let range = "";
    if (el.dataset.range) {
      const [lo, hi] = el.dataset.range.split("-").map(Number);
      const a = lo / max, b = hi / max;  // suggested range drawn on the track itself, faint
      range = `<circle cx="${size / 2}" cy="${size / 2}" r="${r}" fill="none" stroke="${color}" stroke-opacity=".28" stroke-width="${w}"
        stroke-dasharray="${(b - a) * C} ${C}" stroke-dashoffset="${-a * C}" transform="rotate(-90 ${size / 2} ${size / 2})"/>`;
    }
    const ghost = el.dataset.state === "calibrating" || el.dataset.state === "ghost";
    const svg = `<svg viewBox="0 0 ${size} ${size}" width="${size}" height="${size}">
      <defs><filter id="${gid}" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="${w * 0.6}"/></filter></defs>
      <circle cx="${size / 2}" cy="${size / 2}" r="${r}" fill="none" stroke="var(--ring-track)" stroke-width="${w}"/>
      ${range}
      ${ghost ? "" : `<circle class="arcglow" cx="${size / 2}" cy="${size / 2}" r="${r}" fill="none" stroke="${color}" stroke-opacity=".5" stroke-width="${w}" stroke-linecap="round" stroke-dasharray="${frac * C} ${C}" transform="rotate(-90 ${size / 2} ${size / 2})" filter="url(#${gid})"/>
      <circle class="arc" cx="${size / 2}" cy="${size / 2}" r="${r}" fill="none" stroke="${color}" stroke-width="${w}" stroke-linecap="round" stroke-dasharray="${C} ${C}" stroke-dashoffset="${C}" transform="rotate(-90 ${size / 2} ${size / 2})"/>`}
    </svg>`;
    el.insertAdjacentHTML("afterbegin", svg);
    if (el.classList.contains("with-disc")) { const d = document.createElement("div"); d.className = "disc"; d.style.inset = (w + 3) + "px"; el.insertBefore(d, el.querySelector(".num")); }
    const arc = el.querySelector(".arc");
    if (arc) {
      const delay = +el.dataset.delay || 0;
      requestAnimationFrame(() => setTimeout(() => { arc.style.strokeDashoffset = C * (1 - frac); }, 60 + delay));
    }
  });

  /* ---------- range sliders: data-min data-max data-lo data-hi data-v data-tint ---------- */
  document.querySelectorAll(".rslider[data-v]").forEach((el) => {
    const min = +el.dataset.min, max = +el.dataset.max, lo = +el.dataset.lo, hi = +el.dataset.hi, v = +el.dataset.v;
    const pct = (x) => ((x - min) / (max - min)) * 100;
    const tint = el.dataset.tint || "var(--t-hrv)";
    const fmt = (x) => el.dataset.fmt === "1" ? x.toFixed(1) : String(x);
    el.innerHTML = `<div class="track"></div>
      <div class="range" style="left:${pct(lo)}%;width:${pct(hi) - pct(lo)}%;background:color-mix(in srgb, ${tint} 55%, transparent)"></div>
      <div class="knob" style="left:${pct(v)}%;background:${tint}"></div>
      <span class="mmv lo">${el.dataset.minLabel || fmt(lo)}</span><span class="mmv hi">${el.dataset.maxLabel || fmt(hi)}</span>`;
    // labels sit under the personal range ends; when the range is narrow they splay outwards so they never collide
    const a = pct(lo), b = pct(hi), loEl = el.querySelector(".mmv.lo"), hiEl = el.querySelector(".mmv.hi");
    const narrow = b - a < 34;
    loEl.style.left = a + "%"; hiEl.style.left = b + "%";
    loEl.style.transform = narrow ? "translateX(calc(-100% + 4px))" : "translateX(-50%)";
    hiEl.style.transform = narrow ? "translateX(-4px)" : "translateX(-50%)";
  });

  /* ---------- mini range in baseline rows ---------- */
  document.querySelectorAll(".mini-range[data-p]").forEach((el) => {
    el.innerHTML = `<b style="position:absolute;top:0;bottom:0;left:${el.dataset.lo || 25}%;right:${100 - (el.dataset.hi || 75)}%;border-radius:2px;background:color-mix(in srgb, ${el.dataset.tint} 45%, transparent)"></b><i style="left:${el.dataset.p}%;background:${el.dataset.tint}"></i>`;
  });

  /* ---------- sparklines: data-points="1,2,3" data-tint ---------- */
  document.querySelectorAll(".spark[data-points]").forEach((el) => {
    const pts = el.dataset.points.split(",").map(Number);
    const w = +el.dataset.w || 140, h = +el.dataset.h || 36, pad = 5;
    const mn = Math.min(...pts), mx = Math.max(...pts), span = mx - mn || 1;
    const xy = pts.map((p, i) => [pad + (i * (w - 2 * pad)) / (pts.length - 1), h - pad - ((p - mn) / span) * (h - 2 * pad)]);
    const d = xy.map((p, i) => (i ? "L" : "M") + p[0].toFixed(1) + " " + p[1].toFixed(1)).join(" ");
    const last = xy[xy.length - 1], tint = el.dataset.tint || "var(--t-hrv)";
    el.innerHTML = `<svg width="${w}" height="${h}" viewBox="0 0 ${w} ${h}" style="overflow:visible;display:block">
      <path d="${d}" fill="none" stroke="${tint}" stroke-width="1.6" stroke-linejoin="round" stroke-linecap="round" opacity=".9"/>
      <circle cx="${last[0]}" cy="${last[1]}" r="7" fill="${tint}" opacity=".18"/><circle cx="${last[0]}" cy="${last[1]}" r="3.4" fill="${tint}"/></svg>`;
  });

  /* ---------- band-coloured bar chart: data-values, data-bands (t|s|l per bar), data-sel ---------- */
  document.querySelectorAll(".bars[data-values]").forEach((el) => {
    const vals = el.dataset.values.split(",").map(Number);
    const bands = (el.dataset.bands || "").split(",");
    const w = +el.dataset.w || 353, h = +el.dataset.h || 150, gap = +el.dataset.gap || 4;
    const max = +el.dataset.max || Math.max(...vals);
    const bw = (w - gap * (vals.length - 1)) / vals.length;
    const sel = el.dataset.sel !== undefined ? +el.dataset.sel : vals.length - 1;
    const map = { t: "var(--thriving)", s: "var(--steady-fill)", l: "var(--low)", e: "var(--effort)", z: "var(--sleep)" };
    let bars = "";
    vals.forEach((v, i) => {
      const bh = Math.max(4, (v / max) * (h - 8)), x = i * (bw + gap), y = h - bh;
      const col = map[bands[i]] || el.dataset.color || "var(--text-1)";
      bars += `<rect x="${x.toFixed(1)}" y="${y.toFixed(1)}" width="${bw.toFixed(1)}" height="${bh.toFixed(1)}" rx="${Math.min(bw / 2, 4)}" fill="${col}" opacity="${i === sel ? 1 : 0.45}"/>`;
    });
    let guide = "";
    if (el.dataset.line) { const ly = h - (+el.dataset.line / max) * (h - 8); guide = `<line x1="0" x2="${w}" y1="${ly}" y2="${ly}" stroke="var(--text-2)" stroke-width="1.2" stroke-dasharray="4 4" opacity=".8"/>`; }
    el.insertAdjacentHTML("afterbegin", `<svg width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">${bars}${guide}</svg>`);
    const tip = el.querySelector(".tip");
    if (tip) {
      const half = tip.offsetWidth / 2, cx = sel * (bw + gap) + bw / 2, left = Math.min(w - half, Math.max(half, cx));
      const top = h - Math.max(4, (vals[sel] / max) * (h - 8));
      tip.style.left = left + "px"; tip.style.top = (top - 38) + "px";
      tip.insertAdjacentHTML("beforeend", `<i class="stem" style="left:${half + (cx - left)}px"></i>`);
    }
  });

  /* ---------- line chart with baseline band: data-points, data-lo, data-hi, data-min, data-max ---------- */
  document.querySelectorAll(".linechart[data-points]").forEach((el) => {
    const pts = el.dataset.points.split(",").map(Number);
    const w = +el.dataset.w || 353, h = +el.dataset.h || 170;
    const mn = +el.dataset.min, mx = +el.dataset.max, tint = el.dataset.tint || "var(--t-hrv)";
    const X = (i) => (i * w) / (pts.length - 1), Y = (v) => h - ((v - mn) / (mx - mn)) * h;
    const d = pts.map((p, i) => (i ? "L" : "M") + X(i).toFixed(1) + " " + Y(p).toFixed(1)).join(" ");
    const lo = +el.dataset.lo, hi = +el.dataset.hi;
    const sel = el.dataset.sel !== undefined ? +el.dataset.sel : pts.length - 1;
    const id = "lg" + Math.round(Math.random() * 1e6);
    el.insertAdjacentHTML("afterbegin", `<svg width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">
      <defs><linearGradient id="${id}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${tint}" stop-opacity=".32"/><stop offset="1" stop-color="${tint}" stop-opacity="0"/></linearGradient></defs>
      <rect x="0" y="${Y(hi)}" width="${w}" height="${Y(lo) - Y(hi)}" fill="${tint}" opacity=".08" rx="6"/>
      <line x1="0" x2="${w}" y1="${Y((lo + hi) / 2)}" y2="${Y((lo + hi) / 2)}" stroke="${tint}" stroke-opacity=".35" stroke-dasharray="3 5"/>
      <path d="${d} L${w} ${h} L0 ${h} Z" fill="url(#${id})"/>
      <path d="${d}" fill="none" stroke="${tint}" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/>
      <line x1="${X(sel)}" x2="${X(sel)}" y1="0" y2="${h}" stroke="var(--text-2)" stroke-opacity=".4"/>
      <circle cx="${X(sel)}" cy="${Y(pts[sel])}" r="9" fill="${tint}" opacity=".2"/><circle cx="${X(sel)}" cy="${Y(pts[sel])}" r="4.5" fill="${tint}" stroke="var(--night)" stroke-width="2"/></svg>`);
    const tip = el.querySelector(".tip");
    if (tip) { const half = tip.offsetWidth / 2, left = Math.min(w - half, Math.max(half, X(sel)));
      tip.style.left = left + "px"; tip.style.top = (Y(pts[sel]) - 46) + "px";
      tip.insertAdjacentHTML("beforeend", `<i class="stem" style="left:${half + (X(sel) - left)}px;height:14px"></i>`); }
  });
  /* ---------- hypnogram: data-segs="a:0:14,c:14:40,..." (minutes from start), data-start="23:12", data-total ---------- */
  document.querySelectorAll(".hypno[data-segs]").forEach((el) => {
    const w = +el.dataset.w || 353, h = +el.dataset.h || 150, laneH = h / 4;
    const lanes = { a: 0, r: 1, c: 2, d: 3 }, cols = { a: "var(--st-awake)", r: "var(--st-rem)", c: "var(--st-core)", d: "var(--st-deep)" };
    const segs = el.dataset.segs.split(",").map((s) => { const [k, a, b] = s.split(":"); return { k, a: +a, b: +b }; });
    const total = +el.dataset.total, X = (m) => (m / total) * w;
    let out = "";
    [0, 1, 2, 3].forEach((i) => { out += `<line x1="0" x2="${w}" y1="${i * laneH + laneH / 2}" y2="${i * laneH + laneH / 2}" stroke="var(--stroke)"/>`; });
    segs.forEach((s, i) => {
      const y = lanes[s.k] * laneH + laneH * 0.18, hh = laneH * 0.64;
      if (i > 0) { const p = segs[i - 1], y0 = lanes[p.k] * laneH + laneH / 2, y1 = lanes[s.k] * laneH + laneH / 2;
        out += `<line x1="${X(s.a)}" x2="${X(s.a)}" y1="${Math.min(y0, y1)}" y2="${Math.max(y0, y1)}" stroke="var(--text-3)" stroke-opacity=".5" stroke-width="1"/>`; }
      out += `<rect x="${X(s.a)}" y="${y}" width="${Math.max(2, X(s.b) - X(s.a))}" height="${hh}" rx="3" fill="${cols[s.k]}"/>`;
    });
    el.insertAdjacentHTML("afterbegin", `<svg width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">${out}</svg>`);
  });

  /* ---------- effort vs recovery: data-effort, data-recovery (band letters inferred) ---------- */
  document.querySelectorAll(".combo[data-effort]").forEach((el) => {
    const e = el.dataset.effort.split(",").map(Number), r = el.dataset.recovery.split(",").map(Number);
    const w = +el.dataset.w || 320, h = +el.dataset.h || 160, n = e.length;
    const X = (i) => 8 + (i * (w - 16)) / (n - 1), YE = (v) => h - (v / 10) * h, YR = (v) => h - (v / 100) * h;
    const band = (v) => (v >= 67 ? "var(--thriving)" : v >= 34 ? "var(--steady)" : "var(--low)");
    let out = "";
    [0, 0.5, 1].forEach((f) => { out += `<line x1="0" x2="${w}" y1="${h * f}" y2="${h * f}" stroke="var(--stroke)"/>`; });
    const d = e.map((v, i) => (i ? "L" : "M") + X(i).toFixed(1) + " " + YE(v).toFixed(1)).join(" ");
    out += `<path d="${d}" fill="none" stroke="var(--effort)" stroke-width="2" stroke-linejoin="round"/>`;
    e.forEach((v, i) => { out += `<circle cx="${X(i)}" cy="${YE(v)}" r="3" fill="var(--effort)"/>`; });
    r.forEach((v, i) => { out += `<circle cx="${X(i)}" cy="${YR(v)}" r="4.5" fill="${band(v)}" stroke="var(--night)" stroke-width="1.5"/>`; });
    const L = n - 1;
    out += `<text x="${X(L) + 9}" y="${YE(e[L]) + 4}" text-anchor="start" class="axis" style="fill:var(--effort);font-weight:700;font-size:12px">${e[L].toFixed(1)}</text>`;
    out += `<text x="${X(L) + 9}" y="${YR(r[L]) + 4}" text-anchor="start" class="axis" style="fill:${band(r[L])};font-weight:700;font-size:12px">${r[L]}%</text>`;
    el.insertAdjacentHTML("afterbegin", `<svg width="${w}" height="${h}" viewBox="0 0 ${w} ${h}" style="overflow:visible">${out}</svg>`);
  });
})();
