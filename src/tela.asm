; ---------------------------------------------------------------- som
sound:  ld a,(rpm)
        srl a
        srl a
        ld l,a
        ld h,0
        add hl,hl
        ld de,PERT
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (psgv),hl
        ld d,h
        ld e,l
        srl d
        rr e
        srl d
        rr e
        srl d
        rr e
        srl d
        rr e
        srl d
        rr e
        add hl,de
        ld (psgv+2),hl
        ld c,9
        ld a,(thr)
        or a
        jr z,.t
        ld c,12
.t:     ld a,(mode)
        or a
        jr nz,.t1
        ld c,7
.t1:    ld a,c
        ld (psgv+8),a
        dec a
        ld (psgv+9),a
        ; canal C
        ld b,0BCh       ; tons A e B
        xor a
        ld (psgv+10),a
        ld a,(sfxT)
        or a
        jr z,.idle
        dec a
        ld (sfxT),a
        ld c,a
        ld a,(sfxA)
        cp 4
        jr z,.px
        cp 5
        jp z,.buz
        cp 2
        jr z,.pass
        ; batida / raspada
        ld a,22
        ld (psgv+6),a
        ld a,c
        cp 15
        jr c,.bv
        ld a,15
.bv:    ld (psgv+10),a
        ld b,9Ch
        jp .mx
.pass:  ld a,14
        ld (psgv+6),a
        ld a,c
        srl a
        srl a
        ld (psgv+10),a
        ld b,9Ch
        jp .mx
.px:    ld a,c
        cp 7
        jr c,.roger
        ld a,r
        and 7
        add a,3
        ld (psgv+6),a
        ld a,r
        and 3
        add a,8
        ld (psgv+10),a
        ld b,9Ch
        jp .mx
.roger: ld hl,95        ; bip de cambio
        ld (psgv+4),hl
        ld a,11
        ld (psgv+10),a
        ld b,0B8h
        jp .mx
.idle:  ld a,(kcur)
        and 10h
        jr z,.nh
        ld a,(mode)
        dec a
        jr nz,.nh
.buz:   ld hl,480       ; buzina a ar em duas notas
        ld (psgv+4),hl
        ld hl,380
        ld (psgv+2),hl
        ld a,14
        ld (psgv+10),a
        ld (psgv+9),a
        ld b,0B8h
        jp .mx
.nh:    ld a,(offr)
        or a
        jr z,.nr
        ld a,(v+2)
        cp 6
        jr c,.nr
        ld a,31
        ld (psgv+6),a
        ld a,(vb)
        and 4
        add a,9
        ld (psgv+10),a
        ld b,9Ch
        jp .mx
.nr:    ld a,(brk)
        or a
        jr z,.wd
        ld a,(v+2)
        cp 3
        jr c,.wd
        ld a,2
        ld (psgv+6),a
        ld a,8
        ld (psgv+10),a
        ld b,9Ch
        jp .mx
.wd:    ld a,12         ; vento e pneus
        ld (psgv+6),a
        ld a,(v+2)
        srl a
        srl a
        srl a
        srl a
        ld (psgv+10),a
        ld b,9Ch
        ld a,(fmot)
        or a
        jr z,.mx
        ld a,(thr)
        or a
        jr nz,.mx
        ld a,(v+2)
        cp 8
        jr c,.mx
        ld a,26         ; ronco do freio motor
        ld (psgv+6),a
        ld a,(vb)
        and 2
        add a,9
        ld (psgv+10),a
.mx:    ld a,b
        ld (psgv+7),a
        ld hl,psgv
        ld b,11
        ld c,0
.o:     ld e,(hl)
        inc hl
        ld a,c
        call wpsg
        inc c
        djnz .o
        ret
PERT:
        dw 3107
        dw 3107
        dw 3107
        dw 3107
        dw 3107
        dw 3107
        dw 3107
        dw 3107
        dw 3107
        dw 3107
        dw 2796
        dw 2542
        dw 2330
        dw 2151
        dw 1997
        dw 1864
        dw 1747
        dw 1645
        dw 1553
        dw 1471
        dw 1398
        dw 1331
        dw 1271
        dw 1215
        dw 1165
        dw 1118
        dw 1075
        dw 1035
        dw 998
        dw 964
        dw 932
        dw 902
        dw 873
        dw 847
        dw 822
        dw 799
        dw 776
        dw 755
        dw 735
        dw 717
        dw 699
        dw 682
        dw 665
        dw 650
        dw 635
        dw 621
        dw 607
        dw 595
        dw 582
        dw 570
        dw 559
        dw 548
        dw 537
        dw 527
        dw 517
        dw 508
        dw 499
        dw 490
        dw 482
        dw 473
        dw 466
        dw 458
        dw 451
        dw 443
