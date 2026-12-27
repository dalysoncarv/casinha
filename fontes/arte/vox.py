"""Desenhista isométrico: transforma blocos em pixel art 2:1, com sombra, brilho de quina e 4 lados.
Eixos: x vai para a direita-baixo, y para a esquerda-baixo, z para cima. A frente de todo móvel olha para +y.
1 passo do chão = 8 blocos = losango de 16x8 pixels."""
import struct
import zlib

import numpy as np

U = 8


def salvar_png(caminho, a):
    a = np.asarray(a, np.uint8)
    h, w = a.shape[:2]
    bruto = np.zeros((h, w * 4 + 1), np.uint8)
    bruto[:, 1:] = a.reshape(h, w * 4)

    def bloco(t, d):
        return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)

    with open(caminho, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + bloco(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
                + bloco(b"IDAT", zlib.compress(bruto.tobytes(), 9)) + bloco(b"IEND", b""))


def hexa(s):
    s = s.lstrip("#")
    return np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], float) / 255


# ---------------------------------------------------------------- materiais
MATS = [None]
IDX = {}


def mat(nome, cor, brilho=0.0, tinta=False, liso=False, vidro=False, ds=0.0, ceu=False):
    """brilho: 0 a 1, quanto o pixel ignora o escuro. tinta: a pessoa pode trocar a cor. liso: sombra arredondada.
    ds: tom mais claro ou mais escuro. ceu: vidro de janela, o jogo pinta o céu ali."""
    IDX[nome] = len(MATS)
    MATS.append(dict(nome=nome, cor=hexa(cor), brilho=brilho, tinta=tinta, liso=liso, vidro=vidro, ds=ds, ceu=ceu))


SOMBRA = hexa("#2b1f5c")
LUZ = hexa("#fff0cf")


def rampa(cor, s):
    """Escurece puxando para o roxo e clareia puxando para o creme. A mesma conta existe no shader do jogo."""
    s = np.asarray(s, float)[..., None]
    esc = np.clip(-s, 0, 4) * 0.15
    cla = np.clip(s, 0, 4) * 0.13
    c = cor * (1 - esc * 0.92) + (SOMBRA * cor.mean(-1, keepdims=True) * 1.3 - cor * 0.35) * np.clip(esc, 0, 1) * 0.55
    c = c + (LUZ - c) * cla
    return np.clip(c, 0, 1)


