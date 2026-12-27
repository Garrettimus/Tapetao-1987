#!/bin/bash
# Gera os quatro disquetes do Tapetao 1987 a partir das fontes.
# Precisa de: gcc, g++, python3 com numpy e Pillow, e o montador sjasmplus (no PATH ou em SJASM=/caminho).
set -e
cd "$(dirname "$0")"
SJ="${SJASM:-sjasmplus} --nologo"
mkdir -p gen out bin e2/gen e3/gen
for e in e2 e3; do ln -sfn ../tools $e/tools; ln -sfn ../src $e/src; ln -sfn ../out $e/out; done
echo "== fonte e arte"
python3 tools/mkfont.py
cp arte/* gen/
python3 -c "a=open('gen/abertura.bin','rb').read()+open('gen/abtxt.bin','rb').read();open('gen/abpack.bin','wb').write(a.ljust(57344,b'\xff'))"
for e in e2 e3; do cp gen/font.json gen/abertura.bin gen/abtxt.bin gen/abpack.bin $e/gen/; done
echo "== estradas em 3D (vista da direita e da esquerda)"
# x86-64-v3 deixa o resultado identico byte a byte ao dos discos publicados; em outro processador, retire essa opcao
C="gcc -O3 -march=x86-64-v3 -ffast-math -w"
for v in world world2 world3; do
  $C tools/$v.c -o bin/$v -lm
  $C -DLAT=-3.66f '-DOUT="gen/framesb.raw"' tools/$v.c -o bin/${v}b -lm
done
g++ -O3 -w tools/enc.cpp -o bin/enc; g++ -DEST2 -O3 -w tools/enc.cpp -o bin/enc2; g++ -DEST3 -O3 -w tools/enc.cpp -o bin/enc3
bin/worldb; bin/world; (cd e2; ../bin/world2b; ../bin/world2); (cd e3; ../bin/world3b; ../bin/world3)
echo "== compressao em tiles"
python3 tools/desl.py
bin/enc th0=370 th1=265 thp=250 cap=45 t1b=400 tpb=500 cb=34
(cd e2; ../bin/enc2 th0=330 th1=245 thp=160 cap=46 t1b=300 tpb=300)
(cd e3; ../bin/enc3 th0=395 th1=280 thp=280 cap=42 t1b=430 tpb=600 cb=32)
python3 tools/verify.py; (cd e2; python3 tools/verify.py); (cd e3; python3 tools/verify.py)
echo "== cabine e veiculos"
python3 tools/cabin.py; (cd e2; EST=2 python3 tools/cabin.py); (cd e3; EST=3 python3 tools/cabin.py)
echo "== programa e disquetes"
python3 tools/mkdata.py 1; (cd e2; python3 tools/mkdata.py 2); (cd e3; python3 tools/mkdata.py 3)
for f in cab.inc vmeta.inc dataaddr.inc disco.inc wheel.bin; do cmp gen/$f e2/gen/$f; cmp gen/$f e3/gen/$f; done
(cd src; $SJ -DDISCO tapetao.asm; $SJ -DDISCO -DESTR2 tapetao.asm; $SJ -DDISCO -DESTR3 tapetao.asm; $SJ loader.asm)
python3 tools/mkdsk.py "${BASE:-base/virgem.dsk}"
echo "Pronto: os disquetes estao em out/"
