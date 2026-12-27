; ---------------------------------------------------------------- PSG e controles
wpsg:   di
        out (0A0h),a
        ld a,e
        out (0A1h),a
        ei
        ret
; volante do Atari 2600 (driving controller) na porta 2: codigo Gray em cima/baixo
rdwheel:
        ld a,(ctl)
        or a
        jr z,.at
        ; Coleco Expansion Module 2 na porta 1 (cabo do Marcus: A=pino 3, B=pino 4, pedal=pino 6)
        ld a,15
        out (0A0h),a
        in a,(0A2h)
        and 0AFh        ; porta 1, pino 8 em 0
        or 0Fh
        out (0A1h),a
        ld a,14
        out (0A0h),a
        in a,(0A2h)
        ld (wraw),a
        rrca
        rrca
        and 3
        ld c,a
        ld a,(wprev)
        cp c
        ret z
        add a,a
        add a,a
        or c
        ld e,a
        ld a,c
        ld (wprev),a
        ld d,0
        ld hl,QUAD
        add hl,de
        ld a,(hl)
        ld e,a
        rlca
        sbc a,a
        ld d,a
        ld hl,(cpos)
        add hl,de
        ld a,h          ; batente em +-128
        or a
        jr nz,.cn
        ld a,l
        cp 129
        ret nc
        jr .cs
.cn:    ld a,l
        cp 128
        ret c
.cs:    ld (cpos),hl
        ret
.at:
        ld a,15
        out (0A0h),a
        in a,(0A2h)
        and 9Fh         ; mantem o bit do Kana
        or 4Fh          ; porta 2, com o pino 8 em 0 (terra do controle)
        out (0A1h),a
        ld a,14
        out (0A0h),a
        in a,(0A2h)
        ld (wraw),a
        and 3
        ld c,a
        ; cima e baixo juntos: so um volante faz isso
        jr nz,.c
        ld a,1
        ld (whas),a
.c:     ld a,(wprev)
        cp c
        ret z
        add a,a
        add a,a
        or c
        ld e,a
        ld a,c
        ld (wprev),a
        ld d,0
        ld hl,GRAY
        add hl,de
        ld a,(hl)
        ld hl,wpos
        add a,(hl)
        cp 11
        jr z,.x
        cp -11
        jr z,.x
        ld (hl),a
.x:     ret
QUAD    db 0,1,-1,0, -1,0,0,1, 1,0,0,-1, 0,-1,1,0
GRAY    db 0,-1,1,0, 1,0,0,-1, -1,0,0,1, 0,1,-1,0
; kcur: b0 esq b1 dir b2 acel b3 freio b4 buzina ; kaux: b0 marcha+ b1 marcha- b2 freio motor b3 esc
input:  ld a,(kcur)
        ld (kold),a
        ld a,(kaux)
        ld (kauxo),a
        ld bc,0
        ld a,(NEWKEY+8)
        cpl
        bit 4,a
        jr z,.q1
        set 0,b
.q1:     bit 7,a
        jr z,.q2
        set 1,b
.q2:     bit 5,a
        jr z,.q3
        set 2,b
.q3:     bit 6,a
        jr z,.q4
        set 3,b
.q4:     bit 0,a
        jr z,.q5
        set 4,b
.q5:     ld a,(NEWKEY+5)
        cpl
        bit 5,a         ; X
        jr z,.q6
        set 0,c
.q6:     bit 7,a         ; Z
        jr z,.q7
        set 1,c
.q7:     ld a,(NEWKEY+3)
        cpl
        bit 0,a         ; C
        jr z,.q8
        set 2,c
.q8:     ld a,(NEWKEY+7)
        cpl
        bit 2,a
        jr z,.q9
        set 3,c
.q9:     ld a,(ctl)
        or a
        jr z,.jo
        ld a,(wraw)
        bit 4,a
        jr nz,.np
        set 2,b         ; pedal
.np:    di
        ld a,15
        out (0A0h),a
        in a,(0A2h)
        and 9Fh
        or 4Fh
        out (0A1h),a
        ld a,14
        out (0A0h),a
        in a,(0A2h)
        ei
        cpl
        bit 4,a         ; controle do MSX na porta 2: A sobe a marcha
        jr z,.c1
        set 0,c
.c1:    bit 5,a         ; B reduz
        jr z,.c2
        set 1,c
.c2:    bit 0,a         ; para cima: freio motor
        jr z,.c3
        set 2,c
.c3:    bit 1,a         ; para baixo: freio
        jr z,.c4
        set 3,b
.c4:    jp .g
.jo:    ; joystick 1
        di
        ld a,15
        out (0A0h),a
        in a,(0A2h)
        and 0AFh
        or 0Fh
        out (0A1h),a
        ld a,14
        out (0A0h),a
        in a,(0A2h)
        ei
        cpl
        bit 0,a
        jr z,.a
        set 2,b
