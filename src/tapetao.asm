; TAPETAO 1987 - prototipo da Serra do Mar para MSX2 (ROM ASCII8; mesmos bancos de 8 KB da MegaRAM)
        DEVICE NOSLOT64K
        IFDEF DISCO
        INCLUDE "banksd.inc"
B2      equ 8000h      ; MegaRAM: escrita em modo de selecao troca o banco
B3      equ 0A000h
        ELSE
        INCLUDE "banks.inc"
B2      equ 7000h      ; ASCII8: janela 8000h
B3      equ 7800h      ; janela A000h
        ENDIF
        INCLUDE "../gen/disco.inc"
        INCLUDE "../gen/cab.inc"
        IFDEF ESTR3
        INCLUDE "../e3/gen/route.inc"
        ELSE
        IFDEF ESTR2
        INCLUDE "../e2/gen/route.inc"
        ELSE
        INCLUDE "../gen/route.inc"
        ENDIF
        ENDIF
        INCLUDE "../gen/dataaddr.inc"
VDW     equ 98h
VDC     equ 99h
VDP_    equ 9Ah
HKEYI   equ 0FD9Ah
HTIMI   equ 0FD9Fh
NEWKEY  equ 0FBE5h
SA0     equ 3800h      ; cores+atributos de sprites, conjunto 0 (pagina 0) e 1 (pagina 1, mesmo endereco)
NCOL    equ 30
; ---- variaveis
        ORG 0C000h
VPATR   ds 3328        ; desenhos dos veiculos
COLR    ds 2048        ; colunas de cor
NAMEB   ds 360         ; nomes do para-brisa
SPC     ds 512         ; cores dos sprites
SPA     ds 128         ; atributos
VCOL    ds 864
vars:
vb      db 0
lastvb  db 0
flipreq db 0
nR2     db 0
nR4     db 0
nR10    db 0
nR5     db 0
nR6     db 0
curR6   db 0
vpage   db 0           ; pagina de desenhos do para-brisa
nsel    db 0           ; tabela de nomes visivel
ssel    db 0           ; conjunto de sprites visivel
palsel  dw 0
stbank  db 0
stptr   dw 0
tabptr  dw 0
frleft  db 0           ; quadros que faltam no trecho
key1    db 0
due     db 0
posf    ds 3
rec     ds 17
rtptr   dw 0
rtleft  db 0
rtidx   db 0
v       ds 3           ; km/h: fracao(2), inteiro
acc     dw 0
acch    db 0
gear    db 0
rpm     db 0
temp    dw 0
fmot    db 0
thr     db 0
brk     db 0
steer   db 0
latx    dw 0
offr    db 0
pan     db 0
cargo   dw 0
frag    db 0
fines   db 0
timeS   dw 0
tsub    db 0
late    db 0
mode    db 0           ; 0 abertura 1 jogo 2 fim
choice  db 0
kcur    db 0
kold    db 0
kedge   db 0
kaux    db 0
kauxo   db 0
kauxe   db 0
shiftc  db 0
wpose   db 0
wreq    db 0
wstep   db 0
nidx    ds 3
nold    ds 3
msgt    db 0
msgp    dw 0
textd   db 0
blink   db 0
sfxA    db 0           ; tipo
sfxT    db 0           ; tempo
rnd     dw 0
tr      ds 2*12        ; veiculos: tipo,vel,d(2),faixa,tempo,tam0,tam1,x,y
nsp     db 0
spcp    dw 0
spap    dw 0
hornt   db 0
kmv     db 0
prog    dw 0
hitcd   db 0
slowm   db 0
TX      ds 32
PXB     ds 4
FONTR   ds 512
T1      ds 18
T2      ds 18
T3      ds 18
psgv    ds 14
mk      db 0
wraw    db 0
wprev   db 0
wpos    db 0
whas    db 0
latfr   db 0
panrd   db 0
kmac    dw 0
tfr     db 0
vsz     db 0
vcw     db 0
vch     db 0
vcp     dw 0
vhh     db 0
vy      db 0
vpt     db 0
thh     db 0
tempo   db 0
wip     db 0
wiph    db 0
curmod  db 0
intun   db 0
frtun   db 0
spun    db 0
ctl     db 0           ; 0 teclado/joystick/Atari, 1 volante do Coleco
cpos    dw 0           ; -128..+128 (128 pulsos por volta)
cfr     db 0
kkh     db 0
shake   db 0
vx      dw 0
vx0     dw 0
tela8   db 0
wpg     db 0
megas   db 0
musp    dw 0
must    db 0
musv    ds 3
muse    db 0
muson   db 0
mitem   db 0
fcol    db 0
estr    db 0
pblk    db 0
rlt     db 0           ; veiculo atras, na esquerda: tipo, distancia
rld     dw 0
rrt     db 0           ; carreta ultrapassada, no espelho direito
rrd     dw 0
prevl   db 0
honk    db 0
nivel   db 0
fkh     db 0
lit     db 0
lidx    db 0
farol   db 0
farh    db 0
zon     db 0           ; 1 ponte, 2 atoleiro
erroc   db 0
acao    db 0
act     db 0           ; vista em uso: 0 = da faixa da direita, 1 = da esquerda
shp     db 0           ; pagina da copia dos desenhos
upl     db 0           ; manda para a VRAM?
bsg     dw 0           ; pedaco e posicao da vista B
bpt     dw 0
pg8     db 0           ; pagina da SCREEN 8: 0 = menu, 4 = figura da abertura
figok   db 0           ; a figura ainda esta inteira?
paus    db 0
rtrep   db 0           ; voltas de tunel que faltam
apag    db 0           ; quadros ate clarear a tela
pago    dw 0           ; pedagios
ped     db 0           ; parado no pedagio
pauh    db 0
; copias em RAM dos desenhos carregados (numero baixo, alto e cor), depois da abertura
SOM0    equ 0E000h     ; terco de cima
SOMA    equ 0E300h     ; chao, vista A
SOMB    equ 0E600h     ; chao, vista B
NAMBB   equ 0E900h
BBUF    equ 0EA00h
D_ABT   equ 0B800h     ; textos da abertura, na RAM da pagina 2
PARM    equ 0C003h
CARGA   equ 0B000h     ; copia do carregador, na RAM da pagina 2
ABTR    equ 0E000h     ; textos piscantes da abertura (1968 bytes)
varend:

        ORG 4000h
        IFDEF DISCO
        jp DSTART
        ELSE
        db "AB"
        dw START
        ds 12
        ENDIF
