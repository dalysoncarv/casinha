"""Desenhos dos minijogos e da horta: peixes, cajus, caixas, plantas. Sai em jogos.png + jogos.json."""
import json
import math
import os
import numpy as np


def cor(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)


NOITE = cor("2b1f5c")
LUZ = cor("fff0cf")


def tom(c, s):
    """s < 0 escurece puxando para o roxo, s > 0 clareia puxando para o creme (o mesmo jeito dos móveis)"""
    c = cor(c) if isinstance(c, str) else c
    return c + (NOITE - c) * min(-s, 1) if s < 0 else c + (LUZ - c) * min(s, 1)


class Tela:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.a = np.zeros((h, w, 4))
        self.Y, self.X = np.mgrid[0:h, 0:w] + 0.5

    def pinta(self, m, c):
        c = cor(c) if isinstance(c, str) else c
        self.a[m, :3] = c
        self.a[m, 3] = 255

    def elipse(self, cx, cy, rx, ry):
        return ((self.X - cx) / rx) ** 2 + ((self.Y - cy) / ry) ** 2 <= 1

    def poli(self, pts):
        m = np.zeros((self.h, self.w), bool)
        n = len(pts)
        for i in range(n):
            (x0, y0), (x1, y1) = pts[i], pts[(i + 1) % n]
            if y0 == y1:
                continue
            c = ((y0 <= self.Y) & (self.Y < y1)) | ((y1 <= self.Y) & (self.Y < y0))
            m ^= c & (self.X < (x1 - x0) * (self.Y - y0) / (y1 - y0) + x0)
        return m

    def ret(self, x, y, w, h):
        return (self.X > x) & (self.X < x + w) & (self.Y > y) & (self.Y < y + h)

    def linha(self, x0, y0, x1, y1, g=1.0):
        d = np.hypot(x1 - x0, y1 - y0) or 1
        t = np.clip(((self.X - x0) * (x1 - x0) + (self.Y - y0) * (y1 - y0)) / d ** 2, 0, 1)
        return np.hypot(self.X - x0 - t * (x1 - x0), self.Y - y0 - t * (y1 - y0)) <= g / 2 + 0.2

    def volume(self, m, c, forca=0.34):
        """pinta com três tons: claro em cima, escuro embaixo"""
        if not m.any():
            return
        ys = self.Y[m]
        t = (self.Y - ys.min()) / max(ys.max() - ys.min(), 1)
        self.pinta(m, c)
        self.pinta(m & (t < 0.30), tom(c, forca * 0.7))
        self.pinta(m & (t > 0.72), tom(c, -forca))

    def contorno(self, c="33234d"):
        """uma linha escura em volta, puxada para a cor do vizinho"""
        al = self.a[..., 3] > 0
        c = cor(c)
        novo = self.a.copy()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            viz = np.zeros_like(al)
            src = self.a
            y0, y1 = max(dy, 0), self.h + min(dy, 0)
            x0, x1 = max(dx, 0), self.w + min(dx, 0)
            viz[y0:y1, x0:x1] = al[y0 - dy:y1 - dy, x0 - dx:x1 - dx]
            q = viz & ~al
            cs = np.zeros((self.h, self.w, 3))
            cs[y0:y1, x0:x1] = src[y0 - dy:y1 - dy, x0 - dx:x1 - dx, :3]
            novo[q, :3] = cs[q] * 0.22 + c * 0.78
            novo[q, 3] = 255
        self.a = novo


