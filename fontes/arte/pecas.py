"""Peças do personagem montável. Cada pixel guarda QUAL cor usar (rampa) e QUÃO claro é (tom); o jogo pinta com as cores escolhidas.
Vista 'f' olha para a esquerda-baixo; vista 'c' (costas) olha para a direita-cima. O espelho faz os outros dois lados."""
import numpy as np

# rampas: 0 a 7, 13 e 16 são escolhidas pela pessoa; o resto é fixo
PELE, CABELO, ROUPA, DETALHE, CALCA, SAPATO, CHAPEU, ACESS, BRANCO, TINTA, ROSA, OURO, COURO, OLHO, VERM, VERDE, COSTAS = range(17)
FIXAS = {BRANCO: "#f5f1ea", TINTA: "#2c2440", ROSA: "#f08a92", OURO: "#edb84a", COURO: "#a8693f", VERM: "#d9534f", VERDE: "#5bb05a"}

T = 56           # tela de cada peça
C = T // 2       # âncora no meio
jj, ii = np.meshgrid(np.arange(T), np.arange(T), indexing="ij")
X, Y = ii - C + .5, jj - C + .5


class Peca:
    def __init__(self):
        self.r = np.zeros((T, T), int)
        self.s = np.zeros((T, T), float)
        self.a = np.zeros((T, T), bool)

    def poe(self, m, rampa, tom=2.0):
        self.r[m] = rampa
        self.s[m] = tom[m] if isinstance(tom, np.ndarray) else tom
        self.a |= m
        return self

    def tira(self, m):
        self.a &= ~m
        return self

    def ponto(self, pts, rampa, tom=2):
        for x, y in pts:
            self.r[y + C, x + C], self.s[y + C, x + C], self.a[y + C, x + C] = rampa, tom, True
        return self

    def por_cima(self, o):
        self.r[o.a], self.s[o.a] = o.r[o.a], o.s[o.a]
        self.a |= o.a
        return self


def desl(m, dx, dy):
    return np.roll(m, (dy, dx), (0, 1))


def miolo(m, n=1):
    for _ in range(n):
        m = m & desl(m, 1, 0) & desl(m, -1, 0) & desl(m, 0, 1) & desl(m, 0, -1)
    return m


def elipse(cx, cy, rx, ry, e=2.0):
    return np.abs((X - cx) / rx) ** e + np.abs((Y - cy) / ry) ** e <= 1


def poli(pts):
    """polígono cheio"""
    m = np.zeros((T, T), bool)
    n = len(pts)
    for i in range(n):
        (x0, y0), (x1, y1) = pts[i], pts[(i + 1) % n]
        if y0 == y1:
            continue
        cruza = ((Y > min(y0, y1)) & (Y <= max(y0, y1))) & (X < (Y - y0) * (x1 - x0) / (y1 - y0) + x0)
        m ^= cruza
    return m


def linha(p, q, g=.6):
    p, q = np.array(p, float), np.array(q, float)
    d = q - p
    t = np.clip(((X - p[0]) * d[0] + (Y - p[1]) * d[1]) / max((d * d).sum(), 1e-6), 0, 1)
    return np.hypot(X - p[0] - t * d[0], Y - p[1] - t * d[1]) <= g


def volume(m, base=2.0, borda=1.0, luz=True):
    """tom de uma peça de pano: contorno escuro, lado direito mais escuro, luz em cima à esquerda"""
    s = np.full((T, T), float(base))
    s[m & ~desl(m, -1, 0)] -= .6                      # vizinho da direita vazio
    d2 = m & ~desl(m, -2, 0)
    s[d2] -= .5
    if luz:
        s[m & miolo(m) & ~desl(m, 1, 1)] += 0
        dentro = miolo(m)
        s[dentro & ~desl(dentro, 0, 1)] += .9          # primeira linha de dentro, em cima
    s[m & ~miolo(m)] = base - borda
    s[m & ~desl(m, 0, -1)] = base - borda - .5         # base
    return np.clip(s, 0, 4)


# ================================================================== cabeça e rosto
CAB = elipse(0, 0, 10, 8.6, 2.7)


def cabeca(v):
    p = Peca()
    s = np.full((T, T), 2.0)
    s[X > 7.5] = 1.4
    s[(X > 3) & (Y > 5)] = 1.5
    s[CAB & ~miolo(CAB)] = 1.1
    s[CAB & ~desl(CAB, 0, -1)] = .7
    p.poe(CAB, PELE, s)
    # orelha do lado de quem olha
    ox = 6.5 if v == "f" else -7
    o = elipse(ox, 2.2, 1.9, 2.5)
    if v == "f":
        p.poe(o, PELE, np.where(o & ~miolo(o), .9, 1.6)).poe(elipse(ox - .1, 2.4, .9, 1.2), PELE, .8)
    return p


ORELHAS = {"elfo": True}
OLHOS = ["redondo", "grande", "puxado", "cilios", "sono", "ponto"]
BOCAS = ["sorriso", "aberta", "reta", "gatinho", "dente"]


def olhos(estilo, estado):
    p = Peca()
    ex = (-6, 1)          # canto esquerdo de cada olho (o rosto olha para a esquerda)
    if estado == "fechado":
        for x in ex:
            p.ponto([(x, 2), (x + 1, 3), (x + 2, 2)] if estilo != "sono" else [(x, 3), (x + 1, 3), (x + 2, 3)], TINTA, 1)
        return p
    if estado == "feliz":
        for x in ex:
            p.ponto([(x, 3), (x, 2), (x + 1, 1), (x + 2, 2), (x + 2, 3)], TINTA, 1)
        return p
    for k, x in enumerate(ex):
        if estilo == "ponto":
            p.ponto([(x + 1, 1), (x + 1, 2), (x, 1), (x, 2)], TINTA, 1)
        elif estilo == "grande":
            p.ponto([(x + i, j) for i in range(3) for j in range(0, 5)], TINTA, 1)
            p.ponto([(x + i, j) for i in range(3) for j in (3, 4)], OLHO, 2)
            p.ponto([(x + 1, 3)], OLHO, 1).ponto([(x, 0), (x, 1), (x + 1, 0)], BRANCO, 3).ponto([(x + 2, 4)], BRANCO, 2)
        elif estilo == "puxado":
            p.ponto([(x + i, 1) for i in range(3)], TINTA, 1).ponto([(x + 2, 0)] if k else [(x - 1, 0)], TINTA, 1)
            p.ponto([(x, 2), (x + 1, 2), (x, 3), (x + 1, 3)], OLHO, 1.4).ponto([(x, 2)], BRANCO, 3)
        elif estilo == "sono":
            p.ponto([(x + i, 1) for i in range(3)], PELE, .6).ponto([(x + i, 2) for i in range(3)], TINTA, 1)
            p.ponto([(x + i, 3) for i in range(2)], OLHO, 1.5)
        else:
            p.ponto([(x + i, j) for i in range(2) for j in range(0, 4)], TINTA, 1)
            p.ponto([(x + i, 3) for i in range(2)], OLHO, 2).ponto([(x, 0)], BRANCO, 3)
            if estilo == "cilios":
                p.ponto([(x + 2, 0), (x + 2, 3)] if k else [(x - 1, 0), (x + 2, 3)], TINTA, 1)
                p.ponto([(x - 1, 0), (x - 1, -1)] if not k else [(x + 2, -1)], TINTA, 1)
    return p