.a:     bit 1,a
        jr z,.b
        set 3,b
.b:     bit 2,a
        jr z,.c
        set 0,b
.c:     bit 3,a
        jr z,.d
        set 1,b
.d:     bit 4,a
        jr z,.e
        set 0,c
.e:     bit 5,a
        jr z,.f
        set 1,c
.f:     ld a,(whas)
        or a
        jr z,.g
        ld a,(wraw)
        bit 4,a
        jr nz,.g
        set 3,b
.g:     ld a,b
        ld (kcur),a
        ld a,(kold)
        cpl
        and b
        ld (kedge),a
        ld a,c
        ld (kaux),a
        ld a,(kauxo)
        cpl
        and c
        ld (kauxe),a
        ret
; ---------------------------------------------------------------- simulacao (60 por segundo)
addacc: ; acc(24) += hl com sinal, na velocidade v (fracao 16 bits)
        ld a,h
        rlca
        sbc a,a
        ld c,a
        ld de,(v)
        add hl,de
        ld (v),hl
        ld a,(v+2)
        adc a,c
        cp 200          ; nunca abaixo de zero
        jr c,.ok
        ld hl,0
        ld (v),hl
        xor a
.ok:    ld (v+2),a
        ret
neghl:  xor a
        sub l
        ld l,a
        sbc a,a
        sub h
        ld h,a
        ret
; hl*a/256 (hl sem sinal)
mulhla: push hl
        ld e,h
        call mul8
        ex (sp),hl
        ld e,l
        call mul8
        ld e,h
        ld d,0
        pop hl
        add hl,de
        ret
getgr:  ; hl = tabela de palavras, retorna de = tab[marcha]
        ld a,(gear)
        add a,a
        ld e,a
        ld d,0
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ret
sim:    ; ----- M: esta posicao do volante passa a ser o centro
        ld a,(NEWKEY+4)
        and 4
        jr nz,.nm
        ld hl,0
        ld (cpos),hl
        xor a
        ld (wpos),a
.nm:    ; ----- farol
        ld hl,farh
        ld a,(NEWKEY+4)
        cpl
        and 2
        cp (hl)
        jr z,.nl
        ld (hl),a
        or a
        jr z,.nl
        ld a,(farol)
        xor 1
        ld (farol),a
        call setpal
.nl:    ; ----- limpador
        ld hl,wiph
        ld a,(NEWKEY+5)
        cpl
        and 8
        cp (hl)
        jr z,.nw
        ld (hl),a
        or a
        jr z,.nw
        ld a,(wip)
        xor 80h
        ld (wip),a
        call setpal
.nw:    ld a,(wip)
        ld b,a
        and 7Fh
        jr nz,.ww
        bit 7,b
        jr z,.wx
.ww:    and 7Fh
        inc a
        cp 60
        jr c,.wy
        xor a
.wy:    ld c,a
        ld a,b
        and 80h
        or c
        ld (wip),a
.wx:    ; ----- marchas
        ld hl,shiftc
        ld a,(hl)
        or a
        jr z,.s0
        dec (hl)
.s0:    ld a,(mode)
        dec a
        jr nz,.nosh
        ld a,(kauxe)
        rrca
        jr nc,.dn
        ld a,(gear)
        cp 5
        jr nc,.dn
        inc a
        ld (gear),a
        ld a,16
        ld (shiftc),a
        ld (textd),a
.dn:    ld a,(kauxe)
        and 2
        jr z,.fm
        ld a,(gear)
        cp 1
        jr c,.fm
        jr z,.okd
        ; rotacao na marcha de baixo
        dec a
        call rpmof
        cp 250
        jr c,.okd
        ld a,15
        call saymsg
        ld a,3
        ld b,14
        call sfx
        jr .fm
.okd:   ld a,(gear)
        dec a
        ld (gear),a
        ld a,16
        ld (shiftc),a
        ld (textd),a
.fm:    ld a,(kauxe)
        and 4
        jr z,.nosh
        ld a,(fmot)
        xor 1
        ld (fmot),a
        ld (textd),a
        ld a,1
        ld (textd),a
.nosh:  xor a
        ld (kauxe),a    ; so uma vez por leitura
        ; ----- rotacao
        ld a,(gear)
        call rpmof
        ld b,a
        ld a,(gear)
        or a
        ld a,b
        jr nz,.r1
        ld a,(kcur)     ; ponto morto: acelera em vazio
        and 4
        ld a,45
        jr z,.r1
        ld a,170
.r1:    cp 45
        jr nc,.r2
        ld a,45
