// Card 261: the Copy controls in the install ways. A click puts the value next to
// the control on the clipboard; the control reads "Copied" for a moment, and a
// status line tells a screen reader what was copied. Where the browser does not let
// the page copy, the value is selected, ready to be copied by hand. counting.js
// listens for "value-copied"; copying works without it.
(function () {
  var MOMENT = 2000;
  var section = document.getElementById('start');
  var status = section && section.querySelector('[role=status]');
  if (!status) return;
  var statusTimer;

  function say(text) {
    clearTimeout(statusTimer);
    status.textContent = text;
    statusTimer = setTimeout(function () { status.textContent = ''; }, MOMENT);
  }

  function copied(control, value) {
    clearTimeout(control.copiedTimer);
    control.textContent = 'Copied';
    control.classList.add('done');
    control.copiedTimer = setTimeout(function () {
      control.textContent = 'Copy';
      control.classList.remove('done');
    }, MOMENT);
    say('Copied ' + value);
    control.dispatchEvent(new CustomEvent('value-copied', { bubbles: true }));
  }

  section.addEventListener('click', function (e) {
    var control = e.target.closest('.copy button');
    if (!control) return;
    var code = control.parentElement.querySelector('code');
    var value = code.textContent;
    function selectIt() { window.getSelection().selectAllChildren(code); }
    if (!navigator.clipboard) return selectIt();
    navigator.clipboard.writeText(value).then(function () { copied(control, value); }, selectIt);
  });
})();
