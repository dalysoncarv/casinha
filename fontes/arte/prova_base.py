import numpy as np

from vox import amplia, desenha, salvar_png, sobre, sombra, tinge


def folha(saida, catalogo, pedidos, larg=900, lados=(0, 1), k=2):
    figs = []
    for tipo, nome, cat, fn, cor, ex in catalogo:
        if pedidos and tipo not in pedidos:
            continue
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
    x = y = alt = 0
    pos = []
    for f in figs:
        if x + f.shape[1] > larg:
            x, y, alt = 0, y + alt, 0
        pos.append((x, y))
        x += f.shape[1]
        alt = max(alt, f.shape[0])
    fo = np.zeros((y + alt, larg, 4), np.uint8)
    fo[...] = (214, 178, 140, 255)
    for f, (x, y) in zip(figs, pos):
        sobre(fo, f, x, y)
    salvar_png(saida, amplia(fo, k))
    print(fo.shape, len(figs))