; ---------------------------------------------------------------- sprites
sprites:
        ld hl,SPC
        ld (spcp),hl
        ld hl,SPA
        ld (spap),hl
        xor a
        ld (nsp),a
        ; agulhas
        ld a,(v+2)
        ld e,120
        call mul8
        ld a,h
        call lim47
        ld (nidx),a
        ld a,(rpm)
        ld e,47
        call mul8
        ld a,h
        call lim47
        ld (nidx+1),a
        ld a,(temp+1)
        ld e,47
        call mul8
        ld a,h
        call lim47
        ld (nidx+2),a
        ld a,(nidx)
        ld de,8C8Dh     ; x=140 y=142-1
        ld bc,000Fh
        call nspr
        ld a,(nidx+1)
        ld de,0BA8Dh
        ld bc,040Fh
        call nspr
        ld a,(nidx+2)
        ld de,0E48Fh
        ld bc,080Fh
        call nspr
        ; lampadas: freio motor e freio quente
        ld a,(fmot)
        or a
        ld c,3
        jr z,.l1
        ld c,10
.l1:    ld de,0A09Ah
        ld b,12
        call flat
        ld a,(temp+1)
        cp 150
        ld c,3
        jr c,.l2
        ld a,(vb)
        and 8
        jr z,.l2
        ld c,7
.l2:    ld de,0CE9Ah
        ld b,12
        call flat
        ; microfone do PX balancando
        ld a,(steer)
        sra a
        sra a
        sra a
        neg
        add a,196
        ld d,a
        ld e,15
        ld b,48h
        ld a,(MICC)
        ld c,a
        call flat
        ld e,31
        ld b,50h
        ld a,(MICC)
        ld c,a
        call flat
        ld e,23
        ld b,58h
        ld a,(MICC+1)
        ld c,a
        call flat
        ld a,d          ; metade direita (19, 21 e 23)
        add a,16
        ld d,a
        ld e,15
        ld b,4Ch
        ld a,(MICC)
        ld c,a
        call flat
        ld e,31
        ld b,54h
        ld a,(MICC)
        ld c,a
        call flat
        ld e,23
        ld b,5Ch
        ld a,(MICC+1)
        ld c,a
        call flat
        call espelhos
        call wiper
        ; veiculos: o mais perto primeiro
        ld ix,tr
        ld iy,tr+12
        ld a,(ix+0)
        or a
        jr z,.o
        ld a,(iy+3)
        cp (ix+3)
        jr nc,.o
        push ix
        push iy
        pop ix
        pop iy
.o:     push iy
        call veic
        pop ix
        call veic
        call rain
        ; termina
        ld a,(nsp)
        cp 32
        ret nc
        ld hl,(spap)
        ld (hl),216
        ret
lim47:  cp 48
        ret c
        ld a,47
        ret
nspr:   ; a=angulo d=x e=y b=padrao c=cor
        push bc
        ld l,a
        ld h,0
        add hl,hl
        ld bc,NEEDOF
        add hl,bc
        ld a,(hl)
        add a,d
        ld d,a
        inc hl
        ld a,(hl)
        add a,e
        ld e,a
        pop bc
flat:   ; sprite de cor unica: d=x e=y b=padrao c=cor
        ld hl,(spcp)
        ld a,16
.c:     ld (hl),c
        inc hl
        dec a
        jr nz,.c
        ld (spcp),hl
putatr: ld hl,(spap)
        ld (hl),e
        inc hl
        ld (hl),d
        inc hl
        ld (hl),b
        inc hl
        ld (hl),0
        inc hl
        ld (spap),hl
        ld hl,nsp
        inc (hl)
        ret
veic:   ; ix = veiculo
        ld a,(ix+0)
        or a
        ret z
        ld a,(tempo)
        cp 4
        ld b,52
        jr nz,.vis
        call cobre
        jr nz,.vis
        ld b,26         ; neblina: so aparece de perto
.vis:   ld a,(ix+3)
        cp 9
        ret c
        cp b
        ret nc
        ; intervalo de distancia
        ld hl,DDEP+1
        ld c,0
.i:     cp (hl)
        jr c,.f
        inc hl
        inc c
        jr .i
.f:     dec hl
        ld b,(hl)
        ld h,0
        ld l,c
        ld de,RCP
        add hl,de
        ld e,(hl)       ; reciproco
        ; t = (d-D[i])*rcp (8.8 -> 8)
        ld a,(ix+3)
        sub b
        ld h,a
        ld l,(ix+2)
        ; hl*e/256 -> usa 4 bits de fracao
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l            ; d em 1/16 m
        ld a,l
        push bc
        call mul8       ; ate 288*51.. cabe
        ld b,4
.s:     srl h
        rr l
        djnz .s
        ld a,h
        or a
        ld a,l
        jr z,.s1
        ld a,255
.s1:    pop bc
        ld (tfr),a
        ; registro i: rec+i*3
        ld a,c
        add a,a
        add a,c
        ld e,a
        ld d,0
        ld hl,rec
        add hl,de
        push hl
        ld a,(ix+4)
        cp 2
        jr nz,.nl
        push hl         ; parado no acostamento: faixa + 1/4 da distancia entre faixas
        call lerp
        pop hl
        push af
        inc hl
        call lerp
        ld c,a
        pop af
        ld b,a
        sub c
        srl a
        srl a
        add a,b
        jr .gx
.nl:    ld e,a
        ld d,0
        add hl,de
        call lerp
