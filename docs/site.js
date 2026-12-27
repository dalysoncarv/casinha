import { Casa, Ceu, ANIMS, carrega, miniatura } from './casa.js';
import { montaAjuda } from './ajudar.js';

const $ = s => document.querySelector(s), todos = s => [...document.querySelectorAll(s)];
const calma = matchMedia('(prefers-reduced-motion:reduce)').matches;
const PAGINA = 'https://dalysoncarv.github.io/casinha/';
const guarda = { le(k, p) { try { return JSON.parse(localStorage.getItem('casinha.' + k)) ?? p; } catch { return p; } }, poe(k, v) { try { localStorage.setItem('casinha.' + k, JSON.stringify(v)); } catch { /* navegação privada */ } } };

let tAviso;
const avisa = t => { const a = $('#aviso'); a.textContent = t; a.classList.add('vem'); clearTimeout(tAviso); tAviso = setTimeout(() => a.classList.remove('vem'), 3400); };

// ------------------------------------------------------------------ baixar: no celular, manda o link para o computador
const ehWindows = /Windows/.test(navigator.userAgent), celular = /Android|iPhone|iPad|Mobile/.test(navigator.userAgent) || (/Mac/.test(navigator.userAgent) && navigator.maxTouchPoints > 1);
if (!ehWindows) {
  for (const n of todos('[data-nota]')) n.textContent = celular ? 'O jogo roda em PC com Windows. Mande o link e baixe por lá.' : 'O jogo é só para Windows. Mande o link para um PC.';
  $('#convite').textContent = 'Mande o link para o seu PC com Windows e comece a arrumar.';
  for (const b of todos('[data-baixar]')) {
    b.textContent = 'Mandar para o meu PC';
    b.href = PAGINA;
    b.addEventListener('click', async e => {
      e.preventDefault();
      if (navigator.share) { try { await navigator.share({ title: 'Casinha', text: 'Para baixar no PC com Windows:', url: PAGINA }); return; } catch (x) { if (x.name === 'AbortError') return; } }
      try { await navigator.clipboard.writeText(PAGINA); avisa('Link copiado. Cole numa mensagem para você e abra no PC.'); } catch { avisa('Abra no PC: dalysoncarv.github.io/casinha'); }
    });
  }
} else for (const b of todos('[data-baixar]')) b.addEventListener('click', () => avisa('Baixando. Se vier um aviso azul: Mais informações, Executar assim mesmo.'));

// ------------------------------------------------------------------ sons
let audio, sons = {}, mudo = false;
const acorda = () => { if (audio) return; const A = window.AudioContext || window.webkitAudioContext; if (!A) return; audio = new A(); for (const n of ['pegar', 'colocar', 'oi', 'pega', 'perde', 'premio', 'girar', 'guardar', 'voa', 'nao', 'vira']) fetch(`som/${n}.wav`).then(r => r.arrayBuffer()).then(b => audio.decodeAudioData(b)).then(b => { sons[n] = b; }).catch(() => {}); };
addEventListener('pointerdown', acorda, { once: true });
const som = n => { if (!sons[n] || document.hidden) return; const s = audio.createBufferSource(), g = audio.createGain(); s.buffer = sons[n]; s.playbackRate.value = .95 + Math.random() * .1; g.gain.value = .3; s.connect(g).connect(audio.destination); s.start(); };
const trilha = new Audio(); trilha.preload = 'none'; trilha.loop = true; trilha.volume = .5; trilha.src = 'som/trilha.m4a';

