// Desenha um QR Code (texto comum, correção média) e monta o "copia e cola" do Pix. Sem depender de ninguém.
const POR_BLOCO = [0, 10, 16, 26, 18, 24, 16, 18, 22, 22, 26, 30, 22, 22, 24, 24, 28], BLOCOS = [0, 1, 1, 1, 2, 2, 4, 4, 4, 5, 5, 5, 8, 9, 9, 10, 10];
const vezes = (a, b) => { let r = 0; for (let i = 7; i >= 0; i--) { r = (r << 1) ^ ((r >>> 7) * 0x11d); r ^= ((b >>> i) & 1) * a; } return r; };

function livres(v) { let n = (16 * v + 128) * v + 64; if (v > 1) { const a = Math.floor(v / 7) + 2; n -= (25 * a - 10) * a - 55; if (v > 6) n -= 36; } return n; }
function centros(v) { if (v === 1) return []; const a = Math.floor(v / 7) + 2, p = Math.ceil((v * 4 + 4) / (a * 2 - 2)) * 2, r = [6]; for (let q = v * 4 + 10; r.length < a; q -= p) r.splice(1, 0, q); return r; }

export function qr(texto) {
  const b = new TextEncoder().encode(texto);
  let v = 1; const cabe = v => Math.floor(livres(v) / 8) - POR_BLOCO[v] * BLOCOS[v];
  while (v < 17 && 4 + (v < 10 ? 8 : 16) + b.length * 8 > cabe(v) * 8) v++;
  if (v > 16) throw new Error('texto grande demais');
  const bits = [], poe = (x, n) => { for (let i = n - 1; i >= 0; i--) bits.push((x >>> i) & 1); }, cap = cabe(v) * 8;
  poe(4, 4); poe(b.length, v < 10 ? 8 : 16); for (const x of b) poe(x, 8);
  poe(0, Math.min(4, cap - bits.length)); poe(0, (8 - bits.length % 8) % 8);
  for (let p = 0xec; bits.length < cap; p ^= 0xec ^ 0x11) poe(p, 8);
  const dados = []; for (let i = 0; i < bits.length; i += 8) dados.push(parseInt(bits.slice(i, i + 8).join(''), 2));

  // correção de erros
  const g = POR_BLOCO[v], nb = BLOCOS[v], total = Math.floor(livres(v) / 8), curtos = nb - total % nb, tam = Math.floor(total / nb);
  const div = Array(g).fill(0); div[g - 1] = 1; let raiz = 1;
  for (let i = 0; i < g; i++) { for (let j = 0; j < g; j++) { div[j] = vezes(div[j], raiz); if (j + 1 < g) div[j] ^= div[j + 1]; } raiz = vezes(raiz, 2); }
  const bl = []; let k = 0;
  for (let i = 0; i < nb; i++) {
    const d = dados.slice(k, k += tam - g + (i < curtos ? 0 : 1)), r = Array(g).fill(0);
    for (const x of d) { const f = x ^ r.shift(); r.push(0); div.forEach((c, j) => { r[j] ^= vezes(c, f); }); }
    if (i < curtos) d.push(null); bl.push(d.concat(r));
  }
  const fim = []; for (let i = 0; i < bl[0].length; i++) for (const x of bl) if (x[i] !== null) fim.push(x[i]);

  // desenho
  const n = v * 4 + 17, m = Array.from({ length: n }, () => Array(n).fill(0)), fixo = Array.from({ length: n }, () => Array(n).fill(false));
  const f = (x, y, c) => { m[y][x] = c ? 1 : 0; fixo[y][x] = true; };
  for (let i = 0; i < n; i++) { f(6, i, i % 2 === 0); f(i, 6, i % 2 === 0); }
  for (const [cx, cy] of [[3, 3], [n - 4, 3], [3, n - 4]]) for (let dy = -4; dy <= 4; dy++) for (let dx = -4; dx <= 4; dx++) { const q = Math.max(Math.abs(dx), Math.abs(dy)), x = cx + dx, y = cy + dy; if (x >= 0 && y >= 0 && x < n && y < n) f(x, y, q !== 2 && q !== 4); }
  const c = centros(v), u = c.length - 1;
  c.forEach((cx, i) => c.forEach((cy, j) => { if ((i === 0 && j === 0) || (i === 0 && j === u) || (i === u && j === 0)) return; for (let dy = -2; dy <= 2; dy++) for (let dx = -2; dx <= 2; dx++) f(cx + dx, cy + dy, Math.max(Math.abs(dx), Math.abs(dy)) !== 1); }));
  const formato = mk => {
    let r = mk; for (let i = 0; i < 10; i++) r = (r << 1) ^ ((r >>> 9) * 0x537);
    const t = (mk << 10 | r) ^ 0x5412, z = i => (t >>> i) & 1;
    for (let i = 0; i < 6; i++) f(8, i, z(i)); f(8, 7, z(6)); f(8, 8, z(7)); f(7, 8, z(8)); for (let i = 9; i < 15; i++) f(14 - i, 8, z(i));
    for (let i = 0; i < 8; i++) f(n - 1 - i, 8, z(i)); for (let i = 8; i < 15; i++) f(8, n - 15 + i, z(i)); f(8, n - 8, 1);
  };
  formato(0);
  if (v > 6) { let r = v; for (let i = 0; i < 12; i++) r = (r << 1) ^ ((r >>> 11) * 0x1f25); const t = v << 12 | r; for (let i = 0; i < 18; i++) { const a = n - 11 + i % 3, d = Math.floor(i / 3); f(a, d, (t >>> i) & 1); f(d, a, (t >>> i) & 1); } }
  let i = 0;
  for (let d = n - 1; d >= 1; d -= 2) { if (d === 6) d = 5; for (let w = 0; w < n; w++) for (let j = 0; j < 2; j++) { const x = d - j, y = ((d + 1) & 2) === 0 ? n - 1 - w : w; if (!fixo[y][x] && i < fim.length * 8) { m[y][x] = (fim[i >>> 3] >>> (7 - (i & 7))) & 1; i++; } } }
  const MASC = [(x, y) => (x + y) % 2, (x, y) => y % 2, (x) => x % 3, (x, y) => (x + y) % 3, (x, y) => (Math.floor(x / 3) + Math.floor(y / 2)) % 2, (x, y) => x * y % 2 + x * y % 3, (x, y) => (x * y % 2 + x * y % 3) % 2, (x, y) => ((x + y) % 2 + x * y % 3) % 2];
  const troca = k => { for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) if (!fixo[y][x] && MASC[k](x, y) === 0) m[y][x] ^= 1; };
  const nota = () => {
    let s = 0, pretos = 0;
    for (const h of [0, 1]) for (let y = 0; y < n; y++) { let l = ''; for (let x = 0; x < n; x++) l += h ? m[x][y] : m[y][x]; for (const q of l.match(/0{5,}|1{5,}/g) || []) s += q.length - 2; for (let x = 0; x < n - 10; x++) { const t = l.substr(x, 11); if (t === '10111010000' || t === '00001011101') s += 40; } }
    for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) { pretos += m[y][x]; if (x && y && m[y][x] === m[y - 1][x] && m[y][x] === m[y][x - 1] && m[y][x] === m[y - 1][x - 1]) s += 3; }
    return s + Math.floor(Math.abs(pretos * 20 - n * n * 10) / (n * n)) * 10;
  };
  let melhor = 0, menos = Infinity;
  for (let k = 0; k < 8; k++) { troca(k); formato(k); const s = nota(); if (s < menos) { menos = s; melhor = k; } troca(k); }
  troca(melhor); formato(melhor);
  return m;
}