def sobrancelha(brava=False):
    return Peca().ponto([(-6, -2), (-5, -2), (-4, -2), (1, -2), (2, -2), (3, -2)], CABELO, 1)


def boca(estilo):
    p = Peca()
    if estilo == "sorriso":
        p.ponto([(-4, 5), (-3, 6), (-2, 6), (-1, 5)], TINTA, 1.5)
    elif estilo == "aberta":
        p.ponto([(-4, 5), (-3, 5), (-2, 5), (-1, 5), (-3, 6), (-2, 6)], TINTA, 1).ponto([(-3, 6), (-2, 6)], VERM, 2)
    elif estilo == "reta":
        p.ponto([(-4, 6), (-3, 6), (-2, 6)], TINTA, 1.5)
    elif estilo == "gatinho":
        p.ponto([(-5, 5), (-4, 6), (-3, 5), (-2, 6), (-1, 5)], TINTA, 1.5)
    elif estilo == "dente":
        p.ponto([(-4, 5), (-3, 5), (-2, 5), (-1, 5)], TINTA, 1.5).ponto([(-3, 6)], BRANCO, 3)
    elif estilo == "canta":
        p.ponto([(-4, 5), (-3, 5), (-2, 5), (-4, 6), (-3, 6), (-2, 6)], TINTA, .6).ponto([(-3, 6)], VERM, 2)
    return p


def extra_rosto(t):
    p = Peca()
    if t == "blush":
        p.ponto([(-8, 4), (-7, 4), (-8, 5), (-7, 5), (4, 4), (5, 4), (4, 5), (5, 5)], ROSA, 2.3)
    elif t == "sardas":
        p.ponto([(-8, 4), (-6, 5), (-7, 6), (3, 4), (5, 5), (4, 6)], PELE, .7)
    elif t == "pinta":
        p.ponto([(1, 6)], TINTA, 1)
    elif t == "band_aid":
        p.ponto([(3, 5), (4, 5), (5, 5), (6, 5)], BRANCO, 1.6).ponto([(4, 5)], ROSA, 2)
    return p


def barba(t):
    p = Peca()
    if t == "bigode":
        p.ponto([(-6, 5), (-5, 4), (-4, 4), (-3, 4), (-2, 4), (-1, 4), (0, 4), (1, 5)], CABELO, 1.3)
    elif t == "cavanhaque":
        p.ponto([(-4, 7), (-3, 7), (-2, 7), (-4, 8), (-3, 8), (-2, 8), (-3, 9)], CABELO, 1.5)
    elif t in ("barba", "barbao"):
        fundo = 11 if t == "barbao" else 8.8
        m = elipse(0, 1.5 if t == "barba" else 2.2, 9.7, fundo - (1.5 if t == "barba" else 2.2), 2.4) & (Y > 3.4 + np.where(np.abs(X + 2.5) < 5, 1 - np.abs(X + 2.5) * .15, -1.2)) & (X < 7)
        m &= ~(elipse(-2.5, 5.7, 2.4, 1.2))
        s = volume(m, 1.8, .8)
        s[m & (np.sin(X * 2.1 + Y) > .7)] -= .5
        p.poe(m, CABELO, s)
    elif t == "por_fazer":
        m = CAB & (Y > 4.3) & (X < 7) & ~elipse(-2.5, 5.5, 3, 1.4) & ((ii + jj) % 2 == 0)
        p.poe(m, CABELO, 2)
    return p


# ================================================================== cabelos
def fios(m, cx=0.0, cy=-6.0, k=9.0, base=2.0, brilho=True):
    """tom do cabelo: mechas saindo do alto da cabeça e uma faixa de brilho"""
    s = volume(m, base, .9, luz=False)
    ang = np.arctan2(Y - cy, X - cx)
    rr = np.hypot((X - cx) / 1.15, Y - cy)
    d = miolo(m)
    mecha = np.sin(ang * k + rr * .25)
    s[d & (mecha > .72)] -= .65
    if brilho:
        s[d & (rr > 3.6 + mecha * .8) & (rr < 6.2 + mecha * .8) & (X < 5) & (Y < 2)] += .95
        s[d & (rr > 4.2 + mecha * .8) & (rr < 5.4 + mecha * .8) & (X < 1) & (X > -8) & (Y < 1)] += .6
    return np.clip(s, 0, 4)


CAPA = elipse(.3, -1.2, 11, 9.8, 2.5)


def testa(franja, esq=-8.6, dir_=5.6, fim_esq=1.0, fim_dir=5.0):
    """cabelo da frente: a capa menos a abertura do rosto. franja: função x -> altura até onde o cabelo desce"""
    f = franja(X)
    m = CAPA & ((Y < f) | ((X > dir_) & (Y < fim_dir)) | ((X < esq) & (Y < fim_esq)))
    return m


def nuca(fim=7.0):
    return CAPA & (Y < fim - .03 * X ** 2)


def sombra_testa(p, m):
    """pixelzinho de sombra do cabelo no rosto"""
    b = desl(m, 0, 1) & ~m & CAB & (Y < 5) & (X < 7)
    q = Peca().poe(b, PELE, 1.1)
    return q.por_cima(p)


def bolotas(pts, ruido=0):
    m = np.zeros((T, T), bool)
    for x, y, r in pts:
        m |= elipse(x, y, r, r)
    return m


def tom_cacho(pts, base=2.0):
    s = np.full((T, T), float(base))
    for x, y, r in pts:
        d = np.hypot(X - x, Y - y)
        dentro = d <= r
        s[dentro] = base
        s[dentro & (d > r - 1.1) & (X + Y > x + y)] = base - 1.1
        s[dentro & (np.hypot(X - x + r * .35, Y - y + r * .4) < r * .42)] = base + 1.1
    return s