.r2:    ld b,a          ; suaviza
        ld a,(rpm)
        ld c,a
        ld a,b
        sub c
        jr z,.r9
        jr c,.r4
        cp 6
        jr c,.r3
        ld a,6
.r3:    add a,c
        jr .r5
.r4:    cp -6
        jr nc,.r6
        ld a,-6
.r6:    add a,c
.r5:    ld (rpm),a
.r9:    ; ----- pedais
        ld a,(kcur)
        and 4
        ld (thr),a
        ld a,(kcur)
        and 8
        ld (brk),a
        ; atrito
        ld hl,-270
        call addacc
        ld a,(v+2)
        ld e,a
        call mul8
        ld a,h          ; v2/256
        add a,a
        add a,a
        add a,a
        add a,a
        jr nc,.ar
        ld a,255
.ar:    ld l,a
        ld h,0
        add hl,hl
        call neghl
        call addacc
        ; rampa: -grau*96
        ld a,(rec+16)
        ld l,a
        rlca
        sbc a,a
        ld h,a
        call neghl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl       ; *32
        ld d,h
        ld e,l
        add hl,hl
        add hl,de       ; *96
        call addacc
        ld a,(zon)      ; atoleiro segura; com chuva, mais
        cp 2
        jr nz,.nz
        ld hl,-2000
        ld a,(tempo)
        cp 3
        jr z,.ch
        cp 5
        jr nz,.sc
.ch:    ld hl,-2500
.sc:    call addacc
.nz:    ; tracao ou freio motor
        ld a,(shiftc)
        or a
        jp nz,.nodrv
        ld a,(gear)
        or a
        jp z,.nodrv
        ld a,(thr)
        or a
        jr z,.eb
        ld a,(rpm)
        cp 222
        jr nc,.lim
        ld hl,DRIVE
        call getgr
        ex de,hl
        ld a,(rpm)
        cp 75
        jr nc,.full
        ld a,(gear)     ; embalo baixo: motor sem forca nas marchas altas
        cp 2
        jr c,.full
        srl h
        rr l
        srl h
        rr l
.full:  call addacc
        jr .nodrv
.lim:   ld a,(rpm)
        cp 232
        jr c,.nodrv
.eb:    ld hl,EBRK
        call getgr
        ex de,hl
        ld a,(rpm)
        ld (mk),a
        call mulhla
        ld a,(fmot)
        or a
        jr z,.nf
        ld d,h
        ld e,l
        add hl,hl
        srl d
        rr e
        add hl,de
.nf:    call neghl
        ld a,(v+2)
        cp 5
        call nc,addacc
.nodrv: ; ----- freio de servico
        ld a,(brk)
        or a
        jr z,.cool
        ld a,(temp+1)
        ld hl,-9800
        cp 160
        jr c,.fr
        ld hl,-6000
        cp 195
        jr c,.fr
        ld hl,-3200
        cp 225
        jr c,.fr
        ld hl,-1300
.fr:    ld a,(FLAGS)
        and 2
        jr nz,.we        ; terra: freia menos
        ld a,(tempo)
        cp 3
        jr z,.wt
        cp 5
        jr nz,.dr
.wt:    ld a,(intun)
        or a
        jr nz,.dr
.we:    ld d,h          ; pista molhada: freio 3/4
        ld e,l
        sra d
        rr e
        sra d
        rr e
        or a
        sbc hl,de
.dr:    call addacc
        ld a,(v+2)
        ld e,a
        ld d,0
        ld hl,(temp)
        add hl,de
        jr c,.hot
        ld (temp),hl
        ld a,h
        cp 165
        jr c,.cool2
        ld a,(msgt)
        or a
        ld a,13
        call z,saymsg
        jr .cool2
.hot:   ld hl,0FF00h
        ld (temp),hl
        jr .cool2
.cool:  ld a,(v+2)
        rrca
        rrca
        rrca
        and 1Fh
        add a,8
        ld e,a
        ld d,0
        ld hl,(temp)
        or a
        sbc hl,de
        jr nc,.c1
        ld hl,0
.c1:    ld (temp),hl
.cool2: ; ----- limites
        ld a,(v+2)
        cp 200
        jr c,.v1
        ld hl,0
        ld (v),hl
        xor a
        ld (v+2),a
.v1:    ld a,(v+2)
        cp 125
        jr c,.v2
        ld a,125
        ld (v+2),a
.v2:    ; motor gritando
        ld a,(rpm)
        cp 236
        jr c,.v3
        ld a,(msgt)
        or a
        ld a,14
        call z,saymsg
.v3:    ; ----- avanco na estrada
        ld hl,(v+1)
        ld de,(posf)
        add hl,de
        ld (posf),hl
        jr nc,.p0
        ld hl,due
        ld a,(hl)
        cp 3
        jr nc,.p0
        inc (hl)