; ---------------------------------------------------------------- utilidades
        MACRO SETBANK2
        ld (B2),a
        ENDM
        MACRO SETBANK3
        ld (B3),a
        ENDM
wreg:   ; a = valor, c = registrador
        di
        out (VDC),a
        ld a,c
        or 80h
        out (VDC),a
        ei
        ret
setw:   ; hl = endereco (14 bits)
        di
        ld a,l
        out (VDC),a
        ld a,h
        and 3Fh
        or 40h
        out (VDC),a
        ei
        ret
setpg:  ; a = bits 14-16
        ld c,14
        jr wreg
mul8:   ; hl = a*e
        ld hl,0
        ld d,0
        ld b,8
.l:     rrca
        jr nc,.n
        add hl,de
.n:     sla e
        rl d
        djnz .l
        ret
copyv:  ; hl -> VRAM, bc bytes (endereco ja posto)
        ld a,b
        ld b,c
        inc b
        dec b
        jr z,.m
        ld c,VDW
.a:     outi
        jr nz,.a
        ld c,a
        jr .n
.m:     ld c,a
.n:     ld a,c
        or a
        ret z
        ld c,VDW
        ld b,0
.b:     outi
        jr nz,.b
        dec a
        jr nz,.b
        ret
; ---------------------------------------------------------------- inicio
        IFDEF DISCO
; chamado pelo carregador: a = slot da MegaRAM; paginas 1 e 2 em RAM, dados iniciais em 8000h
DSTART: di
        ld sp,0F000h
        push af
        ld hl,vars
        ld de,vars+1
        ld bc,varend-vars-1
        ld (hl),0
        ldir
        pop af
        ld (megas),a
        call lepar
        ld hl,D_ABT
        ld de,ABTR
        ld bc,ABW*ABH*2
        ldir
        call comeco
        ld a,(megas)
        ld h,80h
        call 24h
        out (8Eh),a     ; MegaRAM em modo de selecao de bancos
        ei
        ld a,(acao)     ; 0 = ligou agora, 1 = estrada carregada, 2 = nao deu
        or a
        jp z,ABERTURA
        dec a
        jp z,PARTIDA
        ld (erroc),a
        jp MENU