def cabelo(nome, v):
    """devolve (atrás do corpo, na cabeça) para a frente, ou (nada, na cabeça) para as costas"""
    tras, p = Peca(), Peca()
    f = v == "f"

    def pinta(m, **k):
        p.poe(m, CABELO, fios(m, **k))

    if nome == "careca":
        return tras, p
    if nome == "raspado":
        m = (elipse(.2, -.6, 10.3, 8.8, 2.6) & ((Y < -3.2 + .02 * (X + 2) ** 2) | ((X > 6.5) & (Y < 1.5)))) if f else elipse(0, -.4, 10.3, 8.8, 2.6) & (Y < 4)
        s = np.full((T, T), 1.8)
        s[(ii + jj) % 2 == 0] = 1.4
        s[m & ~miolo(m)] = 1.0
        p.poe(m, CABELO, s)
    elif nome == "curto":
        m = testa(lambda x: -2.6 + .55 * np.maximum(x + 1, 0) * .5 - np.maximum(-x - 3, 0) * .15 + (np.floor(x) % 4 == 0) * 1.0, fim_dir=2.5, fim_esq=.5) if f else nuca(5)
        m |= elipse(-1, -9.6, 7, 2.6)
        pinta(m, cx=2)
    elif nome == "topete":
        m = testa(lambda x: -4.2 + np.abs(x + 1) * .12, dir_=6.5, fim_dir=2, fim_esq=-1) if f else nuca(4.5)
        sx = 1 if f else -1
        m |= poli([(-9 * sx, -5), (-11 * sx, -10), (-8 * sx, -14.5), (-1 * sx, -15), (5 * sx, -12.5), (9 * sx, -8), (9 * sx, -5)])
        pinta(m, cx=6 * sx, cy=-3, k=7)
    elif nome == "baguncado":
        pts = [(-11, 1), (-13, -4), (-10.5, -4), (-12, -10), (-8, -9), (-7, -14), (-3, -11), (1, -15), (3, -11), (8, -13.5), (8, -9), (13, -8), (10.5, -4), (13, 0), (10, 1), (10.5, 5), (6.5, 3)]
        if f:
            pts += [(5.5, -2), (3, 1.2), (1.4, -2.4), (-1.5, 1), (-3.4, -2.4), (-6, .8), (-7.6, -2)]
        else:
            pts += [(6, 7), (3, 5), (0, 8), (-3, 5.4), (-6, 7.4), (-9, 5)]
        pinta(poli(pts), k=8)
    elif nome in ("chanel", "franja", "liso", "ondulado"):
        fr = {"chanel": lambda x: -1.2 + 0 * x, "franja": lambda x: -1.0 + (np.floor(x) % 3 == 0) * .9, "liso": lambda x: -5.5 + np.abs(x + 2) ** 1.35 * .42, "ondulado": lambda x: -4.5 + np.abs(x - 2) * .42}[nome]
        baixo = {"chanel": 8, "franja": 9, "liso": 21, "ondulado": 20}[nome]
        larg = {"chanel": 11.4, "franja": 11.2, "liso": 10.6, "ondulado": 12}[nome]
        onda = np.sin(Y * .9) * .9 if nome == "ondulado" else 0
        lado = (np.abs(X - .3 + onda) < larg - np.maximum(Y - 6, 0) * (.16 if nome != "chanel" else -.05)) & (Y > -3) & (Y < baixo - (.02 if nome != "chanel" else .01) * X ** 2)
        if f:
            tras.poe(lado | CAPA & (Y > -4), CABELO, np.clip(fios(lado | CAPA & (Y > -4), k=10, base=1.3, brilho=False), 0, 4))
            m = testa(fr, esq=-8.2, dir_=5.4, fim_esq=5, fim_dir=8)
            mech = ((X > 5.6) | (X < -8.4)) & lado & (Y > -2) & (Y < min(baixo, 14) - np.abs(X) * .1)
            pinta(m | mech, cx=1)
        else:
            pinta(CAPA | lado, cx=0, k=10)
    elif nome == "rabo":
        m = testa(lambda x: -4.6 + np.abs(x + 1.5) ** 1.3 * .34, fim_dir=2.5, fim_esq=1) if f else nuca(5.5)
        if f:
            r = poli([(6, -9), (12, -11), (17, -6), (17.5, 3), (14.5, 11), (13.5, 5), (12, -1), (8, -5)])
            tras.poe(r, CABELO, fios(r, cx=8, cy=-8, k=8))
            pinta(m, cx=7, cy=-6)
            p.poe(elipse(8.6, -7.6, 1.9, 2.1), ACESS, 2)
        else:
            pinta(m, cx=0, cy=-4)
            r = poli([(-4, -6), (4, -6), (5.5, 2), (4.5, 12), (1, 19), (-1.5, 13), (-5, 6), (-5, -1)])
            p.poe(r, CABELO, fios(r, cx=0, cy=-8, k=8)).poe((np.abs(X) < 3) & (np.abs(Y + 5) < 1.5), ACESS, 2)
    elif nome == "chiquinhas":
        m = testa(lambda x: -1.6 - np.abs(np.sin(x * .5)) * 2, fim_dir=2, fim_esq=1) if f else nuca(5.5)
        for sx in (-1, 1):
            r = poli([(9 * sx, -4), (14 * sx, -7), (17 * sx, -2), (16.5 * sx, 6), (13 * sx, 12), (11.5 * sx, 5), (10 * sx, 0)])
            (tras if f else p).poe(r, CABELO, fios(r, cx=10 * sx, cy=-6, k=7, base=1.9))
        pinta(m)
        for sx in (-1, 1):
            p.poe(elipse(10.4 * sx, -4, 1.7, 1.9), ACESS, 2)
    elif nome == "coque":
        m = testa(lambda x: -4.6 + np.abs(x + 1) ** 1.4 * .3, fim_dir=2.5, fim_esq=1) if f else nuca(6)
        b = elipse(1 if f else 0, -12, 5.2, 4.6)
        s = fios(b, cx=1, cy=-15, k=5)
        s[b & (np.abs(np.hypot(X - 1, Y + 12) - 2.6) < .5)] -= .7
        p.poe(b, CABELO, s)
        pinta(m, cx=1, cy=-9)
        p.poe((np.abs(X - (1 if f else 0)) < 3.6) & (np.abs(Y + 8.8) < .8), ACESS, 2)
    elif nome == "tranca":
        m = testa(lambda x: -4.8 + np.abs(x + 2) ** 1.3 * .36, fim_dir=5, fim_esq=2) if f else nuca(7)
        pinta(m)
        x0, sx = (8.4, 1) if f else (0, 1)
        for i in range(5):
            b = elipse(x0 + (i % 2) * 1.0 - .5, 6.4 + i * 3, 2.7 - i * .12, 2.3)
            p.poe(b, CABELO, volume(b, 2.2 - (i % 2) * .3, .9))
        p.poe(elipse(x0, 20.8, 1.7, 1.2), ACESS, 2).poe(elipse(x0, 22.9, 1.5, 1.7), CABELO, 1.6)
    elif nome == "cacheado":
        c = [(-9, -3, 3.4), (-7.5, -8, 3.8), (-2.5, -11, 4), (3.5, -10.5, 4), (8.5, -7, 3.8), (10.5, -1.5, 3.6), (9.5, 4, 3.3), (0, -7, 4), (5, -5, 3.4), (-5, -5.4, 3)]
        if f:
            pts = c + [(-9.8, 1.8, 2.4), (8.6, 8, 2.8)]
        else:
            pts = c + [(0, -1, 4.4), (-6, 0, 4), (6, 0, 4), (-9.5, 4, 3.3), (-3, 5, 4), (3.6, 5, 4), (8, 8, 3), (-7.6, 8, 3), (0, 9, 3.4)]
        p.poe(bolotas(pts), CABELO, tom_cacho(pts))
    elif nome == "black":
        R = 14.5
        ang = np.arctan2(Y + 4, X)
        m = np.hypot(X, (Y + 4) * 1.04) < R + .7 * np.sin(ang * 13)
        s = volume(m, 2, .9, luz=False)
        rng = np.random.default_rng(4)
        gr = rng.random((T, T))
        s[miolo(m) & (gr > .8)] -= .7
        s[miolo(m, 2) & (gr < .16)] += .8
        s[miolo(m, 2) & (np.hypot(X + 5, Y + 11) < 5) & (gr < .5)] += .7
        if f:
            tras.poe(m, CABELO, np.clip(s - .5, 0, 4))
            m2 = m & ((Y < -2.6 + .035 * (X + 1.5) ** 2) | (X > 7.4)) & (Y < 7)
            p.poe(m2, CABELO, s)
        else:
            p.poe(m, CABELO, s)
    elif nome == "moicano":
        base = (elipse(.2, -.6, 10.3, 8.8, 2.6) & ((Y < -3.4 + .02 * (X + 2) ** 2) | ((X > 6.5) & (Y < 1)))) if f else elipse(0, -.4, 10.3, 8.8, 2.6) & (Y < 4)
        s = np.full((T, T), 1.2)
        s[(ii + jj) % 2 == 0] = .9
        p.poe(base, CABELO, s)
        m = poli([(-7, -4), (-9.5, -9), (-6.5, -8.5), (-7, -14), (-3, -11.5), (-1, -17), (2, -12.5), (6, -15), (6.5, -10), (10, -9), (8.5, -4), (3, -6), (-2, -6.6)]) if f else poli([(-3.4, 6), (-4, -6), (-5, -12), (-2, -11.5), (0, -17), (2, -11.5), (5, -12), (4, -6), (3.4, 6), (0, 8)])
        pinta(m, cy=-2, k=8)
    elif nome == "dreads":
        m = testa(lambda x: -4.6 + np.abs(x + 1.5) ** 1.3 * .3, fim_dir=4, fim_esq=2) if f else nuca(6)
        xs = (-10.5, 7.4, 10) if f else (-10, -7, -4, -1, 2, 5, 8, 10.6)
        for i, x in enumerate(xs):
            for q in ([tras, p] if f and i != 1 else [p]):
                fim = 13 + (i * 5 % 4)
                g = (np.abs(X - x - np.sin(Y * .35 + i) * .7) < 1.5) & (Y > -2) & (Y < fim)
                s = np.where(np.floor(Y) % 3 == 0, 1.2, 2.2) - (X > x + .6) * .5
                q.poe(g, CABELO, s)
        pinta(m, k=11)
        p.poe((np.abs(X - xs[0]) < 1.6) & (np.abs(Y - 9) < 1), OURO, 2.4)
    elif nome == "surfista":
        m = testa(lambda x: -5 + np.abs(x - 1.5) ** 1.25 * .45, esq=-8, dir_=5.2, fim_esq=6.5, fim_dir=9) if f else CAPA | ((np.abs(X) < 11) & (Y > 0) & (Y < 10 + (np.floor(X) % 3 == 0) * 2))
        if f:
            t = (np.abs(X - .5) < 11) & (Y > 0) & (Y < 9.5 + (np.floor(X) % 3 == 0) * 2)
            tras.poe(t, CABELO, fios(t, base=1.3, brilho=False))
        pinta(m, cx=2)
    if f:
        p = sombra_testa(p, p.a & (p.r == CABELO))
    return tras, p


