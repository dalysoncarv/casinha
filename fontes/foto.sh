#!/bin/bash
# Abre o jogo fora da tela, sem roubar o foco, e tira fotos. Uso: foto.sh <pasta de saída> [mais argumentos]
# Várias levas ao mesmo tempo: foto.sh <pasta> --quais=loja / --quais=missoes (cada leva abre um jogo com a sua própria pasta de salvamento)
cd "$(dirname "$0")/jogo"
. ../ferramentas.sh
printf '[display]\nwindow/size/no_focus=true\nwindow/size/initial_position_type=0\nwindow/size/initial_position=Vector2i(-6000, 60)\nwindow/size/window_width_override=%s\nwindow/size/window_height_override=%s\n' "${LARG:-1920}" "${ALTU:-1080}" > override.cfg
trap 'rm -f override.cfg' EXIT
D="$1"; shift; mkdir -p "$D"
leva() {
  local n=$1; shift; local s="$D/saida_$n.txt"
  timeout ${LIMITE:-60} "$G" --path . --audio-driver Dummy -- --foto="$D" --pasta="$D/salvo_$n" "$@" > "$s" 2>&1 & local p=$!
  # um erro no meio deixa o roteiro parado: não espera à toa
  while kill -0 $p 2>/dev/null; do sleep 0.5; grep -q "SCRIPT ERROR" "$s" && { sleep 1; kill $p; break; }; done
  grep -vE "^$|Godot Engine|OpenGL API" "$s"
}
n=0; a=()
for x in "$@" /; do
  if [ "$x" = / ]; then [ ${#a[@]} -gt 0 ] && { n=$((n+1)); leva $n "${a[@]}" & }; a=(); else a+=("$x"); fi
done
wait