PARTIDA:call go8
        jp MENU2.g1
; opcoes do menu, guardadas no carregador enquanto o disco usa a memoria
OPCS    dw estr,choice,tempo,nivel,ctl,whas
lepar:  ld de,PARM
        ld a,(de)
        push af
        inc de
        ld hl,OPCS
        ld b,6
.l:     push bc
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        ld a,(de)
        inc de
        ld (bc),a
        pop bc
        djnz .l
        pop af
        ld (acao),a
        ret
        ELSE
START:  di
        ld sp,0F000h
        ld a,1
        ld (6800h),a
        ; mantem a pagina 2 no mesmo slot do cartucho
        in a,(0A8h)
        call 138h       ; RSLREG
        rrca
        rrca
        and 3
        ld c,a
        ld b,0
        ld hl,0FCC1h
        add hl,bc
        ld a,(hl)
        and 80h
        or c
        ld c,a
        inc hl
        inc hl
        inc hl
        inc hl
        ld a,(hl)
        and 0Ch
        or c
        ld h,80h
        call 24h        ; ENASLT
        di
        ld hl,vars
        ld de,vars+1
        ld bc,varend-vars-1
        ld (hl),0
        ldir
        ld a,(2Dh)
        or a
        jr nz,.m2
        ; MSX1: avisa e para
        ld hl,.err
.pe:    ld a,(hl)
        or a
        jr z,$
        call 0A2h
        inc hl
        jr .pe
.err:   db 12,"TAPETAO 1987 PRECISA DE MSX2",0
.m2:    ld a,(ESTR)
        dec a
        ld (estr),a
        call comeco
        jp ABERTURA
        ENDIF
comeco: ld hl,PALS
        ld (palsel),hl
        ld a,0C3h
        ld (HKEYI),a
        ld hl,isrk
        ld (HKEYI+1),hl
        ld (HTIMI),a
        ld hl,isrv
        ld (HTIMI+1),hl
        call inivdp
        call inigfx
        ld a,07h
        ld e,0B8h
        jp wpsg
inivdp: ld hl,.t
.l:     ld a,(hl)
        inc hl
        cp 0FFh
        ret z
        ld c,a
        ld a,(hl)
        inc hl
        call wreg
        jr .l
.t:     db 0,14h, 1,22h, 2,06h, 3,0FFh, 4,03h, 5,77h, 6,0Bh, 7,0, 8,28h, 9,0, 10,0, 11,0, 13,0, 14,0, 15,0, 18,0, 19,100, 23,0, 45,0, 0FFh
; R0: modo grafico 3 (M4=1? G3: M3..M5=010) + IE1 ; R8: TP=1, SPD=0, 64K DRAM
inigfx: ; zera a VRAM usada
        xor a
        call zera
        ld a,1
        call zera
        ld a,4
        call zera
        IFNDEF DISCO
        ld a,BINI
        ld (B2),a
        inc a
        ld (B3),a
        ENDIF
        ld hl,D_COLS
        ld de,COLR
        ld bc,2048
        ldir
        ld hl,D_VCOL
        ld de,VCOL
        ld bc,864
        ldir
        ld hl,D_FONT
        ld de,FONTR
        ld bc,512
        ldir
        IFDEF DISCO
        ld hl,D_VPAT
        ELSE
        ld a,BVP
        ld (B2),a
        ld hl,8000h
        ENDIF
        ld de,VPATR
        ld bc,3328
        ldir
        IFNDEF DISCO
        ld a,BINI
        ld (B2),a
        inc a
        ld (B3),a
        ENDIF
        ; desenhos fixos nas duas paginas
        xor a
        call pgs
        ld a,1
        call pgs
        ; nomes nas duas tabelas
        xor a
        call setpg
        ld hl,1800h
        call setw
        ld hl,D_NAMES
        ld bc,768
        call copyv
        ld hl,1C00h
        call setw
        ld hl,D_NAMES
        ld bc,768
        call copyv
        ; sprites do painel: lampada (padrao 3)
        ld a,4
        call setpg
        ld hl,32*3
        call setw
        ld hl,D_FIX+192
        ld bc,32
        call copyv
        ; espelho (24 a 29 e 60 a 62), limpador e chuva (48 a 59)
        ld a,4
        call setpg
        ld hl,0800h+32*24
        call esp1
        ld hl,1000h+32*24
        call esp1
        ld hl,0800h+32*48
        call setw
        ld hl,D_FIX+224
        ld bc,384
        call copyv
        ld hl,1000h+32*48
        call setw
        ld hl,D_FIX+224
        ld bc,384
        call copyv
        ; microfone nos dois geradores do mundo (padroes 60 e 61)
        ld a,4
        call setpg
        ld hl,0800h+32*18
        call .mic
        ld hl,1000h+32*18
