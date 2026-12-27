"""Gera toda a arte e os sons do jogo. Uso: gerar.py <pasta do projeto Godot>"""
import json
import os
import struct
import sys

import numpy as np

import casca
import casca_nova
import jogos_arte
import moveis
import moveis_novos
import pecas
import pecas_novas
import sons
import sons_novos
from vox import U, Modelo, amplia, desenha, mat, recorta, rampa, hexa, salvar_png, sobre, sombra, tinge

JOGO = sys.argv[1]
ARTE = os.path.join(JOGO, "arte")
os.makedirs(os.path.join(ARTE, "casca"), exist_ok=True)


class Folha:
    """junta muitos desenhos numa imagem só"""

    def __init__(self, larg):
        self.larg, self.itens = larg, []

    def poe(self, cor, dados=None):
        self.itens.append((cor, dados))
        return len(self.itens) - 1

    def fecha(self):
        ordem = sorted(range(len(self.itens)), key=lambda i: (-self.itens[i][0].shape[0], -self.itens[i][0].shape[1]))
        x = y = alt = 0
        pos = {}
        vistos = {}
        for i in ordem:
            c, d = self.itens[i]
            chave = (c.shape, c.tobytes(), d.tobytes() if d is not None else b"")
            if chave in vistos:
                pos[i] = pos[vistos[chave]]
                continue
            vistos[chave] = i
            h, w = c.shape[:2]
            if x + w + 1 > self.larg:
                x, y, alt = 0, y + alt + 1, 0
            pos[i] = (x, y, w, h)
            x += w + 1
            alt = max(alt, h)
        H = y + alt
        A = np.zeros((H, self.larg, 4), np.uint8)
        B = np.zeros((H, self.larg, 4), np.uint8)
        for i, (x, y, w, h) in pos.items():
            c, d = self.itens[i]
            A[y:y + h, x:x + w] = c
            if d is not None:
                B[y:y + h, x:x + w] = d
        return A, B, [list(pos[i]) for i in range(len(self.itens))]


def gira_ponto(x, y, w, d, r):
    for _ in range(r):
        x, y, w, d = y, w - x, d, w
    return x, y


