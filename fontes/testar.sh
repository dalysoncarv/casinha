#!/bin/bash
# Roda todos os testes sem abrir janela, todos ao mesmo tempo. Uso: testar.sh [pasta temporária]
cd "$(dirname "$0")/jogo"
. ../ferramentas.sh
T="${1:-$(cygpath -m "$(mktemp -d)")}"; mkdir -p "$T"
"$G" --headless --path . --import > "$T/importa.txt" 2>&1
for t in escrita casa spotify salvo vida tela loja; do
  rm -rf "$T/salvo_$t"; mkdir -p "$T/salvo_$t"
  ( timeout 75 "$G" --headless --path . res://testes/teste_$t.tscn -- --pasta="$T/salvo_$t" > "$T/$t.txt" 2>&1; echo "saída $?" >> "$T/$t.txt" ) & P="$P $!"
done
wait $P
for t in escrita casa spotify salvo vida tela loja; do grep -vE "^$|^Godot Engine" "$T/$t.txt" | grep -v "saída 0"; done
