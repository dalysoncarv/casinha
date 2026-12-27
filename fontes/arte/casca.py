"""Pisos e paredes da casinha, em 3 tamanhos. Usa o mesmo desenhista dos móveis."""
import numpy as np

from vox import IDX, U, Modelo, desenha, mat

for nome, ds in (("p--", -1.6), ("p-", -.6), ("p0", 0), ("p+", .5), ("p++", 1.1)):
    mat(nome, "#b0b0b0", tinta=True, ds=ds)
for nome, cor, ds in (("cr-", "#f3e3c8", -.6), ("cr0", "#f3e3c8", 0), ("cr+", "#f3e3c8", .5), ("cz-", "#a9abc0", -.7), ("cz0", "#a9abc0", 0), ("cz+", "#a9abc0", .6),
                      ("gr--", "#62b257", -1.3), ("gr-", "#62b257", -.5), ("gr0", "#62b257", 0), ("gr+", "#7cc765", .3), ("terra2", "#8a5a3c", 0), ("terra3", "#8a5a3c", -.8),
                      ("flor1", "#fff3f0", 0), ("flor2", "#f49ab4", 0), ("flor3", "#f8d35c", 0), ("tj0", "#c0675a", 0), ("tj-", "#c0675a", -.6), ("tj+", "#cd7a68", .2), ("rej", "#e2cbb4", 0)):
    mat(nome, cor, ds=ds)

TAMANHOS = {"pequena": 16, "media": 20, "grande": 24}
ESP = 5       # grossura da parede
ALT = 74      # altura da parede
LAJE = 7


def I(*nomes):
    return np.array([IDX[n] for n in nomes], np.uint8)


# cada piso recebe as coordenadas dos blocos e devolve o material de cada um
def tabuas(X, Y, rng):
    f = Y // 6
    des = rng.integers(0, 40, 64)[f]
    peca = (X + des) // 38
    tom = I("p-", "p0", "p0", "p+")[rng.integers(0, 4, (64, 16))[f, peca % 16]]
    veio = ((X + des * 3 + (Y % 6) * 13) % 23 < 6) & (Y % 6 == 2 + (peca + f) % 3)
    tom = np.where(veio, IDX["p-"], tom)
    return np.where((Y % 6 == 5) | ((X + des) % 38 == 0), IDX["p--"], tom)


