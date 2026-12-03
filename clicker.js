// Clean non-blocking z-index layer fix (no stopPropagation)
(function () {
  const st = document.createElement('style');
  st.textContent = `
    button, select, input, textarea, a, .dock { position: relative; z-index: 50; pointer-events: auto; }
    #v86_screen { position: relative; z-index: 1; }
  `;
  document.head.appendChild(st);
})();