// ------------------------------------------------------------------ começa
let hora = guarda.le('hora', 17.4), rolou = 0, ceu, casa;
const LIVRES = ['sofa', 'poltrona', 'pufe', 'mesa_centro', 'mesa_redonda', 'banqueta', 'estante', 'cama_casal', 'abajur_pe', 'lareira', 'fogueira', 'piano', 'vitrola', 'violao', 'fliperama', 'aquario', 'gato', 'cachorro', 'costela', 'cacto', 'girassol', 'rede', 'cadeira_balanco', 'bau', 'tapete_redondo', 'tapete_listrado', 'tapete_persa'];
const PREMIOS = [['papagaio', 5], ['capivara', 15], ['roda_gigante', 30]];
const PALETA = ['d2504a', 'ee8a45', 'f0b04f', '5bb05a', '5fa8a0', '6fb7e0', '4f7fd0', '8a63bd', 'f08fae', 'f4efe8', '3d3850'];
const GENTE = [['Lia', 'Esta é a Lia. Ela gosta de violão e de dançar no tapete.'], ['Téo', 'Este é o Téo. Ele não larga os fones.'], ...['Bia', 'Zeca', 'Nina', 'Caju', 'Flor', 'Dito', 'Mel', 'Rosa'].map(n => [n, `${n} nasceu de um sorteio. No jogo, o botão Surpresa inventa visuais assim na hora.`])];
const QUARTO = {
  itens: [['tapete_redondo', 4, 8, 0, 'e08a6a'], ['tapete_listrado', 12, 7, 0, '6f8fc0'], ['estante', 0, 0, 0, ''], ['mesa_pc', 5, 0, 0, 'caa07a'], ['criado_mudo', 11, 0, 0, 'c98f5e'], ['cama_casal', 13, 0, 0, 'e58aa0'], ['criado_mudo', 18, 0, 0, 'c98f5e'], ['costela', 0, 4, 0, 'f0ead8'], ['sofa', 0, 7, 1, '5fa8a0'], ['vitrola', 0, 13, 1, 'd0604f'], ['caixa_som', 0, 16, 1, '5b4a72'], ['mesa_centro', 5, 8, 1, 'd9a066'], ['pufe', 9, 10, 0, 'f0b04f'], ['gato', 7, 15, 0, 'e79a4e'], ['mesa_redonda', 13, 12, 0, 'f0e0c4'], ['banqueta', 17, 13, 0, 'f0b04f'], ['abajur_pe', 0, 18, 0, 'f6d58a'], ['violao', 3, 17, 1, 'e2a35a'], ['abajur_mesa', 11, 0, 0, 'ffc27a'], ['livros_mesa', 18, 0, 0, ''], ['vela', 5, 9, 0, ''], ['livros_mesa', 6, 11, 0, ''], ['flores_mesa', 15, 14, 0, 'f08fae'], ['caneca', 14, 13, 0, 'e0705f']],
  parede_itens: [['janela', 0, 14, 22, 'f3ead8'], ['varal_luzes', 0, 12, 57, ''], ['poster_musica', 0, 6, 38, 'e0705f'], ['janelao', 1, 6, 22, 'f3ead8'], ['neon_nota', 1, 14, 36, 'ff7ac0'], ['samambaia', 1, 1, 36, 'f0ead8']] };

const horaCeu = () => hora < 21.5 ? hora + (21.5 - hora) * rolou : hora;
try { ceu = new Ceu($('#ceu')); ceu.desenha(hora, 0); } catch { document.body.style.background = 'linear-gradient(#5c6bc0,#f0907e 60%,#ffcf8a) fixed'; }
const mede = () => { const m = document.documentElement.scrollHeight - innerHeight; rolou = m > 0 ? Math.min(scrollY / m, 1) : 0; };
addEventListener('scroll', mede, { passive: true });

const img = {}, pega = async (n, src = `arte/${n}.png`) => (img[n] = await carrega(src));
let d, gente = [];
const morador = async k => gente[k] ?? (gente[k] = await carrega(`arte/gente${k}.png`));

async function comeca() {
  d = await (await fetch('arte/dados.json')).json();
  const cascas = Object.keys(d.pos);
  await Promise.all(['moveis', 'moveis_dados', 'jogos', ...cascas, ...cascas.filter(c => c !== 'canto_media').map(c => c + '_dados')].map(n => pega(n)).concat([morador(0), morador(1)]));
  montaCaju(); montaRetrato();
  montaAjuda(d, img, avisa, som).catch(e => console.error(e));
  casa = new Casa($('#casa'), d, img, som); casa.calma = calma;
  if (new URLSearchParams(location.search).has('teste')) window.casa = casa;
  casa.hora = hora;
  casa.mudou = salva; casa.escolheu = barrinha;
  if (!abreSalva()) casa.monta(QUARTO);
  casa.chega(gente[0], 'Lia'); casa.chega(gente[1], 'Téo');
  $('#espera').remove(); bandeja('moveis'); premios(); poeHora();
}