.p0:    ; ----- direcao
        ld a,(mode)
        dec a
        jp nz,.auto
        ld a,(ctl)
        or a
        jr z,.nc2
        ; retorno leve ao centro, proporcional a velocidade
        ld a,(v+2)
        ld hl,cfr
        add a,(hl)
        ld (hl),a
        jr nc,.cc
        di
        ld hl,(cpos)
        ld a,h
        or l
        jr z,.cz
        bit 7,h
        jr z,.cm
        inc hl
        inc hl
.cm:    dec hl
        ld (cpos),hl
.cz:    ei
.cc:    di
        ld hl,(cpos)
        ei
        ld b,h
        bit 7,h
        call nz,neghl
        srl h
        rr l            ; 0..64
        ld de,CURVA
        add hl,de
        ld a,(hl)
        srl a
        srl a           ; 0..31
        bit 7,b
        jr z,.cp0
        neg
.cp0:   ld (steer),a
        jp .str
.nc2:   ld a,(whas)
        or a
        jr z,.kb
        ld a,(wpos)     ; volante: posicao absoluta, 11 passos para cada lado
        ld b,a
        add a,a
        add a,b
        ld (steer),a
        jr .str
.kb:    ld a,(kcur)
        and 3
        ld c,0
        jr z,.tg
        cp 3
        jr z,.tg
        ld c,32
        rrca
        jr nc,.tg
        ld c,-32
.tg:    ld a,(steer)
        cp c
        jr z,.str
        ld b,a
        ld a,c
        sub b
        ld a,b
        jp m,.les
        add a,2
        jr .sts
.les:   sub 2
.sts:   ld (steer),a
        jr .str
.auto:  ld a,(rec+15)
        call q30
        ld (steer),a
        ld hl,0
        ld (latx),hl
.str:   ld a,(rec+15)
        call q30
        ld b,a
        ld a,(v+2)      ; acima de 66 km/h o caminhao perde aderencia na direcao
        cp 66
        ld a,(steer)
        jr c,.ade
        ld c,a
        sra c
        sra c
        sub c
.ade:   sub b           ; diferenca entre o volante e a curva
        ld b,a
        jp p,.dp
        neg
.dp:    ld e,a
        push bc
        ld a,(v+2)
        call mul8       ; hl = v*|dif|
        pop bc
        ld e,h
        ld a,(latfr)    ; acumula fracao
        add a,l
        ld (latfr),a
        jr nc,.lf
        inc e
.lf:    ld d,0
        ld hl,(latx)
        bit 7,b
        jr z,.lr
        or a
        sbc hl,de
        jr .lc
.lr:    add hl,de
.lc:    ld a,(hitcd)
        or a
        jr z,.lz
        dec a
        ld (hitcd),a
.lz:    ; guard-rail a direita: +704 (2,75 m); terceira faixa a esquerda: -1000
        ld de,704
        push hl
        or a
        sbc hl,de
        pop hl
        jp m,.l1
        ld hl,650
        ld a,23
        call wall
        jr .l3
.l1:    push hl
        ld de,(LIME)
        add hl,de
        bit 7,h
        pop hl
        jr z,.l3
        ld hl,(LIMER)
        ld a,24
        call wall
.l3:    ld (latx),hl
        ; acostamento
        ld c,0
        bit 7,h
        jr nz,.pn
        ld de,-260
        push hl
        add hl,de
        bit 7,h
        pop hl
        jr nz,.pn
        inc c
.pn:    ld a,c
        ld (offr),a
        ; deslocamento da imagem: (lat+2240)/64
        ld de,2240
        add hl,de
        add hl,hl
        add hl,hl
        ld a,(pan)
        cp h
        jr z,.pk
        ld a,h
        ld (pan),a
        ld a,1
        ld (panrd),a
.pk:
        ; carga escorregando em curva rapida
        ld a,(v+2)
        cp 78
        jr c,.nc
        ld a,(rec+15)
        bit 7,a
        jr z,.cp1
        neg
.cp1:   cp 40
        jr c,.nc
        ld de,14
        call hurt
        ld a,(msgt)
        or a
        ld a,16
        call z,saymsg
.nc:    ld a,(FLAGS)
        and 2
        jr z,.nco
        ld a,(vb)       ; terra: um tranco de vez em quando
        and 7Fh
        jr nz,.nco
        ld a,(v+2)
        cp 48
        jr c,.nco
        ld a,3
        ld (shake),a