.mic:   call setw
        ld hl,D_FIX
        ld bc,192
        call copyv
        ret
esp1:   push hl
        call setw
        ld hl,D_ESP
        ld bc,192
        call copyv
        pop hl
        ld bc,32*36
        add hl,bc
        call setw
        ld hl,D_ESP+192
        ld bc,96
        jp copyv
zera:   call setpg
        ld hl,0
        call setw
        ld bc,4000h
zl:     xor a
        out (VDW),a
        dec bc
        ld a,b
        or c
        jr nz,zl
        ret
pgs:    call setpg
        ld hl,0
        ld de,D_ST0P
        ld bc,ST0N*8
        call .cp
        ld hl,2000h
        ld de,D_ST0C
        ld bc,ST0N*8
        call .cp
        ld hl,0800h
        ld de,D_ST1P
        ld bc,ST1N*8
        call .cp
        ld hl,2800h
        ld de,D_ST1C
        ld bc,ST1N*8
        call .cp
        ld hl,1000h+ST2S*8
        ld de,D_ST2P
        ld bc,ST2N*8
        call .cp
        ld hl,3000h+ST2S*8
        ld de,D_ST2C
        ld bc,ST2N*8
        call .cp
        ld hl,1000h
        ld de,D_FONT
        ld bc,512
        call .cp
        ld hl,3000h
        call setw
        ld bc,512
.fc:    ld a,61h
        out (VDW),a
        dec bc
        ld a,b
        or c
        jr nz,.fc
        ret
.cp:    push de
        call setw
        pop hl
        jp copyv
; ---------------------------------------------------------------- interrupcoes
isrk:   ld a,(tela8)
        or a
        ret nz
        ; linha 102: troca para a paleta do painel
        ld a,1
        out (VDC),a
        ld a,8Fh
        out (VDC),a
        in a,(VDC)
        rrca
        ld a,0
        out (VDC),a
        ld a,8Fh
        out (VDC),a
        ret nc
        ld a,(lit)
        or a
        jr z,.pan
        ld hl,lidx
        ld a,(hl)
        cp 3
        jr nc,.pan
        inc (hl)
        ld e,a          ; faixa clareada pelo farol
        ld d,0
        ld hl,FLIN+1
        add hl,de
        ld a,(hl)
        out (VDC),a
        ld a,93h
        out (VDC),a
        ld a,e
        add a,a
        add a,a
        add a,a
        add a,a
        ld e,a
        ld hl,FPAL
        add hl,de
        ld a,1
        out (VDC),a
        ld a,90h
        out (VDC),a
        ld bc,0E00h+VDP_
.fx:    outi
        jr nz,.fx
        ld a,13
        out (VDC),a
        ld a,90h
        out (VDC),a
        outi
        outi
        ret
.pan:
        xor a
        out (VDC),a
        ld a,90h
        out (VDC),a
        ld hl,PALD
        ld bc,2000h+VDP_
.p:     outi
        jr nz,.p
        ld a,20h        ; sprites do painel em 10000h
        out (VDC),a
        ld a,86h
        out (VDC),a
        jp rdwheel
