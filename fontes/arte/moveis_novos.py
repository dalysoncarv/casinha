"""Peças que chegaram com a loja. Mesmo desenhista e mesmas cores de moveis.py, que não muda. A frente olha para +y."""
import numpy as np

from moveis import _quadro, _tapete, _varal, livros, neon, pes, veios
from vox import U, Modelo, mat

mat("dourado", "#f3b93f", ds=.3)
mat("douradol", "#f3b93f", liso=True, ds=.2)
mat("feltro", "#3f9a68")
mat("neve", "#f4f7ff", liso=True)
mat("pinho", "#2f7d52", liso=True)
mat("ipe", "#f7cf3c", liso=True)
mat("capim", "#a06a45", liso=True)
mat("capim2", "#87553a", liso=True)
mat("bolha", "#cfe9ff", vidro=True)
mat("lava1", "#ff6fae", brilho=1)
mat("lava2", "#ffb35a", brilho=1)
mat("noite", "#2a2766")
mat("noite2", "#4a3a94")
mat("estr", "#fff0b0", brilho=.7)
mat("couroc", "#b98256")
mat("vit1", "#ff7f8f", brilho=.55)
mat("vit2", "#ffd76a", brilho=.55)
mat("vit3", "#7fd6c0", brilho=.55)
mat("vit4", "#8fb4ff", brilho=.55)
mat("vit5", "#c79bff", brilho=.55)


# ------------------------------------------------------------------ sala e quarto
def cadeira_balanco():
    m = Modelo(2, 3, 30)
    for x in (2, 12):
        m.tubo((x, 1, 3.4), (x, 7, .9), 1, "made").tubo((x, 7, .9), (x, 16, .9), 1, "made").tubo((x, 16, .9), (x, 23, 3.4), 1, "made")
        m.tubo((x, 6, 1), (x, 6, 11), .9, "made").tubo((x, 17, 1), (x, 17, 17), .9, "made")
        m.tubo((x, 5, 17), (x, 18, 17), 1.1, "mad")
    m.redonda(2, 5, 10, 14, 18, 13, "tintal", 1.4)
    for x in (2, 5, 8, 11):
        m.tubo((x + 1, 5, 12), (x + 1, 2, 28), .8, "mad")
    m.tubo((2, 2, 28), (14, 2, 28), 1.4, "made")
    return m


def cristaleira():
    m = Modelo(4, 2, 46)
    m.caixa(0, 0, 0, 32, 13, 17, "tinta").caixa(1, 0, 17, 31, 11, 44, "tinta").caixa(0, 0, 44, 32, 13, 46, "tinta")
    for x in (2, 17):
        m.caixa(x, 12, 3, x + 13, 13, 14, "mad").caixa(x + 5 + (x < 9) * 4, 13, 8, x + 7 + (x < 9) * 4, 14, 10, "ouro")
    m.caixa(3, 2, 19, 29, 11, 42, None).caixa(3, 2, 19, 29, 3, 42, "creme").caixa(3, 2, 30, 29, 11, 31, "madc")
    for x, z, c in ((6, 19, "azul"), (13, 19, "branco"), (20, 19, "rosa"), (25, 19, "azul"), (7, 31, "branco"), (15, 31, "verm"), (23, 31, "branco")):
        m.cil(x, 7, 1.6, z, z + 4, c, 2.6)
    m.caixa(3, 10, 19, 29, 11, 42, "vidro").caixa(15, 10, 19, 17, 11, 42, "tinta")
    return m


def bau():
    m = Modelo(3, 2, 15)
    m.caixa(1, 1, 0, 23, 15, 9, "tinta")
    X, Y, Z = m.grade()
    m.pinta((X > 1) & (X < 23) & (Z >= 9) & ((Y - 8) ** 2 / 49 + (Z - 9) ** 2 / 30 < 1), "tinta")
    for x in (3, 19):
        m.pinta((m.v > 0) & (X > x) & (X < x + 2), "ouro")
    m.caixa(1, 14, 8, 23, 16, 10, "made").caixa(10, 15, 6, 14, 16, 11, "ouro").caixa(11, 15, 7, 13, 16, 9, "preto")
    return m


def sofa_canto():
    m = Modelo(6, 6, 21)
    m.redonda(1, 1, 3, 47, 21, 10, "tintal", 2).redonda(1, 1, 3, 21, 47, 10, "tintal", 2)
    m.redonda(0, 0, 3, 48, 7, 21, "tintal", 2.6).redonda(0, 0, 3, 7, 48, 21, "tintal", 2.6)
    m.redonda(43, 0, 3, 48, 21, 15, "tintal", 2).redonda(0, 43, 3, 21, 48, 15, "tintal", 2)
    for x in (8, 26):
        m.redonda(x, 7, 9, x + 17, 21, 12.5, "tintal", 1.6)
    m.redonda(7, 26, 9, 21, 43, 12.5, "tintal", 1.6)
    m.redonda(9, 7, 12, 18, 11, 19, "brancol", 1.8).redonda(34, 7, 12, 42, 11, 19, "amar", 1.6).redonda(7, 33, 12, 11, 41, 19, "rosa", 1.6)
    pes(m, 2, 2, 46, 20, 3)
    pes(m, 2, 26, 20, 46, 3)
    return m


def beliche():
    m = Modelo(3, 6, 50)
    W, D = m.W, m.D
    for x in (0, W - 3):
        for y in (0, D - 3):
            m.caixa(x, y, 0, x + 3, y + 3, 46 if y == 0 else 40, "mad")
    for z in (6, 30):
        m.caixa(1, 1, z - 3, W - 1, D - 1, z, "mad").caixa(0, 0, z, W, 2, z + 9, "mad").caixa(0, D - 2, z - 2, W, D, z + 4, "mad")
        m.redonda(1, 2, z - 1, W - 1, D - 2, z + 4, "brancol", 1.6).redonda(.5, 16, z - 1, W - .5, D - 2, z + 5.4, "tintal", 2)
        m.redonda(4, 4, z + 3, W - 4, 12, z + 7.4, "brancol", 2)
    m.caixa(W - 1, 14, 34, W, D - 14, 36, "madc")
    for z in range(5, 32, 6):
        m.caixa(W - 1, D - 13, z, W, D - 4, z + 2, "madc")
    m.caixa(W - 1, D - 14, 0, W, D - 12, 36, "madc").caixa(W - 1, D - 4, 0, W, D - 2, 36, "madc")
    return m


def cama_dossel():
    m = Modelo(5, 6, 54)
    W, D = m.W, m.D
    m.caixa(1, 1, 3, W - 1, D - 1, 7, "madc")
    for x in (0, W - 3):
        for y in (0, D - 3):
            m.caixa(x, y, 0, x + 3, y + 3, 50, "madc").esf(x + 1.5, y + 1.5, 51.5, 2, "douradol")
    m.caixa(0, 0, 0, W, 3, 24, "madc").caixa(3, 3, 10, W - 3, 4, 22, "tinta")
    m.redonda(1, 2, 6, W - 1, D - 2, 12, "brancol", 2).redonda(.5, 17, 6, W - .5, D - 2, 14.5, "tintal", 2.6).redonda(.5, 14, 11, W - .5, 20, 15.4, "brancol", 1.6)
    for x in (3, 21):
        m.redonda(x, 4, 11, x + 16, 13, 16.5, "brancol", 2.4)
    for a in (0, W - 2):
        m.caixa(a, 0, 47, a + 2, D, 49, "madc")
    for b in (0, D - 2):
        m.caixa(0, b, 47, W, b + 2, 49, "madc")
    X, Y, Z = m.grade()
    franja = 44 + 1.6 * np.sin(X * .8) + 1.6 * np.sin(Y * .8)
    m.pinta((m.v == 0) & (Z > franja) & (Z < 48) & ((Y < 1) | (Y > D - 1) | (X < 1) | (X > W - 1)), "tinta")
    pano = (np.hypot(X - 3, Y - 3) < 4.6 + (Z - 24) * .05) | (np.hypot(X - W + 3, Y - 3) < 4.6 + (Z - 24) * .05)
    m.pinta((m.v == 0) & pano & (Z > 4) & (Z < 47) & (np.floor(X + Y) % 3 > 0), "tinta")
    return m