.nco:   call traffic
        ld a,(mode)
        dec a
        call z,atras
        ; relogio do frete
        ld a,(mode)
        dec a
        ret nz
        ld hl,tsub
        inc (hl)
        ld a,(hl)
        cp 60
        ret c
        ld (hl),0
        ld a,1
        ld (textd),a
        ld hl,(timeS)
        ld a,h
        or l
        jr z,.lt
        dec hl
        ld (timeS),hl
        ret
.lt:    ld a,1
        ld (late),a
        ret
q30:    ; a = a*3/8 com sinal, igual para os dois lados
        ld c,a
        or a
        jp p,.p
        neg
.p:     srl a
        srl a
        srl a
        ld b,a
        add a,a
        add a,b
        bit 7,c
        ret z
        neg
        ret
wall:   ; bateu do lado: hl = nova posicao, a = aviso
        push hl
        ld b,a
        ld a,(hitcd)
        or a
        jr nz,.n
        ld a,(v+2)
        cp 9
        jr c,.n
        ld a,60
        ld (hitcd),a
        ld a,b
        call pancada
.n:     pop hl
        ret
pancada:
        ld b,a
        push bc
        call saymsg
        pop bc
        ld a,(v+2)
        ld h,a          ; dano = 3% + velocidade/8
        ld l,0
        srl h
        rr l
        srl h
        rr l
        srl h
        rr l
        ld de,3*256
        add hl,de
        ex de,hl
        call hurt
        ld a,(v+2)      ; perde 3/8 da velocidade
        ld b,a
        srl a
        srl a
        ld c,a
        srl a
        add a,c
        ld c,a
        ld a,b
        sub c
        ld (v+2),a
        ld a,28
        ld (shake),a
        ld a,3
        ld b,42
        jp sfx
rpmof:  ; a = marcha -> a = rotacao (0..255)
        ld e,a
        ld d,0
        ld hl,RATIO
        add hl,de
        ld e,(hl)
        ld a,(v+2)
        add a,a
        jr c,.ov
        push hl
        call mul8
        ld a,h
        pop de
        cp 16
        jr nc,.ov
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,h
        ret
.ov:    ld a,255
        ret
hurt:   ; de = dano (x2 se carga perigosa; x1/2, x1 ou x1,5 conforme o nivel)
        ld a,(mode)
        dec a
        ret nz
        ld a,(nivel)
        dec a
        jr z,.n1
        srl d
        rr e
        inc a
        jr z,.n1
        ld h,d
        ld l,e
        add hl,hl
        add hl,de
        ex de,hl
.n1:
        ld a,(frag)
        or a
        jr z,.q1
        sla e
        rl d
.q1:     ld hl,(cargo)
        or a
        sbc hl,de
        jr nc,.q2
        ld hl,0
.q2:     ld (cargo),hl
        ld a,1
        ld (textd),a
        ret
saymsg: ; a = aviso
        push hl
        push de
        push bc
        ld b,a
        ld a,(mode)
        dec a
        jr nz,.x
        ld a,b
        dec a
        ld l,a
        ld h,0
        add hl,hl
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl       ; *32
        add hl,de       ; *34
        ld de,MSGS
        add hl,de
        ld (msgp),hl
        ld a,220
        ld (msgt),a
        ld (textd),a
        ld a,b
        cp 10
        jr nc,.x
        ld a,4          ; chiado do PX
        ld b,40
        call sfx
.x:     pop bc
        pop de
        pop hl
        ret
sfx:    ld (sfxA),a
        ld a,b
        ld (sfxT),a
        ret
; ---------------------------------------------------------------- trafego
; tr: +0 tipo(0 nada,1 carreta,2 carro,3 onibus) +1 vel +2 d(8.8) +4 faixa +5 tempo +6,+7 tamanho carregado em cada gerador
traffic:
        ld ix,tr
        call .um
        ld ix,tr+12
.um:    ld a,(ix+0)
        or a
        ret z
        cp 3
        jp z,contra
.mm:    ld a,(ix+1)
        ld hl,v+2
        sub (hl)        ; dv
        ld b,a
        jp p,.p
        neg
.p:     ld e,a
        srl e
        add a,e         ; *1.5
        ld e,a
        ld d,0
        ld l,(ix+2)
        ld h,(ix+3)
        bit 7,b
        jr nz,.men
        add hl,de
        jr c,.fora
        jr .st
.men:   or a
        sbc hl,de
        jr c,.perto
.st:    ld (ix+2),l
        ld (ix+3),h
        ld a,h
        cp 9
        jr c,.perto
        ld a,h
        cp 110
        jr nc,.long
        ; carreta lenta desiste depois de um tempo
        ld a,(ix+0)
        dec a
        ret nz
        ld hl,slowm
        inc (hl)
        ret nz
        dec (ix+5)
        ret nz
        ld (ix+1),95
        ret
.long:  ld a,(ix+0)
        dec a
        ret z           ; a carreta fica esperando la na frente
