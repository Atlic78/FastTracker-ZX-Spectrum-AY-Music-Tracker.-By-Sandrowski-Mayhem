			DEVICE ZXSPECTRUM48

;Склеиваем упакованые блоки, добавляем депакер и сообщение!


begin_file		equ #b000		;#af00
startfast 		equ #6600-#200
stackloader		equ #5e00		;#6000
adrmainblock	equ #5e00
blocks			org #b000		;#AF00
block14			incbin "ftr14.mlz"
block16			incbin "ftr16.mlz"



;тут чтобы Небыло нулей - можно оставить какой-то мессадж (а можно и нули)
				;db "...../(Test Version For INTERNAL USE ONLY)/..... TR-DOS Version Packed With MegaLZ ;) LOAD AT: 45056, RANDOMIZE USR 48896"
				;db " Hey Dudes !!! Don't Stop Da Music !    BE KEWL - USE FTR !!!!!!!!!!!!!! :)"






codestart
	org #BF00 			; 48896 ;тут с запасиком наша депакующая процедура (это место в самом Фасте свободно!)

	di
	ld sp,stackloader;#6000					;stack
		
;DEPACK #14
	LD HL,block14
	LD DE,#C000
	PUSH DE
	LD A,#14
	CALL BANK
	CALL DEC40
;DEPACK #16
	POP DE
	LD A,#16
	CALL BANK
	CALL DEC40
;DEPACK #10
	ld hl,block10
	LD DE, adrmainblock;#6000
	CALL BANK0
	CALL DEC40
;запускаем Редактор, все уже распаковано
	;LD HL,#2758     ;so, let's start Fast Tracker
	;EXX 
	;LD SP,#5FFF
	;EI 
	JP startfast;#6600

;тут щелкаем банками
BANK0	LD A,#10
BANK	LD BC,#7FFD
		OUT (C),A
		RET 
;это супердепакер! :)
DEC40   LD      A,#80
        EX      AF,AF'
MS      LDI
M0      LD      BC,#2FF
M1      EX      AF,AF'
M1X     ADD     A,A
        JR      NZ,M2
        LD      A,(HL)
        INC     HL
        RLA
M2      RL      C
        JR      NC,M1X
        EX      AF,AF'
        DJNZ    X2
        LD      A,2
        SRA     C
        JR      C,N1
        INC     A
        INC     C
        JR      Z,N2
        LD      BC,#33F
        JR      M1

X2      DJNZ    X3
        SRL     C
        JR      C,MS
        INC     B
        JR      M1
X6
        ADD     A,C
N2
        LD      BC,#4FF
        JR      M1
N1
        INC     C
        JR      NZ,M4
        EX      AF,AF'
        INC     B
N5      RR      C
        RET     C
        RL      B
        ADD     A,A
        JR      NZ,N6
        LD      A,(HL)
        INC     HL
        RLA
N6      JR      NC,N5
        EX      AF,AF'
        ADD     A,B
        LD      B,6
        JR      M1
X3
        DJNZ    X4
        LD      A,1
        JR      M3
X4      DJNZ    X5
        INC     C
        JR      NZ,M4
        LD      BC,#51F
        JR      M1
X5
        DJNZ    X6
        LD      B,C
M4      LD      C,(HL)
        INC     HL
M3      DEC     B
        PUSH    HL
        LD      L,C
        LD      H,B
        ADD     HL,DE
        LD      C,A
        LD      B,0
        LDIR
        POP     HL
        JR      M0


block10			incbin "ftr10.mlz"
end_file
		
		savebin "ftr115", begin_file, end_file-begin_file
		savetrd "ftr.trd",|"ftr115.C", begin_file, end_file-begin_file
		