# ------------------------------------------------------------------ cozinha e música
def fogao_lenha(n=4):
    q = []
    for f in range(n):
        m = Modelo(4, 3, 40)
        m.caixa(1, 1, 0, 31, 22, 16, "barro2").caixa(0, 0, 16, 32, 23, 18, "tijolo").caixa(3, 1, 18, 12, 9, 40, "barro2")
        X, Y, Z = m.grade()
        m.troca("barro2", "barro", (np.sin(X * .5) + np.sin(Z * .7 + Y * .4) > .7))
        m.caixa(16, 14, 2, 27, 22, 12, None).caixa(16, 13, 2, 27, 14, 12, "preto")
        t = f / n * 2 * np.pi
        meio = (Y > 14) & (Y < 18) & (X > 16) & (X < 27) & (Z > 3)
        alt = 4.5 + 1.6 * np.sin(X * 1.1 + t) + 1.2 * np.sin(X * 2 - t * 2)
        m.pinta(meio & (Z < 3 + alt + 1), "fogo3").pinta(meio & (Z < 2.6 + alt * .7), "fogo2").pinta(meio & (Z < 2.6 + alt * .4), "fogo1")
        m.tubo((17, 21, 2.6), (26, 16, 3), 1.2, "made").tubo((26, 21, 2.6), (17, 17, 3), 1.2, "mad")
        m.caixa(3, 13, 2, 12, 22, 9, None).caixa(3, 13, 2, 12, 14, 9, "made2")
        for k in range(3):
            m.tubo((4 + k * 3, 13, 3.4), (4 + k * 3, 22, 3.4), 1.3, "mad" if k % 2 else "madc")
        m.cil(17, 8, 4.4, 18, 25, "preto", 4.8).cil(17, 8, 4, 24, 25, "creme").cil(26, 9, 3.6, 18, 22, "prata").cil(26, 9, 3.8, 22, 23, "cinza").esf(26, 9, 23.5, 1, "preto")
        q.append(m)
    return q


def sanfona():
    m = Modelo(2, 2, 26)
    for x, y in ((3, 3), (13, 3), (3, 13), (13, 13)):
        m.tubo((x, y, 0), (8 + (x - 8) * .7, 8 + (y - 8) * .7, 9), .9, "made")
    m.cil(8, 8, 6, 8, 10, "mad")
    m.caixa(1, 5, 10, 5, 13, 24, "tinta").caixa(11, 5, 10, 15, 13, 24, "tinta")
    X, Y, Z = m.grade()
    m.pinta((X > 5) & (X < 11) & (Y > 5.6 + (np.floor(X) % 2) * .9) & (Y < 12.4 - (np.floor(X) % 2) * .9) & (Z > 11) & (Z < 23), "preto2")
    m.troca("preto2", "ouro", (np.floor(X) % 2 == 0) & ((Z > 22) | (Z < 12)))
    m.caixa(1, 13, 12, 2, 14, 22, "branco").caixa(2, 13, 12, 3, 14, 22, "preto")
    for z in (12, 14, 16, 18, 20):
        m.caixa(12, 13, z, 13, 14, z + 1, "branco").caixa(14, 13, z, 15, 14, z + 1, "branco")
    m.caixa(1, 12, 23, 5, 13, 24, "ouro").caixa(11, 12, 23, 15, 13, 24, "ouro")
    return m


def bateria():
    m = Modelo(5, 4, 32)
    X, Y, Z = m.grade()
    bumbo = (np.hypot(X - 20, Z - 9.4) < 9) & (Y > 14) & (Y < 26)
    m.pinta(bumbo, "tinta").pinta(bumbo & (Y > 25) & (np.hypot(X - 20, Z - 9.4) < 7.8), "brancol").pinta(bumbo & (Y > 25) & (np.abs(X - 20) + np.abs(Z - 9.4) < 4), "tinta")
    m.pinta(bumbo & (Y > 25) & (np.hypot(X - 20, Z - 9.4) > 7.8), "prata")
    for cx, cy, z0, z1, r in ((14, 14, 19, 25, 4.6), (26, 14, 19, 25, 4.6), (33, 20, 6, 17, 6), (6, 18, 12, 16, 5.4)):
        m.cil(cx, cy, r, z0, z1, "tinta").cil(cx, cy, r, z1 - 1, z1, "brancol")
        m.pinta((np.hypot(X - cx, Y - cy) < r) & (np.hypot(X - cx, Y - cy) > r - 1) & (Z > z1 - 1) & (Z < z1), "prata")
    m.tubo((6, 18, 0), (6, 18, 12), .8, "prata").tubo((14, 14, 17), (20, 18, 12), .8, "prata").tubo((26, 14, 17), (20, 18, 12), .8, "prata")
    for x, y in ((30, 16), (36, 16), (33, 26)):
        m.tubo((x, y, 0), (x, y, 8), .7, "prata")
    for x, y, z, r in ((3, 8, 27, 4.6), (36, 9, 29, 5.4)):
        m.tubo((x, y, 0), (x, y, z), .7, "prata").cil(x, y, r, z, z + 1, "ouro").cil(x, y, 1, z + 1, z + 2, "ouro")
    m.cil(20, 5, 4, 9, 12, "preto").tubo((20, 5, 0), (20, 5, 9), 1, "prata").cil(20, 5, 3.4, 0, 1, "prata")
    return m


def jukebox(n=4):
    q = []
    for f in range(n):
        m = Modelo(3, 2, 42)
        X, Y, Z = m.grade()
        forma = (X > 1) & (X < 23) & (Y > 1) & (Y < 13) & ((Z < 30) | (np.hypot(X - 12, (Z - 30) * 1.0) < 11))
        m.pinta(forma, "tinta")
        r = np.maximum(np.abs(X - 12), np.where(Z > 30, np.hypot(X - 12, Z - 30), 0))
        frente = forma & (Y > 12)
        cor = ["led2", "led4", "led1", "led3", "led5"]
        arco = frente & (r > 8.2) & (r < 10) & (Z > 4)
        for k, c in enumerate(cor):
            m.pinta(arco & ((np.floor(Z / 4) + np.where(X < 12, 0, 2) + f) % 5 == k), c)
        vid = frente & (r < 7.4) & (Z > 21)
        m.pinta(vid, "cod0").pinta(vid & (np.hypot(X - 12, Z - 29) < 5), "preto").pinta(vid & (np.hypot(X - 12, Z - 29) < 1.8), ["led2", "led4"][f % 2])
        a = f / n * 2 * np.pi
        m.pinta(vid & (np.hypot(X - 12 - 3.4 * np.cos(a), Z - 29 - 3.4 * np.sin(a)) < .9), "cinza")
        m.pinta(frente & (r < 7.4) & (Z > 17) & (Z < 20), "creme").pinta(frente & (r < 7) & (Z > 17.9) & (Z < 19) & (np.floor(X) % 3 == 0), "verm")
        m.pinta(frente & (r < 7.4) & (Z > 4) & (Z < 16) & (np.floor(X + Z) % 3 == 0), "ouro")
        m.caixa(0, 0, 0, 24, 14, 3, "preto2")
        q.append(m)
    return q


