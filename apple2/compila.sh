#!/bin/bash
# Compila o Eletromania (Apple II Plus e IIe) e monta o disco. Precisa de ca65/ld65, Python 3 e cadius.
# Uso, dentro da pasta apple2: bash compila.sh
set -e
rm -rf build; mkdir -p build/add
python3 ../comum/gera_desenhos_v1.48.py build/sprites.inc
# monta: $1 = pasta de saida, $2 = opcao do ca65, $3 = simbolos usados pelo modulo de som
monta() {
  W=build/$1; mkdir -p $W; cp build/*.inc $W/
  ca65 $2 -g -I $W -I src --bin-include-dir build -o $W/e.o src/eletromania_v1.52.s
  ld65 -C ferramentas/eletro.cfg -Ln $W/lab.txt -o $W/ELETRO.bin $W/e.o
  mv $W/ELETRO.bin.dados $W/DADOS.bin
  W=$W S="$3" python3 - <<'P'
import os
W=os.environ['W']; L={l.split()[2].lstrip('.'):int(l.split()[1],16) for l in open(W+'/lab.txt')}
open(W+'/jogo.inc','w').write(''.join('V_%s = $%04X\n'%(n,L[n]) for n in os.environ['S'].split()))
P
  ca65 $2 -g -I $W -I src -o $W/s.o src/som_v1.52.s
  ld65 -C ferramentas/som.cfg -o $W/SOM.bin $W/s.o
}
BASE="vbl so_tec mb txt_bat txt_cal txt_des txt_fim aj_ini"
monta iie  ""          "$BASE"
monta plus "-D PLUS=1" "$BASE botao atraso"
ca65 -o build/y.o src/system_v1.52.s
ld65 -C ferramentas/system.cfg -o build/ELETRO.SYSTEM build/y.o
# disco: parte da imagem publicada (que ja tem o ProDOS) e troca os arquivos do jogo
D=build/ELETROMANIA.po
cp disco/ELETROMANIA_AppleII_v0.9.6beta.po $D
cp build/ELETRO.SYSTEM "build/add/ELETRO.SYSTEM#FF2000"
cp dados/TITULO_v1.34.bin "build/add/TITULO#062000"
cp build/iie/ELETRO.bin  "build/add/ELETRO#064000"
cp build/iie/SOM.bin     "build/add/SOM#06A100"
cp build/iie/DADOS.bin   "build/add/DADOS#060900"
cp build/plus/ELETRO.bin "build/add/ELETRO2P#064000"
cp build/plus/SOM.bin    "build/add/SOM2P#06A100"
for f in ELETRO.SYSTEM TITULO ELETRO SOM DADOS ELETRO2P SOM2P; do cadius DELETEFILE $D /ELETROMANIA/$f >/dev/null; done
for f in build/add/*; do cadius ADDFILE $D /ELETROMANIA/ "$f" >/dev/null; done
echo "disco pronto: $D"
