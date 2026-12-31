#!/bin/sh
# Monta o Eletromania do ZX Spectrum/TK90X. Precisa de sjasmplus (PATH ou variavel SJASMPLUS) e Python 3.
set -e
cd "$(dirname "$0")"
SJ=${SJASMPLUS:-sjasmplus}; PY=${PYTHON:-python3}
mkdir -p build
$PY -I ferramentas/gera_dados_v1.04.py ../comum/gera_desenhos_v1.50.py build/dados.inc
$PY -I ferramentas/gera_tab_v1.04.py ../msx/ferramentas/gera_tab_v1.04.py ../msx/dados/capa_v1.04.json ../apple2/src/som_v1.52.s build
cd src; $SJ --nologo --sym=../build/eletro.sym eletro_v1.04.asm; cd ..
$PY -I ferramentas/monta_v1.04.py build/eletro.bin build/capa.scr build