# ------------------------------------------------------------------ diversão
def sinuca():
    m = Modelo(7, 4, 18)
    pes(m, 3, 3, 53, 29, 10, "made", 5)
    m.caixa(1, 1, 9, 55, 31, 14, "tinta").caixa(0, 0, 14, 56, 32, 17, "tinta").caixa(4, 4, 15, 52, 28, 17, None).caixa(4, 4, 14, 52, 28, 15, "feltro")
    X, Y, Z = m.grade()
    for x in (4.5, 28, 51.5):
        for y in (4.5, 27.5):
            m.pinta((np.hypot(X - x, Y - y) < 2.6) & (Z > 14), "preto")
    for x, y, c in ((14, 16, "branco"), (36, 16, "verm"), (39, 14, "amar"), (39, 18, "azul"), (42, 12, "roxo"), (42, 16, "preto"), (42, 20, "laranja"), (22, 9, "verde")):
        m.esf(x, y, 16, 1.25, c)
    m.tubo((8, 29.5, 17.6), (34, 24, 17.8), .6, "madc")
    return m


def pebolim():
    m = Modelo(5, 4, 22)
    for x in (4, 34):
        for y in (7, 23):
            m.caixa(x, y, 0, x + 3, y + 3, 11, "made")
    m.caixa(2, 5, 10, 39, 28, 18, "tinta").caixa(4, 7, 13, 37, 26, 18, None).caixa(4, 7, 12, 37, 26, 13, "feltro")
    X, Y, Z = m.grade()
    m.pinta((Z > 12) & (Z < 13) & (np.abs(X - 20.5) < .6) & (Y > 7) & (Y < 26), "branco")
    for k, x in enumerate((8, 13, 18, 23, 28, 33)):
        m.tubo((x, 1, 17), (x, 31, 17), .6, "prata").caixa(x - 1, 29 if k % 2 else 0, 16, x + 1, 32 if k % 2 else 3, 18, "preto")
        for y in ((12, 21) if k % 2 else (10, 16.5, 23)):
            m.caixa(x - 1, y - 1, 13.6, x + 1, y + 1, 19, "verm" if k in (0, 2, 4) else "azul").caixa(x - .6, y - .6, 19, x + .6, y + .6, 20, "madc")
    m.esf(20, 15, 13.6, 1, "branco")
    return m


def telescopio():
    m = Modelo(2, 2, 40)
    for a in (.3, 2.4, 4.5):
        m.tubo((8 + np.cos(a) * 6.4, 8 + np.sin(a) * 6.4, 0), (8, 8, 22), .9, "mad")
    m.cil(8, 8, 2, 20, 23, "ouro")
    m.tubo((8, 2, 19), (8, 13, 34), 2, "tinta").tubo((8, 12, 32.6), (8, 13.4, 34.6), 2.7, "ouro").tubo((8, 6, 24.4), (8, 7, 25.8), 2.5, "ouro").tubo((8, 1, 16.6), (8, 2, 19), 1.2, "preto")
    m.tubo((10.6, 4, 24), (10.6, 8, 29.4), .8, "preto")
    return m


def cachorro(n=4):
    q = []
    for f in range(n):
        m = Modelo(3, 3, 16)
        m.redonda(1, 1, 0, 23, 23, 5, "verm", 2).redonda(4, 4, 3, 20, 20, 6, "creme", 1.2)
        inc = [0, .4, .7, .4][f]
        m.esf(10.5, 11, 7, 7.4, "pelo", 6.2, 4.4 + inc)
        m.esf(17, 15.5, 7, 4, "pelo", 3.8, 3.6).esf(19.6, 18, 6, 2.2, "brancol", 2.2, 1.7)
        m.esf(14, 18.4, 7.4, 1.6, "peloe", 1.4, 3).esf(20, 12.6, 7.4, 1.4, "peloe", 1.6, 3)
        m.caixa(20, 19, 6, 22, 20, 8, "preto")
        m.caixa(16, 19, 8, 17, 20, 9, "preto").caixa(20, 15, 8, 21, 16, 9, "preto")
        m.tubo((4, 10, 7), (3, 15, 6 + inc * 2), 1.3, "peloe")
        m.tubo((13, 19, 4.6), (17, 21, 4.6), 1.3, "brancol")
        q.append(m)
    return q


def papagaio(n=2):
    q = []
    for f in range(n):
        m = Modelo(2, 2, 42)
        m.cil(8, 8, 5, 0, 2, "made").cil(8, 8, 1, 2, 26, "mad").tubo((1, 8, 26), (15, 8, 26), 1, "madc").cil(2.5, 8, 2, 24, 28, "prata").cil(13.6, 8, 2, 24, 28, "prata")
        k = f * .8
        m.esf(8, 8, 32, 3.4, "tintal", 3.2, 5).esf(8, 8.6 + k, 38, 2.9, "tintal", 2.8, 2.7)
        m.tubo((8, 5.6, 29), (8, 3.4, 20), 1.5, "azul").esf(4.9, 8, 32, 1.2, "azul", 2.4, 3.8).esf(11.1, 8, 32, 1.2, "amar", 2.4, 3.8)
        m.caixa(7, 11 + f, 36, 9, 13 + f, 39, "amar").caixa(7, 12 + f, 35, 9, 13 + f, 36, "laranja")
        m.caixa(5, 9, 38, 6, 10, 40, "branco").caixa(10, 10, 38, 11, 11, 40, "preto").caixa(6, 11 + f, 39, 7, 12 + f, 40, "preto")
        q.append(m)
    return q


def capivara(n=4):
    q = []
    for f in range(n):
        m = Modelo(3, 4, 27)
        inc = [0, .3, .5, .3][f]
        m.esf(12, 13, 9.5, 8.4, "capim", 11, 7.4 + inc)
        for x, y in ((6.5, 7), (17.5, 7), (7, 21), (17, 21)):
            m.cil(x, y, 2.4, 0, 6, "capim2")
        m.esf(12, 22.5, 15, 6, "capim", 6.4, 5.4).redonda(7.4, 23, 10.4, 16.6, 31, 17.6, "capim", 2.6).redonda(8.4, 29, 11, 15.6, 32, 16, "capim2", 1.6)
        for x in (7.6, 16.4):
            m.esf(x, 18.6, 20.6, 1.6, "capim2", 1.4, 1.9)
        m.caixa(6, 24, 16, 7, 26, 17, "preto").caixa(17, 24, 16, 18, 26, 17, "preto").caixa(9, 31, 14, 10, 32, 15, "preto").caixa(14, 31, 14, 15, 32, 15, "preto")
        m.esf(12, 21, 21.6 + inc, 2.4, "laranja", 2.4, 2.2).caixa(11.4, 20.4, 23 + inc, 12.6, 21.6, 25 + inc, "folhae").esf(13.4, 21, 24.6 + inc, 1.2, "folha", .9, .6)
        q.append(m)
    return q


def cavalinho(n=6):
    q = []
    for f in range(n):
        m = Modelo(4, 4, 62)
        X, Y, Z = m.grade()
        a = f / n * 2 * np.pi
        z = 3.4 * np.sin(a)
        m.cil(16, 16, 15, 0, 3, "tinta").cil(16, 16, 13, 3, 4, "dourado").cil(16, 16, 12, 3, 4, "creme").cil(16, 16, .9, 3, 50, "dourado")
        m.esf(16, 16, 23 + z, 3.8, "brancol", 8, 4.6)
        m.tubo((16, 21, 25 + z), (16, 25, 32 + z), 2.5, "brancol").esf(16, 27, 33 + z, 2.2, "brancol", 3.8, 2.4)
        for x in (14.6, 17.4):
            m.caixa(x - .5, 24, 34 + z, x + .5, 25, 37 + z, "brancol")
            m.caixa(14 if x < 16 else 17, 27, 33 + z, 15 if x < 16 else 18, 28, 34 + z, "preto")
        m.tubo((16, 20, 28 + z), (16, 23.4, 35 + z), 1.5, "rosa").tubo((16, 8, 25 + z), (16, 5, 18 + z), 1.6, "rosa")
        for x, y, d in ((14, 21, 3), (18, 21, 1), (14, 11, -3), (18, 11, -1)):
            m.tubo((x, y, 20 + z), (x, y + d, 13.6 + z), 1.2, "brancol").caixa(x - 1, y + d - 1, 12 + z, x + 1, y + d + 1, 14 + z, "dourado")
        m.redonda(11.6, 13, 24.4 + z, 20.4, 19, 28.6 + z, "verm", 1.4).caixa(12, 13, 26 + z, 20, 14, 28 + z, "dourado")
        r = np.hypot(X - 16, Y - 16)
        teto = (Z > 46) & (r < 15.6 * (1 - (Z - 46) / 15) + .4) & (Z < 60)
        m.pinta(teto, "tinta")
        ang = np.floor((np.arctan2(Y - 16, X - 16) / (2 * np.pi) * 12 + 12)) % 2
        m.troca("tinta", "creme", teto & (ang == 0))
        borda = (Z > 43) & (Z < 47) & (r < 15.8) & (r > 13.8)
        m.pinta(borda, "dourado")
        for k in range(12):
            b = k / 12 * 2 * np.pi
            m.pinta((np.hypot(X - 16 - np.cos(b) * 15, Y - 16 - np.sin(b) * 15) < 1.3) & (np.abs(Z - 45) < 1.2), ["led4", "led2"][(k + f) % 2])
        m.esf(16, 16, 60, 1.6, "douradol")
        q.append(m)
    return q


