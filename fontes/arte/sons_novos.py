"""Barulhinhos da loja, das missões e dos minijogos. Usa as contas de sons.py, que não muda."""
import numpy as np

from sons import SR, batida, env, junta, nota, sopro


def n(s):
    return 440 * 2 ** ((s - 69) / 12)


def gota(f0, f1, dur=.16, v=.4, k=16):
    m = int(dur * SR)
    f = np.linspace(f0, f1, m)
    return v * np.sin(2 * np.pi * np.cumsum(f) / SR) * env(m, .003, k)


def lista():
    sino = ((1, 1), (2.76, .35), (5.4, .12))
    return dict(
        moeda=junta((0, nota(n(88), .12, 22, sino, .26)), (.05, nota(n(93), .3, 12, sino, .28))),
        compra=junta((0, nota(n(76), .14, 18, sino, .26)), (.06, nota(n(81), .14, 18, sino, .26)), (.12, nota(n(88), .4, 9, sino, .3)), (.12, batida(140, .25))),
        venda=junta((0, nota(n(88), .1, 20, sino, .24)), (.05, nota(n(83), .1, 20, sino, .24)), (.1, nota(n(79), .3, 12, sino, .26))),
        premio=junta(*[(i * .085, nota(n(s), .7, 6, v=.2)) for i, s in enumerate((67, 72, 76, 79, 84))], (.42, nota(n(88), 1.0, 4, sino, .22)), (.42, nota(n(76), 1.0, 4, v=.16))),
        vira=junta((0, sopro(.07, 1500, 3200, .16, 30)), (.02, nota(n(79), .06, 50, v=.18))),
        par=junta((0, nota(n(79), .14, 16, v=.24)), (.07, nota(n(86), .3, 11, v=.26))),
        pega=gota(520, 900, .12, .34, 22),
        perde=gota(420, 180, .24, .34, 10),
        agua=junta((0, sopro(.3, 2200, 600, .22, 11)), (.03, gota(700, 260, .16, .24, 18))),
        fisgou=junta((0, gota(300, 880, .14, .34, 16)), (.1, nota(n(84), .3, 12, sino, .24))),
        linha=junta(*[(i * .05, nota(n(s), .3, 14, v=.2)) for i, s in enumerate((72, 76, 79, 84))]),
        rega=sopro(.4, 2600, 1800, .14, 6),
        tique=nota(n(96), .035, 90, v=.2),
    )
