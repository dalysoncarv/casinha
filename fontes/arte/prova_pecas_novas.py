"""Folha de prova dos visuais novos. Uso: prova_pecas_novas.py saida.png"""
import sys

import numpy as np

import pecas_novas as N
from pecas import *
from vox import amplia, hexa, rampa, salvar_png, sobre

q = {**todas(), **N.todas()}
base = {**FIXAS, PELE: "#e0a070", CABELO: "#4a2f2a", ROUPA: "#e0705f", DETALHE: "#f6e3b0", CALCA: "#4b5f9a", SAPATO: "#f0f0f0", CHAPEU: "#5fa8d0", ACESS: "#f0c04a", OLHO: "#5a8f4a", COSTAS: "#8a63bd"}
CABS = ["#3a2622", "#7a4526", "#d9a24a", "#c0503a", "#ee8fb0", "#5a78c8"]
ROUP = ["#e0705f", "#4f8fd0", "#4fae7a", "#3d3850", "#8a63bd", "#3d3850", "#f4efe8", "#f4efe8"]


def pinta(p, cores):
    out = np.zeros((T, T, 4), np.uint8)
    for r in np.unique(p.r[p.a]) if p.a.any() else []:
        m = p.a & (p.r == r)
        s = np.interp(np.round(p.s[m]), [0, 1, 2, 3, 4], [-2.6, -1.3, 0, 1, 2])
        out[m, :3], out[m, 3] = np.round(rampa(hexa(cores.get(r, "#ff00ff")), s) * 255), 255
    return out


def gente(v, k, cab="curto", chap="", ocu="", roupa="camiseta", pes="", cos="", saia=""):
    c = {**base, CABELO: CABS[k % 6], ROUPA: ROUP[k % 8], CALCA: "#e58aa0" if saia == "saia_tutu" else base[CALCA], DETALHE: "#f4efe8" if k % 2 else "#f6d25c", CHAPEU: ["#d2504a", "#3d3850", "#f0c04a", "#5fa8d0", "#6fbf5a"][k % 5]}
    t = np.zeros((66, 56, 4), np.uint8)
    corte = N.CORTE_CHAPEU.get(chap, 0)

    def cola(nome, dy=0, corta=False):
        i = pinta(q[nome], c)
        if corta and corte:
            i[:C + corte] = 0
        sobre(t, i, 28 - C, 32 - C + dy)
    if v == "f":
        if cos:
            cola(f"costas_{cos}_f1_1", 8)
        cola(f"cabtras_{cab}_f", 0, True)
    if saia:
        cola(f"saia_{saia}_1_1", 17)
    cola(f"roupa_{roupa}_{v}1", 8)
    if pes:
        cola(f"pescoco_{pes}_{v}1", 8)
    if v == "c" and cos:
        cola(f"costas_{cos}_c1_1", 8)
    cola(f"cabeca_{v}")
    if v == "f":
        cola("olhos_redondo_aberto"), cola("boca_sorriso")
    cola(f"cabelo_{cab}_{v}", 0, True)
    if v == "f" and ocu:
        cola("oculos_" + ocu)
    if chap:
        cola(f"chapeu_{chap}_{v}")
    return t


cel = []
for v in "fc":
    L = [gente(v, k, n) for k, (n, _) in enumerate(N.CABELOS)] + [gente(v, k, "cacheado" if k % 2 else "curto", n) for k, (n, _, _) in enumerate(N.CHAPEUS)]
    cel.append(L)
    L = [gente(v, k, "coque", roupa=r[0], saia="baiana" if r[0] == "baiana" else "") for k, r in enumerate(N.ROUPAS)] + [gente(v, 1, "chanel", saia="saia_tutu")]
    L += [gente(v, 2, pes=n) for n, _ in N.PESCOCOS] + ([gente(v, 3, ocu=n) for n, _ in N.OCULOS] if v == "f" else [])
    cel.append(L)
    cel.append([gente(v, k + 1, cos=n) for k, (n, _) in enumerate(N.COSTAS_L)])
cel = [cel[0], cel[3], cel[1], cel[4], cel[2] + cel[5]]
w = max(len(l) for l in cel)
f = np.vstack([np.hstack(l + [np.zeros((66, 56, 4), np.uint8)] * (w - len(l))) for l in cel])
fu = np.zeros_like(f)
fu[...] = (150, 170, 165, 255)
sobre(fu, f, 0, 0)
salvar_png(sys.argv[1], amplia(fu, 2))
print(fu.shape)