export function desenhaQr(tela, texto) {
  const m = qr(texto), n = m.length + 8, p = 6, x = tela.getContext('2d');
  tela.width = tela.height = n * p; x.fillStyle = '#fff'; x.fillRect(0, 0, n * p, n * p); x.fillStyle = '#1f1730';
  m.forEach((l, j) => l.forEach((c, i) => { if (c) x.fillRect((i + 4) * p, (j + 4) * p, p, p); }));
}

export function pixCopiaECola(chave, valor, nome = 'CASINHA', cidade = 'BRASIL', id = 'CASINHASTEAM') {
  const t = (n, v) => n + String(v.length).padStart(2, '0') + v;
  const s = t('00', '01') + t('26', t('00', 'br.gov.bcb.pix') + t('01', chave)) + t('52', '0000') + t('53', '986') + (valor ? t('54', valor.toFixed(2)) : '') + t('58', 'BR') + t('59', nome) + t('60', cidade) + t('62', t('05', id)) + '6304';
  let c = 0xffff; for (const l of s) { c ^= l.charCodeAt(0) << 8; for (let i = 0; i < 8; i++) c = (c & 0x8000 ? c << 1 ^ 0x1021 : c << 1) & 0xffff; }
  return s + c.toString(16).toUpperCase().padStart(4, '0');
}