# ------------------------------------------------------------------ miudezas
def radio():
    m = Modelo(2, 1, 14)
    m.caixa(1, 1, 0, 15, 7, 9, "tinta").caixa(2, 6, 2, 8, 7, 8, "creme")
    X, Y, Z = m.grade()
    m.troca("creme", "made", (np.floor(Z) % 2 == 0))
    m.caixa(9, 6, 5, 14, 7, 8, "luzq").caixa(11, 6, 5, 12, 7, 8, "verm").caixa(9, 6, 2, 11, 7, 4, "ouro").caixa(12, 6, 2, 14, 7, 4, "ouro")
    m.tubo((13, 3, 9), (15, 3, 13.4), .5, "prata")
    return m


def bolo():
    m = Modelo(1, 1, 13)
    m.cil(4, 4, 1, 0, 2, "prata").cil(4, 4, 3.9, 2, 3, "prata").cil(4, 4, 3.3, 3, 7, "tinta").cil(4, 4, 3.4, 7, 8, "brancol")
    X, Y, Z = m.grade()
    m.troca("tinta", "brancol", (Z > 5.6) & (np.sin(np.arctan2(Y - 4, X - 4) * 6) > .1))
    m.caixa(3.5, 3.5, 8, 4.5, 4.5, 10, "azul").caixa(3.5, 3.5, 10, 4.5, 4.5, 11, "fogo1")
    for a in range(5):
        m.esf(4 + np.cos(a * 1.257) * 2.5, 4 + np.sin(a * 1.257) * 2.5, 8.3, .8, "verm")
    return m


def cuscuz():
    m = Modelo(1, 1, 8)
    m.cil(4, 4, 3.9, 0, 1, "branco").cil(4, 4, 2.9, 1, 5, "amar", 2.2).cil(4, 4, 1.6, 5, 6, "creme").esf(5.4, 5.6, 1.6, 1, "verde")
    return m


def porquinho():
    m = Modelo(1, 1, 11)
    m.esf(4, 3.8, 5, 3.4, "tintal", 3.7, 3.2)
    for x, y in ((2, 2), (6, 2), (2, 6), (6, 6)):
        m.caixa(x - 1, y - 1, 0, x + 1, y + 1, 3, "tintal")
    m.caixa(2.5, 7, 4, 5.5, 8, 6, "nariz").caixa(3, 7.4, 4.4, 3.6, 8, 5, "made").caixa(1, 5, 7, 2.4, 6, 9, "tintal").caixa(5.6, 5, 7, 7, 6, 9, "tintal")
    m.caixa(2, 6, 6, 3, 7, 7, "preto").caixa(5, 6, 6, 6, 7, 7, "preto").caixa(3, 3, 8, 5, 4, 10, "dourado")
    return m


def globo_neve(n=4):
    q = []
    for f in range(n):
        m = Modelo(1, 1, 13)
        m.cil(4, 4, 3.6, 0, 3, "tinta", 3).cil(4, 4, 2.9, 3, 4, "neve").caixa(3, 3, 4, 5, 5, 6, "creme").caixa(2.6, 2.6, 6, 5.4, 5.4, 7, "verm").caixa(3, 3, 7, 5, 5, 8, "verm")
        r = np.random.default_rng(3)
        for _ in range(9):
            a, b, c = r.uniform(1.6, 6.4), r.uniform(1.6, 6.4), r.uniform(0, 6)
            z = 5 + (c - f * 1.5) % 6
            if (a - 4) ** 2 + (b - 4) ** 2 + (z - 7.4) ** 2 < 11:
                m.caixa(a, b, z, a + 1, b + 1, z + 1, "branco")
        X, Y, Z = m.grade()
        d = (X - 4) ** 2 + (Y - 4) ** 2 + (Z - 7.4) ** 2
        m.pinta((m.v == 0) & (d < 15.5) & (d > 9) & (Z > 3), "bolha")
        q.append(m)
    return q


def lampada_lava(n=6):
    q = []
    for f in range(n):
        m = Modelo(1, 1, 18)
        m.cil(4, 4, 3.2, 0, 4, "tinta", 2.2).cil(4, 4, 2.2, 4, 15, "lava2", 1.5).cil(4, 4, 1.8, 15, 17, "tinta", 1.2)
        for k, r in ((0, 1.7), (.4, 1.3), (.72, 1.5)):
            p = (k + f / n) % 1
            m.esf(4 + np.sin(p * 9) * .7, 5, 5 + 9 * (.5 - .5 * np.cos(p * 2 * np.pi)), r, "lava1", 1.7, r * 1.25)
        q.append(m)
    return q


def trofeu():
    m = Modelo(1, 1, 16)
    m.caixa(1, 1, 0, 7, 7, 3, "preto2").caixa(2, 6, 1, 6, 7, 2, "dourado").cil(4, 4, 1, 3, 6, "dourado").cil(4, 4, 1.4, 6, 13, "dourado", 3.6).cil(4, 4, 2.7, 12, 13, "ouro")
    m.tubo((.6, 4, 12), (.6, 4, 9), .7, "dourado").tubo((.6, 4, 9), (2.6, 4, 7.6), .7, "dourado").tubo((7.4, 4, 12), (7.4, 4, 9), .7, "dourado").tubo((7.4, 4, 9), (5.4, 4, 7.6), .7, "dourado")
    m.caixa(3, 6.4, 9, 5, 7.4, 11, "branco")
    return m


# ------------------------------------------------------------------ plantas e jardim
def bonsai():
    m = Modelo(1, 1, 16)
    m.caixa(0, 1, 0, 8, 7, 3, "tinta").caixa(1, 2, 2, 7, 6, 3, "folha")
    m.tubo((4, 4, 3), (2.8, 4, 7), 1, "made").tubo((2.8, 4, 7), (5, 4, 10), .9, "made")
    m.esf(5.2, 4, 12, 2.9, "folha", 2.7, 2).esf(2, 4.4, 9.4, 2.1, "folha2", 2.1, 1.5).esf(6.2, 5, 9, 1.6, "folha2", 1.6, 1.1)
    return m


