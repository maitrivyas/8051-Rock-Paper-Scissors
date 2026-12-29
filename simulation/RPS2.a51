RS BIT P1.3
EN BIT P1.2

ORG 0000H
LJMP START

ORG 0030H
START:
        MOV SP,#60H
        MOV P2,#0FFH ; P2 as input (buttons)
        MOV TMOD,#01H ; Timer0 mode 1 (16-bit)
        MOV TL0,#00H
        MOV TH0,#00H
        SETB TR0
        MOV R2,#0 ; scores = 0
        MOV R3,#0
        ACALL LCD_INIT

MAIN:
        ACALL SHOW_WELCOME

WAIT_KEY:
        JNB P2.0,K_ROCK
        JNB P2.1,K_PAPER
        JNB P2.2,K_SCIS
        SJMP WAIT_KEY

K_ROCK: MOV R0,#0
        SJMP GOT_KEY
K_PAPER:MOV R0,#1
        SJMP GOT_KEY
K_SCIS: MOV R0,#2

GOT_KEY:
        MOV A,TL0
        ADD A,TH0
        MOV B,#3
        DIV AB ; remainder (0,1,2) is in B
        MOV R1,B

WAIT_REL:
        MOV A,P2
        ANL A,#07H
        XRL A,#07H
        JNZ WAIT_REL

        ACALL SHOW_CHOICES
        ACALL DELAY_500MS

; diff = player - computer
; 0 = draw
; 1 or -2 = player wins
; else = computer wins

        MOV A,R0
        CLR C
        SUBB A,R1
        JZ IS_DRAW
        CJNE A,#01H,CHK2
        SJMP PLAYER_WIN

CHK2:
        CJNE A,#0FEH,COMP_WIN

PLAYER_WIN:
        INC R2
        MOV DPTR,#STR_WIN
        SJMP SHOW_RESULT

COMP_WIN:
        INC R3
        MOV DPTR,#STR_LOSE
        SJMP SHOW_RESULT

IS_DRAW:
        MOV DPTR,#STR_DRAW

SHOW_RESULT:
        MOV A,#01H
        ACALL LCD_CMD
        MOV A,#80H
        ACALL LCD_CMD
        ACALL PRINT

        MOV A,#0C0H
        ACALL LCD_CMD
        MOV DPTR,#STR_S1
        ACALL PRINT
        MOV A,R2
        ADD A,#'0'
        ACALL LCD_DATA

        MOV DPTR,#STR_S2
        ACALL PRINT
        MOV A,R3
        ADD A,#'0'
        ACALL LCD_DATA

        ACALL DELAY_500MS

        CJNE R2,#3,CHK_CPU_WIN
        LJMP YOU_WON

CHK_CPU_WIN:
        CJNE R3,#3,CONTINUE_GAME
        LJMP CPU_WON

CONTINUE_GAME:
        LJMP MAIN

YOU_WON:
        MOV A,#01H
        ACALL LCD_CMD
        MOV A,#80H
        ACALL LCD_CMD
        MOV DPTR,#STR_YOUWON
        ACALL PRINT
        ACALL DELAY_500MS
        LJMP THANKS

CPU_WON:
        MOV A,#01H
        ACALL LCD_CMD
        MOV A,#80H
        ACALL LCD_CMD
        MOV DPTR,#STR_CPUWON
        ACALL PRINT
        ACALL DELAY_500MS
        LJMP THANKS

THANKS:
        MOV A,#01H
        ACALL LCD_CMD
        MOV A,#80H
        ACALL LCD_CMD
        MOV DPTR,#STR_THANKS1
        ACALL PRINT
        MOV A,#0C0H
        ACALL LCD_CMD
        MOV DPTR,#STR_THANKS2
        ACALL PRINT
        ACALL DELAY_500MS
        MOV R2,#0 ; reset scores
        MOV R3,#0
        LJMP MAIN

SHOW_WELCOME:
        MOV A,#01H
        ACALL LCD_CMD
        MOV A,#80H
        ACALL LCD_CMD
        MOV DPTR,#STR_WEL1
        ACALL PRINT
        MOV A,#0C0H
        ACALL LCD_CMD
        MOV DPTR,#STR_WEL2
        ACALL PRINT
        RET