class Modelo:
    def __init__(self, w, d, h, blocos=False):
        """w e d em passos (ou em blocos, com blocos=True); h em blocos."""
        self.W, self.D = (w, d) if blocos else (w * U, d * U)
        self.H = h
        self.v = np.zeros((self.W, self.D, h), np.uint8)
        self._g = None

    def grade(self):
        if self._g is None:
            self._g = np.meshgrid(np.arange(self.W) + .5, np.arange(self.D) + .5, np.arange(self.H) + .5, indexing="ij")
        return self._g

    def pinta(self, mascara, m):
        self.v[mascara] = 0 if m is None else IDX[m]
        return self

    def caixa(self, x0, y0, z0, x1, y1, z1, m):
        a = [max(0, int(round(k))) for k in (x0, y0, z0, x1, y1, z1)]
        self.v[a[0]:a[3], a[1]:a[4], a[2]:a[5]] = 0 if m is None else IDX[m]
        return self

    def redonda(self, x0, y0, z0, x1, y1, z1, m, r=2):
        """caixa de cantos arredondados (almofadas, colchões)"""
        X, Y, Z = self.grade()
        cx, cy, cz = (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2
        qx = np.maximum(np.abs(X - cx) - (x1 - x0) / 2 + r, 0)
        qy = np.maximum(np.abs(Y - cy) - (y1 - y0) / 2 + r, 0)
        qz = np.maximum(np.abs(Z - cz) - (z1 - z0) / 2 + r, 0)
        return self.pinta(qx ** 2 + qy ** 2 + qz ** 2 <= r * r + .1, m)

    def cil(self, cx, cy, r0, z0, z1, m, r1=None):
        X, Y, Z = self.grade()
        r1 = r0 if r1 is None else r1
        t = np.clip((Z - z0) / max(z1 - z0, 1), 0, 1)
        r = r0 + (r1 - r0) * t
        return self.pinta((Z > z0) & (Z < z1) & ((X - cx) ** 2 + (Y - cy) ** 2 <= r * r), m)

    def esf(self, cx, cy, cz, r, m, ry=None, rz=None):
        X, Y, Z = self.grade()
        ry, rz = ry or r, rz or r
        return self.pinta(((X - cx) / r) ** 2 + ((Y - cy) / ry) ** 2 + ((Z - cz) / rz) ** 2 <= 1, m)

    def tubo(self, p, q, r, m):
        """cano reto entre dois pontos"""
        X, Y, Z = self.grade()
        p, q = np.array(p, float), np.array(q, float)
        d = q - p
        L = max((d * d).sum(), 1e-6)
        t = np.clip(((X - p[0]) * d[0] + (Y - p[1]) * d[1] + (Z - p[2]) * d[2]) / L, 0, 1)
        k = (X - p[0] - t * d[0]) ** 2 + (Y - p[1] - t * d[1]) ** 2 + (Z - p[2] - t * d[2]) ** 2
        return self.pinta(k <= r * r, m)

    def troca(self, de, para, onde):
        """repinta só o que já é do material 'de' dentro da máscara (veios, listras, estampas)"""
        return self.pinta((self.v == IDX[de]) & onde, para)

    def frente(self, mapa, x0, y, z1, cores):
        """desenho em texto colado na face da frente, na camada y. A primeira linha é a de cima."""
        for j, linha in enumerate(mapa):
            for i, c in enumerate(linha):
                if c in cores:
                    x, z = x0 + i, z1 - 1 - j
                    if 0 <= x < self.W and 0 <= z < self.H:
                        self.v[x, y, z] = IDX[cores[c]]
        return self

    def girado(self, r):
        n = Modelo(self.W, self.D, self.H, True)
        v = self.v
        for _ in range(r % 4):
            v = v.transpose(1, 0, 2)[:, ::-1]
        n.v = v
        n.W, n.D = v.shape[:2]
        return n


def _borra(o, r):
    """média em cubo de lado 2r+1"""
    for eixo in range(3):
        a = np.pad(o, [(r + 1, r) if e == eixo else (0, 0) for e in range(3)], mode="edge")
        c = np.cumsum(a, axis=eixo, dtype=np.float32)
        n = o.shape[eixo]
        k = 2 * r + 1
        o = (np.take(c, np.arange(k, n + k), axis=eixo) - np.take(c, np.arange(0, n), axis=eixo)) / k
    return o


def _raio(v, H, a, b):
    """primeiro bloco cheio em cada pixel. devolve material, x, y, z e face (0 cima, 1 +y, 2 +x)"""
    W, D = v.shape[:2]
    c1, c2 = a / 2 + b, b - a / 2
    x_antes = np.abs(c1 - np.floor(c1) - .25) < .1
    m = np.zeros(a.shape, np.uint8)
    X, Y, Z, F = (np.zeros(a.shape, np.int32) for _ in range(4))
    livre = np.ones(a.shape, bool)

    def testa(x, y, z, f):
        nonlocal livre
        ok = livre & (x >= 0) & (x < W) & (y >= 0) & (y < D)
        if not ok.any():
            return
        i = np.nonzero(ok)
        val = v[x[i], y[i], z]
        k = val > 0
        if not k.any():
            return
        j = tuple(q[k] for q in i)
        m[j], X[j], Y[j], Z[j] = val[k], x[j], y[j], z
        F[j] = f[j] if isinstance(f, np.ndarray) else f
        livre[j] = False

    for k in range(H, 0, -1):
        x, y = np.floor(c1 + k).astype(int), np.floor(c2 + k).astype(int)
        testa(x, y, k - 1, 0)
        testa(np.where(x_antes, x - 1, x), np.where(x_antes, y, y - 1), k - 1, np.where(x_antes, 2, 1))
        testa(x - 1, y - 1, k - 1, np.where(x_antes, 1, 2))
        if not livre.any():
            break
    return m, X, Y, Z, F


def desenha(mod, chao=True, contorno=1.0):
    """Devolve dict com cor (h,w,4), dados (h,w,4: tinta, brilho, vidro, -), faixa de profundidade, z e origem."""
    W, D, H = mod.W, mod.D, mod.H
    larg, alt = W + D + 2, H + (W + D) // 2 + 2
    ox, oy = D + 1, H + 1
    i, j = np.meshgrid(np.arange(larg), np.arange(alt))
    a, b = i - ox + .5, j - oy + .5
    vidros = [k for k, q in enumerate(MATS) if q and q["vidro"]]
    e_vidro = np.isin(mod.v, vidros)
    v = np.where(e_vidro, 0, mod.v)
    m, X, Y, Z, F = _raio(v, H, a, b)
    cheio = m > 0

    P = 4
    oc = np.zeros((W + 2 * P, D + 2 * P, H + 2 * P), np.float32)
    oc[P:-P, P:-P, P:-P] = v > 0
    solido = oc.copy()
    if chao:
        oc[:, :, :P] = 1
    bl = _borra(oc, 2)
    liso_b = _borra(solido, 2)

    def em(q, dx, dy, dz):
        return q[np.clip(X + P + dx, 0, W + 2 * P - 1), np.clip(Y + P + dy, 0, D + 2 * P - 1), np.clip(Z + P + dz, 0, H + 2 * P - 1)]

    base = np.choose(F, [1.0, 0.0, -1.25])
    # normal suave para coisas redondas
    nx, ny, nz = (em(liso_b, *(-np.array(e))) - em(liso_b, *e) for e in ((1, 0, 0), (0, 1, 0), (0, 0, 1)))
    t = np.sqrt(nx ** 2 + ny ** 2 + nz ** 2) + 1e-4
    suave = (nz * 1.35 + ny * .15 - nx * 1.35) / t
    e_liso = np.array([bool(q and q["liso"]) for q in MATS])[m]
    s = np.where(e_liso, suave, base)

    s = s + np.array([q["ds"] if q else 0 for q in MATS])[m]

    # sombra de canto: quanto há de coisa perto da face
    ao = np.choose(F, [em(bl, 0, 0, 3), em(bl, 0, 3, 0), em(bl, 3, 0, 0)])
    s -= np.clip(ao * 2.6, 0, 1.5) * np.where(e_liso, .7, 1)

    # brilho na quina virada para quem olha
    sx, sy = em(solido, 1, 0, 0) == 0, em(solido, 0, 1, 0) == 0
    quina = np.where(F == 0, sx | sy, np.where(F == 1, sx, False))
    s += np.where(quina & ~e_liso, .7, 0)

    # risco escuro onde uma parte passa na frente da outra
    prof = np.where(cheio, X + Y + Z, -999)
    for dx, dy in ((0, 1), (1, 0), (-1, 0)):
        viz = np.roll(prof, (dy, dx), (0, 1))
        s -= np.where(cheio & (viz > prof + 7) & (viz > -900), .55, 0)

    # contorno na cor da própria peça
    fora = np.zeros_like(cheio)
    for dx, dy in ((0, -1), (1, 0), (-1, 0)):
        fora |= ~np.roll(cheio, (dy, dx), (0, 1))
    s -= np.where(fora & cheio, contorno, 0)

    s = np.clip(np.round(s * 2) / 2, -3.5, 3)
    cores = np.array([q["cor"] if q else (0, 0, 0) for q in MATS])
    tinta = np.array([bool(q and q["tinta"]) for q in MATS])[m]
    brilho = np.array([q["brilho"] if q else 0 for q in MATS])[m]
    s = np.where(brilho > .6, np.clip(s, -.6, 1), s)
    rgb = rampa(cores[m], s)
    rgb[tinta] = np.repeat(((s[tinta] + 4) / 8)[:, None], 3, 1)

    cor = np.zeros((alt, larg, 4), np.uint8)
    cor[..., :3] = np.round(rgb * 255)
    cor[..., 3] = cheio * 255
    dados = np.zeros((alt, larg, 4), np.uint8)
    dados[..., 0] = (tinta & cheio) * 255
    dados[..., 1] = np.round(brilho * 255) * cheio
    dados[..., 2] = np.array([bool(q and q["ceu"]) for q in MATS])[m] * 255
    dados[..., 3] = 255
    fx = (X + Y) // U

    if e_vidro.any():
        g = np.where(e_vidro, mod.v, 0)
        gm, gx, gy, gz, gf = _raio(g, H, a, b)
        perto = (gm > 0) & (~cheio | (gx + gy + gz > X + Y + Z))
        cg = rampa(cores[gm], np.choose(gf, [1.0, 0.2, -.6]))
        risca = ((gx - gz) % 11 < 2) & (gf > 0)
        op = np.where(risca, .5, np.where(gf == 0, .45, .28))
        borda = np.zeros_like(perto)
        for dx, dy in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            borda |= ~np.roll(gm > 0, (dy, dx), (0, 1))
        op = np.where(borda, .7, op)[..., None]
        antes = cor[..., :3] / 255.
        # em cima de cor trocável o vidro vira só um clarinho no tom
        mistura = np.where(cheio[..., None], antes * (1 - op) + cg * op, cg)
        mistura = np.where((tinta & cheio)[..., None], np.clip(antes + .08 * op, 0, 1), mistura)
        cor[..., :3] = np.where(perto[..., None], np.round(mistura * 255), cor[..., :3])
        cor[..., 3] = np.where(perto & ~cheio, np.round(op[..., 0] * 255), cor[..., 3])
        fx = np.where(perto, (gx + gy) // U, fx)
        Z = np.where(perto, gz, Z)
        cheio = cheio | perto

    return dict(cor=cor, dados=dados, faixa=fx, z=Z, cheio=cheio, ox=ox, oy=oy)


def sombra(mod, puxa=.42, borda=3):
    """Mancha no chão: junta o contato com a sombra puxada para o lado direito. Devolve imagem de alfa e origem."""
    W, D, H = mod.W, mod.D, mod.H
    ex = int(H * puxa) + borda + 1
    chao = np.zeros((W + ex + borda, D + 2 * borda), bool)
    for z in range(H):
        cam = mod.v[:, :, z] > 0
        if cam.any():
            dx = int(z * puxa)
            chao[borda + dx:borda + dx + W, borda:borda + D] |= cam
    n = Modelo(chao.shape[0], chao.shape[1], 1, True)
    n.v[:, :, 0] = chao
    larg, alt = n.W + n.D + 2, 1 + (n.W + n.D) // 2 + 2
    ox, oy = n.D + 1, 1
    i, j = np.meshgrid(np.arange(larg), np.arange(alt))
    a, b = i - ox + .5, j - oy + .5
    x, y = np.floor(a / 2 + b).astype(int), np.floor(b - a / 2).astype(int)
    ok = (x >= 0) & (x < n.W) & (y >= 0) & (y < n.D)
    alfa = np.zeros((alt, larg), bool)
    alfa[ok] = chao[x[ok], y[ok]]
    return alfa, ox, oy + borda  # origem do móvel dentro da mancha: (0,0) do chão fica borda blocos adiante nos dois eixos


def recorta(cheio):
    ys, xs = np.nonzero(cheio)
    if len(xs) == 0:
        return None
    return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1


def amplia(a, k):
    return np.repeat(np.repeat(a, k, 0), k, 1)


def sobre(fundo, img, x, y):
    """cola img RGBA em fundo RGBA (uint8) para as folhas de prova"""
    h, w = img.shape[:2]
    y0, x0 = max(0, y), max(0, x)
    y1, x1 = min(fundo.shape[0], y + h), min(fundo.shape[1], x + w)
    if y1 <= y0 or x1 <= x0:
        return
    p = img[y0 - y:y1 - y, x0 - x:x1 - x].astype(float)
    f = fundo[y0:y1, x0:x1].astype(float)
    al = p[..., 3:] / 255
    f[..., :3] = f[..., :3] * (1 - al) + p[..., :3] * al
    f[..., 3:] = np.maximum(f[..., 3:], p[..., 3:])
    fundo[y0:y1, x0:x1] = np.round(f)


def tinge(img, cor):
    """aplica a cor trocável, igual ao shader, para as folhas de prova e miniaturas"""
    c = img["cor"].copy()
    t = img["dados"][..., 0] > 0
    s = c[..., 0][t] / 255 * 8 - 4
    c[..., :3][t] = np.round(rampa(hexa(cor), s) * 255)
    return c