.gx:    ld (ix+8),a
        pop hl
        inc hl
        inc hl
        call lerp
        add a,16
        ld (ix+9),a
        ; tamanho
        ld a,(ix+3)
        ld c,0
        cp 11
        jr c,.z
        inc c
        cp 16
        jr c,.z
        inc c
        cp 24
        jr c,.z
        inc c
        cp 36
        jr c,.z
        inc c
.z:     ld a,(ix+0)
        dec a
        ld b,a
        add a,a
        add a,a
        add a,b
        add a,c         ; tipo*5+tam
        ld (vsz),a
        ; carrega o desenho no gerador oculto, se mudou
        ld b,a
        push ix
        pop hl
        ld de,6
        add hl,de
        ld a,(ssel)
        xor 1
        ld e,a
        add hl,de
        ld a,(hl)
        cp b
        ld (hl),b
        call nz,ldveh
        ; metadados
        ld a,(vsz)
        call vmet       ; hl -> w,h,cw,ch,n,vpat,vcol
        inc hl
        inc hl
        ld a,(hl)
        ld (vcw),a
        inc hl
        ld a,(hl)
        ld (vch),a
        inc hl
        inc hl
        inc hl
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld (vcp),de
        ld a,(vch)
        add a,a
        add a,a
        add a,a
        add a,a
        ld (vhh),a
        ld e,a
        ld a,(ix+9)
        sub e
        dec a
        ld (vy),a
        call vbase
        ld (vpt),a
        ; centro na tela, com o deslocamento lateral: 160*lat/d
        ld hl,(latx)
        ld b,h
        bit 7,h
        call nz,neghl
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld e,(ix+3)
        ld d,0
        push hl
        ld hl,RDIST
        add hl,de
        ld a,(hl)
        pop hl
        ld e,l
        push bc
        call mul8
        pop bc
        ld l,h
        ld h,0
        bit 7,b
        call z,neghl
        ld e,(ix+8)
        ld d,0
        add hl,de
        ld a,(vcw)
        add a,a
        add a,a
        add a,a
        ld e,a
        or a
        sbc hl,de
        ld (vx0),hl
        ld a,(vch)
        ld b,a
.row:   push bc
        ld hl,(vx0)
        ld (vx),hl
        ld a,(vcw)
        ld b,a
.colu:  push bc
        ld a,(nsp)
        cp 30
        jr nc,.no
        ld hl,(vx)
        ld a,h
        or a
        jr nz,.no
        ld d,l
        ld a,d
        cp 6
        jr c,.no
        cp 234
        jr nc,.no
        push de
        ld a,(vy)
        ld e,a
        ld a,(vpt)
        ld b,a
        push de
        ld hl,(vcp)
        call cpcol
        call putatr
        pop de
        ld a,(vpt)
        add a,4
        ld b,a
        ld hl,(vcp)
        ld a,(vhh)
        add a,l
        ld l,a
        jr nc,.nx
        inc h
.nx:    call cpcol
        call putatr
        pop de
.no:    ld a,(vpt)
        add a,8
        ld (vpt),a
        ld hl,(vx)
        ld de,16
        add hl,de
        ld (vx),hl
        pop bc
        djnz .colu
        ld hl,(vcp)
        ld de,16
        add hl,de
        ld (vcp),hl
        ld a,(vy)
        add a,16
        ld (vy),a
        pop bc
        djnz .row
        ret
cpcol:  push de
        push bc
        ld de,(spcp)
        ld bc,16
        ldir
        ld (spcp),de
        pop bc
        pop de
        ret
vmet:   ld e,a          ; *9
        ld d,0
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,de
        ld de,VMETA
        add hl,de
        ret
vbase:  ; padrao base do veiculo: 0 ou 30 (x4)
        push ix
        pop hl
        ld a,l
        cp low (tr+12)
        ld a,0
        ret nz
        ld a,120
        ret
ldveh:  ; b = desenho
        ld a,4
        call setpg
        ld a,b
        call vmet
        ld de,4
        add hl,de
        ld c,(hl)
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        push de
        push bc
        call vbase
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl       ; padrao*8
        ld a,(ssel)
        xor 1
        ld a,8
        jr z,.g
        ld a,16
.g:     add a,h
        ld h,a
        call setw
        pop bc
        pop hl
        ld a,c
        ld c,VDW
.l:     ld b,32
.o:     outi
        jr nz,.o
        dec a
        jr nz,.l
        ret
lerp:   ; hl -> a ; hl+3 -> b
        ld b,(hl)
        inc hl
        inc hl
        inc hl
        ld a,(hl)
        sub b
        jr c,.n
        ld e,a
        ld a,(tfr)
        push bc
        call mul8
        pop bc
        ld a,h
        add a,b
        ret
.n:     neg
        ld e,a
        ld a,(tfr)
        push bc
        call mul8
        pop bc
        ld a,b
        sub h
        ret
; envia os sprites para o conjunto oculto e prepara a troca
sendspr:
        ld a,(ssel)
        xor 1
        ld (ssel),a
        call setpg
        ld hl,3800h
        call setw
        ld hl,SPC
        ld c,VDW
        ld b,0