def coqueiro():
    m = Modelo(3, 3, 74)
    X, Y, Z = m.grade()
    for z in range(0, 54):
        cx, cy = 12 + 4 * np.sin(z / 54 * 1.5) - 2, 12 + 2 * np.sin(z / 54 * 1.4) - 1
        m.pinta((np.hypot(X - cx, Y - cy) < 2.3 + (z < 5) * (5 - z) * .4) & (np.floor(Z) == z), "mad" if z % 4 else "made")
    topo = (13.9, 13)
    for i in range(9):
        a = i / 9 * 2 * np.pi + .3
        dx, dy = np.cos(a), np.sin(a)
        for t in np.linspace(0, 1, 12):
            r = t * 11.4
            z = 57 + 7 * np.sin(t * 2.3) - t * t * 12
            w = 2.4 * (1 - t * .75)
            m.pinta((np.abs((X - topo[0] - dx * r) * dx + (Y - topo[1] - dy * r) * dy) < 1.1) & (np.abs(-(X - topo[0]) * dy + (Y - topo[1]) * dx) < w) & (np.abs(Z - z + np.abs(-(X - topo[0]) * dy + (Y - topo[1]) * dx) * .5) < 1.1), "folha" if i % 2 else "folha2")
    for a in (0.6, 2.4, 4.6):
        m.esf(topo[0] + np.cos(a) * 2.8, topo[1] + np.sin(a) * 2.8, 54.5, 2.2, "verde" if a > 1 else "madc")
    return m


def ipe():
    m = Modelo(4, 4, 74)
    m.tubo((16, 16, 0), (16, 15, 30), 2.4, "made2").tubo((16, 15, 24), (8, 14, 44), 1.4, "made2").tubo((16, 15, 26), (25, 17, 44), 1.4, "made2").tubo((16, 15, 30), (16, 18, 52), 1.5, "made2").tubo((16, 15, 28), (17, 7, 46), 1.2, "made2")
    X, Y, Z = m.grade()
    copa = np.zeros(m.v.shape, bool)
    for cx, cy, cz, r in ((8, 14, 47, 7), (25, 17, 47, 7), (16, 18, 57, 9), (17, 7, 49, 7), (12, 22, 50, 7), (21, 23, 51, 6.6), (10, 10, 55, 6), (22, 11, 57, 7), (16, 15, 63, 7)):
        copa |= ((X - cx) ** 2 + (Y - cy) ** 2 + ((Z - cz) * 1.15) ** 2) < r * r
    ru = np.random.default_rng(3).random(m.v.shape)
    m.pinta(copa & (ru > .16), "ipe")
    r = np.random.default_rng(8)
    for _ in range(22):
        x, y = r.uniform(1, 30), r.uniform(1, 30)
        if np.hypot(x - 16, y - 16) < 15:
            m.caixa(x, y, 0, x + 2, y + 1, 1, "ipe")
    return m


def balanco():
    m = Modelo(5, 3, 46)
    for x in (2, 38):
        m.tubo((x, 2, 0), (x, 12, 43), 1.3, "tinta").tubo((x, 22, 0), (x, 12, 43), 1.3, "tinta").tubo((x, 6, 18), (x, 18, 18), .9, "tinta")
    m.tubo((1, 12, 43), (39, 12, 43), 1.5, "tinta")
    for x in (11, 29):
        m.tubo((x, 12, 42), (x, 12, 11), .55, "creme")
    m.caixa(9, 7, 9, 31, 17, 11, "madc")
    for x in (13, 20, 27):
        m.esf(x, 13.4, 44, 1.4, "rosa").esf(x + 2, 13.4, 43.4, 1.3, "folha2")
    return m


def fonte(n=4):
    q = []
    for f in range(n):
        m = Modelo(5, 5, 38)
        X, Y, Z = m.grade()
        r = np.hypot(X - 20, Y - 20)
        m.cil(20, 20, 19.4, 0, 7, "pedra").cil(20, 20, 16.4, 3, 7, None).cil(20, 20, 16.6, 3, 5, "agua").cil(20, 20, 3, 3, 20, "pedra").cil(20, 20, 5, 17, 21, "pedra2", 9.4).cil(20, 20, 7.6, 20, 21, "agua").cil(20, 20, 1.6, 20, 28, "pedra")
        o = np.sin(r * 1.1 - f / n * 2 * np.pi)
        m.troca("agua", "ceu", (o > .7))
        for k in range(8):
            a = k / 8 * 2 * np.pi
            for t in np.linspace(0, 1, 9):
                if (k + int(t * 8) + f) % 4 != 0:
                    m.esf(20 + np.cos(a) * (9 + t * 4), 20 + np.sin(a) * (9 + t * 4), 21 - 15 * t * t, .8, "ceu")
            for t in np.linspace(0, 1, 6):
                if (k + int(t * 5) + f) % 3 != 0:
                    m.esf(20 + np.cos(a + .4) * t * 5, 20 + np.sin(a + .4) * t * 5, 29 + 6 * np.sin(t * 2.4) - 6 * t, .75, "ceu")
        m.esf(20, 20, 31, 1.4, "branco")
        q.append(m)
    return q


def barraca():
    m = Modelo(5, 5, 34)
    X, Y, Z = m.grade()
    lado = np.abs(X - 20)
    casca = (lado < 19 - Z * .6) & (Z < 31) & (Y > 2) & (Y < 36)
    m.pinta(casca, "tinta")
    m.pinta((lado < 16.6 - Z * .6) & (Z < 28) & (Y > 4) & (Y < 37), None)
    m.pinta((lado < 16.6 - Z * .6) & (Z < 28) & (Y > 4) & (Y < 5), "preto2")
    m.troca("tinta", "creme", (np.floor(Y / 5) % 2 == 0) & (lado > 1))
    m.pinta((np.abs(lado - (17.6 - Z * .6)) < 1.2) & (Z < 27) & (Y > 35) & (Y < 37), "creme")
    m.redonda(6, 8, 0, 34, 34, 2, "azul", 1).redonda(8, 8, 1, 32, 14, 4, "brancol", 1.4)
    m.caixa(18, 28, 2, 22, 32, 3, "preto").cil(20, 30, 1.6, 3, 7, "luzq").cil(20, 30, 1.8, 7, 8, "preto")
    m.tubo((20, 1, 31), (20, 38, 31), .9, "made")
    return m


def piscina(n=4):
    q = []
    for f in range(n):
        m = Modelo(8, 6, 9)
        W, D = m.W, m.D
        m.caixa(0, 0, 0, W, D, 7, "creme").caixa(5, 5, 2, W - 5, D - 5, 7, None).caixa(5, 5, 0, W - 5, D - 5, 5, "agua")
        X, Y, Z = m.grade()
        m.troca("creme", "tinta", ((X < 5) | (X > W - 5) | (Y < 5) | (Y > D - 5)) & ((np.floor(X / 4) + np.floor(Y / 4)) % 2 == 0) & (Z > 6))
        a = f / n * 2 * np.pi
        o = np.sin(X * .45 + np.sin(Y * .5 + a) * 1.4 + a) + np.sin(Y * .6 - a + np.sin(X * .3))
        m.troca("agua", "ceu", (o > 1.25) & (Z > 4))
        r = np.hypot(X - 46 - np.cos(a), Y - 30 - np.sin(a))
        m.pinta((r < 6) & (r > 2.6) & (Z > 5) & (Z < 8), "rosa").pinta((r < 6) & (r > 2.6) & (Z > 5) & (Z < 8) & (np.floor(np.arctan2(Y - 30, X - 46) / np.pi * 4) % 2 == 0), "branco")
        for x in (8, 13):
            m.tubo((x, 5, 3), (x, 5, 9), .6, "prata").tubo((x, 5, 8.6), (x, 1, 8.6), .6, "prata")
        q.append(m)
    return q


def poco():
    m = Modelo(3, 3, 42)
    X, Y, Z = m.grade()
    r = np.hypot(X - 12, Y - 12)
    m.pinta((r < 10.6) & (r > 7) & (Z < 12), "pedra").pinta((r < 7) & (Z < 8), "agua")
    a = np.arctan2(Y - 12, X - 12)
    m.troca("pedra", "pedra2", (np.floor(Z / 3) + np.floor(a / np.pi * 6)) % 2 == 0)
    for x in (2.5, 21.5):
        m.tubo((x, 12, 8), (x, 12, 32), 1.2, "made")
    m.tubo((2, 12, 26), (22, 12, 26), .9, "mad").tubo((12, 12, 26), (12, 12, 17), .5, "creme").cil(12, 12, 2, 13, 17, "mad", 2.6)
    for k in range(9):
        m.caixa(0, 1 + k * 1.2, 30 + k, 24, 23 - k * 1.2, 31 + k, "tinta")
    return m


