// Project Kit landing page and guides: reveals on scroll, example tabs, copy
// buttons, count-up numbers, replays of the animations. Without this script
// every section is shown as it is; with reduced motion asked for, nothing
// moves.
(function () {
  'use strict';
  var root = document.documentElement;
  root.classList.remove('no-js');
  root.classList.add('js');
  var still = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  // Reveal on scroll: one observer for the sections' elements.
  var targets = document.querySelectorAll('.reveal, .cycle, .ladder, .cost li, .anim, .shot');
  if (still || !('IntersectionObserver' in window)) {
    targets.forEach(function (el) { el.classList.add('is-visible'); });
  } else {
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (!entry.isIntersecting) return;
        entry.target.classList.add('is-visible');
        countUp(entry.target);
        io.unobserve(entry.target);
      });
    }, { rootMargin: '0px 0px -8% 0px', threshold: 0.12 });
    targets.forEach(function (el) { io.observe(el); });
  }

  // Count-up on the numbers marked data-count.
  function countUp(scope) {
    var els = scope.matches && scope.matches('[data-count]') ? [scope] : scope.querySelectorAll('[data-count]');
    Array.prototype.forEach.call(els, function (el) {
      var end = parseInt(el.getAttribute('data-count'), 10);
      if (!end || el.dataset.counted) return;
      el.dataset.counted = '1';
      var start = null, duration = 1100;
      function frame(t) {
        if (start === null) start = t;
        var k = Math.min(1, (t - start) / duration);
        el.textContent = String(Math.round(end * (1 - Math.pow(1 - k, 3))));
        if (k < 1) window.requestAnimationFrame(frame);
      }
      window.requestAnimationFrame(frame);
    });
  }

  // Sticky navigation gets a shadow once the page scrolls.
  var nav = document.querySelector('.nav');
  if (nav) {
    var onScroll = function () { nav.classList.toggle('is-scrolled', window.scrollY > 8); };
    window.addEventListener('scroll', onScroll, { passive: true });
    onScroll();
  }

  // Theme: the stored choice, or else the system's, which it follows live.
  var toggle = document.querySelector('.theme-toggle');
  var darkQuery = window.matchMedia('(prefers-color-scheme: dark)');
  function stored(key) { try { return localStorage.getItem(key); } catch (e) { return null; } }
  function store(key, value) { try { localStorage.setItem(key, value); } catch (e) { /* private mode */ } }
  function applyTheme(theme) {
    root.setAttribute('data-theme', theme);
    if (toggle) {
      var label = toggle.getAttribute(theme === 'dark' ? 'data-label-light' : 'data-label-dark');
      toggle.setAttribute('aria-label', label);
      toggle.title = label;
    }
  }
  var chosen = stored('pk-theme');
  applyTheme(chosen === 'dark' || chosen === 'light' ? chosen : (darkQuery.matches ? 'dark' : 'light'));
  var onSystem = function (e) {
    var c = stored('pk-theme');
    if (c !== 'dark' && c !== 'light') applyTheme(e.matches ? 'dark' : 'light');
  };
  if (darkQuery.addEventListener) darkQuery.addEventListener('change', onSystem);
  if (toggle) {
    toggle.addEventListener('click', function () {
      var next = root.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
      store('pk-theme', next);
      applyTheme(next);
    });
  }

  // The language link remembers the choice, so the detection leaves it alone.
  document.querySelectorAll('[data-lang]').forEach(function (a) {
    a.addEventListener('click', function () { store('pk-lang', a.getAttribute('data-lang')); });
  });

  // Tabs of the examples, with the keyboard pattern of the ARIA guide.
  document.querySelectorAll('[data-tabs]').forEach(function (box) {
    var tabs = Array.prototype.slice.call(box.querySelectorAll('[role="tab"]'));
    function select(tab, focus) {
      tabs.forEach(function (t) {
        var on = t === tab;
        t.setAttribute('aria-selected', String(on));
        t.tabIndex = on ? 0 : -1;
        document.getElementById(t.getAttribute('aria-controls')).hidden = !on;
      });
      if (focus) tab.focus();
    }
    tabs.forEach(function (tab, i) {
      tab.addEventListener('click', function () { select(tab, false); });
      tab.addEventListener('keydown', function (e) {
        var next = null;
        if (e.key === 'ArrowRight') next = tabs[(i + 1) % tabs.length];
        else if (e.key === 'ArrowLeft') next = tabs[(i - 1 + tabs.length) % tabs.length];
        else if (e.key === 'Home') next = tabs[0];
        else if (e.key === 'End') next = tabs[tabs.length - 1];
        if (next) { e.preventDefault(); select(next, true); }
      });
    });
  });

  // Replay: an animated terminal or conversation plays again from the start.
  document.querySelectorAll('[data-replay]').forEach(function (btn) {
    btn.addEventListener('click', function () {
      var box = btn.closest('.anim');
      if (!box) return;
      box.classList.remove('is-visible');
      void box.offsetWidth;            // restarts the CSS animations
      box.classList.add('is-visible');
    });
  });

  // Copy buttons: copy the text of the element named by data-copy.
  document.querySelectorAll('[data-copy]').forEach(function (btn) {
    var label = btn.textContent;
    btn.addEventListener('click', function () {
      var text = document.getElementById(btn.getAttribute('data-copy')).textContent.trim();
      var done = function (ok) {
        var en = (root.lang || '').indexOf('en') === 0;
        btn.textContent = ok ? (en ? 'Copied' : 'Copiado') : (en ? 'Select and copy' : 'Selecione e copie');
        btn.classList.toggle('is-done', ok);
        window.setTimeout(function () { btn.textContent = label; btn.classList.remove('is-done'); }, 1800);
      };
      if (navigator.clipboard && window.isSecureContext) {
        navigator.clipboard.writeText(text).then(function () { done(true); }, function () { done(false); });
      } else {
        done(false);
      }
    });
  });
})();
