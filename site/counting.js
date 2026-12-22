// What the page counts. PostHog EU counts page views, clicks anywhere on the
// page (autocapture) and how far it is scrolled (sent on leaving the page),
// without cookies (card 89). posthog-1.458.9.js is posthog-js (MIT), served from
// here. Clicks on Set up your loop also say where on the page they happened
// (card 197), and clicks on a link to the repository say which link it was
// (card 206; the links open the repository, the script only counts).
// Card 247: every event says which hero the visitor saw (data-hero-variant on
// the hero), so a later test of two heroes needs nothing new here.
(function () {
  var ph = window.posthog;
  var hero = document.querySelector('[data-hero-variant]');
  var heroVariant = hero ? hero.getAttribute('data-hero-variant') : null;
  if (ph && ph.init) {
    ph.init('phc_wm3Vc7WmUS2UwRA76K9SCKr8wtxbY4xP6qsEioYJo8hN', {
      loaded: function (posthog) { if (heroVariant) posthog.register({ hero_variant: heroVariant }); },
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

  // Card 197: where on the page a visitor clicks Set up your loop: the button,
  // the section under the middle of the window (fixed id, heading as it reads
  // now, place in the order of the page) and how far the page is scrolled.
  function whereOnThePage(button) {
    var sections = document.querySelectorAll('main > section');
    var middle = window.innerHeight / 2;
    var where = { button: button, section_id: null, section_heading: null, section_position: null };
    for (var i = 0; i < sections.length; i++) {
      var box = sections[i].getBoundingClientRect();
      if (box.top <= middle && box.bottom > middle) {
        var heading = sections[i].querySelector('h1, h2');
        where.section_id = sections[i].id || null;
        where.section_heading = heading ? heading.textContent.replace(/\s+/g, ' ').trim() : null;
        where.section_position = i + 1;
        break;
      }
    }
    var room = document.documentElement.scrollHeight - window.innerHeight;
    where.scroll_percent = room > 0 ? Math.round(window.scrollY / room * 100) : 0;
    return where;
  }

  // Card 207: which way to install a visitor opens and, where the page can see
  // it, which one they use: a command copied by hand (Claude Code, skills CLI) or a
  // click on the zip's download link. Copy controls and next steps: card 261, below.
  var COPYABLE = { 'claude-code': true, 'skills-cli': true };
  function wayOf(el) { return el && el.closest ? el.closest('[data-install-way]') : null; }
  document.addEventListener('toggle', function (e) {
    var way = e.target;
    if (way.matches && way.matches('[data-install-way]') && way.open) {
      track('install_way_opened', { way: way.getAttribute('data-install-way') });
    }
  }, true);
  document.addEventListener('copy', function () {
    var node = window.getSelection && window.getSelection().anchorNode;
    var el = node && (node.nodeType === 1 ? node : node.parentElement);
    var way = wayOf(el);
    if (way && el.closest('code') && COPYABLE[way.getAttribute('data-install-way')]) {
      track('install_command_copied', { way: way.getAttribute('data-install-way') });
    }
  });
  document.addEventListener('click', function (e) {
    var way = wayOf(e.target.closest('a'));
    if (way && way.getAttribute('data-install-way') === 'zip') track('install_download_click', { way: 'zip' });
  }, true);

  // Card 261: a click on a link that leads to the next step of a way, and a value
  // copied with its Copy control (copy.js says when), each with the way it belongs to.
  document.addEventListener('click', function (e) {
    var step = e.target.closest('[data-install-step]');
    if (step) track('install_step_click', { way: wayOf(step).getAttribute('data-install-way'), target: step.getAttribute('data-install-step') });
  });
  document.addEventListener('value-copied', function (e) {
    track('install_copy', { way: wayOf(e.target).getAttribute('data-install-way') });
  });

  // Card 206: a click on a link to the repository, under the link's own id.
  document.addEventListener('click', function (e) {
    var link = e.target.closest('[data-repository-link]');
    if (link) track('repository_link_click', { target: link.getAttribute('data-repository-link') });
    var start = e.target.closest('[data-set-up-your-loop]');
    if (start) track('set_up_your_loop_click', whereOnThePage(start.getAttribute('data-set-up-your-loop')));
  });
})();
