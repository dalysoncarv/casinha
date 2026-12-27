// Serviço da meta da Steam (Cloudflare Workers). Gera cada Pix no Mercado Pago e soma os que foram pagos.
// Precisa de um segredo chamado MP_TOKEN (Access Token de produção do Mercado Pago). Nunca escreva o token neste arquivo.
const REF = 'casinha-steam', MP = 'https://api.mercadopago.com/v1/payments', SITE = 'https://dalysoncarv.github.io', INICIO = '2026-12-27T00:00:00.000-03:00';
let guardado = null, ate = 0;

const mp = async (env, rota, opt = {}) => {
  const r = await fetch(MP + rota, { ...opt, headers: { Authorization: `Bearer ${(env.MP_TOKEN || '').trim()}`, 'Content-Type': 'application/json', ...opt.headers } });
  if (!r.ok) { const m = (await r.text()).slice(0, 400); console.log('MP respondeu ' + r.status + ' ' + m); throw new Error('MP ' + r.status); }
  return r.json();
};

async function total(env) {
  if (guardado !== null && Date.now() < ate) return guardado;
  let soma = 0; const agora = Date.now();
  // a busca aceita janelas de menos de um ano
  for (let de = new Date(INICIO); de < Date.now();) {
    const fim = new Date(Math.min(de.getTime() + 300 * 864e5, Date.now()));
    for (let pula = 0; ; pula += 50) {
      const q = new URLSearchParams({ external_reference: REF, status: 'approved', range: 'date_created', begin_date: de.toISOString(), end_date: fim.toISOString(), sort: 'date_created', criteria: 'asc', limit: 50, offset: pula });
      const { results = [] } = await mp(env, '/search?' + q);
      for (const p of results) if (p.external_reference === REF && p.status === 'approved') soma += Math.round((p.transaction_amount - (p.transaction_amount_refunded || 0)) * 100);
      if (results.length < 50) break;
    }
    if (fim.getTime() >= agora) break;
    de = new Date(fim.getTime() + 1);
  }
  guardado = soma / 100; ate = Date.now() + 15000;
  return guardado;
}

export default {
  async fetch(req, env) {
    const cab = { 'Access-Control-Allow-Origin': SITE, 'Access-Control-Allow-Headers': 'Content-Type', 'Access-Control-Allow-Methods': 'GET, POST', 'Content-Type': 'application/json', 'Cache-Control': 'no-store' };
    const diz = (x, status = 200) => new Response(JSON.stringify(x), { status, headers: cab });
    if (req.method === 'OPTIONS') return new Response(null, { status: 204, headers: cab });
    const u = new URL(req.url);
    try {
      if (u.pathname === '/meta' && req.method === 'GET') return diz({ total: await total(env) });
      if (u.pathname === '/pix' && req.method === 'POST') {
        if (req.headers.get('Origin') !== SITE) return diz({ erro: 'origem' }, 403);
        const valor = Math.round(Number((await req.json().catch(() => ({}))).valor) * 100) / 100;
        if (!(valor >= 1 && valor <= 5000)) return diz({ erro: 'valor' }, 400);
        const p = await mp(env, '', { method: 'POST', headers: { 'X-Idempotency-Key': crypto.randomUUID() }, body: JSON.stringify({ transaction_amount: valor, description: 'Ajuda para a Casinha chegar na Steam', payment_method_id: 'pix', external_reference: REF, payer: { email: 'apoiador@example.com' } }) });
        return diz({ id: p.id, codigo: p.point_of_interaction.transaction_data.qr_code });
      }
      if (u.pathname === '/pix' && req.method === 'GET') {
        const id = u.searchParams.get('id') || ''; if (!/^\d{1,20}$/.test(id)) return diz({ erro: 'id' }, 400);
        const p = await mp(env, '/' + id); if (p.external_reference !== REF) return diz({ erro: 'id' }, 404);
        if (p.status === 'approved') ate = 0;
        return diz({ pago: p.status === 'approved' });
      }
      return diz({ erro: 'rota' }, 404);
    } catch (e) { console.error(e); return diz({ erro: 'fora do ar' }, 502); }
  }
};
