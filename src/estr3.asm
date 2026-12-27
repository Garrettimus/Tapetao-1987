; bloco da estrada 3: Rio-Santos (mesmos enderecos em todas; vai no comeco do ESTRADA.DAT)
ESTR    db 3
FLAGS   db 13           ; 1 mao dupla, 2 terra, 4 corredor de mata, 8 parada estraga a carga
KMI     db 20
LIME    dw 1500         ; limite a esquerda (1/256 m) e onde para depois da batida
LIMER   dw -1380
RTOTV   dw RTOT
RTP     dw ROUTE
MICC    db 5,42h         ; microfone do PX e brilho
TLEFT   INCLUDE "../e3/gen/tleft.inc"
ZONAS   db 3,46,37,3, 255,0,0,0,255
MODT    INCLUDE "../e3/gen/modt.inc"
TABT    INCLUDE "../e3/gen/tabt.inc"
        IFDEF DISCO
SEGS    INCLUDE "../e3/gen/segd.inc"
        ELSE
SEGS    INCLUDE "../e3/gen/segr.inc"
        ENDIF
        ds SEGS+27-$
        IFDEF DISCO
INIB    INCLUDE "../e3/gen/inid.inc"
        ELSE
INIB    INCLUDE "../e3/gen/inir.inc"
        ENDIF
PALS    INCBIN "../e3/gen/pal.bin"
PALD    equ PALS+256
FPAL:
        db 0,1,0,1,16,2,17,1,34,2,50,3,51,3,32,1
        db 0,1,17,2,33,3,17,1,51,3,83,4,85,5,49,1
        db 0,2,17,3,49,4,34,2,68,4,100,5,102,6,65,2
TAXA    dw 200
TPED1   db "POSTO: CZ$ 200   "
TPED2   db "ENCHE O TANQUE 73"
TPED3   db "FREIA, MURI&OCA!!"
TFRE1   db "FRETE: PEIXE     "
TFRE2   db "FRETE OURO L\\Q.  "
        ; avisos: 2 linhas de 17
        ;   # = A til  & = C cedilha  * = E circ  ; = A agudo  @ = O agudo  [ = E agudo  \ = I agudo  ] = U agudo  ^ = O til
MSGS:
        db "QAP NO 19, QRA?  ","T; NA RIO-SANTOS!"  ;1
        db "TEM RODA PRESA NA","PISTA, QSL?      "  ;2
        db "DIA DE PRAIA, QRA","E EU NA BOLEIA..."  ;3
        db "T; LIMPO, COLEGA:","ISSO [ TAPET#O!  "  ;4
        db "CAIU BARREIRA!   ","VAI P/ ESQUERDA! "  ;5
        db "BURACO NA PISTA! ","VAI NA MANHA, QSL"  ;6
        db "CH; DE URUBU L;  ","NO POSTO, T; QAP?"  ;7
        db "OLHA QUEM VEM:   ","SEGURA A DIREITA!"  ;8
        db "CHEGOU NO POSTO! ","CHAPA ESPERA. 73!"  ;9
        db "MULTA DO BOTINA  ","PRETA! -CZ$ 800  "  ;10
        db "CAIU NO BURACO!  ","A CARGA SENTIU..."  ;11
        db "BATEU! OLHA A    ","PISTA, MURI&OCA! "  ;12
        db "FREIO FERVENDO!  ","REDUZA A MARCHA! "  ;13
        db "MOTOR GRITANDO!  ","SUBA UMA MARCHA! "  ;14
        db "ARRANHOU! R;PIDO ","DEMAIS P/ REDUZIR"  ;15
        db "CARGA ESCORREGOU!","CURVA MAIS LENTA "  ;16
        db "LIMPO! BOTINA    ","PRETA S@ ACENOU. "  ;17
        db "CHUVA NA SERRA!  ","LIMPADOR: TECLA V"  ;18
        db "T; ESCURO, QRA!  ","LIGA O FAROL: L  "  ;19
        db "CARRO QUEBRADO NA","PISTA! DESVIA A\\!"  ;20
        db "ACIDENTE _ FRENTE","BOTINA BRANCA L;!"  ;21
        db "SAI DA ESQUERDA, ","DEIXA EU PASSAR! "  ;22
        db "RASPOU NA PEDRA! ","CARGA SENTIU, QRA"  ;23
        db "NA DEFENSA! QUASE","CAI NO MAR, QRA! "  ;24
        db "VOLANTE NO MEIO! ","CENTRAR: TECLA M "  ;25
        db "BATEU DE FRENTE! ","CONTRAM#O, QRA!! "  ;26
        db "FECHOU O COLEGA! ","OLHA O RETROVISOR"  ;27
        db "BATEU NA BARREIRA","ERA P/ ESQUERDA!!"  ;28
        db "POSTO NA FRENTE! ","VAI FREANDO, QSL?"  ;29
        db "BOTINA PRETA COM ","RADAR NA CURVA!  "  ;30
ROUTE   db 0,1,0, 129, 1,0,4, 1,3,0, 129, 2,0,4, 129, 1,2,0, 129
        db 4,0,1, 1,8,5, 130, 1,5,0, 129, 3,0,0, 129, 1,20,0, 129
        db 2,0,6, 129, 1,0,4, 129, 1,6,0, 129, 4,0,3, 1,8,5, 130
        db 1,29,0, 129, 5,0,0, 0,4,0, 130, 1,2,0, 129, 2,0,1, 1,8,5
        db 131, 1,5,0, 129, 3,0,0, 129, 1,0,4, 1,30,0, 129, 4,0,2
        db 130, 1,21,0, 129, 2,0,7, 130, 1,8,5, 129, 1,5,0, 129
        db 3,0,0, 129, 1,2,0, 129, 4,0,1, 129, 1,8,5, 130, 1,30,0
        db 129, 2,0,2, 129, 1,0,4, 129, 1,5,0, 129, 3,0,0, 130
        db 1,7,0, 129, 1,8,5, 129, 1,9,0, 129, 5,0,0, 255