function salva() { guarda.poe('sala', { piso: casa.piso, parede: casa.parede, corPiso: casa.corPiso, corParede: casa.corParede, itens: casa.itens.map(({ id, t, x, y, r, c, em, alt, p, u, v }) => ({ id, t, x, y, r, c, em, alt, p, u, v })) }); }
function abreSalva() {
  const s = guarda.le('sala', null);
  if (!s || !Array.isArray(s.itens) || !s.itens.length || !s.itens.every(i => d.moveis[i.t]) || !d.pos[`piso_${s.piso}_media`] || !d.pos[`parede_${s.parede}_media`]) return false;
  Object.assign(casa, { piso: s.piso, parede: s.parede, corPiso: s.corPiso, corParede: s.corParede });
  casa.itens = s.itens.map(i => ({ on: 1, sobe: 0, e: [1, 1], ve: [0, 0], ...i })); casa.prox = Math.max(...s.itens.map(i => i.id)) + 1;
  return true;
}

// ------------------------------------------------------------------ controles da sala
function poeHora() {
  $('#hora').value = hora; if (casa) casa.hora = hora;
  $('#quando').textContent = hora < 5 || hora >= 20.5 ? 'Noite' : hora < 8 ? 'Amanhecer' : hora < 12 ? 'Manhã' : hora < 16.5 ? 'Tarde' : hora < 18.6 ? 'Fim de tarde' : 'Anoitecer';
  $('#hora').setAttribute('aria-valuetext', $('#quando').textContent);
}
$('#hora').addEventListener('input', e => { hora = +e.target.value; poeHora(); guarda.poe('hora', hora); });
poeHora();

let aba = 'moveis';
const cajus = () => guarda.le('cajus', 0);
function bandeja(qual) {
  aba = qual; const b = $('#bandeja'); b.replaceChildren();
  for (const x of todos('[data-aba]')) x.setAttribute('aria-pressed', x.dataset.aba === qual);
  const bt = (nome, meio) => { const o = document.createElement('button'); o.type = 'button'; const s = document.createElement('span'); s.textContent = nome; o.append(meio, s); b.append(o); return o; };
  if (qual === 'moveis') {
    for (const [t, custa] of [...LIVRES.slice(0, 4).map(t => [t, 0]), ...PREMIOS, ...LIVRES.slice(4).map(t => [t, 0])]) {
      const c = document.createElement('canvas'); miniatura(d, img, t, c); const preso = cajus() < custa, o = bt(preso ? `${custa} cajus` : d.moveis[t].nome, c); o.classList.toggle('preso', preso);
      o.addEventListener('click', () => {
        if (preso) { avisa(`Pegue ${custa} cajus no minijogo para liberar: ${d.moveis[t].nome}.`); $('#caju').scrollIntoView(); return; }
        if (casa.itens.length > 90) { avisa('A sala está lotada. Guarde alguma peça.'); return; }
        if (!casa.nova(t)) avisa('Não achei espaço. Guarde alguma peça para abrir lugar.');
      });
    }
  } else for (const p of d[qual]) {
    const campo = qual === 'pisos' ? 'piso' : 'parede', cor = campo === 'piso' ? 'corPiso' : 'corParede', c = document.createElement('canvas'); amostra(`${campo}_${p.id}_media`, p.cor, c);
    const o = bt(p.nome, c); o.setAttribute('aria-pressed', casa[campo] === p.id);
    o.addEventListener('click', () => { casa[campo] = p.id; casa[cor] = p.cor.replace('#', '') || 'ffffff'; som('vira'); salva(); for (const k of b.children) k.setAttribute('aria-pressed', k === o); });
  }
}
// pedacinho do piso ou da parede, já pintado
function amostra(n, cor, c) {
  const i = img[n], w = 40, h = 28, x = Math.round(i.width * .62), y = n.startsWith('piso') ? Math.round(i.height * .4) : Math.round(i.height * .36);
  const falso = { moveis: { q: { cor, lados: [{ quadros: [[[0, x, y, w, h, 0, 0]]] }] } } };
  miniatura(falso, { moveis: i, moveis_dados: img[n + '_dados'] }, 'q', c); c.className = 'amostra';
}
for (const b of todos('[data-aba]')) b.addEventListener('click', () => { if (casa) bandeja(b.dataset.aba); });
$('#recomeca').addEventListener('click', () => { if (!casa) return; Object.assign(casa, { piso: 'tabuas', parede: 'meia', corPiso: 'c98f5e', corParede: '5f8f8a' }); casa.monta(QUARTO); hora = 17.4; poeHora(); barrinha(null); salva(); bandeja(aba); som('premio'); });