.a:     outi
        jr nz,.a
.b:     outi
        jr nz,.b
        ld b,128
.c:     outi
        jr nz,.c
        ld a,(ssel)
        or a
        ld bc,7721h     ; R5, R6 (gerador 0 = 10800h, 1 = 11000h)
        jr z,.d
        ld bc,0F722h
.d:     ld a,b
        ld (nR5),a
        ld a,c
        ld (nR6),a
        ret
; ---------------------------------------------------------------- painel
needup: ; desenhos das agulhas (geradores do painel)
        ld b,3
        ld hl,nidx
        ld de,nold
        ld c,0
.l:     push bc
        ld a,(de)
        cp (hl)
        jr z,.s
        ld a,(hl)
        ld (de),a
        push hl
        push de
        ld b,a
        ld a,4
        push bc
        call setpg
        pop bc
        push bc
        ld l,c
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        call setw
        ld a,BWH
        ld (B2),a
        pop bc
        ld l,b
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,D_NEED
        add hl,de
        ld bc,2000h+VDW
.o:     outi
        jr nz,.o
        pop de
        pop hl
.s:     pop bc
        inc hl
        inc de
        inc c
        djnz .l
        ret
wheel:  ; volante: 5 posicoes, copiadas em 4 etapas
        ld a,(wstep)
        or a
        jr nz,.go
        ld a,(steer)
        ld c,0
        cp 128
        jr nc,.neg
        ld c,2
        cp 9
        jr c,.k
        inc c
        cp 22
        jr c,.k
        inc c
        jr .k
.neg:   ld c,2
        cp -8
        jr nc,.k
        dec c
        cp -21
        jr nc,.k
        dec c
.k:     ld a,(wpose)
        cp c
        ret z
        ld a,c
        ld (wpose),a
        ld a,(vpage)    ; primeiro a pagina visivel, depois a outra
        ld (wpg),a
        ld a,2
.go:    dec a
        ld (wstep),a
        ld b,a
        ld a,(wpg)
        xor b
        xor 1
        call setpg
        ld a,BWH
        ld (B2),a
        ld hl,D_WHEEL
        ld de,WHN*16
        ld a,(wpose)
        or a
        jr z,.z
        ld b,a
.m:     add hl,de
        djnz .m
.z:     push hl
        ld hl,1000h+WHS*8
        call setw
        pop hl
        ld bc,WHN*8
        call copyv
        push hl
        ld hl,3000h+WHS*8
        call setw
        pop hl
        ld bc,WHN*8
        jp copyv
; ---------------------------------------------------------------- textos
; escreve hl (17 letras) na linha a (0..2), nas duas tabelas de nomes
puts:   push hl
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,1800h+21*32+14
        add hl,de
        xor a
        call setpg
        call setw
        pop de
        push hl
        push de
        call .w
        pop de
        pop hl
        ld a,h
        add a,4
        ld h,a
        call setw
.w:     ld b,17
.l:     ld a,(de)
        inc de
        sub 32
        out (VDW),a
        djnz .l
        ret
; a -> tres algarismos em (de)
dig3:   ld c,100
        call .d
        ld c,10
        call .d
        add a,'0'
        ld (de),a
        inc de
        ret
.d:     ld b,'0'-1
.s:     inc b
        sub c
        jr nc,.s
        add a,c
        ex af,af'
        ld a,b
        ld (de),a
        inc de
        ex af,af'
        ret
ldt:    ld bc,17
        ldir
        ret
text:   ld a,(textd)
        or a
        ret z
        xor a
        ld (textd),a
        ld a,(mode)
        dec a
        ret nz
        ld hl,TSTAT
        ld de,T1
        call ldt
        ld a,(kmv)
        ld de,TX
        call dig3
        ld hl,(TX+1)
        ld (T1+2),hl
        ld a,(gear)
        or a
        jr nz,.g
        ld hl,'N'+' '*256
        ld (T1+6),hl
        jr .g2
.g:     add a,'0'
        ld (T1+6),a
.g2:    ld a,(fmot)
        or a
        jr nz,.f
        ld hl,'  '
        ld (T1+8),hl
.f:     ld hl,(timeS)
        ld b,'0'
        ld de,60
.m:     or a
        sbc hl,de
        jr c,.m2
        inc b
        jr .m
.m2:    add hl,de
        ld a,b
        ld (T1+13),a
        ld a,l
        ld de,TX
        call dig3
        ld hl,(TX+1)
        ld (T1+15),hl
        ld hl,T1
        xor a
        call puts
        ld a,(msgt)
        or a
        jr z,.st
        ld hl,(msgp)
        ld a,1
        push hl
        call puts
        pop hl
        ld de,17
        add hl,de
        ld a,2
        jp puts
.st:    ld hl,TCARG
        ld de,T2
        call ldt
        ld a,(v+2)
        ld de,T2
        call dig3
        ld a,(cargo+1)
        ld de,T2+13
        call dig3
        ld hl,T2
        ld a,1
        call puts
        call hint
        jr nz,.x
        ld hl,TFRE1
        ld a,(choice)
        or a
        jr z,.x
        ld hl,TFRE2
