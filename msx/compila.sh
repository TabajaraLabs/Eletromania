#!/bin/sh
# Monta a ROM (32K) do Eletromania para MSX1. Precisa de sjasmplus (no PATH ou na variavel SJASMPLUS) e Python 3.
# Uso, dentro da pasta msx: sh compila.sh
set -e
cd "$(dirname "$0")"
SJ=${SJASMPLUS:-sjasmplus}
PY=${PYTHON:-python3}
mkdir -p build
$PY -I ferramentas/gera_dados_v1.02.py ../comum/gera_desenhos_v1.50.py build/dados.inc
# a capa ja vem pronta em dados/; para refazer (precisa de Pillow e da fonte Poppins):
#   $PY -I ferramentas/gera_capa_v1.02.py ../comum/capa_v1.35.py dados/capa_v1.02.json build/capa_previa.png
$PY -I ferramentas/gera_tab_v1.02.py dados/capa_v1.02.json build/tab.inc
cd src
$SJ --nologo --sym=../build/eletro32.sym -DCAPA32 eletro_v1.02.asm
