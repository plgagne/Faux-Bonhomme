document.addEventListener('click', (e) => {
  const img = e.target.closest('.article img:not(.carrousel_figure_img)');
  if (!img) return;

  img.classList.toggle('fullscreen');
});

document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') {
    document.querySelectorAll('img.fullscreen').forEach(img => {
      img.classList.remove('fullscreen');
    });
  }
});