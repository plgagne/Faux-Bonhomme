const slides = document.querySelector('.carrousel_slides');
const slideItems = document.querySelectorAll('.carrousel_slide');
const count = slideItems.length;
slides.style.setProperty('--count', count);

slideItems.forEach((slide, index) => {
  const label = document.createElement('label');
  const nextIndex = (index + 1) % count;
  label.setAttribute('for', `s${nextIndex + 1}`);
  label.append(...slide.childNodes);
  slide.appendChild(label);
});

const dots = document.querySelectorAll('.carrousel_dots label');

document.querySelectorAll('.carrousel input[type="radio"]').forEach((radio, index) => {
  radio.addEventListener('change', () => {
    slides.style.transform = `translateX(${index * (-100 / count)}%)`;
    dots.forEach(dot => dot.classList.remove('active'));
    dots[index].classList.add('active');
  });
});