; ---------------------------------------------------------------- SCREEN 8: abertura e menu
; a figura mora na pagina 1 (10000h logico); o jogo usa so 0-7FFFh e 10000h-17FFFh fisicos
PAINEL  equ 05h        ; roxo escuro
BRANCO  equ 0FFh
AMAREL  equ 0FCh
LILAS   equ 0B7h
CINZA   equ 92h
go8:    di
        ld a,1
        ld (tela8),a
        ei
        ld hl,.t
        call vdpt
        jr verpg
.t:     db 1,22h, 0,0Eh, 7,0, 8,2Ah, 9,80h, 14,0, 18,0, 23,0, 0FFh
verpg:  ld a,(pg8)      ; mostra a pagina em uso
        rlca
        rlca
        rlca
        or 1Fh
        ld c,2
        jp wreg
go4:    ld hl,.t
        call vdpt
        ld a,255        ; os desenhos do volante e agulhas serao refeitos
        ld (nR4),a
        ld a,3
        ld (nR4),a
        ld a,77h
        ld (nR5),a
        ld a,6
        ld (nR2),a
        xor a
        ld (nR10),a
        ld (vpage),a
        ld (nsel),a
        ld (ssel),a
        ld (flipreq),a
        ld a,21h
        ld (nR6),a
        ld (curR6),a
        ld hl,.t2
        call vdpt
        di
        xor a
        ld (tela8),a
        ld a,(vb)
        ld (lastvb),a
        ei
        ret
.t:     db 1,22h, 0,04h, 2,06h, 3,0FFh, 4,03h, 5,77h, 6,21h, 7,0, 8,28h, 9,0, 10,0, 11,0, 19,100, 0FFh
.t2:    db 0,14h, 1,62h, 0FFh
vdpt:   ld a,(hl)
        inc hl
        cp 0FFh
        ret z
        ld c,a
        ld a,(hl)
        inc hl
        call wreg
        jr vdpt
; endereco do ponto d=x e=y
pt8:    push hl
        push bc
        ld a,e
        rlca
        rlca
        and 3
        ld hl,pg8
        add a,(hl)
        call setpg
        ld h,e
        ld l,d
        call setw
        pop bc
        pop hl
        ret
; retangulo cheio: d=x e=y b=largura c=altura a=cor (HMMV)
ret8:   push af
        call .w
        ld a,36
        di
        out (VDC),a
        ld a,91h
        out (VDC),a
        ei
        push bc
        ld c,9Bh
        out (c),d
        xor a
        out (9Bh),a
        out (c),e
        out (9Bh),a     ; pagina 0
        pop bc
        ld a,b
        out (9Bh),a
        xor a
        out (9Bh),a
        ld a,c
        out (9Bh),a
        xor a
        out (9Bh),a
        pop af
        out (9Bh),a
        xor a
        out (9Bh),a
        ld a,0C0h
        out (9Bh),a
.w:     di
        ld a,2
        out (VDC),a
        ld a,8Fh
        out (VDC),a
        in a,(VDC)
        rrca
        push af
        xor a
        out (VDC),a
        ld a,8Fh
        out (VDC),a
        pop af
        ei
        jr c,.w
        ret
; texto hl (termina em 0) em d=x e=y, cor (fcol)
txt8:   ld c,0          ; linha da letra
.r:     push hl
        push de
        call pt8
.ch:    ld a,(hl)
        inc hl
        or a
        jr z,.fr
        push hl
        sub 32
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,c
        add a,l
        ld l,a
        ld de,FONTR
        add hl,de
        ld e,(hl)
        ld b,8
        ld a,(fcol)
        ld d,a
.px:    rlc e
        ld a,d
        jr c,.on
        ld a,PAINEL
.on:    out (VDW),a
        djnz .px
        pop hl
        jr .ch
.fr:    pop de
        pop hl
        inc e
        inc c
        ld a,c
        cp 8
        jr nz,.r
        ret
; ---- figura: 7 bancos de 8 KB
        IFNDEF DISCO