function barrinha(i) {
  const b = $('#barrinha'); b.hidden = !i; if (!i) return;
  $('#cor').hidden = !d.moveis[i.t].cor;
  const c = $('#casa'), p = c.parentElement, [x, y] = casa.onde(i), px = c.offsetLeft + x * c.offsetWidth, m = b.offsetWidth / 2;
  b.style.left = Math.min(Math.max(px, m), Math.max(p.clientWidth - m, m)) + 'px'; b.style.top = Math.max(c.offsetTop + y * c.offsetHeight, b.offsetHeight) + 'px';
}
$('#girar').addEventListener('click', () => { if (casa.sel) { casa.gira(casa.sel); barrinha(casa.sel); } });
$('#guardar').addEventListener('click', () => { if (casa.sel) casa.tira(casa.sel); });
$('#cor').addEventListener('click', () => { const i = casa.sel; if (!i) return; i.c = PALETA[(PALETA.indexOf(i.c) + 1) % PALETA.length]; casa.pula(i, .6); som('vira'); salva(); });
addEventListener('resize', () => barrinha(null));

$('#som').addEventListener('click', async e => {
  const b = e.currentTarget, liga = trilha.paused;
  try { if (liga) await trilha.play(); else trilha.pause(); } catch { avisa('O navegador não deixou tocar. Tente de novo.'); return; }
  b.setAttribute('aria-pressed', liga); b.textContent = liga ? 'Parar a música' : 'Ligar a música';
  if (casa) { casa.musica = liga; for (const g of casa.gente) { g.via = []; casa.faz(g, 'parado'); g.falta = Math.random() * .5; if (liga) g.bal = 1.6; } }
});

// ------------------------------------------------------------------ moradores
let quem = 0, tq = 0, desenhaRetrato = () => {};
function montaRetrato() {
  const x = $('#retrato').getContext('2d'); let an = 'acenar';
  desenhaRetrato = dt => { tq += dt; const i = gente[quem]; if (!i) return; if (an !== 'parado' && an !== 'dancar' && tq > 2.4) { an = trilha.paused ? 'parado' : 'dancar'; tq = 0; } const [l, n, v] = ANIMS[an], f = calma ? 0 : Math.floor(tq * v) % n; x.clearRect(0, 0, 64, 64); x.drawImage(i, f % 8 * 64, (l + Math.floor(f / 8)) * 64, 64, 64, 0, 0, 64, 64); };
  const oi = () => { an = ['acenar', 'feliz', 'dancar'][Math.floor(Math.random() * 3)]; tq = 0; som('oi'); };
  $('#retrato').addEventListener('click', oi);
  $('#outro').addEventListener('click', async () => { const k = (quem + 1) % GENTE.length; try { await morador(k); } catch { avisa('Não carregou. Confira a internet.'); return; } quem = k; $('#quem').textContent = GENTE[k][1]; oi(); });
  $('#chama').addEventListener('click', () => {
    if (!casa) return;
    const nome = GENTE[quem][0];
    if (casa.gente.some(g => g.nome === nome)) { avisa(`${nome} já está na sala.`); $('#topo').scrollIntoView(); return; }
    if (casa.gente.length >= 6) { avisa('A sala já está cheia de gente. No jogo cabem mais casinhas.'); return; }
    casa.oi(casa.chega(gente[quem], nome)); $('#topo').scrollIntoView(); avisa(`${nome} chegou!`);
  });
}

