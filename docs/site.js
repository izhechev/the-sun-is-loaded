// The page works without any of this. It adds the moving picture, the swirling portals and the way they open.
const root = document.documentElement;
const calm = matchMedia('(prefers-reduced-motion: reduce)');
const wide = matchMedia('(min-aspect-ratio: 1/1) and (min-width: 48rem)');

// ---- The throw at the top of the page ----
const film = document.querySelector('.hero video');
const hold = document.querySelector('.hold');
let held = calm.matches || Boolean(navigator.connection && navigator.connection.saveData);
let seen = true;

function roll() {
  const name = wide.matches ? 'hero-wide.mp4' : 'hero-tall.mp4';
  if (!held && !film.src.endsWith(name)) film.src = name;
  if (held || !seen) film.pause();
  else film.play().catch(() => {});
}
film.addEventListener('playing', () => film.classList.add('on'));
film.addEventListener('emptied', () => film.classList.remove('on'));
hold.addEventListener('click', () => {
  held = !held;
  hold.textContent = held ? 'Play video' : 'Pause video';
  roll();
});
hold.textContent = held ? 'Play video' : 'Pause video';
hold.hidden = false;
wide.addEventListener('change', roll);
new IntersectionObserver(([entry]) => { seen = entry.isIntersecting; roll(); }).observe(film);

// ---- Portals: the same swirl as in the game (portal.gdshader) ----
const VERTEX = `attribute vec2 at; varying vec2 uv;
void main() { uv = vec2(at.x*.5+.5, .5-at.y*.5); gl_Position = vec4(at, 0., 1.); }`;
const FRAGMENT = `precision highp float;
uniform sampler2D view; uniform vec3 hue; uniform float age; uniform float open; uniform vec2 shift;
varying vec2 uv;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233)))*43758.5453); }
float noise(vec2 x) {
  vec2 i = floor(x), f = fract(x);
  f = f*f*(3.-2.*f);
  return mix(mix(hash(i), hash(i+vec2(1., 0.)), f.x), mix(hash(i+vec2(0., 1.)), hash(i+vec2(1.)), f.x), f.y);
}
void main() {
  vec2 p = (uv-.5)*vec2(2.12, -2.12);
  float r = length(p), a = atan(p.y, p.x), t = age;
  float rim = smoothstep(.42+.24*open, .93, r);
  float turn = 1.15*rim*rim+.030*sin(r*19.-t*1.7)*(.25+rim);
  vec2 q = mat2(cos(turn), sin(turn), -sin(turn), cos(turn))*p;
  q *= (1.+.012*sin(a*3.+t*.9))*(1.-.10*open);
  vec3 c = pow(texture2D(view, vec2(.5, .52)+q*vec2(.375, -.395)+shift).rgb, vec3(2.2))*1.12;
  float arms = noise(vec2(a*1.9099+r*3.4-t*.32, r*5.-t*.35));
  arms = max(arms, noise(vec2((a+6.2831853)*1.9099+r*3.4-t*.32, r*5.-t*.35))*smoothstep(-2.2, -3.1, a));
  float spiral = .5+.5*sin(5.*a+15.*r-1.6*t+2.*arms);
  c = mix(c, hue*(.35+.75*arms)*mix(.55, 1.25, spiral), smoothstep(.55+.16*open, .98, r+.16*(arms-.5)));
  c += hue*.22*smoothstep(.72, 1., spiral)*smoothstep(.30, .80, r);
  c += mix(hue, vec3(1.), .22)*(1.5*exp(-34.*abs(r-.918))+.20*exp(-8.*abs(r-.90)));
  float inside = 1.-smoothstep(.945, .965, r);
  gl_FragColor = vec4(pow(clamp(c, 0., 1.), vec3(1./2.2))*inside, inside);
}`;

