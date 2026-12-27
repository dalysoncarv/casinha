"""Folha de prova das peças novas. Uso: prova_novos.py saida.png [lado inicial] [tipo ...]"""
import sys

import prova_base
from moveis_novos import CATALOGO

prova_base.folha(sys.argv[1], CATALOGO, sys.argv[2:])