SHOW_CHOICES:
        MOV A,#01H
        ACALL LCD_CMD
        MOV A,#80H
        ACALL LCD_CMD
        MOV DPTR,#STR_YOU
        ACALL PRINT
        MOV A,R0
        ACALL PRINT_NAME

        MOV A,#0C0H
        ACALL LCD_CMD
        MOV DPTR,#STR_CPU
        ACALL PRINT
        MOV A,R1
        ACALL PRINT_NAME
        RET

PRINT:
        CLR A
        MOVC A,@A+DPTR
        JZ PR_END
        ACALL LCD_DATA
        INC DPTR
        SJMP PRINT

PR_END: RET

PRINT_NAME:
        MOV B,#8
        MUL AB
        MOV R5,A
        MOV R4,#8
        MOV DPTR,#NAMES

PN_LOOP:
        MOV A,R5
        MOVC A,@A+DPTR
        ACALL LCD_DATA
        INC R5
        DJNZ R4,PN_LOOP
        RET

; LCD INITIALIZATION (EdSim51)

LCD_INIT:
        ACALL DELAY_20MS
        CLR RS

        ; First function set: 0010
        CLR P1.7
        CLR P1.6
        SETB P1.5
        CLR P1.4

        SETB EN
        CLR EN
        ACALL DELAY_5MS

        ; Repeat high nibble: 0010
        SETB EN
        CLR EN

        ; Low nibble: 1000
        SETB P1.7
        CLR P1.6
        CLR P1.5
        CLR P1.4

        SETB EN
        CLR EN
        ACALL DELAY_5MS

        MOV A,#28H ; 4-bit mode, 2 lines
        ACALL LCD_CMD
        MOV A,#0CH ; display ON
        ACALL LCD_CMD
        MOV A,#06H ; entry mode
        ACALL LCD_CMD
        MOV A,#01H ; clear display
        ACALL LCD_CMD
        RET

; LCD COMMAND AND DATA

LCD_CMD:
        CLR RS
        SJMP LCD_SEND

LCD_DATA:
        SETB RS

LCD_SEND:
        ACALL LCD_NIBBLE ; high nibble
        SWAP A
        ACALL LCD_NIBBLE ; low nibble
        SWAP A
        ACALL DELAY_2MS
        RET

; Send upper four bits of accumulator

LCD_NIBBLE:
        MOV C,ACC.7
        MOV P1.7,C
        MOV C,ACC.6
        MOV P1.6,C
        MOV C,ACC.5
        MOV P1.5,C
        MOV C,ACC.4
        MOV P1.4,C

        SETB EN
        CLR EN
        RET

; DELAY ROUTINES

DELAY_2MS:
        MOV R7,#4
D2A:    MOV R6,#250
D2B:    DJNZ R6,D2B
        DJNZ R7,D2A
        RET

DELAY_5MS:
        MOV R5,#3
D5:     ACALL DELAY_2MS
        DJNZ R5,D5
        RET

DELAY_20MS:
        MOV R5,#10
D20:    ACALL DELAY_2MS
        DJNZ R5,D20
        RET

DELAY_500MS:
        MOV R4,#25
D500:    ACALL DELAY_20MS
        DJNZ R4,D500
        RET

; DATA TABLES

NAMES:  DB 'ROCK    '
        DB 'PAPER   '
        DB 'SCISSORS'

STR_WEL1:   DB '  8051 RPS GAME ',0
STR_WEL2:   DB 'PRESS R / P / S',0
STR_YOU:    DB 'YOU:',0
STR_CPU:    DB 'CPU:',0
STR_WIN:    DB '   YOU WIN!    ',0
STR_LOSE:   DB '   YOU LOSE!   ',0
STR_DRAW:   DB '     DRAW!     ',0
STR_S1:     DB 'SCORE Y:',0
STR_S2:     DB '  C:',0
STR_YOUWON: DB '   YOU WON!    ',0
STR_CPUWON: DB '   CPU WON!    ',0
STR_THANKS1:DB '  THANKS FOR',0
STR_THANKS2:DB '   PLAYING!',0

        END