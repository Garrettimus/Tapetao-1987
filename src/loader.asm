; TAPETAO 1987 - carregador do disco 1 (roda a partir do BASIC de disco)
        DEVICE NOSLOT64K
ESTR    equ 7800h
BDOS    equ 0F37Dh
RAMAD1  equ 0F342h
RAMAD2  equ 0F343h
EXPTBL  equ 0FCC1h
ENASLT  equ 24h
BUF     equ 0C700h
TAM     equ 1000h
CARGA   equ 0B000h      ; copia deste carregador na RAM da pagina 2
ALTO    equ 0D700h      ; area do disco, guardada na VRAM enquanto o jogo roda
ALTON   equ 29          ; em linhas de 256 bytes (ate F3FFh)
        ORG 0C000h
        jp TROCA
PARM    ds 8            ; 0 situacao, 1 estrada, 2 destino, 3 tempo, 4 nivel, 5 controle, 6 volante
ini:    ld a,(2Dh)
        or a
        ld hl,EMSX
        jp z,erro
        call acham
        ld hl,EMEGA
        jp c,erro
        ld (mega),a
        ld hl,ERRP      ; erro de disco volta para ca, sem perguntas do DOS
        ld (0F323h),hl
        ld a,8
        call 5Fh        ; SCREEN 8
        ld bc,3F02h     ; mostra a pagina 1
        call 47h
        call apaga
        ; 1) figura da abertura
        ld hl,NFIG
        call abre
        jp nz,falta
        xor a
        ld (lin),a
.f:     call le
        jr z,.f9
        ld a,(lin)
        ld d,a
        call vram
        ld hl,BUF
        ld bc,TAM
        ld a,(lin)
        cp 208          ; a ultima leva tem 4 linhas de 256
        jr nz,.fc
        ld bc,1024
.fc:    call paravr
        ld a,(lin)
        add a,16
        ld (lin),a
        jr .f
.f9:    ; 2) programa: volante (banco 0), pagina 2 e pagina 1
        ld hl,NPRG
        call abre
        jp nz,falta
        xor a
        ld (banco),a
        ld b,2
.r:     push bc
        call le
        call paramega
        pop bc
        djnz .r
        ld de,8000h
        ld b,4
.p2:    push bc
        push de
        call le
        pop de
        ld hl,BUF
        ld bc,TAM
        ldir
        pop bc
        djnz .p2
        ld de,4000h
        ld b,4
.p1:    push bc
        push de
        call le
        di
        ld a,(RAMAD1)
        ld h,40h
        call ENASLT
        pop de
        ld hl,BUF
        ld bc,TAM
        ldir
        push de
        ld a,(EXPTBL)
        ld h,40h
        call ENASLT
        ei
        pop de
        pop bc
        djnz .p1
        xor a
        ld (PARM),a
; ---- entrega a memoria ao jogo
final:  ld b,150        ; da tempo de o motor do drive desligar
.w:     ei
        halt
        djnz .w
        di
        ld hl,0FD9Ah    ; ganchos da interrupcao
        ld de,ganch
        ld bc,10
        ldir
        ld hl,ALTO
        ld d,212
.a:     call vram
        di
        ld b,0
.a1:    ld a,(hl)
        out (98h),a
        inc hl
        djnz .a1
        inc d
        ld a,d
        cp 212+ALTON
        jr nz,.a
        ld hl,0C000h    ; copia de si mesmo para a proxima troca
        ld de,CARGA
        ld bc,fim-0C000h
        ldir
        ld a,(RAMAD1)
        ld h,40h
        call ENASLT
        ld a,(mega)
        jp 4000h
; ---- chamado pelo menu do jogo: carrega a estrada pedida em PARM
TROCA:  di
        ld sp,BUF
        ld hl,ALTO
        ld d,212
.a:     call vrlin
        ld b,0