// ------------------------------------------------------------------ chuva de caju (as mesmas contas do jogo, em 25 segundos)
let passoCaju = () => {};
function premios() {
  const l = $('#premios'); l.replaceChildren();
  for (const [t, n] of PREMIOS) { const li = document.createElement('li'), c = document.createElement('canvas'), s = document.createElement('span'), tem = cajus() >= n; miniatura(d, img, t, c); s.textContent = tem ? `${d.moveis[t].nome}: já está na sua bandeja` : `${d.moveis[t].nome}: ${n} cajus (você tem ${cajus()})`; li.classList.toggle('tem', tem); li.append(c, s); l.append(li); }
}
function montaCaju() {
  const c = $('#jogo'), x = c.getContext('2d'), J = d.jogos, L = 200, CH = 122, T = 25; x.imageSmoothingEnabled = false;
  let on = false, resta = T, px = 100, alvo = 100, seta = 0, n = 0, prox = .4, tonto = 0, cai = [], pop = [], t = 0, olha = 1, an = 'parado', k = 0;
  const des = (q, a, b) => { const r = J[q]; x.drawImage(img.jogos, ...r, Math.round(a), Math.round(b), r[2], r[3]); };
  const flor = $('#flor').getContext('2d'); flor.drawImage(img.jogos, ...J.fuxico, 0, 0, 14, 14);
  const mira = e => { const r = c.getBoundingClientRect(); alvo = (e.clientX - r.left) / r.width * L; };
  c.addEventListener('pointermove', mira); c.addEventListener('pointerdown', mira);
  c.addEventListener('touchstart', e => { if (on) e.preventDefault(); }, { passive: false }); c.addEventListener('touchmove', e => { if (on) e.preventDefault(); }, { passive: false });
  const tecla = v => e => { const q = { ArrowLeft: -1, ArrowRight: 1 }[e.key]; if (!q || !on) return; e.preventDefault(); if (v) seta = q; else if (seta === q) { seta = 0; alvo = px; } };
  addEventListener('keydown', tecla(true)); addEventListener('keyup', tecla(false));
  $('#jogar').addEventListener('click', () => { on = true; resta = T; n = 0; cai = []; pop = []; prox = .3; tonto = 0; px = alvo = 100; k = Math.floor(Math.random() * 2); $('#capa').hidden = true; c.focus({ preventScroll: true }); });
  const acaba = () => {
    on = false; const antes = cajus(), total = antes + n; guarda.poe('cajus', total);
    const novos = PREMIOS.filter(([, q]) => antes < q && total >= q).map(([p]) => d.moveis[p].nome);
    $('#placar').textContent = `${n ? `Você pegou ${n} ${n === 1 ? 'caju' : 'cajus'}!` : 'Nenhum caju desta vez.'}${novos.length ? ` Liberou: ${novos.join(' e ')}.` : ''}`;
    $('#jogar').textContent = 'Jogar de novo'; $('#capa').hidden = false; som('premio'); premios(); if (casa && aba === 'moveis') bandeja('moveis');
  };
  passoCaju = dt => {
    dt = Math.min(dt, .05); t += dt; let p = 0;
    if (on) {
      resta -= dt; tonto -= dt; const andou = 1 - resta / T, vai = seta ? px + seta * 40 : alvo;
      p = tonto > 0 ? 0 : Math.max(-170 * dt, Math.min(170 * dt, vai - px)); px = Math.max(14, Math.min(L - 14, px + p)); if (Math.abs(p) > .12) olha = Math.sign(p);
      if ((prox -= dt) <= 0) { prox = (.66 - .3 * andou) * (.7 + Math.random() * .55); const s = Math.random(), ruim = .1 + .14 * andou; cai.push({ q: s < ruim ? 'espinho' : s > .94 ? 'caju_ouro' : 'caju', x: 14 + Math.random() * (L - 28), y: 18, v: (46 + 36 * andou) * (.85 + Math.random() * .35), f: Math.random() * 6 }); }
      cai = cai.filter(o => {
        o.y += o.v * dt; const b = CH - 46;
        if (Math.abs(o.x - px) < 19 && o.y > b - 5 && o.y < b + 9) {
          if (o.q === 'espinho') { n -= Math.min(2, n); tonto = .7; som('perde'); pop.push({ t: 'Ai!', x: o.x, y: o.y, i: 0, c: '#ff8a9a' }); } else { const v = o.q === 'caju_ouro' ? 3 : 1; n += v; som('pega'); pop.push({ t: '+' + v, x: o.x, y: o.y, i: 0, c: v > 1 ? '#ffd45e' : '#f8efe0' }); }
          return false;
        }
        return o.y < CH + 4;
      });
      if (resta <= 0) acaba();
    }
    an = tonto > 0 && on ? 'arrastado' : Math.abs(p) > .12 ? 'andar' : 'parado';
    x.setTransform(4, 0, 0, 4, 0, 0);
    ['#7cc4ee', '#8dcbee', '#9fd3ec', '#b2dbe9', '#c6e2e2', '#d9e6d8', '#ecebcf'].forEach((cor, i) => { x.fillStyle = cor; x.fillRect(0, i * 17, L, 18); });
    for (const [cor, a, f, y0] of [['#4f7f8a', 16, .031, 92], ['#6fae6a', 9, .055, 104]]) { x.fillStyle = cor; for (let a0 = 0; a0 < L; a0 += 2) { const y = Math.floor(y0 - Math.sin(a0 * f + a) * a); x.fillRect(a0, y, 2, CH - y); } }
    x.fillStyle = '#d9a066'; x.fillRect(0, CH - 4, L, 30); x.fillStyle = '#8fd06a'; x.fillRect(0, CH - 4, L, 2);
    x.fillStyle = 'rgba(77,38,51,.22)'; for (let i = 0; i < 40; i++) x.fillRect(Math.floor(i * 47.3 % L), Math.floor(CH + i * 7.7 % 13), 2, 1);
    for (let i = 0; i < 3; i++) des('copa', i * 96 - 10 + (calma ? 0 : Math.round(Math.sin(t * .8))), -12);
    for (const o of cai) { const r = J[o.q]; des(o.q, o.x - r[2] / 2 + Math.sin(t * 5 + o.f) * 1.2, o.y - r[3] / 2); }
    x.fillStyle = 'rgba(38,15,51,.3)'; x.fillRect(Math.round(px - 11), CH + 1, 22, 3);
    const [l, nq, v] = ANIMS[an], f = calma && !on ? 0 : Math.floor(t * v) % nq;
    x.save(); x.translate(Math.round(px), CH - 56); x.scale(olha > 0 ? -1 : 1, 1); x.drawImage(gente[k], f % 8 * 64, (l + Math.floor(f / 8)) * 64, 64, 64, -32, 0, 64, 64); x.restore();
    des('cesta', px - 18, CH - 54 + (an === 'andar' && f % 6 < 3 ? 1 : 0));
    x.setTransform(1, 0, 0, 1, 0, 0); x.lineJoin = 'round'; x.lineWidth = 9; x.strokeStyle = '#1f1730';
    const escreve = (s, a, b, tam, cor, al = 'center') => { x.font = `800 ${tam}px "Baloo 2","Segoe UI",sans-serif`; x.textAlign = al; x.fillStyle = cor; x.strokeText(s, a, b); x.fillText(s, a, b); };
    pop = pop.filter(o => { o.i += dt; escreve(o.t, o.x * 4, (o.y - 8 - o.i * 16) * 4, 34, o.c); return o.i < .7; });
    if (on) { escreve(`Cajus: ${n}`, 20, 48, 38, '#f8efe0', 'left'); escreve(`${Math.ceil(resta)} s`, 780, 48, 38, resta < 5 ? '#ff8a9a' : '#f8efe0', 'right'); }
  };
}

