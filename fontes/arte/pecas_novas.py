"""Cabelos, roupas e acessórios que chegaram com a loja. Mesmas contas de pecas.py, que não muda."""
import numpy as np

from pecas import (ACESS, BRANCO, C, CAB, CABELO, CALCA, CAPA, CHAPEU, COSTAS, COURO, DETALHE, OURO, PELE, ROSA, ROUPA, T, TINTA, VERDE, VERM, Peca, X, Y, bolotas, desl, elipse, fios, ii, jj, linha,
                   miolo, nuca, poli, sombra_testa, testa, tom_cacho, tronco_forma, volume)


def cabelo(nome, v):
    tras, p = Peca(), Peca()
    f = v == "f"
    if nome == "puffs":
        m = testa(lambda x: -3.8 + np.abs(x + 1) ** 1.4 * .26, fim_dir=2.5, fim_esq=1) if f else nuca(6)
        for sx in (-1, 1):
            pts = [(9.5 * sx, -11.5, 5.6), (6 * sx, -13.5, 3.6), (13 * sx, -10, 3.6), (10.5 * sx, -15, 3.2), (12 * sx, -7.4, 2.8)]
            (tras if f else p).poe(bolotas(pts), CABELO, tom_cacho(pts, 1.8))
        s = fios(m, cx=1, cy=-9)
        s[m & (np.abs(X - (-1 if f else 0)) < .5) & (Y < -4)] = .7
        p.poe(m, CABELO, s)
        for sx in (-1, 1):
            p.poe(elipse(6.8 * sx, -8.6, 1.7, 1.5), ACESS, 2.3)
    elif nome == "trancinhas":
        m = testa(lambda x: -4.4 + np.abs(x + 1.5) ** 1.3 * .3, fim_dir=4, fim_esq=2) if f else nuca(6)
        s = volume(m, 1.8, .9, luz=False)
        ang = np.arctan2(Y + 4, X - 1)
        s[miolo(m) & (np.sin(ang * 14) > .55)] = .6
        p.poe(m, CABELO, s)
        xs = (-11, -9, 7.6, 9.6, 11.4) if f else (-11, -8.6, -6.2, -3.8, -1.4, 1, 3.4, 5.8, 8.2, 10.8)
        for i, x in enumerate(xs):
            fim = 18 + (i * 7 % 4) - (abs(x) > 10) * 3
            g = (np.abs(X - x - np.sin(Y * .2 + i) * .5) < 1.05) & (Y > -2) & (Y < fim)
            t = np.where((np.floor(Y) + i) % 2 == 0, 1.1, 2.3)
            for q in ([tras] if f and abs(x) < 9.7 else [tras, p] if f else [p]):
                q.poe(g, CABELO, t).poe(g & (Y > fim - 2), OURO, 2.4)
    elif nome == "mullet":
        m = testa(lambda x: -3.4 + (np.floor(x) % 3 == 0) * 1.2, fim_dir=3, fim_esq=0) if f else nuca(8)
        m |= poli([(-8, -8), (-6, -13), (-3, -10.6), (0, -14), (3, -11), (7, -12.4), (9, -7)])
        t = (np.abs(X - (3 if f else 0)) < 8.6 - np.maximum(Y - 6, 0) * .18) & (Y > 0) & (Y < 15 + (np.floor(X) % 3 == 0) * 2.4)
        (tras if f else p).poe(t, CABELO, fios(t, cx=2, base=1.6 if f else 2))
        p.poe(m, CABELO, fios(m, cx=2, k=8))
    elif nome == "espetado":
        pts = [(-10, 1), (-13.5, -3), (-10.4, -5.4), (-15, -11), (-8.4, -11), (-9, -18.5), (-3.4, -13.4), (0, -21), (3.4, -13.6), (9, -19), (8.8, -11.4), (15.4, -11.4), (10.8, -5.6), (14, -2.6), (10.4, 1.4), (10.4, 5), (6.6, 3)]
        if f:
            pts += [(5.6, -3), (4, 1.6), (1.2, -3.4), (-2, 2), (-4, -3.4), (-6.6, 1), (-7.8, -3)]
        else:
            pts += [(5, 9), (2.4, 5.6), (0, 10), (-2.6, 5.6), (-5.4, 9), (-9, 4)]
        m = poli(pts)
        p.poe(m, CABELO, fios(m, cy=-4, k=9))
    elif nome == "sereia":
        onda = np.sin(Y * .62) * 1.5
        lado = (np.abs(X + onda * .8) < 12.6 - np.maximum(Y - 18, 0) * .8) & (Y > -4) & (Y < 26 - .03 * X ** 2)
        if f:
            tr = lado | CAPA & (Y > -4)
            tras.poe(tr, CABELO, fios(tr, k=12, base=1.5, brilho=False))
            m = testa(lambda x: -5.2 + np.abs(x - 3) ** 1.2 * .42, esq=-8, dir_=5.2, fim_esq=6, fim_dir=9)
            mech = ((X > 6.6 + onda * .4) | (X < -8.6 + onda * .4)) & lado & (Y > -2) & (Y < 21)
            p.poe(m | mech, CABELO, fios(m | mech, cx=3, k=11))
            for x, y in ((-10.4, 9), (9.6, 14), (-9.4, 16)):
                p.poe(elipse(x, y, 1.2, 1.2), ACESS, 2.8)
        else:
            m = CAPA | lado
            s = fios(m, k=12)
            p.poe(m, CABELO, s)
            for x, y in ((-6, 6), (5, 12), (-3, 18), (7, 3)):
                p.poe(elipse(x, y, 1.2, 1.2), ACESS, 2.8)
    if f:
        p = sombra_testa(p, p.a & (p.r == CABELO))
    return tras, p