.x:     ld a,2
        jp puts
; dica do nivel iniciante: nz e hl = texto
hint:   ld a,(nivel)
        or a
        jr z,.g
        xor a
        ret
.g:     ld b,9
        call perto      ; pedagio ou balsa logo adiante
        jr nc,.g1
        ld a,(v+2)
        cp 28
        jp nc,.s
.g1:    ld a,(FLAGS)
        rrca
        jr nc,.ob
        ld a,(tr+12)    ; vem caminhao no sentido contrario
        cp 3
        jr nz,.zz
        ld b,15
        ld hl,(latx)
        ld de,480
        add hl,de
        bit 7,h
        jp nz,.s        ; saia da frente dele
        ld b,17
        ld a,(tr)
        or a
        jr z,.zz
        ld a,(tr+3)
        cp 60
        jp c,.s
.zz:    ld a,(FLAGS)
        and 2
        jr nz,.z1
        ld a,(curmod)   ; barreira caida logo adiante
        cp 3
        jr nz,.ob
        ld b,20
        ld a,(frleft)
        cp 78
        jr nc,.ob
        cp 36
        jp nc,.s
        jr .ob
.z1:    ld a,(curmod)   ; ponte logo adiante
        cp 2
        jr nz,.z2
        ld b,18
        ld a,(frleft)
        cp 84
        jr nc,.z2
        cp 34
        jp nc,.s
.z2:    ld b,19
        ld a,(zon)
        cp 2
        jp z,.s
.ob:    ; obstaculos primeiro
        ld b,8
        ld a,(tr+12)
        or a
        jr z,.a
        ld a,(tr+16)
        cp 2
        jr nz,.a
        ld a,(tr+15)
        cp 70
        jp c,.s
.a:     inc b           ; 9
        ld a,(tr)
        or a
        jr z,.b
        ld a,(tr+3)
        cp 32
        jr nc,.b
        ld a,(tr+1)
        add a,4
        ld c,a
        ld a,(v+2)
        cp c
        jr c,.b
        ld hl,(latx)
        ld de,450
        add hl,de
        bit 7,h
        jr nz,.b        ; ja esta na outra faixa
        ld a,(tr+3)
        cp 17
        jp c,.s         ; perto demais: freie
        ld b,14
        ld a,(rlt)      ; vem gente atras: espere
        or a
        jp z,.s
        ld b,16
        jp .s
.b:     ld b,5
        ld a,(temp+1)
        cp 130
        jr c,.c
        ld a,(brk)
        or a
        jp nz,.s
.c:     ld b,12
        ld a,(offr)
        or a
        jp nz,.s
        ld b,6
        ld a,(tempo)
        cp 2
        jr z,.d
        cp 5
        jr nz,.e
.d:     ld a,(farol)
        or a
        jr z,.s
.e:     ld b,7
        call rainy
        jr z,.f
        ld a,(wip)
        rlca
        jr nc,.s
.f:     ld b,0
        ld a,(gear)
        or a
        jr z,.s
        inc b           ; 1
        ld a,(thr)
        or a
        jr nz,.h
        ld a,(v+2)
        cp 6
        jr c,.s
.h:     inc b           ; 2
        ld a,(rpm)
        cp 200
        jr c,.i
        ld a,(gear)
        cp 5
        jr c,.s
.i:     ld b,13
        ld a,(v+2)
        cp 63
        jr nc,.s
        ld b,3
        ld a,(rpm)
        cp 85
        jr nc,.j
        ld a,(gear)
        cp 2
        jr nc,.s
.j:     inc b           ; 4
        ld a,(fmot)
        or a
        jr nz,.k
        ld a,(v+2)
        cp 40
        jr c,.k
        ld a,(rec+16)
        cp 0ECh         ; descida forte
        jr nc,.k
        cp 80h
        jr nc,.s
.k:     ld b,10
        ld a,(rec+15)
        bit 7,a
        jr z,.l
        inc b
        neg
.l:     cp 30
        jr nc,.s
        xor a
        ret
.s:     ld a,b
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld e,a
        ld d,0
        add hl,de
        ld de,HNT
        add hl,de
        or 1
        ret
; ---------------------------------------------------------------- laco comum
; faz tudo de um quadro; carry nao usado
cycle:  ld c,0
.w:     ld a,(flipreq)
        or a
        jr nz,.w1
        ld a,(vb)
        ld hl,lastvb
        cp (hl)
        jr nz,.w2
.w1:    ld c,1
        jr .w
.w2:    ld a,c
        ld (spun),a
        ld a,(apag)     ; clareia a tela quando o novo trecho ja esta pronto
        or a
        jr z,.cl
        dec a
        ld (apag),a
        jr nz,.cl
        ld a,62h
        ld c,1
        call wreg
.cl:
        ld a,(vb)
        ld b,a
        sub (hl)
        ld (hl),b
        cp 6
        jr c,.c
        ld a,5
