LIST P=16F887
    INCLUDE <p16f887.inc>

    ; ========================================= BITS DE CONFIGURACIÓN =========================================
    __CONFIG _CONFIG1, _FOSC_HS & _WDTE_OFF & _PWRTE_OFF & _MCLRE_ON & _CP_OFF & _CPD_OFF & _BOREN_OFF & _IESO_OFF & _FCMEN_OFF & _LVP_OFF
    __CONFIG _CONFIG2, _BOR4V_BOR21V & _WRT_OFF

    ORG 0x0000
    GOTO INICIO

    ORG 0x0005    ; Vector de interrupción

; ========================================= DEFINICIÓN DE VARIABLES =========================================
    CBLOCK 0x20
        CONTADOR     ; Patrón actual para efecto Running Light
        DELAY1    ; Contadores para retardos
        DELAY2
        DELAY3
    ENDC

; ============================ PROGRAMA PRINCIPAL ============================
INICIO:
    ; --- Configuración de puertos ---
    BANKSEL ANSEL
    CLRF    ANSEL       ; todos digitales
    CLRF    ANSELH

    BANKSEL TRISA
    BCF     TRISA,0     ; RA0 como salida
    ; resto de RAx quedan como entradas/salidas por defecto

    BANKSEL TRISB
    CLRF    TRISB       ; PORTB como salida (segmentos)

    BANKSEL PORTA
    BSF     PORTA,0     ; RA0 en alto (habilita display)

    BANKSEL PORTB
    CLRF    PORTB       ; inicializa PORTB

    CLRF    CONTADOR    ; empieza en 0

; ============================ BUCLE PRINCIPAL ============================
LOOP:
    MOVF    CONTADOR,W
    CALL    TABLA
    MOVWF   PORTB       ; manda valor a segmentos

    CALL    DELAY_1S    ; espera 1 segundo

    INCF    CONTADOR,F  ; incrementa contador
    MOVLW   0x0A
    SUBWF   CONTADOR,W  ; compara con 10
    BTFSS   STATUS,Z
    GOTO    LOOP

    CLRF    CONTADOR    ; reinicia en 0
    GOTO    LOOP

; ============================ TABLA PARA CATODO COMUN ============================
TABLA:
    ADDWF   PCL,F
    RETLW   b'00111111' ; 0
    RETLW   b'00000110' ; 1
    RETLW   b'01011011' ; 2
    RETLW   b'01001111' ; 3
    RETLW   b'01100110' ; 4
    RETLW   b'01101101' ; 5
    RETLW   b'01111101' ; 6
    RETLW   b'00000111' ; 7
    RETLW   b'01111111' ; 8
    RETLW   b'01100111' ; 9

; ============================ DELAY ~1 segundo (a 4 MHz) ============================
DELAY_1S:
    MOVLW   d'4'
    MOVWF   DELAY3
DELAY_OUTER:
    MOVLW   .245
    MOVWF   DELAY2
DELAY_MIDDLE:
    MOVLW   0xFF
    MOVWF   DELAY1
DELAY_INNER:
     DECFSZ  DELAY1,F
    GOTO    DELAY_INNER
    DECFSZ  DELAY2,F
    GOTO    DELAY_MIDDLE
    DECFSZ  DELAY3,F
    GOTO    DELAY_OUTER
    RETURN

    END
    