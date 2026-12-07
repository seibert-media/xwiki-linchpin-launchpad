document.addEventListener('click', function (event) {
  var star = event.target.closest('a.lp-star');
  if (!star) { return; }
  event.preventDefault();
  var url = star.getAttribute('href').replace(/&back=[^&]*/, '');
  fetch(url, { credentials: 'same-origin' }).then(function (response) {
    if (response.ok) { star.classList.toggle('lp-star-on'); }
  });
});