def casinha_cachorro():
    m = Modelo(3, 3, 25)
    m.caixa(2, 2, 0, 22, 21, 14, "creme")
    for k in range(10):
        m.caixa(1 + k, 1, 13 + k, 23 - k, 23, 14 + k, "tinta")
    X, Y, Z = m.grade()
    porta = (np.abs(X - 12) < 5) & (Z < 9 + np.sqrt(np.clip(25 - (X - 12) ** 2, 0, 25)) * .7) & (Y > 18)
    m.pinta(porta & (m.v > 0), None).pinta(porta & (Y < 19), "preto2")
    m.caixa(8, 21, 13, 16, 22, 15, "madc").caixa(6, 14, 0, 18, 21, 1, "verm")
    return m


def roda_gigante(n=8):
    q = []
    for f in range(n):
        m = Modelo(6, 3, 70)
        X, Y, Z = m.grade()
        cx, cz, R = 24, 38, 21
        for y in (4, 19):
            m.tubo((8, y, 0), (cx, y, cz), 1.2, "tinta").tubo((40, y, 0), (cx, y, cz), 1.2, "tinta")
        m.caixa(4, 2, 0, 44, 22, 2, "madc")
        for y in (8, 15):
            r = np.hypot(X - cx, Z - cz)
            aro = (np.abs(Y - y - .5) < 1)
            m.pinta(aro & (np.abs(r - R) < .9), "tinta").pinta(aro & (np.abs(r - R * .55) < .6), "creme")
        for k in range(8):
            a = (k + f / n) / 8 * 2 * np.pi
            px, pz = cx + np.cos(a) * R, cz + np.sin(a) * R
            m.tubo((cx, 15.5, cz), (px, 15.5, pz), .6, "creme")
            c = ["verm", "amar", "azul", "verde", "rosa", "laranja", "roxo", "agua"][k]
            m.caixa(px - 3, 9, pz - 6, px + 3, 15, pz - 2, c).caixa(px - 3, 9, pz, px + 3, 15, pz + 1, c).caixa(px - 3, 9, pz - 2, px - 2, 15, pz, "creme").caixa(px + 2, 9, pz - 2, px + 3, 15, pz, "creme")
            m.pinta((np.hypot(X - px, Z - pz) < 1.3) & (np.abs(Y - 16) < .6), ["led4", "led2"][(k + f) % 2])
        m.tubo((cx, 3, cz), (cx, 21, cz), 2.4, "dourado")
        q.append(m)
    return q


# ------------------------------------------------------------------ das festas
def arvore_natal(n=2):
    q = []
    for f in range(n):
        m = Modelo(3, 3, 58)
        X, Y, Z = m.grade()
        m.cil(12, 12, 4, 0, 6, "verm", 5).cil(12, 12, 1.6, 6, 12, "made")
        r = np.hypot(X - 12, Y - 12)
        a = np.arctan2(Y - 12, X - 12)
        for z0, z1, R in ((9, 27, 11.6), (21, 39, 9), (33, 51, 6.4)):
            m.pinta((Z > z0) & (Z < z1) & (r < R * (1 - (Z - z0) / (z1 - z0) * .92) + .7 * np.sin(a * 9)), "pinho")
        c = ["led4", "led2", "led3", "ledv", "led1"]
        for k in range(34):
            t = k / 34
            b = t * 5.2 * 2 * np.pi
            z = 11 + t * 38
            R = 11.4 * (1 - t * .88)
            m.pinta((m.v > 0) & (np.hypot(X - 12 - np.cos(b) * R, Y - 12 - np.sin(b) * R) < 1.5) & (np.abs(Z - z) < 1.2), c[(k + f) % 5] if (k + f) % 2 else "ouro")
        for x, z in ((8, 17), (15, 22), (11, 30), (13, 38), (9, 42)):
            m.esf(x, 12 + 10 * (1 - z / 56), z, 1.5, "verm")
        m.esf(12, 12, 53, 1.4, "estr").tubo((12, 12, 49), (12, 12, 57), .8, "estr").tubo((8.6, 12, 53), (15.4, 12, 53), .8, "estr")
        q.append(m)
    return q


def boneco_neve():
    m = Modelo(2, 2, 34)
    m.esf(8, 8, 6.4, 7.4, "neve", 7.4, 6.8).esf(8, 8, 16, 5.4, "neve", 5.4, 5.2).esf(8, 8, 24, 4.2, "neve")
    m.cil(8, 8, 5.2, 27, 28, "preto").cil(8, 8, 3.4, 28, 33, "preto").cil(8, 8, 3.5, 28, 30, "tinta")
    m.cil(8, 8, 4.8, 19.4, 21.6, "tinta").caixa(10, 12, 13, 12, 14, 20, "tinta")
    for z in (12, 15, 18):
        m.caixa(7, 12.4, z, 9, 14, z + 1, "preto")
    m.caixa(6, 11, 25, 7, 13, 26, "preto").caixa(9, 11, 25, 10, 13, 26, "preto").tubo((8, 12, 23.6), (8, 15.4, 23.2), .8, "laranja")
    m.tubo((3, 8, 17), (.6, 9, 22), .6, "made").tubo((13, 8, 17), (15.4, 9, 22), .6, "made")
    return m


def presentes():
    m = Modelo(2, 2, 16)
    m.caixa(1, 1, 0, 10, 10, 8, "tinta").caixa(5, 1, 0, 6.6, 10, 8, "ouro").caixa(1, 5, 0, 10, 6.6, 8, "ouro").caixa(1, 5, 7, 10, 7, 8, "ouro").esf(5.8, 5.8, 9, 1.8, "ouro", 1.8, 1.3)
    m.caixa(8, 9, 0, 15, 15, 5, "verde").caixa(11, 9, 0, 12, 15, 5, "branco").caixa(8, 12, 4, 15, 13, 5, "branco").caixa(3, 3, 8, 8, 8, 12, "azul").caixa(5, 3, 8, 6, 8, 12, "branco").esf(5.5, 5.5, 13, 1.3, "branco")
    return m


def mastro_junino():
    m = Modelo(2, 2, 60)
    m.cil(8, 8, 5, 0, 3, "pedra2")
    X, Y, Z = m.grade()
    m.cil(8, 8, 1.2, 3, 56, "branco")
    m.troca("branco", "verm", (np.floor(Z + np.arctan2(Y - 8, X - 8) * 1.6) % 6 < 3))
    m.pinta((np.abs(X - 8) + np.abs(Z - 48) < 8) & (Y > 8) & (Y < 10), "tinta").pinta((np.abs(X - 8) + np.abs(Z - 48) < 5) & (Y > 9) & (Y < 11), "amar").pinta((np.hypot(X - 8, Z - 48) < 2) & (Y > 10) & (Y < 12), "verm")
    for k, c in enumerate(("azul", "verde", "rosa", "amar")):
        a = k * 1.57 + .5
        m.tubo((8, 8, 40), (8 + np.cos(a) * 6.6, 8 + np.sin(a) * 6.6, 26), .7, c)
    m.esf(8, 8, 57, 1.8, "douradol")
    return m


def balao_junino():
    m = Modelo(3 * U, 12, 34, True)
    X, Y, Z = m.grade()
    r = np.hypot(X - 12, (Y - 6) * 1.7)
    z = Z - 16
    corpo = (r < 10 * np.sqrt(np.clip(1 - (z / 12) ** 2, 0, 1)) + .3) & (np.abs(z) < 12)
    m.pinta(corpo, "tinta")
    g = np.floor((np.arctan2((Y - 6) * 1.7, X - 12) / (2 * np.pi)) * 10 + 10)
    m.troca("tinta", "amar", g % 3 == 1).troca("tinta", "azul", g % 3 == 2)
    m.cil(12, 6, 3, 3, 5, "luzq").tubo((12, 6, 28), (12, 1, 33), .6, "creme")
    for x in (9, 12, 15):
        m.tubo((x, 7, 4), (x, 7, 0), .6, "verm")
    return m


