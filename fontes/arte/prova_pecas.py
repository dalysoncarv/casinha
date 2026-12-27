import sys
import numpy as np
from pecas import *
from vox import amplia, hexa, rampa, salvar_png, sobre
q = todas()
def pinta(p, cores):
    out = np.zeros((T, T, 4), np.uint8)
    for r in np.unique(p.r[p.a]) if p.a.any() else []:
        m = p.a & (p.r == r)
        s = np.interp(np.round(p.s[m]), [0, 1, 2, 3, 4], [-2.6, -1.3, 0, 1, 2])
        out[m, :3] = np.round(rampa(hexa(cores.get(r, "#ff00ff")), s) * 255)
        out[m, 3] = 255
    return out
base = dict(FIXAS); base.update({PELE: "#e0a070", CABELO: "#4a2f2a", ROUPA: "#e0705f", DETALHE: "#f6e3b0", CALCA: "#4b5f9a", SAPATO: "#f0f0f0", CHAPEU: "#5fa8d0", ACESS: "#f0c04a", OLHO: "#5a8f4a", COSTAS: "#8a63bd"})
celas = []
PELES = ["#f6cfae", "#e0a070", "#b87848", "#7a4a30"]
CABS = ["#3a2622", "#7a4526", "#d9a24a", "#c0503a", "#ee8fb0", "#5a78c8"]
def cabecao(n, v, k, chap=None, ocu=None, olh="redondo", bo="sorriso", ba=None, ro=None):
    c = dict(base); c[PELE] = PELES[k % 4]; c[CABELO] = CABS[k % 6]
    t = np.zeros((44, 40, 4), np.uint8)
    corte = CORTE_CHAPEU.get(chap, 0)
    def cola(nome, corta=False, dy=0):
        i = pinta(q[nome], c)
        if corta and corte: i[:C + corte, :, :] = 0
        sobre(t, i, 20 - C, 22 - C + dy)
    if v == "f": cola(f"cabtras_{n}_f", True)
    cola(f"roupa_{ROUPAS[k % len(ROUPAS)][0]}_{v}1", dy=8)
    cola(f"cabeca_{v}")
    if v == "f":
        cola(f"olhos_{olh}_aberto"); cola(f"boca_{bo}")
        if ro: cola("rosto_" + ro)
        if ba: cola("barba_" + ba)
    cola(f"cabelo_{n}_{v}", True)
    if v == "f" and ocu: cola("oculos_" + ocu)
    if chap: cola(f"chapeu_{chap}_{v}")
    return t
for v in "fc":
    for k, (n, _) in enumerate(CABELOS): celas.append(cabecao(n, v, k))
for v in "fc":
    for k, (n, _, _) in enumerate(CHAPEUS[1:]): celas.append(cabecao(CABELOS[(k * 5 + 2) % 18][0], v, k, n))
for k, (n, _) in enumerate(OCULOS[1:]): celas.append(cabecao("curto", "f", k, None, n))
for k, n in enumerate(OLHOS): celas.append(cabecao("surfista", "f", k, None, None, n, BOCAS[k % 5]))
for k, n in enumerate(("bigode", "cavanhaque", "barba", "barbao", "por_fazer")): celas.append(cabecao("curto", "f", k, None, None, "redondo", "sorriso", n, ("blush", "sardas", "pinta", "band_aid", "blush")[k]))
nl = 18
while len(celas) % nl: celas.append(np.zeros((44, 40, 4), np.uint8))
f = np.vstack([np.hstack(celas[i:i + nl]) for i in range(0, len(celas), nl)])
fu = np.zeros_like(f); fu[...] = (150, 170, 165, 255); sobre(fu, f, 0, 0)
salvar_png(sys.argv[1], amplia(fu, 3)); print(fu.shape, len(q))