CABELOS = [("puffs", "Dois puffs"), ("trancinhas", "Trancinhas longas"), ("mullet", "Mullet"), ("espetado", "Espetado"), ("sereia", "Cabelo de sereia")]


def chapeu(nome, v):
    p = Peca()
    f = v == "f"
    s1 = 1 if f else -1
    if nome == "boina":
        m = elipse(1.6 * s1, -8, 12, 5, 2.2) & (Y < -3.4)
        p.poe(m, CHAPEU, volume(m)).poe((np.abs(X) < 9.6) & (np.abs(Y + 4.2) < 1), CHAPEU, 1).poe(elipse(2 * s1, -13, 1, 1.2), CHAPEU, 1.2)
    elif nome == "cartola":
        copa = poli([(-7.6, -5), (-8.4, -20), (8.4, -20), (7.6, -5)])
        aba = elipse(0, -4.6, 13, 3)
        p.poe(copa, CHAPEU, volume(copa)).poe(copa & (Y > -9) & (Y < -5.6), DETALHE, 2).poe(aba, CHAPEU, volume(aba, 1.8))
    elif nome == "chef":
        m = bolotas([(-6, -14, 5), (0, -16.4, 5.6), (6, -14, 5), (0, -12, 6)])
        t = tom_cacho([(-6, -14, 5), (6, -14, 5), (0, -16.4, 5.6)], 2.6)
        b = (np.abs(X) < 9) & (Y > -10.6) & (Y < -3.6)
        s = volume(b, 2.6)
        s[b & (np.floor(X) % 4 == 0)] -= .5
        p.poe(m, BRANCO, t).poe(b, BRANCO, s)
    elif nome == "aniversario":
        m = poli([(-6.6, -6), (.6 * s1, -22), (6.6, -6)])
        s = volume(m)
        p.poe(m, CHAPEU, s).poe(m & (np.floor((Y + X * .4) / 3) % 2 == 0), DETALHE, s)
        p.poe(bolotas([(.6 * s1, -22, 2.4)]), OURO, tom_cacho([(.6 * s1, -22, 2.4)], 2.4)).poe((np.abs(X) < 7) & (np.abs(Y + 6) < 1), BRANCO, 2.4)
    elif nome == "noel":
        m = poli([(x * s1, y) for x, y in ((-9.6, -4), (-8, -11), (-2, -16.6), (7, -15.4), (13.6, -8), (14.6, -3.4), (11, -5), (9.6, -8), (9.8, -4))]) | (elipse(0, -6, 10.4, 7, 2.4) & (Y < -3.4))
        b = (np.abs(X) < 11.6) & (Y > -6.4) & (Y < -2) & (elipse(0, -4.2, 11.8, 2.6, 3))
        p.poe(m, VERM, volume(m)).poe(b, BRANCO, volume(b, 2.8)).poe(bolotas([(14 * s1, -2.4, 2.8)]), BRANCO, tom_cacho([(14 * s1, -2.4, 2.8)], 2.8))
    elif nome == "sapo":
        m = elipse(0, -4.6, 11.6, 9.4, 2.4) & (Y < -2.6)
        p.poe(m, CHAPEU, volume(m))
        for x in (-6.4, 6.4):
            o = elipse(x, -13, 3.7, 3.5)
            p.poe(o, CHAPEU, volume(o, 2.2))
            if f:
                p.poe(elipse(x - .5, -13, 2.5, 2.4), BRANCO, 3).poe(elipse(x - 1, -12.8, 1.2, 1.6), TINTA, 1)
        if f:
            p.poe((np.abs(Y + 4.4 + .02 * X ** 2) < .6) & (np.abs(X + 1) < 6), TINTA, 1.4).ponto([(-8, -6), (6, -6)], ROSA, 2.4)
    elif nome == "cacto":
        m = elipse(0, -4.4, 11.2, 8.6, 2.4) & (Y < -3)
        a = ((np.abs(X) < 3.2) & (Y < -10) & (Y > -20)) | elipse(0, -20, 3.2, 3)
        b = linha((3, -14), (7.6, -14.6), 1.5) | linha((7.6, -14.6), (7.8, -18.6), 1.5) | linha((-3, -12.6), (-7, -13), 1.4) | linha((-7, -13), (-7.2, -16.4), 1.4)
        q = m | a | b
        s = volume(q)
        s[miolo(q) & ((ii + jj * 2) % 5 == 0)] = 3.4
        p.poe(q, VERDE, s).poe(elipse(0, -23, 2.6, 1.8), CHAPEU, 2.6)
    elif nome == "aureola":
        r = np.hypot(X / 8.6, (Y + 15.4) / 2.8)
        p.poe((r < 1) & (r > .62), OURO, np.where(Y < -15.4, 2.4, 3.6))
    elif nome == "astronauta":
        r = np.hypot(X / 13.2, (Y + .6) / 12.4)
        aro = (r < 1) & (r > .86)
        p.poe(aro, BRANCO, volume((r < 1), 2.6))
        if f:
            p.poe((r < .86) & (np.abs(X + 7 + (Y + 5) * .5) < 1) & (Y < 0) & (Y > -9), BRANCO, 4).poe((r < .86) & (np.abs(X + 4.6 + (Y + 5) * .5) < .5) & (Y < -2) & (Y > -8), BRANCO, 3.6)
            p.poe(elipse(12, 1.4, 2.6, 3.4), CHAPEU, volume(elipse(12, 1.4, 2.6, 3.4), 2)).poe(linha((12, -2), (12.6, -14), .6), BRANCO, 1.6).poe(elipse(12.8, -15, 1.4, 1.4), VERM, 2.6)
        else:
            p.poe(r < .86, BRANCO, volume(r < .86, 2.3)).poe((np.abs(X) < 5) & (np.abs(Y - 1) < 3), CHAPEU, 2)
    return p