# ---------------------------------------------------------------- peixes
def peixe(dorso, barriga, comp=30, alt=12, rabo="v", rabo_c=None, listras=0, pintas=0, bigode=False, nadadeira=None, ponta=0.55, boca=0, escama=True, brilho=False):
    t = Tela(48, 32)
    cx, cy = 26.0, 16.0
    x0, x1 = cx - comp / 2.0, cx + comp / 2.0          # rabo à esquerda, cabeça à direita
    rc = rabo_c or tom(dorso, -0.12)
    nc = nadadeira or tom(dorso, -0.05)
    h = alt / 2.0
    if rabo == "v":
        q = t.poli([(x0 + 4, cy), (x0 - 5.5, cy - h * 0.95 - 1), (x0 - 2.5, cy), (x0 - 5.5, cy + h * 0.95 + 1)])
    elif rabo == "leque":
        q = t.poli([(x0 + 4, cy - 1), (x0 - 4, cy - h * 0.85), (x0 - 5.5, cy), (x0 - 4, cy + h * 0.85), (x0 + 4, cy + 1)])
    else:
        q = t.poli([(x0 + 5, cy - 1.5), (x0 - 3, cy - h * 0.6), (x0 - 4, cy + h * 0.6), (x0 + 5, cy + 1.5)])
    t.pinta(q, rc)
    t.pinta(q & (t.Y > cy + 1), tom(rc, -0.22))
    # nadadeira de cima e de baixo
    d = t.poli([(cx - comp * 0.18, cy - h + 1.5), (cx - comp * 0.1, cy - h - 3.2), (cx + comp * 0.14, cy - h - 1.6), (cx + comp * 0.22, cy - h + 2)])
    t.pinta(d, nc)
    b = t.poli([(cx - comp * 0.12, cy + h - 1.5), (cx - comp * 0.2, cy + h + 2.6), (cx + comp * 0.04, cy + h - 1)])
    t.pinta(b, tom(nc, -0.18))
    # corpo: gordinho na frente e fino no rabo
    u = np.clip((t.X - x0) / (x1 - x0), 0, 1)
    perfil = np.where(u < ponta, np.sin(np.minimum(u / ponta, 1) * math.pi / 2) ** 0.8, np.cos(np.maximum((u - ponta) / (1 - ponta), 0) * math.pi / 2).clip(0) ** 0.62) * h
    corpo = (t.X > x0) & (t.X < x1) & (np.abs(t.Y - cy) <= np.maximum(perfil, 0.9))
    v = (t.Y - cy) / np.maximum(perfil, 1)
    t.pinta(corpo, dorso)
    t.pinta(corpo & (v < -0.45), tom(dorso, -0.16))
    t.pinta(corpo & (v > 0.22), barriga)
    t.pinta(corpo & (v > 0.72), tom(barriga, -0.2))
    lado = corpo & (v > -0.2) & (v < 0.05)
    t.pinta(lado, tom(dorso, 0.22))
    if escama:
        e = corpo & (v > -0.5) & (v < 0.3) & (u < 0.72) & (u > 0.1)
        xi, yi = np.floor(t.X).astype(int), np.floor(t.Y).astype(int)
        t.pinta(e & ((xi + (yi % 4 // 2) * 2) % 4 == 0) & (yi % 2 == 0), tom(dorso, -0.2))
    for k in range(listras):
        xk = x0 + comp * (0.28 + 0.15 * k)
        t.pinta(corpo & (np.abs(t.X - xk) < 1.1) & (v < 0.4), tom(dorso, -0.62))
    r = np.random.default_rng(pintas + 3)
    for k in range(pintas):
        px, py = x0 + comp * r.uniform(0.12, 0.72), cy + h * r.uniform(-0.75, 0.3)
        t.pinta(corpo & t.elipse(px, py, 1.1, 1.0), tom(dorso, -0.66))
    # guelra, nadadeira do lado, olho e boca
    g = corpo & (np.abs(np.hypot(t.X - (x1 - comp * 0.08), t.Y - cy) - comp * 0.21) < 0.62) & (t.X < x1 - comp * 0.18)
    t.pinta(g, tom(dorso, -0.3))
    p = t.poli([(cx + comp * 0.13, cy + 1), (cx - comp * 0.03, cy + 4.4), (cx + comp * 0.02, cy + 0.4)])
    t.pinta(p, tom(nc, 0.12))
    ox, oy = x1 - max(comp * 0.13, 3.6), cy - h * 0.24
    t.pinta(t.elipse(ox, oy, 1.9, 1.9), "f8efe0")
    t.pinta(t.ret(math.floor(ox), math.floor(oy) - 0.1, 1.9, 2), "2b1f3a")
    if boca:
        t.pinta(corpo & (np.abs(t.Y - cy - 1.6) < 0.6) & (t.X > x1 - 4), tom(dorso, -0.6))
    t.contorno()
    if bigode:
        for dy, dx in ((2.5, -4), (3.5, -1), (-2.2, 2)):
            t.pinta(t.linha(x1 - 2, cy + 1.5, x1 + 2.5 + dx * 0.4, cy + 2.5 + dy, 0.7) & (t.a[..., 3] == 0), "33234d")
    if brilho:
        for bx, by in ((9, 6), (40, 5), (44, 24), (6, 25), (24, 3)):
            for m, k in ((t.ret(bx - 1, by, 3, 1), 1), (t.ret(bx, by - 1, 1, 3), 1)):
                t.pinta(m, "fff0b0")
    return t.a


def bota():
    t = Tela(48, 32)
    m = t.poli([(16, 3), (27, 3), (27, 17), (36, 20), (38, 25), (16, 25)])
    t.pinta(m, "7a4a38")
    t.pinta(m & (t.X < 19), tom("7a4a38", -0.25))
    t.pinta(m & (t.X > 24) & (t.Y < 18), tom("7a4a38", 0.14))
    t.pinta(t.ret(15, 3, 13, 3), "a8705a")
    t.pinta(t.ret(15, 25, 24, 3), "3d3850")
    for k in range(3):
        t.pinta(t.ret(22, 8 + k * 4, 5, 1), "e0c08a")
    t.pinta(t.elipse(33, 22, 1.6, 1.2), "f8efe0")
    t.contorno()
    return t.a


def camarao():
    t = Tela(48, 32)
    c = "ee8a45"
    pts = []
    for k in range(8):
        a = math.radians(192 - k * 27)
        pts.append((24 + math.cos(a) * 10.5, 18 - math.sin(a) * 8.2, 5.0 - k * 0.42))
    for x, y, g in pts[1:5]:                 # patinhas para dentro da curva
        t.pinta(t.linha(x, y, x + (24 - x) * 0.55, y + (24 - y) * 0.85, 0.9), "c0623a")
    x, y, g = pts[-1]
    t.pinta(t.poli([(x - 1, y), (x + 5, y + 2), (x + 3, y + 7), (x - 3, y + 8), (x - 2, y + 3)]), tom(c, -0.18))
    for k, (x, y, g) in reversed(list(enumerate(pts))):
        m = t.elipse(x, y, g, g)
        t.volume(m, c if k % 2 else tom(c, 0.16), 0.3)
    x, y, g = pts[0]
    t.pinta(t.poli([(x - 1, y - 4), (x - 8, y - 1), (x - 1, y + 3)]), c)
    t.pinta(t.elipse(x - 1, y - 1.4, 1.6, 1.7), "f8efe0")
    t.pinta(t.ret(math.floor(x - 2), math.floor(y - 2), 1.9, 2), "2b1f3a")
    t.contorno()
    for dx, dy in ((-9, -9), (-11, 5)):
        t.pinta(t.linha(x - 4, y, x - 4 + dx * 0.8, y + dy, 0.6) & (t.a[..., 3] == 0), "b5562f")
    return t.a


def baiacu():
    t = Tela(48, 32)
    c = "c3cf5e"
    for k in range(14):
        a = math.tau * k / 14
        t.pinta(t.linha(25 + math.cos(a) * 9, 16 + math.sin(a) * 9, 25 + math.cos(a) * 13.2, 16 + math.sin(a) * 13.2, 1), "8a8f4a")
    t.pinta(t.poli([(15, 16), (8, 11), (9, 21)]), tom(c, -0.2))
    m = t.elipse(25, 16, 11, 10.6)
    t.pinta(m, c)
    t.pinta(m & (t.Y < 9), tom(c, 0.25))
    t.pinta(m & (t.Y > 18), "f4efe8")
    t.pinta(m & (t.Y > 23.5), tom("f4efe8", -0.18))
    for x, y in ((20, 10), (25, 8), (23, 14), (18, 15)):
        t.pinta(t.elipse(x, y, 1.5, 1.2), tom(c, -0.45))
    t.pinta(t.elipse(31, 12.5, 2.7, 2.7), "f8efe0")
    t.pinta(t.ret(31, 11, 2, 3), "2b1f3a")
    t.pinta(t.elipse(34.5, 18, 1.6, 1.2), "ff8a9a")
    t.contorno()
    return t.a


def peixelua():
    t = Tela(48, 32)
    c = "8fd0c8"
    t.pinta(t.poli([(19, 7), (15, 0.6), (25, 5)]), tom(c, -0.2))
    t.pinta(t.poli([(19, 25), (15, 31.4), (25, 27)]), tom(c, -0.3))
    m = t.elipse(25, 16, 12.6, 11)
    t.pinta(m, c)
    t.pinta(m & ~t.elipse(27, 14, 12, 10), tom(c, -0.22))
    t.pinta(m & t.elipse(29, 11, 6, 4), tom(c, 0.35))
    for k in range(5):
        t.pinta(t.elipse(13.4, 8.6 + k * 3.8, 2.0, 2.0) & ~t.elipse(25, 16, 11.4, 10.4), "fff0b0")
    for x, y, r in ((19, 20, 1.8), (24, 23, 1.2), (17, 13, 1.3)):
        t.pinta(t.elipse(x, y, r, r), tom(c, -0.16))
    t.pinta(t.poli([(26, 17), (19, 15), (20, 21)]), "fff0b0")
    t.pinta(t.elipse(32, 13, 2, 2), "f8efe0")
    t.pinta(t.ret(32, 12, 1.9, 2), "2b1f3a")
    t.pinta(t.ret(36, 17.1, 2, 1), tom(c, -0.6))
    t.contorno()
    return t.a


PEIXES = {
    "piaba": lambda: peixe("a9b8c8", "f4efe8", 20, 9, rabo_c="e0705f"), "tilapia": lambda: peixe("8c8a98", "f3e0c0", 26, 16, "leque", listras=4), "traira": lambda: peixe("8a5a3a", "d9a066", 32, 11, "leque", pintas=8, boca=1, ponta=0.7),
    "sardinha": lambda: peixe("6fb7e0", "f4efe8", 26, 8, pintas=3), "botinha": bota, "curimata": lambda: peixe("a8b45a", "f3e0c0", 28, 14, rabo_c="d2504a"), "tucunare": lambda: peixe("f0b04f", "f6e6a0", 32, 14, "leque", rabo_c="e07a4a", listras=3, nadadeira="5fa8a0", boca=1, ponta=0.62),
    "pirapora": lambda: peixe("d9a066", "f4efe8", 28, 12, listras=5, escama=False), "camarao": camarao, "cascudo": lambda: peixe("55506e", "a8806a", 29, 11, "leque", pintas=9, bigode=True, ponta=0.72, nadadeira="3d3850"),
    "pintado": lambda: peixe("a7a6b4", "f4efe8", 36, 10, pintas=14, bigode=True, ponta=0.74, escama=False), "dourado": lambda: peixe("f6c84c", "fff0b0", 34, 14, rabo_c="e0584f", nadadeira="ee8a45"), "baiacu": baiacu,
    "pirarucu": lambda: peixe("2f7a56", "d2504a", 38, 13, "toco", rabo_c="b03a44", nadadeira="24504a", ponta=0.66, boca=1), "peixelua": peixelua, "encantado": lambda: peixe("c08ad0", "8fd0c8", 28, 13, rabo_c="ff9ad0", nadadeira="ffd45e", brilho=True),
}


# ---------------------------------------------------------------- caju
def caju(ouro=False):
    t = Tela(18, 22)
    a, b = ("ffd45e", "f0a83c") if ouro else ("f6b04a", "e0503f")
    m = t.poli([(5.5, 3), (12.5, 3), (15.5, 11), (14, 15), (4, 15), (2.5, 11)]) | t.elipse(9, 11, 6.6, 4.8)
    v = np.clip((t.Y - 3) / 12, 0, 1)
    for k in range(5):
        c = cor(a) * (1 - k / 4) + cor(b) * (k / 4)
        t.pinta(m & (v >= k / 5) & (v <= (k + 1) / 5 + 0.01), c)
    t.pinta(m & (t.X < 6) & (t.Y > 5), tom(b, 0.32))
    t.pinta(m & (t.X > 12.5), tom(b, -0.2))
    t.pinta(t.ret(6, 6, 1, 4), "fff0cf")
    c = t.elipse(9.5, 17.6, 4.2, 3) & ~t.elipse(9.5, 20.8, 2.4, 1.8)
    t.volume(c, "a8885a" if not ouro else "e0b85a", 0.3)
    t.pinta(t.ret(8, 0, 2, 3), "5a7a3a")
    t.pinta(t.poli([(10, 2), (15, 0), (13, 4)]), "6fb75a")
    t.contorno()
    return t.a


def espinho():
    t = Tela(20, 20)
    m = t.elipse(10, 11, 7.2, 7)
    t.pinta(m, "4f9a5a")
    for k in range(4):
        x = 4.6 + k * 3.6
        t.pinta(m & (np.abs(t.X - x - (t.X - 10) * 0) < 0.6), tom("4f9a5a", -0.35))
    t.pinta(m & (t.Y < 7), tom("4f9a5a", 0.2))
    t.pinta(m & (t.Y > 15), tom("4f9a5a", -0.28))
    t.pinta(t.elipse(10, 3.6, 2.8, 1.9), "ee6f9a")
    t.pinta(t.elipse(10, 3.2, 1.2, 0.9), "ffd45e")
    t.contorno()
    for k in range(10):
        a = math.tau * (k + 0.5) / 10
        x, y = 10 + math.cos(a) * 8.6, 11 + math.sin(a) * 8.4
        t.pinta(t.ret(math.floor(x), math.floor(y), 1, 1), "f8efe0")
    return t.a


def cesta():
    t = Tela(36, 18)
    m = t.poli([(2, 4), (34, 4), (30, 17), (6, 17)])
    t.pinta(m, "c98f5e")
    xi, yi = np.floor(t.X).astype(int), np.floor(t.Y).astype(int)
    t.pinta(m & (((xi // 3) + (yi // 2)) % 2 == 0), tom("c98f5e", -0.2))
    t.pinta(m & (t.X < 8), tom("c98f5e", 0.18))
    t.pinta(m & (t.Y > 14), tom("c98f5e", -0.4))
    t.pinta(t.ret(1, 2, 34, 3), "e2b27a")
    t.pinta(t.ret(1, 4, 34, 1), tom("c98f5e", -0.3))
    t.contorno()
    return t.a


def copa():
    """galhos do cajueiro, que se repetem lado a lado"""
    w, h = 96, 44
    t = Tela(w, h)
    r = np.random.default_rng(7)
    bolas = [(r.uniform(0, w), r.uniform(-4, 24), r.uniform(8, 13)) for _ in range(26)]
    t.pinta(t.ret(0, -1, w, 15), "2f6a4a")
    for camada, (c, desce, enc) in enumerate((("2f6a4a", 5, 0), ("3f8a55", 0, 1.5), ("5bb05a", -3, 5))):
        for x, y, q in bolas:
            for d in (-w, 0, w):
                t.pinta(t.elipse(x + d - camada, y + desce, max(q - enc, 2), max(q - enc, 2) * 0.72), c)
    for _ in range(80):
        x, y = r.integers(0, w - 3), r.integers(0, 28)
        c = "8fd06a" if r.random() < 0.5 else "2f6a4a"
        if t.a[y, x, 3]:
            t.pinta(t.ret(x, y, 3, 1), c)
    fora = t.a[..., 3] == 0
    borda = np.zeros_like(fora)
    borda[:-1] = (~fora[:-1]) & fora[1:]
    t.pinta(borda, "24504a")
    return t.a


def bloco(c):
    """caixa de mudança: papelão com fita"""
    t = Tela(16, 16)
    t.pinta(t.ret(0, 0, 16, 16), tom(c, -0.42))
    t.pinta(t.ret(1, 1, 14, 14), c)
    t.pinta(t.ret(1, 1, 14, 2), tom(c, 0.36))
    t.pinta(t.ret(1, 1, 1, 14), tom(c, 0.2))
    t.pinta(t.ret(1, 13, 14, 2), tom(c, -0.2))
    t.pinta(t.ret(6, 1, 4, 14), tom(c, 0.16))
    t.pinta(t.ret(6, 1, 4, 2), tom(c, 0.5))
    t.pinta(t.ret(6, 13, 4, 2), tom(c, -0.08))
    t.pinta(t.ret(11, 9, 3, 1), tom(c, -0.35))
    t.pinta(t.ret(11, 11, 2, 1), tom(c, -0.35))
    return t.a


def boia():
    t = Tela(12, 16)
    t.pinta(t.ret(5, 0, 2, 5), "f8efe0")
    m = t.elipse(6, 9.5, 4.2, 4.6)
    t.pinta(m, "f8efe0")
    t.pinta(m & (t.Y < 9), "e0503f")
    t.pinta(m & (t.Y < 9) & (t.X < 5), "ff8a7a")
    t.pinta(m & (t.Y > 11.5), "cfc4d8")
    t.contorno()
    return t.a


# ---------------------------------------------------------------- horta
def canteiro(molhado):
    t = Tela(44, 20)
    terra = "5a3b34" if not molhado else "3f2a30"
    t.pinta(t.ret(3, 3, 38, 7), terra)
    r = np.random.default_rng(4)
    for _ in range(26):
        x, y = r.integers(4, 39), r.integers(3, 9)
        t.pinta(t.ret(x, y, 2, 1), tom(terra, 0.14 if r.random() < 0.6 else -0.3))
    m = t.ret(1, 9, 42, 9)
    t.pinta(m, "b5764a")
    t.pinta(t.ret(1, 9, 42, 1), tom("b5764a", 0.35))
    t.pinta(t.ret(1, 13, 42, 1), tom("b5764a", -0.32))
    t.pinta(t.ret(1, 17, 42, 1), tom("b5764a", -0.45))
    for x in (2, 39):
        t.pinta(t.ret(x, 7, 3, 12), "8a5a3a")
        t.pinta(t.ret(x, 7, 1, 12), tom("8a5a3a", 0.2))
    t.pinta(t.ret(1, 3, 2, 6), "8a5a3a")
    t.pinta(t.ret(41, 3, 2, 6), tom("8a5a3a", -0.2))
    t.contorno()
    return t.a


def _folha(t, x, y, a, l, g, c):
    """folha que sai de (x, y) no ângulo a"""
    dx, dy = math.cos(a), -math.sin(a)
    px, py = -dy, dx
    m = t.poli([(x, y), (x + dx * l * 0.45 + px * g, y + dy * l * 0.45 + py * g), (x + dx * l, y + dy * l), (x + dx * l * 0.45 - px * g, y + dy * l * 0.45 - py * g)])
    t.pinta(m, c)
    t.pinta(t.linha(x, y, x + dx * l * 0.8, y + dy * l * 0.8, 0.5) & m, tom(c, 0.3))


def planta(p, e):
    """e = 0 brotinho, 1 crescendo, 2 quase, 3 no ponto. a base fica em (16, 38)"""
    t = Tela(32, 40)
    x, b = 16, 38
    v, vc, f = {"coentro": ("5bb05a", "7fc05a", ""), "alface": ("7fc05a", "b8dc7a", ""), "tomate": ("3f8a55", "5bb05a", "e0503f"), "milho": ("5bb05a", "8fd06a", "f6d25c"), "macaxeira": ("3f8a55", "5bb05a", "8a5a3a"), "abacaxi": ("5fa8a0", "7fd0b8", "f0b04f"), "girassol": ("5bb05a", "8fd06a", "f6c343")}[p]
    if e == 0:
        t.pinta(t.linha(x, b, x, b - 5, 1), v)
        _folha(t, x, b - 4, 0.6, 5, 1.6, vc)
        _folha(t, x, b - 4, math.pi - 0.6, 5, 1.6, v)
        t.contorno()
        return t.a
    k = {1: 0.5, 2: 0.78, 3: 1.0}[e]
    if p == "coentro":
        for i in range(int(5 + 6 * k)):
            a = math.radians(35 + 110 * i / (4 + 6 * k))
            l = (9 + 9 * k) * (0.8 + 0.2 * math.sin(i * 2.3))
            ex, ey = x + math.cos(a) * l * 0.8, b - math.sin(a) * l
            t.pinta(t.linha(x, b, ex, ey, 0.8), v)
            t.pinta(t.elipse(ex, ey, 2.5, 2), vc if i % 2 else v)
            t.pinta(t.ret(math.floor(ex), math.floor(ey) - 1, 1, 1), tom(vc, 0.35))
    elif p == "alface":
        r = 5 + 6 * k
        for q, c in ((1.0, v), (0.76, vc), (0.45, tom(vc, 0.3))):
            m = t.elipse(x, b - r * 0.62, r * q, r * 0.78 * q)
            for i in range(5):
                a = math.pi * i / 4
                m |= t.elipse(x + math.cos(a) * r * q * 0.8, b - r * 0.62 - math.sin(a) * r * 0.55 * q, r * q * 0.36, r * q * 0.36)
            t.pinta(m, c)
        t.pinta(t.linha(x, b, x, b - r, 1) , tom(vc, 0.45))
    elif p == "tomate":
        h = 12 + 16 * k
        t.pinta(t.linha(x + 5, b, x + 5, b - h - 2, 1), "b5764a")
        t.pinta(t.linha(x, b, x + 1, b - h, 1.4), v)
        for i in range(int(3 + 4 * k)):
            y = b - 5 - (h - 5) * i / (2 + 4 * k)
            _folha(t, x, y, 0.35 + 0.1 * (i % 3), 9, 2.6, vc if i % 2 else v)
            _folha(t, x, y - 2, math.pi - 0.35, 9, 2.6, v if i % 2 else vc)
        if e >= 2:
            for fx, fy in ((10, 27), (21, 24), (13, 18), (20, 32)):
                c = f if e == 3 else "a8c85a"
                t.volume(t.elipse(fx, fy, 2.9, 2.8), c, 0.36)
                t.pinta(t.ret(fx - 1, fy - 2, 1, 1), "fff0cf")
    elif p == "milho":
        h = 12 + 22 * k
        t.pinta(t.linha(x, b, x, b - h, 1.8), v)
        for i in range(int(3 + 3 * k)):
            y = b - 4 - (h - 8) * i / (2 + 3 * k)
            _folha(t, x, y, 0.9 if i % 2 else math.pi - 0.9, 13, 2.2, vc if i % 2 else v)
        if e >= 2:
            t.pinta(t.linha(x, b - h, x - 2, b - h - 3, 0.8) | t.linha(x, b - h, x + 2, b - h - 3, 0.8), "e0c08a")
        if e == 3:
            for s, y in ((-1, 22), (1, 17)):
                m = t.elipse(x + s * 4, y, 2.4, 5)
                t.volume(m, f, 0.3)
                t.pinta(m & (np.floor(t.Y) % 2 == 0) & (np.floor(t.X) % 2 == 0), tom(f, -0.2))
                _folha(t, x + s * 3, y + 6, math.pi / 2 + s * 0.2, 7, 2, v)
    elif p == "macaxeira":
        h = 12 + 18 * k
        t.pinta(t.linha(x, b, x, b - h, 1.6), "a8705a")
        for i in range(int(2 + 3 * k)):
            y = b - 8 - (h - 8) * i / (1 + 3 * k)
            for s in (0, math.pi):
                ax = x + math.cos(s) * 5
                t.pinta(t.linha(x, y + 2, ax, y, 0.7), "b0485a")
                for d in (-0.7, 0, 0.7):
                    _folha(t, ax, y, (0.45 if s == 0 else math.pi - 0.45) + d, 7.5, 1.5, vc if d == 0 else v)
        if e == 3:
            for s in (-1, 1):
                m = t.poli([(x, b - 3), (x + s * 9, b - 1), (x + s * 10, b + 1.5), (x + s * 2, b + 2)])
                t.volume(m, f, 0.3)
            t.pinta(t.elipse(x, b - 2, 2.4, 2), f)
    elif p == "abacaxi":
        for i in range(9):
            a = math.radians(12 + 156 * i / 8)
            _folha(t, x, b, a, 9 + 6 * k, 1.8, vc if i % 2 else v)
        if e >= 2:
            g = 1.0 if e == 3 else 0.66
            c = f if e == 3 else "a8b45a"
            m = t.elipse(x, b - 12 * g - 4, 5.4 * g, 7.4 * g)
            t.volume(m, c, 0.3)
            xi, yi = np.floor(t.X).astype(int), np.floor(t.Y).astype(int)
            t.pinta(m & ((xi + yi) % 4 == 0), tom(c, -0.3))
            t.pinta(m & ((xi - yi) % 4 == 0), tom(c, -0.18))
            for i in range(5):
                _folha(t, x, b - 12 * g - 10 * g, math.radians(40 + 25 * i), 8 * g, 1.4, vc if i % 2 else v)
    else:
        h = 12 + 16 * k
        t.pinta(t.linha(x, b, x, b - h, 1.6), v)
        for i in range(int(2 + 2 * k)):
            y = b - 4 - (h - 10) * i / (1 + 2 * k)
            _folha(t, x, y, 0.5 if i % 2 else math.pi - 0.5, 10, 3, vc if i % 2 else v)
        if e == 2:
            t.volume(t.elipse(x, b - h, 3.4, 3.8), v, 0.3)
            t.pinta(t.ret(x - 1, b - h - 3, 2, 2), f)
        elif e == 3:
            for i in range(12):
                a = math.tau * i / 12
                t.pinta(t.elipse(x + math.cos(a) * 6, b - h + math.sin(a) * 6, 2.5, 2.5), f if i % 2 else tom(f, 0.3))
            t.pinta(t.elipse(x, b - h, 4.6, 4.6), "8a5a3a")
            t.pinta(t.elipse(x - 0.8, b - h - 0.8, 2.6, 2.6), "5a3b34")
    t.contorno()
    return t.a


def regador():
    t = Tela(26, 22)
    c = "5fa8a0"
    t.pinta(t.linha(16, 14, 24, 6, 2.4), tom(c, -0.1))
    t.pinta(t.poli([(21, 3), (26, 8), (23, 10), (19, 6)]), tom(c, 0.2))
    t.pinta(np.abs(np.hypot((t.X - 7) / 1.0, (t.Y - 11) / 1.1) - 5.4) < 1, tom(c, -0.3))
    t.volume(t.ret(6, 8, 12, 12), c, 0.32)
    t.pinta(t.ret(5, 7, 14, 2), tom(c, 0.4))
    t.contorno()
    return t.a


def fuxico(n=14):
    """a moeda: florzinha de retalho com um botão no meio"""
    t = Tela(n, n)
    c = n / 2
    for i in range(8):
        a = math.tau * i / 8
        t.pinta(t.elipse(c + math.cos(a) * n * 0.3, c + math.sin(a) * n * 0.3, n * 0.17, n * 0.17), "ffb36b" if i % 2 else "ff9a5c")
    t.pinta(t.elipse(c, c, n * 0.34, n * 0.34), "ffa562")
    t.pinta(t.elipse(c, c, n * 0.17, n * 0.17), "7fe0b0")
    t.contorno("7a3a3a")
    return t.a


def tudo():
    d = {"peixe_" + k: f() for k, f in PEIXES.items()}
    d.update({"caju": caju(), "caju_ouro": caju(True), "espinho": espinho(), "cesta": cesta(), "copa": copa(), "boia": boia(), "regador": regador(), "fuxico": fuxico(), "canteiro": canteiro(False), "canteiro_molhado": canteiro(True)})
    for i, c in enumerate(("d9a066", "7fc0a8", "e58aa0", "f0b04f", "7fa6d9", "a88ad0", "e0705f")):
        d["bloco_%d" % i] = bloco(c)
    for p in ("coentro", "alface", "tomate", "milho", "macaxeira", "abacaxi", "girassol"):
        for e in range(4):
            d["planta_%s_%d" % (p, e)] = planta(p, e)
    return d


def gera(pasta, salva):
    d = tudo()
    larg, x, y, alto, onde = 512, 1, 1, 0, {}
    for n, a in sorted(d.items(), key=lambda i: -i[1].shape[0]):
        h, w = a.shape[:2]
        if x + w + 1 > larg:
            x, y, alto = 1, y + alto + 1, 0
        onde[n] = [x, y, w, h]
        x += w + 1
        alto = max(alto, h)
    folha = np.zeros((y + alto + 1, larg, 4), np.uint8)
    for n, (x, y, w, h) in onde.items():
        folha[y:y + h, x:x + w] = np.clip(d[n], 0, 255).round().astype(np.uint8)
    salva(os.path.join(pasta, "jogos.png"), folha)
    with open(os.path.join(pasta, "jogos.json"), "w", encoding="utf8", newline="\n") as f:
        json.dump(onde, f, separators=(",", ":"), sort_keys=True)
    return len(d)
