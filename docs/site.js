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
void main() {
  vec2 p = (uv-.5)*vec2(2.12, -2.12);
  float r = length(p), a = atan(p.y, p.x), t = age;
  float rim = smoothstep(.46, .93, r);
  float turn = .42*rim*rim*(1.-open);
  vec2 q = mat2(cos(turn), sin(turn), -sin(turn), cos(turn))*p*(1.-.10*open);
  vec3 c = pow(texture2D(view, vec2(.5, .52)+q*vec2(.375, -.395)+shift).rgb, vec3(2.2));
  // Fat arms of light wind in from the edge, and draw back when you point at the portal.
  float edge = .80+.09*open+.075*(1.-.6*open)*sin(a*7.-r*9.+t*.9);
  vec3 pale = mix(hue, vec3(1.), .45);
  c = mix(c, mix(hue, vec3(1.), .72), smoothstep(edge-.042, edge-.030, r));
  c = mix(c, mix(hue*.95, pale, smoothstep(-.12, .12, sin(7.*a+15.*r-1.5*t))), smoothstep(edge-.012, edge, r));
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
    const gate = { box, view, link, canvas: document.createElement('canvas'), open: 0, wanted: 0, age: 3+i*2.7, ready: false, texture: gl.createTexture() };
    gate.ink = gate.canvas.getContext('2d');
    for (const [name, wanted] of [['pointerenter', 1], ['focus', 1], ['pointerleave', 0], ['blur', 0]])
      link.addEventListener(name, () => { gate.wanted = wanted; wake(); });
    const load = () => {
      gate.hue = [0, 2, 4].map(n => (parseInt(box.dataset.hue.slice(n, n+2), 16)/255)**2.2);
      gl.bindTexture(gl.TEXTURE_2D, gate.texture);
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, gl.RGB, gl.UNSIGNED_BYTE, view);
      for (const side of [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T]) gl.texParameteri(gl.TEXTURE_2D, side, gl.CLAMP_TO_EDGE);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
      gate.ready = true;
      wake();
    };
    // Another floor puts another picture behind the portal.
    view.addEventListener('load', load);
    if (view.complete && view.naturalWidth) load();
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
        const w = Math.round(Math.min(440, r.width*.848*Math.min(2.5, devicePixelRatio))), h = Math.round(w*1.1775);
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
const seats = [...document.querySelectorAll('.map li')].map(item => ({ item, room: Number(item.dataset.room), box: item.querySelector('.portal'), view: item.querySelector('.view') }));
portals();

// ---- The seed: these are the game's own dice (seed.gd and health.gd), so a seed gives the same floor here and there ----
const LETTERS = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
// Every fight has a number. HOMES says which ones a room can get, and how often: [number, chance].
const HOMES = {
  1: [[0, 1], [1, 1], [11, 3], [4, 1], [6, 2], [15, 3], [16, 3], [23, 2], [24, 3], [25, 4], [35, 3], [36, 3], [43, 4], [47, 3], [48, 4], [55, 4], [56, 3], [63, 4]],
  2: [[0, 1], [1, 1], [2, 1], [3, 2], [12, 4], [4, 2], [5, 1], [6, 1], [7, 2], [9, 1], [10, 3], [17, 4], [18, 3], [26, 5], [27, 3], [28, 3], [37, 4], [38, 3], [44, 4], [49, 4], [50, 3], [57, 4], [58, 3], [64, 4]],
  5: [[0, 1], [1, 1], [14, 4], [4, 1], [6, 1], [21, 4], [22, 4], [29, 4], [30, 4], [31, 3], [39, 4], [40, 3], [45, 4], [51, 4], [52, 3], [59, 4], [60, 3], [65, 4]],
  7: [[0, 1], [2, 3], [3, 2], [13, 4], [5, 3], [7, 1], [8, 3], [19, 4], [20, 3], [32, 3], [33, 4], [34, 3], [41, 4], [42, 3], [46, 4], [53, 4], [54, 3], [61, 4], [62, 3], [66, 4]] };
// How many monsters stand in fight number n.
const CROWDS = '1111222222211112222222233333333333344444444111122222222333333334444';
const crowd = n => Number(CROWDS[n]);
const BOSSES = 4;