.c:     push af
        ld a,(spun)     ; so mexe no volante com o feixe longe dele
        or a
        call nz,wheel
        call input
        pop af
        ld b,a
.sm:    push bc
        ld a,(mode)
        cp 2
        call nz,sim
        call sound
        ld a,(msgt)
        or a
        jr z,.nm
        dec a
        ld (msgt),a
        jr nz,.nm
        inc a
        ld (textd),a
.nm:    pop bc
        djnz .sm
        ; velocimetro digital a cada 16 quadros
        ld a,(vb)
        and 15
        jr nz,.nt
        ld a,1
        ld (textd),a
.nt:    ld a,(due)
        or a
        jr z,.nd
        dec a
        ld (due),a
        xor a
        ld (panrd),a
        ld a,(frleft)
        or a
        call z,nextmod
        ld a,(mode)
        cp 2
        jr z,.nd
        ld hl,(prog)
        inc hl
        ld (prog),hl
        call kmcalc
        call tunchk
        call zona
        call frame
        jr .sp
.nd:    ld a,(panrd)
        or a
        jr z,.sp
        xor a
        ld (panrd),a
        call pushw
.sp:    call sprites
        call sendspr
        ld a,1
        ld (flipreq),a
        call needup
        jp text
kmcalc: ; km = 36 + prog*22/RTOT
        ld hl,(kmac)
        ld de,22
        add hl,de
        ld de,(RTOTV)
        or a
        sbc hl,de
        jr c,.n
        ld (kmac),hl
        ld a,(kmv)
        inc a
        ld (kmv),a
        ret
.n:     add hl,de
        ld (kmac),hl
        ret
reset:  ; estado comum de partida
        ld hl,v
        ld de,v+1
        ld bc,mode-v-1
        ld (hl),0
        ldir
        ld a,35
        ld (pan),a
        xor a
        ld (rlt),a
        ld (rrt),a
        ld (prevl),a
        xor a
        ld (due),a
        ld (msgt),a
        ld (tr),a
        ld (tr+12),a
        ld (frleft),a
        ld hl,0
        ld (posf),hl
        ld (prog),hl
        ld (kmac),hl
        ld a,(KMI)
        ld (kmv),a
        xor a
        ld (curmod),a
        ld (rtrep),a
        ld (apag),a
        ld h,a
        ld l,a
        ld (pago),hl
        ld hl,(RTP)
        ld (rtptr),hl
        ld a,45
        ld (rpm),a
        ld a,1
        ld (due),a
        ret
setpal: ; paleta do para-brisa conforme o tempo; no tunel vale a normal
        push hl
        push de
        push bc
        call cobre
        ld a,0
        jr nz,.p
        ld a,(tempo)
        ld c,6
        cp 3
        jr z,.w
        cp 5
        jr nz,.p
        inc c
.w:     ld b,a          ; chovendo: vidro embacado sem limpador
        ld a,(wip)
        rlca
        ld a,b
        jr c,.p
        ld a,c
.p:     ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,PALS
        add hl,de
        ld (palsel),hl
        ld b,0          ; farol so aparece a noite, fora do tunel
        call cobre
        jr nz,.f
        ld a,(farol)
        or a
        jr z,.f
        ld a,(tempo)
        cp 2
        jr z,.n
        cp 5
        jr nz,.f
.n:     inc b
.f:     ld a,b
        ld (lit),a
        pop bc
        pop de
        pop hl
        ret
cobre:  ; nz = debaixo do tunel (corredor de mata nao conta)
        ld a,(FLAGS)
        and 4
        ld a,0
        jr nz,.m
        ld a,(intun)
.m:     or a
        ret
rainy:  ; nz = chovendo la fora
        call cobre
        ld a,0
        jr nz,.z
        ld a,(tempo)
        cp 3
        jr z,.y
        cp 5
        jr z,.y
.z:     xor a
        ret
.y:     or a
        ret
espelhos:
        ld a,(rlt)
        or a
        jr z,.d
        ld c,15         ; carro vermelho
        ld b,24*4
        cp 3
        jr nz,.t
        ld c,7          ; Meteoro branco
        ld b,27*4
.t:     ld hl,(rld)
        ld d,0
        call .um
.d:     ld a,(rrt)
        or a
        ret z
        ld c,14
        ld b,27*4
        ld hl,(rrd)
        ld d,241
.um:    ; h = distancia: quanto mais perto, maior e mais baixo no espelho
        ld a,h
        ld e,58-1-16
        cp 45
        jr nc,.p
        ld a,b
        add a,4
        ld b,a
        ld a,h
        ld e,66-1-16
        cp 24
        jr nc,.p
        ld a,b
        add a,4
        ld b,a
        ld e,78-1-16
.p:     push bc
        ; farois na frente do desenho
        ld a,h
        ld b,60*4
        cp 45
        jr nc,.f
        ld b,61*4
        cp 24
        jr nc,.f
        ld b,62*4
.f:     ld a,(tempo)
        cp 2
        ld c,12
        jr nz,.g
        ld c,14
.g:     call flat
        pop bc
        jp flat
wiper:  ld a,(wip)
        or a
        ret z
        and 7Fh
        cp 30
        jr c,.u
        cpl
        add a,60        ; 59-a