def sombrinha_frevo():
    m = Modelo(3 * U, 5, 24, True)
    X, Y, Z = m.grade()
    r = np.hypot(X - 12, Z - 12)
    g = np.floor((np.arctan2(Z - 12, X - 12) / (2 * np.pi)) * 8 + 8) % 4
    for k, c in enumerate(("verm", "amar", "azul", "verde")):
        m.pinta((r < 11 + .8 * np.cos(np.arctan2(Z - 12, X - 12) * 8)) & (g == k) & (Y < 2), c)
    m.pinta((r < 1.6) & (Y < 5), "dourado")
    return m


# ------------------------------------------------------------------ tapetes
def tapete_persa():
    def p(m, X, Y):
        W, D = m.W, m.D
        b = np.minimum(np.minimum(X, W - X), np.minimum(Y, D - Y))
        m.pinta(X > 0, "tinta").pinta((b > 1.5) & (b < 2.6), "ouro").pinta((b > 4) & (b < 9), "azule").pinta((b > 4) & (b < 9) & (np.floor(X + Y) % 6 < 2), "ouro").pinta((b > 9) & (b < 10), "creme")
        l = np.abs(X - W / 2) / 1.7 + np.abs(Y - D / 2)
        m.pinta((l < 13), "azule").pinta((l < 11.6) & (l > 10), "ouro").pinta(l < 7, "creme").pinta(l < 5, "tinta").pinta(l < 2, "ouro")
        m.pinta((b > 11) & (l > 15) & (np.floor(X) % 7 == 3) & (np.floor(Y) % 5 == 2), "ouro")
        m.pinta(((X < 1) | (X > W - 1)) & (np.floor(Y) % 2 == 0), None)
    return _tapete(9, 6, p)


def tapete_ceu():
    def p(m, X, Y):
        r = np.hypot(X - 32, Y - 32)
        m.pinta(r < 32, "noite").pinta(r < 32 - 2, "noite2").pinta((r < 29), "noite")
        n = np.sin(X * .16 + np.sin(Y * .13) * 1.6) + np.sin(Y * .19 + 1)
        m.pinta((r < 29) & (n > .9), "noite2").pinta((r < 29) & (n > 1.55), "roxo")
        lua = (np.hypot(X - 24, Y - 24) < 8) & ~(np.hypot(X - 28, Y - 21) < 7)
        m.pinta(lua, "estr")
        g = np.random.default_rng(11)
        for k in range(38):
            a, b = g.uniform(5, 59), g.uniform(5, 59)
            if np.hypot(a - 32, b - 32) < 27 and np.hypot(a - 25, b - 24) > 10:
                m.pinta((np.abs(X - a) + np.abs(Y - b) < (1.9 if k % 6 == 0 else .9)), "estr")
        m.pinta((r < 32) & (r > 30.4), "ouro")
    return _tapete(8, 8, p)


def tapete_couro():
    def p(m, X, Y):
        W, D = m.W, m.D
        a = np.arctan2(Y - D / 2, X - W / 2)
        r = np.hypot((X - W / 2) / (W / 2), (Y - D / 2) / (D / 2))
        borda = .8 + .16 * np.cos(a * 4 + np.pi) + .05 * np.sin(a * 9)
        m.pinta(r < borda, "brancol")
        n = np.sin(X * .21 + 2) + np.sin(Y * .27 + X * .1) + np.sin((X - Y) * .13)
        m.troca("brancol", "tinta", n > .5)
    return _tapete(7, 5, p)


# ------------------------------------------------------------------ parede
def guitarra_parede():
    m = Modelo(2 * U, 4, 40, True)
    X, Y, Z = m.grade()
    corpo = (((X - 8) / 6.4) ** 2 + ((Z - 8) / 6.4) ** 2 < 1) | (((X - 8) / 5.2) ** 2 + ((Z - 16) / 5) ** 2 < 1)
    corpo &= ~(np.hypot(X - 13.6, Z - 20) < 3.6)
    m.pinta(corpo & (Y < 3), "tinta").pinta((np.abs(X - 7) < 2.8) & (np.abs(Z - 11) < 5.4) & (Y > 2) & (Y < 4), "branco")
    m.caixa(7, 1, 16, 9, 3, 34, "made").caixa(6, 1, 34, 10, 3, 40, "madc")
    for z in (8, 12):
        m.caixa(5.6, 3, z, 10, 4, z + 1.4, "preto")
    m.troca("made", "prata", np.floor(Z) % 3 == 0)
    m.caixa(11, 3, 5, 12, 4, 6, "ouro").caixa(12, 3, 8, 13, 4, 9, "ouro")
    return m


def discos_parede():
    m = Modelo(5 * U, 2, 26, True)
    X, Y, Z = m.grade()
    for k, (cx, cz, c) in enumerate(((7, 18, "verm"), (20, 19, "amar"), (33, 18, "azul"), (13, 7, "rosa"), (27, 7, "verde"))):
        r = np.hypot(X - cx, Z - cz)
        m.pinta((r < 6.2) & (Y < 1), "preto").pinta((r > 4) & (r < 4.7) & (Y < 1), "cinzae").pinta((r < 2.4) & (Y < 1), c).pinta((r < .8) & (Y < 1), "branco")
    return m


CACTO = ["....###....", "...#...#...", "...#...#...", ".#.#...#...", "#.##...#.#.", "#..#...##.#", "#......#..#", ".###......#", "...#...###.", "...#...#...", "...#...#...", "..#######..", "..#.....#..", "...#####..."]
CASA = [".....###.....", "....##.##....", "...##...##...", "..##.....##..", ".##.......##.", "#############", ".#.........#.", ".#..##.##..#.", ".#..##.##..#.", ".#..##.##..#.", ".#.........#.", ".###########."]


def vitral():
    m = Modelo(4 * U, 3, 46, True)
    X, Y, Z = m.grade()
    def arco(k):
        return (np.abs(X - 16) < 15 - k) & (Z > k) & ((Z < 31) | (np.hypot(X - 16, Z - 31) < 15 - k))
    m.pinta(arco(0) & (Y < 3), "tinta").pinta(arco(2.6) & (Y > 1), None)
    v = arco(2.6) & (Y < 1)
    r = np.hypot(X - 16, Z - 27)
    g = np.floor((np.arctan2(Z - 27, X - 16) / (2 * np.pi)) * 10 + 10) % 5
    for k in range(5):
        m.pinta(v & (g == k), f"vit{k + 1}")
    m.pinta(v & (r < 5), "vit2").pinta(v & (np.abs(r - 5.4) < .7), "preto").pinta(v & (np.abs(r - 11.4) < .6), "preto")
    a = np.arctan2(Z - 27, X - 16) / (2 * np.pi) * 10
    m.pinta(v & (r > 5) & (np.abs(a - np.round(a)) * r < .7), "preto")
    return m


