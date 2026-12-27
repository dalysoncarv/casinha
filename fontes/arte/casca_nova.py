"""Pisos e paredes que chegaram com a loja. Mesmas contas de casca.py, que não muda."""
import numpy as np

from casca import ALT, I
from vox import IDX, mat

mat("pl0", "#b0b0b0", tinta=True, brilho=.55)
mat("pl+", "#b0b0b0", tinta=True, brilho=.75, ds=1.0)
mat("ng0", "#fdf6ff", ds=0)
mat("ng-", "#fdf6ff", ds=-.45)
mat("es1", "#fff3c4", brilho=.8)
mat("es2", "#ffc0e6", brilho=.6)


def mosaico(X, Y, rng):
    a, b = X // 4, Y // 4
    n = rng.integers(0, 100, (64, 64))[a % 64, b % 64]
    u, v = X % 32 - 15.5, Y % 32 - 15.5
    r = np.hypot(np.floor((X % 32) / 4) - 3.5, np.floor((Y % 32) / 4) - 3.5)
    t = np.where(n < 50, IDX["p0"], np.where(n < 75, IDX["p+"], IDX["p-"]))
    t = np.where(r < 3.8, np.where(n < 50, IDX["cr0"], IDX["cr+"]), t)
    t = np.where(r < 2.4, np.where(n < 60, IDX["p0"], IDX["p-"]), t)
    t = np.where(r < 1.1, IDX["flor3"], t)
    return np.where((X % 4 == 3) | (Y % 4 == 3), IDX["cr-"], t)


def pista(X, Y, rng):
    k = (X // 16 + Y // 16) % 2 == 0
    n = rng.integers(0, 3, (20, 20))[X // 16, Y // 16]
    t = np.where(k, np.where(n == 0, IDX["pl+"], IDX["pl0"]), np.where(n == 0, IDX["preto2"], IDX["preto"]))
    dentro = (X % 16 > 2) & (X % 16 < 12) & (Y % 16 > 2) & (Y % 16 < 12)
    t = np.where(k & dentro & (n != 0), IDX["pl+"], t)
    return np.where((X % 16 == 15) | (Y % 16 == 15), IDX["cinzae"], t)


def nuvens(X, Y, rng):
    n = np.sin(X * .11 + np.sin(Y * .07) * 1.8) + np.sin(Y * .13 + np.sin(X * .06 + 2) * 1.6) + .6 * np.sin((X - Y) * .16)
    t = np.where(n > .55, IDX["ng0"], np.where(n > .1, IDX["ng-"], IDX["p0"]))
    t = np.where(n < -1.5, IDX["p+"], t)
    r = rng.random(X.shape)
    return np.where((r < .003) & (n < 0), IDX["es1"], t)


PISOS = [("mosaico", "Mosaico", mosaico, "#4f9aa8", "cinza"), ("pista", "Pista de dança", pista, "#b06ae0", "preto"), ("nuvens", "Nuvens", nuvens, "#a9c8f5", "ng-")]


def w_cobogo(u, z, rng):
    t = np.full(u.shape, IDX["cr0"])
    a, b = u % 14 - 6.5, (z - 8) % 14 - 6.5
    r = np.hypot(a, b)
    vao = ((r < 5.4) & (r > 3)) | ((np.abs(a) > 4.6) & (np.abs(b) > 4.6) & (np.abs(a) < 6.4) & (np.abs(b) < 6.4))
    t[vao] = IDX["p-"]
    t[vao & (b > 1)] = IDX["p--"]
    t[(np.abs(a) > 6) | (np.abs(b) > 6)] = IDX["cr-"]
    t[z < 8] = IDX["p0"]
    t[z == 7] = IDX["p+"]
    t[z >= ALT - 6] = IDX["p0"]
    return t


def w_folhagem(u, z, rng):
    t = np.full(u.shape, IDX["p0"])
    for a, b, d in ((6, 14, 1), (20, 26, -1), (8, 40, -1), (24, 54, 1), (28, 8, -1), (12, 62, 1), (30, 38, 1)):
        x, y = (u - a + 18) % 36 - 18, z - b
        s, w = (x * d + y) * .7071, (-x * d + y) * .7071
        folha = (s / 8.5) ** 2 + (w / 3.6) ** 2 < 1
        t[folha] = IDX["p-"]
        t[folha & (w > .6)] = IDX["p+"]
        t[folha & (np.abs(w) < .6)] = IDX["cr0"]
    t[z < 6] = IDX["cr0"]
    t[z == 5] = IDX["cr+"]
    t[z >= ALT - 4] = IDX["cr0"]
    return t


def w_galaxia(u, z, rng):
    n = np.sin(u * .06 + np.sin(z * .09) * 1.7) + np.sin(z * .11 + u * .035) + .5 * np.sin((u - z) * .13)
    t = np.where(n > 1.2, IDX["p++"], np.where(n > .7, IDX["p+"], np.where(n < -.9, IDX["p--"], np.where(n < -.3, IDX["p-"], IDX["p0"]))))
    r = rng.random(u.shape)
    t[r > .988] = IDX["es1"]
    t[(r > .984) & (r < .988)] = IDX["es2"]
    for a, b in ((14, 52), (52, 34), (88, 58), (120, 26), (30, 22), (150, 48)):
        d = np.abs(u - a) + np.abs(z - b)
        t[(d < 3) & ((u == a) | (z == b))] = IDX["es1"]
    p = np.hypot(u - 70, z - 48)
    t[p < 6.4] = IDX["laranja"]
    t[(p < 6.4) & (z % 4 == 1)] = IDX["amar"]
    anel = np.abs(np.hypot((u - 70) / 11.5, (z - 48 - (u - 70) * .25) / 3) - 1) < .16
    t[anel & ~((p < 6.4) & (z - 48 - (u - 70) * .25 > 0))] = IDX["es1"]
    return t


PAREDES = [("cobogo", "Cobogó", w_cobogo, "#6fa8a0"), ("folhagem", "Folhagem", w_folhagem, "#4f8a68"), ("galaxia", "Galáxia", w_galaxia, "#4a3f96")]
