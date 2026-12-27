NEEDOF  INCBIN "../gen/needofs.bin"
WIPOF   INCBIN "../gen/wipof.bin"
FLIN    db 56,67,80,100
DESL    INCLUDE "../gen/desl.inc"
RDIST   INCLUDE "../gen/rd.inc"
TREM    db 02h,0E0h,0Eh,20h
VMETA   INCLUDE "../gen/vmeta.inc"
; forca, freio motor e relacao por marcha (0 = ponto morto)
DRIVE   dw 0,4600,3500,2500,1700,1150
EBRK    dw 0,3600,2300,1500,900,480
RATIO   db 0,149,75,43,28,19
RCP     db 51,32,21,14
DDEP    db 9,14,22,34,52
; curva de esterco enviada pelo Marcus: indice 0..64 -> 0..127
CURVA   db 0,0,0,1,1,1,2,3,3,4,5,6,7,8,9,11,12,13,15,16,18,20,21,23,25,27,29,31,33,36,38,40,43,45,48,50,53,56,59,62,65,68,71,74,77,81,84,88,91,95,99,102,106,110,114,118,122,124,125,126,127,127,127,127,127
FRP     db 160,185,210, 205,230,255
        db 185,210,235, 215,235,255
        db 175,200,225, 210,235,255
PRZ     dw 330,310,380,355,360,340
XTIME   db 35,0,-20
HNT:    db "X: ENGATE A 1A   "  ;0
        db "ACELERE: CIMA    "  ;1
        db "X: SUBA A MARCHA "  ;2
        db "Z: REDUZA MARCHA "  ;3
        db "C: FREIO MOTOR   "  ;4
        db "SOLTE O FREIO!   "  ;5
        db "L: LIGA O FAROL  "  ;6
        db "V: LIGA LIMPADOR "  ;7
        db "DESVIE: ESQUERDA!"  ;8
        db "FREIE! SETA BAIXO"  ;9
        db "CURVA _ DIREITA  "  ;10
        db "CURVA _ ESQUERDA "  ;11
        db "VOLTE P/ A PISTA!"  ;12
        db "DEVAGAR: LIMITE60"  ;13
        db "PASSE P/ ESQUERDA"  ;14
        db "VOLTE P/ DIREITA "  ;15
        db "ESPERE: OLHE ESP."  ;16
        db "VEM GENTE: ESPERE"  ;17
        db "PONTE: DEVAGAR 35"  ;18
        db "LAMA: 2A, ACELERE"  ;19
        db "BARREIRA: P/ ESQ."  ;20
TSTAT   db "KM00 M0 FM   0:00"
TCARG   db "000KM/H CARGA100%"
TPAU1   db "   PAUSA         "
TPAU2   db "P: SEGUE VIAGEM  "
TFIM1   db "ENTREGA FEITA! 73"
TPED4   db "ESPA&O PAGA E VAI"
TFIM4   db "ESPA&O: CONTINUAR"
TFIM2   db "CARGA000% MULTAS0"
TFIM3   db "RECEBEU CZ$ 00000"
TPERD   db " CARGA PERDIDA!  "
TPER2   db "O FRETE J; ERA..."
TPER3   db "ESPA&O: DE NOVO  "
        INCLUDE "../gen/musica.inc"
        INCLUDE "../gen/abtxt.inc"