.u:     ; 0..29 -> 0..10
        ld l,a
        ld h,0
        ld de,WIPT
        add hl,de
        ld a,(hl)
        ld c,a
        add a,48
        add a,a
        add a,a
        ld b,a          ; padrao
        ld a,c
        add a,a
        add a,a
        add a,c
        add a,a         ; *10
        ld l,a
        ld h,0
        ld de,WIPOF
        add hl,de
        ld a,5
.l:     push af
        ld d,(hl)
        inc hl
        ld e,(hl)
        inc hl
        push hl
        ld c,0
        call flat
        pop hl
        pop af
        dec a
        jr nz,.l
        ret
WIPT:   db 0,0,0,1,1,1,2,2,2,3,3,3,4,4,4,5,5,5,6,6,6,7,7,7,8,8,9,9,10,10
rain:   call rainy
        ret z
        ld a,(vb)
        ld c,a
        ld b,9
.l:     ld a,(nsp)
        cp 32
        ret nc
        push bc
        ; x e y pseudo-aleatorios, caindo rapido
        ld a,b
        rrca
        rrca
        rrca
        ld e,a          ; b*32
        ld a,b
        add a,e
        ld d,a
        ld a,c
        srl a
        srl a
        ld l,a
        ld a,r
        and 7
        xor l
        add a,a
        add a,a
        add a,a
        add a,d
        and 127
        ld l,a
        ld a,b
        add a,a
        add a,a
        add a,a
        add a,a
        add a,l
        cp 208
        jr c,.k
        sub 144
.k:     add a,14
        ld d,a
        ld a,c
        add a,a
        add a,a
        add a,a
        ld l,a
        ld a,b
        add a,a
        add a,a
        add a,a
        ld h,a
        add a,a
        add a,h
        add a,l
        and 63
        add a,15
        ld e,a
        ld b,59*4
        ld c,12
        call flat
        pop bc
        djnz .l
        ret
GAME:   call go4        ; o menu usa a mesma memoria de video: refaz os desenhos
        ld a,22h
        ld c,1
        call wreg
        IFDEF DISCO
        ld a,(0F343h)
        ld h,80h
        call 24h
        ENDIF
        call inigfx
        IFDEF DISCO
        ld a,(megas)
        ld h,80h
        call 24h
        out (8Eh),a
        ENDIF
        ei
        xor a
        ld (paus),a
        ld (act),a
        ld a,62h
        ld c,1
        call wreg
        ld a,(vb)
        ld (lastvb),a
        call reset
        ld a,255
        ld (nold),a
        ld (nold+1),a
        ld (nold+2),a
        ld (wpose),a
        xor a
        ld (wip),a
        ld (farol),a
        call setpal
        ld a,1
        ld (mode),a
        ld (textd),a
        xor a
        ld (late),a
        ld (fines),a
        ld (tsub),a
        ld (wpos),a
        ld hl,0
        ld (cpos),hl
        ld a,(choice)
        ld (frag),a
        call prazo
        ld (timeS),hl
        ld hl,100*256+255
        ld (cargo),hl
        call cycle
        call rainy
        ld a,18
        call nz,saymsg
        ld a,(ctl)
        ld hl,whas
        or (hl)
        ld a,25
        call nz,saymsg
        ld a,(tempo)
        cp 2
        ld a,19
        call z,saymsg
.lp:    call pausa
        call cycle
        ld a,(kaux)
        and 8
        jp nz,MENU
        ld hl,(cargo)
        ld a,h
        or a
        jr nz,.lp
        ; perdeu a carga
        ld a,2
        ld (mode),a
        ld hl,TPERD
        xor a
        call puts
        ld hl,TPER2
        ld a,1
        call puts
        ld hl,TPER3
        ld a,2
        call puts
        jp waitend
FINISH: ; paga o frete
        pop hl          ; descarta retornos ate o laco
        xor a
        ld (v+2),a
        ld (sfxT),a
        ld a,45
        ld (rpm),a
        ld hl,TFIM1
        xor a
        call puts
        ld hl,TFIM2
        ld de,T1
        call ldt
        ld a,(cargo+1)
        ld de,T1+5
        call dig3
        ld a,(fines)
        add a,'0'
        ld (T1+16),a
        ld hl,T1
        ld a,1
        call puts
        ; valor = base*carga% - 800*multas ; atraso tira 1/4
        call frete
        ld e,(hl)
        ld a,(cargo+1)
        ld b,a
        ld hl,0
.m:     add hl,de
        djnz .m
        ld a,(late)
        or a
        jr z,.nl
        ld d,h
        ld e,l
        srl d
        rr e
        srl d
        rr e
        or a
        sbc hl,de
.nl:    ld a,(fines)
        or a
        jr z,.nf
        ld b,a
        ld de,800
.f:     or a
        sbc hl,de
        jr nc,.fk
        ld hl,0
.fk:    djnz .f
.nf:    ld de,(pago)   ; pedagios e balsas
        or a
        sbc hl,de
        jr nc,.np
        ld hl,0