.fora:  ld a,(ix+0)
        dec a
        jr nz,.fo2
        ld a,(ix+3)
        cp 20
        jr nc,.fo2
        ld a,1
        ld (rrt),a
        ld hl,10*256
        ld (rrd),hl
.fo2:   ld (ix+0),0
        ret
.perto: ; ao lado: bate se estiver na mesma faixa
        ld a,(ix+4)
        ld hl,0
        or a
        jr z,.x0
        ld hl,937
        dec a
        jr z,.x0
        ld hl,-230
.x0:    ld de,(latx)
        add hl,de       ; distancia lateral
        bit 7,h
        call nz,neghl
        ld de,-440
        add hl,de
        bit 7,h
        jp z,.fora      ; passou ao lado
        ld a,24
        ld (shake),a
        ld a,12
        call saymsg
        ld a,3
        ld b,45
        call sfx
        ld a,(ix+4)
        cp 2
        jr nz,.pb
        ld (ix+0),0     ; raspou no carro parado
        ld hl,-250
        ld (latx),hl
        ld a,(v+2)
        srl a
        ld (v+2),a
        ld de,14*256
        jp hurt
.pb:    ld a,(ix+1)     ; bateu na traseira
        sub 14
        jr nc,.b1
        xor a
.b1:    ld (v+2),a
        ld (ix+2),0
        ld (ix+3),13
        ld de,14*256
        jp hurt
; caminhao no sentido contrario, na faixa da esquerda (so em mao dupla)
contra: ld a,(FLAGS)
        rrca
        jp nc,traffic.mm
        ld a,(v+2)
        add a,45
        ld e,a
        srl e
        add a,e         ; *1.5
        ld e,a
        ld d,0
        ld l,(ix+2)
        ld h,(ix+3)
        or a
        sbc hl,de
        jr c,.p
        ld (ix+2),l
        ld (ix+3),h
        ld a,h
        cp 9
        ret nc
.p:     ld (ix+0),0
        ld hl,(latx)
        ld de,937
        add hl,de
        bit 7,h
        call nz,neghl
        ld de,-440
        add hl,de
        bit 7,h
        ld a,2          ; passou zunindo
        ld b,44
        jp z,sfx
        ld a,26         ; de frente!
        call pancada
        ld a,50
        ld (shake),a
        xor a
        ld (v+2),a
        ld hl,-200
        ld (latx),hl
        ld de,28*256
        jp hurt
; ponte e atoleiro: uma vez por quadro da estrada
zona:   ld hl,ZONAS
        ld de,4
        ld a,(curmod)
        ld c,a
.l:     ld a,(hl)
        cp 255
        jr z,.n
        cp c
        jr nz,.o
        inc hl
        ld a,(frleft)
        cp (hl)
        inc hl
        jr nc,.o2
        cp (hl)
        jr c,.o2
        inc hl
        ld a,(hl)
        jr .t
.o2:    inc hl
        inc hl
        jr .l
.o:     add hl,de
        jr .l
.n:     xor a
.t:     ld hl,zon
        ld b,(hl)
        ld (hl),a
        or a
        ret z
        ld c,a
        cp 3
        jr z,.barr
        cp b
        jr nz,.entra
        dec a
        ret nz
        ld a,(sfxT)     ; pranchas batendo
        or a
        ret nz
        ld a,(frleft)
        and 1
        ret z
        ld a,3
        ld b,7
        jp sfx
.barr:  ld hl,(latx)    ; queda de barreira na faixa da direita
        ld de,480
        add hl,de
        bit 7,h
        ret nz          ; vai pela esquerda: passou
        ld a,28
        call pancada
        ld de,8*256
        call hurt
        xor a
        ld (v+2),a
        ld hl,-780      ; para e sai ja ao lado dela
        ld (latx),hl
        ret
.entra: dec c
        jr nz,.lama
        ld a,(v+2)
        cp 42
        ret c
        ld de,8*256
        call hurt
        ld a,16
        ld (shake),a
        ld a,28
        jp saymsg
.lama:  ld a,(v+2)
        cp 46
        jr c,.l2
        ld de,5*256
        call hurt
        ld a,12
        ld (shake),a
.l2:    ld a,3
        ld b,20
        call sfx
        ld a,29
        jp saymsg
; dentro do tunel? (trecho 1, ou os 10 primeiros quadros dos trechos 2 em diante)
tunchk: ld a,(curmod)
        ld e,a
        ld d,0
        ld hl,TLEFT
        add hl,de
        ld c,1
        ld a,(frleft)
        cp (hl)
        jr c,.s
        ld c,0
        ld a,e
        cp 2
        jr c,.s
        ld a,(frtun)
        or a
        jr z,.s
        dec a
        ld (frtun),a
        ld c,1