def taco(X, Y, rng):
    a, b = X // 12, Y // 12
    k = (a + b) % 2 == 0
    fio = np.where(k, X % 4 == 3, Y % 4 == 3)
    n = np.where(k, X // 4, Y // 4)
    tom = I("p-", "p0", "p+", "p0", "p++")[(a * 7 + b * 5 + n * 3) % 5]
    return np.where(fio | (X % 12 == 11) | (Y % 12 == 11), IDX["p--"], tom)


def xadrez(X, Y, rng):
    k = (X // 8 + Y // 8) % 2 == 0
    r = rng.integers(0, 6, (40, 40))[X // 8, Y // 8]
    t = np.where(k, np.where(r == 0, IDX["p+"], IDX["p0"]), np.where(r == 0, IDX["cr+"], IDX["cr0"]))
    return np.where((X % 8 == 7) | (Y % 8 == 7), np.where(k, IDX["p-"], IDX["cr-"]), t)


def hidraulico(X, Y, rng):
    u, v = X % 16, Y % 16
    d = np.abs(u - 7.5) + np.abs(v - 7.5)
    r = np.hypot(u - 7.5, v - 7.5)
    t = np.full(X.shape, IDX["cr0"])
    t[(d > 11)] = IDX["p0"]
    t[(d > 6) & (d < 8.5)] = IDX["p0"]
    t[r < 3.2] = IDX["p+"]
    t[r < 1.5] = IDX["flor3"]
    t[(np.abs(np.abs(u - 7.5) - np.abs(v - 7.5)) < 1) & (r > 3.4) & (r < 6)] = IDX["p-"]
    t[(X % 16 == 15) | (Y % 16 == 15)] = IDX["cr-"]
    return t


def carpete(X, Y, rng):
    return I("p0", "p0", "p0", "p0", "p-", "p+")[rng.integers(0, 6, X.shape)]


def pedras(X, Y, rng):
    P = rng.uniform(0, 1, (30, 30, 2))
    cx, cy = X / 9.0, Y / 9.0
    d1 = np.full(X.shape, 9.0)
    d2 = np.full(X.shape, 9.0)
    qual = np.zeros(X.shape, int)
    for i in (-1, 0, 1):
        for j in (-1, 0, 1):
            a, b = np.floor(cx).astype(int) + i, np.floor(cy).astype(int) + j
            p = P[a % 30, b % 30]
            d = np.hypot(a + .2 + p[..., 0] * .6 - cx, b + .2 + p[..., 1] * .6 - cy)
            m = d < d1
            d2 = np.where(m, d1, np.minimum(d2, d))
            qual = np.where(m, a * 31 + b * 17, qual)
            d1 = np.minimum(d1, d)
    t = I("p-", "p0", "p0", "p+")[qual % 4]
    return np.where(d2 - d1 < .13, IDX["p--"], t)


def grama(X, Y, rng):
    n = np.sin(X * .13 + 1.3) + np.sin(Y * .11 + .4) + np.sin((X + Y) * .07) + rng.normal(0, .5, X.shape)
    t = np.where(n > .9, IDX["gr+"], np.where(n < -.9, IDX["gr-"], IDX["gr0"]))
    r = rng.random(X.shape)
    t[r > .975] = IDX["gr--"]
    t[r < .004] = IDX["flor1"]
    t[(r > .004) & (r < .006)] = IDX["flor3"]
    t[(r > .006) & (r < .008)] = IDX["flor2"]
    return t


def areia(X, Y, rng):
    n = np.sin((X * .5 + Y) * .32 + np.sin(X * .1) * 1.5)
    t = np.where(n > .82, IDX["p+"], np.where(n < -.86, IDX["p-"], IDX["p0"]))
    r = rng.random(X.shape)
    t[r > .985] = IDX["p--"]
    return t


def granilite(X, Y, rng):
    t = np.full(X.shape, IDX["cr0"])
    for _ in range(X.size // 26):
        x, y = rng.integers(0, X.shape[0]), rng.integers(0, X.shape[1])
        c = I("p0", "p-", "cz0", "flor3", "tj0", "p+")[rng.integers(6)]
        t[x:x + rng.integers(1, 4), y:y + rng.integers(1, 3)] = c
    return t


def tatame(X, Y, rng):
    a, b = X // 16, Y // 16
    k = (a + b) % 2 == 0
    l = np.where(k, X % 16, Y % 16)
    fio = np.where(k, Y, X) % 2 == 0
    t = np.where(fio, IDX["p0"], IDX["p+"])
    return np.where((l < 2), IDX["p--"], t)


def deck(X, Y, rng):
    t = I("p0", "p+", "p-", "p0")[rng.integers(0, 4, 80)[X // 5]]
    t = np.where((Y % 32 == 3) & (X % 5 == 2), IDX["p--"], t)
    return np.where(X % 5 == 4, IDX["p--"], t)


def cimento(X, Y, rng):
    n = np.sin(X * .09) + np.sin(Y * .07 + 1) + np.sin((X - Y) * .05) + rng.normal(0, .3, X.shape)
    t = np.where(n > 1.4, IDX["p+"], np.where(n < -1.4, IDX["p-"], IDX["p0"]))
    return np.where((X % 40 == 39) | (Y % 40 == 39), IDX["p-"], t)


# id, nome, função, cor de fábrica, material da lateral
PISOS = [
    ("tabuas", "Tábuas", tabuas, "#c98f5e", "made"), ("taco", "Taco", taco, "#c07f4e", "made"), ("xadrez", "Xadrez", xadrez, "#5f8f9c", "cinza"),
    ("hidraulico", "Ladrilho antigo", hidraulico, "#4f86a8", "cinza"), ("carpete", "Carpete", carpete, "#b98ab8", "made"), ("pedras", "Pedra", pedras, "#a9a4b8", "cinzae"),
    ("granilite", "Granilite", granilite, "#e08a7a", "cinza"), ("tatame", "Tatame", tatame, "#c3bf7d", "made"), ("deck", "Deck", deck, "#b5835a", "made"),
    ("cimento", "Cimento", cimento, "#a7a6b4", "cinzae"), ("grama", "Grama", grama, "", "terra2"), ("areia", "Areia", areia, "#ecd097", "terra2"),
]


# paredes: u corre ao longo da parede, z sobe
def w_lisa(u, z, rng):
    t = np.full(u.shape, IDX["p0"])
    t[rng.random(u.shape) > .985] = IDX["p+"]
    t[z >= ALT - 4] = IDX["cr0"]
    t[z < 6] = IDX["cr0"]
    t[z == 5] = IDX["cr+"]
    return t


def w_meia(u, z, rng):
    t = np.full(u.shape, IDX["p0"])
    b = z < 26
    t[b] = IDX["cr0"]
    q = (u % 20 > 3) & (u % 20 < 16) & (z > 8) & (z < 21)
    borda = q & ((u % 20 == 4) | (z == 20) | (u % 20 == 15) | (z == 9))
    t[borda] = IDX["cr-"]
    t[z == 26] = IDX["cr+"]
    t[z == 25] = IDX["cr-"]
    t[z == 5] = IDX["cr-"]
    t[z >= ALT - 4] = IDX["cr0"]
    return t


def w_listras(u, z, rng):
    t = np.where((u // 8) % 2 == 0, IDX["p0"], IDX["p+"])
    t[(u % 16 == 12)] = IDX["cr0"]
    t[z < 7] = IDX["cr0"]
    t[z == 6] = IDX["cr+"]
    t[z >= ALT - 4] = IDX["cr0"]
    return t


def w_tijolo(u, z, rng):
    f = z // 5
    a = (u + (f % 2) * 6)
    n = rng.integers(0, 5, (40, 60))[f % 40, (a // 12) % 60]
    t = I("p0", "p-", "p0", "p+", "p0")[n]
    return np.where((z % 5 == 4) | (a % 12 == 11), IDX["cr-"], t)


def w_madeira(u, z, rng):
    f = z // 9
    n = rng.integers(0, 4, 20)[f % 20]
    t = I("p0", "p-", "p0", "p+")[n]
    veio = (z % 9 == 3 + f % 3) & ((u + f * 17) % 29 < 13)
    t = np.where(veio, IDX["p-"], t)
    no = np.hypot((u + f * 31) % 61 - 20, (z % 9 - 4) * 1.6) < 2.2
    t = np.where(no, IDX["p--"], t)
    t = np.where(z % 9 == 8, IDX["p--"], t)
    return np.where(z % 9 == 7, IDX["p+"], t)


def w_floral(u, z, rng):
    t = np.full(u.shape, IDX["p0"])
    a, b = (u + (z // 14) % 2 * 9) % 18 - 9, z % 14 - 7
    r = np.hypot(a, b)
    t[(np.abs(a + b) < 1) & (r < 5) & (a > 1)] = IDX["p--"]
    t[(r < 3.2) & (np.abs(a * b) < 3)] = IDX["cr+"]
    t[r < 1.2] = IDX["flor3"]
    t[z < 7] = IDX["cr0"]
    t[z == 6] = IDX["cr+"]
    t[z >= ALT - 4] = IDX["cr0"]
    return t


def w_azulejo(u, z, rng):
    n = rng.integers(0, 9, (60, 40))[(u // 8) % 60, (z // 8) % 40]
    t = I("p0", "p0", "p+", "p0", "p-", "p0", "p+", "p0", "p0")[n]
    t = np.where((u % 8 == 7) | (z % 8 == 7), IDX["cr0"], t)
    t[z > 46] = IDX["cr+"]
    t[(z == 46) | (z == 47)] = IDX["p-"]
    return t


def w_estrelas(u, z, rng):
    t = np.full(u.shape, IDX["p0"])
    pares = [(7, 60, 1), (19, 44, 2), (31, 58, 0), (41, 30, 1), (12, 24, 0), (27, 16, 2), (49, 50, 2), (56, 20, 0), (3, 38, 0), (36, 40, 0)]
    for a, b, k in pares:
        du, dz = np.abs((u - a + 32) % 64 - 32), np.abs(z - b)
        t[(du + dz < k + 1)] = IDX["flor3"] if k == 2 else IDX["cr+"]
    t[z < 7] = IDX["cr0"]
    t[z == 6] = IDX["cr+"]
    t[z >= ALT - 4] = IDX["cr0"]
    return t


def w_taipa(u, z, rng):
    n = np.sin(u * .15) + np.sin(z * .2 + 2) + np.sin((u + z) * .09) + rng.normal(0, .35, u.shape)
    t = np.where(n > 1.3, IDX["p+"], np.where(n < -1.3, IDX["p-"], IDX["p0"]))
    t[(u % 44 < 4)] = IDX["made"]
    t[(z > ALT - 7)] = IDX["made"]
    t[z < 5] = IDX["cz-"]
    return t


PAREDES = [
    ("lisa", "Lisa", w_lisa, "#8fb8b0"), ("meia", "Meia parede", w_meia, "#7d9bc4"), ("listras", "Listrada", w_listras, "#e6a08c"),
    ("tijolo", "Tijolinho", w_tijolo, "#c56f58"), ("madeira", "Madeira", w_madeira, "#b27a4e"), ("floral", "Florzinha", w_floral, "#7aa58a"),
    ("azulejo", "Azulejo", w_azulejo, "#6fb3c8"), ("estrelas", "Céu estrelado", w_estrelas, "#4b4f8f"), ("taipa", "Casa de taipa", w_taipa, "#d9a870"),
    ("nenhuma", "Sem parede (jardim)", None, ""),
]


def piso(fn, n, lateral):
    L = n * U
    m = Modelo(L, L, LAJE, True)
    X, Y = np.meshgrid(np.arange(L), np.arange(L), indexing="ij")
    m.v[:] = IDX[lateral]
    m.v[:, :, LAJE - 1] = fn(X, Y, np.random.default_rng(21))
    if fn is grama:
        # franja de grama caindo pela terra
        r = np.random.default_rng(3).integers(0, 3, L)
        for k in range(2):
            c = r > k
            m.v[c, L - 1, LAJE - 2 - k] = IDX["gr-"]
            m.v[L - 1, c, LAJE - 2 - k] = IDX["gr-"]
    d = desenha(m, chao=False, contorno=.8)
    d["oy"] -= LAJE        # origem no topo da laje
    return d


def parede(fn, n):
    L = n * U
    m = Modelo(L + ESP, L + ESP, ALT + LAJE, True)
    u, z = np.meshgrid(np.arange(L + ESP), np.arange(ALT), indexing="ij")
    t = fn(u, z, np.random.default_rng(5)).astype(np.uint8)
    topo = IDX["made"] if fn in (w_madeira, w_taipa) else IDX["cr0"]
    m.v[:, :ESP, :] = topo
    m.v[:ESP, :, :] = topo
    m.v[:, ESP - 1, LAJE:] = t
    m.v[ESP - 1, :, LAJE:] = t
    m.v[L + ESP - 1, :ESP, :] = topo
    m.v[:ESP, L + ESP - 1, :] = topo
    d = desenha(m, chao=False, contorno=.8)
    # origem no canto de dentro, na altura do piso
    d["oy"] += ESP - LAJE
    return d


def canto(n):
    """sombra macia no chão, encostada nas paredes"""
    L = n * U
    larg, alt = 2 * L + 2, L + 2
    i, j = np.meshgrid(np.arange(larg), np.arange(alt))
    a, b = i - L - 1 + .5, j - 1 + .5
    x, y = np.floor(a / 2 + b), np.floor(b - a / 2)
    ok = (x >= 0) & (y >= 0) & (x < L) & (y < L)
    d = np.minimum(x, y)
    al = np.where(d < 2, 74, np.where(d < 5, 48, np.where(d < 9, 26, np.where(d < 14, 12, 0)))) * ok
    s = np.zeros((alt, larg, 4), np.uint8)
    s[..., :3] = (40, 24, 82)
    s[..., 3] = al
    return s, L + 1, 1