.a1:    in a,(98h)
        ld (hl),a
        inc hl
        djnz .a1
        inc d
        ld a,d
        cp 212+ALTON
        jr nz,.a
        ld hl,ganch
        ld de,0FD9Ah
        ld bc,10
        ldir
        xor a           ; tudo pronto para o DOS: sem linha de interrupcao do jogo
        out (99h),a
        ld a,8Fh
        out (99h),a
        call basic1
        ei
        ld (spd),sp
        ld a,2
        ld (PARM),a
        ld c,0Dh        ; esquece o disco anterior
        call BDOS
        ld hl,NEST
        call abre
        jp nz,final
        call le         ; 1) bloco da estrada
        jp z,final
        ld a,(PARM+1)
        inc a
        ld b,a
        ld a,(BUF)
        cp b
        jp nz,final
        xor a           ; so vale no fim
        ld (BUF),a
        di
        ld a,(RAMAD1)
        ld h,40h
        call ENASLT
        ld hl,BUF
        ld de,ESTR
        ld bc,8000h-ESTR
        ldir
        call basic1
        ei
        ld de,8000h     ; 2) cores, cabine e veiculos
        ld b,3
.p2:    push bc
        push de
        call le
        pop de
        pop bc
        jp z,final
        ld hl,BUF
        push bc
        ld bc,TAM
        ldir
        pop bc
        djnz .p2
        ld a,2          ; 3) quadros: 2 = primeira metade do banco 1
        ld (banco),a
.l:     call le
        jp z,final
        call paramega
        call barra
        ld a,(banco)
        cp 64
        jr nz,.l
        ld b,14         ; 4) vista da esquerda: linhas livres da VRAM
        ld a,56
        ld (lin),a
        ld a,4
        ld (pgl),a
.b:     push bc
        call le
        pop bc
        jp z,final
        push bc
        call barra
        ld hl,banco
        inc (hl)
        ld b,16
        ld hl,BUF
.b1:    push bc
        ld a,(lin)
        ld d,a
        call vram2
        ld b,0
.b2:    ld a,(hl)
        out (98h),a
        inc hl
        djnz .b2
        ld a,(lin)      ; pagina 1: 56-211 e 241-255; pagina 0: 212-255
        inc a
        ld (lin),a
        cp 212
        jr nz,.b3
        ld a,(pgl)
        or a
        jr z,.b4
        ld a,241
        ld (lin),a
        jr .b4
.b3:    or a
        jr nz,.b4
        ld a,212
        ld (lin),a
        ld a,(pgl)      ; as linhas que sobram caem na area do DOS, regravada no fim
        xor 4
        ld (pgl),a
.b4:    pop bc
        djnz .b1
        pop bc
        djnz .b
        di
        ld a,(RAMAD1)
        ld h,40h
        call ENASLT
        ld a,(PARM+1)
        inc a
        ld (ESTR),a
        call basic1
        ei
        ld a,1
        ld (PARM),a
        jp final
basic1: ld a,(EXPTBL)
        ld h,40h
        jp ENASLT
ERRP    dw errd
errd:   ld sp,(spd)     ; disquete ausente ou ruim: volta ao menu com o aviso
        call basic1
        ei
        ld a,(spd+1)
        or a
        jp z,falta
        ld a,2
        ld (PARM),a
        jp final
spd     dw 0
ganch   ds 10
falta:  ld sp,BUF
        xor a
        call 5Fh
        ld hl,EARQ
erro:   ld a,(hl)
        inc hl
        or a
        jr z,.f
        push hl
        call 0A2h
        pop hl
        jr erro
.f:     jr $
; ---- arquivos
abre:   push hl
        ld hl,FCB
        ld de,FCB+1
        ld bc,36
        ld (hl),0
        ldir
        pop hl
        ld de,FCB+1
        ld bc,11
        ldir
        ld de,FCB
        ld c,0Fh
        call BDOS
        or a
        ret nz
        ld hl,1
        ld (FCB+14),hl
        xor a
        ret
le:     ; le ate 4 KB no buffer; z = acabou
        ld de,BUF
        ld c,1Ah
        call BDOS
        ld de,FCB
        ld hl,TAM
        ld c,27h
        call BDOS
        ld a,h
        or l
        ret
; ---- MegaRAM: grava o buffer na metade (banco) de um banco de 8 KB
paramega:
        di
        ld a,(mega)
        ld h,80h
        call ENASLT
        di
        out (8Eh),a
        ld a,(banco)
        srl a
        ld (8000h),a
        in a,(8Eh)
        ld a,(banco)
        inc a
        ld (banco),a
        dec a
        rrca
        ld de,8000h
        jr nc,.m
        ld d,90h
.m:     ld hl,BUF
        ld bc,TAM
        ldir
        out (8Eh),a
        ld a,(RAMAD2)
        ld h,80h
        call ENASLT
        ei
        ret
