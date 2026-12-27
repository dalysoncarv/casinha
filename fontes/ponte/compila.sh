#!/bin/bash
# Monta a ponte com o Spotify usando o compilador que já vem no Windows. Nada é baixado.
cd "$(dirname "$0")"
N=/c/Windows/Microsoft.NET; M='C:\Windows\System32\WinMetadata'; F="$N/Framework64/v4.0.30319"
R=()
for d in System.Runtime System.Runtime.InteropServices.WindowsRuntime; do
	R+=("/r:$(cygpath -w "$(ls $N/assembly/GAC_MSIL/$d/v4.0*/$d.dll | head -1)")")
done
for w in Foundation Media Storage Devices Graphics Data System UI ApplicationModel; do R+=("/r:$M\\Windows.$w.winmd"); done
faz() { MSYS_NO_PATHCONV=1 "$F/csc.exe" /nologo /noconfig /optimize+ /utf8output /codepage:65001 /platform:x64 /target:$1 "/out:$2" /r:System.dll /r:System.Core.dll "${R[@]}" "$3"; }
faz winexe '..\jogo\ponte\ponte.bin' Ponte.cs && faz winexe '..\jogo\testes\CasinhaFalso.exe' Falso.cs