function portals() {
  const scene = document.createElement('canvas');
  const gl = scene.getContext('webgl', { antialias: false, depth: false });
  if (!gl) return;
  const program = gl.createProgram();
  for (const [kind, text] of [[gl.VERTEX_SHADER, VERTEX], [gl.FRAGMENT_SHADER, FRAGMENT]]) {
    const shader = gl.createShader(kind);
    gl.shaderSource(shader, text);
    gl.compileShader(shader);
    gl.attachShader(program, shader);
  }
  gl.linkProgram(program);
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) return;
  gl.useProgram(program);
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
  gl.enableVertexAttribArray(0);
  gl.bindAttribLocation(program, 0, 'at');
  gl.vertexAttribPointer(gl.getAttribLocation(program, 'at'), 2, gl.FLOAT, false, 0, 0);
  const set = name => gl.getUniformLocation(program, name);
  const dial = { hue: set('hue'), age: set('age'), open: set('open'), shift: set('shift') };

  let near = false, waiting = 0, last = 0;
  const gates = [...document.querySelectorAll('.portal')].map((box, i) => {
    const view = box.querySelector('.view');
    const link = box.closest('a');
    const gate = { box, view, link, canvas: document.createElement('canvas'), open: 0, wanted: 0, age: 3+i*2.7, ready: false,
      hue: [0, 2, 4].map(n => (parseInt(box.dataset.hue.slice(n, n+2), 16)/255)**2.2) };
    gate.ink = gate.canvas.getContext('2d');
    for (const [name, wanted] of [['pointerenter', 1], ['focus', 1], ['pointerleave', 0], ['blur', 0]])
      link.addEventListener(name, () => { gate.wanted = wanted; wake(); });
    const load = () => {
      gate.texture = gl.createTexture();
      gl.bindTexture(gl.TEXTURE_2D, gate.texture);
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, gl.RGB, gl.UNSIGNED_BYTE, view);
      for (const side of [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T]) gl.texParameteri(gl.TEXTURE_2D, side, gl.CLAMP_TO_EDGE);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
      gate.ready = true;
      wake();
    };
    if (view.complete && view.naturalWidth) load(); else view.addEventListener('load', load);
    return gate;
  });

  const eye = { x: innerWidth/2, y: innerHeight/2, toX: innerWidth/2, toY: innerHeight/2 };
  function draw(now) {
    waiting = 0;
    if (now-last > 30) {
      const dt = Math.min(.1, (now-last)/1000);
      last = now;
      const ease = 1-Math.exp(-7*dt);
      eye.x += (eye.toX-eye.x)*ease;
      eye.y += (eye.toY-eye.y)*ease;
      for (const gate of gates) {
        if (!gate.ready) continue;
        const r = gate.box.getBoundingClientRect();
        const w = Math.round(Math.min(440, r.width*.8895*Math.min(2.5, devicePixelRatio))), h = Math.round(w*1.1775);
        if (!w) continue;
        if (gate.canvas.width !== w || gate.canvas.height !== h) { gate.canvas.width = w; gate.canvas.height = h; }
        if (scene.width !== w || scene.height !== h) { scene.width = w; scene.height = h; gl.viewport(0, 0, w, h); }
        if (!calm.matches) { gate.open += (gate.wanted-gate.open)*ease; gate.age += dt*(1+1.2*gate.open); }
        const lean = v => Math.max(-.7, Math.min(.7, v));
        gl.uniform3fv(dial.hue, gate.hue);
        gl.uniform1f(dial.age, gate.age);
        gl.uniform1f(dial.open, gate.open);
        gl.uniform2f(dial.shift, calm.matches ? 0 : .085*lean((r.left+r.width/2-eye.x)/900), calm.matches ? 0 : .055*lean((r.top+r.height/2-eye.y)/900));
        gl.bindTexture(gl.TEXTURE_2D, gate.texture);
        gl.drawArrays(gl.TRIANGLES, 0, 3);
        gate.ink.clearRect(0, 0, w, h);
        gate.ink.drawImage(scene, 0, 0);
        if (!gate.canvas.isConnected) gate.view.replaceWith(gate.canvas);
      }
    }
    if (near && !calm.matches) wake();
  }
  function wake() { if (near && !waiting) waiting = requestAnimationFrame(draw); }
  addEventListener('pointermove', e => { if (e.pointerType === 'mouse') { eye.toX = e.clientX; eye.toY = e.clientY; } }, { passive: true });
  addEventListener('resize', wake);
  new IntersectionObserver(([entry]) => { near = entry.isIntersecting; wake(); }, { rootMargin: '10%' }).observe(document.querySelector('.map'));
}
portals();

// ---- Going through: the portal you pick opens until you are in the next room ----
document.addEventListener('click', async event => {
  const link = event.target.closest('a[href^="#"]');
  if (!link || event.defaultPrevented || event.metaKey || event.ctrlKey || event.shiftKey || event.button) return;
  const room = document.querySelector(link.hash);
  if (!room || !room.matches('.room, .hero') || !document.startViewTransition || calm.matches) return;
  event.preventDefault();
  const picture = room.querySelector('img');
  if (!picture.complete) {
    picture.loading = 'eager';
    await Promise.race([picture.decode().catch(() => {}), new Promise(done => setTimeout(done, 900))]);
  }
  const ring = (link.querySelector('.portal') || link).getBoundingClientRect();
  const x = ring.left+ring.width/2, y = ring.top+ring.height*.5126;
  const far = 1.25*Math.hypot(Math.max(x, innerWidth-x), Math.max(y, innerHeight-y));
  const trip = document.startViewTransition(() => {
    if (location.hash !== link.hash) location.hash = link.hash;
    room.scrollIntoView();
  });
  await trip.ready;
  root.animate(
    { clipPath: [`ellipse(${ring.width*.4}px ${ring.height*.4}px at ${x}px ${y}px)`, `ellipse(${far}px ${far*1.18}px at ${x}px ${y}px)`] },
    { duration: 700, easing: 'cubic-bezier(.6, 0, .3, 1)', pseudoElement: '::view-transition-new(root)' });
});
