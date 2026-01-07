               AREA BlackjackMini, CODE, READONLY
                EXPORT __main

                ; GPIO + LCD Constants
EN              EQU 0x80
RS              EQU 0x20
RW              EQU 0x40

; ========== START OF MAIN PROGRAM ==========

__main          PROC
                BL LCDInit
                BL flashScreen
                BL oneSecDelay
                BL oneSecDelay

                ; ==== Initial hands ====
                BL dealInitialPlayer
                BL oneSecDelay
                BL dealInitialHouse
                BL oneSecDelay

playerTurn
                BL waitForButton
                CMP R0, #1
                BEQ playerHit
                CMP R0, #2
                BEQ houseTurn
                B playerTurn

playerHit
                BL drawPlayerCard
                B playerTurn

houseTurn
houseLoop
                BL waitForButton
                CMP R0, #1
                BEQ houseHit
                CMP R0, #2
                BEQ stay
                B houseLoop

houseHit
                BL drawHouseCard
                B houseLoop

stay
                B stay
                ENDP

; ========== Flash Welcome Screen ==========

flashScreen     FUNCTION
;                MOV R2, #0x07                 ; Clear and position
                PUSH {LR}
;                BL LCDCommand

                MOV R3, #'W'                  ; Write "WELCOME"
                BL LCDData
                MOV R3, #'E'
                BL LCDData
                MOV R3, #'L'
                BL LCDData
                MOV R3, #'C'
                BL LCDData
                MOV R3, #'O'
                BL LCDData
                MOV R3, #'M'
                BL LCDData
                MOV R3, #'E'
                BL LCDData

                MOV R2, #0xC7                 ; Second line
                BL LCDCommand

                MOV R3, #'T'                  ; Write "TO"
                BL LCDData
                MOV R3, #'O'
                BL LCDData

                BL oneSecDelay                ; Wait 1 sec

BL LCDInit
                ;MOV R2, #0x07                 ; Clear screen
                ;BL LCDCommand
MOV R3, #'*'                  
                BL LCDData
MOV R3, #'*'                  
                BL LCDData
MOV R3, #'*'                  
                BL LCDData
MOV R3, #' '                  
                BL LCDData
                MOV R3, #'M'                  ; Write "MINIJACK"
                BL LCDData
                MOV R3, #'I'
                BL LCDData
                MOV R3, #'N'
                BL LCDData
                MOV R3, #'I'
                BL LCDData
                MOV R3, #'J'
                BL LCDData
                MOV R3, #'A'
                BL LCDData
                MOV R3, #'C'
                BL LCDData
                MOV R3, #'K'
                BL LCDData
MOV R3, #' '                  
                BL LCDData
MOV R3, #'*'                  
                BL LCDData
MOV R3, #'*'                  
                BL LCDData
MOV R3, #'*'                  
                BL LCDData


                MOV R2, #0x07                 ; Clear display
                BL LCDCommand

                POP {LR}
                BX LR
                ENDP

; ========== INITIAL DEALS ==========

dealInitialPlayer FUNCTION
                MOV R4, #0x08
                MOV R2, #0x80
                BL LCDCommand
                MOV R3, #'P'
                BL LCDData
                MOV R3, #'L'
                BL LCDData
                MOV R3, #'A'
                BL LCDData
                MOV R3, #'Y'
                BL LCDData
                MOV R3, #'E'
                BL LCDData
                MOV R3, #'R'
                BL LCDData
                MOV R3, #':'
                BL LCDData

                BL drawPlayerCard
                BL drawPlayerCard
                BX LR
                ENDP

dealInitialHouse FUNCTION
                MOV R5, #0xC7
                MOV R2, #0xC0
                BL LCDCommand
                MOV R3, #'H'
                BL LCDData
                MOV R3, #'O'
                BL LCDData
                MOV R3, #'U'
                BL LCDData
                MOV R3, #'S'
                BL LCDData
                MOV R3, #'E'
                BL LCDData
                MOV R3, #':'
                BL LCDData

                BL drawHouseCard
                BX LR
                ENDP

; ========== DRAW CARDS TO LCD ==========

drawPlayerCard FUNCTION
    BL drawRandomCard          ; R0 = index (0–51)
    MOV R2, R4                 ; Cursor position
    BL LCDCommand              ; Set cursor
    LDR R1, =deck              ; R1 = base of string deck
    MOV R3, #0                 ; Offset counter

findCard
    CMP R0, #0
    BEQ foundCard
    LDRB R5, [R1, R3]          ; Read current byte
    ADD R3, R3, #1
    CMP R5, #0                 ; If null terminator
    BNE findCard
    SUB R0, R0, #1
    B findCard

foundCard
    ADD R1, R1, R3             ; R1 points to start of card string
printChar
    LDRB R3, [R1], #1
    CMP R3, #0
    BEQ doneCard
    BL LCDData
    B printChar

doneCard
    MOV R3, #' '
    BL LCDData
    ADD R4, R4, #3
    BX LR
    ENDP


