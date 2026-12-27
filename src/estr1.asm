; bloco da estrada 1: Imigrantes (mesmos enderecos em todas; vai no comeco do ESTRADA.DAT)
ESTR    db 1
FLAGS   db 0            ; 1 mao dupla, 2 terra, 4 corredor de mata, 8 parada estraga a carga
KMI     db 36
LIME    dw 2200         ; limite a esquerda (1/256 m) e onde para depois da batida
LIMER   dw -2100
RTOTV   dw RTOT
RTP     dw ROUTE
MICC    db 5,42h         ; microfone do PX e brilho
TLEFT   db 10,255,4,4,8,0
ZONAS   db 255,0,0,0,255,0,0,0,255
MODT    INCLUDE "../gen/modt.inc"
TABT    INCLUDE "../gen/tabt.inc"
        IFDEF DISCO
SEGS    INCLUDE "../gen/segd.inc"
        ELSE
SEGS    INCLUDE "../gen/segr.inc"
        ENDIF
        ds SEGS+27-$
        IFDEF DISCO
INIB    INCLUDE "../gen/inid.inc"
        ELSE
INIB    INCLUDE "../gen/inir.inc"
        ENDIF
PALS    INCBIN "../gen/pal.bin"
PALD    equ PALS+256
FPAL:
        db 1,1,1,2,17,3,34,2,51,3,67,4,119,7,32,1
        db 1,2,17,3,33,4,50,3,67,4,84,5,119,7,48,1
        db 17,3,33,4,49,5,67,4,84,5,101,6,119,7,65,2
TAXA    dw 150
TPED1   db "PED;GIO: CZ$ 150 "
TPED2   db "BOA VIAGEM, 73!  "
TPED3   db "CORREU! MULTA 800"
TFRE1   db "FRETE: AREIA DOCE"
TFRE2   db "FRETE OURO L\\Q.  "
        ; avisos: 2 linhas de 17
        ;   # = A til  & = C cedilha  * = E circ  ; = A agudo  @ = O agudo  [ = E agudo  \ = I agudo  ] = U agudo  ^ = O til
MSGS:
        db "QAP NO 19, QRA?  ","BOA VIAGEM, 73!  "      ;1
        db "TEM RODA PRESA NA","PISTA, QSL?      "      ;2
        db "BOTINA PRETA COM ","RADAR NA SA\\DA!  "     ;3
        db "T; LIMPO, COLEGA:","ISSO [ TAPET#O!  "      ;4
        db "SEGURA NO FREIO  ","MOTOR, MURI&OCA! "      ;5
        db "JACAR[ NA PISTA! ","VAI NA MANHA, QSL"      ;6
        db "CH; DE URUBU L;  ","EMBAIXO, T; QAP? "      ;7
        db "L; VEM O METEORO,","40 JANELINHAS!   "      ;8
        db "CHEGOU NO QTH! O ","CHAPA ESPERA. 73!"      ;9
        db "MULTA DO BOTINA  ","PRETA! -CZ$ 800  "      ;10
        db "PEGOU O JACAR[!  ","A CARGA SENTIU...";11
        db "BATEU! OLHA A    ","PISTA, MURI&OCA! "      ;12
        db "FREIO FERVENDO!  ","REDUZA A MARCHA! "      ;13
        db "MOTOR GRITANDO!  ","SUBA UMA MARCHA! "      ;14
        db "ARRANHOU! R;PIDO ","DEMAIS P/ REDUZIR"      ;15
        db "CARGA ESCORREGOU!","CURVA MAIS LENTA "      ;16
        db "LIMPO! BOTINA    ","PRETA S@ ACENOU. "      ;17
        db "CHUVA NA SERRA!  ","LIMPADOR: TECLA V"      ;18
        db "T; ESCURO, QRA!  ","LIGA O FAROL: L  "      ;19
        db "CARRO QUEBRADO NA","PISTA! DESVIA A\\!"      ;20
        db "ACIDENTE _ FRENTE","BOTINA BRANCA L;!"      ;21
        db "SAI DA ESQUERDA, ","DEIXA EU PASSAR! "      ;22
        db "NO GUARD-RAIL! A ","CARGA SENTIU, QRA"      ;23
        db "BATEU NA MURETA! ","VOLTA P/ DIREITA!"      ;24
        db "VOLANTE NO MEIO! ","CENTRAR: TECLA M "      ;25
        db "PED;GIO NA FRENTE","VAI FREANDO, QSL?"      ;26
        db "FECHOU O COLEGA! ","OLHA O RETROVISOR"      ;27
ROUTE   db 0,1,0, 130, 1,5,0, 129, 2,0,4, 129, 1,2,0, 129, 3,0,1
        db 130, 1,20,0, 129, 4,0,6, 129, 1,3,0, 129, 2,0,2, 129
        db 1,8,0, 129, 4,0,5, 129, 1,26,0, 129, 5,0,0, 0,4,0, 130
        db 1,6,0, 129, 3,0,3, 130, 1,21,0, 129, 2,0,7, 130, 1,2,0
        db 129, 4,0,1, 129, 1,8,5, 129, 1,3,0, 129, 3,0,2, 130
        db 1,5,0, 129, 2,0,4, 130, 1,20,0, 129, 4,0,6, 130, 1,26,0
        db 129, 5,0,4, 0,7,0, 130, 1,2,0, 129, 4,0,1, 130, 1,6,0
        db 129, 2,0,3, 129, 1,8,0, 129, 3,0,5, 129, 1,3,0, 129
        db 4,0,2, 130, 1,21,0, 129, 2,0,7, 130, 1,9,0, 129, 5,0,4
        db 255