figura: ld b,0
.b:     push bc
        ld a,b
        add a,BAB
        ld (B2),a
        ld d,0
        ld a,b
        rrca
        rrca
        rrca
        ld e,a          ; y = banco*32
        call pt8
        ld hl,8000h
        ld bc,8192
        ld a,(sp0)
        pop bc
        push bc
        ld a,b
        cp 6
        ld bc,8192
        jr nz,.c
        ld bc,54272-49152
.c:     call copyv
        pop bc
        inc b
        ld a,b
        cp 7
        jr nz,.b
        ld hl,8000h+54272-49152
        ld de,ABTR
        ld bc,ABW*ABH*2
        ldir
        ret
sp0     equ vb
        ENDIF
; APERTE ESPACO: a=0 mostra, 1 apaga
pisca:  ld hl,ABTR
        or a
        jr z,.a
        ld de,ABW*ABH
        add hl,de
.a:     ld d,ABX
        ld e,ABY
        ld b,ABH
.l:     push bc
        call pt8
        ld bc,ABW*256+VDW
.o:     outi
        jr nz,.o
        inc e
        pop bc
        djnz .l
        ret
ABERTURA:
        ld a,4
        ld (pg8),a
        ld (figok),a
        call go8
        IFNDEF DISCO
        call figura
        ENDIF
        xor a
        call pisca
        ld hl,MUSICA
        ld (musp),hl
        xor a
        ld (must),a
        inc a
        ld (muson),a
        ld a,62h
        ld c,1
        call wreg
.l:     call espvb
        ld a,(vb)
        and 31
        jr nz,.k
        ld a,(vb)
        rlca
        rlca
        rlca
        and 1
        call pisca
.k:     call menuin
        ld a,(kedge)
        and 10h
        jr z,.l
        xor a
        ld (muson),a
        call mudo
        ld c,212
        call copfig
        xor a
        ld (pg8),a
        call verpg
        jp MENU2
mudo:   ld b,3
        ld a,8
.v:     ld e,0
        push af
        call wpsg
        pop af
        inc a
        djnz .v
        ret
espvb:  ld a,(vb)
        ld hl,lastvb
        cp (hl)
        jr z,espvb
        ld (hl),a
        ret
menuin: ; no menu vale sempre teclado ou joystick 1
        ld a,(ctl)
        push af
        xor a
        ld (ctl),a
        call input
        pop af
        ld (ctl),a
        ld a,(kauxe)
        and 1
        ret z
        ld hl,kedge
        set 4,(hl)
        ret
; copia as linhas 0 a c-1 da figura para a pagina do menu
copfig: call ret8.w
        ld a,32
        di
        out (VDC),a
        ld a,91h
        out (VDC),a
        ei
        ld hl,.t
        ld b,8
.l:     ld a,(hl)
        inc hl
        out (9Bh),a
        djnz .l
        xor a
        out (9Bh),a
        inc a
        out (9Bh),a     ; 256 pontos
        ld a,c
        out (9Bh),a
        xor a
        out (9Bh),a
        out (9Bh),a
        out (9Bh),a
        ld a,0D0h
        out (9Bh),a
        jp ret8.w
.t:     db 0,0, 0,1, 0,0, 0,0
MENU:   ld sp,0F000h
        call mudo
        xor a
        ld (pg8),a
        call go8
        ld c,56         ; so o titulo; o resto da figura deu lugar a estrada
        call copfig
        ld de,56
        ld bc,9Ch
        xor a
        call ret8
        ld a,62h
        ld c,1
        call wreg
MENU2:  ld sp,0F000h
        xor a
        ld (mitem),a
        ld (mode),a
        ld (thr),a
        ld (kcur),a
        ld (offr),a
        ld (fmot),a
        ld hl,0
        ld (v+1),hl
        ld a,45
        ld (rpm),a
        call painel
.all:   ld b,NITEM
.a:     push bc
        ld a,b
        dec a
        call linha
        pop bc
        djnz .a
        ld a,LILAS
        ld (fcol),a
        ld hl,MVER
        ld de,0CCA2h    ; x=204, y=162
        call txt8
        ld a,(erroc)
        or a
        jr z,.ro
        xor a
        ld (erroc),a
        ld hl,MERR
        ld a,AMAREL
        call rod
        jr .lp