drawHouseCard FUNCTION
    BL drawRandomCard
    MOV R2, R5
    BL LCDCommand
    LDR R1, =deck
    MOV R3, #0

findCardH
    CMP R0, #0
    BEQ foundCardH
    LDRB R6, [R1, R3]
    ADD R3, R3, #1
    CMP R6, #0
    BNE findCardH
    SUB R0, R0, #1
    B findCardH

foundCardH
    ADD R1, R1, R3
printCharH
    LDRB R3, [R1], #1
    CMP R3, #0
    BEQ doneCardH
    BL LCDData
    B printCharH

doneCardH
    MOV R3, #' '
    BL LCDData
    ADD R5, R5, #3
    BX LR
    ENDP


; ========== RANDOM CARD DRAW ==========

drawRandomCard FUNCTION
                PUSH {R1-R4, LR}
                LDR R1, =usedDeck
tryAnother
                BL deckPull
                LDRB R2, [R1, R0]
                CMP R2, #1
                BEQ tryAnother
                MOV R3, #1
                STRB R3, [R1, R0]
                POP {R1-R4, LR}
                BX LR
                ENDP

usedDeck        SPACE 52   ; All 0 initially

; ========== LFSR RANDOM INDEX ==========

genseed         DCD 0x12345678

deckPull        FUNCTION
                ADR R0, genseed
                LDR R1, [R0]
                TST R1, #1
                BEQ noXor
                EOR R1, R1, #0xB400
noXor
                LSR R1, R1, #1
                STR R1, [R0]
                MOV R2, #52
                UDIV R0, R1, R2
                BX LR
                ENDP

; ========== BUTTON POLLING ==========

waitForButton FUNCTION
                LDR R1, =0x40020010
waitLoop
                LDRB R2, [R1]
                AND R3, R2, #0x01
                CMP R3, #0x01
                MOVEQ R0, #1
                BEQ done
                AND R3, R2, #0x02
                CMP R3, #0x02
                MOVEQ R0, #2
                BEQ done
                BL delay
                B waitLoop
done
                BX LR
                ENDP

; ========== LCD INTERFACE FUNCTIONS ==========

LCDInit         FUNCTION
                LDR R0, =0x40023830
                MOV R1, #0x00000005
                STR R1, [R0]
                LDR R0, =0x40020000
                LDR R1, =0x40020800
                LDR R2, =0x28005550
                STR R2, [R0, #0x00]
                LDR R2, =0x00015555
                STR R2, [R1, #0x00]
                LDR R2, =0x0002000A
                STR R2, [R0, #0x0C]

                MOV R2, #0x38
                BL LCDCommand
                MOV R2, #0x0E
                BL LCDCommand
                MOV R2, #0x01
                BL LCDCommand
                MOV R2, #0x06
                BL LCDCommand
                BX LR
                ENDP

LCDCommand      FUNCTION
                LDR R0, =0x40020000
                LDR R1, =0x40020800
                STRB R2, [R1, #0x14]
                MOV R2, #0
                ORR R2, R2, #EN
                STRB R2, [R0, #0x14]
                BL delay
                MOV R2, #0
                STRB R2, [R0, #0x14]
                BX LR
                ENDP

LCDData         FUNCTION
                LDR R0, =0x40020000
                LDR R1, =0x40020800
                STRB R3, [R1, #0x14]
                MOV R3, #0
                ORR R3, R3, #RS
                ORR R3, R3, #EN
                STRB R3, [R0, #0x14]
                BL delay
                MOV R3, #RS
                STRB R3, [R0, #0x14]
                BX LR
                ENDP

delay           FUNCTION
                MOV R5, #50
loop1
                MOV R4, #0xFF
loop2
                SUBS R4, #1
                BNE loop2
                SUBS R5, #1
                BNE loop1
                BX LR
                ENDP

oneSecDelay     FUNCTION
                MOV R2, #625
loop
                BL delay
                SUBS R2, #1
                BNE loop
                BX LR
                ENDP

; ========== CARD DISPLAY ROUTINES ==========

deck
    DCB "HA",0, "H2",0, "H3",0, "H4",0, "H5",0
    DCB "H6",0, "H7",0, "H8",0, "H9",0, "H10",0
    DCB "HJ",0, "HQ",0, "HK",0
    DCB "DA",0, "D2",0, "D3",0, "D4",0, "D5",0
    DCB "D6",0, "D7",0, "D8",0, "D9",0, "D10",0
    DCB "DJ",0, "DQ",0, "DK",0
    DCB "CA",0, "C2",0, "C3",0, "C4",0, "C5",0
    DCB "C6",0, "C7",0, "C8",0, "C9",0, "C10",0
    DCB "CJ",0, "CQ",0, "CK",0
    DCB "SA",0, "S2",0, "S3",0, "S4",0, "S5",0
    DCB "S6",0, "S7",0, "S8",0, "S9",0, "S10",0
    DCB "SJ",0, "SQ",0, "SK",0

END