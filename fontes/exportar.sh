#!/bin/bash
# Gera o Casinha.exe (um arquivo só). A base é o executável do Godot 4.8 que já acompanha o Cangaço: só é copiado.
cd "$(dirname "$0")/jogo"
. ../ferramentas.sh
T="$(cygpath -m "$(mktemp -d)")"; trap 'rm -rf "$T"; sed -i "s#^custom_template/release=.*#custom_template/release=\"MODELO\"#" export_presets.cfg' EXIT
cp "$MODELO_EXE" "$T/modelo.exe"
sed -i "s#^custom_template/release=.*#custom_template/release=\"$T/modelo.exe\"#" export_presets.cfg
"$G" --headless --path . --import > /dev/null 2>&1
"$G" --headless --path . --export-release Windows "$T/Casinha.exe" 2>&1 | grep -vE "^$|Godot Engine|savepack|^\[ *[0-9]+%"
[ -s "$T/Casinha.exe" ] && cp "$T/Casinha.exe" ../../Casinha.exe.novo && mv -f ../../Casinha.exe.novo ../../Casinha.exe && ls -la ../../Casinha.exe