acham:  ; procura a MegaRAM; a = slot, carry = nao achou
        ld c,0
.p:     ld b,0
        ld hl,EXPTBL
        push bc
        ld b,0
        add hl,bc
        pop bc
        ld a,(hl)
        and 80h
        ld e,a
.s:     ld a,e
        or a
        ld a,c
        jr z,.t
        ld a,b
        add a,a
        add a,a
        or c
        or 80h
.t:     push bc
        push de
        call testa
        pop de
        pop bc
        jr nc,.ach
        ld a,e
        or a
        jr z,.np
        inc b
        ld a,b
        cp 4
        jr c,.s
.np:    inc c
        ld a,c
        cp 4
        jr c,.p
        scf
        ret
.ach:   ld a,(cand)
        or a
        ret
testa:  ld (cand),a
        ld hl,RAMAD2
        cp (hl)
        scf
        ret z
        ld h,80h
        call ENASLT
        di
        ld hl,8000h
        ld de,1F33h     ; banco 31 primeiro, depois 15, 1 e 0
        call .gr
        ld de,0F55h
        call .gr
        ld de,0166h
        call .gr
        ld de,0099h
        call .gr
        ld de,1F33h
        call .cf
        jr nz,.nao
        ld de,0F55h
        call .cf
        jr nz,.nao
        ld de,0166h
        call .cf
        jr nz,.nao
        ld de,0099h
        call .cf
.nao:   push af
        out (8Eh),a
        ld a,(RAMAD2)
        ld h,80h
        call ENASLT
        ei
        pop af
        scf
        ret nz
        or a
        ret
.gr:    out (8Eh),a
        ld (hl),d
        in a,(8Eh)
        ld (hl),e
        ret
.cf:    out (8Eh),a
        ld (hl),d
        ld a,(hl)
        cp e
        ret
; ---- video (SCREEN 8, pagina 1)
vram2:  ld a,(pgl)
        jr vramp
vram0:  xor a
        jr vramp
vram:   ; d = linha (pagina 1)
        ld a,4
vramp:  ld e,a
        di
        ld a,d
        rlca
        rlca
        and 3
        or e
        out (99h),a
        ld a,8Eh
        out (99h),a
        xor a
        out (99h),a
        ld a,d
        and 3Fh
        or 40h
        out (99h),a
        ei
        ret
paravr: ld a,(hl)
        out (98h),a
        inc hl
        dec bc
        ld a,b
        or c
        jr nz,paravr
        ret
apaga:  ld b,212
.l:     push bc
        ld a,212
        sub b
        ld d,a
        call vram
        ld b,0
        xor a
.o:     out (98h),a
        djnz .o
        pop bc
        djnz .l
        ret
vrlin:  ; d = linha, para leitura
        ld a,d
        rlca
        rlca
        and 3
        or 4
        out (99h),a
        ld a,8Eh
        out (99h),a
        xor a
        out (99h),a
        ld a,d
        and 3Fh
        out (99h),a
        nop
        nop
        ret
barra:  ; barra de progresso na linha 199: 2 pontos por leva
        ld d,199
.l:     push de
        call vram0
        ld a,(banco)
        add a,a
        add a,66
        di
        out (99h),a
        ld a,d
        and 3Fh
        or 40h
        out (99h),a
        ei
        ld a,0FCh
        out (98h),a
        nop
        nop
        out (98h),a
        pop de
        inc d
        ld a,d
        cp 203
        jr nz,.l
        ret
NFIG    db "ABERTURADAT"
NPRG    db "PROGRAMADAT"
NEST    db "ESTRADA DAT"
EMSX    db 12,"O TAPETAO 1987 PRECISA DE UM MSX2.",0
EMEGA   db 12,"LIGUE UMA MEGARAM DE 256 KB OU MAIS.",0
EARQ    db "DISCO DO JOGO INCOMPLETO.",0
mega    db 0
cand    db 0
banco   db 0
lin     db 0
pgl     db 0
FCB     ds 37
fim:
        ASSERT fim<=BUF-300
        DISPLAY "carregador: ",/D,fim-0C000h
        ASSERT fim-0C000h<=1700
        ORG 0BFF9h
        db 0FEh
        dw 0C000h,fim-1,ini
        SAVEBIN "../gen/TAPETAO.BIN",0BFF9h,fim-0BFF9h
