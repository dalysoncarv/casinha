// A casinha no navegador: os mesmos desenhos, cores e luz do jogo, em WebGL.
// Chão em passos: 1 passo = losango de 16x8 pixels. x vai para a direita-baixo, y para a esquerda-baixo.

export const N = 20, W = 344, H = 264, OX = 172, OY = 88;
export const iso = (x, y) => [(x - y) * 8, (x + y) * 4];
export const chao = (px, py) => [px / 16 + py / 8, py / 8 - px / 16];
const clamp = (v, a, b) => Math.min(Math.max(v, a), b);
const lerp = (a, b, t) => a + (b - a) * t;
const suave = (a, b, v) => { const t = clamp((v - a) / (b - a), 0, 1); return t * t * (3 - 2 * t); };
export const rgb = h => { h = (h || 'ffffff').replace('#', ''); return [0, 2, 4].map(i => parseInt(h.slice(i, i + 2), 16) / 255); };
const mistura = (a, b, t) => a.map((v, i) => lerp(v, b[i], t));
const luma = c => c[0] * .2126 + c[1] * .7152 + c[2] * .0722;

const HORAS = [
  [0, '7872b6', '161433', '262252', '443a7a', '3a3468', 1], [5, '7c74b4', '1d1a42', '3a2f68', '6b4f8c', '4f4480', .8], [6.6, 'e6c6c2', '5a6cb8', 'e79aa0', 'ffd3a0', 'ffc6b0', .1],
  [8.5, 'fdf6ee', '5aa8e6', '9ad3f2', 'e2f3f4', 'ffffff', 0], [16, 'ffffff', '58a4e4', '9ed2f0', 'f2ecd8', 'ffffff', 0], [17.8, 'ffdcbc', '5c6bc0', 'f0907e', 'ffcf8a', 'ffb59a', 0],
  [19.2, 'b49cba', '33306e', '7a4f92', 'e07f7a', '8a5a96', .4], [21, '7c74b6', '19173c', '2b2660', '50428a', '3f3872', 1], [24, '7872b6', '161433', '262252', '443a7a', '3a3468', 1]];

export function ambiente(h) {
  h = clamp(h, 0, 24);
  const k = HORAS.findIndex((a, i) => i < HORAS.length - 1 && h >= a[0] && h <= HORAS[i + 1][0]), a = HORAS[k], b = HORAS[k + 1], t = (h - a[0]) / (b[0] - a[0]);
  const c = i => mistura(rgb(a[i]), rgb(b[i]), t), noite = h < 5.8 || h > 18.8;
  let arco = h >= 18.5 ? (h - 18.5) / 11.5 : h < 6 ? (h + 5.5) / 11.5 : (h - 6) / 12.5;
  arco = ((arco % 1) + 1) % 1;
  return { luz: c(1), topo: c(2), meio: c(3), base: c(4), nuvem: c(5), estrelas: lerp(a[6], b[6], t), noite, astro: noite ? rgb('f6f0d8') : mistura(rgb('ffe9a8'), rgb('ffb070'), clamp((h - 15) / 3, 0, 1)), em: [.1 + .8 * arco, .62 - .46 * Math.sin(arco * Math.PI)] };
}

export const carrega = src => new Promise((ok, erro) => { const i = new Image(); i.onload = () => ok(i); i.onerror = () => erro(new Error('não carregou ' + src)); i.src = src; });

