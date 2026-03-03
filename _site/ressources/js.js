document.querySelectorAll('.carrousel').forEach((carrousel, carrouselIndex) => {
  const slides = carrousel.querySelector('.carrousel_slides');
  const slideItems = carrousel.querySelectorAll('.carrousel_slide');
  const count = slideItems.length;

  slides.style.setProperty('--count', count);

  // Re-ID the radio inputs to be unique per carousel
  carrousel.querySelectorAll('input[type="radio"]').forEach((radio, index) => {
    radio.setAttribute('id', `c${carrouselIndex}_s${index + 1}`);
    radio.setAttribute('name', `carrousel${carrouselIndex}`);
  });

  slideItems.forEach((slide, index) => {
    const label = document.createElement('label');
    const nextIndex = (index + 1) % count;
    label.setAttribute('for', `c${carrouselIndex}_s${nextIndex + 1}`);
    label.append(...slide.childNodes);
    slide.appendChild(label);
  });

  const dots = carrousel.querySelectorAll('.carrousel_dots label');

  // Re-ID dot labels too
  dots.forEach((dot, index) => {
    dot.setAttribute('for', `c${carrouselIndex}_s${index + 1}`);
  });

  carrousel.querySelectorAll('input[type="radio"]').forEach((radio, index) => {
    radio.addEventListener('change', () => {
      slides.style.transform = `translateX(${index * (-100 / count)}%)`;
      dots.forEach(dot => dot.classList.remove('active'));
      dots[index].classList.add('active');
    });
  });
});