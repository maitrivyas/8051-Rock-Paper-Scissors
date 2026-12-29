RS BIT P3.0
EN BIT P3.1

ORG 0000H
LJMP START

ORG 0030H
START:
        MOV SP,#60H
        MOV P1,#0FFH ; P1 as input (buttons)
        MOV TMOD,#01H ; Timer0 mode 1 (16-bit)
        MOV TL0,#00H
        MOV TH0,#00H
        SETB TR0                
        MOV R2,#0 ; scores = 0
        MOV R3,#0
        ACALL LCD_INIT

MAIN:
        ACALL SHOW_WELCOME
        ACALL DELAY_1S
        ACALL DELAY_1S           

WAIT_KEY:
        JNB P1.0,K_ROCK
        JNB P1.1,K_PAPER
        JNB P1.2,K_SCIS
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
        DIV AB ;remainder (0,1,2) is in B
        MOV R1,B

        ACALL DELAY_20MS ; debounce
WAIT_REL:
        MOV A,P1
        ANL A,#07H
        XRL A,#07H ; becomes 0 when all 3 buttons released
        JNZ WAIT_REL
        ACALL DELAY_20MS


        ACALL SHOW_CHOICES
        ACALL DELAY_1S
        ACALL DELAY_1S
        ACALL DELAY_1S         

; diff = player - computer
; 0 = draw
; 1 or -2  = player wins  
; else = computer wins

        MOV A,R0
        CLR C
        SUBB A,R1
        JZ IS_DRAW
        CJNE A,#01H,CHK2
        SJMP PLAYER_WIN
CHK2:
        CJNE A,#0FEH,COMP_WIN   ;0FEH = -2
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
        MOV A,#01H  ;clear
        ACALL LCD_CMD
        MOV A,#80H  ; line 1
        ACALL LCD_CMD
        ACALL PRINT ; result message (DPTR already set)
        MOV A,#0C0H  ; line 2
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
        ACALL DELAY_1S
        ACALL DELAY_1S
        ACALL DELAY_1S
        ACALL DELAY_1S         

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
        ACALL DELAY_1S
        ACALL DELAY_1S
        ACALL DELAY_1S
        LJMP THANKS

CPU_WON:
        MOV A,#01H
        ACALL LCD_CMD
        MOV A,#80H
        ACALL LCD_CMD
        MOV DPTR,#STR_CPUWON
        ACALL PRINT
        ACALL DELAY_1S
        ACALL DELAY_1S
        ACALL DELAY_1S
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
        ACALL DELAY_1S
        ACALL DELAY_1S
        ACALL DELAY_1S

        MOV R2,#0  ; reset scores for a fresh game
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


LCD_INIT:
        ACALL DELAY_20MS       
        ACALL DELAY_20MS
        MOV A,#38H             
        ACALL LCD_CMD
        MOV A,#0CH            
        ACALL LCD_CMD
        MOV A,#06H              
        ACALL LCD_CMD
        MOV A,#01H
        ACALL LCD_CMD
        RET

LCD_CMD:                        
        MOV P2,A
        CLR RS
        SETB EN
        NOP
        CLR EN
        ACALL DELAY_2MS
        RET

LCD_DATA:                       
        MOV P2,A
        SETB RS
        SETB EN
        NOP
        CLR EN
        ACALL DELAY_2MS
        RET


DELAY_2MS:                     
        MOV R7,#4
D2A:    MOV R6,#250
D2B:    DJNZ R6,D2B
        DJNZ R7,D2A
        RET

DELAY_20MS:                    
        MOV R5,#10
D20:    ACALL DELAY_2MS
        DJNZ R5,D20
        RET

DELAY_1S:                      
        MOV R4,#50
D1S:    ACALL DELAY_20MS
        DJNZ R4,D1S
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