CHAPEUS = [("boina", "Boina", -4), ("cartola", "Cartola", -5), ("chef", "Chapéu de cozinha", -4), ("aniversario", "Chapéu de festa", 0), ("noel", "Gorro de Natal", -4), ("sapo", "Gorro de sapo", -3),
           ("cacto", "Gorro de mandacaru", -3), ("aureola", "Auréola", 0), ("astronauta", "Capacete espacial", -11)]


def oculos(nome):
    p = Peca()
    if nome == "aviador":
        for x in (-5, 2):
            m = (np.abs(X - x) < 3.7 - np.maximum(Y - 1.6, 0) * .5) & (Y > -1) & (Y < 5.2)
            p.poe(m, ACESS, np.where(Y < 1, 1.2, 2.2)).poe(m & (np.abs(X - x + Y - 1.4) < .9), BRANCO, 3).poe(m & ~miolo(m), OURO, 2)
        p.poe((np.abs(Y + .4) < .6) & (X > -9) & (X < 7), OURO, 2.4)
    elif nome == "estrela":
        for x in (-5, 2):
            a = np.arctan2(Y - 2, X - x) + np.pi / 2
            m = np.hypot(X - x, Y - 2) < 3.1 + 1.5 * np.cos(a * 5)
            p.poe(m, ACESS, volume(m, 2.5)).poe(elipse(x - 1, 1, .8, .8), BRANCO, 3.4)
        p.ponto([(5, 1), (6, 1)], ACESS, 1.4)
    elif nome == "monoculo":
        d = np.hypot(X - 2, Y - 2)
        p.poe((d < 3.8) & (d > 2.6), OURO, 2.2).poe(linha((4.6, 4.6), (7, 11), .5), OURO, 1.6)
    return p