.s:     ld a,(intun)
        cp c
        ret z
        ld a,c
        ld (intun),a
        jp setpal
; aparece na frente, na faixa da esquerda: a = tipo
nafrente:
        ld ix,tr+12
        ld (ix+0),a
        ld b,18
        cp 3
        jr z,.o
        ld b,26
.o:     ld a,(v+2)
        add a,b
        ld (ix+1),a
        ld (ix+4),1
        ld (ix+2),0
        ld (ix+3),10
        ld (ix+6),255
        ld (ix+7),255
        ld a,2
        ld b,50
        jp sfx
; quem vem atras (uma vez por tique)
atras:  ld a,(rrt)      ; carreta que ficou para tras
        or a
        jr z,.l
        ld hl,(rrd)
        ld de,24
        add hl,de
        ld (rrd),hl
        ld a,h
        cp 75
        jr c,.l
        xor a
        ld (rrt),a
.l:     ; voce esta na faixa do meio?
        ld hl,(latx)
        ld de,937
        add hl,de
        bit 7,h
        call nz,neghl
        ld de,-440
        add hl,de
        ld a,h
        rlca
        sbc a,a         ; ff = esta
        ld c,a
        ld a,(prevl)
        ld b,a
        ld a,c
        ld (prevl),a
        ld a,(rlt)
        or a
        ret z
        ld e,a
        ld a,(ZONAS)    ; no trecho da barreira quem vem atras espera
        cp 3
        jr nz,.lv
        ld a,(curmod)
        cp 3
        jr nz,.lv
        ld a,40
        ld (rld+1),a
        ret
.lv:    ld a,e
        ld hl,(rld)
        inc c
        jr z,.dentro
        ; caminho livre: aproxima
        ld de,-38
        cp 3
        jr nz,.a
        ld de,-29
.a:     add hl,de
        ld a,h
        cp 10
        jr nc,.g
        ld a,(tr+12)    ; a faixa da esquerda ainda esta ocupada
        or a
        ret nz
.g:     ld (rld),hl
        ld a,h
        cp 10
        ret nc
        ld a,(rlt)
        ld b,a
        xor a
        ld (rlt),a
        ld a,b
        jp nafrente
.dentro:
        ld a,h
        cp 24
        jr nc,.fila
        inc b
        ret z           ; ja estava na frente dele: ele segura
        ; mudou de faixa em cima dele: batida de lado
        ld a,1
        ld (hitcd),a
        ld a,27
        call pancada
        ld hl,-450
        ld (latx),hl
        ld hl,26*256
        ld (rld),hl
        ret
.fila:  cp 26
        jr c,.buz
        ld de,-29
        add hl,de
        ld (rld),hl
        ret
.buz:   ld hl,honk      ; colado atras, buzinando
        inc (hl)
        ld a,(hl)
        cp 110
        ret c
        ld (hl),0
        ld a,(msgt)
        or a
        ld a,22
        call z,saymsg
        ld a,5
        ld b,26
        jp sfx
; evento a no inicio do trecho
event:  or a
        ret z
        dec a
        jp z,.slow
        dec a
        jp z,.radar
        dec a
        jp z,.jac
        cp 3
        jp z,.queb
        cp 4
        jp z,.acid
        ld b,a          ; 1 = carro, 2 = Meteoro: vem de tras
        cp 2
        jr nz,.tra
        ld a,(FLAGS)    ; em mao dupla: caminhao de frente
        rrca
        jr nc,.tra
        ld ix,tr+12
        ld a,(ix+0)
        or a
        ret nz
        ld (ix+0),3
        ld (ix+2),a
        ld (ix+3),120
        ld (ix+4),1
        ld (ix+6),255
        ld (ix+7),255
        ld a,5
        ld b,16
        jp sfx
.tra:   ld a,b
        inc a
        ld (rlt),a
        ld hl,75*256
        ld (rld),hl
        ret
.acid:  call .queb      ; carro batido e, antes dele, a fila quase parada
        ld (ix+3),105
        call .slow
        ld (ix+1),11
        ld (ix+3),62
        ld (ix+5),3
        ret
.queb:  ld ix,tr+12
        ld (ix+0),2
        ld (ix+1),0
        ld (ix+2),0
        ld (ix+3),95
        ld (ix+4),2
        ld (ix+6),255
        ld (ix+7),255
        ret
.slow:  ld ix,tr
        ld (ix+0),1
        ld (ix+1),33
        ld (ix+2),0
        ld (ix+3),75
        ld (ix+4),0
        ld (ix+5),6
        ld (ix+6),255
        ld (ix+7),255
        ret
