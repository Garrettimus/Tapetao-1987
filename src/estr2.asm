; bloco da estrada 2: Transamazonica (mesmos enderecos em todas; vai no comeco do ESTRADA.DAT)
ESTR    db 2
FLAGS   db 15           ; 1 mao dupla, 2 terra, 4 corredor de mata, 8 parada estraga a carga
KMI     db 61
LIME    dw 1500         ; limite a esquerda (1/256 m) e onde para depois da batida
LIMER   dw -1380
RTOTV   dw RTOT
RTP     dw ROUTE
MICC    db 4,43h         ; microfone do PX e brilho
TLEFT   INCLUDE "../e2/gen/tleft.inc"
ZONAS   db 2,56,34,1, 3,42,20,2, 255
MODT    INCLUDE "../e2/gen/modt.inc"
TABT    INCLUDE "../e2/gen/tabt.inc"
        IFDEF DISCO
SEGS    INCLUDE "../e2/gen/segd.inc"
        ELSE
SEGS    INCLUDE "../e2/gen/segr.inc"
        ENDIF
        ds SEGS+27-$
        IFDEF DISCO
INIB    INCLUDE "../e2/gen/inid.inc"
        ELSE
INIB    INCLUDE "../e2/gen/inir.inc"
        ENDIF
PALS    INCBIN "../e2/gen/pal.bin"
PALD    equ PALS+256
FPAL:
        db 0,1,0,1,16,2,17,1,32,1,49,2,51,3,16,0
        db 0,1,17,2,33,3,17,1,49,2,65,3,85,5,32,1
        db 0,2,17,3,49,4,34,2,65,3,82,4,102,6,48,1
TAXA    dw 250
TPED1   db "BALSA: CZ$ 250   "
TPED2   db "SOBE DEVAGAR, QSL"
TPED3   db "FREIA, MURI&OCA!!"
TFRE1   db "FRETE: CACAU     "
TFRE2   db "FRETE OURO L\\Q.  "
        ; avisos: 2 linhas de 17
        ;   # = A til  & = C cedilha  * = E circ  ; = A agudo  @ = O agudo  [ = E agudo  \ = I agudo  ] = U agudo  ^ = O til
MSGS:
        db "QAP NO 19, QRA?  ","T; NA TRANSAMAZ! "  ;1
        db "CAMINH#O DE TORA ","NA FRENTE, QSL?  "  ;2
        db "PONTE DE MADEIRA!","PASSA DEVAGAR.   "  ;3
        db "T; SECO, COLEGA: ","S@ POEIRA, QSL?  "  ;4
        db "TEM ATOLEIRO A\\  ","NA FRENTE, QRA!  "  ;5
        db "BURACO NA PISTA! ","VAI NA MANHA, QSL"  ;6
        db "CH; DE URUBU L;  ","NA BALSA, T; QAP?"  ;7
        db "OLHA QUEM VEM:   ","SEGURA A DIREITA!"  ;8
        db "CHEGOU NA BALSA! ","CHAPA ESPERA. 73!"  ;9
        db "QUASE PEGA O BOI!","A CARGA SENTIU..."  ;10
        db "CAIU NO BURACO!  ","A CARGA SENTIU..."  ;11
        db "BATEU! OLHA A    ","PISTA, MURI&OCA! "  ;12
        db "FREIO FERVENDO!  ","REDUZA A MARCHA! "  ;13
        db "MOTOR GRITANDO!  ","SUBA UMA MARCHA! "  ;14
        db "ARRANHOU! R;PIDO ","DEMAIS P/ REDUZIR"  ;15
        db "CARGA ESCORREGOU!","CURVA MAIS LENTA "  ;16
        db "O BOI SAIU DA    ","PISTA. PODE IR!  "  ;17
        db "CHUVA NA MATA!   ","LIMPADOR: TECLA V"  ;18
        db "T; ESCURO, QRA!  ","LIGA O FAROL: L  "  ;19
        db "CARRO QUEBRADO NA","PISTA! DESVIA A\\!"  ;20
        db "CAMINH#O ATOLADO!","FILA NA FRENTE..."  ;21
        db "SAI DA ESQUERDA, ","DEIXA EU PASSAR! "  ;22
        db "FOI PRO MATO! A  ","CARGA SENTIU, QRA"  ;23
        db "FOI NO BARRANCO! ","VOLTA P/ DIREITA!"  ;24
        db "VOLANTE NO MEIO! ","CENTRAR: TECLA M "  ;25
        db "BATEU DE FRENTE! ","CONTRAM#O, QRA!! "  ;26
        db "FECHOU O COLEGA! ","OLHA O RETROVISOR"  ;27
        db "A PONTE TREMEU!  ","MAIS DEVAGAR, QRA"  ;28
        db "ATOLEIRO! 2A E P[","EMBAIXO, COLEGA! "  ;29
        db "BOI NA PISTA!    ","FREIA, MURI&OCA! "  ;30
        db "BALSA NA FRENTE! ","VAI FREANDO, QSL?"  ;31
ROUTE   db 0,1,0, 129, 1,0,4, 1,3,0, 129, 2,0,0, 129, 1,2,0, 129
        db 4,0,1, 1,8,5, 131, 1,5,0, 129, 3,0,0, 129, 1,0,4, 1,30,0
        db 129, 4,0,2, 129, 1,2,0, 129, 1,3,0, 129, 2,0,1, 1,8,5
        db 130, 1,6,0, 129, 4,0,3, 129, 1,0,4, 129, 1,21,0, 129
        db 2,0,7, 130, 1,8,5, 129, 1,31,0, 129, 5,0,5, 0,4,0, 130
        db 1,5,0, 129, 3,0,0, 129, 1,8,5, 130, 1,30,0, 129, 4,0,2
        db 129, 1,2,0, 130, 4,0,1, 129, 1,8,5, 130, 1,3,0, 129
        db 2,0,4, 129, 1,20,0, 129, 4,0,6, 130, 1,6,0, 129, 4,0,3
        db 129, 1,2,0, 129, 1,8,5, 1,5,0, 129, 3,0,1, 130, 1,8,5
        db 129, 1,3,0, 129, 2,0,4, 130, 1,30,0, 129, 4,0,2, 129
        db 1,7,0, 129, 1,8,5, 129, 1,9,0, 129, 5,0,5, 255