function dice(text, day = 1) {
  const cut = n => BigInt.asUintN(64, n);
  const more = (1442695040888963407n << 1n) | 1n;
  const number = [...text].reduce((sum, letter) => sum*32n+BigInt(LETTERS.indexOf(letter)), 0n);
  let state = cut(more);
  state = cut(cut(state+number*1000003n+BigInt(day)*7919n)*6364136223846793005n+cut(more));
  const roll = () => {
    const old = state;
    state = cut(old*6364136223846793005n+cut(more));
    const x = Number(BigInt.asUintN(32, ((old >> 18n) ^ old) >> 27n)), turn = Number(old >> 59n);
    return ((x >>> turn) | (x << (-turn & 31))) >>> 0;
  };
  // A whole number from 0 to `top`, all equally likely. With one choice there is no roll.
  const upTo = top => {
    if (!top) return 0;
    const count = top+1, least = (2**32-count)%count;
    let n;
    do n = roll(); while (n < least);
    return n%count;
  };
  const pick = list => list[upTo(list.length-1)];
  const shuffle = list => {
    const deck = [...list];
    for (let i = deck.length-1; i > 0; i--) {
      const j = upTo(i);
      [deck[i], deck[j]] = [deck[j], deck[i]];
    }
    return deck;
  };
  return { upTo, pick, shuffle };
}

function deal(text) {
  const { upTo, pick, shuffle } = dice(text);
  const order = shuffle([1, 2, 5, 7]), later = order.slice(1);
  const doors = { 6: pick(later) };
  [doors[3], doors[4]] = shuffle([order[0], ...order].filter(room => room !== doors[6]));
  const looks = {}, fights = {};
  for (const room of [1, 2, 5, 7]) looks[room] = upTo(2);
  // One monster in the first room, then two and three in either order, then three or four.
  const many = [1, ...shuffle([2, 3]), 3+upTo(1)];
  for (const room of [1, 5, 7, 2])
    fights[room] = pick(HOMES[room].flatMap(([fight, often]) =>
      crowd(fight) === many[order.indexOf(room)] && !Object.values(fights).includes(fight) ? Array(often).fill(fight) : []));
  const prize = 3+upTo(1), pill = upTo(5);
  // The game rolls these dice for treasures that come out of a hat of their own by now. Without them everything after this would be another floor.
  shuffle([...Array(27).keys()]);
  // The bosses take turns, and the first letter says who begins.
  looks[8] = (LETTERS.indexOf(text[0])+1)%BOSSES;
  const traps = shuffle([...later, 4]).slice(0, 2);
  // The secret room is behind one of the four, where the map has room for it.
  const hidden = pick(order.filter(room => Object.values(doors).filter(host => host === room).length < 2));
  // Which of the seven it is comes from dice of its own.
  looks[9] = dice(text, 2000).shuffle([...Array(7).keys()])[0];
  return { order, doors, looks, fights, prize, pill, traps, hidden, corn: shuffle(order).slice(0, 1) };
}

const PLACES = {
  1: ['Glasshouse', '4df0a8'], 11: ['Night Garden', '28e8c4'], 21: ['Frost House', '9cd8ff'],
  2: ['Moon Court', '5ab8ff'], 12: ['Blood Moon', 'ff3222'], 22: ['Blossom Court', 'ff9cc4'],
  5: ['Ember Forge', 'ff7424'], 15: ['Ghost Forge', '3c9cff'], 25: ['Poison Forge', '8cf01c'],
  7: ['Sunken Temple', '36e4e0'], 17: ['Black Abyss', '5a5cff'], 27: ['Kelp Forest', 'e0b428'],
  8: ['Eclipse Hall', 'ff2038'], 18: ['Daybreak Roof', 'ff7a3c'], 28: ['Midwinter Square', '6ea2ff'], 38: ['The Thirsty Well', '2ed8b0'],
  9: ['Popcorn Palace', 'e6ecff'], 19: ['After Hours', 'ff3ab4'], 29: ['Lucky Seven', 'ff4a4a'], 39: ['The Observatory', '5a7aff'],
  49: ['The Hoard', 'ffae1a'], 59: ['The Spring', '2ee8d8'], 69: ['Mirror Cabinet', 'a07aff'] };
const HALLS = { 8: 'eclipse-hall', 18: 'daybreak-roof', 28: 'midwinter-square', 38: 'thirsty-well' };
const form = document.querySelector('.seed');
const field = form.querySelector('input');
const list = document.querySelector('.map ul');
let shown = 'CUCURUCU';
let round = 0;

const tidy = words => {
  const text = words.toUpperCase().replace(/[\s-]/g, '');
  return text.length === 8 && [...text].every(letter => LETTERS.includes(letter)) ? text : '';
};
const pretty = text => text.slice(0, 4)+' '+text.slice(4);