OCULOS = [("aviador", "Aviador"), ("estrela", "Estrela"), ("monoculo", "Monóculo")]

ROUPAS = [("futebol", "Camisa de time", .5, 0), ("florida", "Camisa florida", .5, 0), ("remendada", "Camisa de quadrilha", 1, 0), ("terno", "Terno", 1, 0), ("quimono", "Quimono", 1, 0), ("esqueleto", "Esqueleto", 1, 0),
          ("astronauta", "Traje espacial", 1, 0), ("baiana", "Vestido de renda", .6, 13)]


def roupa(nome, v, w):
    p = Peca()
    f = v == "f"
    m = tronco_forma(w)
    s = volume(m)
    x0 = -1.5 if f else 1.5
    p.poe(m, ROUPA, s)
    gola = np.hypot((X - x0) / 1.4, Y + .5) < 2
    if nome == "futebol":
        p.poe(m & (np.floor((X - x0 + 20) / 2.6) % 2 == 0), DETALHE, s)
        if f:
            p.poe(gola & m, PELE, 1.2).poe(m & (np.hypot(X - x0 - 3.2, Y - 3) < 1.1), OURO, 2.4)
        else:
            p.poe(m & (np.abs(X - x0 + .5) < 2.2) & (np.abs(Y - 5) < 2.6), BRANCO, 3).ponto([(int(x0) - 1, 3), (int(x0), 3), (int(x0), 4), (int(x0) - 1, 5), (int(x0) - 1, 6)], TINTA, 1)
    elif nome == "florida":
        for x, y in ((-4, 2), (2, 1), (4.4, 5), (-1.6, 5.4), (-5, 8), (1.4, 8.4)):
            p.poe(m & (np.abs(X - x) + np.abs(Y - y) < 1.9), DETALHE, 2.4).poe(m & (np.hypot(X - x, Y - y) < .7), OURO, 2.6)
        p.poe(m & (np.abs(X + .6) < .6) & (Y > 3), VERDE, 2)
        if f:
            p.poe(gola & m, PELE, 1.2).poe(m & (np.abs(X - x0) < .5), ROUPA, .8)
    elif nome == "remendada":
        a, b = np.floor(X) % 4 == 0, np.floor(Y) % 4 == 1
        p.poe(m & (a | b), DETALHE, s - .3)
        for x, y, c in ((-3.6, 6.4, OURO), (3.2, 3, VERM), (2.6, 8, VERDE)):
            r = m & (np.abs(X - x) < 1.8) & (np.abs(Y - y) < 1.6)
            p.poe(r, c, 2).poe(r & ~miolo(r) & ((ii + jj) % 2 == 0), BRANCO, 3)
        if f:
            p.poe(gola & m, VERM, 2.4).poe(poli([(x0 - 3, -.5), (x0 + 3, -.5), (x0, 4)]) & m, VERM, 2)
    elif nome == "terno":
        if f:
            p.poe(poli([(x0 - 2.8, -1), (x0 + 2.8, -1), (x0, 6.4)]) & m, BRANCO, 2.8).poe(m & (np.abs(X - x0) < .9) & (Y > .4) & (Y < 5.6), DETALHE, 1.8)
            for k in (-1, 1):
                p.poe(linha((x0 + k * 3, -.5), (x0 + k * .4, 6.4), .7) & m, ROUPA, 3.2)
            p.ponto([(int(x0), 8)], OURO, 2.6).poe(m & (np.abs(X - x0 - 4) < 1.1) & (np.abs(Y - 3.4) < .6), DETALHE, 2.6)
        else:
            p.poe(m & (np.abs(X - x0) < .5) & (Y > 6), ROUPA, .6)
    elif nome == "quimono":
        p.poe(m & (Y > 5.6) & (Y < 8.4), DETALHE, 2).poe(m & (np.abs(Y - 7) < .6), OURO, 2.4)
        if f:
            p.poe(linha((x0 - 3.4, -.5), (x0 + 1.6, 6), .9) & m & (Y < 5.6), DETALHE, 2.6).poe(linha((x0 + 3.4, -.5), (x0 - .4, 4), .9) & m & (Y < 5.6), DETALHE, 2.2).poe(gola & m & (Y < 1), PELE, 1.4)
        else:
            b = elipse(x0, 7, 3, 2.6)
            p.poe(b & m, DETALHE, volume(b, 2.2))
        for x, y in ((-4.4, 3), (4.2, 2.4), (3.6, 9.2)):
            p.poe(m & (np.abs(X - x) + np.abs(Y - y) < 1.4), BRANCO, 2.8)
    elif nome == "esqueleto":
        p.poe(m & (np.abs(X - x0) < .7), DETALHE, 3)
        for y in (2, 4, 6):
            p.poe(m & (np.abs(Y - y - .5 + np.abs(X - x0) * .12) < .6) & (np.abs(X - x0) < 4.6 - y * .3), DETALHE, 3)
        p.poe(m & (elipse(x0, 9, 3.4, 1.2)), DETALHE, 2.8)
    elif nome == "astronauta":
        p.poe(m & (Y > 8.4), DETALHE, 1.8).poe(m & (Y < 1), DETALHE, 2)
        if f:
            q = m & (np.abs(X - x0) < 3) & (np.abs(Y - 4.6) < 2)
            p.poe(q, DETALHE, 1.4).ponto([(int(x0) - 2, 4), (int(x0) - 2, 5)], VERM, 2.6).ponto([(int(x0), 4)], VERDE, 2.8).ponto([(int(x0) + 1, 5)], OURO, 2.8)
    elif nome == "baiana":
        p.poe(m & (Y < 4) & (np.floor(X + Y) % 2 == 0), BRANCO, 3).poe(m & (Y > 7) & (Y < 8.6), DETALHE, 2.2)
        g = elipse(0, .8, w * .5, 2.4)
        p.poe(g, BRANCO, volume(g, 2.8)).poe(g & (np.floor(X) % 2 == 0) & (Y > 1.6), BRANCO, 1.6)
        if f:
            p.poe(gola & m & (Y < .6), PELE, 1.4)
    return p