function programa(gl, vs, fs) {
  const p = gl.createProgram();
  for (const [t, s] of [[gl.VERTEX_SHADER, vs], [gl.FRAGMENT_SHADER, fs]]) {
    const o = gl.createShader(t); gl.shaderSource(o, s); gl.compileShader(o);
    if (!gl.getShaderParameter(o, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(o));
    gl.attachShader(p, o);
  }
  gl.linkProgram(p); gl.useProgram(p);
  const u = {};
  return { p, u: n => u[n] ?? (u[n] = gl.getUniformLocation(p, n)) };
}

// ------------------------------------------------------------------ céu
export class Ceu {
  constructor(tela) {
    this.tela = tela;
    const gl = this.gl = tela.getContext('webgl', { alpha: false, antialias: false });
    if (!gl) throw new Error('sem WebGL');
    this.prog = programa(gl, 'attribute vec2 a;void main(){gl_Position=vec4(a,0.,1.);}', `precision highp float;
uniform vec2 g,em;uniform vec3 topo,meio,base,nuvem,astro;uniform float estrelas,lua,tempo,raio;
float acaso(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float ruido(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(acaso(i),acaso(i+vec2(1.,0.)),f.x),mix(acaso(i+vec2(0.,1.)),acaso(i+vec2(1.,1.)),f.x),f.y);}
void main(){vec2 p=vec2(floor(gl_FragCoord.x),g.y-1.-floor(gl_FragCoord.y));
float o=mod(p.x,2.)+2.*mod(p.y,2.);o=o<.5?0.:o>2.5?.25:o<1.5?.5:.75;
float y=p.y/g.y,k=floor(y*22.+o)/22.;
vec3 c=k<.55?mix(topo,meio,k/.55):mix(meio,base,(k-.55)/.45);
float e=acaso(p);if(e>.9975&&y<.8)c+=estrelas*(.35+.65*abs(sin(tempo*.9+e*9000.)))*(1.-y);
vec2 a=p-floor(em*g);float r=length(a);
if(r<raio){if(!(lua>.5&&length(a-vec2(raio*.42,-raio*.2))<raio*.85))c=astro;}
else if(r<raio*1.9)c=mix(c,astro,.16*step(o,1.-(r-raio)/(raio*.9)));
vec2 q=vec2(p.x+floor(tempo*1.6),p.y*2.3);
float v=(ruido(q*.016)*.62+ruido(q*.045+7.)*.28+ruido(q*.12)*.1)*(1.-abs(y-.42)*1.25);
if(v>.654)c=mix(c,nuvem,.62);else if(v>.604&&o<.4)c=mix(c,nuvem,.5);else if(v>.574&&o<.01)c=mix(c,nuvem,.35);
gl_FragColor=vec4(c,1.);}`);
    gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
    const a = gl.getAttribLocation(this.prog.p, 'a'); gl.enableVertexAttribArray(a); gl.vertexAttribPointer(a, 2, gl.FLOAT, false, 0, 0);
  }
  desenha(h, t) {
    const { gl, tela, prog: { u } } = this, w = Math.ceil(innerWidth / 3), a = Math.ceil(tela.clientHeight / 3);
    if (tela.width !== w || tela.height !== a) { tela.width = w; tela.height = a; }
    gl.viewport(0, 0, w, a);
    const m = ambiente(h);
    for (const k of ['topo', 'meio', 'base', 'nuvem', 'astro']) gl.uniform3fv(u(k), m[k]);
    gl.uniform2f(u('g'), w, a); gl.uniform2fv(u('em'), m.em);
    gl.uniform1f(u('estrelas'), m.estrelas); gl.uniform1f(u('lua'), m.noite ? 1 : 0); gl.uniform1f(u('tempo'), t); gl.uniform1f(u('raio'), 14);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
  }
}

// ------------------------------------------------------------------ sala
const VS = `attribute vec2 a_p,a_uv,a_l;attribute vec4 a_c;uniform vec2 tela;varying vec2 uv,l;varying vec4 c;
void main(){uv=a_uv;l=a_l;c=a_c;gl_Position=vec4(a_p.x/tela.x*2.-1.,1.-a_p.y/tela.y*2.,0.,1.);}`;
const FS = `precision highp float;
uniform sampler2D tex,dados,luz;uniform vec2 px;uniform int tipo;uniform vec3 ceuA,ceuB;uniform float estrelas,tempo;varying vec2 uv,l;varying vec4 c;
vec3 rampa(vec3 cor,float s){float esc=clamp(-s,0.,4.)*.15,cla=clamp(s,0.,4.)*.13,m=(cor.r+cor.g+cor.b)/3.*1.3;
vec3 r=cor*(1.-esc*.92)+(vec3(.169,.122,.361)*m-cor*.35)*clamp(esc,0.,1.)*.55;return clamp(r+(vec3(1.,.941,.812)-r)*cla,0.,1.);}
float acaso(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void main(){
if(tipo==3){gl_FragColor=vec4(c.rgb*c.a,c.a);return;}
if(tipo==4){float q=max(1.-length(uv*2.-1.),0.);q*=q*c.a;gl_FragColor=vec4(c.rgb*q,q*.35);return;}
vec4 t=texture2D(tex,uv);
if(tipo==2){float q=t.a*.3;gl_FragColor=vec4(vec3(.13,.08,.3)*q,q);return;}
if(t.a<.02)discard;
vec3 luzes=texture2D(luz,vec2(gl_FragCoord.x/px.x,1.-gl_FragCoord.y/px.y)).rgb*1.6;
if(tipo==1){t.rgb*=max(luzes,vec3(.3,.28,.36));}
else{vec4 d=texture2D(dados,uv);
if(d.r>.5)t.rgb=rampa(c.rgb,t.r*8.-4.);
float b=d.g;
if(d.b>.5){vec2 p=floor(l);float cl=dot(t.rgb,vec3(.333));vec3 v=mix(ceuA,ceuB,clamp((p.y+60.)/70.+(mod(p.x+p.y,2.)-.5)*.08,0.,1.));
if(estrelas>0.&&acaso(p)>.985)v=mix(v,vec3(1.,.97,.85),estrelas*(.5+.5*sin(tempo*2.+acaso(p.yx)*20.)));
if(mod(p.x-p.y,23.)<3.)v+=.07;t.rgb=v*(.86+.2*cl);b=.8;}
t.rgb*=mix(1.,mix(.3,1.,c.a),step(.3,d.g));
t.rgb*=mix(luzes,vec3(1.04),b*(d.b>.5?1.:c.a));
vec3 alto=max(t.rgb-.78,0.);t.rgb=min(t.rgb,.78)+.22*(1.-exp(-alto/.22));}
gl_FragColor=vec4(t.rgb*t.a,t.a);}`;

export const ANIMS = { parado: [0, 16, 8], andar: [2, 12, 18], andar1: [4, 12, 18], dancar: [6, 16, 16], acenar: [8, 12, 12], feliz: [10, 10, 13], arrastado: [12, 8, 9] };

export class Casa {
  constructor(tela, d, img, som) {
    Object.assign(this, { tela, d, img, som, itens: [], gente: [], hora: 17.4, piso: 'tabuas', parede: 'meia', corPiso: 'c98f5e', corParede: '5f8f8a', musica: false, mao: null, sel: null, prox: 1, t: 0, calma: false, mudou: () => {}, escolheu: () => {} });
    const gl = this.gl = tela.getContext('webgl', { alpha: true, premultipliedAlpha: true, antialias: false });
    if (!gl) throw new Error('sem WebGL');
    this.prog = programa(gl, VS, FS);
    this.buf = gl.createBuffer(); gl.bindBuffer(gl.ARRAY_BUFFER, this.buf);
    let o = 0;
    for (const [n, k] of [['a_p', 2], ['a_uv', 2], ['a_l', 2], ['a_c', 4]]) { const a = gl.getAttribLocation(this.prog.p, n); gl.enableVertexAttribArray(a); gl.vertexAttribPointer(a, k, gl.FLOAT, false, 40, o); o += k * 4; }
    gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
    const u = this.prog.u;
    gl.uniform1i(u('tex'), 0); gl.uniform1i(u('dados'), 1); gl.uniform1i(u('luz'), 2);
    this.tex = {};
    this.cl = document.createElement('canvas'); this.cl.width = W / 2; this.cl.height = H / 2; this.cx = this.cl.getContext('2d');
    this.texLuz = gl.createTexture();
    this.v = []; this.lote = null;
    // para saber se o dedo tocou em tinta
    const c = document.createElement('canvas'); c.width = img.moveis.width; c.height = img.moveis.height;
    const x = c.getContext('2d', { willReadFrequently: true }); x.drawImage(img.moveis, 0, 0); this.px = x.getImageData(0, 0, c.width, c.height);
    this._ouve();
  }

  // ---- medidas
  tipo(t) { return this.d.moveis[t]; }
  tam(i) { const m = this.tipo(i.t); return i.r % 2 ? [m.d, m.w] : [m.w, m.d]; }
  lado(i) { const l = this.tipo(i.t).lados; return l[(i.p ?? i.r) % l.length]; }
  poe(t, x, y, r = 0, c = '') {
    const i = { id: this.prox++, t, x, y, r, c: c || this.tipo(t).cor.replace('#', ''), on: 1, em: 0, alt: 0, sobe: 0, e: [1, 1], ve: [0, 0] };
    this.itens.push(i); return i;
  }
  monta(m) {
    this.itens = []; this.sel = null;
    for (const [t, x, y, r, c] of m.itens) if (this.tipo(t)) {
      const i = this.poe(t, x, y, r, c), [w, d] = this.tam(i);
      // miudeza em cima de um móvel com tampo
      const e = this.itens.find(o => o !== i && this.tipo(o.t).sup && x >= o.x && y >= o.y && x + w <= o.x + this.tam(o)[0] && y + d <= o.y + this.tam(o)[1]);
      if (e) { i.em = e.id; i.alt = this.tipo(e.t).sup; }
    }
    for (const [t, p, u, v, c] of m.parede_itens) if (this.tipo(t)) Object.assign(this.poe(t, 0, 0, 0, c), { p, u, v });
  }
  solto(i) { return i.p === undefined && !this.tipo(i.t).tapete && !i.em; }
  cabe(i, x, y) {
    const [w, d] = this.tam(i);
    if (x < 0 || y < 0 || x + w > N || y + d > N) return false;
    if (this.tipo(i.t).tapete) return true;
    return !this.itens.some(o => { if (o === i || !this.solto(o)) return false; const [a, b] = this.tam(o); return x < o.x + a && o.x < x + w && y < o.y + b && o.y < y + d; });
  }
  vaga(i, x, y) {
    let m = null, md = 1e9;
    const [w, d] = this.tam(i);
    for (let a = 0; a <= N - w; a++) for (let b = 0; b <= N - d; b++) { const q = Math.hypot(a - x, b - y); if (q < md && this.cabe(i, a, b)) { m = [a, b]; md = q; } }
    return m;
  }
  leva(i, x, y) { const dx = x - i.x, dy = y - i.y; i.x = x; i.y = y; for (const f of this.itens) if (f.em === i.id) { f.x += dx; f.y += dy; } }
  pula(i, f = 1) { i.ve = [2.6 * f, -4.2 * f]; }
  livre(x, y) { return x >= 0 && y >= 0 && x < N && y < N && !this.itens.some(o => { if (!this.solto(o) || o === this.mao?.i) return false; const [a, b] = this.tam(o); return x >= o.x && x < o.x + a && y >= o.y && y < o.y + b; }); }

  gira(i) {
    const [w] = this.tam(i), r = i.r; i.r = (i.r + 1) % 4;
    const v = this.vaga(i, i.x, i.y);
    if (!v || Math.hypot(v[0] - i.x, v[1] - i.y) > 6) { i.r = r; this.som('nao'); return; }
    for (const f of this.itens) if (f.em === i.id) { const x = f.x - i.x, y = f.y - i.y; f.x = i.x + y; f.y = i.y + w - 1 - x; }
    this.leva(i, ...v); this.pula(i); this.som('girar'); this.mudou();
  }
  tira(i) { this.itens = this.itens.filter(o => o !== i && o.em !== i.id); this.sel = null; this.som('guardar'); this.escolheu(null); this.mudou(); }
  nova(t) {
    const i = this.poe(t, 0, 0), v = this.vaga(i, 9, 12);
    if (!v) { this.itens.pop(); this.som('nao'); return null; }
    this.leva(i, ...v); this.pula(i, 1.5); this.som('colocar'); this.sel = i; this.escolheu(i); this.mudou(); return i;
  }

  // ---- moradores
  chega(img, nome) {
    const g = { img, nome, x: 10, y: 10, alt: 0, v: 0, olha: 0, anim: 'parado', q: Math.random() * 9, falta: 1 + Math.random() * 3, via: [], bal: 0, e: [1, 1], ve: [2.6, -4] };
    const c = this.perto(4 + Math.random() * 12, 8 + Math.random() * 10); if (c) [g.x, g.y] = [c[0] + .5, c[1] + .5];
    this.gente.push(g); return g;
  }
  perto(x, y) { let m = null, md = 1e9; for (let a = 0; a < N; a++) for (let b = 0; b < N; b++) { const q = Math.hypot(a + .5 - x, b + .5 - y); if (q < md && this.livre(a, b)) { m = [a, b]; md = q; } } return m; }
  caminho(de, para) {
    const k = (x, y) => y * N + x, ant = new Map([[k(...de), -1]]), fila = [de];
    while (fila.length) {
      const [x, y] = fila.shift();
      if (x === para[0] && y === para[1]) { const r = []; let c = k(x, y); while (c >= 0) { r.unshift([c % N, Math.floor(c / N)]); c = ant.get(c); } return r.slice(1); }
      for (const [a, b] of [[x + 1, y], [x, y + 1], [x - 1, y], [x, y - 1]]) if (!ant.has(k(a, b)) && this.livre(a, b)) { ant.set(k(a, b), k(x, y)); fila.push([a, b]); }
    }
    return [];
  }
  faz(g, a) { if (g.anim !== a) { g.anim = a; g.q = 0; } }
  oi(g) { g.via = []; g.olha = g.olha % 2; this.faz(g, Math.random() < .5 ? 'acenar' : 'feliz'); g.falta = 1.7; g.bal = 2.2; g.v = 55; g.alt = .1; this.som('oi'); }
  _vive(g, dt) {
    g.q += dt; g.bal -= dt; g.falta -= dt;
    if (this.mao?.g === g) return;
    if (g.alt > 0 || g.v > 0) {
      g.v -= 420 * dt; g.alt += g.v * dt;
      if (g.alt <= 0) { g.alt = 0; if (g.v < -90) { g.v *= -.35; } else g.v = 0; g.ve = [2.4, -3.6]; if (g.anim === 'arrastado') { this.faz(g, 'feliz'); g.falta = 1.2; } }
      return;
    }
    if (g.via.length) {
      const [a, b] = g.via[0], dx = a + .5 - g.x, dy = b + .5 - g.y, q = Math.hypot(dx, dy), p = 2.5 * dt;
      if (!this.livre(a, b)) { g.via = []; return; }
      g.olha = Math.abs(dx) > Math.abs(dy) ? (dx > 0 ? 1 : 3) : (dy > 0 ? 0 : 2);
      if (g.anim !== 'andar') this.faz(g, 'andar');
      if (q <= p) { g.x = a + .5; g.y = b + .5; g.via.shift(); if (!g.via.length) { this.faz(g, 'parado'); g.falta = 1 + Math.random() * 4; } } else { g.x += dx / q * p; g.y += dy / q * p; }
      return;
    }
    const aqui = [Math.floor(g.x), Math.floor(g.y)];
    if (!this.livre(...aqui)) { const c = this.perto(g.x, g.y); if (c) { g.x = c[0] + .5; g.y = c[1] + .5; g.v = 60; g.alt = .1; } return; }
    if (g.falta > 0) return;
    if (this.musica) { g.olha = Math.random() < .5 ? 0 : 1; this.faz(g, 'dancar'); g.falta = 6 + Math.random() * 6; return; }
    if (!this.calma && Math.random() < .75) { for (let k = 0; k < 8; k++) { const p = [Math.floor(Math.random() * N), Math.floor(Math.random() * N)]; if (this.livre(...p)) { g.via = this.caminho(aqui, p).slice(0, 14); break; } } }
    if (!g.via.length) { this.faz(g, 'parado'); g.olha = Math.random() < .5 ? 0 : 1; g.falta = 2 + Math.random() * 4; }
  }

  // ---- mouse e dedo
  _ponto(e) { const r = this.tela.getBoundingClientRect(); return [(e.clientX - r.left) / r.width * W - OX, (e.clientY - r.top) / r.height * H - OY]; }
  acha(x, y) {
    let m = null, mk = -1e9;
    for (const g of this.gente) { const [a, b] = iso(g.x, g.y); if (Math.abs(x - a) < 11 && y < b + 3 && y > b - 42 - g.alt && b > mk) { m = { g }; mk = b; } }
    for (const i of this.itens) {
      if (i.p !== undefined) continue;
      const [a, b] = iso(i.x, i.y), tap = this.tipo(i.t).tapete;
      for (const f of this.lado(i).quadros[0]) {
        const u = Math.floor(x - a) - f[5], v = Math.floor(y - b + i.alt) - f[6];
        if (u >= 0 && v >= 0 && u < f[3] && v < f[4] && this.px.data[((f[2] + v) * this.px.width + f[1] + u) * 4 + 3] > 25) { const k = tap ? -1e6 + i.id : b + f[0] * 4; if (k > mk) { m = { i }; mk = k; } }
      }
    }
    if (m?.i?.em) m = { i: this.itens.find(o => o.id === m.i.em) };
    return m;
  }
  _ouve() {
    const t = this.tela;
    // no celular a página continua rolando se o dedo não pegou nada
    t.addEventListener('touchstart', e => { if (e.touches.length === 1 && this.acha(...this._ponto(e.touches[0]))) e.preventDefault(); }, { passive: false });
    t.addEventListener('pointerdown', e => {
      const p = this._ponto(e), a = this.acha(...p);
      if (!a) { this.sel = null; this.escolheu(null); return; }
      t.setPointerCapture(e.pointerId);
      const [ox, oy] = a.g ? iso(a.g.x, a.g.y) : iso(a.i.x, a.i.y);
      this.mao = { ...a, de: p, dx: p[0] - ox, dy: p[1] - oy, foi: false, ok: true, x0: a.i?.x, y0: a.i?.y };
    });
    t.addEventListener('pointermove', e => {
      const p = this._ponto(e), m = this.mao;
      if (!m) { t.style.cursor = this.acha(...p) ? 'grab' : ''; return; }
      if (!m.foi) { if (Math.hypot(p[0] - m.de[0], p[1] - m.de[1]) < 3) return; m.foi = true; t.style.cursor = 'grabbing'; this.escolheu(null); this.som('pegar'); if (m.g) { m.g.via = []; this.faz(m.g, 'arrastado'); } }
      if (m.g) { const [x, y] = chao(p[0], p[1] + 30); m.g.x = clamp(x, .5, N - .5); m.g.y = clamp(y, .5, N - .5); m.g.alt = 12; m.g.v = 0; return; }
      const [w, d] = this.tam(m.i), [x, y] = chao(p[0] - m.dx, p[1] - m.dy);
      this.leva(m.i, clamp(Math.round(x), 0, N - w), clamp(Math.round(y), 0, N - d));
      m.ok = this.cabe(m.i, m.i.x, m.i.y);
    });
    const solta = () => {
      const m = this.mao; this.mao = null; t.style.cursor = '';
      if (!m) return;
      if (m.g) { if (!m.foi) this.oi(m.g); else this.som('voa'); return; }
      if (!m.foi) { this.sel = m.i; this.pula(m.i, .7); this.som('pegar'); this.escolheu(m.i); return; }
      if (!m.ok) { this.leva(m.i, m.x0, m.y0); this.som('nao'); } else { this.som('colocar'); this.mudou(); }
      this.pula(m.i); this.sel = m.i; this.escolheu(m.i);
    };
    t.addEventListener('pointerup', solta); t.addEventListener('pointercancel', solta);
  }
  // onde fica a peça, em fração da tela, para a barrinha de botões
  onde(i) { const [w, d] = this.tam(i), [x, y] = iso(i.x + w / 2, i.y + d / 2); return [(x + OX) / W, (y + OY - Math.min(this.tipo(i.t).h, 60) - 6) / H]; }

  // ---- desenho
  _tex(img, rep) {
    const gl = this.gl, k = img.src;
    if (!this.tex[k]) {
      const t = this.tex[k] = gl.createTexture(); gl.bindTexture(gl.TEXTURE_2D, t);
      gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, false);
      gl.pixelStorei(gl.UNPACK_COLORSPACE_CONVERSION_WEBGL, gl.NONE);
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, img); this._param(gl.NEAREST);
    }
    return this.tex[k];
  }
  _param(f) { const gl = this.gl; for (const p of [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T]) gl.texParameteri(gl.TEXTURE_2D, p, gl.CLAMP_TO_EDGE); for (const p of [gl.TEXTURE_MIN_FILTER, gl.TEXTURE_MAG_FILTER]) gl.texParameteri(gl.TEXTURE_2D, p, f); }
  _solta() {
    const { gl, v, lote, prog: { u } } = this; if (!v.length) return;
    gl.uniform1i(u('tipo'), lote.tipo);
    if (lote.img) { gl.activeTexture(gl.TEXTURE0); gl.bindTexture(gl.TEXTURE_2D, this._tex(lote.img)); }
    if (lote.dados) { gl.activeTexture(gl.TEXTURE1); gl.bindTexture(gl.TEXTURE_2D, this._tex(lote.dados)); }
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(v), gl.STREAM_DRAW); gl.drawArrays(gl.TRIANGLES, 0, v.length / 10); this.v = [];
  }
  // pts: 4 cantos na tela da arte; r: recorte na imagem
  _quad(tipo, img, dados, pts, r, cor, loc = [0, 0]) {
    if (!this.lote || this.lote.tipo !== tipo || this.lote.img !== img || this.lote.dados !== dados) { this._solta(); this.lote = { tipo, img, dados }; }
    const w = img?.width || 1, h = img?.height || 1, uv = [[r[0] / w, r[1] / h], [(r[0] + r[2]) / w, r[1] / h], [(r[0] + r[2]) / w, (r[1] + r[3]) / h], [r[0] / w, (r[1] + r[3]) / h]], lo = [[0, 0], [r[2], 0], [r[2], r[3]], [0, r[3]]];
    for (const k of [0, 1, 2, 0, 2, 3]) this.v.push(pts[k][0] + OX, pts[k][1] + OY, ...uv[k], loc[0] + lo[k][0], loc[1] + lo[k][1], ...cor);
  }
  _ret(tipo, img, dados, x, y, r, cor, loc) { this._quad(tipo, img, dados, [[x, y], [x + r[2], y], [x + r[2], y + r[3]], [x, y + r[3]]], r, cor, loc); }
  _bloco(x, y, w, h, c) { this._quad(3, null, null, [[x, y], [x + w, y], [x + w, y + h], [x, y + h]], [0, 0, 1, 1], c); }

  _luzes(a) {
    const l = [];
    for (const i of this.itens) {
      const z = this.lado(i).luz; if (!z || !i.on) continue;
      const t = this.tipo(i.t); let cor = rgb(z[0] === 'tinta' ? i.c : z[0]);
      if (t.cor && z[0] !== 'tinta' && ['sala', 'miudezas'].includes(t.cat)) cor = mistura(cor, rgb(i.c), .55);
      const [x, y] = this._em(i), fogo = ['lareira', 'fogueira', 'vela'].includes(i.t), tr = fogo && !this.calma ? .9 + .1 * Math.sin(this.t * 9 + i.id) * Math.sin(this.t * 5.3 + i.id * 2) : 1;
      l.push({ cor, r: z[1], x: x + z[2], y: y + z[3] - i.alt - i.sobe, f: tr });
    }
    const esc = clamp(1 - luma(a.luz), 0, 1), k = 1 / 1.6, f = .3 * suave(.06, .6, esc), teto = rgb('ffd9a0'), c = this.cx;
    const css = q => `rgb(${q.map(v => Math.round(clamp(v, 0, 1) * 255)).join()})`;
    c.setTransform(1, 0, 0, 1, 0, 0); c.globalCompositeOperation = 'source-over'; c.fillStyle = css(a.luz.map((v, i) => (v + teto[i] * f) * k)); c.fillRect(0, 0, W, H);
    c.setTransform(.5, 0, 0, .5, OX / 2, OY / 2); c.globalCompositeOperation = 'lighter';
    const sol = esc < .5 ? mistura(a.meio, rgb('fff0c8'), .6) : rgb('8fa4ff'), fs = (esc < .5 ? .17 : .13) * k;
    c.fillStyle = css(sol.map(v => v * fs));
    for (const i of this.itens) if (this.tipo(i.t).janela) {
      const w = this.tipo(i.t).w; c.beginPath();
      for (const [u, v] of [[i.u + 1.2, 1.5], [i.u + w + .4, 1.5], [i.u + w + 2.8, 7], [i.u + 3.6, 7]]) c.lineTo(...iso(...(i.p ? [v, Math.min(u, N)] : [Math.min(u, N), v])));
      c.fill();
    }
    const forte = lerp(.08, .92, suave(.1, .6, esc)) * k * 1.15;
    for (const z of l) {
      const q = c.createRadialGradient(0, 0, 0, 0, 0, z.r); for (const [p, g] of [[0, 1], [.25, .72], [.5, .36], [.75, .1], [1, 0]]) q.addColorStop(p, css(z.cor.map(v => v * forte * z.f * g)));
      c.save(); c.translate(z.x, z.y); c.scale(1, .8); c.fillStyle = q; c.fillRect(-z.r, -z.r, z.r * 2, z.r * 2); c.restore();
    }
    return { l, halo: .24 * clamp(esc * 1.5 - .1, 0, 1) };
  }
  _em(i) { return i.p === undefined ? iso(i.x, i.y) : (([x, y]) => [x, y - i.v])(i.p ? iso(0, i.u) : iso(i.u, 0)); }

  passo(dt) {
    dt = Math.min(dt, .05); this.t += dt;
    for (const g of this.gente) this._vive(g, dt);
    for (const o of [...this.itens, ...this.gente]) {
      const s = Math.min(dt, .02);
      for (const k of [0, 1]) { o.ve[k] += ((1 - o.e[k]) * 420 - o.ve[k] * 17) * s; o.e[k] += o.ve[k] * s; }
      if (o.t) { const pai = o.em ? this.itens.find(p => p.id === o.em) : o, al = this.mao?.foi && this.mao.i === pai ? 7 : 0; o.sobe = lerp(o.sobe, al, 1 - Math.exp(-dt * 18)); }
    }
  }

  desenha() {
    const { gl, tela, img, prog: { u } } = this, dpr = devicePixelRatio || 1, larg = tela.parentElement.clientWidth, alt = parseFloat(getComputedStyle(tela.parentElement).maxHeight) || 1e4;
    const k = Math.max(1, Math.floor(Math.min(larg * dpr / W, alt * dpr / H) + .02));
    if (tela.width !== W * k) { tela.width = W * k; tela.height = H * k; }
    const lc = W * k / dpr + 'px'; if (tela.style.width !== lc) tela.style.width = lc;
    const a = ambiente(this.hora), { l, halo } = this._luzes(a);
    gl.viewport(0, 0, W * k, H * k); gl.clearColor(0, 0, 0, 0); gl.clear(gl.COLOR_BUFFER_BIT);
    gl.activeTexture(gl.TEXTURE2); gl.bindTexture(gl.TEXTURE_2D, this.texLuz); gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, false); gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, this.cl); this._param(gl.LINEAR);
    gl.uniform2f(u('tela'), W, H); gl.uniform2f(u('px'), W * k, H * k); gl.uniform3fv(u('ceuA'), a.topo); gl.uniform3fv(u('ceuB'), mistura(a.base, a.meio, .35)); gl.uniform1f(u('estrelas'), a.estrelas); gl.uniform1f(u('tempo'), this.t);
    const casca = (n, cor, tipo = 0) => { const i = img[n], p = this.d.pos[n]; if (i) this._ret(tipo, i, img[n + '_dados'] || null, p[0], p[1], [0, 0, i.width, i.height], [...rgb(cor), 1]); };
    casca(`piso_${this.piso}_media`, this.corPiso); casca(`parede_${this.parede}_media`, this.corParede); casca('canto_media', '', 1);

    const movel = (i, sai) => {
      const [x, y] = this._em(i), la = this.lado(i), q = this.tipo(i.t).vel && !this.calma ? Math.floor(this.t * this.tipo(i.t).vel) % la.quadros.length : 0;
      const s = i.p === undefined ? this.tam(i) : [0, 0], c = iso(s[0] / 2, s[1] / 2), cor = [...rgb(i.c), i.on], sobe = i.alt + i.sobe;
      for (const f of la.quadros[q]) {
        const P = (a, b) => [x + c[0] + (a - c[0]) * i.e[0], y + c[1] + (b - c[1]) * i.e[1] - sobe];
        const pts = [P(f[5], f[6]), P(f[5] + f[3], f[6]), P(f[5] + f[3], f[6] + f[4]), P(f[5], f[6] + f[4])];
        sai(y + f[0] * 4 + (i.alt ? .02 : 0), () => this._quad(0, img.moveis, img.moveis_dados, pts, f.slice(1, 5), cor, [f[5], f[6]]));
      }
    };
    const ja = (_, f) => f();
    for (const i of this.itens) if (i.p !== undefined) movel(i, ja);
    for (const i of this.itens) if (this.tipo(i.t).tapete) movel(i, ja);
    for (const i of this.itens) if (this.solto(i) && !(this.mao?.foi && this.mao.i === i)) { const s = this.lado(i).sombra, [x, y] = this._em(i); if (s) this._ret(2, img.moveis, null, x + s[4], y + s[5], s, [1, 1, 1, 1]); }
    const m = this.mao?.foi && this.mao.i;
    if (m) { const [w, d] = this.tam(m); this._quad(3, null, null, [iso(m.x, m.y), iso(m.x + w, m.y), iso(m.x + w, m.y + d), iso(m.x, m.y + d)], [0, 0, 1, 1], this.mao.ok ? [.5, .88, .69, .5] : [1, .4, .45, .55]); }

    const ordem = [], entra = (k, f) => ordem.push([k, f]);
    for (const i of this.itens) if (i.p === undefined && !this.tipo(i.t).tapete) movel(i, entra);
    for (const g of this.gente) {
      const [x, y] = iso(g.x, g.y);
      entra(y, () => {
        const costas = g.olha > 1, an = ANIMS[g.anim === 'andar' && costas ? 'andar1' : g.anim], f = this.calma ? 0 : Math.floor(g.q * an[2]) % an[1], e = g.olha % 2 ? -1 : 1, ex = g.e[0] * e, ey = g.e[1];
        this._quad(3, null, null, [[x - 8, y], [x, y - 4], [x + 8, y], [x, y + 4]], [0, 0, 1, 1], [.13, .08, .3, .28 * Math.max(.3, 1 - g.alt / 40)]);
        const P = (a, b) => [x + a * ex, y + b * ey - g.alt];
        this._quad(1, g.img, null, [P(-32, -58), P(32, -58), P(32, 6), P(-32, 6)], [f % 8 * 64, (an[0] + Math.floor(f / 8)) * 64, 64, 64], [1, 1, 1, 1]);
      });
    }
    ordem.sort((a, b) => a[0] - b[0]); for (const o of ordem) o[1]();
    if (halo > 0) for (const z of l) { const r = z.r * .42; this._quad(4, null, null, [[z.x - r, z.y - r], [z.x + r, z.y - r], [z.x + r, z.y + r], [z.x - r, z.y + r]], [0, 0, 1, 1], [...z.cor, halo * z.f * 1.6]); }
    for (const g of this.gente) if (g.bal > 0) {
      const [x, y] = iso(g.x, g.y), bx = Math.round(x + 8), by = Math.round(y - 56 - g.alt), b = [.227, .173, .337, 1], c = [1, .54, .6, 1];
      this._bloco(bx - 8, by - 7, 17, 13, b); this._bloco(bx - 7, by - 8, 15, 15, b); this._bloco(bx - 7, by - 7, 15, 13, [1, .97, .92, 1]);
      ['0110110', '1111111', '1111111', '0111110', '0011100', '0001000'].forEach((s, j) => [...s].forEach((v, k) => { if (v === '1') this._bloco(bx - 3 + k, by - 3 + j, 1, 1, c); }));
    }
    this._solta(); this.lote = null;
  }
}

