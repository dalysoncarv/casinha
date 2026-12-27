"""Folha de prova: desenha os móveis pedidos (ou todos) nos 4 lados para eu olhar. Uso: prova.py saida.png [tipo ...]"""
import sys

import numpy as np

from moveis import CATALOGO
from vox import amplia, desenha, salvar_png, sobre, sombra, tinge

saida, pedidos = sys.argv[1], sys.argv[2:]
lista = [c for c in CATALOGO if not pedidos or c[0] in pedidos]
lados = (0, 1, 2, 3) if len(lista) <= 12 else (0, 1)
figs = []
for tipo, nome, cat, fn, cor, ex in lista:
    q = fn()
    q = q[0] if isinstance(q, list) else q
    for r in lados:
        g = q.girado(r)
        d = desenha(g, chao=not ex.get("parede"))
        img = tinge(d, cor) if cor else d["cor"]
        tela = np.zeros((img.shape[0] + 12, img.shape[1] + 24, 4), np.uint8)
        if not ex.get("parede") and not ex.get("tapete"):
            al, ox, oy = sombra(g)
            s = np.zeros(al.shape + (4,), np.uint8)
            s[al] = (40, 25, 80, 90)
            sobre(tela, s, 8 + d["ox"] - ox, 4 + d["oy"] - oy)
        sobre(tela, img, 8, 4)
        figs.append(tela)
LARG = 620
linhas, x, y, alt = [], 0, 0, 0
pos = []
for f in figs:
    if x + f.shape[1] > LARG:
        x, y, alt = 0, y + alt, 0
    pos.append((x, y))
    x += f.shape[1]
    alt = max(alt, f.shape[0])
folha = np.zeros((y + alt, LARG, 4), np.uint8)
folha[..., :3] = (214, 178, 140)
folha[..., 3] = 255
for f, (x, y) in zip(figs, pos):
    sobre(folha, f, x, y)
salvar_png(saida, amplia(folha, 2 if folha.shape[0] > 420 else 3))
print(folha.shape, len(figs))
