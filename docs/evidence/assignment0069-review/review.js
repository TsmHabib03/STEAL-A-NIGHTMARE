'use strict';
(() => {
  const data = window.reviewData;
  const element = id => document.getElementById(id);
  const range = element('timeline');
  const frame = element('frame');
  let playing = false;
  let sample = 0;
  let started = 0;
  let view = 'front';
  const images = {};
  function draw(index) {
    sample = Math.max(0, Math.min(47, Math.round(index)));
    range.value = String(sample);
    frame.style.backgroundPosition = `${(sample % 8) * 100 / 7}% ${Math.floor(sample / 8) * 100 / 5}%`;
    const time = data.times[sample];
    element('time').textContent = `${time.toFixed(3)} s`;
    element('sample').textContent = `Sample ${sample + 1} of 48`;
    element('phase').textContent = sample === 0 ? 'Neutral' : sample === 24 ? 'Peak expansion' : sample < 24 ? 'Expanding' : 'Contracting';
    for (const [prefix, key] of [['source', 'source'], ['candidate', 'candidate']]) {
      const dimensions = data.dimensions[key][sample * 2];
      element(`${prefix}Height`).textContent = dimensions[2].toFixed(6);
      element(`${prefix}Depth`).textContent = dimensions[1].toFixed(6);
      element(`${prefix}Width`).textContent = dimensions[0].toFixed(6);
    }
  }
  function pause() {
    playing = false;
    element('play').textContent = 'Play';
  }
  function seek(index) {
    pause();
    draw(index);
  }
  function tick(now) {
    if (!playing) return;
    const speed = Number(element('speed').value);
    draw(Math.floor((((now - started) * speed / 1000) % 4) * 12));
    requestAnimationFrame(tick);
  }
  element('play').addEventListener('click', () => {
    if (playing) return pause();
    playing = true;
    element('play').textContent = 'Pause';
    started = performance.now() - data.times[sample] * 1000 / Number(element('speed').value);
    requestAnimationFrame(tick);
  });
  range.addEventListener('input', () => seek(Number(range.value)));
  element('speed').addEventListener('change', pause);
  element('neutral').addEventListener('click', () => seek(0));
  element('peak').addEventListener('click', () => seek(24));
  element('contract').addEventListener('click', () => seek(36));
  element('end').addEventListener('click', () => seek(47));
  for (const name of ['front', 'side']) {
    const image = new Image();
    image.src = `${name}-frames.webp`;
    image.onerror = () => { element('error').textContent = 'A frame atlas could not load. Open the standalone GIF links below.'; };
    images[name] = image;
    element(name).addEventListener('click', () => {
      view = name;
      frame.style.backgroundImage = `url('${view}-frames.webp')`;
      for (const button of ['front', 'side']) element(button).setAttribute('aria-pressed', String(button === view));
    });
  }
  document.addEventListener('visibilitychange', () => { if (document.hidden) pause(); });
  draw(0);
})();