def saia(nome, w, balanco):
    p = Peca()
    if nome == "baiana":
        comp, a = 12, 6.4
        m = poli([(-w * .45, -1), (w * .45, -1), (w * .5 + a + balanco * 1.6, comp), (-w * .5 - a + balanco * 1.6, comp)])
        s = volume(m, 2, .9)
        s[miolo(m) & (np.abs(np.sin((X - balanco * Y * .12) * .8 / (1 + Y * .05))) < .28)] -= .6
        p.poe(m, ROUPA, s)
        for y in (5, 8.4, 11.2):
            p.poe(m & (np.abs(Y - y + np.abs(np.sin(X * 1.1)) * .8) < .8), BRANCO, 3)
    else:
        comp, a = 5.4, 5.6
        m = poli([(-w * .45, -1), (w * .45, -1), (w * .5 + a + balanco, 3.6), (w * .5 + a - 1 + balanco, comp), (-w * .5 - a + 1 + balanco, comp), (-w * .5 - a + balanco, 3.6)])
        s = volume(m, 2.4, .8)
        s[miolo(m) & (np.floor(X * 1.0) % 3 == 0)] -= .8
        p.poe(m, CALCA, s).poe(m & (Y > comp - 1.6) & (np.floor(X) % 2 == 0), BRANCO, 3)
    return p


