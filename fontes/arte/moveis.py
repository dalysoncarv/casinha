"""Todos os móveis da casinha, feitos de blocos. A frente olha para +y. Cada função devolve um Modelo ou uma lista (animação)."""
import numpy as np

from vox import U, Modelo, mat

# ------------------------------------------------------------------ materiais
mat("tinta", "#b0b0b0", tinta=True)
mat("tintal", "#b0b0b0", tinta=True, liso=True)
mat("tintabri", "#b0b0b0", tinta=True, brilho=.9)
mat("mad", "#b9794a")
mat("mad2", "#a5683f")
mat("madc", "#dba56b")
mat("madc2", "#cd9459")
mat("made", "#74452f")
mat("made2", "#643a2a")
mat("creme", "#f3e3c8")
mat("branco", "#eef0f4")
mat("brancol", "#f4f1ec", liso=True)
mat("cinza", "#8d91a6")
mat("cinzae", "#565a70")
mat("preto", "#2f2b3d")
mat("preto2", "#403b52")
mat("ouro", "#e9b44c")
mat("prata", "#c3cad8")
mat("verm", "#d2504a")
mat("rosa", "#ee8fa8")
mat("laranja", "#ee8a45")
mat("amar", "#f4cb58")
mat("verde", "#58a65c")
mat("azul", "#4f8fd0")
mat("azule", "#33558f")
mat("roxo", "#8a63bd")
mat("agua", "#58b8dc")
mat("folha", "#4fa257", liso=True)
mat("folha2", "#6cbf5d", liso=True)
mat("folhae", "#2f7a56", liso=True)
mat("cacto", "#4a9a68", liso=True)
mat("cactol", "#7fc286")
mat("terra", "#6b4636")
mat("barro", "#cf7a4d", liso=True)
mat("barro2", "#b8623e", liso=True)
mat("tijolo", "#b9584a")
mat("tijolo2", "#a34a42")
mat("rejunte", "#d9b9a4")
mat("pedra", "#9a9bb0", liso=True)
mat("pedra2", "#83849c", liso=True)
mat("tela", "#26304f", brilho=.35)
mat("ceu", "#8fd3f2", brilho=.0)
mat("luzq", "#ffe7a8", brilho=1)
mat("luzb", "#fff6dc", brilho=1)
mat("fogo1", "#ffe27a", brilho=1)
mat("fogo2", "#ff9d3c", brilho=1)
mat("fogo3", "#ee5a34", brilho=1)
mat("brasa", "#c23b2c", brilho=.9)
mat("led1", "#5ff0c0", brilho=1)
mat("led2", "#ff72b6", brilho=1)
mat("led3", "#6ab8ff", brilho=1)
mat("led4", "#ffd45e", brilho=1)
mat("led5", "#b18bff", brilho=1)
mat("ledv", "#ff5a5a", brilho=1)
mat("cod0", "#232a47", brilho=.8)
mat("vidro", "#bfe6f5", vidro=True)
mat("aguav", "#5cc3ea", vidro=True)
mat("pelo", "#b0b0b0", tinta=True, liso=True)
mat("peloe", "#b0b0b0", tinta=True, liso=True, ds=-1.2)
mat("nariz", "#e98f9c")
mat("grama", "#62b257")
mat("jan1", "#7fc8f5", ceu=True)

RNG = np.random.default_rng(7)
CORES_LIVROS = ["verm", "azul", "amar", "verde", "roxo", "laranja", "creme", "azule", "rosa"]


def veios(m, de="mad", para="mad2", passo=5, eixo="x"):
    """riscos de madeira"""
    X, Y, Z = m.grade()
    a = {"x": Y * 1.0 + Z * 1.7, "y": X * 1.0 + Z * 1.7, "z": X + Y * 1.3}[eixo]
    b = {"x": X, "y": Y, "z": Z}[eixo]
    return m.troca(de, para, (np.floor(a) % passo < 1) & ((np.floor(b) + np.floor(a) * 3) % 17 < 12))


def pes(m, x0, y0, x1, y1, z, mt="made", t=2):
    for x in (x0, x1 - t):
        for y in (y0, y1 - t):
            m.caixa(x, y, 0, x + t, y + t, z, mt)
    return m


def livros(m, x0, x1, y0, y1, z, hmax, rng):
    """fileira de livros com a lombada para a frente"""
    x = x0
    while x < x1:
        if rng.random() < .08 and x < x1 - 4:
            x += 2
            continue
        w = min(int(rng.integers(1, 4)), x1 - x)
        h = int(rng.integers(max(4, hmax - 4), hmax + 1))
        c = CORES_LIVROS[int(rng.integers(len(CORES_LIVROS)))]
        fundo = y1 - int(rng.integers(0, 2))
        m.caixa(x, y0, z, x + w, fundo, z + h, c)
        if w > 1:
            m.caixa(x, fundo - 1, z + h - 3, x + w, fundo, z + h - 2, "ouro" if c != "amar" else "creme")
        x += w


# ------------------------------------------------------------------ quarto
def cama(w, casal=False):
    m = Modelo(w, 6, 26)
    W, D = m.W, m.D
    m.caixa(1, 1, 3, W - 1, D - 1, 7, "mad")
    pes(m, 1, 1, W - 1, D - 1, 3, "made", 3)
    m.caixa(0, 0, 0, W, 3, 21, "mad")
    m.caixa(2, 3, 9, W - 2, 3, 19, "mad2")
    m.caixa(0, 0, 21, W, 3, 22, "madc")
    m.caixa(0, D - 3, 0, W, D, 11, "mad")
    m.caixa(0, D - 3, 11, W, D, 12, "madc")
    veios(m)
    m.redonda(1, 2, 6, W - 1, D - 3, 12, "brancol", 2)
    m.redonda(0.5, 17, 6, W - .5, D - 3, 14, "tintal", 2.5)
    m.redonda(0.5, 14, 11, W - .5, 20, 15, "brancol", 1.6)
    n = 2 if casal else 1
    lw = (W - 4) / n
    for i in range(n):
        x = 2 + i * lw
        m.redonda(x + 1.5, 4, 11, x + lw - 1.5, 13, 16, "brancol", 2.4)
    X, Y, Z = m.grade()
    m.troca("tintal", "brancol", (np.floor((X + Y) / 1) % 9 < 1) & (np.floor(X - Y) % 9 < 1))
    return m


def guarda_roupa():
    m = Modelo(4, 2, 46)
    W, D = m.W, m.D
    m.caixa(0, 0, 2, W, D - 1, 44, "tinta")
    m.caixa(1, 1, 0, W - 1, D - 2, 2, "made")
    m.caixa(0, 0, 44, W, D, 46, "tinta")
    m.caixa(0, 0, 2, W, D, 5, "tinta")
    for x in (1, 17):
        m.caixa(x, D - 1, 13, x + 14, D, 43, "tinta")
        m.caixa(x + 2, D - 1, 15, x + 12, D, 41, None)
        m.caixa(x, D - 1, 6, x + 14, D, 12, "tinta")
    m.caixa(13, D - 1, 26, 14, D, 30, "ouro")
    m.caixa(18, D - 1, 26, 19, D, 30, "ouro")
    m.caixa(7, D - 1, 9, 9, D, 10, "ouro")
    m.caixa(23, D - 1, 9, 25, D, 10, "ouro")
    return m


def criado_mudo():
    m = Modelo(2, 2, 14)
    pes(m, 1, 1, 15, 15, 4)
    m.caixa(1, 1, 3, 15, 14, 12, "tinta")
    m.caixa(0, 0, 12, 16, 16, 14, "tinta")
    m.caixa(2, 14, 4, 14, 15, 11, "tinta")
    m.caixa(7, 15, 7, 9, 16, 9, "ouro")
    return m


def comoda():
    m = Modelo(4, 2, 20)
    pes(m, 1, 1, 31, 15, 3)
    m.caixa(1, 1, 2, 31, 14, 18, "tinta")
    m.caixa(0, 0, 18, 32, 16, 20, "tinta")
    for z in (3, 8, 13):
        for x in (2, 17):
            m.caixa(x, 14, z, x + 13, 15, z + 4, "tinta")
            m.caixa(x + 5, 15, z + 1, x + 8, 16, z + 2, "ouro")
    return m


def penteadeira():
    m = Modelo(4, 2, 40)
    pes(m, 1, 1, 31, 15, 13, "tinta")
    m.caixa(0, 0, 12, 32, 16, 15, "tinta")
    m.caixa(1, 14, 9, 31, 15, 12, "tinta")
    m.caixa(9, 15, 10, 11, 16, 11, "ouro")
    m.caixa(21, 15, 10, 23, 16, 11, "ouro")
    X, Y, Z = m.grade()
    ov = ((X - 16) / 11) ** 2 + ((Z - 27) / 12.5) ** 2
    m.pinta((ov <= 1) & (Y < 3), "tinta")
    m.pinta((ov <= .74) & (Y >= 2) & (Y < 3), "ceu")
    m.pinta((ov <= .74) & (Y >= 2) & (Y < 3) & (np.abs(X + Z - 46) < 2.5), "branco")
    m.caixa(3, 6, 15, 6, 9, 19, "rosa").caixa(4, 7, 19, 5, 8, 21, "ouro")
    m.caixa(26, 5, 15, 28, 7, 20, "roxo")
    m.caixa(23, 8, 15, 25, 10, 17, "led1")
    return m


