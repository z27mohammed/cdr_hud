(() => {
  'use strict';

  const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'cdr_hud';
  const post = (name, data = {}) =>
    fetch(`https://${resource}/${name}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: JSON.stringify(data),
    }).then((r) => r.json()).catch(() => null);

  const $ = (id) => document.getElementById(id);
  const NS = 'http://www.w3.org/2000/svg';

  // ---------- icons (24x24, filled) ----------
  const ICON = {
    health: 'M12 21s-7.5-4.6-9.6-9.2C.9 8.4 2.8 4.5 6.4 4.5c2 0 3.6 1.1 4.4 2.6l1.2 1.7 1.2-1.7c.8-1.5 2.4-2.6 4.4-2.6 3.6 0 5.5 3.9 4 7.3C19.5 16.4 12 21 12 21z',
    armor: 'M12 2 4 5v6c0 5 3.4 9.4 8 11 4.6-1.6 8-6 8-11V5l-8-3z',
    hunger: 'M4 11h16a8 8 0 0 0-16 0zm0 2h16v2H4zm1 4h14a3 3 0 0 1-3 3H8a3 3 0 0 1-3-3z',
    thirst: 'M12 2.5s6 6.2 6 10.5a6 6 0 0 1-12 0c0-4.3 6-10.5 6-10.5z',
    stress: 'M13 2 4 14h6l-1 8 9-12h-6l1-8z',
    stamina: 'M13.49 5.48c1.1 0 2-.9 2-2s-.9-2-2-2-2 .9-2 2 .9 2 2 2zm-3.6 13.9l1-4.4 2.1 2v6h2v-7.5l-2.1-2 .6-3c1.3 1.5 3.3 2.5 5.5 2.5v-2c-1.9 0-3.5-1-4.3-2.4l-1-1.6c-.4-.6-1-1-1.7-1-.3 0-.5.1-.8.1l-5.2 2.2v4.7h2v-3.4l1.8-.7-1.6 8.1-4.9-1-.4 2 7 1.4z',
    oxygen: 'M9 13.5a4.5 4.5 0 1 0 0 9 4.5 4.5 0 0 0 0-9zm8.5-5a3 3 0 1 0 0 6 3 3 0 0 0 0-6zM12.5 2a2.2 2.2 0 1 0 0 4.4 2.2 2.2 0 0 0 0-4.4z',
    mic: 'M12 14a3 3 0 0 0 3-3V5a3 3 0 0 0-6 0v6a3 3 0 0 0 3 3zm5-3a5 5 0 0 1-10 0H5a7 7 0 0 0 6 6.9V21h2v-3.1A7 7 0 0 0 19 11h-2z',
    fuel: 'M4 21V5a2 2 0 0 1 2-2h6a2 2 0 0 1 2 2v7h1.5a2 2 0 0 1 2 2v3a1 1 0 0 0 2 0V9l-2-2 1.4-1.4L21 8v9a3 3 0 0 1-6 0v-3h-1v7H4zm3-14v4h4V7H7z',
    engine: 'M7 4h6v2h3l2 2v2h2v5h-2v2l-2 2H9l-2-2v-1H5v-3H3v-2h2V9h2V4z',
    belt: 'M12 2a2.5 2.5 0 1 1 0 5 2.5 2.5 0 0 1 0-5zm-4 7h8l-1 6 3 7h-2.4L12 16l-3.6 6H6l3-7-1-6z',
  };
  const svg = (path) => `<svg viewBox="0 0 24 24"><path d="${path}"/></svg>`;

  // data key -> gauge definition
  const GAUGES = [
    { k: 'health', d: 'h', color: '#ef4444', low: 25 },
    { k: 'armor', d: 'a', color: '#3b82f6' },
    { k: 'hunger', d: 'hu', color: '#f59e0b', low: 15 },
    { k: 'thirst', d: 'th', color: '#38bdf8', low: 15 },
    { k: 'stress', d: 'st', color: '#a78bfa' },
    { k: 'stamina', d: 'sta', color: '#84cc16', low: 15 },
    { k: 'oxygen', d: 'ox', color: '#22d3ee', low: 25 },
  ];

  const defaults = {
    show: {}, mph: false, scale: 100, layout: 'auto', accent: '#4fd1c5',
  };

  let settings = defaults;
  let strings = {};
  let rtl = false;
  let data = {};
  let running = false;
  let raf = 0;

  const gaugeEls = {};
  const cur = { speed: 0, heading: 0 };
  const cache = {};
  const target = {};
  let voiceEl = null;

  // ---------- build ----------
  const gaugesBox = $('gauges');

  function buildGauges() {
    gaugesBox.innerHTML = '';
    GAUGES.forEach((g) => {
      const el = document.createElement('div');
      el.className = 'gauge hidden';
      el.style.setProperty('--c', g.color);
      el.title = strings['el_' + g.k] || '';
      el.innerHTML =
        `<svg class="ring" viewBox="0 0 40 40"><circle class="bg" cx="20" cy="20" r="17" pathLength="100"/><circle class="fg" cx="20" cy="20" r="17" pathLength="100"/></svg>` +
        `<div class="ic">${svg(ICON[g.k])}</div>`;
      gaugesBox.appendChild(el);
      gaugeEls[g.k] = { el, fg: el.querySelector('.fg'), def: g, cur: 0 };
      cache[g.k] = { shown: null, low: null, val: -1 };
    });
    voiceEl = document.createElement('div');
    voiceEl.className = 'voice hidden';
    voiceEl.innerHTML = `${svg(ICON.mic)}<div class="lv"><i></i><i></i><i></i></div><span class="radio hidden"></span>`;
    gaugesBox.appendChild(voiceEl);
    cache.voice = { shown: null, lv: -1, talk: null, radio: null };
  }

  const TAPE_CELL = 15;        // degrees per tick
  const DEG_PX = 3;            // px per degree
  const TAPE_W = 360;          // compass viewport width
  const DIRS = ['dir_n', 'dir_ne', 'dir_e', 'dir_se', 'dir_s', 'dir_sw', 'dir_w', 'dir_nw'];

  function buildTape() {
    const tape = $('tape');
    tape.innerHTML = '';
    const frag = document.createDocumentFragment();
    for (let deg = -360; deg <= 720; deg += TAPE_CELL) {
      const norm = ((deg % 360) + 360) % 360;
      const t = document.createElement('div');
      const cardinal = norm % 45 === 0;
      t.className = 't' + (cardinal ? ' c m' : (norm % 45 === 0 ? ' m' : '')) + (norm === 0 ? ' n' : '');
      t.style.left = (deg + 360) * DEG_PX + 'px';
      if (cardinal) {
        const s = document.createElement('span');
        s.textContent = strings[DIRS[norm / 45]] || '';
        t.appendChild(s);
      } else if (norm % 15 === 0 && norm % 30 === 0) {
        t.classList.add('m');
        const s = document.createElement('span');
        s.textContent = norm;
        t.appendChild(s);
      }
      frag.appendChild(t);
    }
    tape.appendChild(frag);
    tape.style.width = (1080 * DEG_PX) + 'px';
  }

  $('fuelIc').innerHTML = svg(ICON.fuel);
  $('engIc').innerHTML = svg(ICON.engine);
  $('beltIc').innerHTML = svg(ICON.belt);

  // ---------- settings / i18n ----------
  function hexToRgba(hex, a) {
    const m = /^#?([0-9a-f]{6})/i.exec(hex || '');
    if (!m) return null;
    const n = parseInt(m[1], 16);
    return `rgba(${n >> 16}, ${(n >> 8) & 255}, ${n & 255}, ${a})`;
  }

  function i18n() {
    document.querySelectorAll('[data-i18n]').forEach((el) => {
      const k = el.getAttribute('data-i18n');
      if (strings[k]) el.textContent = strings[k];
    });
    Object.keys(gaugeEls).forEach((k) => { gaugeEls[k].el.title = strings['el_' + k] || ''; });
    buildTape();
  }

  function applySettings(s) {
    settings = Object.assign({}, defaults, s || {});
    settings.show = Object.assign({}, s && s.show);
    const root = document.documentElement.style;
    root.setProperty('--scale', String((Number(settings.scale) || 100) / 100));
    if (settings.accent) {
      root.setProperty('--accent', settings.accent);
      const a30 = hexToRgba(settings.accent, 0.28), a60 = hexToRgba(settings.accent, 0.6);
      if (a30) root.setProperty('--accent-30', a30);
      if (a60) root.setProperty('--accent-60', a60);
    }
    const layout = settings.layout === 'auto' || !settings.layout ? (rtl ? 'right' : 'left') : settings.layout;
    $('app').setAttribute('data-layout', layout);
    $('unit').textContent = (settings.mph ? strings.unit_mph : strings.unit_kmh) || (settings.mph ? 'mph' : 'km/h');
    render();
  }

  // ---------- render (visibility + targets; cheap, only on data/settings change) ----------
  const toggle = (el, on) => el.classList.toggle('hidden', !on);

  function render() {
    const show = settings.show || {};
    GAUGES.forEach((g) => {
      const v = data[g.d];
      const on = !!show[g.k] && v != null;
      const ge = gaugeEls[g.k];
      if (cache[g.k].shown !== on) {
        cache[g.k].shown = on; toggle(ge.el, on);
        if (on) ge.cur = v; // snap on first appearance instead of sweeping up from 0
      }
      if (on) {
        target[g.k] = v;
        const low = !!g.low && v <= g.low;
        if (cache[g.k].low !== low) { cache[g.k].low = low; ge.el.classList.toggle('low', low); }
      }
    });

    // voice
    const v = data.v;
    const vOn = !!show.voice && !!v;
    if (cache.voice.shown !== vOn) { cache.voice.shown = vOn; toggle(voiceEl, vOn); }
    if (vOn) {
      const lv = Number(v.l) || 0, talk = !!v.t, radio = !!v.r;
      if (cache.voice.lv !== lv) {
        cache.voice.lv = lv;
        voiceEl.querySelectorAll('.lv i').forEach((b, i) => b.classList.toggle('on', i < lv));
        voiceEl.title = strings['ui_voice_' + lv] || '';
      }
      if (cache.voice.talk !== talk) { cache.voice.talk = talk; voiceEl.classList.toggle('talking', talk); }
      if (cache.voice.radio !== radio) {
        cache.voice.radio = radio;
        const r = voiceEl.querySelector('.radio');
        r.textContent = radio ? (strings.ui_radio || 'Radio') : '';
        toggle(r, radio);
      }
    }

    // compass
    const c = data.c;
    const cOn = !!show.compass && !!c;
    if (cOn && $('compass').classList.contains('hidden')) cur.heading = c.hd;
    toggle($('compass'), cOn);
    if (cOn) {
      target.heading = c.hd;
      if (cache.street !== c.st) { cache.street = c.st; $('street').textContent = c.st || ''; }
      if (cache.zone !== c.zn) { cache.zone = c.zn; $('zone').textContent = c.zn || ''; }
    }

    // vehicle card
    const veh = data.veh;
    const vehOn = !!veh && (!!show.speedo || veh.f != null || veh.e != null || veh.b != null);
    if (vehOn && $('vehicle').classList.contains('hidden')) cur.speed = veh.s || 0;
    toggle($('vehicle'), vehOn);
    if (vehOn) {
      toggle($('speedo'), !!show.speedo || veh.g != null);
      $('speed').parentElement.classList.toggle('hidden', !show.speedo);
      target.speed = veh.s || 0;
      const gOn = veh.g != null;
      toggle($('gear'), gOn);
      if (gOn) {
        const g = veh.g === 'N' ? (strings.ui_gear_n || 'N') : veh.g === 'R' ? (strings.ui_gear_r || 'R') : String(veh.g);
        if ($('gear').textContent !== g) $('gear').textContent = g;
      }
      bar('fuel', veh.f, 15);
      bar('eng', veh.e, 30);
      const bOn = veh.b != null;
      toggle($('beltFlag'), bOn);
      if (bOn) $('beltFlag').classList.toggle('off', !veh.b);
      toggle($('harnessFlag'), !!veh.hn);
    }
  }

  function bar(id, v, lowAt) {
    const row = $(id + 'Bar');
    const on = v != null;
    toggle(row, on);
    if (!on) return;
    row.classList.toggle('low', v <= lowAt);
    $(id + 'Fill').style.width = v + '%';
    const t = String(v) + '%';
    if ($(id + 'Val').textContent !== t) $(id + 'Val').textContent = t;
  }

  // ---------- one rAF loop: smooths ring values, speed and heading ----------
  function lerp(a, b, t) { return a + (b - a) * t; }

  function frame() {
    if (!running) return;
    // rings
    for (const k in gaugeEls) {
      const ge = gaugeEls[k];
      if (!cache[k].shown) continue;
      const t = target[k] == null ? 0 : target[k];
      ge.cur = Math.abs(t - ge.cur) < 0.2 ? t : lerp(ge.cur, t, 0.18);
      const q = Math.round(ge.cur * 10) / 10;
      if (q !== cache[k].val) {
        cache[k].val = q;
        ge.fg.style.strokeDasharray = `${q} 100`;
      }
    }
    // speed
    if (!$('vehicle').classList.contains('hidden')) {
      const t = target.speed || 0;
      cur.speed = Math.abs(t - cur.speed) < 0.5 ? t : lerp(cur.speed, t, 0.35);
      const s = String(Math.round(cur.speed));
      if (cache.speedTxt !== s) { cache.speedTxt = s; $('speed').textContent = s; }
    }
    // heading (shortest way round)
    if (!$('compass').classList.contains('hidden')) {
      const t = target.heading || 0;
      let diff = ((t - cur.heading + 540) % 360) - 180;
      cur.heading = Math.abs(diff) < 0.2 ? t : cur.heading + diff * 0.3;
      cur.heading = ((cur.heading % 360) + 360) % 360;
      const x = Math.round((TAPE_W / 2 - (cur.heading + 360) * DEG_PX) * 10) / 10;
      if (cache.tapeX !== x) { cache.tapeX = x; $('tape').style.transform = `translateX(${x}px)`; }
      const h = String(Math.round(cur.heading) % 360);
      if (cache.hdg !== h) { cache.hdg = h; $('hdg').textContent = h; }
    }
    raf = requestAnimationFrame(frame);
  }

  function setRunning(on) {
    if (on === running) return;
    running = on;
    $('app').classList.toggle('hidden', !on);
    if (on) raf = requestAnimationFrame(frame); else cancelAnimationFrame(raf);
  }

  // ---------- messages from Lua ----------
  window.addEventListener('message', (e) => {
    const d = e.data || {};
    switch (d.action) {
      case 'init':
        rtl = !!d.rtl;
        strings = d.strings || {};
        document.documentElement.setAttribute('dir', rtl ? 'rtl' : 'ltr');
        document.documentElement.setAttribute('lang', d.lang || 'en');
        i18n();
        applySettings(d.settings);
        break;
      case 'settings':
        applySettings(d.settings);
        break;
      case 'visible':
        setRunning(!!d.value);
        break;
      case 'tick':
        data = d.data || {};
        render();
        break;
    }
  });

  buildGauges();
  buildTape();
  post('ready');
})();