BAIXOS = [("rasgada", "Calça rasgada", 1.0, None), ("saia_tutu", "Tutu", .15, 5)]
SAPATOS = [("cano_alto", "Cano alto"), ("galocha", "Galocha"), ("patins", "Patins")]


def pescoco(nome, v, w):
    p = Peca()
    f = v == "f"
    if nome == "colar_flores":
        r = np.hypot((X + (1 if f else -1)) / (w * .36), (Y - 1) / 4.4)
        cores = (ACESS, BRANCO, ROSA, OURO)
        for k in range(12):
            a = k / 12 * 2 * np.pi
            x, y = (-1 if f else 1) + np.cos(a) * w * .36, 1.4 + np.sin(a) * 3.8
            if f and y < -.6 or not f and y > 3:
                continue
            p.poe(elipse(x, y, 1.6, 1.5), cores[k % 4], 2.4).ponto([(int(round(x - .5)), int(round(y - .5)))], cores[(k + 2) % 4], 3)
    elif nome == "medalha" and f:
        p.poe(linha((-w * .34, -.4), (-1.4, 5), .8), ACESS, 1.8).poe(linha((w * .26, -.4), (-1.4, 5), .8), ACESS, 2.4)
        d = elipse(-1.4, 6.4, 2.3, 2.3)
        p.poe(d, OURO, volume(d, 2.6)).ponto([(-2, 6)], BRANCO, 3)
    return p


PESCOCOS = [("colar_flores", "Colar de flores"), ("medalha", "Medalha")]