# ------------------------------------------------------------------ sala
def sofa(w=5):
    m = Modelo(w, 3, 21)
    W, D = m.W, m.D
    pes(m, 2, 2, W - 2, D - 2, 2)
    m.redonda(1, 1, 2, W - 1, D - 2, 7, "tintal", 1.5)
    m.redonda(1, 0, 2, W - 1, 7, 20, "tintal", 3)
    m.redonda(0, 1, 2, 5, D - 1, 13, "tintal", 2.4)
    m.redonda(W - 5, 1, 2, W, D - 1, 13, "tintal", 2.4)
    n = max(1, (W - 10) // 14)
    lw = (W - 10) / n
    for i in range(n):
        m.redonda(5 + i * lw, 6, 6, 5 + (i + 1) * lw, D - 1, 10, "tintal", 1.6)
        m.redonda(5.5 + i * lw, 4, 10, 4.5 + (i + 1) * lw, 9, 19, "tintal", 2.2)
    if w >= 5:
        m.redonda(6, 7, 10, 14, 11, 17, "creme", 1.6)
    return m


def poltrona():
    return sofa(3)


def pufe():
    m = Modelo(2, 2, 11)
    m.esf(8, 8, 5, 7.8, "tintal", 7.8, 5.6)
    X, Y, Z = m.grade()
    m.pinta(((X - 8) ** 2 + (Y - 8) ** 2 < 3) & (Z > 9), None)
    return m


def mesa_centro():
    m = Modelo(4, 2, 10)
    pes(m, 2, 2, 30, 14, 8, "made")
    m.caixa(0, 0, 8, 32, 16, 10, "tinta")
    m.caixa(3, 3, 3, 29, 13, 4, "made")
    m.caixa(8, 5, 4, 15, 11, 5, "azul").caixa(9, 5, 5, 15, 10, 6, "creme")
    return m


def tv(n=4):
    q = []
    cenas = [("led3", "folha2", "luzq"), ("led3", "folha2", "luzq"), ("led5", "led2", "led4"), ("led5", "led2", "led4")]
    for f in range(n):
        m = Modelo(5, 2, 34)
        pes(m, 2, 2, 38, 14, 3)
        m.caixa(1, 1, 3, 39, 15, 10, "mad")
        m.caixa(0, 0, 10, 40, 16, 12, "madc")
        veios(m)
        m.caixa(3, 14, 4, 14, 15, 9, None).caixa(3, 6, 4, 14, 7, 9, "made2")
        m.caixa(4, 9, 4, 12, 14, 7, "preto2").caixa(10, 14, 5, 11, 15, 6, "led1")
        m.caixa(16, 15, 4, 37, 16, 9, "mad2").caixa(26, 15, 6, 28, 16, 7, "ouro")
        m.caixa(14, 5, 12, 26, 10, 13, "preto")
        m.caixa(18, 6, 13, 22, 8, 15, "preto")
        m.caixa(4, 5, 15, 36, 8, 34, "preto")
        a, b, c = cenas[f]
        m.caixa(5, 7, 16, 35, 8, 33, "cod0")
        X, Y, Z = m.grade()
        t = (Y > 7) & (Y < 8) & (X > 5) & (X < 35) & (Z > 16) & (Z < 33)
        if f < 2:
            m.pinta(t, a)
            m.pinta(t & (Z < 21 + 3 * np.sin(X * .35)), "led1")
            m.pinta(t & ((X - 27 + f * 2) ** 2 + (Z - 28) ** 2 < 8), c)
            m.pinta(t & (np.abs(X - 13 - f * 2) < 2) & (Z < 24) & (Z > 19), "ledv")
        else:
            m.pinta(t, "cod0")
            for i, x in enumerate(range(8, 34, 5)):
                h = [9, 4, 12, 7, 10, 5][(i + f * 2) % 6]
                m.pinta(t & (X > x) & (X < x + 3) & (Z < 17 + h), [a, b, c][i % 3])
        q.append(m)
    return q


def estante():
    m = Modelo(4, 2, 46)
    W = m.W
    rng = np.random.default_rng(5)
    m.caixa(0, 0, 0, W, 12, 46, "mad")
    for z in (3, 14, 25, 35):
        h = 9 if z != 35 else 9
        m.caixa(2, 2, z, W - 2, 12, z + h, None)
        m.caixa(2, 2, z, W - 2, 3, z + h, "made2")
    veios(m, eixo="z", passo=4)
    m.caixa(0, 0, 45, W, 13, 46, "madc")
    livros(m, 2, 30, 3, 10, 3, 8, rng)
    livros(m, 2, 20, 3, 10, 14, 8, rng)
    livros(m, 9, 30, 3, 10, 25, 8, rng)
    livros(m, 2, 17, 3, 10, 35, 8, rng)
    m.cil(25, 7, 3, 14, 18, "barro").esf(25, 7, 20.5, 3.4, "folha")
    m.caixa(3, 4, 25, 7, 8, 27, "ouro").caixa(4, 5, 27, 6, 7, 31, "ouro").caixa(3, 4, 31, 7, 8, 32, "amar")
    m.esf(24, 7, 38.5, 3.4, "azul").caixa(22, 5, 35, 26, 9, 36, "made")
    return m


def lareira(n=4):
    q = []
    for f in range(n):
        m = Modelo(5, 2, 40)
        W = m.W
        m.caixa(1, 0, 0, W - 1, 13, 26, "tijolo")
        m.caixa(6, 0, 26, W - 6, 10, 40, "tijolo")
        X, Y, Z = m.grade()
        zi = np.floor(Z)
        fiada = np.floor(zi / 3)
        junta = (zi % 3 == 2) | ((np.floor(X + fiada % 2 * 3) % 6 == 0) & (Y > 9)) | ((np.floor(Y + fiada % 2 * 3) % 6 == 0) & ((X < 2) | (X > W - 2)))
        m.troca("tijolo", "tijolo2", (np.floor((X + fiada * 2) / 6) + fiada) % 3 == 0)
        m.troca("tijolo", "rejunte", junta).troca("tijolo2", "rejunte", junta)
        m.caixa(0, 0, 26, W, 16, 29, "madc")
        m.caixa(0, 0, 0, W, 16, 2, "pedra2")
        m.caixa(10, 4, 2, W - 10, 13, 18, None)
        m.caixa(12, 4, 18, W - 12, 13, 20, None)
        m.caixa(10, 3, 2, W - 10, 4, 20, "preto")
        m.caixa(11, 7, 2, W - 11, 10, 4, "made").caixa(14, 9, 2, W - 13, 12, 4, "made2")
        m.caixa(13, 8, 4, W - 13, 11, 5, "brasa")
        fase = f / n * 2 * np.pi
        alt = 5 + 5.5 * np.exp(-((X - 20) / 5) ** 2) + 2.2 * np.sin(X * .9 + fase) + 1.6 * np.sin(X * 1.7 - fase * 2)
        meio = (Y > 7) & (Y < 11) & (X > 12) & (X < W - 12) & (Z > 4)
        m.pinta(meio & (Z < 4 + alt), "fogo3")
        m.pinta(meio & (Z < 3 + alt * .72) & (np.abs(X - 20) < 6), "fogo2")
        m.pinta(meio & (Z < 3 + alt * .42) & (np.abs(X - 20) < 4), "fogo1")
        m.caixa(4, 5, 29, 7, 8, 34, "creme").caixa(5, 6, 34, 6, 7, 36, "fogo1")
        m.caixa(30, 3, 29, 37, 5, 36, "ouro").caixa(31, 4, 30, 36, 5, 35, "azul")
        q.append(m)
    return q


def abajur_pe():
    m = Modelo(2, 2, 44)
    m.cil(8, 8, 5, 0, 2, "made").cil(8, 8, 1.2, 2, 32, "made")
    m.cil(8, 8, 7.6, 28, 41, "tintabri", 5)
    m.cil(8, 8, 6, 27, 29, "luzb")
    m.cil(8, 8, 1, 41, 43, "ouro")
    return m


def vitrola(n=4):
    q = []
    for f in range(n):
        m = Modelo(3, 2, 26)
        pes(m, 1, 1, 23, 15, 3)
        m.caixa(0, 0, 3, 24, 15, 14, "mad")
        m.caixa(2, 14, 4, 22, 15, 13, None).caixa(2, 4, 4, 22, 5, 13, "made2")
        rng = np.random.default_rng(3)
        livros(m, 2, 22, 5, 13, 4, 8, rng)
        m.caixa(1, 1, 14, 23, 15, 18, "tinta")
        m.caixa(0, 0, 13, 24, 16, 14, "madc")
        veios(m)
        X, Y, Z = m.grade()
        r = np.hypot(X - 10, Y - 8)
        topo = (Z > 18) & (Z < 19)
        m.pinta(topo & (r < 6.6), "preto")
        ang = np.arctan2(Y - 8, X - 10) - f / n * np.pi
        m.pinta(topo & (r < 6) & (r > 3) & (np.abs(np.sin(ang)) < .3), "preto2")
        m.pinta(topo & (r < 2.4), "verm")
        m.caixa(19, 3, 18, 21, 5, 20, "prata")
        m.tubo((20, 4, 20), (14, 10, 20), .8, "prata")
        m.caixa(19, 11, 18, 21, 13, 19, "ouro")
        q.append(m)
    return q


def caixa_som():
    m = Modelo(2, 2, 27)
    m.caixa(2, 2, 0, 14, 14, 27, "tinta")
    X, Y, Z = m.grade()
    fr = (Y > 14) & (Y < 15)
    for cz, r in ((9, 5), (20, 3.2)):
        d = np.hypot(X - 8, Z - cz)
        m.pinta(fr & (d < r), "preto")
        m.pinta(fr & (d < r * .72), "cinzae")
        m.pinta(fr & (d < r * .35), "prata")
    return m


def violao():
    m = Modelo(2, 2, 36)
    m.tubo((3, 4, 0), (8, 7, 12), 1, "preto").tubo((13, 4, 0), (8, 7, 12), 1, "preto").tubo((8, 1, 0), (8, 6, 14), 1, "preto")
    X, Y, Z = m.grade()
    faixa = (Y > 7) & (Y < 11)
    corpo = (((X - 8) / 6.4) ** 2 + ((Z - 9) / 5.6) ** 2 < 1) | (((X - 8) / 4.8) ** 2 + ((Z - 17) / 4.6) ** 2 < 1)
    m.pinta(corpo & faixa, "made")
    m.pinta(corpo & (Y > 10) & (Y < 11), "tinta")
    m.pinta((np.hypot(X - 8, Z - 15) < 2) & (Y > 10) & (Y < 11), "preto")
    m.caixa(5, 11, 7, 11, 12, 8, "made2")
    m.caixa(7, 9, 20, 9, 11, 32, "made").caixa(6, 9, 31, 10, 11, 36, "made2")
    m.caixa(7, 11, 8, 8, 12, 32, "creme")
    return m


def rede(n=1):
    m = Modelo(7, 3, 30)
    W = m.W
    for x in (2, W - 4):
        m.caixa(x, 2, 0, x + 2, 22, 2, "made")
        m.caixa(x, 10, 0, x + 2, 13, 28, "mad")
    m.caixa(2, 11, 0, W - 2, 13, 2, "made")
    X, Y, Z = m.grade()
    t = (X - W / 2) / (W / 2 - 6)
    fundo = 7 + 15 * t ** 2
    largo = 9.5 * np.sqrt(np.clip(1 - t ** 4 * .85, 0, 1))
    aba = fundo + 5.5 * (np.abs(Y - 12) / 9.5) ** 2
    pano = (np.abs(t) <= 1) & (np.abs(Y - 12) < largo) & (Z > aba) & (Z < aba + 1.8)
    m.pinta(pano, "tintal")
    m.troca("tintal", "creme", (np.floor(X / 3) % 4 == 0) & (np.floor(Y) > 0))
    franja = (np.abs(t) < .8) & (np.abs(np.abs(Y - 12) - largo + .3) < 1) & (Z > aba - 3) & (Z < aba + 1) & (np.floor(X) % 2 == 0)
    m.pinta(franja, "creme")
    m.tubo((7, 12, 22), (3, 12, 27), .8, "creme").tubo((W - 7, 12, 22), (W - 3, 12, 27), .8, "creme")
    return m


# ------------------------------------------------------------------ escritório
def mesa_pc(n=4):
    q = []
    for f in range(n):
        m = Modelo(5, 5, 34)
        W = m.W
        m.caixa(1, 1, 0, 4, 20, 13, "tinta").caixa(W - 12, 1, 0, W - 1, 20, 13, "tinta")
        m.caixa(W - 11, 20, 1, W - 2, 21, 6, "tinta").caixa(W - 11, 20, 7, W - 2, 21, 12, "tinta")
        m.caixa(W - 8, 21, 3, W - 5, 22, 4, "ouro").caixa(W - 8, 21, 9, W - 5, 22, 10, "ouro")
        m.caixa(0, 0, 13, W, 22, 15, "tinta")
        m.caixa(16, 4, 15, 24, 9, 16, "preto").caixa(19, 5, 16, 21, 7, 19, "preto")
        m.caixa(8, 5, 18, 32, 8, 34, "preto")
        m.caixa(9, 7, 19, 31, 8, 33, "cod0")
        rng = np.random.default_rng(11)
        for j in range(6):
            z = 31 - j * 2
            x = 10 + int(rng.integers(0, 3)) * 2
            for _ in range(2):
                w = int(rng.integers(3, 8))
                c = ["led1", "led2", "led3", "led4", "led5"][int(rng.integers(5))]
                if j < 5 or f % 2 == 0:
                    m.caixa(x, 7, z, min(x + w, 30), 8, z + 1, c)
                x += w + 1
        m.caixa(10 + f * 3, 7, 20, 13 + f * 3, 8, 21, "luzb")
        m.caixa(11, 13, 15, 26, 18, 16, "cinzae")
        X, Y, Z = m.grade()
        m.troca("cinzae", "branco", (Z > 15) & (np.floor(X) % 2 == 0) & (np.floor(Y) % 2 == 1) & (Y > 13) & (Y < 18))
        m.caixa(29, 14, 15, 31, 17, 16, "branco")
        m.cil(35, 13, 2.2, 15, 19, "verm")
        m.caixa(2, 5, 15, 5, 8, 18, "barro").esf(3.5, 6.5, 20.5, 2.8, "folha2")
        # banquinho de rodinha
        m.caixa(12, 31, 0, 28, 33, 1, "preto").caixa(19, 25, 0, 21, 39, 1, "preto")
        m.cil(20, 32, 1.2, 1, 7, "cinzae")
        m.redonda(13, 25, 6, 27, 39, 10, "tintal", 2)
        q.append(m)
    return q


def escrivaninha():
    m = Modelo(5, 2, 15)
    pes(m, 1, 1, 39, 15, 13, "made", 2)
    m.caixa(0, 0, 13, 40, 16, 15, "tinta")
    m.caixa(26, 2, 6, 38, 15, 13, "tinta")
    m.caixa(27, 15, 7, 37, 16, 12, "tinta").caixa(31, 15, 9, 33, 16, 10, "ouro")
    return m


def cadeira():
    m = Modelo(2, 2, 22)
    pes(m, 2, 2, 14, 14, 8, "made")
    m.caixa(2, 2, 7, 14, 14, 9, "mad")
    m.redonda(2, 3, 8, 14, 14, 11, "tintal", 1.5)
    m.caixa(2, 2, 9, 4, 4, 22, "mad").caixa(12, 2, 9, 14, 4, 22, "mad")
    m.caixa(4, 2, 19, 12, 4, 21, "mad").caixa(4, 2, 14, 12, 4, 16, "mad")
    return m


def cadeira_gamer():
    m = Modelo(2, 2, 28)
    m.caixa(2, 7, 0, 14, 9, 1, "preto").caixa(7, 2, 0, 9, 14, 1, "preto")
    m.cil(8, 8, 1.4, 1, 7, "cinzae")
    m.redonda(1, 2, 6, 15, 15, 10, "preto2", 1.5)
    m.redonda(4, 4, 7, 12, 15.5, 11, "tintal", 1.5)
    m.redonda(1.5, 1, 9, 14.5, 5, 28, "preto2", 2)
    m.redonda(4.5, 2, 10, 11.5, 6, 27, "tintal", 1.5)
    m.caixa(0, 5, 10, 2, 12, 14, "preto2").caixa(14, 5, 10, 16, 12, 14, "preto2")
    return m


# ------------------------------------------------------------------ cozinha
def geladeira():
    m = Modelo(3, 3, 44)
    m.redonda(1, 1, 1, 23, 22, 44, "tintal", 2)
    m.caixa(2, 2, 0, 22, 20, 2, "preto")
    m.caixa(1, 21, 27, 23, 22, 28, "cinzae")
    m.caixa(1, 21, 3, 23, 22, 4, "cinzae")
    m.caixa(4, 22, 14, 6, 23, 25, "prata").caixa(4, 22, 30, 6, 23, 38, "prata")
    m.caixa(14, 22, 34, 18, 23, 38, "amar").caixa(11, 22, 20, 14, 23, 23, "rosa").caixa(17, 22, 17, 19, 23, 19, "led1")
    return m


def fogao(n=4):
    q = []
    for f in range(n):
        m = Modelo(3, 3, 32)
        m.caixa(1, 1, 1, 23, 21, 17, "tinta").caixa(2, 2, 0, 22, 20, 1, "preto")
        m.caixa(1, 1, 17, 23, 22, 18, "preto2")
        m.caixa(3, 21, 3, 21, 22, 12, "preto").caixa(5, 21, 5, 19, 22, 10, "fogo3").caixa(5, 21, 9, 19, 22, 10, "fogo2")
        m.caixa(4, 22, 12, 20, 23, 13, "prata")
        for x in (4, 9, 14, 19):
            m.caixa(x, 21, 14, x + 2, 22, 16, "verm" if x == 9 else "prata")
        m.caixa(1, 1, 18, 23, 2, 24, "tinta")
        m.cil(7, 15, 3.6, 18, 19, "led3" if f % 2 else "fogo2")
        m.cil(7, 14, 4.6, 19, 25, "verm").cil(7, 14, 3.8, 24, 25, "laranja")
        m.caixa(0, 13, 22, 3, 15, 23, "preto")
        m.cil(17, 8, 3.8, 18, 21, "preto").caixa(16, 11, 19, 18, 18, 20, "made")
        # vapor
        for i in range(2):
            h = (f + i * 2) % 4
            m.esf(6 + i * 3 + np.sin(h * 1.6), 14, 27 + h * 1.1, 1.3 - h * .15, "brancol")
        q.append(m)
    return q


def balcao():
    m = Modelo(4, 3, 26)
    m.caixa(1, 1, 2, 31, 21, 17, "tinta").caixa(2, 2, 0, 30, 19, 2, "preto")
    m.caixa(0, 0, 17, 32, 23, 19, "creme")
    m.caixa(2, 21, 4, 15, 22, 15, "tinta").caixa(17, 21, 4, 30, 22, 15, "tinta")
    m.caixa(12, 22, 9, 14, 23, 13, "ouro").caixa(18, 22, 9, 20, 23, 13, "ouro")
    m.caixa(17, 5, 17, 29, 17, 19, "prata").caixa(18, 6, 17, 28, 16, 19, None).caixa(18, 6, 16, 28, 16, 17, "cinza")
    m.caixa(22, 2, 19, 24, 4, 25, "prata").caixa(22, 4, 24, 24, 9, 25, "prata")
    return m


def mesa_jantar():
    m = Modelo(5, 4, 16)
    pes(m, 2, 2, 38, 30, 14, "made", 3)
    m.caixa(0, 0, 14, 40, 32, 16, "tinta")
    return m


def mesa_redonda():
    m = Modelo(4, 4, 15)
    m.cil(16, 16, 8, 0, 2, "made").cil(16, 16, 2, 2, 13, "made")
    m.cil(16, 16, 15.6, 13, 15, "tinta")
    return m


def banqueta():
    m = Modelo(2, 2, 15)
    for x, y in ((4, 4), (12, 4), (4, 12), (12, 12)):
        m.tubo((x, y, 0), (8 + (x - 8) * .6, 8 + (y - 8) * .6, 12), .9, "made")
    m.cil(8, 8, 6, 11, 14, "tintal")
    return m


# ------------------------------------------------------------------ miudezas (cabem em cima dos móveis)
def filtro_barro():
    m = Modelo(1, 1, 17)
    m.cil(4, 4, 3.7, 0, 8, "barro").cil(4, 4, 3.9, 8, 9, "barro2").cil(4, 4, 3.4, 9, 14, "barro", 3).cil(4, 4, 3.4, 14, 15, "barro2")
    m.cil(4, 4, 1, 15, 17, "barro2")
    m.caixa(3, 7, 2, 5, 8, 4, "azul")
    return m


def cafeteira():
    m = Modelo(1, 1, 13)
    m.caixa(1, 1, 0, 7, 7, 2, "preto").caixa(1, 1, 2, 7, 3, 10, "tinta").caixa(1, 1, 9, 7, 7, 13, "tinta")
    m.cil(4, 5, 2, 2, 6, "made").caixa(3, 6, 10, 5, 7, 11, "ledv")
    return m


def vasinho():
    m = Modelo(1, 1, 12)
    m.cil(4, 4, 2.2, 0, 5, "tinta", 3.2)
    m.esf(4, 4, 7.5, 3.6, "folha", 3.6, 3.2)
    m.esf(5.5, 5, 10, 1.6, "folha2")
    return m


def livros_mesa():
    m = Modelo(1, 1, 9)
    m.caixa(0, 1, 0, 8, 7, 2, "verm").caixa(1, 1, 2, 8, 7, 4, "azul").caixa(0, 2, 4, 7, 7, 6, "amar")
    m.caixa(2, 3, 6, 5, 6, 8, "creme").caixa(5, 4, 7, 6, 5, 8, "creme")
    return m


def globo():
    m = Modelo(1, 1, 14)
    m.cil(4, 4, 2.6, 0, 1, "made").cil(4, 4, .8, 1, 4, "ouro")
    m.esf(4, 4, 8, 3.9, "azul", 3.9, 4.2)
    X, Y, Z = m.grade()
    m.troca("azul", "folha2", np.sin(X * 1.3 + Z * .7) + np.sin(Y * 1.1 - Z * .9) > .7)
    m.cil(4, 4, .8, 12, 13, "ouro")
    return m


def vela(n=3):
    q = []
    for f in range(n):
        m = Modelo(1, 1, 12)
        m.cil(4, 4, 3, 0, 1, "ouro").cil(4, 4, 1.8, 1, 6, "creme")
        m.caixa(3, 3, 6, 5, 5, 8, "fogo2").caixa(3 + f % 2, 3, 8, 4 + f % 2, 4, 9 + (f == 1), "fogo1")
        q.append(m)
    return q


def abajur_mesa():
    m = Modelo(1, 1, 16)
    m.cil(4, 4, 2.6, 0, 2, "made").cil(4, 4, .9, 2, 8, "ouro")
    m.cil(4, 4, 4, 7, 14, "tintabri", 2.6).cil(4, 4, 2.8, 6.4, 8, "luzb")
    return m


def caneca():
    m = Modelo(1, 1, 9)
    m.cil(3.5, 4, 2.3, 0, 4, "tinta").cil(3.5, 4, 1.5, 3, 4, "made2").caixa(5, 3, 1, 7, 5, 3, "tinta")
    return m


def notebook():
    m = Modelo(2, 1, 12)
    m.caixa(2, 0, 0, 14, 8, 1, "cinza").caixa(3, 2, 0, 13, 6, 1, "preto2")
    m.caixa(2, 0, 1, 14, 1, 10, "cinza").caixa(3, 1, 2, 13, 2, 9, None)
    X, Y, Z = m.grade()
    m.pinta((Y < 1) & (X > 3) & (X < 13) & (Z > 2) & (Z < 9), "cod0")
    for z, a, b, c in ((8, 4, 9, "led1"), (6, 5, 11, "led2"), (4, 4, 8, "led4"), (3, 9, 12, "led3")):
        m.caixa(a, 0, z, b, 1, z + 1, c)
    return m


def ursinho():
    m = Modelo(1, 1, 12)
    m.esf(4, 4, 3.2, 3.2, "pelo", 3, 3.3).esf(4, 4, 7.8, 2.9, "pelo", 2.8, 2.7)
    m.caixa(1, 3, 9, 3, 5, 12, "pelo").caixa(5, 3, 9, 7, 5, 12, "pelo")
    m.caixa(1, 5, 0, 3, 8, 2, "pelo").caixa(5, 5, 0, 7, 8, 2, "pelo")
    m.caixa(3, 6, 6, 5, 7, 8, "creme").caixa(3, 6, 8, 3, 7, 9, "preto")
    m.v[2, 6, 8] = m.v[5, 6, 8] = __import__("vox").IDX["preto"]
    m.v[3, 7, 7] = m.v[4, 7, 7] = __import__("vox").IDX["preto"]
    return m


def flores_mesa():
    m = Modelo(1, 1, 15)
    m.cil(4, 4, 1.8, 0, 6, "azul", 2.6)
    for x, y, z in ((2.5, 5, 10), (5.5, 3, 11), (4, 5.5, 13), (5.6, 5.8, 9)):
        m.tubo((4, 4, 5), (x, y, z), .6, "folha").esf(x, y, z, 1.7, "tintal")
    return m


# ------------------------------------------------------------------ plantas
def costela():
    m = Modelo(2, 2, 40)
    m.cil(8, 8, 4.6, 0, 9, "tinta", 6).cil(8, 8, 5, 8, 9, "terra")
    X, Y, Z = m.grade()
    dirs = [(1, .2, 26, 7.0), (-.9, .5, 29, 6.6), (.2, 1, 22, 6.6), (-.3, -1, 32, 6.4), (.6, -.8, 24, 6), (-.7, -.4, 20, 6), (.5, .7, 34, 6)]
    for i, (dx, dy, z, r) in enumerate(dirs):
        cx, cy = 8 + dx * 4.2, 8 + dy * 4.2
        m.tubo((8, 8, 8), (cx, cy, z), .8, "folhae")
        u = (X - cx) * dx + (Y - cy) * dy
        w = -(X - cx) * dy + (Y - cy) * dx
        folha = (u / r) ** 2 + (w / (r * .72)) ** 2 < 1
        plano = np.abs(Z - (z + 2 - u * .55 - np.abs(w) * .25)) < 1.1
        corte = (np.floor(u + 30) % 4 < 1) & (np.abs(w) > r * .3)
        m.pinta(folha & plano & ~corte, "folha" if i % 2 else "folha2")
    return m


def cacto():
    m = Modelo(2, 2, 38)
    m.cil(8, 8, 4.4, 0, 8, "barro", 5.6).cil(8, 8, 4.8, 7, 8, "terra")
    m.cil(8, 8, 3.4, 8, 33, "cacto").esf(8, 8, 33, 3.4, "cacto")
    m.tubo((8, 8, 17), (14, 8, 18), 2, "cacto").tubo((13.4, 8, 18), (13.4, 8, 27), 2, "cacto")
    m.tubo((8, 8, 22), (2.4, 8, 23), 1.9, "cacto").tubo((2.6, 8, 23), (2.6, 8, 29), 1.9, "cacto")
    X, Y, Z = m.grade()
    m.troca("cacto", "cactol", (np.floor(X + Y * 2) % 5 == 0) & (np.floor(Z) % 3 == 0))
    m.esf(8, 8, 37, 1.9, "tintal").esf(13.4, 8, 29.4, 1.4, "tintal")
    return m


def girassol():
    m = Modelo(2, 2, 36)
    m.cil(8, 8, 4.4, 0, 8, "barro", 5.4).cil(8, 8, 4.6, 7, 8, "terra")
    m.tubo((8, 8, 8), (8, 8, 28), .9, "folha")
    m.esf(11, 8, 15, 3, "folha", 1.6, 1.4).esf(5, 9, 19, 3, "folha2", 1.6, 1.4)
    X, Y, Z = m.grade()
    r = np.hypot(X - 8, Z - 28)
    a = np.arctan2(Z - 28, X - 8)
    m.pinta((r < 6.4 + .9 * np.cos(a * 9)) & (Y > 8) & (Y < 10), "tinta")
    m.pinta((r < 3.2) & (Y > 9) & (Y < 11), "made")
    return m


def arvore():
    m = Modelo(4, 4, 76)
    m.tubo((16, 16, 0), (16, 16, 40), 3, "made")
    m.tubo((16, 16, 26), (23, 17, 38), 1.6, "made").tubo((16, 16, 28), (9, 15, 40), 1.6, "made")
    for x, y, z in ((13, 19, 1), (19, 13, 1), (20, 19, 1)):
        m.esf(x, y, z, 2.4, "made", 2.4, 2)
    rng = np.random.default_rng(2)
    X, Y, Z = m.grade()
    copa = np.zeros(m.v.shape, bool)
    for cx, cy, cz, r in ((16, 16, 60, 12), (8, 16, 49, 8), (24, 17, 48, 8), (16, 24, 48, 8), (16, 8, 50, 8), (16, 16, 48, 11), (12, 20, 56, 9), (21, 13, 57, 9)):
        copa |= ((X - cx) ** 2 + (Y - cy) ** 2 + ((Z - cz) * 1.1) ** 2) < r * r
    ruido = rng.random(m.v.shape)
    casca = np.zeros_like(copa)
    m.pinta(copa & ((ruido > .06)), "tintal")
    return m


def arbusto():
    m = Modelo(2, 2, 19)
    m.esf(8, 8, 6, 7.6, "tintal", 7.6, 7.6).esf(5.5, 9.5, 10.5, 4.6, "tintal").esf(10.5, 6, 12, 5, "tintal")
    X, Y, Z = m.grade()
    r = np.random.default_rng(9).random(m.v.shape)
    m.troca("tintal", "rosa", r > .985)
    return m


def flores():
    m = Modelo(2, 2, 13)
    rng = np.random.default_rng(4)
    for i in range(9):
        x, y = 2 + (i % 3) * 5 + rng.random() * 2.5, 2 + (i // 3) * 5 + rng.random() * 2.5
        h = 5 + rng.random() * 5
        m.tubo((x, y, 0), (x, y, h), .6, "folha")
        m.esf(x + 1, y, h * .4, 1.4, "folha2")
        m.esf(x, y, h + 1, 1.7, "tintal" if i % 3 else "brancol").esf(x, y, h + 2, .7, "amar")
    return m


def pedra():
    m = Modelo(2, 2, 12)
    m.esf(7, 8, 3, 6.6, "pedra", 6, 6).esf(12, 11, 1.5, 3.6, "pedra2", 3.6, 4)
    X, Y, Z = m.grade()
    m.troca("pedra", "folha2", Z > 7.6)
    return m


# ------------------------------------------------------------------ jardim
def banco():
    m = Modelo(5, 2, 20)
    for x in (3, 34):
        m.caixa(x, 2, 0, x + 3, 14, 8, "cinzae").caixa(x, 1, 8, x + 3, 3, 18, "cinzae")
    for y in (4, 8, 12):
        m.caixa(0, y, 8, 40, y + 3, 10, "tinta")
    for z in (11, 15):
        m.caixa(0, 2, z, 40, 4, z + 3, "tinta")
    return m


def fogueira(n=4):
    q = []
    for f in range(n):
        m = Modelo(3, 3, 24)
        for i in range(9):
            a = i / 9 * 2 * np.pi
            m.esf(12 + np.cos(a) * 8.5, 12 + np.sin(a) * 8.5, 1.4, 2.8, "pedra" if i % 2 else "pedra2", 2.8, 2.6)
        m.tubo((6, 8, 1), (17, 15, 5), 1.6, "made").tubo((17, 7, 1), (8, 17, 5), 1.6, "mad").tubo((12, 18, 1), (12, 8, 5), 1.6, "made2")
        X, Y, Z = m.grade()
        t = f / n * 2 * np.pi
        def chama(r, h, c, k):
            zz = np.clip((Z - 3) / h, 0, 1)
            cx = 12 + np.sin(t + zz * 4 + k) * zz * 2.2
            cy = 12 + np.cos(t * 1 + zz * 3 + k) * zz * 1.6
            rr = r * (1 - zz) ** .7 * (1 + .18 * np.sin(t * 2 + k + zz * 5))
            m.pinta((Z > 3) & (Z < 3 + h) & ((X - cx) ** 2 + (Y - cy) ** 2 < rr * rr), c)
        chama(5.4, 17 + 2 * np.sin(t), "fogo3", 0)
        # as camadas claras ficam do lado de quem olha
        zz = np.clip((Z - 3) / 13, 0, 1)
        fr = (m.v == __import__("vox").IDX["fogo3"])
        lado = (X - 12) - (Y - 12)
        m.pinta(fr & (np.abs(lado - np.sin(t + zz * 4) * 2) < 5 * (1 - zz) ** .8) & (Z < 14), "fogo2")
        m.pinta(fr & (np.abs(lado - np.sin(t + zz * 4) * 2) < 2.8 * (1 - zz * 1.5).clip(0)) & (Z < 10), "fogo1")
        q.append(m)
    return q


def cerca():
    m = Modelo(4, 1, 17)
    for x in (2, 10, 18, 26):
        m.caixa(x, 2, 0, x + 4, 5, 14, "tinta").caixa(x + 1, 2, 14, x + 3, 5, 16, "tinta")
    m.caixa(0, 5, 4, 32, 6, 6, "tinta").caixa(0, 5, 10, 32, 6, 12, "tinta")
    return m


def poste():
    m = Modelo(2, 2, 58)
    m.cil(8, 8, 4, 0, 3, "preto").cil(8, 8, 1.4, 3, 44, "preto2").cil(8, 8, 2.4, 20, 22, "preto")
    m.caixa(3, 7, 40, 13, 9, 41, "preto2")
    m.cil(8, 8, 3, 43, 45, "preto").cil(8, 8, 3.6, 45, 53, "luzq", 4.6).cil(8, 8, 5.6, 53, 55, "preto").cil(8, 8, 3, 55, 57, "preto", 1)
    return m


def lago(n=4):
    q = []
    for f in range(n):
        m = Modelo(6, 5, 7)
        X, Y, Z = m.grade()
        r = ((X - 24) / 22) ** 2 + ((Y - 20) / 18) ** 2 + .07 * np.sin(np.arctan2(Y - 20, X - 24) * 3)
        m.pinta((r < 1) & (Z < 2), "agua")
        onda = np.sin(np.hypot(X - 20, Y - 22) * .9 - f / n * 2 * np.pi)
        m.troca("agua", "ceu", (onda > .82) & (r < .72) & (Z > 1))
        for i in range(19):
            a = i / 19 * 2 * np.pi
            k = 1 / np.sqrt(1 + .07 * np.sin(a * 3)) if i else 1
            m.esf(24 + np.cos(a) * 20.2 * k, 20 + np.sin(a) * 16.4 * k, 1.2, 2.7 + (i * 7 % 3) * .35, "pedra" if i % 3 else "pedra2", None, 2.6)
        m.pinta((np.hypot(X - 33, Y - 14) < 3.6) & (Z > 2) & (Z < 3) & ~((X > 33) & (np.abs(Y - 14) < 1)), "folha2")
        m.pinta((np.hypot(X - 17, Y - 27) < 2.8) & (Z > 2) & (Z < 3) & ~((X > 17) & (np.abs(Y - 27) < 1)), "folha")
        m.esf(33, 14, 4, 1.6, "rosa", 1.6, 1.4)
        t = f / n * 2 * np.pi
        px, py = 22 + np.cos(t) * 5, 18 + np.sin(t) * 4
        m.pinta((np.hypot((X - px), (Y - py)) < 1.7) & (Z > 1) & (Z < 3), "laranja")
        q.append(m)
    return q


# ------------------------------------------------------------------ diversão
def fliperama(n=4):
    q = []
    for f in range(n):
        m = Modelo(3, 3, 46)
        m.caixa(2, 2, 0, 22, 18, 44, "tinta")
        m.caixa(4, 18, 0, 20, 20, 14, "preto2")
        m.caixa(2, 16, 14, 22, 23, 17, "preto2")
        m.caixa(3, 13, 19, 21, 18, 36, None)
        m.caixa(3, 12, 19, 21, 13, 36, "preto")
        X, Y, Z = m.grade()
        t = (Y > 12) & (Y < 13) & (X > 5) & (X < 19) & (Z > 21) & (Z < 34)
        m.pinta(t, "cod0")
        k = f / n * 2 * np.pi
        m.pinta(t & (np.abs(X - 12 - 4 * np.sin(k)) < 1.6) & (Z < 24), "led1")
        for i in range(4):
            for j in range(2):
                m.pinta(t & (np.abs(X - 7.5 - i * 3 - (f % 2)) < 1) & (np.abs(Z - 32 + j * 3) < 1), ["led2", "led4"][j])
        m.pinta(t & (np.abs(X - 12) < .6) & (np.abs(Z - 25 - f * 1.5) < 1), "luzb")
        m.caixa(2, 16, 36, 22, 20, 43, "ledv" if f % 2 else "led4")
        m.troca("ledv", "luzb", (Z > 38) & (Z < 41) & (np.floor(X) % 3 != 0) & (X > 4) & (X < 20) & (Y > 19))
        m.troca("led4", "ledv", (Z > 38) & (Z < 41) & (np.floor(X) % 3 != 0) & (X > 4) & (X < 20) & (Y > 19) & (f % 2 == 0))
        m.caixa(6, 18, 17, 7, 19, 21, "prata").esf(6.5, 18.5, 21, 1.4, "verm")
        m.caixa(12, 19, 17, 14, 21, 18, "led1").caixa(15, 18, 17, 17, 20, 18, "led2").caixa(18, 19, 17, 20, 21, 18, "led4")
        m.caixa(10, 20, 5, 14, 21, 9, "cinza").caixa(11, 21, 6, 12, 22, 8, "ledv")
        q.append(m)
    return q


def aquario(n=4):
    q = []
    for f in range(n):
        m = Modelo(4, 2, 32)
        m.caixa(1, 1, 0, 31, 15, 12, "mad").caixa(0, 0, 12, 32, 16, 13, "madc")
        veios(m)
        m.caixa(3, 15, 2, 15, 16, 10, "mad2").caixa(17, 15, 2, 29, 16, 10, "mad2")
        m.caixa(13, 15, 6, 14, 16, 8, "ouro").caixa(18, 15, 6, 19, 16, 8, "ouro")
        m.caixa(1, 1, 13, 31, 15, 15, "amar")
        m.caixa(1, 1, 15, 31, 15, 28, "aguav")
        m.caixa(0, 0, 28, 32, 16, 30, "preto").caixa(3, 3, 30, 29, 13, 31, "led3")
        for x, y, h in ((5, 5, 8), (8, 10, 6), (26, 6, 9), (22, 11, 5)):
            for z in range(h):
                m.caixa(x + (z + f) // 2 % 2, y, 15 + z, x + 1 + (z + f) // 2 % 2, y + 1, 16 + z, "led1" if h > 6 else "verde")
        m.esf(16, 8, 16, 3, "pedra", 3, 2.6)
        t = f / n * 2 * np.pi
        for cx, z, c, s in ((16 + 8 * np.sin(t), 23, "led2", np.cos(t)), (15 - 8 * np.sin(t + 1), 20, "fogo2", -np.cos(t + 1))):
            m.caixa(cx - 1.5, 11, z, cx + 1.5, 13, z + 2, c)
            lado = -2.5 if s > 0 else 1.5
            m.caixa(cx + lado, 11, z, cx + lado + 1, 13, z + 1, "led4")
        q.append(m)
    return q


def piano():
    m = Modelo(5, 3, 32)
    m.caixa(1, 1, 0, 39, 10, 30, "tinta").caixa(0, 0, 30, 40, 12, 32, "tinta")
    m.caixa(1, 10, 13, 39, 17, 15, "tinta")
    m.caixa(2, 10, 15, 38, 16, 16, "branco")
    X, Y, Z = m.grade()
    m.troca("branco", "preto", (Z > 15) & (Y < 13) & (np.isin(np.floor(X - 2) % 7, (1, 2, 4, 5))) & (np.floor(X) % 2 == 0))
    m.caixa(1, 10, 15, 2, 17, 18, "tinta").caixa(38, 10, 15, 39, 17, 18, "tinta")
    m.caixa(2, 14, 0, 4, 17, 13, "tinta").caixa(36, 14, 0, 38, 17, 13, "tinta")
    m.caixa(12, 10, 20, 28, 11, 28, "creme")
    m.troca("creme", "cinzae", (np.floor(Z) % 3 == 0) & (Y > 10) & (X > 13) & (X < 27))
    m.caixa(5, 4, 32, 8, 7, 32, "ouro")
    return m


def banheira():
    m = Modelo(6, 4, 17)
    m.redonda(1, 2, 2, 47, 30, 15, "tintal", 6)
    X, Y, Z = m.grade()
    dentro = ((np.maximum(np.abs(X - 24) - 15, 0)) ** 2 + (np.maximum(np.abs(Y - 16) - 5, 0)) ** 2 < 36) & (Z > 6)
    m.pinta(dentro, None)
    m.pinta(dentro & (Z < 11), "agua")
    for x, y in ((6, 6), (41, 6), (6, 25), (41, 25)):
        m.esf(x, y, 1.4, 2, "ouro")
    r = np.random.default_rng(6)
    for _ in range(26):
        a, b = r.uniform(12, 37), r.uniform(8, 25)
        m.esf(a, b, 11, r.uniform(1.4, 3), "brancol", None, 1.8)
    m.caixa(44, 14, 14, 46, 18, 21, "ouro")
    m.esf(33, 20, 13, 1.8, "amar", 1.6, 1.5).esf(34, 20.6, 15, 1.2, "amar")
    return m


def gato(n=4):
    q = []
    for f in range(n):
        m = Modelo(3, 3, 18)
        m.cil(12, 12, 11.6, 0, 4, "azule").cil(12, 12, 9.6, 3, 4, "creme")
        inc = [0, .4, .7, .4][f]
        m.esf(11, 11, 6, 8.2, "pelo", 7.4, 5 + inc)
        X, Y, Z = m.grade()
        m.troca("pelo", "peloe", (np.floor(X + Y * .3) % 5 == 0) & (Z > 7))
        m.esf(17, 16, 7.6, 4.2, "pelo", 4, 3.8)
        for x in (14.5, 19.5):
            m.tubo((x, 15.5, 10), (x, 15.5, 13), 1.1, "pelo")
        m.esf(17.5, 19.4, 6.6, 1.5, "brancol", 1.2, 1.1)
        m.caixa(17, 20, 7, 18, 21, 8, "nariz")
        m.caixa(14, 19, 8, 16, 20, 9, "preto").caixa(20, 17, 8, 21, 19, 9, "preto")
        m.tubo((4, 14, 5), (8, 19, 5), 1.7, "pelo").tubo((8, 19, 5), (13, 20.5, 5), 1.6, "brancol")
        q.append(m)
    return q


# ------------------------------------------------------------------ parede (z começa em 0 na altura escolhida)
def janela(w=4, h=34, redonda=False):
    m = Modelo(w * U, 4, h, True)
    X, Y, Z = m.grade()
    W = m.W
    if redonda:
        r = np.hypot(X - W / 2, Z - h / 2)
        m.pinta((r < W / 2) & (Y < 3), "tinta").pinta((r < W / 2 - 2.6) & (Y > 1), None)
        m.pinta((r < W / 2 - 2.6) & (Y < 1), "jan1")
        m.pinta((r < W / 2 - 2) & (Y > 1) & (Y < 2) & ((np.abs(X - W / 2) < 1) | (np.abs(Z - h / 2) < 1)), "tinta")
    else:
        m.caixa(1, 0, 2, W - 1, 3, h, "tinta").caixa(3, 1, 5, W - 3, 3, h - 2, None)
        m.caixa(3, 0, 5, W - 3, 1, h - 2, "jan1")
        m.caixa(W // 2 - 1, 1, 5, W // 2 + 1, 2, h - 2, "tinta").caixa(3, 1, h // 2 + 3, W - 3, 2, h // 2 + 5, "tinta")
        m.caixa(0, 0, 0, W, 4, 3, "tinta")
    return m


def janelao():
    m = Modelo(7 * U, 4, 42, True)
    W = m.W
    m.caixa(1, 0, 0, W - 1, 3, 40, "tinta").caixa(3, 1, 3, W - 3, 3, 38, None).caixa(3, 0, 3, W - 3, 1, 38, "jan1")
    for x in (19, 37):
        m.caixa(x, 1, 3, x + 1, 2, 38, "tinta")
    m.caixa(3, 1, 27, W - 3, 2, 28, "tinta")
    m.caixa(0, 1, 40, W, 3, 41, "ouro")
    X, Y, Z = m.grade()
    cort = ((X < 9 - (Z < 16) * 1.5) | (X > W - 9 + (Z < 16) * 1.5)) & (Y > 1) & (Y < 4 - (np.floor(X) % 3 == 0)) & (Z < 41) & (Z > 1)
    m.pinta(cort, "brancol")
    return m


def _quadro(w, h, pintor, moldura="tinta"):
    m = Modelo(w * U, 2, h, True)
    m.caixa(0, 0, 0, m.W, 2, h, moldura).caixa(2, 1, 2, m.W - 2, 2, h - 2, None)
    X, Y, Z = m.grade()
    dentro = (Y < 1) & (X > 2) & (X < m.W - 2) & (Z > 2) & (Z < h - 2)
    pintor(m, X, Z, dentro)
    return m


def quadro_sertao():
    def p(m, X, Z, d):
        m.pinta(d, "laranja").pinta(d & (Z > 17), "rosa").pinta(d & (np.hypot(X - 21, Z - 13) < 4.4), "amar")
        m.pinta(d & (Z < 9 + 2 * np.sin(X * .3)), "tijolo").pinta(d & (Z < 6 + 1.5 * np.sin(X * .25 + 2)), "made")
        m.pinta(d & (np.abs(X - 9.5) < 1.1) & (Z < 17) & (Z > 4), "verde")
        m.pinta(d & (((np.abs(X - 6.5) < 1) & (Z > 9) & (Z < 14)) | ((np.abs(Z - 9.5) < 1) & (X > 6) & (X < 10)) | ((np.abs(X - 12.5) < 1) & (Z > 11) & (Z < 16)) | ((np.abs(Z - 11.5) < 1) & (X > 9) & (X < 13))), "verde")
    return _quadro(4, 24, p)


def quadro_mar():
    def p(m, X, Z, d):
        m.pinta(d, "ceu").pinta(d & (Z < 12), "azul").pinta(d & (Z < 12) & ((np.floor(X + Z * 3) % 7) < 2), "agua")
        m.pinta(d & (Z < 6 + np.sin(X * .4)), "amar")
        m.pinta(d & (np.abs(X - 15) < (20 - Z) * .5) & (Z > 11) & (Z < 20) & (X > 15), "branco").pinta(d & (np.abs(X - 15) < 5) & (np.abs(Z - 10.5) < 1), "verm")
    return _quadro(3, 24, p)


def poster_musica():
    def p(m, X, Z, d):
        m.pinta(d, "tinta").pinta(d & (np.hypot(X - 12, Z - 19) < 6.4), "preto").pinta(d & (np.hypot(X - 12, Z - 19) < 2.4), "amar")
        m.pinta(d & (np.hypot(X - 12, Z - 19) > 4) & (np.hypot(X - 12, Z - 19) < 4.7), "cinzae")
        m.pinta(d & (Z < 10) & (Z > 8) & (X > 5) & (X < 19), "creme").pinta(d & (Z < 7) & (Z > 5) & (X > 8) & (X < 16), "creme")
    return _quadro(3, 32, p, "preto")


def relogio(n=8):
    q = []
    for f in range(n):
        m = Modelo(3 * U, 3, 22, True)
        X, Y, Z = m.grade()
        r = np.hypot(X - 12, Z - 11)
        m.pinta((r < 10.6) & (Y < 2), "tinta").pinta((r < 8.4) & (Y > 1), None).pinta((r < 8.4) & (Y < 1), "creme")
        for k in range(12):
            a = k / 12 * 2 * np.pi
            m.pinta((Y < 1) & (np.hypot(X - 12 - np.sin(a) * 7, Z - 11 - np.cos(a) * 7) < (.9 if k % 3 == 0 else .55)), "cinzae")
        a = f / n * 2 * np.pi
        for ang, L in ((a, 6), (.7, 4)):
            for t in np.linspace(0, L, 14):
                m.pinta((Y < 1) & (np.abs(X - 12 - np.sin(ang) * t) < .7) & (np.abs(Z - 11 - np.cos(ang) * t) < .7), "preto")
        m.pinta((Y < 1) & (np.hypot(X - 12, Z - 11) < 1.2), "verm")
        q.append(m)
    return q


def prateleira():
    m = Modelo(5 * U, 7, 15, True)
    m.caixa(0, 0, 3, 40, 7, 5, "tinta").caixa(5, 0, 0, 7, 5, 3, "made").caixa(33, 0, 0, 35, 5, 3, "made")
    livros(m, 3, 16, 1, 5, 5, 8, np.random.default_rng(8))
    m.cil(22, 3.5, 2.2, 5, 9, "barro", 2.8).esf(22, 3.5, 11, 3, "folha2")
    m.caixa(28, 1, 5, 34, 3, 12, "ouro").caixa(29, 2, 6, 33, 3, 11, "rosa")
    m.esf(37, 3.5, 6.6, 1.7, "led4")
    return m


def _varal(w, h, pinta_item):
    m = Modelo(w * U, 2, h, True)
    W = m.W
    X, Y, Z = m.grade()
    corda = h - 2 - 5 * np.sin(np.clip((X % (W / 2)) / (W / 2), 0, 1) * np.pi)
    m.pinta((np.abs(Z - corda) < .8) & (Y < 1), "preto2")
    for i in range(int(W // 6)):
        x = 3 + i * 6
        z = h - 2 - 5 * np.sin((x % (W / 2)) / (W / 2) * np.pi)
        pinta_item(m, i, x, z, X, Y, Z)
    return m


def varal_luzes(n=2):
    def item(f):
        def g(m, i, x, z, X, Y, Z):
            c = ["led4", "led2", "led1", "led3", "led5"][(i + f) % 5]
            m.pinta((np.abs(X - x) < 1.6) & (Z < z) & (Z > z - 4), c)
        return g
    return [_varal(8, 14, item(f)) for f in range(n)]


def bandeirinhas():
    def g(m, i, x, z, X, Y, Z):
        c = ["verm", "amar", "azul", "verde", "rosa", "laranja"][i % 6]
        m.pinta((np.abs(X - x) < 2.6) & (Z < z) & (Z > z - 6 + (2 - np.abs(X - x)).clip(0)) & (Y < 1), c)
    return _varal(8, 16, g)


def neon(mapa, h):
    mapa = [linha2 for linha in mapa for linha2 in ["".join(c * 2 for c in linha)] * 2]
    larg = max(len(s) for s in mapa)
    w = -(-larg // U)
    m = Modelo(w * U, 3, h * 2, True)
    m.frente(mapa, (w * U - larg) // 2, 1, h * 2, {"#": "tintabri"})
    return m


NOTA = ["......#######.", "......#######.", "......##...##.", "......#.....#.", "......#.....#.", "......#.....#.", "......#.....#.", "..#####..####.", ".######.#####.", ".######.#####.", "..####...###.."]
CORACAO = ["..###...###..", ".##.##.##.##.", "##...###...##", "#.....#.....#", "#...........#", "##.........##", ".##.......##.", "..##.....##..", "...##...##...", "....##.##....", ".....###.....", "......#......"]
LUA = ["....####...", "..####.....", ".###.......", ".##......#.", "###.....###", "###......#.", "###........", ".##........", ".###......#", "..####..##.", "....#####.."]


def espelho():
    m = Modelo(2 * U, 3, 34, True)
    X, Y, Z = m.grade()
    o = np.maximum(np.abs(X - 8) - 2, 0) ** 2 / 36 + np.maximum(np.abs(Z - 17) - 11, 0) ** 2 / 36
    m.pinta((o < 1) & (Y < 2), "tinta")
    o2 = np.maximum(np.abs(X - 8) - 2, 0) ** 2 / 17 + np.maximum(np.abs(Z - 17) - 11, 0) ** 2 / 17
    m.pinta((o2 < 1) & (Y > 1), None).pinta((o2 < 1) & (Y < 1), "ceu")
    m.pinta((o2 < 1) & (Y < 1) & ((np.abs(X + Z - 30) < 2) | (np.abs(X + Z - 24) < 1)), "branco")
    return m


def samambaia():
    m = Modelo(2 * U, 10, 30, True)
    m.tubo((8, 5, 29), (3, 5, 20), .6, "creme").tubo((8, 5, 29), (13, 5, 20), .6, "creme").tubo((8, 1, 29), (8, 5, 29), .8, "preto")
    m.cil(8, 5, 3.4, 15, 21, "tinta", 4.4)
    rng = np.random.default_rng(12)
    for i in range(13):
        a = i / 13 * 2 * np.pi
        cx, cy = 8 + np.cos(a) * 6, 5 + np.sin(a) * 4
        fim = rng.uniform(4, 13)
        m.tubo((8 + np.cos(a) * 3, 5 + np.sin(a) * 3, 21), (cx, cy, 19), 1.1, "folha2" if i % 2 else "folha")
        m.tubo((cx, cy, 19), (cx + np.cos(a), cy + np.sin(a), fim), 1, "folha2" if i % 2 else "folha")
    m.esf(8, 5, 21.5, 4.4, "folha", 3.6, 2.4)
    return m


def porta():
    m = Modelo(4 * U, 3, 50, True)
    m.caixa(1, 0, 0, 31, 2, 50, "creme").caixa(4, 0, 0, 28, 2, 47, "tinta")
    for z in (4, 25):
        m.caixa(7, 1, z, 25, 2, z + 18, None).caixa(9, 1, z + 2, 23, 2, z + 16, "tinta")
    m.caixa(24, 2, 22, 27, 3, 25, "ouro")
    return m


# ------------------------------------------------------------------ tapetes
def _tapete(w, d, pintor):
    m = Modelo(w, d, 1)
    X, Y, Z = m.grade()
    pintor(m, X, Y)
    return m


def tapete_redondo():
    def p(m, X, Y):
        r = np.hypot(X - 28, Y - 28)
        m.pinta(r < 28, "tinta").pinta((r < 25) & (r > 22), "creme").pinta((r < 12) & (r > 10), "creme")
    return _tapete(7, 7, p)


def tapete_listrado():
    def p(m, X, Y):
        W, D = m.W, m.D
        m.pinta(X > 0, "tinta").pinta(np.floor(X / 4) % 3 == 0, "creme").pinta(np.floor(X / 2) % 12 == 3, "amar")
        m.pinta(((Y < 1.1) | (Y > D - 1.1)) & (np.floor(X) % 2 == 0), None)
    return _tapete(7, 4, p)


def tapete_losango():
    def p(m, X, Y):
        W, D = m.W, m.D
        m.pinta(X > 0, "tinta")
        b = np.minimum(np.minimum(X, W - X), np.minimum(Y, D - Y))
        m.pinta((b > 2) & (b < 4), "amar").pinta((b > 5) & (b < 6), "creme")
        l = np.abs(X - W / 2) / 1.5 + np.abs(Y - D / 2)
        m.pinta((l < 14) & (b > 6), "creme").pinta(l < 11, "azule").pinta(l < 7, "amar").pinta(l < 4, "verm")
        for cx in (12, W - 12):
            for cy in (11, D - 11):
                m.pinta((np.abs(X - cx) + np.abs(Y - cy) < 3.5), "amar")
    return _tapete(8, 5, p)


def tapete_pelo():
    m = Modelo(6, 5, 2)
    X, Y, Z = m.grade()
    a = np.arctan2(Y - 20, X - 24)
    r = np.hypot((X - 24) / 24, (Y - 20) / 20) + .06 * np.sin(a * 11)
    m.pinta(r < .94, "pelo")
    m.troca("pelo", None, (Z > 1) & (np.random.default_rng(1).random(m.v.shape) < .35))
    return m


def tapete_quadrado():
    def p(m, X, Y):
        k = (np.floor(X / 8) + np.floor(Y / 8)) % 2 == 0
        m.pinta(X > 0, "tinta").pinta(k, "creme")
    return _tapete(6, 6, p)


# ------------------------------------------------------------------ catálogo
# tipo, nome, categoria, função, cor de fábrica e extras:
#   sup: altura da superfície onde cabem miudezas; mini: pode ficar em cima de móvel; vel: quadros por segundo
#   luz: (cor, raio em pixels, x, y, z em blocos); usos: lugares de uso (ação, x, y em passos, z em blocos, para onde olha 0..3)
CATALOGO = [
    ("cama", "Cama de solteiro", "quarto", lambda: cama(3), "#6f8fe0", dict(usos=[("dormir", 1.5, 1.35, 12, 0)])),
    ("cama_casal", "Cama de casal", "quarto", lambda: cama(5, True), "#e58aa0", dict(usos=[("dormir", 1.4, 1.35, 12, 0), ("dormir", 3.6, 1.35, 12, 0)])),
    ("guarda_roupa", "Guarda-roupa", "quarto", guarda_roupa, "#c98f5e", {}),
    ("criado_mudo", "Criado-mudo", "quarto", criado_mudo, "#c98f5e", dict(sup=14)),
    ("comoda", "Cômoda", "quarto", comoda, "#f0e0c4", dict(sup=20)),
    ("penteadeira", "Penteadeira", "quarto", penteadeira, "#f2b8c6", dict(usos=[("olhar", 2, 2.9, 0, 2)])),
    ("sofa", "Sofá", "sala", sofa, "#5fa8a0", dict(usos=[("sentar", 1.75, 1.75, 10, 0), ("sentar", 3.3, 1.75, 10, 0)])),
    ("poltrona", "Poltrona", "sala", poltrona, "#e39a4f", dict(usos=[("sentar", 1.5, 1.75, 10, 0)])),
    ("pufe", "Pufe", "sala", pufe, "#d96b8a", dict(usos=[("sentar", 1, 1, 10, 0)])),
    ("mesa_centro", "Mesa de centro", "sala", mesa_centro, "#d9a066", dict(sup=10)),
    ("tv", "TV com rack", "sala", tv, "", dict(vel=3, luz=("#7fb6ff", 58, 20, 14, 24), liga=True)),
    ("estante", "Estante de livros", "sala", estante, "", dict(usos=[("ler", 2, 2.9, 0, 2)])),
    ("lareira", "Lareira", "sala", lareira, "", dict(vel=9, luz=("#ff9a4a", 96, 20, 16, 10), liga=True)),
    ("abajur_pe", "Abajur de chão", "sala", abajur_pe, "#f6d58a", dict(luz=("#ffd38a", 92, 8, 8, 34), liga=True)),
    ("vitrola", "Vitrola", "música", vitrola, "#d0604f", dict(vel=8, usos=[("dancar", 1.5, 3, 0, 0)])),
    ("caixa_som", "Caixa de som", "música", caixa_som, "#5b4a72", {}),
    ("violao", "Violão", "música", violao, "#e2a35a", dict(usos=[("violao", 1, 2.9, 0, 0)])),
    ("piano", "Piano", "música", piano, "#5a3b34", dict(sup=32, usos=[("piano", 2.5, 3.2, 0, 2)])),
    ("rede", "Rede de descanso", "sala", rede, "#e0584f", dict(usos=[("deitar", 3.5, 1.6, 10, 0)])),
    ("mesa_pc", "Mesa do computador", "escritório", mesa_pc, "#caa07a", dict(vel=2, luz=("#86a8ff", 44, 20, 12, 24), liga=True, usos=[("digitar", 2.5, 3.95, 10, 2)])),
    ("escrivaninha", "Escrivaninha", "escritório", escrivaninha, "#d9a066", dict(sup=15)),
    ("cadeira", "Cadeira", "escritório", cadeira, "#e0584f", dict(usos=[("sentar", 1, 1.15, 11, 0)])),
    ("cadeira_gamer", "Cadeira gamer", "escritório", cadeira_gamer, "#8a63e0", dict(usos=[("sentar", 1, 1.2, 11, 0)])),
    ("geladeira", "Geladeira", "cozinha", geladeira, "#8fd0c8", dict(usos=[("lanche", 1.5, 3.8, 0, 2)])),
    ("fogao", "Fogão", "cozinha", fogao, "#f0ead8", dict(vel=5, luz=("#ff9a4a", 34, 12, 24, 8), usos=[("cozinhar", 1.2, 3.8, 0, 2)])),
    ("balcao", "Pia com balcão", "cozinha", balcao, "#7fa6c9", dict(sup=19)),
    ("mesa_jantar", "Mesa de jantar", "cozinha", mesa_jantar, "#d9a066", dict(sup=16)),
    ("mesa_redonda", "Mesa redonda", "cozinha", mesa_redonda, "#f0e0c4", dict(sup=15)),
    ("banqueta", "Banqueta", "cozinha", banqueta, "#f0b04f", dict(usos=[("sentar", 1, 1, 14, 0)])),
    ("filtro_barro", "Filtro de barro", "miudezas", filtro_barro, "", dict(mini=True)),
    ("cafeteira", "Cafeteira", "miudezas", cafeteira, "#d0604f", dict(mini=True)),
    ("vasinho", "Vasinho", "miudezas", vasinho, "#f0ead8", dict(mini=True)),
    ("flores_mesa", "Vaso de flores", "miudezas", flores_mesa, "#f08fae", dict(mini=True)),
    ("livros_mesa", "Livros e café", "miudezas", livros_mesa, "", dict(mini=True)),
    ("globo", "Globo", "miudezas", globo, "", dict(mini=True)),
    ("vela", "Vela", "miudezas", vela, "", dict(mini=True, vel=6, luz=("#ffb45e", 46, 4, 4, 8), liga=True)),
    ("abajur_mesa", "Abajur de mesa", "miudezas", abajur_mesa, "#ffc27a", dict(mini=True, luz=("#ffd08a", 62, 4, 4, 10), liga=True)),
    ("caneca", "Caneca", "miudezas", caneca, "#6fb7e0", dict(mini=True)),
    ("notebook", "Notebook", "miudezas", notebook, "", dict(mini=True, luz=("#86a8ff", 28, 8, 6, 6), liga=True)),
    ("ursinho", "Ursinho", "miudezas", ursinho, "#c08a5a", dict(mini=True)),
    ("costela", "Costela-de-adão", "plantas", costela, "#f0ead8", {}),
    ("cacto", "Mandacaru", "plantas", cacto, "#ee6f9a", {}),
    ("girassol", "Girassol", "plantas", girassol, "#f6c343", {}),
    ("arvore", "Árvore", "plantas", arvore, "#5bb05a", {}),
    ("arbusto", "Arbusto florido", "plantas", arbusto, "#57a862", {}),
    ("flores", "Canteiro de flores", "plantas", flores, "#f08fae", {}),
    ("banco", "Banco de praça", "jardim", banco, "#c98f5e", dict(usos=[("sentar", 1.6, 1.35, 10, 0), ("sentar", 3.4, 1.35, 10, 0)])),
    ("fogueira", "Fogueira", "jardim", fogueira, "", dict(vel=9, luz=("#ff9440", 110, 12, 12, 8))),
    ("cerca", "Cerca", "jardim", cerca, "#f4efe4", {}),
    ("poste", "Poste de luz", "jardim", poste, "", dict(luz=("#ffdf9a", 104, 8, 8, 48), liga=True)),
    ("lago", "Laguinho", "jardim", lago, "", dict(vel=4)),
    ("pedra", "Pedra", "jardim", pedra, "", {}),
    ("fliperama", "Fliperama", "diversão", fliperama, "#7a5bd6", dict(vel=5, luz=("#c78bff", 50, 12, 20, 28), liga=True, usos=[("jogar", 1.5, 3.7, 0, 2)])),
    ("aquario", "Aquário", "diversão", aquario, "", dict(vel=4, luz=("#6fd0ff", 60, 16, 14, 24), liga=True)),
    ("banheira", "Banheira", "diversão", banheira, "#f4efe8", dict(usos=[("banho", 1.9, 2, 7, 1)])),
    ("gato", "Gatinho dormindo", "diversão", gato, "#e79a4e", dict(vel=2.5)),
    ("tapete_redondo", "Tapete redondo", "tapetes", tapete_redondo, "#e08a6a", dict(tapete=True)),
    ("tapete_listrado", "Tapete listrado", "tapetes", tapete_listrado, "#5a8fc0", dict(tapete=True)),
    ("tapete_losango", "Tapete de losango", "tapetes", tapete_losango, "#c0504a", dict(tapete=True)),
    ("tapete_quadrado", "Tapete xadrez", "tapetes", tapete_quadrado, "#7fb59a", dict(tapete=True)),
    ("tapete_pelo", "Tapete felpudo", "tapetes", tapete_pelo, "#f3ece0", dict(tapete=True)),
    ("janela", "Janela", "parede", janela, "#f3ead8", dict(parede=True, janela=True)),
    ("janela_redonda", "Janela redonda", "parede", lambda: janela(4, 32, True), "#c98f5e", dict(parede=True, janela=True)),
    ("janelao", "Janelão com cortina", "parede", janelao, "#f3ead8", dict(parede=True, janela=True)),
    ("quadro_sertao", "Quadro do sertão", "parede", quadro_sertao, "#8a5a3a", dict(parede=True)),
    ("quadro_mar", "Quadro do mar", "parede", quadro_mar, "#f0e0c4", dict(parede=True)),
    ("poster_musica", "Pôster de disco", "parede", poster_musica, "#e0705f", dict(parede=True)),
    ("relogio", "Relógio", "parede", relogio, "#c98f5e", dict(parede=True, vel=.5)),
    ("prateleira", "Prateleira", "parede", prateleira, "#d9a066", dict(parede=True)),
    ("varal_luzes", "Varal de luzes", "parede", varal_luzes, "", dict(parede=True, vel=1.5, luz=("#ffc98f", 74, 32, 3, 6), liga=True)),
    ("bandeirinhas", "Bandeirinhas", "parede", bandeirinhas, "", dict(parede=True)),
    ("neon_nota", "Neon de música", "parede", lambda: neon(NOTA, 12), "#ff7ac0", dict(parede=True, luz=("tinta", 84, 14, 3, 12), liga=True)),
    ("neon_coracao", "Neon de coração", "parede", lambda: neon(CORACAO, 13), "#ff5f78", dict(parede=True, luz=("tinta", 84, 14, 3, 12), liga=True)),
    ("neon_lua", "Neon de lua", "parede", lambda: neon(LUA, 12), "#7fd0ff", dict(parede=True, luz=("tinta", 84, 14, 3, 12), liga=True)),
    ("espelho", "Espelho", "parede", espelho, "#e9b44c", dict(parede=True)),
    ("samambaia", "Samambaia", "parede", samambaia, "#f0ead8", dict(parede=True)),
    ("porta", "Porta", "parede", porta, "#8fb59a", dict(parede=True, rodape=True)),
]
