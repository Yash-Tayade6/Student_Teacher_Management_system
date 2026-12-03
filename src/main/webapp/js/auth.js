(function () {
  var form = document.getElementById('authForm');
  var src = form.elements[form.getAttribute('data-name')];
  var who = document.getElementById('who');
  var avatar = document.getElementById('avatar');
  var barcode = document.getElementById('barcode');
  var toggle = document.getElementById('toggle');
  var err = document.getElementById('err');
  var badge = document.getElementById('roleBadge');
  var signup = form.getAttribute('data-mode') === 'signup';

  function hash(s) { var h = 2166136261; for (var i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 16777619); } return h >>> 0; }
  function drawBarcode(t) {
    var h = hash(t || 'student'); barcode.innerHTML = '';
    for (var i = 0; i < 30; i++) {
      h = (Math.imul(h, 1664525) + 1013904223) >>> 0;
      var b = document.createElement('i'); b.style.width = (1 + (h >>> 28) % 4) + 'px'; barcode.appendChild(b);
    }
  }
  function update() {
    var v = src.value.trim();
    who.textContent = v || who.getAttribute('data-empty');
    avatar.textContent = v ? v.charAt(0).toUpperCase() : '?';
    drawBarcode(v);
  }
  src.addEventListener('input', update); update();

  /* Role switch updates the badge on the card */
  var radios = form.querySelectorAll('input[name=role]');
  function role() { for (var i = 0; i < radios.length; i++) if (radios[i].checked) return radios[i].value; }
  function syncRole() { badge.textContent = role() === 'student' ? 'Student' : 'Teacher'; }
  for (var i = 0; i < radios.length; i++) radios[i].addEventListener('change', syncRole);
  syncRole();

  /* Show / hide password(s) */
  var pws = form.querySelectorAll('[data-pw]');
  toggle.addEventListener('click', function () {
    var show = pws[0].type === 'password';
    for (var i = 0; i < pws.length; i++) pws[i].type = show ? 'text' : 'password';
    toggle.textContent = show ? 'Hide' : 'Show';
    toggle.setAttribute('aria-pressed', show ? 'true' : 'false');
    toggle.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
  });

  function shake() { form.classList.remove('shake'); void form.offsetWidth; form.classList.add('shake'); }

  function problem() {
    var f = form.elements;
    if (!signup) {
      if (!f.username.value.trim() || !f.password.value) return ['Enter both your username and password.', f.username.value.trim() ? f.password : f.username];
      return null;
    }
    if (f.fullName.value.trim().length < 2) return ['Enter your full name.', f.fullName];
    if (!/^[A-Za-z0-9_.]{3,30}$/.test(f.username.value.trim())) return ['Username must be 3-30 letters, numbers, dots or underscores.', f.username];
    if (f.password.value.length < 8) return ['Password must be at least 8 characters.', f.password];
    if (f.password.value !== f.confirm.value) return ['The two passwords do not match.', f.confirm];
    return null;
  }
  form.addEventListener('submit', function (e) {
    var p = problem();
    if (p) { e.preventDefault(); err.textContent = p[0]; shake(); p[1].focus(); }
  });
  if (err.textContent.trim()) shake();
})();