.radar: ld a,(FLAGS)
        and 2
        jr z,.ra
        ld a,(v+2)      ; boi na pista
        cp 46
        ld a,17
        jp c,saymsg
        ld de,9*256
        call hurt
        ld a,20
        ld (shake),a
        ld a,3
        ld b,26
        call sfx
        ld a,10
        jp saymsg
.ra:    ld a,(v+2)
        cp 63
        jr nc,.mul
        ld a,(tempo)    ; a noite, farol apagado tambem da multa
        cp 2
        jr z,.nn
        cp 5
.nn:    ld a,17
        jp nz,saymsg
        ld a,(farol)
        or a
        ld a,17
        jp nz,saymsg
.mul:   ld hl,fines
        inc (hl)
        ld a,10
        jp saymsg
.jac:   ld a,(v+2)
        cp 46
        ret c
        ld de,7*256
        call hurt
        ld a,3
        ld b,20
        call sfx
        ld a,11
        jp saymsg
; ---------------------------------------------------------------- rota
; carry = chegando a um pedagio (ou balsa)
perto:  ld a,(curmod)
        cp 5
        jr nz,.n
        ld hl,(rtptr)
        ld a,(hl)
        inc a
        jr z,.n         ; e o fim da viagem
        ld a,(frleft)
        cp 45
        ret
.n:     or a
        ret
; fim do trecho 5 no meio da rota: para, cobra e segue do outro lado
pedagio:
        ld hl,(rtptr)
        ld a,(hl)
        inc a
        ret z
        ld hl,TPED1
        xor a
        call puts
        ld a,(v+2)
        cp 32
        ld hl,TPED2
        jr c,.ok
        ld a,(FLAGS)
        and 8
        jr nz,.ba
        ld hl,fines     ; furou a fila do pedagio
        inc (hl)
        jr .mu
.ba:    ld de,10*256    ; freou em cima da balsa
        call hurt
        ld a,24
        ld (shake),a
        ld a,3
        ld b,30
        call sfx
.mu:    ld hl,TPED3
.ok:    ld a,1
        call puts
        ld hl,TPED4
        ld a,2
        call puts
        xor a
        ld (v),a
        ld (v+1),a
        ld (v+2),a
        ld (thr),a
        ld (brk),a
        ld (msgt),a
        ld (offr),a
        ld (tr),a
        ld (tr+12),a
        ld (rlt),a
        ld (rrt),a
        ld (zon),a
        ld a,45
        ld (rpm),a
        ld a,1
        ld (gear),a
        ld (ped),a
        call sprites
        call sendspr
        ld a,1
        ld (flipreq),a
        call needup
.l:     call espvb
        call input
        call sound
        ld a,(kaux)
        and 8
        jp nz,MENU
        ld a,(kedge)
        and 10h
        jr nz,.pg
        ld a,(kauxe)
        and 1
        jr z,.l
.pg:    xor a
        ld (ped),a
        ld (kauxe),a
        ld hl,(pago)
        ld de,(TAXA)
        add hl,de
        ld (pago),hl
        ld a,22h        ; escurece, atravessa e aparece na estrada
        ld c,1
        call wreg
        ld b,45
.e:     push bc
        call espvb
        call sound
        pop bc
        djnz .e
        ld a,3
        ld (apag),a
        ld (textd),a
        ld hl,0
        ld (latx),hl
        xor a
        ld (steer),a
        ld a,35
        ld (pan),a
        ret
nextmod:
        ld a,(mode)
        dec a
        jr nz,.q
        ld a,(curmod)
        cp 5
        call z,pedagio
.q:     ld a,(rtrep)
        or a
        jr nz,.rp
        ld hl,(rtptr)
        ld a,(hl)
        cp 255
        jr z,.fim
        bit 7,a         ; 80h+n: n voltas de tunel sem nada
        jr z,.um
        and 7Fh
        inc hl
        ld (rtptr),hl
.rp:    dec a
        ld (rtrep),a
        ld bc,0
        ld a,1
        jr .ab
.um:
        inc hl
        ld b,(hl)
        inc hl
        ld c,(hl)
        inc hl
        ld (rtptr),hl
.ab:    push bc
        push af
        call opnmod
        pop af
        ld (curmod),a
        push af
        ld a,14
        ld (frtun),a
        pop af
        pop bc
        push bc
        ld a,b
        or a
        call nz,saymsg
        pop bc
        ld a,(mode)
        dec a
        ret nz
        ld a,c
        jp event
.fim:   ld a,(mode)
        or a
        jr nz,.f1
        ld hl,(RTP)     ; abertura: repete a viagem
        ld (rtptr),hl
        jr nextmod
.f1:    dec a
        ret nz
        ld a,2
        ld (mode),a
        jp FINISH
