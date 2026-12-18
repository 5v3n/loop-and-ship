// Smoke test while the repository is private (card 75): links into the
// repository open a "Coming soon" note. PostHog EU counts page views, clicks
// anywhere on the page (autocapture) and how far it is scrolled (sent on leaving
// the page), without cookies (card 89). posthog-1.458.9.js is posthog-js (MIT),
// served from here.
(function () {
  var ph = window.posthog;
  if (ph && ph.init) {
    ph.init('phc_wm3Vc7WmUS2UwRA76K9SCKr8wtxbY4xP6qsEioYJo8hN', {
      api_host: 'https://eu.i.posthog.com',
      cookieless_mode: 'always',
      autocapture: true,
      capture_pageview: true,
      capture_pageleave: true,
      disable_session_recording: true,
      disable_surveys: true,
      advanced_disable_flags: true
    });
  }
  function track(event, props) {
    try { if (ph && ph.capture) ph.capture(event, props); } catch (e) {}
  }

  var note = document.querySelector('[data-testid=coming-soon]');
  var lastLink = null;
  function open(link) {
    lastLink = link;
    note.hidden = false;
    var first = note.querySelector('a, button');
    if (first) first.focus();
  }
  function close() {
    note.hidden = true;
    if (lastLink) lastLink.focus();
  }

  document.addEventListener('click', function (e) {
    var link = e.target.closest('[data-coming-soon]');
    if (link) {
      e.preventDefault();
      track('coming_soon_click', { target: link.getAttribute('data-coming-soon') });
      open(link);
      return;
    }
    var keep = e.target.closest('[data-keep-posted]');
    if (keep) track('keep_me_posted_click', { from: keep.getAttribute('data-keep-posted') });
    if (e.target.closest('[data-soon-close]')) close();
  });
  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape' && !note.hidden) close();
  });
})();