CABELOS = [("careca", "Careca"), ("raspado", "Raspado"), ("curto", "Curto"), ("topete", "Topete"), ("baguncado", "Bagunçado"), ("surfista", "Médio solto"), ("chanel", "Chanel"),
           ("franja", "Franjinha"), ("liso", "Longo liso"), ("ondulado", "Longo ondulado"), ("cacheado", "Cacheado"), ("black", "Black power"), ("dreads", "Dreads"),
           ("tranca", "Trança"), ("rabo", "Rabo de cavalo"), ("chiquinhas", "Maria-chiquinha"), ("coque", "Coque"), ("moicano", "Moicano")]


# ================================================================== chapéus e acessórios de cabeça. cobre = altura acima da qual o cabelo some
def chapeu(nome, v):
    p, tras = Peca(), Peca()
    f = v == "f"
    sx = -1 if f else 1          # lado para onde o rosto aponta
    if nome == "bone":
        m = elipse(0, -4.5, 11.2, 8.4, 2.4) & (Y < -3)
        s = volume(m)
        s[m & (np.abs(X - 2 * -sx) < .6)] -= .6
        p.poe(m, CHAPEU, s).poe(elipse(0, -12.6, 1.4, 1), CHAPEU, 1)
        if f:
            a = elipse(-7, -2.6, 8.6, 2.3) & (Y > -3.6)
            p.poe(a, CHAPEU, volume(a, 1.7)).poe(elipse(-4.5, -7.2, 2.4, 2.2), BRANCO, 2.4)
        else:
            a = elipse(8.6, -3.4, 4.5, 1.6)
            p.poe(a, CHAPEU, 1.2).poe((np.abs(X + 3) < 2.6) & (np.abs(Y + 4) < 1.6), CABELO, 1.4)
    elif nome == "bone_tras":
        m = elipse(0, -4.5, 11.2, 8.4, 2.4) & (Y < -3)
        p.poe(m, CHAPEU, volume(m))
        if f:
            a = elipse(10, -3, 4.6, 1.8)
            p.poe(a, CHAPEU, volume(a, 1.5)).poe(elipse(-4, -4.6, 2.8, 1.6) & (Y < -3), PELE, 1.6)
        else:
            a = elipse(-3, -2.4, 8, 2.4) & (Y > -3.6)
            p.poe(a, CHAPEU, volume(a, 1.7))
    elif nome == "gorro":
        m = elipse(0, -5, 11.3, 9.6, 2.3) & (Y < -3)
        s = volume(m)
        s[m & (np.floor(X) % 3 == 0)] -= .5
        p.poe(m, CHAPEU, s)
        d = (np.abs(X) < 11.6 - (Y < -4.9) * .6) & (Y > -6) & (Y < -1.6)
        t = volume(d, 2.3)
        t[d & (np.floor(X) % 2 == 0)] -= .5
        p.poe(d, DETALHE, t)
        b = elipse(0, -15.4, 3.2, 3)
        p.poe(b, DETALHE, tom_cacho([(0, -15.4, 3.2)], 2.2))
    elif nome == "couro":
        # chapéu de cangaceiro: a aba dobra para cima e vira uma meia-lua em pé, cheia de estrelas
        copa = elipse(0, -5, 10.6, 5, 2.6) & (Y < -2.4)
        p.poe(copa, COURO, volume(copa, 1.2))
        aba = elipse(0, -6.2, 13.4, 12.6, 2.2) & (Y < -4.2 - .030 * X ** 2)
        p.poe(aba, COURO, volume(aba, 2.1, .9))
        dentro = miolo(aba, 1) & ~miolo(aba, 2)
        p.poe(dentro & (np.floor(X + Y) % 2 == 0), OURO, 2.0)
        cx0 = -1 if f else 1
        for cx, cy, r in ((cx0, -11.5, 3.4), (cx0 - 6.6, -10.4, 2), (cx0 + 6.6, -10.4, 2)):
            est = (np.abs(X - cx) + np.abs(Y - cy) < r * .8) | (((np.abs(X - cx) < .8) | (np.abs(Y - cy) < .8)) & (np.hypot(X - cx, Y - cy) < r))
            p.poe(est, OURO, 2.8)
        p.poe(elipse(cx0, -11.5, .9, .9), VERM, 2)
        p.poe(copa & (Y > -4.4) & (np.floor(X) % 2 == 0), OURO, 2)
    elif nome == "palha":
        aba = elipse(0, -4, 15.5, 4.2)
        s = volume(aba, 2, .9)
        s[aba & ((ii + jj * 2) % 4 == 0)] -= .5
        p.poe(aba, CHAPEU, s)
        copa = elipse(0, -7, 8.6, 7, 2.6) & (Y < -4)
        s = volume(copa, 2.2, .8)
        s[copa & ((ii + jj * 2) % 4 == 0)] -= .5
        p.poe(copa, CHAPEU, s).poe(copa & (Y > -7.5), VERM, 2)
    elif nome == "coroa":
        m = poli([(-7, -7), (-8.5, -15), (-4.5, -11), (0, -16.5), (4.5, -11), (8.5, -15), (7, -7)])
        p.poe(m, OURO, volume(m, 2.3)).ponto([(0, -10), (-1, -10)], VERM, 2.4).ponto([(-5, -9), (4, -9)], VERDE, 2.6)
    elif nome == "gato":
        for s0 in (-1, 1):
            o = poli([(3.4 * s0, -8.6), (6.5 * s0, -16.5), (10.4 * s0, -6.4)])
            p.poe(o, CHAPEU, volume(o))
            if f:
                p.poe(poli([(5.2 * s0, -9), (6.8 * s0, -13.4), (8.8 * s0, -7.6)]), ROSA, 2.4)
        p.poe((np.abs(np.hypot(X, Y + 1) - 10.4) < .7) & (Y < -7.4), CHAPEU, 1.2)
    elif nome == "laco":
        x0 = 6 if f else -6
        a = poli([(x0, -9), (x0 - 6, -13), (x0 - 6, -5.6)]) | poli([(x0, -9), (x0 + 6, -13), (x0 + 6, -5.6)])
        p.poe(a, CHAPEU, volume(a)).poe(elipse(x0, -9.2, 1.8, 1.9), CHAPEU, 3)
    elif nome == "flor":
        x0 = 7 if f else -7
        for k in range(5):
            a = k / 5 * 2 * np.pi
            p.poe(elipse(x0 + np.cos(a) * 2.5, -6 + np.sin(a) * 2.5, 1.9, 1.9), CHAPEU, 2 + (k in (3, 4)) * .8)
        p.poe(elipse(x0, -6, 1.5, 1.5), OURO, 2.6)
    elif nome == "fones":
        arco = (np.abs(np.hypot(X * .98, Y + .6) - 11.6) < 1.1) & (Y < -1)
        p.poe(arco, CHAPEU, np.where(Y < -9, 2.8, 1.8))
        lados = ((8.6, 1.4, 2.8, 4), (-10.6, .8, 1.6, 3.2)) if f else ((-9.4, 1.4, 2.6, 4), (10, .8, 2, 3.4))
        for x, y, a, b in lados:
            c = elipse(x, y, a, b, 2.6)
            p.poe(c, CHAPEU, volume(c)).poe(elipse(x, y, a * .45, b * .45), ACESS, 2.6)
    elif nome == "bruxa":
        aba = elipse(0, -5, 15, 3.6)
        cone = poli([(-9, -5), (-5, -13), (0, -19), (5, -24), (10, -24.5), (6.5, -19), (7, -12), (9, -5)])
        p.poe(cone, CHAPEU, volume(cone)).poe(cone & (Y > -9) & (Y < -6), DETALHE, 2.2).poe(aba, CHAPEU, volume(aba, 1.8))
        p.poe((np.abs(X + 1) < 2) & (np.abs(Y + 7.5) < 1.6), OURO, 2.6)
    elif nome == "bandana":
        m = elipse(0, -4.5, 11, 7.6, 2.4) & (Y < -3 + .02 * X ** 2)
        s = volume(m)
        s[m & (((ii + jj) % 5 == 0) & ((ii - jj) % 5 == 0))] = 4
        p.poe(m, CHAPEU, s)
        x0 = 10 if f else -4
        a = poli([(x0, -4), (x0 + 6, -5), (x0 + 5, -1.5)]) | poli([(x0, -4), (x0 + 5, 2.5), (x0 + 1.5, 3)])
        p.poe(a, CHAPEU, volume(a, 1.8))
    elif nome == "chifres":
        for s0 in (-1, 1):
            o = poli([(4 * s0, -8), (7 * s0, -12), (7 * s0, -16.5), (11 * s0, -11), (8.6 * s0, -6.4)])
            p.poe(o, CHAPEU, volume(o, 2.2))
    return p


