// HyperC Click-Guard (clicker.js): Keeps all UI buttons, selects & docks clickable above v86
(function () {
  const style = document.createElement('style');
  style.textContent = `
    button, select, input, .dock, .wt, .row { position: relative; z-index: 9999 !important; pointer-events: auto !important; }
    #v86_screen, #v86_screen canvas, #v86_screen div { pointer-events: none !important; z-index: 1 !important; }
  `;
  document.head.appendChild(style);
  document.addEventListener('pointerdown', (e) => {
    const el = e.target.closest('button, select, input, textarea');
    if (el) { e.stopPropagation(); }
  }, true);
})();
