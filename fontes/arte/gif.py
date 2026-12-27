"""Transforma os quadros crus do conferencia.gd em GIF. Uso: gif.py quadros.rgb largura altura saida.gif [centésimos por quadro]"""
import struct
import sys

import numpy as np


def paleta(px, n=255):
    """Corte pela mediana sobre as cores que aparecem."""
    c, q = np.unique(px, return_counts=True)
    rgb = np.stack([c >> 16, (c >> 8) & 255, c & 255], 1).astype(float)
    caixas = [np.arange(len(c))]
    while len(caixas) < n:
        notas = [np.ptp(rgb[b], 0).max() * q[b].sum() ** 0.35 if len(b) > 1 else 0 for b in caixas]
        k = int(np.argmax(notas))
        if notas[k] == 0:
            break
        b = caixas.pop(k)
        b = b[np.argsort(rgb[b, np.ptp(rgb[b], 0).argmax()])]
        s = q[b].cumsum()
        m = int(np.clip(np.searchsorted(s, s[-1] / 2), 1, len(b) - 1))
        caixas += [b[:m], b[m:]]
    pal = np.array([np.average(rgb[b], 0, q[b]) for b in caixas]).round()
    qual = np.concatenate([((rgb[i:i + 4096, None] - pal[None]) ** 2).sum(2).argmin(1) for i in range(0, len(c), 4096)])
    return pal.astype(np.uint8), c, qual.astype(np.uint8)


def lzw(ind):
    out, bits, nb = bytearray(), 256, 9
    larg = 9
    dic, prox, ant = {}, 258, -1
    for v in ind.tobytes():
        if ant < 0:
            ant = v
            continue
        ch = (ant << 8) | v
        k = dic.get(ch)
        if k is not None:
            ant = k
            continue
        bits |= ant << nb
        nb += larg
        if prox < 4096:
            dic[ch] = prox
            if prox == 1 << larg:
                larg += 1
            prox += 1
        else:
            bits |= 256 << nb
            nb += larg
            dic, prox, larg = {}, 258, 9
        ant = v
        while nb >= 8:
            out.append(bits & 255)
            bits >>= 8
            nb -= 8
    bits |= ant << nb
    nb += larg
    if prox == 1 << larg and larg < 12:
        larg += 1
    bits |= 257 << nb
    nb += larg
    while nb > 0:
        out.append(bits & 255)
        bits >>= 8
        nb -= 8
    return b"".join(bytes([len(out[i:i + 255])]) + out[i:i + 255] for i in range(0, len(out), 255)) + b"\0"


def main():
    w, h = int(sys.argv[2]), int(sys.argv[3])
    cs = int(sys.argv[5]) if len(sys.argv) > 5 else 9
    d = np.fromfile(sys.argv[1], np.uint8).reshape(-1, h, w, 3).astype(np.uint32)
    px = (d[..., 0] << 16) | (d[..., 1] << 8) | d[..., 2]
    pal, cores, qual = paleta(px[:: max(len(px) // 24, 1)])
    pal = np.vstack([pal, np.zeros((256 - len(pal), 3), np.uint8)])
    s = bytearray(b"GIF89a" + struct.pack("<HHBBB", w, h, 0xF7, 0, 0) + pal.tobytes() + b"\x21\xFF\x0BNETSCAPE2.0\x03\x01\0\0\0")
    ant = None
    for q in px:
        falta = np.setdiff1d(q, cores)
        if len(falta):
            f = np.stack([falta >> 16, (falta >> 8) & 255, falta & 255], 1).astype(float)
            novo = np.concatenate([((f[i:i + 4096, None] - pal[None, :255]) ** 2).sum(2).argmin(1) for i in range(0, len(f), 4096)])
            cores = np.concatenate([cores, falta])
            qual = np.concatenate([qual, novo.astype(np.uint8)])
            o = cores.argsort()
            cores, qual = cores[o], qual[o]
        i = qual[np.searchsorted(cores, q)]
        x0 = y0 = 0
        x1, y1 = w, h
        r = i
        if ant is not None:
            m = i != ant
            if m.any():
                ys, xs = np.where(m.any(1))[0], np.where(m.any(0))[0]
                y0, y1, x0, x1 = ys[0], ys[-1] + 1, xs[0], xs[-1] + 1
            else:
                y1 = x1 = 1
            r = np.where(m, i, 255).astype(np.uint8)[y0:y1, x0:x1]   # 255 = igual ao quadro anterior
        s += b"\x21\xF9\x04\x05" + struct.pack("<H", cs) + b"\xFF\0" + b"\x2C" + struct.pack("<HHHHB", int(x0), int(y0), int(x1 - x0), int(y1 - y0), 0) + b"\x08" + lzw(np.ascontiguousarray(r))
        ant = i
    open(sys.argv[4], "wb").write(s + b"\x3B")
    print(sys.argv[4], len(px), "quadros", len(s) // 1024, "KB")


main()