CHAPEUS = [("nenhum", "Nenhum", 0), ("bone", "Boné", -3), ("bone_tras", "Boné para trás", -3), ("gorro", "Gorro", -3), ("bandana", "Bandana", -3), ("couro", "Chapéu de couro", -4),
           ("palha", "Chapéu de palha", -4), ("bruxa", "Chapéu de bruxa", -5), ("fones", "Fone de ouvido", 0), ("coroa", "Coroa", 0), ("gato", "Orelhas de gato", 0), ("laco", "Laço", 0),
           ("flor", "Flor", 0), ("chifres", "Chifrinhos", 0)]


def oculos(nome):
    p = Peca()
    if nome == "redondo":
        for x in (-5, 2):
            d = np.hypot(X - x, Y - 2)
            p.poe((d < 3.6) & (d > 2.5), ACESS, 1.6)
        p.ponto([(-2, 1), (-1, 1), (5, 1), (6, 1)], ACESS, 1.4)
    elif nome == "quadrado":
        for x in (-5, 2):
            m = (np.abs(X - x) < 3.6) & (np.abs(Y - 2) < 3)
            p.poe(m & ~((np.abs(X - x) < 2.6) & (np.abs(Y - 2) < 2)), ACESS, 1.4)
        p.ponto([(-2, 1), (-1, 1), (5, 1), (6, 1)], ACESS, 1.2)
    elif nome == "escuro":
        for x in (-5, 2):
            m = (np.abs(X - x) < 3.5) & (Y > -1) & (Y < 4.4 - .1 * (X - x) ** 2)
            p.poe(m, TINTA, 1.4).poe(m & (np.abs(X - x + Y - 1.5) < 1), TINTA, 3.4)
        p.poe((np.abs(Y + .5) < .6) & (X > -9) & (X < 7), ACESS, 1.6)
    elif nome == "coracao":
        for x in (-5, 2):
            m = (np.hypot(X - x + 1.5, Y - .8) < 2) | (np.hypot(X - x - 1.5, Y - .8) < 2) | ((np.abs(X - x) + (Y - 1) < 3.6) & (Y > 0.8))
            p.poe(m, ACESS, volume(m, 2.4)).poe((np.hypot(X - x + 1.5, Y - .6) < .8), BRANCO, 3)
        p.ponto([(5, 0), (6, 0)], ACESS, 1.4)
    elif nome == "tapa_olho":
        m = elipse(2.4, 2, 2.9, 2.7)
        p.poe(linha((-9, -4), (8, 1), .7), TINTA, 1.4).poe(m, TINTA, volume(m, 1.8))
    elif nome == "mascara":
        m = CAB & (Y > 3.4) & (X < 6.6)
        p.poe(m, ACESS, volume(m, 2.4)).ponto([(6, 3), (7, 2)], ACESS, 1.4)
    return p


