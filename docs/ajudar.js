// A meta da Steam. Sem "servico" em meta.json, o Pix vai direto para a chave e o total vem do próprio arquivo.
// Com "servico" (fontes/meta/servico.js), cada Pix é gerado e contado sozinho.
import { miniatura } from './casa.js';
import { desenhaQr, pixCopiaECola } from './qr.js';

const CHAVE = 'dalyson.carv@gmail.com', $ = s => document.querySelector(s);
const MOVEIS = ['tapete_redondo', 'pufe', 'estante', 'sofa', 'cama_casal', 'vitrola', 'lareira', 'piano', 'gato', 'roda_gigante'];
const reais = v => v.toLocaleString('pt-BR', { style: 'currency', currency: 'BRL', minimumFractionDigits: v % 1 ? 2 : 0 });

export async function montaAjuda(d, img, avisa, som) {
  let conf = { meta: 700, arrecadado: 0, servico: '' }, valor = 10, codigo = '', vigia = 0, visto = false, vez = 0;
  try { conf = { ...conf, ...await (await fetch('meta.json', { cache: 'no-cache' })).json() }; } catch { /* fica com o padrão */ }
  const auto = !!conf.servico;

  const l = $('#mobilia');
  for (const t of MOVEIS) { const c = document.createElement('canvas'); miniatura(d, img, t, c); l.append(c); }
  let total = -1, piso = 0, leu = !conf.servico;
  const mostra = v => {
    v = Math.max(v, piso);
    if (v === total) return;
    if (leu && total >= 0 && v > total) { som('premio'); avisa(`Chegou mais ${reais(v - total)} para a Casinha!`); }
    total = v; const f = Math.min(v / conf.meta, 1);
    $('#cheio').style.width = v > 0 ? `max(26px, ${f * 100}%)` : '0';
    $('#juntou').textContent = reais(v); $('#alvo').textContent = v >= conf.meta ? `Meta de ${reais(conf.meta)} batida!` : `de ${reais(conf.meta)}`;
    const b = $('#barra'); b.setAttribute('aria-valuemax', conf.meta); b.setAttribute('aria-valuenow', Math.min(v, conf.meta)); b.setAttribute('aria-valuetext', `${reais(v)} de ${reais(conf.meta)}`);
    [...l.children].forEach((c, i) => c.classList.toggle('tem', f >= (i + 1) / MOVEIS.length - 1e-9));
  };
  mostra(conf.arrecadado);
  const pede = async (rota, opt) => { const r = await fetch(conf.servico + rota, opt); if (!r.ok) throw new Error(r.status); return r.json(); };
  const conta = async () => { try { mostra(conf.arrecadado + (await pede('/meta')).total); leu = true; } catch { /* tenta na próxima */ } };

  $('#como').textContent = auto ? 'A barra sobe sozinha, segundos depois de cada Pix.' : 'A barra sobe conforme os Pix são conferidos.';
  const pronto = c => { codigo = c; desenhaQr($('#qr'), c); $('#pronto').hidden = false; $('#gerar').hidden = true; };
  const muda = () => {
    clearInterval(vigia); vez++; $('#pago').hidden = true;
    for (const b of document.querySelectorAll('[data-valor]')) b.setAttribute('aria-pressed', +b.dataset.valor === valor && $('#livre').value === '');
    const ok = valor >= 1 && valor <= 5000; $('#ruim').hidden = ok;
    if (!ok) { $('#pronto').hidden = true; $('#gerar').hidden = true; return; }
    if (auto) { $('#pronto').hidden = true; $('#gerar').hidden = false; $('#gerar').disabled = false; $('#gerar').textContent = `Gerar Pix de ${reais(valor)}`; } else pronto(pixCopiaECola(CHAVE, valor));
  };
  for (const b of document.querySelectorAll('[data-valor]')) b.addEventListener('click', () => { valor = +b.dataset.valor; $('#livre').value = ''; muda(); });
  $('#livre').addEventListener('input', e => { const t = e.target.value.trim(); valor = t ? Math.round(parseFloat(t.replace(/\./g, '').replace(',', '.')) * 100) / 100 || 0 : 10; muda(); });

  $('#gerar').addEventListener('click', async e => {
    const b = e.currentTarget, minha = vez; b.disabled = true; b.textContent = 'Gerando…';
    if (!leu) await conta();
    const antes = total;
    try {
      const p = await pede('/pix', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ valor }) });
      if (minha !== vez) return;
      pronto(p.codigo); const ate = Date.now() + 30 * 60e3;
      vigia = setInterval(async () => {
        if (Date.now() > ate) { clearInterval(vigia); return; }
        try { if ((await pede('/pix?id=' + p.id)).pago && minha === vez) { clearInterval(vigia); $('#pronto').hidden = true; $('#pago').hidden = false; piso = Math.max(piso, antes + valor); leu = true; mostra(piso); conta(); } } catch { /* tenta de novo */ }
      }, 5000);
    } catch { if (minha === vez) { muda(); avisa('Não deu para gerar o Pix agora. Tente de novo daqui a pouco.'); } }
  });
  const copia = async (t, ok) => { try { await navigator.clipboard.writeText(t); avisa(ok); } catch { avisa('Não consegui copiar. Segure o dedo no texto para copiar.'); } };
  $('#copiar').addEventListener('click', () => copia(codigo, 'Código copiado. No app do banco, escolha Pix copia e cola.'));
  $('#copiachave').addEventListener('click', () => copia(CHAVE, 'Chave Pix copiada.'));
  $('#chave').textContent = CHAVE; $('#direto').hidden = auto;
  muda(); $('#ajudar').classList.add('ok');
  if (auto) { new IntersectionObserver(e => { visto = e[0].isIntersecting; if (visto) conta(); }).observe($('#ajudar')); setInterval(() => { if (visto && !document.hidden) conta(); }, 20000); }
}
