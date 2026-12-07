(function () {
  var URL_PATTERN = /^https?:\/\/.+/;
  function field(name) { return document.querySelector('input[name="Launchpad.Code.AppClass_0_' + name + '"]'); }
  function texts() { var i = document.getElementById('lp-form-i18n'); return i ? i.dataset : {}; }
  function message(text) {
    var box = document.getElementById('lp-form-message');
    if (!box) {
      box = document.createElement('div'); box.id = 'lp-form-message'; box.className = 'box errormessage';
      var anchor = field('url').closest('dd') || field('url'); anchor.parentNode.insertBefore(box, anchor);
    }
    box.textContent = text; box.style.display = text ? '' : 'none';
  }
  function validate() {
    var title = field('title'), url = field('url'), t = texts(), problems = [];
    if (!title || !url) { return true; }
    if (!title.value.trim()) { problems.push(t.title || 'Title is required.'); }
    if (!URL_PATTERN.test(url.value.trim())) { problems.push(t.url || 'The URL must start with http:// or https://'); }
    message(problems.join(' '));
    return problems.length === 0;
  }
  document.addEventListener('DOMContentLoaded', function () {
    var url = field('url'), title = field('title');
    if (!url || !title) { return; }
    url.setAttribute('pattern', 'https?://.+'); url.setAttribute('title', texts().url || ''); title.setAttribute('required', 'required');
  });
  // Runs before XWiki's own save handler (capture phase), which submits the form over AJAX and
  // cannot show a server-side validation page.
  document.addEventListener('click', function (event) {
    var button = event.target.closest('[name="action_save"], [name="action_saveandcontinue"]');
    if (!button || !field('url')) { return; }
    if (!validate()) { event.preventDefault(); event.stopImmediatePropagation(); }
  }, true);
})();

