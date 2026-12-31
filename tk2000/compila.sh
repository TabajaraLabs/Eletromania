#!/bin/bash
# Compila o Eletromania (TK2000) e monta o disco. Precisa de ca65/ld65, Python 3 e AppleCommander (comando ac).
# Uso, dentro da pasta tk2000: bash compila.sh
set -e
mkdir -p build
python3 ../comum/gera_desenhos_v1.48.py build/sprites.inc tk
ca65 -g -I build -I src --bin-include-dir build -o build/e.o src/eletromania_tk_v1.02.s
ld65 -C ferramentas/eletro.cfg -Ln build/lab.txt -o build/ELETRO.bin build/e.o
mv build/ELETRO.bin.dados build/DADOS.bin
python3 - <<'P'
L={l.split()[2].lstrip('.'):int(l.split()[1],16) for l in open('build/lab.txt')}
open('build/jogo.inc','w').write(''.join('V_%s = $%04X\n'%(n,L[n]) for n in ('vbl','kread','kclr','atraso','txt_bat','txt_cal','txt_des','txt_fim','aj_ini')))
P
ca65 -I build -I src -o build/x.o src/extra_tk_v1.02.s
ld65 -C ferramentas/som.cfg -o build/SOM.bin build/x.o
ca65 -o build/y.o src/system_tk_v1.02.s
ld65 -C ferramentas/system.cfg -o build/ELETRO.SYSTEM build/y.o
# disco: parte da imagem publicada (que ja tem o TKProDOS) e troca os arquivos do jogo
P=build/ELETROMANIA_TK2000.po
cp disco/ELETROMANIA_TK2000_v0.9beta.po $P
for f in ELETRO.SYSTEM TITULO ELETRO DADOS SOM; do ac -d $P $f; done
ac -p $P ELETRO.SYSTEM SYS 0x2000 < build/ELETRO.SYSTEM
ac -p $P TITULO BIN 0x2000 < dados/TITULO_v1.33.bin
ac -p $P ELETRO BIN 0x4000 < build/ELETRO.bin
ac -p $P DADOS BIN 0x0900 < build/DADOS.bin
ac -p $P SOM BIN 0xA100 < build/SOM.bin
python3 ferramentas/po_para_dsk_v1.01.py $P build/ELETROMANIA_TK2000.dsk
echo "disco pronto: build/ELETROMANIA_TK2000.dsk"