isrv:   ld a,(tela8)
        or a
        jp nz,isr8
        ; tremor: ajuste da imagem (R#18)
        ld a,(shake)
        or a
        ld b,0
        jr z,.sk
        dec a
        ld (shake),a
        and 3
        ld e,a
        ld d,0
        ld hl,TREM
        add hl,de
        ld b,(hl)
.sk:    ld a,b
        out (VDC),a
        ld a,92h
        out (VDC),a
        xor a
        out (VDC),a
        ld a,90h
        out (VDC),a
        ld hl,(palsel)
        ld bc,2000h+VDP_
.p:     outi
        jr nz,.p
        ld hl,vb
        inc (hl)
        xor a
        ld (lidx),a
        ld a,(lit)
        or a
        ld a,100
        jr z,.l0
        ld a,(FLIN)
.l0:    out (VDC),a
        ld a,93h
        out (VDC),a
        ld a,(flipreq)
        or a
        jr z,.nf
        ld hl,nR2
        ld a,(hl)
        out (VDC),a
        ld a,82h
        out (VDC),a
        inc hl
        ld a,(hl)
        out (VDC),a
        ld a,84h
        out (VDC),a
        inc hl
        ld a,(hl)
        out (VDC),a
        ld a,8Ah
        out (VDC),a
        inc hl
        ld a,(hl)
        out (VDC),a
        ld a,85h
        out (VDC),a
        xor a
        ld (flipreq),a
        ld a,(nR6)
        ld (curR6),a
.nf:    ld a,(curR6)
        out (VDC),a
        ld a,86h
        out (VDC),a
        jp rdwheel
; carry = perto de uma boca de tunel (14 quadros antes de entrar ou logo ao sair)
rigido: push hl
        push de
        ld a,(curmod)
        cp 1
        jr z,.n
        ld e,a
        ld d,0
        ld a,(intun)
        or a
        ld a,(frtun)
        jr nz,.tn
        ld hl,TLEFT
        add hl,de
        ld a,(hl)
        or a
        jr z,.n         ; ultimo trecho: nao ha tunel no fim
        add a,14
        ld hl,frleft
        cp (hl)
        ccf
        jr .f
.tn:    or a            ; saindo do tunel
        jr z,.n
        scf
        jr .f
.n:     or a
.f:     pop de
        pop hl
        ret
; ---------------------------------------------------------------- fluxo de video
; abre o trecho A
opnmod: ld e,a
        add a,a
        add a,a
        add a,e         ; *5
        ld e,a
        ld d,0
        ld hl,MODT
        add hl,de
        ld a,(hl)
        ld (stbank),a
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld (stptr),de
        inc hl
        ld a,(hl)
        ld (frleft),a
        inc hl
        ld a,(hl)       ; indice no vetor de tabelas
        ld l,a
        add a,a
        add a,l
        ld e,a
        ld d,0
        push hl
        ld hl,INIB
        add hl,de
        ld a,(hl)
        ld (bsg),a
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld (bpt),de
        pop hl
        ld h,0
        add hl,hl
        ld de,TABT
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld (tabptr),de
        ld a,1
        ld (key1),a
        ret
; decodifica um quadro para a pagina/nomes ocultos e pede a troca
frame:  ld a,(key1)
        or a
        jr z,.nk
        ld a,(vpage)
        xor 1
        ld (vpage),a
        xor a
        ld (key1),a
        ld hl,SOM0+256
        call .lp
        ld hl,SOMA+256
        call .lp
        ld hl,SOMB+256
        call .lp
        jr .nk
.lp:    ld a,255
.lq:    ld (hl),a
        inc l
        jr nz,.lq
        ret
.nk:    ld a,BTAB
        ld (B2),a
        ld hl,(tabptr)
        ld de,rec
        ld bc,17
        ldir
        ld (tabptr),hl
        ld a,(vpage)
        call setpg
        ld a,(stbank)
        ld (B2),a
        ld hl,(stptr)
        ld a,(hl)
        inc a
        jr nz,.ok
        ld a,(stbank)
        inc a
        ld (stbank),a
        ld (B2),a
        ld hl,8000h
.ok:    ld a,SOM0/256
        ld (shp),a
        ld a,1
        ld (upl),a
        xor a
        call third
        ld a,SOMA/256
        ld (shp),a
        ld a,(act)
        xor 1
        ld (upl),a
        ld a,8
        call third
        ; nomes
        ld de,NAMEB
        call nomes
        ld (stptr),hl
        jp chaoB
nomes:
.tk:    ld a,(hl)
        inc hl
        or a
        ret z
        cp 40h
        jr c,.skip
        cp 80h
        jr c,.lit
        cp 0C0h
        jr c,.inc
        and 3Fh
        inc a
        ld b,a
        ld a,(hl)
        inc hl
.r:     ld (de),a
        inc de
        djnz .r
        jr .tk
.inc:   and 3Fh
        inc a
        ld b,a
        ld a,(hl)
        inc hl
.i:     ld (de),a
        inc de
        inc a
        djnz .i
        jr .tk
.lit:   and 3Fh
        inc a
        ld c,a
        ld b,0
        ldir
        jr .tk
.skip:  add a,e
        ld e,a
        jr nc,.tk
        inc d
        jr .tk
; ---- vista B: le o bloco para a RAM, decodifica e troca de vista se for a hora
chaoB:  ld hl,(bpt)
        ld a,(bsg)
.sg:    ld e,a
        ld d,0
        push hl
        ld hl,SEGS
        add hl,de
        add hl,de
        add hl,de
        ld a,(hl)
        pop hl
        bit 7,a
        jr nz,.vr
        ld (B2),a       ; na MegaRAM (ou ROM)
        ld a,(hl)
        inc a
        jr z,.px
        ld b,(hl)
        inc hl
        ld c,(hl)
        inc hl
        ld de,BBUF
        ldir
        jr .li
.px:    ld a,(bsg)      ; proximo pedaco
        inc a
        ld (bsg),a
        ld e,a
        ld d,0
        ld hl,SEGS+1
        add hl,de
        add hl,de
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        ld a,(bsg)
        jr .sg
.vr:    and 7           ; na VRAM
        call setpg
        di
        ld a,l
        out (VDC),a
        ld a,h
        and 3Fh
        out (VDC),a
        ei
        nop
        in a,(VDW)
        ld b,a
        inc a
        jr z,.px
        nop
        in a,(VDW)
        ld c,a
        inc hl
        inc hl
        add hl,bc
        push hl
        ld hl,BBUF
        ld a,b
        ld b,c
        ld c,VDW
        inc b
        dec b
        jr z,.v2
.v1:    ini
        jr nz,.v1
.v2:    or a
        jr z,.v3
        ld b,0
.v4:    ini
        jr nz,.v4
.v3:    pop hl
.li:    ld (bpt),hl
        ld a,(vpage)
        call setpg
        ld a,SOMB/256
        ld (shp),a
        ld a,(act)
        ld (upl),a
        ld hl,BBUF
        ld a,8
        call third
        ld de,NAMBB
        call nomes
        ; que vista serve melhor? (com folga, para nao ficar trocando)
        ld hl,(latx)
        ld c,0
        ld de,430
        ld a,(act)
        or a
        jr nz,.h
        ld de,530
.h:     add hl,de
        bit 7,h
        jr z,.dir
        inc c
.dir:   cp c
        jr z,.fq
        ld a,c
        ld (act),a
        ld a,(vpage)    ; monta tudo na outra pagina
        xor 1
        ld (vpage),a
        call setpg
        xor a
        ld (thh),a
        ld h,SOM0/256
        call todos
        ld a,8
        ld (thh),a
        ld h,SOMA/256
        ld a,(act)
        or a
        jr z,.tt
        ld h,SOMB/256
.tt:    call todos
.fq:    ld hl,frleft
        dec (hl)
pushw:  ; copia o para-brisa para a tabela de nomes oculta
        xor a
        call setpg
        ld a,(nsel)
        xor 1
        ld (nsel),a
        ld hl,1842h
        or a
        jr z,.t0
        ld h,1Ch
.t0:    ex de,hl
        ld a,(pan)      ; deslocamento lateral, 20 bytes por posicao
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        ld b,h
        ld c,l
        add hl,hl
        add hl,hl
        add hl,bc       ; *20
        ld bc,DESL
        add hl,bc
        push hl
        call rigido
        jr nc,.dr
        ld bc,6
        add hl,bc
.dr:    ld ix,BASEA
        ld b,6
        call .ls
        pop hl
        ld bc,12
        add hl,bc
        ld a,(act)
        or a
        jr z,.va
        ld c,4
        add hl,bc
        ld ix,BASEB
.va:    ld b,4
        call .ls
        ; registradores
        ld a,(nsel)
        add a,6
        ld (nR2),a
        ld a,(vpage)
        or a
        ld bc,0300h     ; R4=3 R10=0
        jr z,.p0
        ld bc,0B01h
.p0:    ld a,b
        ld (nR4),a
        ld a,c
        ld (nR10),a
        ret
.ls:    ; b fileiras: hl = deslocamentos, ix = inicio de cada fileira, de = nomes na VRAM
        push bc
        ex de,hl
        call setw
        ld bc,32
        add hl,bc
        ex de,hl
        ld c,(hl)
        inc hl
        push hl
        ld a,c
        rlca
        sbc a,a
        ld b,a
        ld l,(ix+0)
        ld h,(ix+1)
        inc ix
        inc ix
        add hl,bc
        ld bc,1C00h+VDW
.o:     outi
        jr nz,.o
        pop hl
        pop bc
        djnz .ls
        ret
third:  ld (thh),a
        ld b,(hl)
        inc hl
        inc b
        dec b
        ret z
.tl:    push bc
        ld e,(hl)
        inc hl
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push hl
        ld l,e
        ld a,(shp)
        ld h,a
        ld (hl),c
        inc h
        ld (hl),b
        inc h
        ld (hl),d
        ld a,(upl)
        or a
        call nz,tile
        pop hl
        pop bc
        djnz .tl
        ret
todos:  ; h = copia: manda todos os desenhos dela para a pagina aberta
        ld l,64
.l:     inc h
        ld b,(hl)
        inc h
        ld d,(hl)
        dec h
        dec h
        ld a,b
        inc a
        jr z,.n
        ld c,(hl)
        ld e,l
        push hl
        call tile
        pop hl
.n:     inc l
        jr nz,.l
        ret
tile:   ; e = lugar, bc = desenho, d = coluna de cor
        push de
        ld a,e
        rlca
        rlca
        rlca
        ld e,a
        and 7
        ld d,a
        ld a,(thh)
        or d
        ld d,a
        ld a,e
        and 0F8h
        ld e,a
        di
        out (VDC),a
        ld a,d
        or 40h
        out (VDC),a
        ei
        ld a,b
        rrca
        rrca
        and 3Fh
        add a,BPOOL
        ld (B3),a
        ld a,b
        and 3
        ld h,a
        ld l,c
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,h
        or 0A0h
        ld h,a
        ld c,VDW
        DUP 8
        outi
        EDUP
        di
        ld a,e
        out (VDC),a
        ld a,d
        or 60h
        out (VDC),a
        ei
        pop af
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,COLR
        add hl,de
        ld c,VDW
        DUP 8
        outi
        EDUP
        ret
        INCLUDE "../gen/base.inc"
        INCLUDE "jogo.asm"
        INCLUDE "tela.asm"
        INCLUDE "menu.asm"
        INCLUDE "dados.asm"
        DISPLAY "livre antes do bloco: ",/D,7800h-$
        ASSERT $<=7800h
        ds 7800h-$,0FFh
        IFDEF ESTR3
        INCLUDE "estr3.asm"
        ELSE
        IFDEF ESTR2
        INCLUDE "estr2.asm"
        ELSE
        INCLUDE "estr1.asm"
        ENDIF
        ENDIF
        DISPLAY "livre no bloco: ",/D,8000h-$
        ds 8000h-$,0FFh
        IFDEF DISCO
        IFDEF ESTR3
        SAVEBIN "../e3/gen/prog.bin",4000h,4000h
        ELSE
        IFDEF ESTR2
        SAVEBIN "../e2/gen/prog.bin",4000h,4000h
        ELSE
        SAVEBIN "../gen/prog.bin",4000h,4000h
        ENDIF
        ENDIF
        ELSE
        IFDEF ESTR3
        SAVEBIN "../e3/gen/code.bin",4000h,4000h
        ELSE
        IFDEF ESTR2
        SAVEBIN "../e2/gen/code.bin",4000h,4000h
        ELSE
        SAVEBIN "../gen/code.bin",4000h,4000h
        ENDIF
        ENDIF
        ENDIF