.np:    push hl
        ld hl,TFIM3
        ld de,T2
        call ldt
        pop hl
        ld ix,T2+12
        ld iy,POT
        ld b,5
.d:     ld e,(iy+0)
        ld d,(iy+1)
        inc iy
        inc iy
        ld a,'0'-1
.e:     inc a
        or a
        sbc hl,de
        jr nc,.e
        add hl,de
        ld (ix+0),a
        inc ix
        djnz .d
        ld hl,T2
        ld a,2
        call puts
        jp waitend
; P: para tudo ate apertar P de novo (ESC volta ao menu)
teclap: ld a,(NEWKEY+4)
        cpl
        and 20h
        ld hl,pauh
        cp (hl)
        ld (hl),a
        ret z
        or a
        ret             ; nz = acabou de apertar
pausa:  call teclap
        ret z
        ld b,3
        ld a,8
.v:     ld e,0
        push af
        call wpsg
        pop af
        inc a
        djnz .v
        ld hl,TPAU1
        ld a,1
        call puts
        ld hl,TPAU2
        ld a,2
        call puts
.l:     call espvb
        ld a,(NEWKEY+7)
        and 4
        jr z,.s
        call teclap
        jr z,.l
.s:     ld a,(vb)
        ld (lastvb),a
        ld a,1
        ld (textd),a
        ret
; aviso grande no meio da tela, sobre a estrada parada (fileiras 8 a 11)
AVS     equ 200         ; blocos 200-254 do terco do meio: a faixa cobre todos os que os usavam
aviso:  xor a
        ld (tr),a
        ld (tr+12),a
        ld (wip),a
        ld a,(vpage)
        call setpg
        ld hl,0800h+AVS*8
        call setw
        ld de,TAVI
        ld b,13
.c:     push bc
        ld a,(de)
        inc de
        push de
        sub 32
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,FONTR
        add hl,de
        call .meia      ; metade de cima, esquerda e direita
        ld de,4
        add hl,de
        call .meia
        pop de
        pop bc
        djnz .c
        ld a,0FFh       ; fio de cima, fio de baixo e fundo
        call .o2
        ld b,12
.z:     xor a
        out (VDW),a
        djnz .z
        ld a,0FFh
        call .o2
        ld b,8
.z2:    xor a
        out (VDW),a
        djnz .z2
        ld hl,2800h+AVS*8
        call setw
        ld bc,55*8
.cr:    ld a,0E0h       ; amarelo no preto
        out (VDW),a
        dec bc
        ld a,b
        or c
        jr nz,.cr
        xor a
        call setpg
        ld hl,1902h     ; tabela de nomes que esta na tela
        ld a,(nsel)
        or a
        jr z,.n
        ld h,1Dh
.n:     ld c,AVS+52
        call .fio
        ld c,AVS
        call .lin
        ld c,AVS+2
        call .lin
        ld c,AVS+53
.fio:   push hl
        call setw2
        ld b,28
.f:     ld a,c
        out (VDW),a
        nop
        djnz .f
        jr .pr
.lin:   push hl
        call setw2
        ld a,AVS+54
        out (VDW),a
        ld b,13
.l:     ld a,c
        out (VDW),a
        inc a
        nop
        out (VDW),a
        add a,3
        ld c,a
        djnz .l
        ld a,AVS+54
        out (VDW),a
.pr:    pop hl
        ld de,32
        add hl,de
        ret
.meia:  push hl         ; 4 linhas da letra: bloco da esquerda, depois o da direita
        ld c,0
        call .bl
        pop hl
        push hl
        ld c,1
        call .bl
        pop hl
        ret
.bl:    ld b,4
.b1:    ld a,(hl)
        inc hl
        bit 0,c
        jr nz,.b2
        rrca
        rrca
        rrca
        rrca
.b2:    and 15
        push hl
        ld e,a
        ld d,0
        ld hl,DOBRA
        add hl,de
        ld a,(hl)
        pop hl
        call .o2
        djnz .b1
        ret
.o2:    out (VDW),a
        nop
        nop
        out (VDW),a
        ret
setw2:  push bc
        call setw
        pop bc
        ret
DOBRA   db 00h,03h,0Ch,0Fh,30h,33h,3Ch,3Fh,0C0h,0C3h,0CCh,0CFh,0F0h,0F3h,0FCh,0FFh
TAVI    db "APERTE ESPA&O"
waitend:
        ld sp,0F000h
        ld b,30
.w:     push bc
        call cycle
        pop bc
        djnz .w
        call aviso
.k:     call cycle
        ld a,(cargo+1)  ; entrega feita: alterna com o aviso de continuar
        or a
        jr z,.t
        ld hl,TFIM1
        ld a,(vb)
        and 40h
        jr z,.p
        ld hl,TFIM4
.p:     xor a
        call puts
.t:     ld a,(kaux)     ; ESC tambem vale
        and 8
        jp nz,MENU
        ld a,(kedge)
        and 10h
        jp nz,MENU
        ld a,(kauxe)
        and 3
        jr z,.k
        jp MENU
POT     dw 10000,1000,100,10,1
