# Onde estão o Godot e a base do executável. Procura perto do projeto e, se não achar, na pasta do Cangaço.
for R in "$RAIZ_FERRAMENTAS" "../../.." "/c/Users/$USERNAME/Downloads/Cangaco_Windows_v3"; do
  [ -n "$R" ] && [ -f "$R/Ferramentas/godot/Godot_v4.8-stable_win64_console.exe" ] && RAIZ="$(cygpath -m "$(cd "$R" && pwd)")" && break
done
[ -n "$RAIZ" ] || { echo "Não achei a pasta Ferramentas com o Godot 4.8. Diga onde ela está em RAIZ_FERRAMENTAS."; exit 1; }
G="$RAIZ/Ferramentas/godot/Godot_v4.8-stable_win64_console.exe"
MODELO_EXE="$RAIZ/Cangaco_Windows_v6/Cangaco/Cangaco.exe"
