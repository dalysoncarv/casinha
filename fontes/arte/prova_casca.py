import sys
import numpy as np
import moveis
from casca import PAREDES, PISOS, canto, parede, piso
from vox import amplia, salvar_png, sobre, tinge
S = sys.argv[1]
n = 16
fs = []
for k in range(12):
    p, w = PISOS[k], PAREDES[k % 9]
    t = np.zeros((230, 270, 4), np.uint8); t[...] = (120, 110, 160, 255)
    ox, oy = 135, 92
    d = piso(p[2], n, p[4]); sobre(t, tinge(d, p[3]) if p[3] else d["cor"], ox - d["ox"], oy - d["oy"])
    c, cx, cy = canto(n); sobre(t, c, ox - cx, oy - cy)
    d = parede(w[2], n); sobre(t, tinge(d, w[3]), ox - d["ox"], oy - d["oy"])
    fs.append(t)
salvar_png(S, amplia(np.vstack([np.hstack(fs[i:i + 4]) for i in (0, 4, 8)]), 2))