.ro:    call rodape
.lp:    call espvb
        call sound      ; so o motor em marcha lenta e o PX
        call menuin
        ld a,(kedge)
        ld c,a
        and 0Ch
        jr z,.lr
        ld a,(mitem)
        ld e,a
        bit 2,c
        jr z,.dn
        or a
        jr nz,.u1
        ld a,NITEM
.u1:    dec a
        jr .mv
.dn:    inc a
        cp NITEM
        jr c,.mv
        xor a
.mv:    ld (mitem),a
        ld a,e
        call linha
        ld a,(mitem)
        call linha
        call clique
        jr .lp
.lr:    ld a,c
        and 13h
        jr z,.lp
        ld a,(mitem)
        or a
        jr z,.go
        cp NITEM-1
        jr z,.tec
        ; muda o valor: esquerda volta, direita/espaco avanca
        ld b,1
        bit 0,c
        jr z,.fw
        ld b,-1
.fw:    dec a
        add a,a
        add a,a
        ld l,a
        ld h,0
        ld de,OPC
        add hl,de
        ld e,(hl)       ; variavel
        inc hl
        ld d,(hl)
        inc hl
        ld c,(hl)       ; quantos valores
        ld a,(de)
        add a,b
        jp p,.f1
        ld a,c
        dec a
.f1:    cp c
        jr c,.f2
        xor a
.f2:    ld (de),a
        ld a,2          ; o destino depende da estrada
        call linha
        ld a,(mitem)
        call linha
        call rodape
        call clique
        jr .lp
.go:    ld a,c
        and 10h
        jp z,.lp
        ld a,(estr)
        cp ESTRN
        jr nc,.naotem
        ld hl,ESTR      ; ja esta na memoria?
        inc a
        cp (hl)
        IFDEF DISCO
        jp nz,pede
        ELSE
        jr nz,.naotem
        ENDIF
.g1:    ld sp,0F000h
        call mudo
        ld a,(ctl)
        cp 2
        jr nz,.g0
        xor a
        ld (ctl),a
        inc a
        ld (whas),a
.g0:    jp GAME
.naotem:
        ld hl,MSEM
        ld a,AMAREL
        call rod
        call clique
        jp .lp
.tec:   ld a,c
        and 10h
        jp z,.lp
        call clique
        call painel
        ld hl,TECLAS
        ld e,66
.t:     ld a,(hl)
        cp 1
        jr z,.tf
        push de
        ld d,20
        ld a,(hl)
        cp '*'
        ld a,BRANCO
        jr nz,.tc
        inc hl
        ld a,AMAREL
.tc:    ld (fcol),a
        push hl
        call txt8
        pop hl
.sk:    ld a,(hl)
        inc hl
        or a
        jr nz,.sk
        pop de
        ld a,e
        add a,9
        ld e,a
        jr .t
.tf:    call espvb
        call sound
        call menuin
        ld a,(kedge)
        and 10h
        jr z,.tf
        call clique
        xor a
        ld (mitem),a
        call painel
        jp .all
clique: ld a,4
        ld b,9
        jp sfx
painel: ld de,0A38h     ; x=10 y=56
        ld bc,0EC96h    ; 236 x 150
        ld a,AMAREL
        call ret8
        ld de,0C3Ah
        ld bc,0E892h
        ld a,PAINEL
        jp ret8
; linha a do menu
linha:  push af
        ld b,a
        ld a,(mitem)
        cp b
        ld a,BRANCO
        jr nz,.c
        ld a,AMAREL
.c:     ld (fcol),a
        ld a,b
        add a,a
        add a,a
        add a,a
        add a,a         ; 16 pontos por linha
        add a,66
        ld e,a
        ld d,20
        pop af
        push af
        push de
        ld hl,MITENS
        call acha
        call txt8
        pop de
        pop af
        or a
        ret z
        cp NITEM-1
        ret z
        dec a
        add a,a
        add a,a
        ld l,a
        ld h,0
        ld bc,OPC
        add hl,bc
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        inc hl
        ld a,(bc)
        ld c,a
        ld a,(hl)       ; indice do primeiro texto
        add a,c
        cp NESTR
        jr c,.nd
        cp NESTR+2
        jr nc,.nd
        ld c,a
        push de
        call eopc
        pop de
        add a,a
        add a,c