OCULOS = [("nenhum", "Nenhum"), ("redondo", "Redondo"), ("quadrado", "Quadrado"), ("escuro", "Escuro"), ("coracao", "Coração"), ("tapa_olho", "Tapa-olho"), ("mascara", "Máscara")]


# ================================================================== tronco: âncora no meio do pescoço, y para baixo
def tronco_forma(w, h=10.0, quadril=0.0):
    return poli([(-w * .40, -.5), (w * .40, -.5), (w * .5, 2), (w * .47 + quadril, h), (-w * .47 - quadril, h), (-w * .5, 2)])


# nome, rótulo, manga (0 nenhuma, .45 curta, 1 comprida), saia embutida
ROUPAS = [("camiseta", "Camiseta", .5, 0), ("listrada", "Camiseta listrada", .5, 0), ("regata", "Regata", 0, 0), ("raglan", "Raglan", .8, 0), ("moletom", "Moletom", 1, 0), ("xadrez", "Camisa xadrez", 1, 0),
          ("social", "Camisa e gravata", 1, 0), ("jaqueta", "Jaqueta", 1, 0), ("sueter", "Suéter", 1, 0), ("macacao", "Macacão", .5, 0), ("gibao", "Gibão de couro", 1, 0), ("vestido", "Vestido", .4, 9),
          ("vestido_longo", "Vestido longo", 0, 13), ("pijama", "Pijama", 1, 0)]


