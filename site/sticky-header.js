// Card 160: once the hero's "Set up your loop" has scrolled out of view (above
// the window), the header sticks to the top and shows a smaller one with the same
// target. At the top of the page the header looks as before, and the second button
// stays hidden, so screen readers and the keyboard meet only one at a time.
(function () {
  var header = document.querySelector('.site-header');
  var heroButton = document.querySelector('[data-hero-start]');
  var button = header && header.querySelector('.header-start');
  if (!header || !heroButton || !button || !('IntersectionObserver' in window)) return;
  var root = document.documentElement;

  // The body keeps the header's height while it is fixed, so nothing moves.
  function keepSpace() {
    root.style.setProperty('--header-space', header.offsetHeight + 'px');
  }

  function stick(on) {
    if (on === header.classList.contains('stuck')) return;
    if (on) keepSpace();
    header.classList.toggle('stuck', on);
    root.classList.toggle('header-stuck', on);
    button.hidden = !on;
  }

  new IntersectionObserver(function (entries) {
    var entry = entries[entries.length - 1];
    stick(!entry.isIntersecting && entry.boundingClientRect.bottom <= 0);
  }).observe(heroButton);

  window.addEventListener('resize', function () {
    if (!header.classList.contains('stuck')) return;
    header.classList.remove('stuck');
    keepSpace();
    header.classList.add('stuck');
  });
})();