// Put every room in its place: the four fights and the boss in a row, the chest and the shop on one side, the cursed room on the other.
// The secret room gets the side that its neighbour has left.
function arrange(floor) {
  for (const seat of seats) {
    const { item, room, box, view } = seat;
    const hangs = room === 9 ? floor.hidden : floor.doors[room];
    const step = room === 8 ? 5 : floor.order.indexOf(hangs || room)+1;
    const taken = room === 9 && [3, 6].some(other => floor.doors[other] === hangs);
    const side = !hangs ? 0 : room === 4 || taken ? 1 : -1;
    seat.turn = step*3+(side && (side > 0 ? 2 : 1));
    item.style.setProperty('--step', step);
    item.dataset.side = side;
    const name = item.querySelector('.name');
    if (floor.looks[room] !== undefined) {
      const place = room+10*floor.looks[room];
      name.textContent = PLACES[place][0];
      box.dataset.hue = PLACES[place][1];
      item.style.setProperty('--hue', '#'+PLACES[place][1]);
      view.src = `portals/view-${place}.webp`;
      if (room === 8) item.querySelector('a').hash = HALLS[place];
    }
    name.querySelector('.mark')?.remove();
    if (floor.traps.includes(room)) {
      const mark = document.createElement('span');
      mark.className = 'mark';
      mark.textContent = ' (trapped)';
      name.append(mark);
    }
  }
  list.append(...seats.sort((a, b) => a.turn-b.turn).map(seat => seat.item));
}

async function turnTo(text) {
  shown = text;
  const mine = ++round;
  const floor = deal(text);
  if (calm.matches) return arrange(floor);
  const rings = () => seats.flatMap(({ box, turn }) => [...box.children].map(part => ({ part, turn })));
  await Promise.allSettled(rings().map(({ part }) => part.animate([{ transform: 'scale(0)' }], { duration: 170, easing: 'ease-in', fill: 'forwards' }).finished));
  if (mine !== round) return;   // somebody dealt again in the meantime
  arrange(floor);
  for (const { part, turn } of rings()) {
    for (const old of part.getAnimations()) old.cancel();
    part.animate([{ transform: 'scale(0)' }, { transform: 'scale(1.07)', offset: .65 }, { transform: 'scale(1)' }], { duration: 430, delay: (turn-3)*32, easing: 'ease-out', fill: 'backwards' });
  }
}
form.hidden = false;
form.addEventListener('submit', event => { event.preventDefault(); field.blur(); });
field.addEventListener('input', () => {
  const text = tidy(field.value);
  if (text && text !== shown) turnTo(text);
});
field.addEventListener('blur', () => { field.value = pretty(shown); });
form.querySelector('button').addEventListener('click', () => {
  const text = [...crypto.getRandomValues(new Uint8Array(8))].map(n => LETTERS[n%32]).join('');
  field.value = pretty(text);
  turnTo(text);
});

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
  const x = ring.left+ring.width/2, y = ring.top+ring.height*.512;
  const far = 1.25*Math.hypot(Math.max(x, innerWidth-x), Math.max(y, innerHeight-y));
  const trip = document.startViewTransition(() => {
    if (location.hash !== link.hash) location.hash = link.hash;
    room.scrollIntoView();
  });
  await trip.ready;
  root.animate(
    { clipPath: [`ellipse(${ring.width*.38}px ${ring.height*.38}px at ${x}px ${y}px)`, `ellipse(${far}px ${far*1.18}px at ${x}px ${y}px)`] },
    { duration: 700, easing: 'cubic-bezier(.6, 0, .3, 1)', pseudoElement: '::view-transition-new(root)' });
});

// ---- The apps: until the release of this version is out on GitHub, the links lead to the one before it ----
const apps = document.getElementById('apps');
const releases = 'https://api.github.com/repos/izhechev/the-sun-is-loaded/releases/';
fetch(`${releases}tags/${apps.dataset.release}`)
  .then(answer => answer.ok ? answer : fetch(`${releases}latest`))
  .then(answer => answer.ok ? answer.json() : { assets: [] })
  .then(release => {
    for (const link of apps.querySelectorAll('[data-file]')) {
      const file = release.assets.find(asset => asset.name === link.dataset.file);
      if (file) link.href = file.browser_download_url; else link.remove();
    }
    apps.hidden = !apps.querySelector('[data-file]');
  })
  .catch(() => {});