// miniatura de uma peça num canvas comum, com a cor de fábrica
export function miniatura(d, img, t, tela, lado = 0) {
  const m = d.moveis[t], fs = m.lados[lado % m.lados.length].quadros[0];
  const x0 = Math.min(...fs.map(f => f[5])), y0 = Math.min(...fs.map(f => f[6])), x1 = Math.max(...fs.map(f => f[5] + f[3])), y1 = Math.max(...fs.map(f => f[6] + f[4]));
  tela.width = x1 - x0; tela.height = y1 - y0;
  const x = tela.getContext('2d'), n = document.createElement('canvas'), y = n.getContext('2d', { willReadFrequently: true }), cor = rgb(m.cor || 'ffffff');
  for (const f of [...fs].sort((a, b) => a[0] - b[0])) {
    n.width = f[3]; n.height = f[4];
    y.drawImage(img.moveis_dados, f[1], f[2], f[3], f[4], 0, 0, f[3], f[4]); const q = y.getImageData(0, 0, f[3], f[4]).data;
    y.clearRect(0, 0, f[3], f[4]); y.drawImage(img.moveis, f[1], f[2], f[3], f[4], 0, 0, f[3], f[4]); const p = y.getImageData(0, 0, f[3], f[4]);
    for (let k = 0; k < p.data.length; k += 4) if (p.data[k + 3] && q[k] > 127) {
      const s = p.data[k] / 255 * 8 - 4, esc = clamp(-s, 0, 4) * .15, cla = clamp(s, 0, 4) * .13, me = (cor[0] + cor[1] + cor[2]) / 3 * 1.3;
      for (const j of [0, 1, 2]) { const c = cor[j] * (1 - esc * .92) + ([.169, .122, .361][j] * me - cor[j] * .35) * clamp(esc, 0, 1) * .55; p.data[k + j] = clamp(c + ([1, .941, .812][j] - c) * cla, 0, 1) * 255; }
    }
    y.putImageData(p, 0, 0); x.drawImage(n, f[5] - x0, f[6] - y0);
  }
}