.nd:
        ld hl,MVAL
        call acha
        ld d,92
        jp txt8
acha:   ; hl = lista de textos, a = numero
        or a
        ret z
        ld b,a
.n:     ld a,(hl)
        inc hl
        or a
        jr nz,.n
        djnz .n
        ret
; rodape: frete e prazo
rodape: ld hl,MROD
        ld de,TX
        ld bc,27
        ldir
        call frete
        ld a,(hl)
        ld de,PXB
        call dig3
        ld hl,(PXB)     ; 120 -> 12.000
        ld (TX+10),hl
        ld a,(PXB+2)
        ld (TX+13),a
        call prazo      ; hl = segundos
        ld b,'0'
        ld de,60
.m:     or a
        sbc hl,de
        jr c,.m2
        inc b
        jr .m
.m2:    add hl,de
        ld a,b
        ld (TX+23),a
        ld a,l
        ld de,PXB
        call dig3
        ld hl,(PXB+1)
        ld (TX+25),hl
        ld hl,TX
        ld a,LILAS
rod:    ld (fcol),a
        ld de,148Ch+3000h
        ld d,20
        ld e,188
        jp txt8
eopc:   ; e = estrada (0 ou 1)
        ld a,(estr)
        cp ESTRN
        jr c,.k
        xor a
.k:     ld e,a
        ld d,0
        ret
frete:  ; hl -> frete em centenas, pela estrada, destino e nivel
        call eopc
        add a,a
        ld hl,choice
        add a,(hl)
        ld e,a
        add a,a
        add a,e         ; *3
        ld hl,nivel
        add a,(hl)
        ld e,a
        ld hl,FRP
        add hl,de
        ret
prazo:  call eopc
        add a,a
        ld hl,choice
        add a,(hl)
        add a,a
        ld e,a
        ld hl,PRZ
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        push hl
        ld a,(nivel)
        ld e,a
        ld d,0
        ld hl,XTIME
        add hl,de
        ld a,(hl)
        pop hl
        ld e,a
        rlca
        sbc a,a
        ld d,a
        add hl,de
        ret
; ---- musica da abertura (3 vozes, dedilhado), na interrupcao
isr8:   ld hl,vb
        inc (hl)
        ld a,(muson)
        or a
        ret z
        ld a,(must)
        or a
        jr z,.novo
        dec a
        ld (must),a
        and 3
        jr nz,.sai
        ld hl,musv      ; decaimento
        ld b,3
.d:     ld a,(hl)
        cp 5
        jr c,.d1
        dec (hl)
.d1:    inc hl
        djnz .d
.sai:   ld b,3
        ld c,8
        ld hl,musv
.v:     ld a,c
        out (0A0h),a
        ld a,(hl)
        out (0A1h),a
        inc hl
        inc c
        djnz .v
        ret
.novo:  ld a,9
        ld (must),a
        ld hl,(musp)
        ld de,MUSFIM
        or a
        sbc hl,de
        add hl,de
        jr nz,.ok
        ld hl,MUSICA
.ok:    ld c,0
.ch:    ld a,(hl)
        inc hl
        or a
        jr z,.nx
        cp 255
        jr nz,.nt
        push hl
        ld hl,musv
        ld b,0
        add hl,bc
        ld (hl),0
        pop hl
        jr .nx
.nt:    push hl
        ld l,a
        ld h,0
        add hl,hl
        ld de,NOTAS
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,c
        add a,a
        out (0A0h),a
        push af
        ld a,e
        out (0A1h),a
        pop af
        inc a
        out (0A0h),a
        ld a,d
        out (0A1h),a
        ld hl,.vol
        ld b,0
        add hl,bc
        ld a,(hl)
        ld hl,musv
        add hl,bc
        ld (hl),a
        pop hl