def gera_moveis():
    f = Folha(2048)
    tipos = {}
    ordem = []
    for tipo, nome, cat, fn, cor, ex in moveis.CATALOGO + moveis_novos.CATALOGO:
        q = fn()
        q = q if isinstance(q, list) else [q]
        m0 = q[0]
        par, tap = bool(ex.get("parede")), bool(ex.get("tapete"))
        t = dict(nome=nome, cat=cat, cor=cor, w=m0.W // U, d=m0.D // U, h=m0.H, vel=ex.get("vel", 0))
        for k in ("sup", "mini", "tapete", "parede", "rodape", "janela", "liga"):
            if k in ex:
                t[k] = ex[k]
        lados = []
        for r in ((0, 1) if par else (0, 1, 2, 3)):
            usos = []
            for ac, ux, uy, uz, od in ex.get("usos", []):
                a, b = gira_ponto(ux, uy, t["w"], t["d"], r)
                usos.append([ac, round(a, 3), round(b, 3), uz, (od + r) % 4])
            assento = [(u[1] + u[2], u[3]) for u in usos if u[3] > 0]
            quadros = []
            for m in q:
                g = m.girado(r)
                d = desenha(g, chao=not par)
                faixa = d["faixa"].astype(float) + .5
                if assento and not par:
                    fundo, za = min(a for a, _ in assento), assento[0][1]
                    faixa = np.where((d["z"] <= za) & (faixa > fundo - .3), fundo - .3, faixa)
                if par or tap:
                    faixa[:] = 0
                peças = []
                for b in np.unique(faixa[d["cheio"]]):
                    sel = d["cheio"] & (faixa == b)
                    x0, y0, x1, y1 = recorta(sel)
                    s = sel[y0:y1, x0:x1, None]
                    i = f.poe(d["cor"][y0:y1, x0:x1] * s, d["dados"][y0:y1, x0:x1] * s)
                    peças.append([round(float(b), 2), i, int(x0 - d["ox"]), int(y0 - d["oy"])])
                quadros.append(peças)
            lado = dict(quadros=quadros, usos=usos)
            g = q[0].girado(r)
            if not par and not tap:
                al, ox, oy = sombra(g)
                x0, y0, x1, y1 = recorta(al)
                s = np.zeros((y1 - y0, x1 - x0, 4), np.uint8)
                s[al[y0:y1, x0:x1]] = (40, 24, 82, 255)
                lado["sombra"] = [f.poe(s), int(x0 - ox), int(y0 - oy)]
            if "luz" in ex:
                lc, raio, lx, ly, lz = ex["luz"]
                a, b = gira_ponto(lx, ly, m0.W, m0.D, r)
                lado["luz"] = [lc, raio, float(a - b), float((a + b) / 2 - lz)]
            lados.append(lado)
        t["lados"] = lados
        tipos[tipo] = t
        ordem.append(tipo)
    A, B, pos = f.fecha()

    def troca(p):
        return pos[p]

    for t in tipos.values():
        for lado in t["lados"]:
            lado["quadros"] = [[[p[0]] + troca(p[1]) + p[2:] for p in q] for q in lado["quadros"]]
            if "sombra" in lado:
                lado["sombra"] = troca(lado["sombra"][0]) + lado["sombra"][1:]
    salvar_png(os.path.join(ARTE, "moveis.png"), A)
    salvar_png(os.path.join(ARTE, "moveis_dados.png"), B)
    print("móveis", len(ordem), A.shape)
    return dict(ordem=ordem, tipos=tipos)


def gera_casca(tam):
    n, pos = casca.TAMANHOS[tam], {}

    def guarda(nome, d):
        x0, y0, x1, y1 = recorta(d["cheio"])
        salvar_png(os.path.join(ARTE, "casca", nome + ".png"), d["cor"][y0:y1, x0:x1])
        salvar_png(os.path.join(ARTE, "casca", nome + "_dados.png"), d["dados"][y0:y1, x0:x1])
        pos[nome] = [int(x0 - d["ox"]), int(y0 - d["oy"])]

    for i, nome, fn, cor, lat in casca.PISOS + casca_nova.PISOS:
        guarda(f"piso_{i}_{tam}", casca.piso(fn, n, lat))
    for i, nome, fn, cor in casca.PAREDES + casca_nova.PAREDES:
        if fn:
            guarda(f"parede_{i}_{tam}", casca.parede(fn, n))
    s, ox, oy = casca.canto(n)
    salvar_png(os.path.join(ARTE, "casca", f"canto_{tam}.png"), s)
    pos[f"canto_{tam}"] = [-ox, -oy]
    return pos


def gera_pecas():
    f = Folha(1024)
    q = pecas.todas()
    q.update(pecas_novas.todas())
    nomes, idx = [], {}
    for n, p in q.items():
        if not p.a.any():
            continue
        ys, xs = np.nonzero(p.a)
        x0, y0, x1, y1 = xs.min(), ys.min(), xs.max() + 1, ys.max() + 1
        im = np.zeros((y1 - y0, x1 - x0, 4), np.uint8)
        a = p.a[y0:y1, x0:x1]
        im[..., 0] = p.r[y0:y1, x0:x1] * 8 * a
        im[..., 1] = np.clip(np.round(p.s[y0:y1, x0:x1] * 2), 0, 8).astype(int) * 30 * a
        im[..., 3] = a * 255
        nomes.append((n, f.poe(im), int(x0 - pecas.C), int(y0 - pecas.C)))
    A, _, pos = f.fecha()
    salvar_png(os.path.join(ARTE, "pecas.png"), A)
    print("peças", len(nomes), A.shape)
    return dict(pecas={n: pos[i] + [x, y] for n, i, x, y in nomes}, fixas={str(k): v for k, v in pecas.FIXAS.items()},
                catalogo={k: [list(c) for c in v + pecas_novas.CATALOGO.get(k, [])] for k, v in pecas.CATALOGO.items()}, corte={**pecas.CORTE_CHAPEU, **pecas_novas.CORTE_CHAPEU},
                mangas={**pecas.MANGAS, **pecas_novas.MANGAS}, saias={**pecas.SAIAS, **pecas_novas.SAIAS}, pernas={**pecas.PERNAS, **pecas_novas.PERNAS})


EMOTES = dict(
    coracao=["..rr.rr..", ".rwrrrrr.", ".rwrrrrr.", ".rrrrrrr.", "..rrrrr..", "...rrr...", "....r...."],
    nota=["...pppp..", "...pppp..", "...p..p..", "...p..p..", ".ppp.pp..", ".ppp.pp..", "........."],
    sono=["......bbb", ".......b.", "..bbb.bbb", "...b.....", "..bbb....", "bb.......", "........."],
    estrela=["....a....", "....a....", ".aaaaaaa.", "..aaaaa..", "..aaaaa..", ".aa...aa.", "........."],
    cafe=["..g...g..", "...g.g...", ".mmmmm...", ".mmmmmmm.", ".mmmmm.m.", ".mmmmmmm.", ".mmmmm..."],
    livro=["vvvv.vvvv", "vwww.wwwv", "vwgw.wgwv", "vwww.wwwv", "vwgw.wgwv", "vvvv.vvvv", "....v...."],
    sol=["....a....", ".a.....a.", "...aaa...", "a.aaaaa.a", "...aaa...", ".a.....a.", "....a...."],
    susto=["....r....", "....r....", "....r....", "....r....", "....r....", ".........", "....r...."],
    feliz=[".........", "..k...k..", "..k...k..", ".........", ".k.....k.", "..kkkkk..", "........."],
    comida=["...aaa...", "..aaaaa..", ".aaaaaaa.", ".eeeeeee.", ".mmmmmmm.", ".aaaaaaa.", "........."],
    codigo=["..t...t..", ".t.....t.", "t...t...t", ".t.t...t.", "..t...t..", ".........", "........."],
    moeda=["..ff.ff..", ".fFFfFFf.", ".fFwwwFf.", "..fwewf..", ".fFwwwFf.", ".fFFfFFf.", "..ff.ff.."],
    pedido=["..ppppp..", ".pp...pp.", "......pp.", "....ppp..", "....pp...", ".........", "....pp..."],
    jogo=[".........", ".kkkkkkk.", "kktkkkrkk", "ktttkkkrk", "kktkkkrkk", "kkk...kkk", ".k.....k."],
)
CORE = dict(r="#e8566a", w="#ffffff", p="#8a63bd", b="#5a78c8", a="#f0b43c", g="#9aa0b4", m="#8a5a3a", v="#c0504a", k="#3a3050", e="#5bb05a", t="#3aa890", f="#e0607a", F="#f58fa2")


def gera_miudos():
    f = Folha(128)
    nomes = list(EMOTES)
    for n in nomes:
        im = np.zeros((7, 9, 4), np.uint8)
        for j, l in enumerate(EMOTES[n]):
            for i, c in enumerate(l):
                if c != ".":
                    im[j, i, :3] = np.round(hexa(CORE[c]) * 255)
                    im[j, i, 3] = 255
        f.poe(im)
    A, _, pos = f.fecha()
    salvar_png(os.path.join(ARTE, "miudos.png"), A)
    return {n: pos[i] for i, n in enumerate(nomes)}


def gera_icone():
    """casinha com porta, janela acesa e coração na chaminé"""
    mat("tel", "#e0604f"); mat("par", "#f6e2c0"); mat("jl", "#ffd66e", brilho=1); mat("pt", "#5a8f86"); mat("cor", "#ff7a93", brilho=1); mat("gra", "#6cbf5d")
    m = Modelo(30, 30, 40, True)
    X, Y, Z = m.grade()
    m.caixa(0, 0, 0, 30, 30, 2, "gra").caixa(5, 5, 2, 25, 25, 18, "par")
    for k in range(13):
        m.caixa(3 + k, 3, 17 + k, 27 - k, 27, 18 + k, "tel")
    m.troca("tel", "par", (Y > 24) & (Y < 25))
    m.caixa(8, 25, 2, 14, 26, 13, "pt").caixa(12, 26, 7, 13, 27, 8, "ouro")
    m.caixa(17, 25, 7, 23, 26, 13, "jl").caixa(20, 26, 7, 20.6, 27, 13, "par")
    m.caixa(25, 10, 7, 26, 20, 13, "jl")
    m.caixa(6, 8, 22, 10, 12, 32, "tijolo")
    d = desenha(m, contorno=.6)
    a = d["cor"]
    x0, y0, x1, y1 = recorta(d["cheio"])
    a = a[y0:y1, x0:x1]
    t = np.zeros((64, 64, 4), np.uint8)
    j, i = np.mgrid[0:64, 0:64]
    disco = (np.abs(i - 31.5) / 32) ** 5 + (np.abs(j - 31.5) / 32) ** 5 <= 1
    grad = np.clip((j / 63 * 6 + ((i + j) % 2) * .5).astype(int) / 6, 0, 1)[..., None]
    fundo = hexa("#4a3a86") * (1 - grad) + hexa("#f08f7a") * grad
    t[disco, :3] = np.round(fundo[disco] * 255)
    t[disco, 3] = 255
    for ex, ey in ((10, 12), (52, 9), (46, 22), (15, 27)):
        t[ey, ex, :3] = 255
    sobre(t, a, 32 - a.shape[1] // 2, 60 - a.shape[0])
    for l, linha in enumerate(EMOTES["coracao"]):
        for c, k in enumerate(linha):
            if k != ".":
                t[4 + l, 12 + c + 6, :3] = np.round(hexa(CORE[k]) * 255)
    ic = os.path.join(JOGO, "icones")
    salvar_png(os.path.join(ic, "icone.png"), amplia(t, 4))
    tam, blocos = [16, 32, 48, 64, 128, 256], []
    for s in tam:
        if s >= 64:
            im = amplia(t, s // 64)
        else:
            esc = np.linspace(0, 64, s + 1).astype(int)
            im = np.zeros((s, s, 4), np.uint8)
            for y in range(s):
                for x in range(s):
                    b = t[esc[y]:esc[y + 1], esc[x]:esc[x + 1]].reshape(-1, 4).astype(float)
                    al = b[:, 3:].sum()
                    im[y, x, :3] = (b[:, :3] * b[:, 3:]).sum(0) / al if al else 0
                    im[y, x, 3] = b[:, 3].mean()
        p = os.path.join(ic, "_t.png")
        salvar_png(p, im)
        blocos.append(open(p, "rb").read())
        os.remove(p)
    with open(os.path.join(ic, "icone.ico"), "wb") as f:
        f.write(struct.pack("<HHH", 0, 1, len(tam)))
        off = 6 + 16 * len(tam)
        for s, b in zip(tam, blocos):
            f.write(struct.pack("<BBBBHHII", s % 256, s % 256, 0, 0, 1, 32, len(b), off))
            off += len(b)
        for b in blocos:
            f.write(b)


def resto():
    gera_icone()
    sons.gera(os.path.join(JOGO, "som"), sons_novos.lista())
    jogos_arte.gera(ARTE, salvar_png)
    return dict(boneco=gera_pecas(), emotes=gera_miudos())


def info_casca(pos):
    return dict(tamanhos=casca.TAMANHOS, alt=casca.ALT, pos=pos, pisos=[dict(id=i, nome=n, cor=c) for i, n, _, c, _ in casca.PISOS + casca_nova.PISOS],
                paredes=[dict(id=i, nome=n, cor=c) for i, n, _, c in casca.PAREDES + casca_nova.PAREDES])


if __name__ == "__main__":
    # depois da pasta dá para dizer só o que mudou: moveis, casca ou resto
    from concurrent.futures import ProcessPoolExecutor
    partes = sys.argv[2:] or ["moveis", "casca", "resto"]
    arq = os.path.join(ARTE, "dados.json")
    dados = json.load(open(arq, encoding="utf8")) if os.path.exists(arq) else {}
    with ProcessPoolExecutor(5) as ex:
        mov = ex.submit(gera_moveis) if "moveis" in partes else None
        res = ex.submit(resto) if "resto" in partes else None
        cas = [ex.submit(gera_casca, t) for t in casca.TAMANHOS] if "casca" in partes else []
        if mov:
            dados["moveis"] = mov.result()
        if res:
            dados.update(res.result())
        if cas:
            pos = {}
            for c in cas:
                pos.update(c.result())
            dados["casca"] = info_casca(pos)
    with open(arq, "w", encoding="utf8") as f:
        json.dump(dados, f, ensure_ascii=False, separators=(",", ":"))
    print("pronto")
