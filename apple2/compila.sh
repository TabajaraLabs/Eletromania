#!/bin/bash
# Compila o Eletromania (Apple IIe) e monta o disco. Precisa de ca65/ld65, Python 3 e cadius.
# Uso, dentro da pasta apple2: bash compila.sh
set -e
mkdir -p build/add
python3 ferramentas/gera_v1.46.py build/sprites.inc
ca65 -g -I build -I src --bin-include-dir build -o build/e.o src/eletromania_v1.46.s
ld65 -C ferramentas/eletro.cfg -Ln build/lab.txt -o build/ELETRO.bin build/e.o
mv build/ELETRO.bin.dados build/DADOS.bin
python3 - <<'P'
L={l.split()[2].lstrip('.'):int(l.split()[1],16) for l in open('build/lab.txt')}
open('build/jogo.inc','w').write(''.join('V_%s = $%04X\n'%(n,L[n]) for n in ('vbl','so_tec','mb','txt_bat','txt_cal','txt_des','txt_fim','aj_ini')))
P
ca65 -g -I build -I src -o build/s.o src/som_v1.46.s
ld65 -C ferramentas/som.cfg -o build/SOM.bin build/s.o
ca65 -o build/y.o src/system_v1.41.s
ld65 -C ferramentas/system.cfg -o build/ELETRO.SYSTEM build/y.o
# disco: parte da imagem publicada (que ja tem o ProDOS) e troca os arquivos do jogo
D=build/ELETROMANIA.po
cp disco/ELETROMANIA_AppleII_v0.9beta.po $D
cp build/ELETRO.SYSTEM "build/add/ELETRO.SYSTEM#FF2000"
cp dados/TITULO_v1.33.bin "build/add/TITULO#062000"
cp build/ELETRO.bin "build/add/ELETRO#064000"
cp build/SOM.bin "build/add/SOM#06A100"
cp build/DADOS.bin "build/add/DADOS#060900"
for f in ELETRO.SYSTEM TITULO ELETRO SOM DADOS; do cadius DELETEFILE $D /ELETROMANIA/$f >/dev/null; done
for f in build/add/*; do cadius ADDFILE $D /ELETROMANIA/ "$f" >/dev/null; done
echo "disco pronto: $D"