.nx:    inc c
        ld a,c
        cp 3
        jr nz,.ch
        ld (musp),hl
        jr .sai
.vol:   db 13,10,12
NITEM   equ 7
MITENS  db "PEGAR A ESTRADA",0,"ESTRADA",0,"DESTINO",0,"TEMPO",0,"N\\VEL",0,"CONTROLE",0,"TECLAS",0
        ; variavel, quantos valores, primeiro texto
OPC     dw estr
        db NESTR,0
        dw choice
        db 2,NESTR
        dw tempo
        db 6,NESTR+6
        dw nivel
        db 3,NESTR+12
        dw ctl
        db 3,NESTR+15
NESTR   equ 5
ESTRN   equ 3          ; estradas prontas
MVAL    db "1 IMIGRANTES     ",0,"2 TRANSAMAZ^NICA ",0,"3 RIO-SANTOS     ",0,"4 R[GIS          ",0,"5 BEL[M-BRAS\\LIA ",0
        db "SANTOS: A&]CAR   ",0,"CUBAT#O: DIESEL  ",0
        db "ALTAMIRA: CACAU  ",0,"ITAITUBA: DIESEL ",0
        db "UBATUBA: PEIXE   ",0,"S.SEBASTI#O: @LEO",0
        db "SOL              ",0,"FIM DE TARDE     ",0,"NOITE            ",0,"CHUVA            ",0,"NEBLINA          ",0,"NOITE COM CHUVA  ",0
        db "INICIANTE        ",0,"INTERMEDI;RIO    ",0,"PROFISSIONAL     ",0
        db "TECLADO/JOYSTICK ",0,"VOLANTE COLECO   ",0,"VOLANTE ATARI    ",0
MROD    db "FRETE CZ$ 00.000 PRAZO 0:00",0
MERR    db "DISCO ERRADO OU ILEG\\VEL.  ",0
        IFDEF DISCO
MPED    db "COLOQUE NO DRIVE O DISCO DE",0
MPE2    db "ESPA&O: PRONTO  ESC: VOLTAR",0
MCAR    db "CARREGANDO A ESTRADA...    ",0
; pede o disco da estrada e chama o carregador
pede:   call clique
        call painel
        ld a,BRANCO
        ld (fcol),a
        ld hl,MPED
        ld de,1400h+90
        call txt8
        ld a,AMAREL
        ld (fcol),a
        ld a,(estr)
        ld hl,MVAL
        call acha
        ld de,1400h+110
        call txt8
        ld a,BRANCO
        ld (fcol),a
        ld hl,MPE2
        ld de,1400h+146
        call txt8
.t:     call espvb
        call sound
        call menuin
        ld a,(kaux)
        and 8
        jp nz,MENU2
        ld a,(kedge)
        and 10h
        jr z,.t
        ld hl,MCAR
        ld a,LILAS
        call rod
        call mudo
        di
        ld a,(0F343h)   ; RAM na pagina 2
        ld h,80h
        call 24h
        di
        ld hl,CARGA
        ld de,0C000h
        ld bc,1700
        ldir
        ld hl,OPCS
        ld de,PARM+1
        ld b,6
.p:     push bc
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        ld a,(bc)
        ld (de),a
        inc de
        pop bc
        djnz .p
        jp 0C000h
        ENDIF
MVER    db "V1.2",0        ; versao do jogo
MSEM    db "ESTA ESTRADA VEM EM BREVE! ",0
TECLAS  db "*TECLAS            JOYSTICK",0
        db "SETAS   VOLANTE    LADOS",0
        db "CIMA    ACELERA    CIMA",0
        db "BAIXO   FREIA      BAIXO",0
        db "X       SOBE MARCHA A",0
        db "Z       REDUZ       B",0
        db "C       FREIO MOTOR",0
        db "L       FAROL",0
        db "V       LIMPADOR",0
        db "ESPA&O  BUZINA",0
        db "P       PAUSA",0
        db "M       CENTRA VOLANTE",0
        db "ESC     VOLTA AO MENU",0
        db "*ESPA&O: VOLTAR",0,1