def roupa(nome, v, w):
    p = Peca()
    f = v == "f"
    m = tronco_forma(w)
    s = volume(m)
    x0 = -1.5 if f else 1.5        # linha do meio, deslocada para onde o corpo olha
    p.poe(m, ROUPA, s)
    gola = (np.hypot((X - x0) / 1.4, Y + .5) < 2)
    if nome == "camiseta" and f:
        p.poe(gola & m, PELE, 1.2).poe(m & (np.hypot(X - x0, Y - 5) < 1.7), DETALHE, 2.3)
    elif nome == "listrada":
        p.poe(m & (np.floor(Y) % 3 == 1), DETALHE, s)
    elif nome == "regata":
        al = m & (Y < 2.4) & (np.abs(X - x0) < 1.8)
        fora = m & (Y < 2) & (np.abs(X - x0 * .4) > w * .34)
        p.poe(al | fora, PELE, 1.6)
    elif nome == "raglan":
        p.poe(m & (np.abs(X) > w * .5 - 2.2 + np.maximum(Y - 1, 0) * .5), DETALHE, s)
    elif nome == "moletom":
        cap = elipse(0, 0, w * .48, 2.6)
        p.poe(cap, ROUPA, volume(cap, 1.7))
        if f:
            b = m & (np.abs(X - x0) < w * .3) & (Y > 5.5) & (Y < 8.6)
            p.poe(b, ROUPA, 1.4).poe(b & miolo(b), ROUPA, 1.9)
            p.ponto([(int(x0 - 1.5), 3), (int(x0 - 1.5), 4), (int(x0 + 1.5), 3), (int(x0 + 1.5), 4)], DETALHE, 3)
        p.poe(m & (Y > 8.8), ROUPA, 1.2)
    elif nome == "xadrez":
        a, b = np.floor(X) % 4 == 0, np.floor(Y) % 4 == 1
        p.poe(m & a, DETALHE, s - .5).poe(m & b, DETALHE, s).poe(m & a & b, DETALHE, 1)
        if f:
            p.poe(m & (np.abs(X - x0) < .6), BRANCO, 2).poe(gola & m, BRANCO, 2.5)
    elif nome == "social" and f:
        p.poe(gola & m, ROUPA, 3.2).poe(m & (np.abs(X - x0) < 1.1) & (Y > .5) & (Y < 7.5), DETALHE, 2).ponto([(int(x0 - .5), 1)], DETALHE, 1)
    elif nome == "jaqueta":
        if f:
            p.poe(m & (np.abs(X - x0) < 1.9 + Y * .08), DETALHE, s + .4)
            p.poe(m & (np.abs(np.abs(X - x0) - 2.6) < .6), ROUPA, .9)
            p.poe(m & (np.abs(X - x0 - 4.4) < 1) & (Y > 5) & (Y < 6.2), OURO, 2.4)
        p.poe(m & (Y > 8.6), ROUPA, 1)
    elif nome == "sueter":
        p.poe(m & (Y > 3) & (Y < 7) & ((np.floor(X) + np.floor(Y)) % 4 < 2) & (np.floor(Y) % 2 == 0), DETALHE, 2.4)
        p.poe(m & ((np.floor(Y) == 2) | (np.floor(Y) == 7)), DETALHE, 1.8)
        g = elipse(0, -.2, w * .34, 1.6)
        p.poe(g, ROUPA, volume(g, 2.2))
        p.poe(m & (Y > 8.8), ROUPA, 1.2)
    elif nome == "macacao":
        p.poe(m & (Y > 3) & (np.abs(X - x0) < w * .34), DETALHE, s).poe(m & (Y > 6), DETALHE, s)
        p.poe(m & (Y < 3.4) & (np.abs(np.abs(X - x0) - w * .28) < .9), DETALHE, 1.6)
        if f:
            p.ponto([(int(x0 - w * .28), 3), (int(x0 + w * .28), 3)], OURO, 2.6).poe(m & (np.abs(X - x0) < 1.6) & (np.abs(Y - 5.4) < 1.1), DETALHE, 1)
    elif nome == "gibao":
        p.poe(m, COURO, s)
        if f:
            p.poe(m & (np.abs(X - x0) < 1.3), ROUPA, 2)
            p.poe(linha((x0 - 5, 0), (x0 + 5.5, 8), .8) & m, OURO, np.where(np.floor(X) % 2 == 0, 1.2, 2.6))
        p.poe(linha((x0 + 5, 0), (x0 - 5.5, 8), .8) & m, OURO, np.where(np.floor(X) % 2 == 0, 1.2, 2.6))
        p.poe(m & (Y > 8.2), COURO, .8)
    elif nome == "vestido":
        p.poe(m & (Y > 7) & (Y < 8.6), DETALHE, 2)
        if f:
            p.poe(gola & m, PELE, 1.2)
    elif nome == "vestido_longo":
        p.poe(m & (Y < 1.8) & (np.abs(np.abs(X) - w * .25) > 1), PELE, 1.6)
        p.poe(m & (Y > 7) & (Y < 8.2), OURO, 2.2)
    elif nome == "pijama":
        p.poe(m & ((np.floor(X) + (np.floor(Y) // 3 % 2) * 2) % 4 == 0) & (np.floor(Y) % 3 == 1), DETALHE, 2.4)
        if f:
            p.poe(gola & m, ROUPA, 3.2).ponto([(int(x0 - .5), 3), (int(x0 - .5), 6)], BRANCO, 3)
    return p


def saia(w, comp, rampa, balanco, barra=True, pregas=False):
    """saia presa na cintura (y=0). balanco: -1, 0, 1 empurra a barra para os lados"""
    p = Peca()
    a = 3.0 if comp < 11 else 2.2
    m = poli([(-w * .45, -1), (w * .45, -1), (w * .5 + a + balanco * 1.4, comp), (-w * .5 - a + balanco * 1.4, comp)])
    s = volume(m, 2.0, .9)
    d = miolo(m)
    s[d & (np.abs(np.sin((X - balanco * Y * .12) * (1.5 if pregas else .8) / (1 + Y * .04))) < .3)] -= .7
    p.poe(m, rampa, s)
    if barra:
        p.poe(m & (Y > comp - 2.2) & (Y < comp - 1), DETALHE, 2.2)
    return p


def quadril(w, v):
    m = poli([(-w * .47, -1), (w * .47, -1), (w * .47, 3.4), (-w * .47, 3.4)])
    s = volume(m, 2, .7, luz=False)
    p = Peca().poe(m, CALCA, s)
    p.poe(m & (Y < 0), CALCA, 1)
    return p


BAIXOS = [("calca", "Calça", 1.0, None), ("jeans", "Calça dobrada", .82, None), ("bermuda", "Bermuda", .55, None), ("short", "Short", .3, None), ("saia", "Saia", .15, 7), ("saia_pregas", "Saia de pregas", .15, 6),
          ("saia_longa", "Saia longa", .15, 11)]
SAPATOS = [("descalco", "Descalço"), ("tenis", "Tênis"), ("bota", "Bota"), ("sandalia", "Sandália"), ("pantufa", "Pantufa")]


# ================================================================== pescoço e costas (âncora no pescoço)
def pescoco(nome, v, w):
    p = Peca()
    f = v == "f"
    if nome == "cachecol":
        m = elipse(0, .4, w * .54, 2.5)
        s = volume(m)
        s[m & (np.floor(X) % 3 == 0)] -= .6
        x = -5 if f else 5
        t = poli([(x - 1.6, 1), (x + 2, 1), (x + 2.2, 9), (x - 1.8, 9)])
        p.poe(t, ACESS, volume(t, 1.8)).poe(t & (Y > 7.6), BRANCO, 2.2).poe(m, ACESS, s)
    elif nome == "lenco":
        m = poli([(-w * .42, -.6), (w * .42, -.6), (-1.5 if f else 2, 5.2)]) if f else elipse(0, .4, w * .44, 1.7)
        p.poe(m, ACESS, volume(m))
    elif nome == "colar" and f:
        m = np.abs(np.hypot((X + 1.4) / 1.3, Y + 1) - 3.6) < .5
        p.poe(m & (Y > 0), OURO, 2.2).poe(elipse(-1.4, 3.6, 1.4, 1.5), ACESS, 2.6)
    elif nome == "gravata_b" and f:
        m = poli([(-1.5, 1), (-5, -1), (-5, 3)]) | poli([(-1.5, 1), (2, -1), (2, 3)])
        p.poe(m, ACESS, volume(m)).ponto([(-2, 0), (-2, 1)], ACESS, 1)
    return p


PESCOCOS = [("nenhum", "Nenhum"), ("cachecol", "Cachecol"), ("lenco", "Lenço"), ("colar", "Colar"), ("gravata_b", "Gravatinha")]


def costas(nome, v, w, balanco=0):
    """no 'f' fica atrás do corpo; no 'c' fica por cima"""
    p = Peca()
    f = v == "f"
    if nome == "mochila":
        m = elipse(3 if f else 0, 5, w * .5 + 1, 6.4, 3)
        p.poe(m, COSTAS, volume(m))
        if not f:
            b = elipse(0, 7, w * .33, 2.8, 3)
            p.poe(b, COSTAS, volume(b, 2.6)).ponto([(-1, 1), (0, 1)], OURO, 2.4)
    elif nome == "capa":
        a = 3 + balanco * 1.2
        m = poli([(-w * .42, -1), (w * .42, -1), (w * .5 + a, 17), (-w * .5 - 3 + balanco * 1.2, 17)])
        s = volume(m)
        s[miolo(m) & (np.abs(np.sin(X * .6)) < .25)] -= .7
        p.poe(m, COSTAS, s if not f else np.clip(s - .7, 0, 4))
    elif nome == "asas":
        for s0 in (-1, 1):
            m = elipse(s0 * (8.5 + balanco * .6), 2 - balanco, 5.5, 5) | elipse(s0 * (7.5 + balanco * .4), 8, 3.8, 3.8)
            s = volume(m, 2.6)
            p.poe(m, COSTAS, s).poe(miolo(m, 2) & (np.floor(Y + X * s0 * .4) % 3 == 0), COSTAS, 3.4)
    elif nome == "violao":
        a, b = (6, 9), (-5, -9)
        br = linha(a, b, 1.1)
        c = elipse(5, 7.5, 4.4, 4.4) | elipse(2.6, 3.6, 3.2, 3.2)
        p.poe(br, COURO, .8).poe(c, COURO, volume(c, 2.2)).poe(elipse(3.8, 5.4, 1.2, 1.2), TINTA, 1)
    return p


COSTAS_L = [("nenhum", "Nenhum"), ("mochila", "Mochila"), ("capa", "Capa"), ("asas", "Asas"), ("violao", "Violão")]


def adereco(nome):
    """coisas que ficam na mão. âncora na mão"""
    p = Peca()
    if nome == "livro":
        m = poli([(-6, -3), (0, -1.6), (6, -3), (6, 3), (0, 4.4), (-6, 3)])
        p.poe(m, VERM, volume(m, 1.8)).poe(poli([(-5, -4), (0, -2.4), (5, -4), (5, 1.8), (0, 3.2), (-5, 1.8)]), BRANCO, 2.4).poe((np.abs(X) < .6) & (Y > -3) & (Y < 3), BRANCO, 1)
    elif nome == "caneca":
        m = (np.abs(X) < 2.6) & (np.abs(Y) < 2.6)
        p.poe(m, BRANCO, volume(m, 2.6)).ponto([(3, -1), (3, 0)], BRANCO, 1.4)
    elif nome == "violao":
        br = linha((0, 0), (-12, -5), 1.1)
        c = elipse(4, 2, 4.8, 4.6) | elipse(-.6, .2, 3.6, 3.6)
        p.poe(br, COURO, .8).poe(linha((-11, -4.6), (-14, -6), 1.6), COURO, 1).poe(c, COURO, volume(c, 2.4)).poe(elipse(.8, .8, 1.5, 1.5), TINTA, .8)
        p.poe(linha((4, 2), (-11, -4.6), .4), BRANCO, 2)
    elif nome == "regador":
        m = elipse(0, 0, 3.4, 3)
        p.poe(linha((0, 0), (-7, -3), .9), CHAPEU, 1.2).poe(m, VERDE, volume(m, 2.2))
    elif nome == "colher":
        p.poe(linha((0, 0), (-4, 5), .7), COURO, 1.6).poe(elipse(-4.6, 5.6, 1.6, 1.6), COURO, 2.2)
    elif nome == "lanche":
        m = elipse(-1, -1, 3.2, 2.6)
        p.poe(m, OURO, volume(m, 2.4)).ponto([(-3, -1), (-2, -1), (-1, -1), (0, -1), (1, -1)], VERDE, 2)
    return p


def todas():
    """nome -> Peca"""
    q = {}
    for v in "fc":
        q[f"cabeca_{v}"] = cabeca(v)
        for n, _ in CABELOS:
            a, b = cabelo(n, v)
            q[f"cabtras_{n}_{v}"], q[f"cabelo_{n}_{v}"] = a, b
        for n, _, _ in CHAPEUS[1:]:
            q[f"chapeu_{n}_{v}"] = chapeu(n, v)
        for k, w in enumerate((11, 13, 15.4)):
            for r in ROUPAS:
                q[f"roupa_{r[0]}_{v}{k}"] = roupa(r[0], v, w)
            for n, _ in PESCOCOS[1:]:
                q[f"pescoco_{n}_{v}{k}"] = pescoco(n, v, w)
            for n, _ in COSTAS_L[1:]:
                for b in (-1, 0, 1):
                    q[f"costas_{n}_{v}{k}_{b + 1}"] = costas(n, v, w, b)
            q[f"quadril_{v}{k}"] = quadril(w, v)
    for k, w in enumerate((11, 13, 15.4)):
        for b in (-1, 0, 1):
            for n, comp, rampa, pr in (("saia", 7, CALCA, 0), ("saia_pregas", 6, CALCA, 1), ("saia_longa", 11, CALCA, 0), ("vestido", 8, ROUPA, 0), ("vestido_longo", 11, ROUPA, 0)):
                q[f"saia_{n}_{k}_{b + 1}"] = saia(w, comp, rampa, b, True, pr)
    for o in OLHOS:
        for e in ("aberto", "fechado", "feliz"):
            q[f"olhos_{o}_{e}"] = olhos(o, e)
    for b in BOCAS + ["canta"]:
        q[f"boca_{b}"] = boca(b)
    q["sobrancelha"] = sobrancelha()
    for t in ("blush", "sardas", "pinta", "band_aid"):
        q[f"rosto_{t}"] = extra_rosto(t)
    for t in ("bigode", "cavanhaque", "barba", "barbao", "por_fazer"):
        q[f"barba_{t}"] = barba(t)
    for n, _ in OCULOS[1:]:
        q[f"oculos_{n}"] = oculos(n)
    for n in ("livro", "caneca", "violao", "colher", "lanche"):
        q[f"mao_{n}"] = adereco(n)
    return q


CATALOGO = dict(
    cabelo=CABELOS, chapeu=[c[:2] for c in CHAPEUS], oculos=OCULOS, roupa=[r[:2] for r in ROUPAS], baixo=[b[:2] for b in BAIXOS], sapato=SAPATOS, pescoco=PESCOCOS, costas=COSTAS_L,
    olhos=[("redondo", "Redondos"), ("grande", "Grandes"), ("puxado", "Puxados"), ("cilios", "Com cílios"), ("sono", "Sonolentos"), ("ponto", "Pontinhos")],
    boca=[("sorriso", "Sorriso"), ("aberta", "Sorrisão"), ("reta", "Séria"), ("gatinho", "De gatinho"), ("dente", "Dentinho")],
    barba=[("nenhum", "Nenhuma"), ("por_fazer", "Por fazer"), ("bigode", "Bigode"), ("cavanhaque", "Cavanhaque"), ("barba", "Barba"), ("barbao", "Barbão")],
    rosto=[("nenhum", "Nada"), ("blush", "Bochecha rosada"), ("sardas", "Sardas"), ("pinta", "Pintinha"), ("band_aid", "Curativo")],
)
CORTE_CHAPEU = {c[0]: c[2] for c in CHAPEUS}
MANGAS = {r[0]: r[2] for r in ROUPAS}
SAIAS = {r[0]: r[3] for r in ROUPAS if r[3]}
PERNAS = {b[0]: b[2] for b in BAIXOS}