def costas(nome, v, w, b=0):
    p = Peca()
    f = v == "f"
    if nome == "fada":
        for s0 in (-1, 1):
            m = poli([(2 * s0, 3), (12.6 * s0 + b * .8, -7 - b), (15.6 * s0 + b, -2 - b), (11 * s0, 4.4)]) | poli([(2 * s0, 4), (11.6 * s0 + b * .6, 6), (12 * s0 + b * .6, 11.6 + b * .6), (6 * s0, 10)])
            p.poe(m, COSTAS, volume(m, 3.2, .9)).poe(miolo(m) & (np.abs(np.sin(X * .9 + Y * s0 * .5)) < .2), BRANCO, 3.4).poe(miolo(m, 2) & (np.floor(X * 3 + Y * 5) % 11 == 0), OURO, 3)
    elif nome == "jetpack":
        for s0 in (-1, 1):
            x = (2.6 if f else 0) + s0 * w * .27
            t = (np.abs(X - x) < 3) & (Y > -1) & (Y < 9)
            t |= elipse(x, -1, 3, 2.8)
            p.poe((np.abs(X - x) < 2) & (Y >= 9) & (Y < 13 + b), OURO, 3).poe((np.abs(X - x) < 1.1) & (Y > 11) & (Y < 16 + b * 1.6), VERM, 2.6)
            p.poe(t, COSTAS, volume(t, 2.3)).poe(t & (Y > 7.4), COSTAS, .8).poe(t & (np.abs(Y - 2) < .8), BRANCO, 2.8)
        if not f:
            p.poe((np.abs(X) < 1.2) & (np.abs(Y - 4) < 2.4), TINTA, 1.6)
    elif nome == "sanfona":
        x = 2 if f else 0
        m = (np.abs(X - x) < w * .5 + 1.6) & (Y > -1) & (Y < 10)
        s = volume(m)
        fole = m & (np.abs(X - x) < w * .28)
        p.poe(m, COSTAS, s).poe(fole, TINTA, np.where(np.floor(X) % 2 == 0, 1, 2.6)).poe(m & (np.abs(Y - 0) < .7), OURO, 2.2)
        if not f:
            p.poe(m & (X > x + w * .34) & (np.floor(Y) % 2 == 0) & (Y > 1), BRANCO, 3)
    elif nome == "casco":
        m = elipse(2 if f else 0, 5, w * .5 + 2.4, 7.4, 2.4)
        p.poe(m, COSTAS, volume(m, 2.2)).poe(m & ~miolo(m, 2) & miolo(m), OURO, 2.2)
        if not f:
            for cx, cy, r in ((0, 5, 2.6), (-5, 2, 1.7), (5, 2, 1.7), (-5, 8, 1.7), (5, 8, 1.7), (0, 0, 1.4), (0, 10.4, 1.3)):
                d = np.abs(X - cx) + np.abs(Y - cy) * .9
                p.poe(miolo(m, 2) & (d < r + .8), COSTAS, 1).poe(miolo(m, 2) & (d < r), COSTAS, 3)
    return p


COSTAS_L = [("fada", "Asas de fada"), ("jetpack", "Mochila a jato"), ("sanfona", "Sanfona nas costas"), ("casco", "Casco de tartaruga")]


def todas():
    q = {}
    for v in "fc":
        for n, _ in CABELOS:
            a, b = cabelo(n, v)
            q[f"cabtras_{n}_{v}"], q[f"cabelo_{n}_{v}"] = a, b
        for n, _, _ in CHAPEUS:
            q[f"chapeu_{n}_{v}"] = chapeu(n, v)
        for k, w in enumerate((11, 13, 15.4)):
            for r in ROUPAS:
                q[f"roupa_{r[0]}_{v}{k}"] = roupa(r[0], v, w)
            for n, _ in PESCOCOS:
                q[f"pescoco_{n}_{v}{k}"] = pescoco(n, v, w)
            for n, _ in COSTAS_L:
                for b in (-1, 0, 1):
                    q[f"costas_{n}_{v}{k}_{b + 1}"] = costas(n, v, w, b)
    for k, w in enumerate((11, 13, 15.4)):
        for b in (-1, 0, 1):
            for n in ("baiana", "saia_tutu"):
                q[f"saia_{n}_{k}_{b + 1}"] = saia(n, w, b)
    for n, _ in OCULOS:
        q[f"oculos_{n}"] = oculos(n)
    return q


CATALOGO = dict(cabelo=CABELOS, chapeu=[c[:2] for c in CHAPEUS], oculos=OCULOS, roupa=[r[:2] for r in ROUPAS], baixo=[b[:2] for b in BAIXOS], sapato=SAPATOS, pescoco=PESCOCOS, costas=COSTAS_L)
CORTE_CHAPEU = {c[0]: c[2] for c in CHAPEUS}
MANGAS = {r[0]: r[2] for r in ROUPAS}
SAIAS = {"baiana": 13}
PERNAS = {b[0]: b[2] for b in BAIXOS}