def cuco(n=8):
    q = []
    for f in range(n):
        m = Modelo(3 * U, 5, 34, True)
        X, Y, Z = m.grade()
        m.caixa(5, 0, 12, 19, 3, 25, "tinta")
        for k in range(9):
            m.caixa(2 + k * 1.1, 0, 24 + k, 22 - k * 1.1, 4, 25 + k, "made")
        m.pinta((np.hypot(X - 12, Z - 17.4) < 4) & (Y > 2) & (Y < 4), "creme").pinta((np.abs(X - 12) < .7) & (Z > 17) & (Z < 20.4) & (Y > 3) & (Y < 5), "preto").pinta((np.abs(Z - 17.4) < .7) & (X > 12) & (X < 14.6) & (Y > 3) & (Y < 5), "preto")
        m.caixa(10, 2, 22, 14, 4, 27, "preto2")
        if f in (6, 7):
            m.esf(12, 4, 24, 1.4, "azul").caixa(11.6, 4, 23.6, 12.4, 5, 24.6, "amar")
        b = 3.4 * np.sin(f / n * 2 * np.pi)
        m.tubo((12, 1, 12), (12 + b, 1, 4), .8, "ouro").pinta((np.hypot(X - 12 - b, Z - 3.4) < 2.4) & (Y < 2), "ouro")
        for x, z in ((7, 5), (17, 3)):
            m.tubo((x, 1, 12), (x, 1, z), .75, "cinzae").caixa(x - 1, 0, z - 3, x + 1, 2, z, "made")
        q.append(m)
    return q


CATALOGO = [
    ("cadeira_balanco", "Cadeira de balanço", "sala", cadeira_balanco, "#e0a05a", dict(usos=[("sentar", 1, 1.6, 12, 0)])),
    ("bau", "Baú de madeira", "sala", bau, "#b5764a", {}),
    ("sofa_canto", "Sofá de canto", "sala", sofa_canto, "#8a7fc0", dict(usos=[("sentar", 2.2, 1.9, 12, 0), ("sentar", 4.3, 1.9, 12, 0), ("sentar", 1.9, 4.2, 12, 3)])),
    ("beliche", "Beliche", "quarto", beliche, "#5fa8a0", dict(usos=[("dormir", 1.5, 1.35, 10, 0), ("dormir", 1.5, 1.35, 34, 0)])),
    ("cama_dossel", "Cama com dossel", "quarto", cama_dossel, "#c08ad0", dict(usos=[("dormir", 1.4, 1.35, 12, 0), ("dormir", 3.6, 1.35, 12, 0)])),
    ("cristaleira", "Cristaleira", "cozinha", cristaleira, "#7fb59a", {}),
    ("fogao_lenha", "Fogão a lenha", "cozinha", fogao_lenha, "", dict(vel=8, luz=("#ff9440", 84, 21, 26, 7), usos=[("cozinhar", 2.2, 3.8, 0, 2)])),
    ("sanfona", "Sanfona", "música", sanfona, "#c0392f", {}),
    ("bateria", "Bateria", "música", bateria, "#d2504a", dict(usos=[("dancar", 2.5, 4.6, 0, 0)])),
    ("jukebox", "Jukebox", "música", jukebox, "#b5553f", dict(vel=5, luz=("#ff9ad0", 86, 12, 18, 24), liga=True, usos=[("dancar", 1.5, 2.9, 0, 0)])),
    ("sinuca", "Mesa de sinuca", "diversão", sinuca, "#8a5a3a", dict(usos=[("olhar", 3.5, 4.7, 0, 2)])),
    ("pebolim", "Pebolim", "diversão", pebolim, "#c98f5e", dict(usos=[("jogar", 2.5, 4.6, 0, 2), ("jogar", 2.5, -.6, 0, 0)])),
    ("telescopio", "Telescópio", "diversão", telescopio, "#4f7fd0", dict(usos=[("olhar", 1, -.6, 0, 0)])),
    ("cachorro", "Cachorrinho dormindo", "diversão", cachorro, "#c98858", dict(vel=2.2)),
    ("papagaio", "Papagaio", "diversão", papagaio, "#4fae5a", dict(vel=1.2)),
    ("capivara", "Capivara", "diversão", capivara, "", dict(vel=2)),
    ("cavalinho", "Carrossel de um cavalo", "diversão", cavalinho, "#d96b8a", dict(vel=6, luz=("#ffd38a", 90, 16, 16, 40), liga=True)),
    ("radio", "Radinho", "miudezas", radio, "#d0604f", dict(mini=True)),
    ("bolo", "Bolo de festa", "miudezas", bolo, "#f2a8b8", dict(mini=True)),
    ("cuscuz", "Cuscuz quentinho", "miudezas", cuscuz, "", dict(mini=True)),
    ("porquinho", "Cofre de porquinho", "miudezas", porquinho, "#f2a0b0", dict(mini=True)),
    ("globo_neve", "Globo de neve", "miudezas", globo_neve, "#8a5a3a", dict(mini=True, vel=4)),
    ("lampada_lava", "Lâmpada de lava", "miudezas", lampada_lava, "#5b4a8a", dict(mini=True, vel=3, luz=("#ff8fb0", 60, 4, 4, 9), liga=True)),
    ("trofeu", "Troféu da casinha", "miudezas", trofeu, "", dict(mini=True)),
    ("bonsai", "Bonsai", "plantas", bonsai, "#4f7fb0", dict(mini=True)),
    ("coqueiro", "Coqueiro", "plantas", coqueiro, "", {}),
    ("ipe", "Ipê-amarelo", "plantas", ipe, "", {}),
    ("balanco", "Balanço de jardim", "jardim", balanco, "#f4efe4", dict(usos=[("sentar", 1.9, 1.7, 11, 0), ("sentar", 3.3, 1.7, 11, 0)])),
    ("fonte", "Fonte de pedra", "jardim", fonte, "", dict(vel=7)),
    ("barraca", "Barraca de acampar", "jardim", barraca, "#ee8a45", dict(luz=("#ffd38a", 80, 20, 32, 8), liga=True)),
    ("piscina", "Piscina", "jardim", piscina, "#5fa8d0", dict(vel=5, usos=[("banho", 2.4, 3.2, 3, 1), ("banho", 5.4, 2.2, 3, 0)])),
    ("poco", "Poço dos desejos", "jardim", poco, "#c0504a", {}),
    ("casinha_cachorro", "Casinha de cachorro", "jardim", casinha_cachorro, "#c0504a", {}),
    ("roda_gigante", "Roda-gigante", "jardim", roda_gigante, "#e58aa0", dict(vel=3, luz=("#ffd38a", 120, 24, 20, 40), liga=True)),
    ("arvore_natal", "Árvore de Natal", "festas", arvore_natal, "", dict(vel=1.5, luz=("#ffd38a", 96, 12, 14, 26), liga=True)),
    ("boneco_neve", "Boneco de neve", "festas", boneco_neve, "#d2504a", {}),
    ("presentes", "Presentes", "festas", presentes, "#d2504a", {}),
    ("mastro_junino", "Mastro de São João", "festas", mastro_junino, "#4f8fd0", {}),
    ("balao_junino", "Balão de São João", "festas", balao_junino, "#d2504a", dict(parede=True)),
    ("sombrinha_frevo", "Sombrinha de frevo", "festas", sombrinha_frevo, "", dict(parede=True)),
    ("tapete_persa", "Tapete persa", "tapetes", tapete_persa, "#a83f3a", dict(tapete=True)),
    ("tapete_ceu", "Tapete do céu", "tapetes", tapete_ceu, "", dict(tapete=True)),
    ("tapete_couro", "Tapete malhado", "tapetes", tapete_couro, "#5a3b34", dict(tapete=True)),
    ("guitarra_parede", "Guitarra na parede", "parede", guitarra_parede, "#d2504a", dict(parede=True)),
    ("discos_parede", "Discos na parede", "parede", discos_parede, "", dict(parede=True)),
    ("neon_cacto", "Neon de mandacaru", "parede", lambda: neon(CACTO, 14), "#6ff0a0", dict(parede=True, luz=("tinta", 84, 12, 3, 14), liga=True)),
    ("neon_casa", "Neon da casinha", "parede", lambda: neon(CASA, 12), "#ffb36b", dict(parede=True, luz=("tinta", 90, 14, 3, 12), liga=True)),
    ("vitral", "Vitral", "parede", vitral, "#8a5a3a", dict(parede=True, luz=("#ffc0e0", 60, 16, 3, 24))),
    ("cuco", "Relógio cuco", "parede", cuco, "#c98f5e", dict(parede=True, vel=3)),
]
