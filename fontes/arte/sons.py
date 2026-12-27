"""Barulhinhos do jogo, feitos por conta: madeira, sino e sopro curtos."""
import os
import wave

import numpy as np

SR = 44100


def env(n, a=.004, k=9.0):
    t = np.arange(n) / SR
    return np.minimum(t / a, 1) * np.exp(-t * k)


def nota(f, dur=.4, k=9.0, harm=((1, 1), (3.9, .28), (9.2, .08)), v=.5):
    n = int(dur * SR)
    t = np.arange(n) / SR
    return v * sum(a * np.sin(2 * np.pi * f * h * t) * np.exp(-t * k * (h - 1) * .6) for h, a in harm) * env(n, k=k)


def sopro(dur, f0, f1, v=.3, k=8.0):
    n = int(dur * SR)
    r = np.random.default_rng(1).normal(0, 1, n)
    f = np.linspace(f0, f1, n)
    y, a, b = np.zeros(n), 0.0, 0.0
    for i in range(n):                      # filtro ressonante simples
        w = 2 * np.sin(np.pi * f[i] / SR)
        b += w * (r[i] - a - .5 * b)
        a += w * b
        y[i] = a
    y /= np.abs(y).max() + 1e-6
    return v * y * env(n, .01, k)


def junta(*p):
    """(atraso em segundos, som)"""
    n = max(int(a * SR) + len(s) for a, s in p)
    y = np.zeros(n)
    for a, s in p:
        i = int(a * SR)
        y[i:i + len(s)] += s
    return y


def batida(f=170, v=.6, k=26):
    n = int(.22 * SR)
    t = np.arange(n) / SR
    return v * np.sin(2 * np.pi * (f * t + 30 * (1 - np.exp(-t * 40)) / 40)) * env(n, .001, k) + .25 * v * nota(f * 3.1, .22, 45)[:n]


def gera(pasta, mais=None):
    os.makedirs(pasta, exist_ok=True)
    n = lambda s: 440 * 2 ** ((s - 69) / 12)
    S = dict(
        pegar=junta((0, nota(n(76), .16, 22, v=.35)), (.045, nota(n(81), .22, 18, v=.35))),
        colocar=junta((0, batida(150)), (.02, nota(n(64), .25, 20, v=.2))),
        girar=junta((0, nota(n(79), .1, 34, v=.3)), (.03, sopro(.12, 900, 2400, .1, 20))),
        guardar=junta((0, nota(n(74), .2, 20, v=.3)), (.06, nota(n(69), .2, 20, v=.3)), (.12, batida(120, .4))),
        nao=junta((0, nota(n(52), .14, 24, v=.45)), (.08, nota(n(51), .18, 24, v=.45))),
        clique=nota(n(84), .07, 55, v=.28),
        abrir=junta((0, nota(n(72), .2, 16, v=.22)), (.05, nota(n(76), .2, 16, v=.22)), (.1, nota(n(79), .3, 12, v=.22))),
        fechar=junta((0, nota(n(79), .16, 18, v=.2)), (.05, nota(n(72), .25, 14, v=.2))),
        luz=junta((0, nota(n(88), .05, 70, v=.4)), (.01, batida(320, .3, 60))),
        oi=junta((0, nota(n(81), .12, 22, ((1, 1), (2, .3)), .3)), (.09, nota(n(86), .2, 16, ((1, 1), (2, .3)), .3))),
        voa=sopro(.45, 400, 2600, .3, 5),
        cai=junta((0, batida(110, .7, 18)), (.05, nota(n(60), .2, 18, v=.25)), (.1, nota(n(65), .2, 18, v=.2))),
        pronto=junta((0, nota(n(72), .5, 8, v=.25)), (.09, nota(n(76), .5, 8, v=.25)), (.18, nota(n(79), .5, 8, v=.25)), (.27, nota(n(84), .8, 5, v=.28))),
        tinta=junta((0, sopro(.18, 1800, 700, .14, 14)), (.02, nota(n(83), .16, 26, v=.22))),
    )
    S.update(mais or {})
    for nome, y in S.items():
        y = np.tanh(y * 1.1) * .8
        y[-200:] *= np.linspace(1, 0, 200)
        with wave.open(os.path.join(pasta, nome + ".wav"), "wb") as w:
            w.setnchannels(1), w.setsampwidth(2), w.setframerate(SR)
            w.writeframes((y * 32767).astype("<i2").tobytes())
    print("sons", len(S))