// ------------------------------------------------------------------ cofrinho: a conta do jogo com dois moradores
$('#fora').addEventListener('input', e => {
  const h = +e.target.value, r = 11, m = r * Math.min(h, 12) + r / 2 * Math.max(0, Math.min(h, 48) - 12) + r / 4 * Math.max(0, Math.min(h, 168) - 48), di = Math.floor(h / 24), so = h % 24;
  $('#ganho').textContent = Math.floor(m);
  $('#tempo').textContent = h < 24 ? `${h} ${h === 1 ? 'hora' : 'horas'}` : `${di} ${di === 1 ? 'dia' : 'dias'}${so ? ` e ${so} h` : ''}`;
});

// ------------------------------------------------------------------ relógio da página: só desenha o que está à vista
const visto = new Set(), olho = new IntersectionObserver(l => { for (const e of l) e.isIntersecting ? visto.add(e.target.id) : visto.delete(e.target.id); });
for (const s of ['#casa', '#jogo', '#retrato']) olho.observe($(s));
let antes = 0, tCeu = -1;
function quadro(ms) {
  const t = ms / 1000, dt = Math.min(t - antes, .1); antes = t;
  if (ceu && (t - tCeu > (calma ? .25 : .066))) { ceu.desenha(horaCeu(), calma ? 0 : t); tCeu = t; }
  if (casa && visto.has('casa')) { casa.passo(dt); casa.desenha(); }
  if (visto.has('jogo')) passoCaju(dt);
  if (visto.has('retrato')) desenhaRetrato(dt);
  requestAnimationFrame(quadro);
}
mede(); requestAnimationFrame(quadro);
comeca().catch(e => { console.error(e); const p = $('#espera'); if (p) p.textContent = 'Não deu para abrir a sala neste navegador. O jogo para PC funciona normalmente.'; });
