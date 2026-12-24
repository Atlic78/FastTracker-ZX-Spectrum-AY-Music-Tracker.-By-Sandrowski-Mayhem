        DEVICE  ZXSPECTRUM128
	INCLUDE	"inc/BasicLib.asm"
	BPLIST  "unreal/bpx.ini"		;нужен для создания точек остановки

interrupt_addr  equ     #5901
load_buffer     equ     #6100
LENSA           EQU     40
NAME_LENSA      equ     42
PTU_D           EQU     0
DEBUG           EQU     #01
INITIATOR_M     EQU #C000
PLAYER_M        EQU #C005
forSTF2STR      equ #6200               ;адрес под какой компилируется конвертор из STflash в SoundTracker
;SHIT            EQU     #4980                   ;адрес, куда компилируется и перекидывается код из страниц для работы в экране
TOSYS           EQU     #4000   ;4008

;адреса в PT3 uniplayer для TS-switch injection
ptc896          equ #C896
ptc897          equ #c897
ptc951          equ #c951
ptc9c9          equ #c9c9
ptc8b1          equ #c8b1 ;xor a ld de,ffbf
ptc8ae          equ #c8ae ;ld hl,#ca4e
;---------------------------

FNT                     EQU     #FA00
STACKUS                 EQU     #5c00 ;#5B00
;save_trdos_stack        equ     #60ff


buffer  equ     #EF00           ;буфер для копии кодов из экрана
buf_len equ     interrupt_addr-SHIT     ;#1000           ;размер этого буфера, он должен быть больше чем длина перекидываемых блоков поиска пакеров и музыки

;       +80 WITH SYMBOL SHIFT
;       +40 WITH CAPS   SHIFT

;1-36 2-28 3-20 4-12 5-4 6-3 7-11 8-19 9-27 0-35 EXT-254 EN-33
;Q-37 W-29 E-21 R-13 T-5 Y-2 U-10 I-18 O-26 P-34 A-38 S-30
;D-22 F-14 G-6 H-1 J-9 K-17 L-25 Z-31 X-23 C-15 V-7 B-0 N-8
;M-16 SP-32

;------------------------
;MEMORY CARD
;          #04 - PLAYERS
;          #01 - PUSHER HI MUSIC
;          #00 - PUSHER HI MUSIC

        ORG     #D800,7
        INCBIN  "inc/screen.C",6144,768
;        ORG     #DB00,7
START
        DI 
        LD      SP,STACKUS

        XOR     A
        OUT     (#FE),A
        LD      HL,#C000
        LD      DE,#C001
        LD      BC,6143
        LD      (HL),L
        LDIR 
       LD      BC,#7FFD
       LD      A,#1F
       OUT     (C),A

        CALL    INIT_IND

        LD      HL,SYSTEM_START
        LD      DE,TOSYS
        LD      BC,DISK_END-SYSTEM_START
        LDIR 
        LD      HL,MAIN_START
        LD      DE,SHIT
        LD      BC,MAIN_END-MAIN_START
        LDIR 
        LD      HL,ISR
        LD      DE,interrupt_addr
        LD      BC,END_ISR-ISR
        LDIR 

        LD      A,(#5cf6)
;        ld a,(#5d19)
        LD      (DRIVE),A
        LD      (ST_DRV),A
        LD      (MODE_COPY_D),A

        ADD     A,"A"
        LD      (CRND),A
        LD      HL,23734
        LD      DE,BUF_SYS
        LD      BC,112
        LDIR 

        CALL    TAB_ISR

 
;MOUSE CHECK

        LD      BC,#FADF
        LD      HL,#0000
        LD      DE,#0400
        IN      A,(C)
        cpl
        and 3
        or a
        jr nz,MOUSE_NO

;прочитали данные кучу раз, и если они хоть раз изменились, то нестабильная мыша, скорее всего её нет ни хуя
MSCH1   IN      A,(C)           ;0 нет мыши FF есть мыша
        OR      L
        LD      L,A
        DEC     DE
        LD      A,D
        DEC     A
        JR      NZ,MSCH1
        inc l
        JR      NZ,MOUSE_NO

        INC     B               ;FBDF
        IN      A,(C)
        CP      E               ;тут будет FF
 ;      LD      A,D
        JR      NZ,MOUSE_YES    ;если не FF то типа мышь есть
        LD      B,E             ;FFDF
        IN      A,(C)
        CP      E
 ;      LD      A,D
        JR      Z,MOUSE_NO      ;если FF то нет мыши
;        jr MOUSE_NO
MOUSE_YES
        XOR     A
MOUSE_NO
        LD      (M_SOST+1),A


;TURBO-SOUND DETECTOR

;        DI 
        XOR     A
        LD      HL,#FE00        ;FE-0 FF-1 NEDO PC
        LD      DE,#FFBF        ;1F-0 1F-1 POS
        LD      BC,#FFFD
        OUT     (C),B   ;SELECT TS AY1 CHRV
        OUT     (C),A   ;SELECT REG 0
        LD      B,E
        OUT     (C),B   ;WRITE #BF IN REG 0 AY1 CHRV
        INC     A
        OUT     (#1F),A ;SELECT TS AY1 POS
        OUT     (C),C   ;WRITE #FD IN REG 0 AY1 POS
        LD      B,D
        OUT     (C),H   ;SELECT TS AY0 CHRV
        OUT     (C),L   ;SELECT REG 0
        LD      B,E
        OUT     (C),H   ;WRITE #FE IN REG 0 AY0 CHRV
        LD      A,L
        OUT     (#1F),A ;SELECT TS AY0 POS
        OUT     (C),L   ;WRITE #00 IN REG 0 AY0 POS
        INC     A
        OUT     (#1F),A ;SELECT TS AY1 POS
        LD      B,D
        OUT     (C),D   ;SELECT TS AY1 CHRV
        OUT     (C),L   ;SELECT REG 0
        IN      A,(C)   ;READ BYTE FROM REG 0
        PUSH    AF
        LD      A,L
        OUT     (#1F),A ;SELECT TS AY0 POS
        OUT     (C),H   ;SELECT TS AY0 CHRV
        POP     AF
        CP      C
        JR      Z,TS_ENABLE_CHRV
        CP      H
        JR      Z,TS_ENABLE_POS
        ld hl,noaytext
        CP      D
        JR      Z,NO_AY
        XOR     A
        ld hl,ayimtext
        JR      NO_AY
TS_ENABLE_CHRV
        LD      A,#01
        ld hl,tsnpctext
        JR      NO_AY

TS_ENABLE_POS
        LD      A,#02
        ld hl,tspostext
NO_AY
        LD      (TS_MODE),A     ;FF NO AY
                                ;0 STANDART AY
                                ;1 TURBO-SOUND NEDO-PC
                                ;2 TURBO-SOUND POS

        ld de,ayinfo
        ld bc,5
        ldir

        ld hl,MENU_OB
        call PRINTT

        call KLAWA
        cp 13                   ;R skip load setup
        jr z,vpizdusetup

;SETUP FILE LOADER

        LD      HL,SET_NAM
        LD      DE,TOSYS
        LD      BC,#0100
        CALL    READ_FILE
vpizdusetup

        CALL    SHM1
        CALL    CUR_FILE_NAME
        CALL    COPY_MODE_WD
        CALL    SONG_MODE_W
        CALL    PACK_MODE_W
        CALL    PLAYER_MODE_W
        CALL    ASM_MODE_W
        CALL    FULL_SONG_W
        CALL    FULL_PACK_W
        CALL    VIEW_MODE_W
        LD      A,(MODE_FSONG)
        LD      (FMS+1),A
        LD      A,(MODE_FPACK)
        LD      (FMP+1),A
        LD      HL,PUSH_MUS
        LD      DE,#8000
        LD      BC,#0110        ;PAGE
        CALL    READ_FILE
        JP      NZ,PUSK2         ;если нет файла с музлом, то стартуем без поиска трека

        LD      A,#FF
        LD      (MODE_FSONG),A
        LD      (MODE_FPACK),A
        LD      HL,(FTT)
        LD      A,L
        LD      (F_SEC),A
        LD      A,H
        LD      (F_TRK),A
        LD      A,(SEC_LEN+1)
        LD      (F_LEN),A
        CALL    CATALOGUE
    
        JP      PLAY_MUSIC

PUSK2
    ;    setbp
        CALL    CATALOGUE

FMS     LD      A,#00
        LD      (MODE_FSONG),A
FMP     LD      A,#00
        LD      (MODE_FPACK),A
        LD      HL,#0000
        LD      (KOLKOL),HL
FMPE
PUSK    DI
        LD      SP,STACKUS
        ld hl,#0052
        ld (SUBADDR+1),hl
        CALL    YES_MOUSE
        CALL    PRINT_STRING
        CALL    INT_ON

KEY     CALL    HOT_KEYS
        EI 
        HALT 
SUBADDR CALL    #0052
        ld hl,#0052
        ld (SUBADDR+1),hl
        JP      KEY

;-------------------------------------
YES_MOUSE XOR     A
        LD      (NO_MOUS+1),A
        RET 
NO_MOUSE
        LD      A,#FF
        JR      YES_MOUSE+1

FULL_SONG
        LD      A,(MODE_FSONG)
        INC     A
        AND     #01
        LD      (MODE_FSONG),A
FULL_SONG_W
        LD      A,(MODE_FSONG)
        CALL    MODE_SONGFULL
        LD      HL,MASKALLYOU
        LD      DE,#1900
        LD      C,2
        CALL    TEK_MODE_SER
        JP      SHOW_MASK_EDIT

VIEW_MODE
        LD      A,(MODE_VIEW)
        INC     A
        AND     #01
        LD      (MODE_VIEW),A
VIEW_MODE_W
        LD      A,(MODE_VIEW)
        LD      HL,VIEW_MODE_TBL
        LD      DE,#1004
        LD      C,2
        CALL    TEK_MODE_SER

        CALL    PR_FREE
        CALL    LAST_TR_WIEV
        CALL    Q_MMSL
        JP      PRINT_LEN


FULL_PACK
        LD      A,(MODE_FPACK)
        INC     A
        AND     #01
        LD      (MODE_FPACK),A
FULL_PACK_W
        LD      A,(MODE_FPACK)
        CALL    MODE_SONGFULL
        LD      HL,MASKALLYOU
        LD      DE,#1901
        LD      C,2
        CALL    TEK_MODE_SER
        JP      SHOW_MASK_PACK
MODE_SONGFULL
        LD      HL,BUF_COP
        ld b,14
moped1  ld (hl),#FF
        inc hl
        djnz moped1
        RET 

PLAYER_MODE
        LD      A,(MODE_PLAYER)
        INC     A
        AND     #01
        LD      (MODE_PLAYER),A
        CALL    PRINT_LEN
PLAYER_MODE_W
        LD      A,(MODE_PLAYER)
        LD      HL,ADD_MODE_TBL
        LD      DE,#2F01
        LD      C,2
        JP      TEK_MODE_SER

ASM_MODE
        LD      A,(MODE_ASM)
        INC     A
        AND     #01
        LD      (MODE_ASM),A

ASM_MODE_W
        LD      A,(MODE_ASM)
        LD      HL,ADD_MODE_TBL
        LD      DE,#1902
        LD      C,2
        JP      TEK_MODE_SER

SONG_MODE                               ;маска поиска музыки
        LD      A,(MODE_SONG)
        INC     A
        AND     #01
        LD      (MODE_SONG),A
SONG_MODE_W
        LD      A,(MODE_SONG)
        LD      HL,SONG_MODE_TBL
        LD      DE,#1000
        LD      C,2
        JP      TEK_MODE_SER

PACK_MODE                               ;маска поиска упаковки
        LD      A,(MODE_PACK)
        INC     A
        AND     #01
        LD      (MODE_PACK),A
PACK_MODE_W
        LD      A,(MODE_PACK)
        LD      HL,SONG_MODE_TBL
        LD      DE,#1001
        LD      C,2
        JP      TEK_MODE_SER


COPY_MODE_D
        LD      A,(MODE_COPY_D)
        INC     A
        AND     #03
        LD      (MODE_COPY_D),A
COPY_MODE_WD
        LD      A,(MODE_COPY_D)
        LD      HL,COPY_MODE_TBL
        LD      DE,#2905
        LD      C,4
        JP      TEK_MODE_SER


TEK_MODE_SER
        PUSH    AF
        EXX 
        CALL    HIDE1
        EXX 
        POP     AF
        PUSH    DE
        LD      B,A
        ADD     A,A
        ADD     A,A
        ADD     A,B
        LD      E,A
        LD      D,0
        ADD     HL,DE
        POP     DE
        CALL    PRFROM
        JP      SHM1

COPY_MODE_TBL
        DEFB    "->A ",#A0   ;0
        DEFB    "->B ",#A0   ;1
        DEFB    "->C ",#A0   ;2
        DEFB    "->D ",#A0   ;3

ADD_MODE_TBL    ;LAST_MODE_TBL
        DEFB    "NO ",#A0,#A0    ;0
        DEFB    "YES",#A0,#A0    ;1
MASKALLYOU
        DEFB    "YOU",#A0,#A0    ;0
        DEFB    "ALL",#A0,#A0    ;1
SONG_MODE_TBL   ;PACK_MODE_TBL
        DEFB    " 1  ",#A0       ;0
        DEFB    "256 ",#A0       ;1
VIEW_MODE_TBL   ;PACK_MODE_TBL
        DEFB    "DEC ",#A0       ;0
        DEFB    "HEX ",#A0       ;1

COMMAND PUSH    HL
        PUSH    DE
        PUSH    BC
        LD      HL,COM
        LD      DE,41   ;12
        OR      A
        JR      Z,PR_COM
        LD      B,A
COM_2   ADD     HL,DE
        DJNZ    COM_2

PR_COM  PUSH    HL
        CALL    HIDE1
        POP     HL

        LD      DE,#0608
        CALL    PRFROM
        CALL    SHM1
        POP     BC
        POP     DE
        POP     HL
        RET 


;       DEFB    "1234567890123456789012345678901234567890"
COM
        DEFB    "Find packers signature. Wait some times!",#A0
        DEFB    "Search music editor identificators...   ",#A0
        DEFB    "Search text string in disc space...     ",#A0
        DEFB    "Reading disc information...             ",#A0
        DEFB    "Loading data information...             ",#A0
        DEFB    "Saving information in progress...       ",#A0
        DEFB    "Depacking...                            ",#A0
        DEFB    "Packing...                              ",#A0
        DEFB    "Play music...                           ",#A0
        DEFB    "Sound off, stop playing music...        ",#A0
        DEFB    "Work editor format decompiling...       ",#A0
        DEFB    "Compilation work format for play...     ",#A0
        DEFB    "Calculating binary information...       ",#A0
        DEFB    "Flash compile -> Sound Tracker removing.",#A0
        DEFB    "ASC Sound Master format correcting...   ",#A0


INIT_IND

        LD      HL,TABLE_A
        LD      DE,#C6E0
INV_A
        LD      A,%00001000
        LD      B,4        ;4   
INV_0   CALL    IN_PIX
        DJNZ    INV_0           ;12 байт таблицы
        INC     E
        LD      B,32-10 ;22*8=176+4=180
INV_1   PUSH    BC
        LD      B,8
INV_2   CALL    IN_PIX
        DJNZ    INV_2           ;24 байта таблицы
        POP     BC
        INC     E
        DJNZ    INV_1           
        RET 

IN_PIX  LD      (HL),E
        INC     HL
        LD      (HL),D
        INC     HL
        LD      (HL),A
        INC     HL
        RRCA 
        RET 
VOICE

 IFN     DEBUG
        LD      A,#05
        OUT     (#FE),A
 ENDIF 

CLSAS
        LD      HL,#C5E0
        LD      DE,#C6E0
CLS_V   LD      B,14 ;0F
LLA857  PUSH    BC
        PUSH    DE
        PUSH    HL
 DUP     23
        LDI 
 EDUP 

        POP     HL
        CALL    UPIX_HL
        POP     DE
        CALL    UPIX_DE
        POP     BC
        DJNZ    LLA857

        ld hl,#c7e0+#16
pol3    ld a,%01010101
        cpl
        ld      (pol3+1),a
        ld b,#16
pol1    ld (hl),a
pol2      dec l               
        djnz pol1
        and #0f
        ld (hl),a

        LD      A,(TS_ENABLE)
        OR      A
        JR      Z,METTER        ;IF NOT TURBO-SOUND TRACK

        CALL    SW_AY1
        CALL    METTER
        CALL    SW_AY0

METTER

        LD      A,7
        CALL    TO_PORT

        BIT     0,A
        LD      C,8
        CALL    Z,TONE_A
        BIT     1,A
        LD      C,9
        CALL    Z,TONE_B
        BIT     2,A
        LD      C,10
        CALL    Z,TONE_C
        BIT     3,A
        LD      C,8
        CALL    Z,NOISE_A
        BIT     4,A
        LD      C,9
        CALL    Z,NOISE_B
        LD      C,10
        BIT     5,A
        CALL    Z,NOISE_C
AAA

        LD      A,8
        CALL    TO_PORT
        BIT     4,A
        LD      C,8
        CALL    NZ,ENV_A
        LD      A,9
        CALL    TO_PORT
        BIT     4,A
        LD      C,9
        CALL    NZ,ENV_B
        LD      A,10
        CALL    TO_PORT
        BIT     4,A
        LD      C,10
        CALL    NZ,ENV_C
        RET 


FROM_CH LD      A,C
        CALL    TO_PORT
        AND     #0F
        LD      C,A
        OR      A
        RET     NZ
EX_CH   POP     AF
        POP     AF
        RET 

WI_CH
        CALL    C_T
V_CH1   SRL     B       ;����� ����� �� ��� ��㥬 �१ ��ப�
        RET     Z

V_CH0   LD      A,(DE)  ;DE ���� C ��� B ���� �⮫��
        OR      C
        LD      (DE),A
        CALL    UPIX_DE
        CALL    UPIX_DE
        DJNZ    V_CH0
        RET 

C_T     LD      L,A
        LD      H,0
        LD      E,L
        LD      D,0
        ADD     HL,HL   ;���
        ADD     HL,DE   ;��
        EX      DE,HL
        ADD     IX,DE
        LD      E,(IX+#00)
        LD      D,(IX+#01)
        LD      B,C         ;� � �஬�����
        LD      C,(IX+#02)
        LD      A,B
        CP      #0F
        RET     NZ
        DEC     B       ;㬥��訫� �஬�����
        RET 

;����砥� ����� ⮭� �ㆭ��� ������

TO_PFRQ LD      B,A
        CALL    TO_PORT
        LD      E,A
        LD      A,B
        INC     A
        CALL    TO_PORT
        LD      D,A
        OR      E
        LD      A,#00
        RET     Z       ;��室�� �᫨ ���� 0
        LD      A,B
        CP      #0B     ;�᫨ ����� �� 11� �室��
        JR      NZ,N_DIV
                        ;���� � DE ���� ������饩

        LD      A,E

 DUP     2
        SRL     D
        RRA 
 EDUP 
        LD      E,A

;       LD      A,E
        CPL 
        AND     #3F
        RET 
N_DIV
        LD      A,E

 DUP     5
        SRL     D
        RRA 
 EDUP 
        LD      E,A

;       LD      A,E
        CPL 
        AND     #7F     ;#7F
        RET 

TONE_A
        PUSH    AF
        CALL    FROM_CH
        LD      IX,TABLE_A
        XOR     A
TONE    CALL    TO_PFRQ
        CALL    WI_CH
        POP     AF
        RET 

TONE_B
        PUSH    AF
        CALL    FROM_CH
        LD      A,2
        LD      IX,TABLE_B
        JR      TONE
TONE_C
        PUSH    AF
        CALL    FROM_CH
        LD      IX,TABLE_C
        LD      A,4
        JR      TONE

NOISE_A
        LD      IX,TABLE_A
NOISE   PUSH    AF
        CALL    FROM_CH
        LD      A,6
        CALL    TO_PORT
        CPL 
        AND     #1F
        ADD     A,#9C-8 ;94=148
        CALL    WI_CH
        POP     AF
        RET 
NOISE_B
        LD      IX,TABLE_B
        JR      NOISE
NOISE_C
        LD      IX,TABLE_C
        JR      NOISE
ENV_A
        LD      IX,TABLE_A
ENV     PUSH    AF
        LD      A,11
        CALL    TO_PFRQ
        LD      C,#0E
        CALL    C_T
        LD      A,C
        RRCA 
        JR      NC,N_ENVW
        CALL    V_CHE
        LD      C,%11000000 ;#80
        LD      E,(IX+#03)
        LD      D,(IX+#04)
        JR      MAZA
N_ENVW
        OR      (IX+#02)
        LD      C,A
MAZA    CALL    V_CHE
        POP     AF
        RET 
V_CHE   PUSH    BC
V_CH2   LD      A,(DE)
        OR      C
        LD      (DE),A
        CALL    UPIX_DE
        DJNZ    V_CH2
        POP     BC
        RET 

ENV_B
        LD      IX,TABLE_B
        JR      ENV
ENV_C
        LD      IX,TABLE_C
        JR      ENV

TO_PORT
        EXX 
        LD      BC,#FFFD
        OUT     (C),A
        IN      A,(C)
        EXX 
        RET 
UPIX_DE DEC     D
        LD      A,D
        CPL 
        AND     #07
        RET     NZ
        LD      A,E
        SUB     #20
        LD      E,A
        RET     C
        LD      A,D
        ADD     A,#08
        LD      D,A
        RET 
UPIX_HL EX      DE,HL
        CALL    UPIX_DE
        EX      DE,HL
        RET 

TABLE_B
TABLE_C
TABLE_A DEFS    180*3,#01       ;540 ����
                        ;180*3 2ADDR 1BIT


KEY_PAUSE
        LD      HL,#FFFF
KPM1    PUSH    HL
        CALL    654
        LD      A,E
        POP     HL
        CP      #FF
        RET     NZ
        DEC     HL
        LD      A,L
        OR      H
        RET     Z
        JR      KPM1

KEY_PRS DI 
        CALL    KEY_INP
        LD      A,E
        RET 
MIG_INP
        PUSH    BC
TMG     LD      A,#0A
        OR      A
        JR      Z,TMG1
        DEC     A
        LD      (TMG+1),A

TMG4    POP     BC
        RET 
TMG1    LD      A,#0A
        LD      (TMG+1),A

INP_HL  LD      HL,#0000
INP_DE  LD      DE,#0000

TMG0    LD      A,#01
        XOR     #01
        LD      (TMG0+1),A
        OR      A
        JR      Z,TMG2
        LD      A,(HL)
        CP      "_"
        JR      Z,TMG_A
        LD      A,"_"
        JR      TMG3
TMG_A   LD      A," "
        JR      TMG3

TMG2    LD      A,(HL)
        CP      #1F
        JR      NZ,TMG3
        INC     A
TMG3
        CALL    LL8351
        JR      TMG4


KEY_INP LD      C,#05
LLF55C  EQU     $-#01
LLF55D  PUSH    BC
        LD      IY,#0000

LLF562  CALL    MIG_INP

        LD      C,#08  ;12
LLF564  DJNZ    LLF564
        DEC     C
        JR      NZ,LLF564

        CALL    #028E
        JR      NZ,LLF562
        CALL    #031E
        JR      NC,LLF581
        LD      E,A
        LD      D,#CC
        LD      C,HY
        CALL    #0334
        CP      #80
        INC     HY
        JR      NC,LLF562
LLF581  POP     BC
        JR      NC,LLF58C
        LD      E,A
        CP      #00
LLF586  EQU     $-#01
        LD      (LLF586),A
        JR      Z,LLF593
LLF58C  LD      A,#18
        LD      (LLF597),A
        LD      C,#02
LLF593  DEC     C
        JR      NZ,LLF55D
        LD      A,#03
LLF597  EQU     $-#01
        LD      (LLF55C),A
        LD      A,#04
        LD      (LLF597),A
        LD      A,(KLOPA)
        RRA 
        RRA 
        RRA 
        LD      BC,#4018
        XOR     C
        OUT     (#FE),A
LLF5AC  DJNZ    LLF5AC
        XOR     C
        OUT     (#FE),A
        CALL    #1F54
        RET     C
        CALL    SHM1
        CALL    YES_MOUSE
        LD      SP,STACKUS
        JP      PUSK    ;EXIT IN ERROR

KLOPA   DEFB    #00



INP_STRING
        LD      HL,STRING
        LD      DE,#060D
        LD      B,16            ;
;       LD      C,1
        CALL    INPUT
PRINT_STRING
        LD      HL,STRING
        LD      DE,#060D
        JP      PRFROM

;       LD      A,2
;       LD      (MODE_SEARCH),A
;       JP      SEARCH_MODE

INPUT   PUSH    HL
        PUSH    DE
        PUSH    BC
        LD      B,10
        EI 
MSD     HALT 
        DJNZ    MSD


        CALL    NO_MOUSE
        CALL    HIDE1

        POP     BC
        POP     DE
        POP     HL

        LD      (COPY_COORD+1),DE
;       EI

INPUT2  PUSH    BC
        PUSH    HL
        PUSH    DE

        LD      (INP_DE+1),DE
        LD      (INP_HL+1),HL

        LD      A,"_"
        CALL    LL8351
        CALL    KEY_INP
        LD      A,E
        LD      C,A
        CP      13
        JP      Z,END_INP
        CP      6
        JP      Z,CAPS_LOCK
        CP      12
        JP      Z,DEL_SYMB
        CP      8
        JR      Z,CUR_LEF
        CP      9
        JR      Z,CUR_RIG

        CP      32
        JP      C,SNOVA
        CP      128
        JP      NC,SNOVA

        CP      "A"
        JR      C,DALEE_P
        CP      "z"+1
        JR      NC,DALEE_P
        CP      "Z"
        JR      C,CHECK_CAPS
        CP      "a"
        JR      C,DALEE_P
CHECK_CAPS
        LD      A,(CAPS_LOCK+1)
        OR      A
        JR      Z,DALEE_P1
        LD      A,C
        XOR     #20
        JR      DALEE_P
DALEE_P1
        LD      A,C
DALEE_P POP     DE
        POP     HL
        POP     BC
        LD      C,A
        LD      A,B
        OR      A
        JR      Z,INPUT2

        LD      A,C
        LD      (HL),A
        INC     HL
        CALL    LL8351
        INC     D
        DEC     B
        JP      INPUT2
CUR_LEF
        POP     DE

        LD      HL,(COPY_COORD+1)
        LD      A,D
        CP      H
        JR      Z,SNOVA2

        POP     HL
        CALL    SUX_SIM
        DEC     HL
        DEC     D
        CALL    SUX_SIM
        POP     BC

        INC     B
        JP      INPUT2


CUR_RIG
        POP     DE
        POP     HL
        POP     BC

        LD      A,B
        OR      A
        JP      Z,INPUT2

        CALL    SUX_SIM
        INC     HL
        INC     D
        CALL    SUX_SIM

        DEC     B
        JP      INPUT2

END_0
;END_0  EI
;       HALT
        CALL    SHM1
        JP      YES_MOUSE
;       EI
;       HALT
;       JP      PRINT_STRING

END_INP

       LD      B,10
       EI 
ASD    HALT 
       DJNZ    ASD

        POP     DE
        POP     HL
        POP     BC
        CALL    SUX_SIM
        JR      END_0


;DOUBLE  LD      A,0
;       OR      A
;       JR      Z,END_0
;       LD      (HL),#1F
        JR      END_0
CAPS_LOCK
        LD      A,#00
        CPL 
        LD      (CAPS_LOCK+1),A
SNOVA
        POP     DE
SNOVA2  POP     HL
        POP     BC
        JP      INPUT2
DEL_SYMB
        POP     DE
COPY_COORD
        LD      HL,#0000
        LD      A,D
        CP      H
        JR      Z,SNOVA2
;       LD      A," "
;       CALL    LL8351

        POP     HL

        CALL    SUX_SIM

        DEC     D
        DEC     HL
        LD      (HL),#1F
        POP     BC
        INC     B
        JP      INPUT2
SUX_SIM PUSH    HL
        LD      A,(HL)
        CP      #1F
        JR      NZ,LIO
        INC     A
LIO     CALL    LL8351
        POP     HL
        RET 

INP_NAME
        LD      HL,NAME
        LD      DE,#2900
        LD      B,10
;       LD      C,0
        CALL    INPUT
        LD      A,"."
        LD      (NAME+8),A
        LD      HL,NAME
        LD      DE,NAME2
        LD      BC,10
        LDIR 
        JP      CUR_FILE_NAME


INP_TRACK
        LD      A,(F_TRK)
        CALL    ONE_BYTE

        LD      HL,INP_BF
        LD      DE,#2A17
        LD      B,3
;       LD      C,0
        CALL    INPUT
        CALL    WRD2_D
        LD      A,C
        CP      #9F
        JR      C,MMMAS
        LD      A,#9F
MMMAS   LD      (F_TRK),A
        JP      LAST_TR_WIEV

INP_SECTOR
        LD      A,(F_SEC)
        CALL    ONE_BYTE

        LD      HL,INP_BF
        LD      DE,#3017
        LD      B,3
;       LD      C,0
        CALL    INPUT

        CALL    WRD2_D
        LD      A,C
        AND     #0F
        LD      (F_SEC),A
        JP      LAST_TR_WIEV

WRD2_D  LD      DE,INP_BF+2
        JR      LLF9E5
WRD4_D  LD      DE,INP_BF+4
LLF9E5  LD      A,(INP_BF)
        CP      #23
        JR      Z,LLFA1C
        LD      BC,#0000
        LD      HL,#0001
LLF9F2  LD      A,(DE)
        CP      #20
        JR      Z,LLFA15
        CP      #3A
        CCF 
        RET     C
        SUB     #30
        RET     C
        PUSH    HL
        PUSH    BC
        LD      C,L
        LD      B,H
        LD      HL,#0000
        JR      Z,LLFA0B
LLFA07  ADD     HL,BC
        DEC     A
        JR      NZ,LLFA07
LLFA0B  POP     BC
        ADD     HL,BC
        EX      (SP),HL
        ADD     HL,HL
        LD      C,L
        LD      B,H
        ADD     HL,HL
        ADD     HL,HL
        ADD     HL,BC
        POP     BC
LLFA15  DEC     E
        LD      A,E
        INC     A
        JR      NZ,LLF9F2
        LD      A,C
        RET 
LLFA1C  ;BIT    1,E
        LD      A,E
        CP      low INP_BF+2               ;.INP_BF+2
        LD      E,low INP_BF+#01           ;.INP_BF+1
        JR      NZ,LLFA27
        CALL    LLFA27
        RET     C
        LD      B,A
LLFA27  LD      HL,LLFA45
        CALL    LLFA2E
        RET     C
LLFA2E  LD      A,(DE)
        INC     E
        SUB     #30
        RET     C
        CP      #0A
        JR      C,LLFA40
        AND     #DF
        SUB     #07
        CP      #0A
        RET     C
        CP      #10
LLFA40  CCF 
        RET     C
        RLD 
        LD      A,#00
LLFA45  EQU     $-#01
        LD      C,A
        RET 


ANALIZE
        ret

SASH    RET 

ED_COL
        RET 

MENU_OB

        DEFB    0,30
        DEFB    "PLAY",#0D
        DEFB    "STOP",#0D
;        DEFB    "FAST",#0D
        DEFB    "INIT"
        DEFB    4,29
;        DEFB    "ANALIZ",#0D
;        DEFB    "SORTER"

        DEFB    0,1
;        DEFB    "SEARCHING",#0D
;        DEFB    " IN PACK ",#0D
;        DEFB    "FULL DISK",#0D
        db #0d,#0d,#0d
        DEFB    "NEXT SONG",#0D
        DEFB    "TEXT DATA",#0D
;        DEFB    "---- ----"

        DEFB    0,1
        DEFB    "FIND SONG STEP:    MASK:",#0D
        DEFB    "FIND PACK STEP:    MASK:",#0D
        DEFB    "                   ASMP:",#0D
        db 4,11
        DEFB    "VIEW:",#0D
;        DEFB    "SAVE:"
;        DEFB    "ALEN:    ASMP:",#0D
;        DEFB    "LASF:    ADDL:",#0D
;       DEFB    "VIEW:    PFRQ:",#0D
;        DEFB    "SAVE:    SMOD:"

        DEFB    6,47
        DEFB    " UP ",#0D
        DEFB    "DOWN"

        DEFB    0,36
        DEFB    "NAME:",#0D
        DEFB    "ADD PLAYER:",#0D
        DEFB    "SAVE MUSIC",#0D
;        DEFB    "SAVE TABLE TABLE",#0D
;        DEFB    "SAVE WORK",#0D
        DEFB    "DECOMPILE",#0D
;        db      "           LOAD:",#0D
;        DEFB    "SAVE SETUP FILES",#0D
        DEFB    "SAVE SETUP LOAD",#0d
        DEFB    "SAVE:"

;        DEFB    "SAVE AUTO"


        DEFB    8,47
        DEFB    "DISC:",#0D
        DEFB    "  A",#0D
        DEFB    "  B",#0D
        DEFB    "  C",#0D
        DEFB    "  D",#0D
        DEFB    " *.*"

        DEFB    8,1
        DEFB    "STAT:Welcome! Im back again for make my rox!"
        DEFB    #0D
        DEFB    "NAME:"
        DEFB    #0D
        DEFB    "AUTH:"
        DEFB    #0D
        DEFB    "EDIT:"
        DEFB    #0D
;       DEFB    "INFO:(C)1994-2023 by Himik's ZxZ/PoS-WT    "
;                                                      :-----
        DEFB    "INFO:(C)1994-2024 by Himik's ZxZ.  CHIP:     "
ayinfo  equ $-5        
        DEFB    #0D
        DEFB    "TEXT:"
        DEFB    #0D
        DEFB    "HRS",#0D
        DEFB    "HRM",#0D

        DEFB    14,6
        DEFB    "HRP",#0D
;        DEFB    "RIP",#0D
        DEFB    "   ",#0D

        DEFB    14,11
        DEFB    "CC3",#0D
        DEFB    "DSQ",#0D

        DEFB    14,16
;        DEFB    "ZIP",#0D
        DEFB    "   ",#0D
        DEFB    "LZS",#0D

        DEFB    14,21
        DEFB    "ESV",#0D
        DEFB    "GAM",#0D

        DEFB    14,26
        DEFB    "TRS",#0D
        DEFB    "CC4",#0D

        DEFB    14,31
        DEFB    "MSP",#0D
        DEFB    "PCD",#0D

;        DEFB    14,36
;        DEFB    "----",#0D
;        DEFB    "----",#0D


        DEFB    14,41-3
        DEFB    "Length: ",#0D
        DEFB    "Tracks: "


;       DEFB    6,1,16
;       DEFB    "+++++++++++++++++++++++++++++++++++++++++++++"
;       DEFB    "+++++"

        DEFB    17,1
;        db      "PRO-Tracker   [000]",#0d
;        db      "Fast-Tracker  [000]",#0d
;        db      "SQ-Tracker    [000]",#0d
;        db      "Sound-Tracker [000]",#0d
        db      "Sound-Tracker PRO [000]   PRO-Tracker   [000]",#0d
        db      "PRO-Sound Creator [000]   Fast-Tracker  [000]",#0d
        db      "ASC Sound Master  [000]   Sound-Tracker [000]",#0d
        db      "Global Tracker    [000]   SQ-Tracker    [000]",#0d
        db      "PRO-Sound Maker   [000]",#0d

;+        DEFB    "SQT  [000]",#0D
; +       DEFB    "PSC  [000]",#0D
; +       DEFB    "S-F  [000]",#0D
; +       DEFB    "FST  [000]",#0D
; +       DEFB    "PSM  [000]",#0D
;        DEFB    "SON  [000]",#0D
; +       DEFB    "GTR  [000]",#0D

;        DEFB    17,12
;  +      DEFB    "STRn  [000]",#0D
;        DEFB    "STR3  [000]",#0D
;        DEFB    "STRk  [000]",#0D
;        DEFB    "STRf  [000]",#0D
;   +     DEFB    "STPn  [000]",#0D
;        DEFB    "STPf  [000]",#0D
;        DEFB    "----- -----",#0D

;        DEFB    17,24
;    +    DEFB    "PRT11  [000]",#0D
;        DEFB    "PRT20  [000]",#0D
;        DEFB    "PRT21  [000]",#0D
;        DEFB    "PRT24  [000]",#0D
;        DEFB    "PRT3x  [000]",#0D
;        DEFB    "PtUtl  [000]",#0D
;        DEFB    "pVTii  [000]",#0D

;        DEFB    17,37
;        DEFB    "ASM0.xx  [000]",#0D
;        DEFB    "ASM1.xx  [000]",#0D
;        DEFB    "ASM2.00  [000]",#0D
;        DEFB    "TSE1.xx  [000]",#0D
        DEFB    23,1
        DEFB    "Version:6.4 07/11/2024",#0D
;        DEFB    "--------------",#0D
        DEFB    23,37
        DEFB    "   T:#00 S:#00"

;       DEFB    6,53,0
;       DEFB    "A:12345678"

        DEFB    23,52
        DEFB    "Free:"

SUX1    DEFB    #A0
        DEFB    #A0
DESC_E


LL8351
        PUSH    HL,DE,BC,AF
        CALL    COORDER
        POP     AF
        LD      HL,SUX1
        CALL    DIRKA
        POP     BC,DE,HL
        RET 

COORDER
        PUSH    HL,DE
        LD      (LINE_D+#01),DE
        LD      A,D
        AND     A
        RRA 
        LD      D,A
        PUSH    AF
        LD      A,E
        AND     #18
        OR      #C0     ;#40
        LD      H,A
        LD      A,E
        AND     #07
        RRA 
        RRA 
        RRA 
        RRA 
        ADD     A,D
        LD      L,A
        INC     H
        POP     AF
        LD      A,#F0
        JP      NC,LFT_S
        LD      A,#0F
LFT_S   LD      (C_C+1),A
        LD      (PR_FRA+1),HL
        POP     DE
        POP     HL
        RET 
LINE_D  LD      DE,#0000
        INC     E
        JP      LINE_D1
;       INC    HL
LL831D  LD      E,(HL)
        INC     HL
        LD      D,(HL)
LINE_D1 LD      (LINE_D+#01),DE
        INC     HL

PRN_FR
        CALL    COORDER

PRINTT  LD      A,(HL)
        CP      #0D
        JP      Z,LINE_D
        CP      " "-1
        JP      C,LL831D
        CP      #A0
        RET     Z
DIRKA   SUB     #20
        PUSH    HL,DE,BC

PR_FRA  LD      DE,#0000
        PUSH    AF
C_C     LD      A,#0F
        CPL 
        LD      (C_C+1),A
        POP     BC
        LD      C,A
        CP      #0F
        LD      A,B
        JP      Z,LEFT_S
        INC     DE
        LD      (PR_FRA+1),DE
        DEC     DE
;RIGHT SYMBOL

        ADD     A,#60
LEFT_S
        LD      L,A
        LD      H,high FNT                  ;'FNT
 DUP 5
        LD      A,(DE)
        AND     C
        OR      (HL)
        LD      (DE),A
        INC     D
        INC     H
 EDUP 
        LD      A,(DE)
        AND     C
        OR      (HL)
        LD      (DE),A

        POP     BC,DE,HL
        INC     HL
        JP      PRINTT


;AA8417  LD      C,B
;LL8418  EX      AF,AF'
;LL8419  NOP 
;        LD      B,A
;LL841B  RST     #38
;        RST     #38


;1-A 2-B 3-C 4-D
;R-REREAD
;S-STOP MUSIC
;D-PLAY MUSIC
;A+SS - MUSIC AUTHOR
;N+SS - MUSIC NAME
;T-INPUT SEARCH TEXT
;T+SS -SEARCH TEXT
;L -LOAD FILE
;6+CS - DOWN CATALOG
;7+CS - UP CATALOG
;P+SS - PLAYER YES/NO
;N-INPUT FILE NAME
;S+SS - SAVE FILE
;S+CS - SAVE WORK
;I - INIT MUSIC
;F - PLAY FAST



ZADPER  EQU 10
POSLPER EQU 5

HOT_KEYS
        CALL    KLAWA
        CP      #FF
        RET     Z
        LD      HL,MENU
        CALL    CHECK_KEY
        JP      Z,GO_CALL

        LD      HL,MENU2
        CALL    CHECK_KEY
        JP      Z,GO_CALL

        LD      HL,MENU3
        CALL    CHECK_KEY
        JP      Z,GO_CALL
WAIT_KEY
        EI 
        CALL    KLAWA
        CP      #FF
        RET     Z
        JP      WAIT_KEY

GO_CALL CALL    #0000
        JP      WAIT_KEY

CHECK_KEY
        LD      B,(HL)
        INC     HL

CHK_1   INC     HL
        INC     HL
        INC     HL
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        LD      (GO_CALL+1),DE
        CP      (HL)
        RET     Z
        INC     HL
        DJNZ    CHK_1
        RET 

KLAWA
        CALL KLAWWW1
CHAR    CP #FD
        LD C,A
        LD (CHAR+1),A
        JR NZ,KLAWA1
        LD C,#FF
KLAWA2  LD A,ZADPER
        DEC A
        JR Z,KLAWA3
        LD (KLAWA2+1),A
        LD A,C
        RET 
KLAWA3  LD A,1
        DEC A
        JR Z,KLAWA4
        LD (KLAWA3+1),A
        LD A,C
        RET 
KLAWA4  LD A,POSLPER
        LD (KLAWA3+1),A
        DEC A
        JR Z,KLAWA5
        LD (KLAWA4+1),A
KLAWA5  LD A,(CHAR+1)
        RET 

KLAWA1  LD A,POSLPER
        LD (KLAWA4+1),A
        LD A,1
        LD (KLAWA3+1),A
SETUP1  LD A,ZADPER
        LD (KLAWA2+1),A
        LD A,C
        RET 


KLAWWW1 LD BC,#FEFE
        LD L,#2F
        LD DE,#FF00
KLAW1   IN A,(C)
        CPL 
        AND #1F
        LD H,A
        LD A,L
KLAW3   SUB 8
        SRL H
        JR C,KLAW2
        JR NZ,KLAW3
        DEC L
        RLC B
        JR C,KLAW1
        LD A,D
        ADD A,E
        INC D
        RET NZ
        LD A,E
        CP 80+40
        LD A,#FE
        RET Z
        LD A,#FF
        RET 
KLAW4   EX AF,AF'
        LD A,E
        ADD A,80
        LD E,A
        EX AF,AF'
        JR KLAW3
KLAW5   EX AF,AF'
        LD A,E
        ADD A,40
        LD E,A
        EX AF,AF'
        JR KLAW3
KLAW2   CP 24
        JR Z,KLAW4
        CP 39
        JR Z,KLAW5
        INC D
        LD D,A
        JR Z,KLAW3
        LD A,#FF
        RET 

COMP_STP
        LD      HL,COMPILE_STP
        JR      COMPIL
COMP_STR
        LD      HL,COMPILE_STR
COMPIL
        ld a,"C"                ;укажем новый тип файла, чтоб не сохранялось в рабочем формате блэт!
        ld (NAME+9),a

        PUSH    HL
        CALL    FX_OFF
        LD      A,11
        CALL    COMMAND

        LD      HL,CPM1
        LD      DE,#5800
        LD      BC,CPM2-CPM1
        LDIR 
        POP     HL
        LD      (MUSA+1),HL
        CALL    #5800
        CALL    TAB_ISR

        LD      A,#FF
        LD      (MASK_EDITOR+#00),A
        CALL    SHOW_MASK_EDIT
        LD      HL,load_buffer
        LD      (OTK_ISH),HL
        LD      A,#40
        LD      (F_LEN),A
        JP      SONG_SCAN


CPM1
        DISP    #5800

        LD      A,#19      ;11
        LD      BC,#7FFD
        OUT     (C),A

        LD      HL,#4000               ;сделали копию экрана, т.к. в этой области разместится компилятор STP
        LD      DE,#C000
        LD      BC,6144
        LDIR 

        LD      A,#18     ;10
        LD      BC,#7FFD
        OUT     (C),A
        LD      HL,load_buffer                ;перекинули загруженный трек в память #c000
        LD      DE,#C000
        LD      BC,#4000
        LDIR 
        LD      A,#1C     ;14
        LD      BC,#7FFD
        OUT     (C),A
        LD      HL,STPP_1               ;перекинули компилятор в рабочую область
        LD      DE,#4300
        LD      BC,STPP_2-STPP_1
        LDIR 
;        LD      A,#1F     ;17
 ;       LD      BC,#7FFD
  ;      OUT     (C),A
   ;     LD      HL,STPP_3
    ;    LD      DE,ST_DD2
     ;   LD      BC,STPP_4-STPP_3
      ;  LDIR 

        LD      A,#18     ;10
        LD      BC,#7FFD
        OUT     (C),A
        LD      A,(MUSA+1)
        CP      low COMPILE_STR            ;.COMPILE_STR
        JR      NZ,MUSA
        LD      HL,#C000                ;положили модуль с адреса #61A8 для компиляции STP
        LD      DE,#61A8
        LD      BC,#4000
        LDIR 

MUSA    CALL    #0000
        ;HL LEN
        PUSH    HL
        POP     BC
        LD      HL,STP_TO       ;#C74C  перекинули компиленный трек в буфер пушера
        LD      DE,load_buffer
        LDIR 

        LD      A,#19           ;11
        LD      BC,#7FFD
        OUT     (C),A
        LD      HL,#C000        ;восстановили чо было в экране
        LD      DE,#4000
        LD      BC,6144
        LDIR 
        LD      A,#1F
        LD      BC,#7FFD
        OUT     (C),A
        RET 

        ENT 
CPM2


TEXT_SEARCH
        LD      A,2
        CALL    COMMAND


        CALL    FX_OFF
        LD      DE,(F_SEC)
NX_TXT  LD      HL,load_buffer
        LD      (NAD_T+1),DE
        LD      BC,#1000
        CALL    READ_2
        LD      HL,(DUB_TRK)
        LD      (F_SEC),HL
        CALL    LAST_TR_WIEV
        CALL    IN_FILE
        CALL    654
        LD      A,E
        CP      #FF
        JR      Z,CNT_TTX
        CP      37              ;Q
        JP      Z,FX_ON

CNT_TTX CALL    SER_TXT
        JP      Z,PLAY_MUSIC
        LD      DE,(F_SEC)
        CALL    DEC_SEC ;AEC_SEC
        LD      A,D
        CP      159
        JP      Z,FX_ON
        JR      NX_TXT
SER_TXT
        LD      HL,load_buffer
        LD      BC,#1000
NX_TT2  LD      IX,STRING
        push hl
NX_TT0  LD      A,(IX+#00)
        CP      #A0             ;1F 
        JR      Z,END_SR_TXT
        CP      "*"
        JR      Z,NX_TT3
        CP      (HL)
        JR      Z,NX_TT3
        xor #20
        cp (hl)
        jr z,NX_TT3
        pop af
        INC     HL
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,NX_TT2
        jr NO_OK_TXT

NX_TT3  INC     IX
        INC     HL
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,NX_TT0
        pop hl
NO_OK_TXT
        LD      A,5
        AND     A
        RET 
END_SR_TXT
  ;      setbp
        pop hl
        LD      DE,load_buffer
        OR      A
        SBC     HL,DE
NAD_T   LD      DE,#0000
        LD      A,H
        OR      A
        JR      Z,SR_CAL0
;        dec a
        LD      B,a
SR_CAL1 CALL    INC_SEC
        DJNZ    SR_CAL1
SR_CAL0 LD      (F_SEC),DE
        LD      A,#40
        LD      (F_LEN),A
        XOR     A
        RET 

LAST_TR_WIEV

        CALL    HIDE1
        LD      A,(F_TRK)
        CALL    ONE_BYTE

        LD      HL,INP_BF
        LD      DE,#2A17
        CALL    PRFROM

        LD      A,(F_SEC)
        AND     #0F
        CALL    ONE_BYTE

        LD      HL,INP_BF
        LD      DE,#3017
        CALL    PRFROM
        JP      SHM1

PR_FREE LD      BC,(FREE_S)
        CALL    TWO_BYTE
        PUSH    IX
        LD      HL,INP_BF
        LD      DE,#3917
        CALL    PRFROM
        POP     IX
        RET 
PRINT_LEN

        PUSH    IX
        CALL    HIDE1
        LD      HL,(ADR_SV_MUS)
        LD      DE,(MUS_LEN2)   ;???
        LD      A,(MODE_PLAYER)
        OR      A
        JR      Z,NO_PL_LEN
        LD      BC,#C000
        OR      A
        SBC     HL,BC
        ADD     HL,DE
        EX      DE,HL


NO_PL_LEN
        LD      B,D
        LD      C,E
        CALL    TWO_BYTE
        LD      HL,INP_BF
        LD      DE,#2E0E    ;39
        CALL    PRFROM
        CALL    SHM1
        POP     IX
        RET 
Q_MMSL  LD      BC,(Q_MSL)
QUANT_MUS
        CALL    TWO_BYTE
        LD      HL,INP_BF
        LD      DE,#2E0F
        JP      PRFROM

;PRINT_BUILD
;        LD      A,(MODE_VIEW)
;        PUSH    AF
;        XOR     A
;        LD      (MODE_VIEW),A
;        LD      BC,#0101        ;;BUILD
;        CALL    TWO_BYTE
;        POP     AF
;        LD      (MODE_VIEW),A
;        LD      HL,INP_BF
;        LD      DE,#2B16    ;39
;        JP      PRFROM

SHOWN   EQU     #B7
HIDDEN  EQU     #37


HIDEMOUSE
MSTAT1  SCF 
        RET     C

HIDE1   ;DI
        LD      A,HIDDEN
        LD      (MSTAT1),A
        LD      (MSTAT2),A
        LD      DE,(MADDR+1)
        LD      HL,MBKG
STRH    LD      B,9
        LD      C,#FF
RSTNXT  LDI 
HRIGHT  OR      A
        JR      C,RTBOK2
        LD      A,(HL)
        LD      (DE) ,A
        INC     HL
RTBOK2  DEC     DE
        EX      DE,HL
        EX      AF,AF'
        CALL    DOWNPIX
        EX      AF,AF'
        EX      DE,HL
        DJNZ    RSTNXT
        RET 

MBKG    DEFS    9*2     ;mouse background




MOUSE_INT

        CALL    CHECKM      ; Look fOR Any
        JR      Z,MOVEMENT_OK   ; JR if mo
        LD      (MXY+1),HL  ; UpDAtE mousE
        CALL    HIDEMOUSE       ; HiDE mou

MOVEMENT_OK

        CALL    GETPOINTEDITEM  ; SEE whic
        LD      (POINTEDITEM),A
        PUSH    HL              ; Push ADD

ACTITEM LD      B,0
        CP      B               ; CompArE

        PUSH    AF
        CALL    NZ,HIDEMOUSE    ; WE shoul

        POP     AF
        CALL    NZ,SHOWACTIVE   ; UnhigHLi

        POP     HL

ROLLER  LD      A,#00
        AND     %11110000
LAST_ROLL
        LD      B,#FC
        LD      (LAST_ROLL+1),A
        CP      B
        JR      Z,NO_ROLL_KEY
;����� ᤢ��㫮��
        LD      C,A

ROLL_PAUSE
        LD      A,#05   ;�����;�� �� ��ࢮ�� ��砩���� �맮��
        DEC     A
        LD      (ROLL_PAUSE+1),A
        JR      NZ,NO_ROLL_KEY
        INC     A       ;�⠢�� �����;�� 1
        LD      (ROLL_PAUSE+1),A
        LD      A,B
        SUB     C
        JP      P,ROLL_UP
ROLL_DOWN

        XOR     A
        LD      DE,TABLE_DOWN
        JR      RATS
ROLL_UP
        XOR     A
        LD      DE,TABLE_UP
        JR      RATS

NO_ROLL_KEY
        LD      A,(MOUSEFLAGS)
        AND     3
LAST_B1_1       LD      B,0
        LD      (LAST_B1_1+1),A
        CP      B
        JP      Z,CLICK_SERVED_OK       ;

                       ;������ �� �������� ᢮��� ���ﭨ�.
        BIT     0,A
        JR      NZ,IL_2

        BIT     1,A
        JR      NZ,IL_2

        BIT     2,A
        JP      Z,CLICK_SERVED_OK       ;

;����� �뫠 ���饭�, � �� �����. WE gottA mousE click - going to pErfORm somE Action.

IL_2    LD      A,(POINTEDITEM)
        OR      A
        JP      Z,CLICK_SERVED_OK
        ;
        ; ������ ���ᢥ�� � �㭪� ����.
        ;

        INC     HL
        INC     HL
        INC     HL
        INC     HL
;       INC     HL
        ;
        ; HL=Sub/ChiLD ADDrEss of currEnt mEnu itEm OR nEXt itEm ADDrEss (DEpEnDs on whEthEr Sub/ChiLD ArE prEsEntED fOR this itEm OR not).
        ;
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
RATS
        LD      (SUBADDR+1),DE
;        PUSH    AF
;SUBADDR CALL    #0000
;        POP     AF

CLICK_SERVED_OK
        CALL    RCALCM     ; Recalculate mouse variables.
;       CALL    SHOWM
;       RET

SHOWM

MSTAT2  SCF 
        RET     NC
SHM1
        LD      A,SHOWN
        LD      (MSTAT1),A
        LD      (MSTAT2),A

MMASK   LD      DE,MOUSM
MIMAGE  LD      HL,MOUSS
        EXX             ;2

        LD      DE,MBKG
MADDR   LD      HL,#C000
STRS    LD      A,#09
        LD      (STRH+1),A
        LD      B,A
NXTSTR  EXX             ;1

        LD      A,(DE)   ;mask l-byte
        INC     DE
        PUSH    DE
        LD      D,(HL)   ;sprite l-byte
        INC     HL
                PUSH    HL
                LD      H,A
                LD      L,#FF
                LD      E,#00
MXSH    LD      A,0
        OR      A
        JR      Z,MRLOK
        LD      B,A

RLMORE  SRL     D
                RR      E
                LD      A,L
                RRA 
                RR      H
                RR      L
                DJNZ    RLMORE
MRLOK   EXX               ;2
        LD      A,(HL)
        LD      (DE) ,A
        INC     DE
        EXX             ;1
        AND     H
        OR      D
        EXX             ;2
        LD      C,A
        LD      A,H
        CP      #D8
        JR      NC,RDISABL
        LD      (HL) ,C

RDISABL OR      A       ; "OR A" - enabled
        JR      C,RTOK
        INC     L
        LD      A,(HL)
        LD      (DE) ,A  ; store right scr
        INC     DE
        EXX             ;1
        AND     L
        OR      E
        EXX             ;2
        LD      C,A
        LD      A,H
        CP      #D8
        JR      NC,RTK1
        LD      (HL) ,C
RTK1    DEC     L
RTOK    EXX             ;1
        POP     HL
        POP     DE
        EXX             ;2
        CALL    DOWNPIX
        DJNZ    NXTSTR  ; next stroke
        LD      A,(RDISABL)
        LD      (HRIGHT),A
        RET 

RCALCM

MXY     LD      DE,#0000        ; H=Y, L=X
        LD      HL,MSPEC ; use Special mou
        LD      A,E     ; Mouse.X
        LD      C,#37   ;make "SCF" -> R_D
        OR      A
        JR      Z,RT_OK ; if X=0, then use
        LD      HL,MOUSE ; switch to use S
        DEC     E       ; else: we have to
        LD      A,E
        AND     #07     ; never draw secon
        CP      #03     ; used by mouse sp
        JR      C,RT_OK
        LD      A,E

        CP      #F8     ; check if we've t
        JR      NC,RT_OK
        SET     7,C     ;"OR A" (to reset
RT_OK   LD      A,C
        LD      (RDISABL),A
        DEC     D
        LD      A,#09
        JP      P,Y_OK
        INC     D
;       INC     HL
        DEC     A
Y_OK    LD      (MMASK+1),HL    ; set mask
        LD      BC,#0009
        ADD     HL,BC
        LD      (MIMAGE+1),HL   ; set spri
        LD      B,A
        EX      DE,HL
        CALL    PIX2AD

        LD      (MXSH+#01),A
        LD      (MADDR+#01),HL
        LD      A,L
        AND     %11100000 ;#E0
        CP      %11100000
        JR      NZ,ALLOW9
        LD      A,H
        AND     %11111000       ;#F8
        CP      %01010000       ;#50
        JR      NZ,ALLOW9
        XOR     H
        SUB     8
        NEG 
        LD      B,A
ALLOW9  LD      A,B
        LD      (STRS+1),A
        RET 
CHECKM


M_SOST  LD      A,#00
        LD      B,0
        OR      A
        JR      NZ,NO_MOUSE_KEY
;мышь есть

        LD      BC,#FADF        ; ���� ��
        IN      A,(C)
        CPL 
        LD      (ROLLER+1),A
        AND     #03     ; �모�뢠�� ��,
        LD      B,A
;       LD      (#C800),A

NO_MOUSE_KEY

        LD      A,#7F   ; SPACE key.
        IN      A,(#FE) ; SPACE key.
        CPL 
        AND     1
        RLA 
        LD      C,A

        LD      A,#EF   ; 0     key.
        IN      A,(#FE) ; 0     key.
        CPL 
        AND     1
        RLA 
        OR      C
        LD      C,A

        LD      A,#BF   ; 0     key.
        IN      A,(#FE) ; 0     key.
        CPL 
        AND     1
        RLA 
        OR      C
        LD      C,A
DUL
        LD      A,(MOUSEFLAGS)
        AND     %11111000
;       AND     #FC     ; �모�뢠�� ����
;������ --- ᥩ�� �� ������� �� ���묨
        OR      B
        OR      C       ; ������� ��������
;� ������ SPACE.
        LD      (MOUSEFLAGS),A

;       LD      A,(MOUSEFLAGS)
        AND     3   ;2
LAST_B1 LD      B,0
        LD      (LAST_B1+1),A
        CP      B
        JR      Z,EXIT_1        ; ������ �
;� �������� ᢮��� ���ﭨ�.
        BIT     0,A
        JR      NZ,LI_0         ; ����� ��
        BIT     1,A
        JR      NZ,LI_0                  ;
        BIT     2,A
        JR      Z,EXIT_1

;�� ���饭�, � �� �����.
LI_0    XOR     A
        RET 
EXIT_1:

        LD      A,(M_SOST+1)
        OR      A
        JR      NZ,KBD_MOUSE

        ;
        ; Kempston mouse checkINg.
        ;
        LD      BC,#FBDF
        LD HL,(KMXY_PREV)
        LD      DE,(MXY+1)      ; ⥪�騥
;���न���� ����� ���.
        IN A,(C) ;���᫥��� X
        LD      (KMXY_PREV),A
        SUB     L
        JR Z,X_DONE     ; �᫨ ����� ����
;���� ࠢ�� ��ன
        JP P,ADD_X      ; �᫨ ����� ����
;���� ����� ��ன
        ADD A,E
        JR C,SET_X      ; �᫨ ��誠 �� ��
;諠 �� ����� �࠭��� ��࠭�
        XOR A           ; ��ࠢ������ ���
;� �� ����� �࠭�� ��࠭�
        JR X_DONE
ADD_X   ADD A,E
        JR C,X_OUT_R
        CP 255          ;max X
        JR C,SET_X
X_OUT_R LD      A,255   ;max X
SET_X   LD      E,A
X_DONE  LD      B,#FF ;���᫥��� Y
        IN      A,(C)
        NEG     ; kempston mouse �뤠�� ��
; ���� ������஢���� ���न����,
                ; ���⮬�, �⮡� �������
;��ଠ���, �������㥬.
        LD      (KMXY_PREV+1),A
        SUB     H       ; ������ �� �����
; ���न���� �����.
        JR      Z,XY_DONE
        JP      P,Y_ADD
        ; ����稭� ���饭�� ����⥫쭠
;.
        ADD     A,D
        LD      B,A     ; b 㦥 �� �㦥�,
;�ᯮ��㥬 ��� ��� ����.
        SUB     D
        LD      A,B
        JP      C,Y_DONE
        XOR     A
        JR      Y_DONE
Y_ADD   ; ����稭� ���饭�� ������⥫쭠
;.
        ADD     A,D
        JR      C,Y_OUT_D
        CP      191             ;max Y
        JR      C,Y_DONE
Y_OUT_D LD      A,191
Y_DONE  LD      D,A
XY_DONE
        LD      HL,(MXY+1)
        OR      A
        SBC     HL,DE
        JR      Z,KBD_MOUSE
        EX      DE,HL
        LD      A,1
        OR      A
        RET 

KMXY_PREV       DEFW    0

KBD_MOUSE
        ;
        ; "��������ୠ� ����".
        ;

        ; GoINg to fill a byte with bits correspondINg to
        ; all four movement directions.
        ; Format: (Right,Left,Up,Down)

        LD      B,#FF

        CALL    OPQA
        LD      A,B
        CP      #FF
        JR      NZ,M_CONT

        LD      B,#FF
        CALL    SIN_1
        LD      A,B
        CP      #FF
        JR      NZ,M_CONT
        RET 

SIN_1
        ;%1111
        ; DOWN
        ;  UP
        ;   LEFT
        ;    RIGHT

        LD      A,#EF
        IN      A,(#FE)
        CPL 

        RLA 
        RLA 
        RLA 
        RLA 
        RL      B
        RLA 
        RL      B
        RLA 
        RL      B
        RLA 
        RL      B
        RET 

OPQA
        LD      A,#DF
        IN      A,(#FE) ;Right and left: "O" and "P".
        RRA 
        RL      B
        RRA 
        RL      B
        LD      A,#FB
        IN      A,(#FE) ;Up: "Q"
        RRA 
        RL      B
        LD      A,#FD
        IN      A,(#FE) ;Down: "A"
        RRA 
        RL      B
        RET 


M_CONT
        LD      HL,(MXY+1)  ; H=Mouse.Y, L=Mouse.X
        LD      D,H             ; Copy coords to DE.
        LD      E,L
M_STEP  LD      C,#01
        RR      B
        JR      C,DOWN_OK       ; JR if no down movement found.
        LD      A,H
        ADD     A,C
        CP      #BF
        JR      C,REST_1
        LD      A,#BF
REST_1  LD      H,A
DOWN_OK RR      B
        JR      C,UP_OK ;No up movement.
        LD      A,H
        SUB     C
        JR      NC,REST_2
        XOR     A
REST_2  LD      H,A
UP_OK   RR      B
        JR      C,LEFT_OK ;No left movement
        LD      A,L
        SUB     C
        JR      NC,REST_3
        XOR     A
REST_3  LD      L,A
LEFT_OK RR      B
        JR      C,RITE_OK ;No right movement
        LD      A,L
        ADD     A,C
        JR      NC,REST_4
UNDO_1  LD      A,#FF
REST_4  LD      L,A
RITE_OK OR      A
        SBC     HL,DE           ; New_coords-OLD_coords
        ADD     HL,DE           ; RestoreNew_coords if changed.
        EXX 
        LD      HL,M_STEP+#01
ACCCNT  LD      A,#00           ; Mouse acceleration counter.
        JR      NZ,MOUSE_MOVED  ; JR if any movement detected.
        LD      (HL) ,#01        ; else reset mouse speed to 1.
        XOR     A       ; Set Z flag - "mouse wasn't moved".
        EXX 
        RET 

MOUSE_MOVED
        INC     A
ACCDEL  CP      #0A             ; Mouse acceleration delay.
        JR      NZ,ALLDONE      ; JR if no STEP INcrease needed.
        LD      A,(HL)           ; get mouse step and
        INC     A               ;   INcrease it.
MAXSTEP CP      #05             ; check if max step val reached.
        JR      Z,FAIL_1
        LD      (HL) ,A          ; Set new mouse step.
FAIL_1  XOR     A
ALLDONE LD      (ACCCNT+#01),A
        LD      A,1
        OR      A
        EXX 
        RET 
SNAPKEMPSTONMOUSE
        LD      BC,#FBDF
        IN      A,(C)
        LD      (KMXY_PREV),A
        LD      B,#FF
        IN      A,(C)
        LD      (KMXY_PREV+1),A
        RET 


PIX2AD

        LD      A,H     ; y coord.
        AND     A       ; reset carry flag;.
        RRA 
        SCF 
        RRA 
        AND     A
        RRA 
        XOR     H
        AND     #F8
        XOR     H
        LD      D,A
        LD      A,L     ; x coord.
        RLCA 
        RLCA 
        RLCA 
        XOR     H
        AND     #C7
        XOR     H
        RLCA 
        RLCA 
        LD      E,A
        LD      A,L     ; x coord.
        AND     #07     ; get remainder of integer division by 7 ( bit=x%7 )
        EX      DE,HL
        EX      AF,AF'
        LD      A,H
        ADD     A,#C0-#40
        LD      H,A
        EX      AF,AF'
        RET 

;DOWNPIX
;       INC     H
;       LD      A,H
;       AND     #07
;       RET     NZ
;       LD      A,L
;       ADD     A,#20
;       LD      L,A
;       RET     C
;       LD      A,H
;       SUB     #08
;       LD      H,A
;       RET

MOUSE
        INCBIN  "inc/MouseSprite.C"     ;36 BYTES
;        DEFS    128
;VARS    DEFS    128

MOUSEFLAGS      NOP             ; 䫠��, �
POINTEDITEM     NOP             ; ����� ��

MOUSM   EQU     MOUSE
MOUSS   EQU     MOUSM+#0009
MSPEC   EQU     MOUSS+#0009
M0MASK  EQU     MSPEC
M0SPR   EQU     MSPEC+#0009

;MENUITEM_LEAVEOPENED    EQU     0
;MENUITEM_OPENCHILD      EQU     1
;MENUITEM_CALLSUB        EQU     2
;BIT_LEAVEOPENED EQU     0
;BIT_OPENCHILD   EQU     1
;BIT_CALLSUB     EQU     2

GETPOINTEDITEM



CURMENU LD      HL,MENU         ; ���� �
        LD      DE,(MXY+1)      ; Current mous
        LD      A,D
        CP      #40
        JR      C,TCD_1
        LD      HL,MENU2
TCD_1
        LD      A,D
        CP      #88
        JR      C,TCD_3
        LD      HL,MENU3
TCD_3
        LD      A,E
        CP      #CF     ;#D4
        JR      C,TCD_2
        LD      HL,MENU_F

TCD_2
CURM1   LD      (CURM2+1),HL
CURM2   LD      HL,#0000
        LD      B,(HL)           ; menu si
        INC     HL      ; Skip to the firs
        LD      C,1             ; Records
CK_NEXT
        PUSH    BC
        PUSH    HL
        LD      BC,7    ;6
                        ;gs byte to determine record size.
        LD      A,E
        SUB     (HL)             ; SUB Region.X
        INC     HL
        JR      C,MISSED
        SUB     (HL)             ; SUB Region.W
        INC     HL
        JR      NC,MISSED
        LD      A,D
        SUB     (HL)
        INC     HL
        JR      C,MISSED
        SUB     (HL)
        JR      NC,MISSED
        POP     HL
        POP     BC
        LD      A,C
        RET 
MISSED  POP     HL
        ADD     HL,BC
        POP     BC
        INC     C       ; increase item number.
        DJNZ    CK_NEXT
        XOR     A
        RET 

;=========================================
;======================================
;
; A=new active item (is to be inverted).
;
SHOWACTIVE
        PUSH    AF
        LD      A,B
        OR      A
        JR      Z,PREVIOUS_OK   ; ��� ��;����� ������� �� ���ᢥ祭.
        LD      HL,(CURITEMXY)
        LD      BC,(CURITEMWH)
        LD      A,B     ; �᫨ HW --- �㫥;��, � ��䨣 ������ ������஢���.
        OR      C       ; ��� ����� ���� �;㫥�묨 ⮫쪮 � ��砫� ࠡ���,
        CALL    NZ,INVERT       ; ���� ��; ��楤�� �� �� ࠧ� �� ��뢠����.
PREVIOUS_OK
        POP     AF
        LD      (ACTITEM+1),A
        OR      A
        RET     Z
        CALL    GETRECADDR
;       INC     HL
        LD      E,(HL)
        INC     HL
        LD      C,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        LD      B,(HL)
        EX      DE,HL
        LD      (CURITEMXY),HL
        LD      (CURITEMWH),BC
        JP      INVERT

CURITEMXY       DEFW    0
CURITEMWH       DEFW    0

GETRECADDR
        LD      HL,(CURM2+1)
        INC     HL
        DEC     A
        RET     Z       ; ��� �� � ��諨 �;��� ���� �㭪�.
        LD      B,A     ; �� �㤥� ����;�.
        LD      D,0     ; ����� ����� ��;��� ����� 255.
NEXT_ITEM
        LD      E,7     ;6; minimum length o
                        ;f menu item record.
        ADD     HL,DE
        DJNZ    NEXT_ITEM
        RET 

;=========================================
;======================================
;
;       HL:     H=y, L=x
;       BC:     B=height,C=width
;
OLD_INV LD      HL,(CURITEMXY)
        LD      BC,(CURITEMWH)
INVERT
        LD      A,B
        LD      (INVHGT+1),A
        CALL    PIX2AD  ;A:=8-B_left=Xshif
;t
        LD      E,A
        CALL    GETMASK
        CPL 
        LD      D,A     ;D=XORmask_left
        LD      A,E     ;A=8-B_left=Xshift
        ADD     A,C
        SUB     #08     ;A:=B_middle+B_rig
;ht
        JR      C,NARROW
        LD      E,A
        AND     #F8     ;A=B_middle
        LD      C,A
        SRL     C
        SRL     C
        SRL     C
        XOR     E       ;A=B_right
        CALL    GETMASK
        LD      E,A
DO_INV
INVHGT  LD      B,#27
INV_STR PUSH    BC
        PUSH    HL
        LD      A,D
        XOR     (HL)
        LD      (HL) ,A
        INC     L
        LD      A,C
        OR      A
        JR      Z,INV_RT
        LD      B,A
INV_NXT LD      A,(HL)
        CPL 
        LD      (HL) ,A
        INC     L
        DJNZ    INV_NXT
INV_RT  LD      A,E
        OR      A
        JR      Z,INV_OK
        XOR     (HL)
        LD      (HL) ,A
INV_OK  POP     HL
        CALL    DOWNPIX
        POP     BC
        DJNZ    INV_STR
        RET 
NARROW  ADD     A,#08
        CALL    GETMASK
        AND     D
        LD      D,A
        XOR     A
        LD      C,A
        LD      E,A
        JR      DO_INV

GETMASK OR      A
        RET     Z
        LD      B,A
        XOR     A
MKMASK  SCF 
        RRA 
        DJNZ    MKMASK
        RET 


QUANT1  EQU     (MENU_1E-MENU_1S)/7

MENU
        DEFB    QUANT1  ;KOL ZAPISEYY

MENU_1S

        ;SEAR SONG
;       DEFB    3,37,0,8      ; X W Y H
;       DEFW    NO_FN
;       DEFB    #00

        ;SEAR PACK
;       DEFB    3,37,8,8      ; X W Y H
;       DEFW    NO_FN
;       DEFB    #00

        ;SEAR FULL
;       DEFB    3,37,16,8     ; X W Y H
;       DEFW    NO_FN
;       DEFB    #00

        ;SEAR NEXT
        DEFB    3,37,24,8     ; X W Y H
        DEFW    NEXT_SEARCH
        DEFB    #00

        ;SEAR TEXT
        DEFB    3,37,32,8     ; X W Y H
        DEFW    TEXT_SEARCH
        DEFB    #05+80

;       ;SEAR -------
;       DEFB    3,37,40,8     ; X W Y H
;       DEFW    NO_FN
;       DEFB    #00

        ;SONG   1/256
        DEFB    3,15*4,0,8     ; X W Y H
        DEFW    SONG_MODE
        DEFB    #00

        ;PACK   1/256
        DEFB    3,15*4,8,8     ; X W Y H
        DEFW    PACK_MODE
        DEFB    #00

        ;LENG   YES/NOP
;       DEFB    43,20,16,8    ; X W Y H
;       DEFW    MODE_ADDL
;       DEFB    #00

        ;LASF   YES/NOP
;       DEFB    43,20,24,8    ; X W Y H
;       DEFW    LAST_MODE
;       DEFB    #00

        ;VIEW   YES/NOP
        DEFB    43,20,32,8    ; X W Y H
        DEFW    VIEW_MODE
        DEFB    #00

        ;FULL   YES/NOP SONG
        DEFB    80,19,0,8     ; X W Y H
        DEFW    FULL_SONG
        DEFB    #00

        ;FULL   YES/NOP PACK
        DEFB    80,19,8,8     ; X W Y H
        DEFW    FULL_PACK
        DEFB    #00

        ;ASMP   YES/NOP
        DEFB    80,19,16,8    ; X W Y H
        DEFW    ASM_MODE
        DEFB    #00

        ;ADDL   YES/NOP
;       DEFB    80,19,24,8    ; X W Y H
;       DEFW    ADD_MODE
;       DEFB    #00

        ;PFRQ   OLD FIX YOU
;       DEFB    80,19,32,8    ; X W Y H
;       DEFW    PRT_FRQ
;       DEFB    #00

        ;SMOD
;       DEFB    80,19,40,8    ; X W Y H
;       DEFW    SORTER_MODE
;       DEFB    #00

        ;PLAY
        DEFB    119,17,0,8    ; X W Y H
        DEFW    PLAY_ON
        DEFB    30

        ;STOP
        DEFB    119,17,8,8    ; X W Y H
        DEFW    PLAY_OFF                ;переделал в тригер, теперь одна кнопка S управляет
        DEFB    30

;        ;FAST
;        DEFB    119,17,16,8   ; X W Y H
;        DEFW    PLAY_FAST
;        DEFB    14

        ;INIT
        DEFB    119,17,16,8   ; X W Y H
        DEFW    PLAY_INIT
        DEFB    18

        ;ANALIZE
;       DEFB    115,25,32,8   ; X W Y H
;       DEFW    ANALIZE
;       DEFB    #00

        ;SORTER
;       DEFB    115,25,40,8   ; X W Y H
;       DEFW    NO_FN
;       DEFB    #00

        ;NAME:
        DEFB    144,19,0,8    ; X W Y H
        DEFW    INP_NAME
        DEFB    #08

        ;SAVE MUSIC
        DEFB    144,40,16,8    ; X W Y H
        DEFW    SAVE_MUSIC
        DEFB    30+80

        ;SAVE TABLE
 ;      DEFB    144,40,16,8   ; X W Y H
;       DEFW    NO_FN
;       DEFB    #00

        ;SAVE WORK
        DEFB    144,36,24,8   ; X W Y H
        DEFW    SAVE_WORK
        DEFB    30+40

        ;SAVE SETUP
        DEFB    144,40,32,8   ; X W Y H
        DEFW    SAVE_SETUP
        DEFB    #00

        ;COPY ->A B C D
        DEFB    144,19,40,8    ; X W Y H
        DEFW    COPY_MODE_D
        DEFB    #00


        ;SAVE AUTO
;       DEFB    144,36,40,8   ; X W Y H
;       DEFW    NO_FN
;       DEFB    #00

        ;P: YES/NOP
        DEFB    144,43,8,8     ; X W Y H
        DEFW    PLAYER_MODE
        DEFB    34+80

        ;TABLE
;       DEFB    187,21,16,8   ; X W Y H
;       DEFW    NO_FN
;       DEFB    #00

        ;FILES
;       DEFB    187,21,24,8   ; X W Y H
;       DEFW    NO_FN
;       DEFB    #00

        ;LOAD
        DEFB    187,21,32,8   ; X W Y H
        DEFW    PLAY_MUSIC
        DEFB    25

        ;UP
        DEFB    187,17,48,8   ; X W Y H
        DEFW    TABLE_UP
        DEFB    #0B+40

        ;DOWN
        DEFB    187,17,56,8   ; X W Y H
        DEFW    TABLE_DOWN
        DEFB    #03+40

MENU_1E




;       +80 WITH SYMBOL SHIFT
;       +40 WITH CAPS   SHIFT

;1-36 2-28 3-20 4-12 5-4 6-3 7-11 8-19 9-27 0-35 EXT-254 EN-33
;Q-37 W-29 E-21 R-13 T-5 Y-2 U-10 I-18 O-26 P-34 A-38 S-30
;D-22 F-14 G-6 H-1 J-9 K-17 L-25 Z-31 X-23 C-15 V-7 B-0 N-8
;M-16 SP-32



MENU2
        DEFB    QUANT2  ;KOL ZAPISEYY

MENU_2S
        ;DISK
        DEFB    187,21,64,8   ; X W Y H
        DEFW    CATALOGUE
        DEFB    13

        ;DRIVE A
        DEFB    187,21,72,8   ; X W Y H
        DEFW    DRIVE_A
        DEFB    36

        ;DRIVE B
        DEFB    187,21,80,8   ; X W Y H
        DEFW    DRIVE_B
        DEFB    28

        ;DRIVE C
        DEFB    187,21,88,8   ; X W Y H
        DEFW    DRIVE_C
        DEFB    20

        ;DRIVE D
        DEFB    187,21,96,8   ; X W Y H
        DEFW    DRIVE_D
        DEFB    12

        ;MASK FILE
;       DEFB    187,21,104,8  ; X W Y H
;       DEFW    NO_FN
;       DEFB    #00

        ;NAME SONG
        DEFB    3,20,72,8     ; X W Y H
        DEFW    NAME_SONG
        DEFB    8+80

        ;AUTHOR SONG
        DEFB    3,20,80,8     ; X W Y H
        DEFW    AUTOR_SONG
        DEFB    38+80

        ;INFO SONG
;       DEFB    3,20,96,8     ; X W Y H
;       DEFW    NO_FN
;       DEFB    #00

        ;INPUT SEARCH TEXT
        DEFB    3,20,104,8    ; X W Y H
        DEFW    INP_STRING
        DEFB    #05

        ;HRS
        DEFB    3,13,112,8    ; X W Y H
        DEFW    MSK_HRS
        DEFB    #00

        ;HRM
        DEFB    3,13,120,8    ; X W Y H
        DEFW    MSK_HRM
        DEFB    #00

        ;HRP
        DEFB    23,13,112,8   ; X W Y H
        DEFW    MSK_HRP
        DEFB    #00

        ;RIP
;        DEFB    23,13,120,8   ; X W Y H
;        DEFW    MSK_RIP
;        DEFB    #00

        ;CC3
        DEFB    43,13,112,8   ; X W Y H
        DEFW    MSK_CC3
        DEFB    #00

        ;DSQ
        DEFB    43,13,120,8   ; X W Y H
        DEFW    MSK_DSQ
        DEFB    #00

        ;ZIP
 ;      DEFB    63,13,112,8   ; X W Y H
;       DEFW    MSK_ZIP
;       DEFB    #00

        ;LZS
        DEFB    63,13,120,8   ; X W Y H
        DEFW    MSK_LZS
        DEFB    #00

        ;ESV
        DEFB    83,13,112,8   ; X W Y H
        DEFW    MSK_ESV
        DEFB    #00

        ;GAM
        DEFB    83,13,120,8   ; X W Y H
        DEFW    MSK_GAM
        DEFB    #00

        ;TRS
        DEFB    103,13,112,8  ; X W Y H
        DEFW    MSK_TRS
        DEFB    #00

        ;CC4
        DEFB    103,13,120,8  ; X W Y H
        DEFW    MSK_CC4
        DEFB    #00

        ;MSP
        DEFB    123,13,112,8  ; X W Y H
        DEFW    MSK_MSP
        DEFB    #00

        ;PCD
        DEFB    123,13,120,8  ; X W Y H
        DEFW    MSK_PCD
        DEFB    #00

        ;---
;       DEFB    143,13,112,8  ; X W Y H
;       DEFW    NO_FN
;       DEFB    #00

        ;---
;       DEFB    143,13,120,8  ; X W Y H
;       DEFW    NO_FN
;       DEFB    #00


MENU_2E

QUANT2  EQU     (MENU_2E-MENU_2S)/7


MENU3
        DEFB    QUANT3  ;KOL ZAPISEYY

MENU_3S

        ;STPro
        DEFB    3,12*8-4,136,8   ; X W Y H
        DEFW    MSK_STPn
        DEFB    #00

        ;PSC
        DEFB    3,12*8-4,144,8    ; X W Y H
        DEFW    MSK_PSC
        DEFB    #00

        ;ASC Sound Master
        DEFB    3,12*8-4,144+8,8  ; X W Y H
        DEFW    MSK_ASM
        DEFB    #00

        ;GTR
        DEFB    3,12*8-4,144+16,8    ; X W Y H
        DEFW    MSK_GTR
        DEFB    #00

        ;PSM
        DEFB    3,12*8-4,144+16+8,8    ; X W Y H
        DEFW    MSK_PSM
        DEFB    #00

        ;PRO-Tracker
        DEFB    107,10*8-4,136,8   ; X W Y H
        DEFW    MSK_PRT
        DEFB    #00

        ;FST
        DEFB    107,10*8-4,144,8    ; X W Y H
        DEFW    MSK_FST
        DEFB    #00

        ;STRn
        DEFB    107,10*8-4,144+8,8   ; X W Y H
        DEFW    MSK_STRn
        DEFB    #00

        ;SQT
        DEFB    107,10*8-4,144+16,8    ; X W Y H
        DEFW    MSK_SQT
        DEFB    #00

        ;TRACK
        DEFB    159,8,184,8   ; X W Y H
        DEFW    INP_TRACK
        DEFB    #00

        ;SECTOR
        DEFB    183,8,184,8   ; X W Y H
        DEFW    INP_SECTOR
        DEFB    #00


MENU_3E

QUANT3  EQU     (MENU_3E-MENU_3S)/7


MENU_F
        DEFB    QUANT_F ;KOL ZAPISEYY

MENU_FS
        ;FILES TABLE
        DEFB    208,48,8,8    ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,16,8   ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,24,8   ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,32,8   ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,40,8   ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,48,8   ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,56,8   ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,64,8   ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,72,8   ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,80,8   ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,88,8   ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,96,8   ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,104,8  ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,112,8  ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,120,8  ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,128,8  ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,136,8  ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,144,8  ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,152,8  ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,160,8  ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,168,8  ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00

        DEFB    208,48,176,8  ; X W Y H
        DEFW    SEL_FILE
        DEFB    #00


MENU_FE

QUANT_F EQU     (MENU_FE-MENU_FS)/7


MAKE_FILES_QUANT

        LD      A,(QUANT_FILE)
        OR      A
        RET     Z

CUR_CAT_PAGE
        LD      B,#00
        CP      23     ;31
        JR      C,MAKE_FT_2;1
        SUB     B
        CP      23      ;31
        JR      C,MAKE_FT_2
MAKE_FT_1
        LD      A,QUANT_F
MAKE_FT_2
        LD      (MENU_F),A
        RET 

SHOW_MASK_PACK
        LD      A,(MODE_FPACK)
        LD      HL,BUF_COP
        OR      A
        JR      NZ,SMP
        LD      HL,MASK_PACKER
SMP     LD      DE,#040E
        LD      B,7
        XOR     A
        LD      (TRT+1),A
;       EI
;       HALT
        CALL    SHOW
        LD      DE,#040F
        LD      B,7
;       EI
;       HALT
        CALL    SHOW
        JP      SHM1


SHOW_MASK_EDIT
        LD      A,(MODE_FSONG)
        LD      HL,BUF_COP
        OR      A
        JR      NZ,SME

        LD      HL,MASK_EDITOR
SME     LD      DE,#1811
        LD      B,5
        LD      A,1
        LD      (TRT+1),A
        CALL    SHOW
        LD      DE,#2e11
        LD      B,4
        CALL    SHOW
        JP      SHM1

;        LD      DE,#1D11
;        LD      B,7
;        CALL    SHOW
;        LD      DE,#2C11
;        LD      B,3
;        CALL    SHOW
;        JP      SHM1

SHOW    EXX 
        CALL    HIDE1
        EXX 
        PUSH    DE
        EXX 
        POP     DE
        EXX 
SHOW2   LD      A,(HL)
        INC     HL
        EXX 
;       LD      HL,TPLUS
        OR      A
        LD      A,#7F
        JR      NZ,TPLUS1
;       LD      HL,TMINUS
        LD      A," "
TPLUS1
;       PUSH    DE
;       CALL    PRFROM
;       LD      A,(HL)
        CALL    LL8351
;       POP     DE
TRT     LD      A,#00
        OR      A
        JR      Z,SSA
        INC     E
        JR      SSB
SSA     LD      A,5
        ADD     A,D
        LD      D,A
SSB     EXX 
        DJNZ    SHOW2
        RET 

;TPLUS  DEFB    #7F,#A0 ;+
;TMINUS DEFB    " ",#A0

MSK_STPn
;        LD      HL,MASK_EDITOR+#00
        xor a
        JR      MASK_EDT
MSK_PSC
;        LD      HL,MASK_EDITOR+#01
        ld a,1
        JR      MASK_EDT
MSK_ASM
;        LD      HL,MASK_EDITOR+#02
        ld a,2
        JR      MASK_EDT
MSK_GTR
;        LD      HL,MASK_EDITOR+#03
        ld a,3
        JR      MASK_EDT
MSK_PSM
;        LD      HL,MASK_EDITOR+#04
        ld a,4
        JR      MASK_EDT
MSK_PRT
;        LD      HL,MASK_EDITOR+#05
        ld a,5
        JR      MASK_EDT
MSK_FST
;        LD      HL,MASK_EDITOR+#06
        ld a,6
        JR      MASK_EDT
MSK_STRn
;        LD      HL,MASK_EDITOR+#07
        ld a,7
        JR      MASK_EDT
MSK_SQT
;        LD      HL,MASK_EDITOR+#08
        ld a,8
;        JR      MASK_EDT

MASK_EDT
        LD      HL,MASK_EDITOR
        add a,l
        ld l,a
        LD      A,(MODE_FSONG)
        OR      A
        RET     NZ
        LD      A,(HL)
        CPL 
        LD      (HL),A
        JP      SHOW_MASK_EDIT

MSK_HRS
;        LD      HL,MASK_PACKER+#00
        xor a
        JR      EDIT_MASK
MSK_HRM
;        LD      HL,MASK_PACKER+#07
        ld a,7
        JR      EDIT_MASK
MSK_HRP
;        LD      HL,MASK_PACKER+#01
        ld a,1
        JR      EDIT_MASK
;MSK_RIP
;        LD      HL,MASK_PACKER+#08
;        JR      EDIT_MASK

MSK_CC3
;        LD      HL,MASK_PACKER+#02
        ld a,2
        JR      EDIT_MASK
MSK_DSQ
;        LD      HL,MASK_PACKER+#09
        ld a,9
        JR      EDIT_MASK
MSK_ZIP
;        LD      HL,MASK_PACKER+#03
        ld a,3
        JR      EDIT_MASK
MSK_LZS
;        LD      HL,MASK_PACKER+#0A
        ld a,10
        JR      EDIT_MASK
MSK_ESV
;        LD      HL,MASK_PACKER+#04
        ld a,4
        JR      EDIT_MASK
MSK_GAM
;        LD      HL,MASK_PACKER+#0B
        ld a,11
        JR      EDIT_MASK
MSK_TRS
;        LD      HL,MASK_PACKER+#05
        ld a,5
        JR      EDIT_MASK
MSK_CC4
;        LD      HL,MASK_PACKER+#0C
        ld a,12
        JR      EDIT_MASK
MSK_MSP
;        LD      HL,MASK_PACKER+#06
        ld a,6
        JR      EDIT_MASK
MSK_PCD
;        LD      HL,MASK_PACKER+#0D
        ld a,13

EDIT_MASK
        LD      HL,MASK_PACKER
        add a,l
        ld l,a

        LD      A,(MODE_FPACK)
        OR      A
        RET     NZ
        LD      A,(HL)
        CPL 
        LD      (HL),A
        JP      SHOW_MASK_PACK



PLAY_ON 
        LD      A,(PLAY_SOST+1)
        OR      A
        jr z,play_off
        cpl
        LD      (PLAY_SOST+1),A
        LD      A,8
        CALL    COMMAND
        jp    FX_ON
;        RET 
PLAY_OFF
        xor a
play_off
        cpl
        LD      (PLAY_SOST+1),A
        LD      A,9
        CALL    COMMAND
        jp    FX_OFF2
;        RET 


PLAY_INIT
        CALL    FX_OFF
        CALL    INIT_M
        JP      INT_ON


;COMPILER
;INCBIN "COMPILER.C"

;INCLUDE "TAB_MOUS.H",#18
;INCLUDE "CATALOG.H"
        
END_MAIN
        ORG     FNT,7   ;fa00
        INCBIN  "inc/FONT6421.C"

;------------------------------------------------------
;BANK #00 IN SCREEN AREA
;------------------------------------------------------

        ORG     #8000     ;#8000  ,0
SYSTEM_START
        DISP    TOSYS

INP_BF  DEFS    6,#A0
ADRR_T  DEFW    #0000
BUF_COP DEFS    14,#FF

LIB_F   DEFB    #00
        ;#00 - LIBRARY NOT LOADED
        ;1   - 1 RAZ 128 ILI MENSHE
        ;2   - 2 RAZA 128 ILI MENSHE 256
        ;3 .......
NX_TRLIB
        DEFW    0        ;NEXT LIBRARY TRACK&SECTOR
Q_MSL   DEFW    0        ;MUSICS IN LIBRARY
FLIBTR  DEFW    0        ;FIRST TRK&SEC OF LIBRARY
TYPE_PAC
        DEFB    0
;0 -LZS
;1 -CC4
;2 -CC3
;3 -TRS
;4 -MSP
;5 -ESV
;6 -GAM
;7 -PCD1
;8 -PCD2
;9 -HRM
;A -HRS1
;B -HRS2.1
;C -HRS2.2 (ZX-AMP LIBRARY)

;M_CHAN  DEFB    #FF
                ;CHANEL MASK
                ;0=1 A
                ;1=1 B
                ;2=1 C
                ;3=1 D
                ;4=1 E

;----------------------------

;MODE_SAVE
;        DEFB    #00
        ;0-SONG
        ;1-TABL
        ;2-DECO
        ;3-AOTO
MODE_PLAYER
        DEFB    #00
        ;0-NO
        ;1-YES
MODE_LOAD
        DEFB    #FF
        ;0-NO           ;для отключения алгоритма загрузки в упакованных данных. нужно для работы анализа в библиотеке.
        ;1-YES
;MODE_ADD
;        DEFB    #00
        ;0-NO
        ;1-YES
MODE_ASM
        DEFB    #00
        ;0-NO
        ;1-YES
;MODE_LAST
;        DEFB    #00
        ;0-NO
        ;1-YES
MODE_SONG
        DEFB    #00
        ;0- 1
        ;1-256
MODE_PACK
        DEFB    #01
        ;0- 1
        ;1-256

MODE_COPY_D             ;DESTINATION
        DEFB    #00
        ;0-A
        ;1-B
        ;2-C
        ;3-D
MODE_VIEW               ;DESTINATION
        DEFB    #01
        ;0 DEC
        ;1 HEX

;ADDL_MODE               ;DESTINATION
;        DEFB    #00
        ;0 NO
        ;1 YES

MODE_FPACK
        DEFB    #01
MODE_FSONG
        DEFB    #01

MASK_EDITOR
        DEFB    #00     ;STPro  ;0
        DEFB    #00     ;PSC    ;1
        DEFB    0       ;ASM    ;2
        DEFB    0       ;GTR    ;3
        DEFB    0       ;PSM    ;4
        DEFB    0       ;PROTracker    ;5
        DEFB    0       ;FastTracker    ;6
        DEFB    #00     ;SoundTracker   ;7
        DEFB    #00     ;SQ-Tracker   ;8


MASK_PACKER

        DEFB    #FF     ;HRS    ;0
        DEFB    #00     ;HRP
        DEFB    #00     ;CC3    ;2
        DEFB    #00     ;ZIP
        DEFB    #00     ;ESV    ;4
        DEFB    #00     ;TRS
        DEFB    #00     ;MSP    ;6
        DEFB    #00     ;HRM    ;7
        DEFB    #00     ;RIP
        DEFB    #00     ;DSQ    ;9
        DEFB    #00     ;LZS
        DEFB    #00     ;GAM    ;B
        DEFB    #00     ;CC4
        DEFB    #00     ;PCD    ;D

BUF_FX  DEFS    16

TRK_F   DEFB    #00
SEC_F   DEFB    #00

CRND    DEFB    " :",#A0

DEC_TYPE        DEFS    3     ;TYPE FOR MUSIC DECOMPILER

CUR_EDITOR
        DEFB    #00

NEXT_MODE
        DEFB    #00
SNT_MUS
        DEFB    #00

MUSIC_OK_FROM
        DEFW    #0000 ;� ����� ������ ���.
MUSIC_OK_FREE
        DEFW    #0000 ;����� ������ ������

EDITOR2 DEFS    LENSA,0
;       DEFB    #A0

EDITOR  DEFS    LENSA," "
        DEFB    #A0

NAME_P  DEFB    9,6
NAME_S  DEFS    NAME_LENSA,32
        DEFB    #A0
AUTOR_P DEFB    10,6
AUTOR   DEFS    LENSA,32
        DEFB    #A0

OTK_KD  DEFW    #0000
KOLKOL  DEFW    #0000
TO_KUD  DEFW    #0000

STRING
        DEFS    16,"*"
;        DEFB    #1F
        DEFB    #A0

GO_LEN  DEFB    #00
AED_DP  DEFW    #0000
LEN_SER DEFW    #4000
ADR_SER DEFW    load_buffer
TRKSC   DEFW    #0000
LEN_LD  DEFB    #00
ADR_LD  DEFW    #0000
ADR_LD2 DEFW    #0000
F_LEN_OST
        DEFB    #00
LENGHT  DEFW    #0000

RED_AD  DEFW    #0000   ;REAL ADDRESS READING
LEN_AD  DEFW    #0000   ;REAL LENGTH READING
FRMS    DEFW    #0000   ;SEARCH FRMS
LENGTH  DEFW    #0000   ;SEARCH LENGTH
PACK_IX DEFW    #0000   ;ADR CONT PACK
PACK_BC DEFW    #0000   ;LEN CONT PACK
MUS_IX  DEFW    #0000   ;ADR CONT SONG
MUS_BC  DEFW    #0000   ;LEN CONT SONG
CNT_BC  DEFW    #0000   ;LEN CONT SONG
ASM_NM  DEFW    #0000

MUS_LEN DEFW    #0000
MUS_LEN2        DEFW    #0000
NAME2   DEFB    "        . "
        DEFS    4
F_LEN   DEFB    0
F_SEC   DEFB    0
F_TRK   DEFB    0
DUB_TRK DEFW    #0000
SON_TRK DEFW    #0000
PCK_TRK DEFW    #0000

ADR_SV_MUS
        DEFW    #0000

CNT_MUS DEFB    #00
CNT_PACK
        DEFB    #00
REAL_PKS
        DEFB    #00
;REAL_PKS2
;       DEFB    #00
C_LEN_OST
        DEFB    #00

HRUST_FROM
        DEFW    #0000
;ADR_HRS_WOD
;       DEFW    #0000
FREE_S  DEFW    #0000   ;FREE DISK SPACE
;R_QUA   dw 0
;R_DEL   dw 0
OTK_ISH dw 0
track_page db 0

SEARCH_PACK
SEARCH_TABLE

        LD      DE,EXIT_SER_TABLE
        PUSH    DE
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        PUSH    DE

        EX      DE,HL
        PUSH    DE

        PUSH    IX
        POP     HL

LL7C3D  LD      A,(DE)
        CP      #FF
        JR      NZ,LL7C44
        POP     DE
        RET 
POPKA   LD      A,5
EXIT_SER_TABLE
        OR      A
        RET 

LL7C44  CP      #FE
        JR      Z,LL7C56
        CP      #FD
        JR      Z,TWO_2
        CP      (HL)
        JR      NZ,LL7C4E
        INC     DE
        JR      LL7C50
        POP     DE
        PUSH    DE
LL7C50  INC     HL
LL7C51  JR      LL7C3D
LL7C4E  POP     DE
        POP     AF
        POP     AF
        XOR     A
        OR      A
        RET 

LL7C56  INC     DE
        LD      A,(DE)
        LD      C,A
        LD      B,0
        ADD     HL,BC
        INC     DE
        JR      LL7C51
TWO_2   INC     DE
        INC     HL
        INC     HL
        JR      LL7C51

INT_ON  LD      A,#58
        LD      I,A
        IM      2
        RET 

INT_OFF LD      A,#3F
        LD      I,A
        IM      1
        RET 

;-----------------------------------------------------------------------
bank_store	        push	bc
			push	af
			ld	bc, (v_adr_bakka)
			dec	bc
			ld	(v_adr_bakka), bc
			ld	a, (v_bank)
			ld	(bc), a
			pop	af
			call banker
			pop	bc
			ret

bank_restore	        push	bc
			push	af
			ld	bc, (v_adr_bakka)
			ld	a, (bc)
			inc	bc
			ld	(v_adr_bakka), bc
			call banker
			pop	af
			pop	bc
			ret
v_adr_bakka		dw      page_buffer

		ds 32
page_buffer     nop	
;------------------------------------------------------------------------
PAGE_N
PAG_ALT
        LD      A,7
        JR      PAGE

ret_bank	
			ld a,#10		
v_bank		        equ $-1
PAGE
banker		        or 24
			ld	(v_bank),a
out_bank	        push bc
;			ld (#5B5C),a	;for +2
			ld	bc, #7FFD
			out	(c), a
			pop bc
			ret



WIEV_PROCENT_INIT
        PUSH    HL
        PUSH    DE
        PUSH    BC
        LD      (R_QUA+1),BC
        LD      H,B
        LD      L,C
        LD      BC,208;/2 ;4 26x8         ;#64        ;Сколько делений в выводилке
        LD      DE,#FFFF;-1        ;-1
        OR      A
RP_0    
        INC     DE
        SBC     HL,BC
        JP      NC,RP_0
        LD      (R_DEL+1),DE    ;получили количество байт на одно деление

        ld a,#1f
        call bank_store
        CALL    CLS_PROCENT
        LD      A,%10000000     ;#10
        LD      (WPP_2+1),A
        ld hl,#0000
        ld (pred+1),hl
        ld a,l
        LD      (PRED+1),A
        LD      HL,#D300-1
        LD      (WPP+1),HL
        call bank_restore
        POP     BC
        POP     DE
        POP     HL
        RET 

WIEV_PROCENT
        PUSH    HL
        PUSH    DE
        PUSH    BC
pred    ld hl,#0000
        or a
        sbc hl,bc               ;сравним текущий остаток с предыдущим, есть ли смысл производить хуеву тучу вычитаний?
R_DEL   LD  DE,#0000            ;сколько байт надо для одного деления индикатора прогресса?
        sbc hl,de               ;сравним разницу значений с минимально требуемым количеством байт на одну точку процент-меттера
        jp c,NO_GOOD            ;если меньше, то не надо выводить, уходим нахуй
        ld (pred+1),bc          ;если прошло нужное количество байт, запоминаем текущий остаток как предыдущий и пиздуем рисовать
R_QUA   LD      HL,#0000        ;100% длина памяти, в которой работает поиск. По сути длина файла или распакованного блока.
        XOR     A
        SBC     HL,BC           ;вычли из начальной длины блока текущий остаток длины, шобэ понимать сколь осталось и сколь отобразить то ёбана в рот!
        JP      C,NO_GOOD
RP_1    inc a
        SBC     HL,DE           ;получаем в A количество точек, что необходимо нарисовать на текущую разницу длины
        JP      NC,RP_1
PRED    LD      C,#00           ;сколько точек было в прошлый раз нарисовано
        LD      (PRED+1),A      ;запомнили сколько точек надо нарисовать сейчас, по сути общая длина ебаной палки-щекоталки
        SUB     C               ;вычитаем из нужного количества точек, сколько было нарисовано, получаем сколько осталось нарисовать
        JP      C,NO_GOOD
        JP      Z,NO_GOOD

        ld b,a
        ld a,#1f
        call bank_store
PR_4    
        CALL    WPP             ;рисуем точки хуле. с переключением и восстановлением банок памяти. раньше между прочим могли насрать в другую страницу.
        DJNZ    PR_4
        call bank_restore
NO_GOOD 
        POP     BC
        POP     DE
        POP     HL
        RET 


CLS_PROCENT

        XOR     A
;        LD      (#D300),A
 ;       LD      (#D400),A
  ;      LD      (#D500),A
        LD      HL,#D300
        LD      B,26

CLP_0   PUSH    HL
        LD      (HL),a
        INC     H
        LD      (HL),a
        INC     H
        LD      (HL),a
        POP     HL
        INC     L
        DJNZ    CLP_0
        RET 

WPP     LD      HL,#D300
        LD      A,L
        CP      #1F-6
WPP_2   LD      A,%00001000
        jp c,WPP_22
        cp %00000001
        ret z
WPP_22
        CP      #80
        JP      NZ,WPP_4
        inc hl
WPP_4   PUSH    AF
        LD      (WPP+1),HL
        OR      (HL)
        LD      (HL),A
        INC     H
        LD      (HL),A
        INC     H
        LD      (HL),A
        POP     AF
        RRCA 
        LD      (WPP_2+1),A
        RET 


GO_DEPACK
        EXX 
        CALL    TO_PACK
        EXX 
        XOR     A
        CALL    PAGE
;       JP      EX_STS
        CALL    DEPACK_BLOCK
        PUSH    AF
        LD      A,6
        CALL    PAGE
        LD      HL,SHIT
        LD      DE,START_PACKER
        LD      BC,END_PACKER-START_PACKER
        LDIR 
        display "start depacker len: ",/A,END_PACKER-START_PACKER," to ",SHIT
        CALL    EX_PACK
        POP     AF
        RET 

GO_PACKER

        EXX 
        CALL    TO_P3
;        LD      A,3

        LD      A,6
        CALL    banker
        LD      HL,START_SEAR_PAC   ;START_SEAR_PAC
        LD      DE,SHIT             ;SHIT
        LD      BC,END_SEAR_PAC-START_SEAR_PAC
        LDIR 
        display "start search pack len: ",/A,END_SEAR_PAC-START_SEAR_PAC," to ",SHIT

        EXX 
        XOR     A
        CALL    banker
        LD      BC,(LEN_AD)

        CALL    WIEV_PROCENT_INIT
        CALL    WIEV_PROCENT

GOP_P   PUSH    BC
        LD      (PACK_IX),IX
        LD      (PACK_BC),BC

        CALL    PACKER

        POP     BC
        JR      NZ,EX_PACK2
        LD      A,(MODE_PACK)
        OR      A
        JR      Z,GOP_P1

        INC     HX
        DEC     B
        JR      GOP_P2


GOP_P1  INC     IX
        DEC     BC
GOP_P2  CALL    WIEV_PROCENT

        PUSH    BC
        CALL    654
        POP     BC
        LD      A,E
        CP      #FF
        JP      Z,NX_PC
        CP      21              ;E exit из режима поиска упаковки
        JR      Z,EX_PACK0
        CP      37              ;Q quit из поиска вообще
        JR      Z,QU_SRP

NX_PC   
        LD      A,B
        cp #9F+1                  ;#0000-#6100 старший байт максимальной длины буфера поиска
        jp c,GOP_P

EX_PACK0
        XOR     A
;       CALL    EX_PACK2
;       RE

        LD B,20
        EI
PD1     HALT
        DJNZ PD1

EX_PACK2
        PUSH    AF
        PUSH    HL
        LD      A,6
        CALL    banker
        LD      HL,SHIT
        LD      DE,START_SEAR_PAC
        LD      BC,END_SEAR_PAC-START_SEAR_PAC
        LDIR 
        CALL    EX_PACK
        POP     HL
        POP     AF
        RET 

QU_SRP  LD      HL,#BBBB
        LD      (MUS_LEN),HL
        JR      EX_PACK0

EX_PACK LD      A,3
        CALL    banker
        LD      HL,buffer
        LD      DE,SHIT
        LD      BC,buf_len
        LDIR 
;        ret
        JP      PAGE_N


TO_PACK CALL    TO_P3
        LD      A,6
        CALL    banker
        LD      HL,START_PACKER
        LD      DE,SHIT
        LD      BC,END_PACKER-START_PACKER
        LDIR 
        RET 

TO_P3   LD      A,3
        CALL    banker

        push bc
        LD      HL,SHIT
        LD      DE,buffer
        LD      BC,buf_len
        LDIR 
        pop bc
        RET 


        display "get play ",$
GET_PLAY
        PUSH    HL
        CALL    TO_P3

        LD      HL,FOR_P
        LD      DE,SHIT
        LD      BC,FOR_E-FOR_P
        LDIR 
        display "for play len: ",/A,FOR_E-FOR_P," to ",SHIT
        POP     HL
        LD      (JUMP+1),HL
        ld a,(track_page)
        call PAGE
JUMP    CALL    #0000

        LD      A,3
        CALL    banker
        EXX 
;        LD      HL,#FFFF-(END_PACKER-START_PACKER)
;        LD      DE,SHIT
;        LD      BC,END_PACKER-START_PACKER
;        LDIR 
        LD      HL,buffer
        LD      DE,SHIT
        LD      BC,buf_len
        LDIR 
        JP      TAB_ISR

;       LD      HL,#1931
;       LD      BC,#1414
;       LD      DE,#C000
;       JP      NAME_GET

REAL_NAME
        LD      A,1
        CALL    banker
        PUSH    IX
        LD      HL,(OTK_KD)
        LD      BC,(KOLKOL)
        LD      IX,(TO_KUD)

        LD      E,H
        LD      D,0
        PUSH    IX

        ADD     IX,DE
        PUSH    IX
        POP     DE
        LD      A,B
        OR      A
        JR      Z,KPPP2

        LD      IX,NAME_S
        CALL    KPP_NM

        POP     IX

        LD      E,L
        LD      D,0
        ADD     IX,DE
        PUSH    IX
        POP     DE
        LD      A,C
        OR      A
        JR      Z,KAPP

        LD      IX,AUTOR
        CALL    KPP_NM
;        CALL    ASM_GET

KAPP    POP     IX
        JP      PAGE_N
KPPP2   POP     AF
        jr KAPP

FORNAME LD      (OTK_KD),HL
        LD      (KOLKOL),BC
        LD      (TO_KUD),DE
        RET 

NAME_GET
        display "name ",$
        PUSH    IX
        CALL    FORNAME
        LD      E,H
        LD      D,0
        PUSH    IX
        ADD     IX,DE
        LD      A,B
        LD      DE,NAME_S
        CALL    KPP_NM
        POP     IX
        LD      E,L
        LD      D,0
        ADD     IX,DE
        LD      A,C
        OR      A
        JR      Z,KPPP
        LD      DE,AUTOR
        CALL    KPP_NM
KPPP    POP     IX
        RET 
KPP_NM  LD      B,A
KPP_NM1 LD      A,(IX)
        AND     #7F
        CP      32
        jr      nc,xren16
;        CALL    C,KPP_0
        ld a,#20
xren16  LD      (DE),A
        INC     IX
        INC     DE
        DJNZ    KPP_NM1
        RET 
;KPP_0   LD      A," "
;        RET 

;PEREK_BF
;       PUSH    HL
;       LD      L,A
;       LD      H,0
;       LD      DE,#6100
;       ADD     HL,DE
;       EX      DE,HL
;       POP     HL
;        XOR     A
;PEREK_BF2
 ;       LD      DE,#6100
  ;      CALL    PAGE
   ;     LDIR 
    ;    RET 

CLS_EDITOR
        EXX 
        LD      HL,EDITOR
        LD      DE,EDITOR2
        LD      BC,LENSA
        LDIR 

        LD      HL,EDITOR
        LD      B,LENSA
        CALL    CLS_FROM

        LD      HL,NAME_S
        LD      B,NAME_LENSA
        CALL    CLS_FROM

        LD      HL,AUTOR
        LD      B,LENSA
        CALL    CLS_FROM
        EXX 
        RET 

CLS_FROM
        ld (hl),#20
        inc hl
        djnz CLS_FROM
        RET 

;        ENT
;SYSTEM_END

;DISK SYSTEM 
;WRITTEN BY HIMIK'S ZXZ

;-------------------------
;COMMAND READ TRACK
;-------------------------

;DISK_START
;        DISP    #4500

READ2   DI 
        PUSH    IX
read1   CALL    READ_FROM
        LD      HL,(#C8E5)
        LD      A,(#C8F4)
        LD      C,A
        CALL    PAGE_N
        POP     IX
        RET 

READ_2  DI 
        PUSH    IX
        CALL    FX_OFF
        jr read1
;        CALL    READ_FROM
;        LD      HL,(#C8E5)
;        LD      A,(#C8F4)
;        LD      C,A
;        CALL    PAGE_N
;        POP     IX
;        RET 

READ    DI 
        PUSH    IX
        CALL    FX_OFF
        CALL    READ_FROM
        CALL    PAGE_N
        CALL    FX_ON
        POP     IX
        EI 
        RET 

;A-NUMBER DRIVE 0-A 1-B 2-C 3-D

INIT_DRIVE
        LD      C,1
        jp DOS

;NO FILE ON DISK

;NO_FILE
;       RET

;HL �����, ��� ����� ����
;8 BYTE NAME
;1 BYTE TYPE

;DE KUDA CHITAT
;B SKOKO
;C PAGE


READ_FILE
        CALL    RDSF
        PUSH    AF
        CALL    PAGE_N
        POP     AF
        RET 

RDSF    LD      (ADR_READ),DE
        LD      (LEN_PAGE),BC
        CALL    SER_F
        BIT     7,C
        RET     NZ      ;NZ - ��� ⠪��� 䠩��!
        PUSH    AF
        CALL    READING
        POP     AF
        RET 

READING
        LD      HL,(ADR_READ)
        LD      BC,(LEN_PAGE)
SEC_LEN LD      B,#00

;HL ADRES ZAGRUZKI
;DE TRACK&SECTOR
;B  LEN READ
;C  PAGE


READ_FROM
        LD      A,C
        LD      (LEN_PAGE),BC
        CALL    PAGE
        LD      A,H
        CP      high load_buffer        ;#61
        JR      C,READ_SHIT
        LD      C,5
        JP      DOS             ;грузим данные без проблем, ибо они влазят в обычный буфер пушера

;если надо загрузить данные адресом раньше, чем #6100, то начинаем выёбываться, и грузить часть данных вместо каталога диска
;с последующим перечтенеим его!

READ_SHIT               ;#10
        display "read from #5b00 ",$
        LD      A,2
        OUT     (#FE),A
        PUSH    HL
        LD      A,#06
        CALL    PAGE
        LD      HL,#C000
        LD      BC,(LEN_PAGE)
        LD      A,B
        CP      high load_buffer-#5b    ;6
        JR      C,RDSH_1
        SUB     high load_buffer-#5b    ;6
        LD      B,A
        LD      (LEN_PAGE),BC
        LD      B,high load_buffer-#5b  ;6

;загружаем в страницу вместо каталога диска данные, что в память не влазят
;6 секторов либо меньше

RDSH_0  LD      C,5
        LD      A,B
        LD      (MMMRD+2),A
        CALL    DOS

;загружаем остальные данные в память

        POP     HL
        PUSH    HL
MMMRD   LD      DE,#0000
        ADD     HL,DE
        LD      DE,(DUB_TRK)
        LD      BC,(LEN_PAGE)
        LD      A,B
        OR      A
        JR      Z,VERN                  ;переходим на выход, если нечего загружать.
        LD      A,C
        CALL    PAGE
        LD      C,5
        CALL    DOS                     ;загружаем остаточные данные, сместив адрес загрузки на сумму загруженных данных в буфер

VERN    POP     DE
        LD      A,(MMMRD+2)
        LD      B,A
        LD      C,0
        LD      A,6
        CALL    PAGE
        LD      HL,#C000
        LDIR                            ;перекидываем загруженные мелкие данные в необходимую рабочую область

        LD      HL,(DUB_TRK)
        PUSH    HL
        LD      HL,#C000
        LD      DE,#0000
        LD      BC,#0605                ;загружаем 6 секторов каталога обратно в буфер, ибо их попортили предварительной загрузкой
        CALL    DOS

        POP     HL
        LD      (DUB_TRK),HL
        XOR     A
        OUT     (#FE),A
        RET 
RDSH_1
        XOR     A
        LD      (LEN_PAGE+1),A
        JR      RDSH_0




;HL �����, ��� ����� ����
;8 BYTE NAME
;1 BYTE TYPE

;DE OTKUDA PISAT
;B SKOKO
;C PAGE

;поиск файла на диске
;вход Hl адрес имени файла 9 байт
;выход
        ;de дорожка сектор файла
        ;c - номер файла на диске
        ;7 bit регистра C включен - нет ни хуя файла!
        ;a - длина файла

search_file_info
SER_F
        LD      BC,#0800
        LD      (PAKS+1),HL
        LD      DE,#0000
POLS3   PUSH    DE
        push bc
        LD      HL,#5800
        LD      BC,#0105
        CALL    DOS
        pop bc
        push bc
        LD      HL,#5800
        LD      B,16
POLS2   PUSH    BC
PAKS    LD      DE,SET_NAM
        LD      B,9
        LD      A,(HL)
        OR      A
        JR      Z,END_POLS
        PUSH    HL
POLS    LD      A,(DE)
        CP      (HL)
        JR      NZ,NO_POL
        INC     DE
        INC     HL
        DJNZ    POLS
        INC     HL      ;SKIP ADDR
        INC     HL
        INC     HL      ;SKIP LEN
        INC     HL
        LD      A,(HL)  ;LEN IN SECTORS
        LD      (SEC_LEN+1),A
        INC     HL
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        LD      (FTT),DE
        POP     HL
        POP     BC
        POP     HL
        POP     hl
        exx
        call TAB_ISR
        exx
;        LD      C,0
        ;de дорожка сектор файла
        ;c - номер файла на диске
        ;a - длина файла
        RET 
NO_POL  POP     HL
        LD      DE,16
        ADD     HL,DE
        POP     BC
        inc c
        DJNZ    POLS2
        POP     af
        pop de
        INC     E
;        POP     af
        ld b,a
        DJNZ    POLS3
MMSA    CALL    TAB_ISR
        SET 7,C
        RET 
FTT     DEFW    0
END_POLS
        POP     BC
        POP     DE
        POP     af
        JR      MMSA

SAVE_SETUP
        LD      A,5
        CALL    COMMAND
        CALL    FX_OFF
        CALL    HIDE1
        LD      HL,(DUB_TRK)
        PUSH    HL

        LD      A,(MODE_COPY_D)
        CALL    INIT_DRIVE

        LD      HL,SET_NAM
        CALL    SER_F
        BIT     7,C
        JR      NZ,SAVE_SETNEW
        LD      HL,#4000
        LD      BC,#0106
SSET    CALL    DOS
        JP      TUFTEN

SAVE_SETNEW
;        CALL    FROM_BUF
        LD      HL,SET_NAM
        LD      DE,BUF_SYS+(23773-23734)  
        LD      BC,9
        LDIR 
;        CALL    TO_BUF
        LD      HL,#4000
        LD      DE,#0100
        LD      C,11
        JR      SSET

SET_NAM
        DEFB    "pushsetup"
PUSH_MUS                        ;DEFAULT MUSIC LOAD
        DEFB    "pushmusic"

SAVE_FILE

;        LD      A,1
        CALL    PAGE
        LD      (ADR_READ),DE
        LD      (LEN_PAGE),BC
pedik0  ld a,#00
        or a
        jr nz,pediki
        ld (BUF_SYS+#30),de     ;5CDD name+9

;        setbp
pediki  LD      DE,BUF_SYS+(23773-23734)                ;23773 23734
        LD      BC,8
        LDIR 
        INC     HL
        LDI 
;        ld hl,(DEC_TYPE+1)
;делаем трехсимвольное расширение
;        ld (BUF_SYS+#30),hl     ;5CDD name+9

        LD      HL,(ADR_READ)
        LD      DE,(LEN_PAGE)
        LD      C,11
        CALL    DOS
        JP      PAGE_N

;CONT_SF LD      C,10
;        CALL    DOS
;        BIT     7,C
;        JR      NZ,NO_DEL
;        LD      HL,23773
;CON_SD  INC     (HL)
;        LD      A,(HL)
;        CP      "Z"
;        JR      C,CONT_SF
;        DEC     (HL)
;        INC     HL
;        JR      CON_SD
;NO_DEL  LD      DE,(23773+14)
;        LD      HL,(ADR_READ)
;        LD      BC,(LEN_PAGE)


;HL OTKEDA SAVE
;DE TRACK&SECTOR
;B  LEN SAVE
;C  PAGE


SAVE_FROM
        LD      A,C
        CALL    PAGE
        LD      C,6
        JP      DOS

ADR_READ
        DEFW    #0000
LEN_PAGE
        DEFW    #0000

DOS_instal
      LD     (23613),SP
      PUSH     HL
      push af
      ld (back_iy+2),iy
      ld iy,#5c3a       ;23610
      LD     A,9
      LD     (23814),A
      LD     A,#C3
      LD     HL,DOS_error_intercept
      LD     (23746),A
     LD     (23747),HL
;      LD      HL,ERR_D
;      LD      (23613),HL
        XOR    A
        LD      (23801),A
        LD      (23823),A
        LD      (23824),A
        pop af
        POP     HL
      RET 


DOS_uninstal
        push af
      LD    A,#C9
      LD    HL,#FFFF
      LD    (23746),A
      LD    (23747),HL
back_iy
           ld iy,#0000
        pop af
      RET 

save_file
;        setbp
;hl from
;de len
	ld (#5ce8),de	;укажем длину файла, в целом нахуй ненужная инфа
        ld a,e
        or a
        jr z,saver1
        inc d
        ld e,#00
saver1  exx
        call TO_BUF
        ld hl,#0000
        call search_file_info
        call FROM_BUF
        ld a,c
        and #7f
        ld (saver3+1),a
        cp #7f                  ;нет места в каталоге, в С номер последнего файла
        jp nc,no_save           
        ld hl,#5800
        ld de,#0008
        ld bc,#0105
        call #3d13
        exx
        push hl
        ld e,d
        ld d,#00
        ld hl,(#58e5)           ;free sectors
	or a
	sbc hl,de
        jp c,no_space
        ld (#58e5),hl
        ld a,e
	ld (#5cea),a	;длина будущего файла в секторах
        exx
        ld b,a
        ld c,#06
        ld de,(#58e1)           ;first free track + sector
        ld (#5ceb),de
        pop hl
        call #3d13
	ld hl,(#5cf4)	        ;запомнили последний трек и сектор, нужно чтоб внести правки в системный сектор диска
        ld (#58e1),hl           ;first free track + sector
        ld hl,#58e4
        inc (hl)                ;увеличили количество файлов на диске
        ld hl,#5800
        ld de,#0008
        ld bc,#0106
        call #3d13
        exx
saver3  ld b,#00          ;номер файла
        ld hl,#0000
        ld de,#0010
saver2  add hl,de
        djnz saver2
        ld e,h
        ld d,#00
        ld bc,#0105
        ld h,#58
        push de
        push hl
        ld l,#00
        call #3d13
        pop de
        ld hl,#5cdd
        ld bc,#0010
        ldir
        ld hl,#5800
        pop de
        ld bc,#0106
        call #3d13
exit_dos2
        call TAB_ISR
        jr exit_dos

no_space 
        pop hl
no_save 
        jr exit_dos2    

DOS     DI 
        LD      (SAPL+1),SP
        call FROM_BUF
        CALL DOS_instal
        dec c
        jr z,DRIVUS
        inc c
        ld a,c
        cp #0B
        jp z,save_file

        CALL    #3D13
exit_dos        
        call    DOS_uninstal
        LD      A,(23823)
        call    TO_BUF
        or      a
        ret

DRIVUS  inc c
        CALL    #3D13
        LD      A,(23823)
        CP      6
;        JP      NZ,FROM_BUF
        jr nz,exit_dos
IN_OLD  LD      A,(OLD_DRV)
        LD      (DRIVE),A
        LD      C,1
        CALL    #3D13
        jr exit_dos

;-------------------------------
;��������� ������ 'RZ-DOSv1'   |
;-------------------------------

;     DEFB   1,13
;     DEFM   "No file"
;     DEFB   0,2,13
;     DEFM   "File exists"
;     DEFB   0,3,13
;     DEFM   "No space"
;     DEFB   0,4,13
;     DEFM   "Directory full"
;     DEFB   0,5,13
;     DEFM   "Rec O/F"
;     DEFM   0,6,13
;     DEFM   "No disc"
;     DEFB   0,12,13
;     DEFM   "Break into program"
;     DEFB   0,20,13
;     DEFM   "Break-cont repeats"
;     DEFB   0
DOS_Derror2
SAPL    LD      SP,#0000
        XOR     A
        LD      (23823),A
        CALL    DOS_uninstal
        CALL    TO_BUF
        CALL    PAGE_N
;        CALL    DRIVE_A
        JP      PUSK
DOS_error_intercept
      POP    DE
        LD      A,D
        CP      #0D
      JR     Z,DOS_Derror2


      AND    A
      LD     HL,#0D6B
      SBC    HL,DE

      JR     Z,DOS_Derror2
      AND    A
      LD     HL,#0010
      SBC    HL,DE
      JR     Z,DOS_Derror2
      AND    A
      LD     HL,#1A1B
      SBC    HL,DE
      JR     Z,DOS_Derror2
      AND    A
      LD     HL,#028E
      SBC    HL,DE
      JR        Z,DOS_return
;      JP     Z,DOS_Derror2
      AND    A
      LD     HL,#031E
      SBC    HL,DE
      JR     Z,DOS_return
;      JP     Z,DOS_Derror2
      AND    A
      LD     HL,#0333
      SBC    HL,DE
      JR     Z,DOS_Derror2
      AND    A
      LD     HL,#1B7B
      SBC    HL,DE
      JR     Z,DOS_rst8
;      JP     Z,DOS_Derror2
      PUSH DE
      LD     HL,(23810)
      LD     DE,(23812)
      RET 
DOS_return
      LD     A,#01
      ADD    A,#FF
      RET 

DOS_rst8
      LD     SP,(23827)
      LD     BC,20
      LD     A,C
      LD     (23823),A
      RET 

TO_BUF  push hl,de,bc,af
;        LD      A,(DRIVE)
;        LD      (OLD_DRV),A
        LD      HL,(#5CF4)
        LD      (DUB_TRK),HL
        LD      HL,23734
        LD      DE,BUF_SYS
        LD      BC,112
        CALL    exchange
        pop af,bc,de,hl
        RET 
exchange
        LD      A,(DE)
        PUSH    AF
        LD      A,(HL)
        LD      (DE),A
        POP     AF
        LD      (HL),A
        INC     HL
        INC     DE
        DEC     BC
        LD      A,B
        OR      C
        JR      NZ,exchange
        RET 
FROM_BUF
        push hl,de,bc,af
;        CALL    DOS_uninstal
;        LD      A,(DRIVE)
;        LD      (OLD_DRV),A
;        LD      HL,(#5CF4)
;        LD      (DUB_TRK),HL
        LD      HL,BUF_SYS
        LD      DE,23734
        LD      BC,112
        CALL    exchange            ;не просто
        pop af,bc,de,hl
        RET 

;;--------------------------------------
;NUZHNIE PROCEDURY
;---------------------------------------


NAME_SONG
        LD      HL,NAME_S
        LD      DE,#0609
        LD      A,(KOLKOL+1)
        OR      A
        RET     Z
        LD      B,A
        LD      C,0
        CALL    INPUT
        CALL    REAL_NAME
        JP      PAGE_N
AUTOR_SONG
        LD      HL,AUTOR
        LD      DE,#060A
        LD      A,(KOLKOL)
        OR      A
        RET     Z
        LD      B,A
        LD      C,0
        CALL    INPUT
        CALL    REAL_NAME
        JP      PAGE_N
;;--------------------------------------

TAB_ISR push bc
        LD      HL,#5800
        LD      DE,#5801
        LD      BC,#0100
        LD      (HL),#59
        LDIR 
        pop bc
        ret
;        JP      PAGE_N

BUF_SYS
        DEFS    112

                                ;FF NO AY
                                ;0 STANDART AY
                                ;1 TURBO-SOUND NEDO-PC
                                ;2 TURBO-SOUND POS
SW_AY0
        LD      A,(TS_MODE)
        OR      A
        RET     Z
        DEC     A
        JR      Z,SW_AY0NEDOPC
        DEC     A
        RET     NZ
SW_AY0POS
        XOR     A
        OUT     (#1F),A
        RET 
SW_AY0NEDOPC
;        PUSH    HL
        PUSH    BC
        LD      BC,#FFFD
        ld a,b
        dec a
;        LD      L,#FE
        OUT     (C),a
        POP     BC
;        POP     HL
        RET 
SW_AY1
        LD      A,(TS_MODE)
        OR      A
        RET     Z
        DEC     A
        JR      Z,SW_AY1NEDOPC
        DEC     A
        RET     NZ
SW_AY1POS
        LD      A,#01
        OUT     (#1F),A
        RET 

SW_AY1NEDOPC
        PUSH    BC
;        PUSH    HL
        LD      BC,#FFFD
;        LD      L,#FF
;        OUT     (C),L
        out (c),b
;        POP     HL
        POP     BC
        RET 

SHIT    equ $


        ENT

DISK_END


;HL-ADDRESS
;DE-TR&SC


MAIN_START


        DISP    SHIT

;ASM_GET LD      HL,(KOLKOL)
;        LD      A,L
;        SUB     H
;        RET     NZ
;        LD      A,(CUR_EDITOR)
;        CP      21
;        RET     C
;        CP      29
;        RET     NC
;        LD      A,1
;        CALL    PAGE 
;        LD      hl,(ASM_NM)
;        LD      de,#C014
;        LD      BC,63
;        LDIR 
;        RET 

CATALOGUE
        LD      A,(TABLE_UP+1)
        OR      A
        RET     NZ
        DI 
;       CALL    NO_MOUSE
;       CALL    HIDE1
        XOR     A       ;LOAD LIBRARY
        LD      (LIB_F),A
        LD      HL,#C000
        LD      DE,#0000
        LD      BC,#0906

        CALL    READ_2
        LD      (FREE_S),HL

LDD_LIB LD      A,QUANT_F
        LD      (MENU_F),A
        LD      A,#FF
        LD      (SOST_WIEV),A
;       LD      A,C
;       LD      (LIPA+1),A

        CALL    PR_FREE
        CALL    FX_ON

;       EI
;       HALT


        XOR     A
        LD      (CUR_CAT_PAGE+1),A
;       CALL    MAKE_FILES_TABLE
        JP      WIEV_CAT

CLS_CAT
        LD      HL,#C01F+#1F-4
        LD      C,176
        ld b,#00
CLS_1   PUSH    HL
        dup 5
        LD      (HL),B
        INC     L
        edup
        LD      (HL),B
        POP     HL
        CALL    DOWNPIX
        DEC     C
        JP      NZ,CLS_1
        RET 

DRIVE_B LD      A,1
        JR      SEL_DRIVE
DRIVE_C LD      A,2
        JR      SEL_DRIVE
DRIVE_D LD      A,3
        JR      SEL_DRIVE
DRIVE_A XOR     A
SEL_DRIVE
        PUSH    AF
        LD      A,(DRIVE)
        LD      (OLD_DRV),A
        CALL    FX_OFF
        POP     AF
        LD      (DRIVE),A
        CALL    INIT_DRIVE
        CALL    FX_ON2
        JP      CATALOGUE

FX_OFF
        PUSH    HL,DE,BC
        CALL    INT_OFF
        CALL    FX_OFF2
        POP     BC,DE,HL
        RET 

FX_OFF2
        CALL    SW_AY1
        LD      HL,BUF_FX2
        CALL    SHUTUP
        CALL    SW_AY0
        LD      HL,BUF_FX
SHUTUP  XOR     A
        LD      D,15
;       LD      HL,BUF_FX
FX_OFF1 LD      BC,#FFFD
        OUT     (C),D
        INI 
        LD      B,#BF
        OUT     (C),A
        DEC     D
        JP      P,FX_OFF1
        RET 

FX_ON   PUSH    HL,DE,BC
        CALL    FX_ON2
        CALL    INT_ON
        POP     BC,DE,HL
        RET 

FX_ON2
        CALL    SW_AY1
        LD      HL,BUF_FX2
        CALL    SHUTON
        CALL    SW_AY0
        LD      HL,BUF_FX
;       CALL    SHUTON
;       RET

SHUTON
;       XOR     A
        LD      D,15
;       LD      HL,BUF_FX
FX_ON1  LD      BC,#FFFD
        OUT     (C),D
        LD      B,#BF
        OUTI 
        DEC     D
        JP      P,FX_ON1
        RET 

CHK_SYM
        LD      C," "
        AND     #7F
        CP      "1"-1
        RET     C
        CP      "z"
        RET     NC
        LD      C,A
        RET 

SOST_WIEV
        DEFB    #FF

        display "catalogue ",$

WIEV_CAT
        LD      A,(SOST_WIEV)
        OR      A
        RET     Z
        CPL 
        LD      (SOST_WIEV),A

   ;     ei
    ;    HALT 

        LD      A,6
        CALL    PAGE
        LD      HL,#C8F5
        LD      DE,DISK_NAME
        LD      B,#08
NAMED_1 LD      A,(HL)
        CALL    CHK_SYM
        LD      A,C
        LD      (DE),A
        INC     HL
        INC     DE
        DJNZ    NAMED_1

        LD      HL,#C000
        LD      DE,#0010
        LD      C,0
        LD      B,128
QANT_1  LD      A,(HL)
        OR      A
        JR      Z,WC_CNT
        ADD     HL,DE
        INC     C
        DJNZ    QANT_1
WC_CNT  LD      A,C
        LD      (QUANT_FILE),A

 ;       CALL    PAGE_N

        LD      A,(DRIVE)
        ADD     A,"A"
        LD      (CRND),A
        LD      DE,#3400        ;#3500
        LD      HL,CRND
        CALL    PRFROM          ;Print drive letter

        LD      HL,DISK_NAME
        LD      DE,#3600
        CALL    PRFROM


        LD      HL,#C000
WIEV_CAT_FROM
        LD      A,#FF
        LD      (TABLE_UP+1),A
        LD      (CAT_ADDRES+1),HL

;        ei
 ;       HALT 

        ld a,7
        call PAGE

        CALL    NO_MOUSE
        CALL    HIDE1
        CALL    CLS_CAT

     ;   ei
      ;  HALT 

;        di
        LD      HL,#3401        ;#3501
        LD      (COR_FL+1),HL
CAT_ADDRES
        LD      HL,#C000
        LD      C,22
TEK_F1  LD      DE,BUF_TEK
        LD      A,#06
        CALL    PAGE
TEK_F0  LD      A,H
        CP      #C8
        JP      NC,END_CAT
        LD      A,(HL)
        OR      A
        JP      Z,END_CAT
        PUSH    BC
 
        ld a,(hl)
        ld (de),a
        dec a
        jp nz,cc1
        ld a,#60                ;? символ для удаленного файла
        ld (de),a
cc1     inc hl,de
        ld bc,8
        ldir
        DEC     DE
        LD      A,(DE)
        LD      BC,#6173        ;Bas
        CP      "B"
        JP      Z,LL826E
        LD      BC,#6F64        ;Cod
        CP      "C"
        JP      Z,LL826E
        LD      BC,#7264        ;Wrd
        CP      "W"
        JP      Z,LL826E
        LD      BC,#7672        ;Ovr
        CP      "O"
        JP      Z,LL826E
        LD      BC,#7573        ;Mus
        CP      "m"
        JP      Z,LL826E
        LD      BC,#6174        ;Dat    ;61-a 72 r 74 t
        CP      "D"
        JP      Z,LL826E
;        LD      BC,#7274        ;prt
 ;       CP      "p"
  ;      JP      Z,LL826E

;свое расширение.
;символы обрабатываются и делаются пробелами, если там сверх ASCii таблицы

        PUSH    AF
        LD      A,(HL)
        CALL    CHK_SYM
        LD      B,C
        INC     HL
        LD      A,(HL)
        CALL    CHK_SYM
        POP     AF
        DEC     HL

LL826E
        EX      DE,HL
        LD      (HL),A
        INC     HL
        LD      (HL),B
        INC     HL
        LD      (HL),C
        EX      DE,HL

        LD      DE,7    ;7
        ADD     HL,DE
        PUSH    HL
        LD      HL,BUF_TEK
COR_FL  LD      DE,#0000
        CALL    PRFROM
        LD      A,(COR_FL+1)
        INC     A
        LD      (COR_FL+1),A
        CP      23
        CALL    Z,COR_FL1
        POP     HL
        POP     BC
        DEC     C
        JP      NZ,TEK_F1

END_CAT 
        CALL    PAGE_N
        CALL    MAKE_FILES_QUANT

        LD      HL,(MXY+1)
        LD      A,L
        CP      #CF             ;D7
        JR      C,NO_IN
        XOR     A
        LD      (ACTITEM+1),A
NO_IN  
        CALL    MOVEMENT_OK
        CALL    YES_MOUSE
        XOR     A
        LD      (TABLE_UP+1),A
        ei
        RET 


COR_FL1 LD      DE,(COR_FL+1)
        LD      E,#10
        LD      A,D
        ADD     A,#0C
        LD      D,A
        LD      (COR_FL+1),DE
        RET 
QUANT_FILE
        DEFB    #00
BUF_TEK DEFB    "        ",#60,"   ",#A0
DISK_NAME
        DEFB    "        ",#A0


;WIEV_TABLE
;        LD      A,(SOST_WIEV)
;        OR      A
;        RET     NZ
;        CPL 
;        LD      (SOST_WIEV),A
;        CALL    CLS_CAT
;        LD      DE,#0010
;        LD      HL,CRND2
;        JP      PRFROM

TABLE_UP
        LD      A,#00
        OR      A
        RET     NZ

        LD      A,(CUR_CAT_PAGE+1)
        OR      A
        RET     Z
        SUB     22      ;30
        LD      (CUR_CAT_PAGE+1),A
        LD      HL,#C000
TABLE_UP1
        OR      A
        JP      Z,WIEV_CAT_FROM
        LD      DE,22*16
        ADD     HL,DE
        SUB     22      ;30
        JR      TABLE_UP1
WIEV_FILES
        LD      A,(SOST_WIEV)
        OR      A
        RET     Z
        CPL 
        LD      (SOST_WIEV),A
;       CALL    MAKE_FILES_TABLE
        LD      A,(CUR_CAT_PAGE+1)
        LD      HL,#C000
FILES_UP1
        OR      A
        JP      Z,WIEV_CAT_FROM
        LD      DE,22*16
        ADD     HL,DE
        SUB     22
        JR      FILES_UP1


TABLE_DOWN

        LD      A,(TABLE_UP+1)
        OR      A
        RET     NZ

        LD      A,(CUR_CAT_PAGE+1)
        LD      B,A
        LD      A,(QUANT_FILE)
        CP      23
        RET     C
        SUB     B
        CP      23
        RET     C
        LD      A,22
        ADD     A,B
        LD      (CUR_CAT_PAGE+1),A
        LD      B,A

        LD      A,(LIB_F)
        AND     #7F
        OR      A
        JR      Z,TDD

        LD      A,B
        CP      120
        JR      NZ,TDD


        LD      A,6
        CALL    PAGE
        LD      HL,#C000
        LD      DE,#C001
        LD      BC,#07FF
        LD      (HL),L
        LDIR 
        CALL    PAGE_N

        LD      HL,#C000-#90
        LD      A,(LIB_F)
        BIT     7,A
        JR      Z,LMN
        LD      HL,#C000-#90-#80
LMN     CALL    LIB_NXLOAD

        XOR     A
        LD      (CUR_CAT_PAGE+1),A
        CALL    FX_ON

        LD      A,(LIB_F)
        XOR     #80
        LD      (LIB_F),A

        LD      HL,#C000
        JP      WIEV_CAT_FROM



TDD     LD      HL,#C000
        LD      DE,#0010
TABLE_DW1
        ADD     HL,DE
        DJNZ    TABLE_DW1
        JP      WIEV_CAT_FROM
CUR_FILE_NAME
        LD      HL,NAME
        LD      DE,#2900
        JP      PRFROM

SEL_FILE

;       LD      A,#FF;CODE -1
;       LD      (MODE_SEARCH),A
;       CALL    SEARCH_MODE

        LD      HL,#C000
        LD      DE,(CURITEMXY)
        LD      A,D
        SUB     8
        LD      C,#FF
SEL_F1
        INC     C
        SUB     8
        JR      C,SEL_F4
        JR      SEL_F1

SEL_F4  LD      A,(CUR_CAT_PAGE+1)
SEL_F6  OR      A
        JR      Z,SEL_F5
        LD      DE,22*16
        ADD     HL,DE
        SUB     22
        JR      SEL_F6

SEL_F5  LD      A,C
        LD      DE,#0010
SEL_F8  OR      A
        JR      Z,SEL_F7
        ADD     HL,DE
        DEC     A
        JR      SEL_F8
SEL_F7
SEL_FA  LD      A,6
        CALL    PAGE
        LD      DE,NAME2
        LD      BC,8
        LDIR 
        LD      A,"."
        LD      (DE),A
        INC     DE
        LD      BC,8
        LDIR 

        LD      A,(LIB_F)
        OR      A
        JR      Z,NO_AIB

;       JP      EX_STS

        LD      BC,(F_SEC)
        LD      DE,(FLIBTR)
        LD      A,B
        OR      C
        JR      Z,NO_AIB2
        CALL    ADD_SECS
NO_AIB2 LD      (F_SEC),DE

NO_AIB  LD      DE,NAME2
        LD      HL,NAME
        LD      B,10
        LD      C,0
SEL_FC  LD      A,(DE)
        CP      1
        JR      NZ,SEL_FD
        LD      A,"?"

SEL_FD  CP      (HL)
        CALL    NZ,SEL_FB
        LD      (HL),A
        INC     HL
        INC     DE
        DJNZ    SEL_FC
;       LD      A,7
        CALL    PAGE_N
        LD      A,C
        OR      A
        JP      Z,PLAY_MUSIC

        CALL    LAST_TR_WIEV
        LD      A,(NAME)
        CP      1
        JP      NZ,CUR_FILE_NAME
        LD      A,"?"
        LD      (NAME),A
        JP      CUR_FILE_NAME
SEL_FB  INC     C
        RET 

;SEARCH
;       LD      A,(MODE_SEARCH)
;       CP      4
;       JP      Z,NEXT_SEARCH
;       CP      3
;       JP      Z,TEXT_SEARCH
;       JP      WIN1



CAL_Q
        EX      DE,HL
        LD      HL,#0000
        LD      A,D
        OR      A
        JR      Z,CAL_Q1
        LD      B,A
        PUSH    DE
        LD      DE,#0010
CAL_Q2  ADD     HL,DE
        DJNZ    CAL_Q2
        POP     DE
CAL_Q1  LD      D,0
        ADD     HL,DE
        EX      DE,HL
        RET 
ADD_SECS
        INC     E
        LD      A,E
        CP      #10
        JR      NZ,ADDSC1
        LD      E,#00
        INC     D
ADDSC1  DEC     BC
        LD      A,B
        OR      C
        JR      NZ,ADD_SECS
        RET 


NX_MUS_SER
  ;      setbp

;        LD      A,(MUS_BC+1)
        LD      A,(CNT_BC+1)
        CP      #9f+1       ;#A5
        JR      C,NX_MUS_CNT
        XOR     A
        LD      (CNT_MUS),A
        JP      PCK

NX_MUS_CNT
        INC     A
        LD      (F_LEN),A
        LD      HL,(CNT_IX)
        INC     HL
        LD      (OTK_ISH),HL
NXMFX
        JP      SONG_SCAN

F_LEN255
        LD      A,#FF
        RET 

PLAY_MUSIC
        display "play music ",PLAY_MUSIC
        DI 
        CALL    FX_OFF
        CALL    PAGE_N
        CALL    ED_COL
        CALL    LAST_TR_WIEV
        LD      HL,#0000
        LD      (MUS_LEN),HL

;CLEAR BUFFER
;-------------
;        XOR     A
;        CALL    PAGE
;
;        LD      HL,#6100
;        LD      DE,#6101
;        LD      BC,#FFFE-#6100
;        LD      (HL),#FF
;        LDIR 
;-------
        CALL    PAGE_N
        XOR     A
        LD      (CNT_MUS),A
        LD      (F_LEN_OST),A
        LD      (CNT_PACK),A
        LD      (C_LEN_OST),A
        LD      (NEXT_MODE),A
        JP      FIRST_SCAN


NEXT_SEARCH
        DI 
        CALL    FX_OFF
        CALL    ED_COL

        LD      A,(NEXT_MODE)
        OR      A
        JR      NZ,MFX

PCK     LD      A,(CNT_PACK)
        OR      A
        JR      Z,MFX
;       LD      A,(C_LEN_OST)
;       OR      A
;       JR      Z,MFX

;       JP      1278

        LD      HL,(PCK_TRK)
        CALL    CAL_Q

        LD      A,(REAL_PKS)
        LD      L,A
        LD      H,0
        ADD     HL,DE
        PUSH    HL

        LD      HL,(DUB_TRK)
        CALL    CAL_Q
        POP     HL
        OR      A
        SBC     HL,DE
        JR      Z,SUX_PAC
        JR      C,SUX_PAC

        LD      A,(REAL_PKS)
;       PUSH    AF
;       POP     AF

        LD      DE,(DUB_TRK)

        CALL    DEC_SEC
        CALL    DEC_SEC
        CALL    DEC_SEC
        CALL    DEC_SEC

        LD      (TRKSC),DE
        LD      (F_SEC),DE
        LD      C,0
        LD      HL,load_buffer

        CP      #9F
        JR      C,OK_RDP
        LD      A,#9F

OK_RDP  LD      B,A
        LD      (F_LEN),A
        LD      A,4
        CALL    COMMAND
        CALL    READ2
        CALL    LAST_TR_WIEV

        CALL    SCAN_PACK

        LD      A,(NEXT_MODE)
        OR      A
        JP      Z,NU_I_HULI
        JP      SONG_SCAN


SUX_PAC
        XOR     A
        LD      (CNT_PACK),A
        LD      (C_LEN_OST),A
        JP      PCK



MFX     LD      A,(CNT_MUS)
        OR      A
        JP      NZ,NX_MUS_SER
        LD      A,(F_LEN_OST)
        OR      A
        JP      Z,NU_I_HULI


        LD      B,A
        PUSH    AF
        LD      DE,(SON_TRK)
        CALL    DEC_SEC
        CALL    DEC_SEC

        LD      C,0
        LD      HL,load_buffer
        LD      (MUS_IX),HL
        LD      A,4
        CALL    COMMAND
;       PUSH    DE
        CALL    READ2
;       LD      HL,(DUB_TRK)
;       LD      (PCK_TRK),HL
;       POP     HL
;       LD      (DUB_TRK),HL

        CALL    LAST_TR_WIEV

        XOR     A
        LD      (F_LEN_OST),A
        POP     AF
        INC     A
        LD      (F_LEN),A
        LD      HL,(MUS_IX)
        INC     HL
        LD      (OTK_ISH),HL

        JP      SONG_SCAN

        display "file load ",$

FIRST_SCAN
        LD      HL,load_buffer
        LD      (OTK_ISH),HL

        LD      A,(LIB_F)
        OR      A
        JR      Z,NO_LIB
        LD      A,(F_LEN)
        LD      E,A
        LD      D,0
        LD      HL,load_buffer
        PUSH    HL
        ADD     HL,DE
        LD      (OTK_ISH),HL
        POP     HL

;       LD      BC,(F_SEC)
;       LD      DE,(FLIBTR)
;       CALL    ADD_SECS
;       LD      (F_SEC),DE

        LD      A,(F_LEN-1)
        INC     A
        LD      (F_LEN),A

        JP      MUST2

NO_LIB  LD      A,(NAME2+9)
        CP      "L"
        JP      NZ,MUST
        LD      A,(NAME2+10)
        CP      "B"
        JP      NZ,MUST
        LD      A,(NAME2+11)
        CP      "R"
        JP      NZ,MUST

;       LD      A,#FF   ;LOAD LIBRARY
;       LD      (LIB_F),A


        LD      A,(F_SEC)
        LD      E,A
        LD      A,(F_TRK)
        LD      D,A
        LD      (FLIBTR),DE
        LD      BC,(NAME2+12)
        CALL    ADD_SECS
        LD      (NX_TRLIB),DE

        LD      HL,#C000-#10-#0100
        CALL    LIB_NXLOAD
        LD      A,6
        CALL    PAGE
        LD      HL,#BEF0+#0800+#10
        LD      DE,#C800
        LD      BC,#0810
        LDDR 

        LD      HL,(#BFFE)
        LD      (Q_MSL),HL
        PUSH    HL

        PUSH    HL
        LD      DE,#C000
        ADD     HL,HL   ;2
        ADD     HL,HL   ;4
        ADD     HL,HL   ;8
        ADD     HL,HL   ;16
        ADD     HL,DE
        LD      (HL),0          ;FIX FOR SHOW LIBRARY CAT!

        CALL    PAGE_N
        POP     BC
        CALL    QUANT_MUS
        POP     HL

        LD      DE,128
        LD      C,#00
MMMKL
        INC     C
        OR      A
        SBC     HL,DE
        JR      NC,MMMKL
        LD      A,C     ;LOAD LIBRARY
        LD      (LIB_F),A
                ;0 - 1 RAZ
                ;1 - 2 RAZA


        JP      LDD_LIB

LIB_NXLOAD
        LD      BC,#0906
        LD      DE,(NX_TRLIB)
        CALL    READ_2
        LD      (FREE_S),HL
        LD      DE,(DUB_TRK)
        CALL    DEC_SEC
        CALL    DEC_SEC
        LD      (NX_TRLIB),DE
        RET 

MUST    XOR     A
        LD      (LIB_F),A

MUST2   LD      A,(F_SEC)
        LD      E,A
        LD      A,(F_TRK)
        LD      D,A
        LD      (TRKSC),DE

        LD      A,(F_LEN)
        OR      A
        CALL    Z,F_LEN255 ;ER_PLAY

        LD      (REAL_PKS),A
;       LD      (REAL_PKS2),A
        CP      #9F
        JR      C,BLOCK_READ
        SUB     #9F
        LD      (F_LEN_OST),A
        LD      A,#9F
        LD      (F_LEN),A

BLOCK_READ
        LD      B,A
        LD      C,0
        LD      DE,(TRKSC)
        LD      (PCK_TRK),DE
        LD      A,4
        CALL    COMMAND
        CALL    READ2
        LD      HL,(DUB_TRK)
        LD      (SON_TRK),HL
;       LD      (PCK_TRK),HL

;       LD      A,(NAME+9)
;;;;    CP      "F"
;       JP      Z,COMP_STP
;       LD      A,(NAME+9)
;       CP      "S"
;       JP      Z,COMP_STR

;        LD      A,(MODE_LOAD)
;        OR      A
;        CALL    NZ,SCAN_PACK
        
        CALL    SCAN_PACK

        LD      A,(LIB_F)
        OR      A
        JR      Z,not_in_lib
;проверим, если мы в библиотеке, то не получилось ли, что вместо трека после распаковки, оказался ещё один пакованный блок Hrust 1.2
;а надо это на случай, если в библиотеку не влазит модуль, ибо в менеджере библиотек ограничение на 16кб!
;таким образом мы можем подсовывать в библиотеку большие файлы уже упакованными, что не нарушает общий принцип построения библиотеки, но обходит
;ебучее ограничение Library Manager.

        LD      A,(hl)
        CP      "H"
        JR      NZ,not_in_lib
        inc hl
        LD      A,(hl)
        CP      "R"
        JR      NZ,not_in_lib

        xor a                   
        LD      (MODE_LOAD),a           ;отключим алгоритмы подгрузки пакованных данных, заставив работать только в памяти!
        call SCAN_PACK
        ld a,#FF
        LD      (MODE_LOAD),a

not_in_lib
        LD      A,(MODE_FSONG)
        LD      IY,BUF_COP
        OR      A
        JR      NZ,DMMS
        LD      IY,MASK_EDITOR

DMMS    LD      A,(IY+#07)
        OR      A
        JR      Z,SONG_SCAN

        LD      A,(NAME+9)
        CP      "F"
        JP      Z,COMP_STP
        CP      "S"
        JP      Z,COMP_STR
SONG_SCAN
        display "scan song ",$
        LD      A,1
        CALL    COMMAND

        PUSH    IX

        LD      IX,(OTK_ISH)
        LD      A,(F_LEN)
        LD      B,A
        LD      C,0
        CALL    SEARCH_MASKED

;       EXX
        LD      (MUS_LEN),HL
        LD      (MUS_LEN2),HL

        POP     IX
        PUSH    AF
        LD      A,#FF                   ;CONT_MUSIC SEARCH
        LD      (CNT_MUS),A

;        LD      A,(MUS_BC+1)
 ;       CP      #A5
  ;      JR      NC,NO_CONT



NO_CONT POP     AF
        JP      Z,ER_PLAY

        LD      A,8
        CALL    COMMAND

        CALL    PRINT_LEN

        CALL    PRINT_NAME
        PUSH    IX
        CALL    REAL_NAME

NOTALK  XOR     A
        LD      (PLAY_SOST+1),A
;       CALL    PRT_FRQ_W

        CALL    INIT_M

NOTALK2 POP     IX
        CALL    INT_ON
        JP      PUSK

ER_PLAY
        XOR     A ;NO CONT_MUSIC SEARCH
        LD      (CNT_MUS),A
        LD      (NEXT_MODE),A
        LD      HL,(MUS_LEN)
        LD      A,#BB
        CP      H
        JR      NZ,TAKSE
        CP      L
        JR      NZ,TAKSE
        LD      HL,#0000
        LD      (MUS_LEN),HL
        JR      NU_I_HULI

TAKSE   CALL    NU_I_HUL

        LD      HL,ISR
        PUSH    HL
        JP      NEXT_SEARCH

NU_I_HULI
        CALL    NU_I_HUL
        JP      PUSK

NU_I_HUL
        LD      A,(PLAY_SOST+1)
        OR      A
        JR      Z,WPLAY
        LD      A,9
WOLS    CALL    COMMAND
        JP      FX_ON

WPLAY   LD      A,8
        JR      WOLS

;SCAN PACKER FULL FILE LENGHT
;----------
SCAN_PACK
        display "scan pack data ",$
        LD      A,#FF
        LD      (CNT_PACK),A
        XOR     A
        LD      (NEXT_MODE),A
        CALL    COMMAND

        LD      DE,(F_SEC)
        LD      HL,(OTK_ISH)
        LD      A,(F_LEN)
        LD      B,A
        LD      C,#00

        LD      (TRKSC),DE
        LD      (LEN_AD),BC
        LD      (RED_AD),HL
        PUSH    HL
        POP     IX

        CALL    GO_PACKER

                ;Z  - NO PACKER
                ;NZ - YES PACKER
        JR      NZ,NX_PPC

;        EI 
;        LD      B,10
;MIHA    ;HALT
;        DJNZ    MIHA
        DI 
        LD      HL,(MUS_LEN)
        LD      A,#BB
        CP      H
        RET     NZ
        CP      L
        RET     NZ
        LD      HL,#0000
        LD      (MUS_LEN),HL
        JR      NU_I_HULI
NX_PPC  LD      HL,(ADR_LD2)
        LD      DE,23296
        OR      A
        SBC     HL,DE
        RET     C

CNT_DP  LD      HL,(ADR_LD2)
        LD      DE,(TRKSC)
        LD      A,(LEN_LD)
        LD      B,A
        LD      C,0


        LD      A,3
        CALL    COMMAND

        ld a,(MODE_LOAD)
        or a
        CALL   nz,READ2           ;нужно чтобы исключить загрузку пакованных данных, если мы находимся внутри распакованного блока в библиотеке треков!
;        CALL    READ2           ;загружаем пакованные данные с диска

;       LD      (#5800),HL
;       LD      (#5802),DE
;       LD      (#5804),BC
;       JP      1278

        LD      A,6
        CALL    COMMAND
        PUSH    IX

        CALL    GO_DEPACK

        POP     IX

        LD      HL,(FRMS)
        LD      A,H
        OR      L
        RET     Z

        LD      A,#FF         ;NEXT PACK
        LD      (NEXT_MODE),A
        LD      (OTK_ISH),HL
        LD      BC,(LENGTH)
        INC     B
        LD      A,B
        LD      (F_LEN),A
        RET 

PRINT_EDITOR
        LD      HL,EDITOR
        LD      DE,#060B
        JP      PRFROM
PRINT_NAME
        LD      HL,NAME_P
        CALL    PRINT
        LD      HL,AUTOR_P
        JP      PRINT

;PAG_ALT JP     PAGE_N
;       JP      PAGE

TWO_BYTE
        LD      A,#A0
LLF8D8  LD      DE,INP_BF+5
        LD      (DE),A
        LD      E,low INP_BF
        LD      A,(MODE_VIEW)
        AND     A
        JR      Z,LLF8EB
        CALL    LLF92E
        LD      A,C
        JR      LLF933
LLF8EB  LD      E,low INP_BF+#04
LLF8ED  PUSH    HL
        LD      H,B
        LD      L,C
        LD      A,B
        OR      C
        JR      NZ,LLF8F8
        LD      A,#30
        LD      (DE),A
        DEC     E
LLF8F8  LD      BC,#110A
        XOR     A
LLF8FC  RLA 
        SUB     C
        JR      NC,LLF901
        ADD     A,C
LLF901  CCF 
        ADC     HL,HL
        DJNZ    LLF8FC
        LD      C,A
        OR      H
        OR      L
        LD      A,#30
        JR      NZ,LLF90F
        LD      A,#30
LLF90F  ADD     A,C
        LD      (DE),A
        DEC     E
        LD      A,E
        CP      low INP_BF-1
        JR      NZ,LLF8F8
        POP     HL
        RET 

ONE_BYTE
        LD      B,A
        LD      DE,INP_BF+3
        LD      A,#A0
        LD      (DE),A
        LD      E,low INP_BF
        LD      A,(MODE_VIEW)
        AND     A
        JR      NZ,LLF92E
        LD      E,low INP_BF+#02
        LD      C,B
        LD      B,A
        JR      LLF8ED
LLF92E  LD      A,#23
        LD      (DE),A
        INC     E
        LD      A,B
LLF933  PUSH    HL
        LD      HL,MIG
        LD      (HL),A
        CALL    LLF942
        CALL    LLF942
        POP     HL
        LD      A,#A0
        LD      (DE),A
        RET 
LLF942  XOR     A
        RLD 
        ADD     A,#90
        DAA 
        ADC     A,#40
        DAA 
        LD      (DE),A
        INC     E
        RET 
MIG     DEFB    #00

;       ORG     25000
;       LD      HL,ST_com
;       LD      IX,ST_rec

;MAKE_ST_STF

SAVE_WORK

        LD      A,(DEC_TYPE)
        OR      A
        RET     Z
        LD      (NAME+9),A
        ld hl,(DEC_TYPE+1)
;делаем трехсимвольное расширение
        ld (BUF_SYS+#30),hl     ;5CDD name+9

        LD      A,#0A
        ld (pedik0+1),a
        CALL    COMMAND
        CALL    CUR_FILE_NAME

        LD      A,(MODE_PLAYER)
        PUSH    AF
        XOR     A
        LD      (MODE_PLAYER),A
        CALL    SAVE_MUSIC2
        xor a
        ld (pedik0+1),a
        POP     AF
        LD      (MODE_PLAYER),A
        RET 

SAVE_MUSIC
        LD      A,5
        CALL    COMMAND
SAVE_MUSIC2
        CALL    FX_OFF
        LD      HL,(DUB_TRK)
        PUSH    HL

;        setbp
        LD      A,(MODE_COPY_D)
        CALL    INIT_DRIVE              ;проинитили дисковод для записи

        CALL    SAVE_MM                 ;сохранили музыку, предварительно проведя поиск и иннициализацию данных, чтоб сохранить без просчитаных адресов и т.п.
        CALL    DAL_M                   ;снова произвети иннициализацию трека, чтобы можно было продолжить воспроизведение.


TUFTEN  LD      A,(MODE_COPY_D)
        LD      C,A
        LD      A,(DRIVE)
        CP      C
        PUSH    AF
        CALL    nz,INIT_DRIVE            ;если это был другой дисковод, вернули и проинитили тот, который был     
        POP     AF
        CALL    Z,CATALOGUE             ;если диск тот же самый, перечитали каталог
        POP     HL
        LD      (DUB_TRK),HL
        JP      FX_ON

SAVE_MM
        display "save track ",$
;        LD      A,1                     ;указали банку, где будем искать музло для реиннициализации
 ;       LD      (track_page),A

     CALL    HIDE1

        LD      A,(MODE_FSONG)
        PUSH    AF

        LD      A,#FF
        LD      (MODE_FSONG),A
NIH2
        LD      A,(CUR_EDITOR)
        CP      56
        JR      NZ,SAVE_NO_TS
;        LD      A,13
 ;       CALL    COMMAND
      
        XOR     A
       LD      (track_page),A
      CALL    PAGE
        POP     AF
        LD      (MODE_FSONG),A
        LD      HL,(TS_1)
        LD      DE,(TS2_LEN)
        JP      NO_PLAYER

SAVE_NO_TS
        xor a
        LD      IX,#C000

        LD      HL,(ADR_SV_MUS)
        LD      DE,(MUS_LEN2)
        ld a,(noplay_exit)
        or a
        jr z,trakvlez
                        ;трек в буфере под отгрузку залазит в ПЗУ, такое сохранять низя!
        ld ix,(track_de)
        ld a,#ff
trakvlez
        inc a
;        ld (savefpage+1),a
        LD      (track_page),A
        call PAGE
        LD      A,(CUR_EDITOR)

;проверяем на то, что текущий трек в формате PSC
;если да, то надо интегрировать доработку, исключающую циклический зависон.
;не помню где я этот зависон нашел, но он был!

        and #7f
        cp 31           ;PSC +player
        jp z,xren15
        cp 32           ;PSC -player
        jp z,xren15
        cp 53           ;PSC 1.3
        jp z,xren15


;       CP      45
;       JR      Z,STP_RA_FIX
;       CP      48
;       JR      Z,STP_RA_FIX
        CP      #05             ;STF WP
        JR      Z,NIH1
        CP      #06             ;STF WOP
        JR      NZ,NIH

;STF TO STR CONVERTER
;-----------------

NIH1
        LD      A,13
        CALL    COMMAND

;перекидываем конвертор в основную память
;-------------
        LD      A,3
        CALL    PAGE
;        setbp
        LD      HL,STF_START
        LD      DE,forSTF2STR
        LD      BC,STF_END-STF_START
        LDIR 

        LD      A,1
        CALL    PAGE

ST_rec  EQU     stf_module                      ;где лежит трек в Flash формате
ST_com  EQU     forSTF2STR+STF_END-STF_START    ;#200         ;#6400            ;куда складываем перекодированный вариант в STR формате

        LD      HL,ST_com      
        push hl 
        LD      IX,ST_rec
        CALL    stk2str         ;#6200
        pop ix
;        LD      IX,ST_com
        xor a
;        ld (save_stat),a        ;чтоб плеера перекидывал
;-----------
;запускаем поиск, который по идее должен найти конверченный трек и приступить к его воспроизведению.

NIH
  ;      setbp
        ld (save_stat),a
        setbp
        LD      A,#40
        LD      (F_LEN),A
        LD      (LL8E5B),A
        LD      BC,128
        CALL    SEARCH_MASKED1

        CALL    PRINT_NAME
        CALL    REAL_NAME
        POP     AF
        LD      (MODE_FSONG),A

        LD      HL,(ADR_SV_MUS)
        LD      DE,(MUS_LEN2)
        LD      A,D
        OR      E
        RET     Z
        LD      A,(MODE_PLAYER)
        OR      A
        JR      Z,dont_save_player
        LD      BC,#C000
        OR      A
        SBC     HL,BC
        ADD     HL,DE
        EX      DE,HL
        LD      HL,#C000
dont_save_player        
        ld a,(noplay_exit)
        or a
        jr z,NO_PLAYER
        push ix
        pop hl
        LD      DE,(MUS_LEN2)

NO_PLAYER

;проверка на PT3 TS
;если да, то надо убрать инъекцию для нормальной отгрузки с плеером
 ;       ld a,(CUR_EDITOR)
 ;       and #7f
 ;       cp 59
 ;       jr nz,NO_PLAYER
        ld a,(TS_ENABLE)
        or a
        jr z,NO_PTFIX
;уберем мою инъекцию для TS
        ld a,#01
        push af
        call banker
        pop af
        ld (ptc896),a
        ld bc,#fffd
        ld (ptc897),bc
NO_PTFIX

        LD      B,D
        LD      C,E
        EX      DE,HL
        LD      HL,NAME
savefpage
        ld a,(track_page)                ;00 для длинных треков TS шобэ память была 48, 1 шобе из банки выгрузить
        CALL    SAVE_FILE
        xor a
        ld (save_stat),a
        LD      A,8
        JP      COMMAND

;возвращаем данные в PSC плеере, убиирая мою антицикл доработку

xren15
        ld hl,#c0b8
        ld (hl),#F1
        inc l
        ld (hl),#FE
        inc l
        ld (hl),#FF
        jp NIH

;STP_RA_FIX
;        LD      A,1
;        CALL    PAGE
;        LD      A,#20
;        LD      (#C74C),A
;        LD      A,7
;        CALL    PAGE
;        JR      NIH

IN_FILE LD      A,6
        CALL    PAGE
        CALL    IN_FIL
        CALL    PAGE_N
        JP      CUR_FILE_NAME

;поиск трекеров
;ни хуя уже так не делает! когда поиск в памяти доходит до адреса #C000 и выше, производится перекидывание буфера в #6100

SEARCH_MASKED
        display "search ",$
        LD      A,B
;       LD      A,#20
        LD      (LL8E5B),A

        XOR     A
        LD      (track_page),A

        CALL    WIEV_PROCENT_INIT
        CALL    WIEV_PROCENT

        LD      A,#FF
        LD      (GO_LEN),A
;       LD      (MUS_LEN),HL

;        LD      A,(ADDL_MODE)
;        OR      A
;        JR      Z,SEARCH_MASKED1

;        LD      HL,(MUS_LEN)
;        LD      A,H
;        OR      L
;        JR      Z,SEARCH_MASKED1
;        LD      A,H
;        CP      #41
;        JR      NC,SEARCH_MASKED1
;        LD      HL,(MUS_LEN)
;        LD      DE,128
;        OR      A
;        SBC     HL,DE
;        EX      DE,HL
;        ADD     IX,DE
;        LD      H,B
;        LD      L,C
;        OR      A
;        SBC     HL,DE
;        LD      B,H
;        LD      C,L

SEARCH_MASKED1
      ;  setbp
;        LD      A,6
;        CALL    PAGE
        call TO_P3      ;замутим копию из экрана в буфер
        ld a,(track_page)
        call PAGE


SEARCH_MASKED2
     ;   setbp
        LD      A,(MODE_FSONG)
        LD      IY,BUF_COP
        OR      A
        JR      NZ,SMMS
        LD      IY,MASK_EDITOR
SMMS    

        LD      (CNT_IX),IX
        LD      (CNT_BC),BC
        LD      (MUS_IX),IX
        LD      (MUS_BC),BC

        LD      A,(IY+#06)
        or a
        CALL    nz,FST_SEARCH
        JP      NZ,MUSIC_OK_new

        LD A,(IY+#07)   
        or a
        CALL    nz,STR_SEARCH
        JP      NZ,MUSIC_OK_new

        LD A,(IY+#00)   
        or a
        CALL    nz,STP_SEARCH
        JP      NZ,MUSIC_OK_new

        LD A,(IY+#02)
        or a
        CALL    nz,ASM_SEARCH
        JP      NZ,MUSIC_OK_new

        LD      A,(IY+#04)
        OR      A
        CALL    nz,PSM_SEARCH
        JP      NZ,MUSIC_OK_new

        LD      A,(IY+#01)
        OR      A
        CALL    nz,PSC_SEARCH              ;после PSM! иначе иногда в треках PSM находит PSC. пример трек TRASHE
        JP      NZ,MUSIC_OK_new

        LD      A,(IY+#03)
        OR      A
        CALL    nz,GLB_SEARCH
        JP      NZ,MUSIC_OK_new

        LD      A,(IY+#08)
        OR      A
        CALL    nz,SQT_SEARCH
        JP      NZ,MUSIC_OK_new

        LD      A,(IY+#05)      
        or a
        CALL    nz,PRT_SEARCH              ;последним, ибо сука портит память! надо понять нахуя?
        JP      NZ,MUSIC_OK_new


        LD      IX,(MUS_IX)
        LD      BC,(CNT_BC)

        LD      A,(MODE_SONG)
        OR      A
        JR      Z,GO_ONE_BYTE
        ld a,lx
        or a
        jr z,$+5
           ld lx,#00
        INC     HX

        DEC     B
        JR      GO_256_BYTE

GO_ONE_BYTE
        INC     IX
        DEC     BC
GO_256_BYTE
        CALL    WIEV_PROCENT

        PUSH    BC
        CALL    654
        POP     BC
        LD      A,E
        CP      #FF
        JR      Z,NX_TR
        CP      21              ;E
        JR      Z,EX_KEY_1
        CP      37              ;Q
        JR      Z,QU_SRM


NX_TR   LD      A,B
        CP      #9f+1
        JP      C,SEARCH_MASKED2

        call EX_PACK

EDITOR_UNKNOWN

        CALL    OF_IM2
;        CALL    PAGE_N

        LD      A,(EDIT_VIEW+1)
        OR      A
        JR      Z,USE_OK

        LD      HL,EDITOR2
        LD      DE,EDITOR
        LD      BC,LENSA
        LDIR 

USE_OK  CALL    CLS_EDITOR

        LD      HL,UNC_EDITOR
        LD      DE,EDITOR
        LD      BC,LENSA
        LDIR 
        CALL    PRINT_EDITOR
        LD      A,#FF
        LD      (EDIT_VIEW+1),A
        LD      HL,#0000
        LD      (MUS_LEN),HL
        LD      (CUR_EDITOR),A
        XOR     A
        RET 

        display "exit e q ",$
EX_KEY_1
;       POP     BC
        LD      HL,#0000
ZOL     LD      (MUS_LEN),HL
        EXX 
        call EX_PACK
        call PAGE_N
        exx

        LD      A,(TS_ENABLE)
        or a
        jr nz,gasi
        LD A,(noplay_exit)
        or a
        ret z
gasi
        call PLAY_OFF
        XOR     A
        RET 
QU_SRM  LD      HL,#BBBB
        JR      ZOL

OF_IM2
;       CALL    INT_OFF
        CALL    FX_OFF
        LD      A,#06
        JP      banker

UNC_EDITOR
        DEFB    "Unknown editor version or not music file"

MUSIC_OK_new
        display "mus ok ",$

    ;    setbp
;        LD      (CNT_IX+2),de
        LD      (MUS_IX),de
        ld      (track_de),de

        push ix
        pop hl
        ld      (track_ix),hl
        ex de,hl
        or a
        sbc hl,de               ;вычислили разницу между адресом поиска и фактическим адресом найденного трека
        ld de,(CNT_BC)
        ex de,hl
        or a
        sbc hl,de               ;вычли из общей длины поиска разницу

        LD      (CNT_BC),hl
        LD      (MUS_BC),hl

MUSIC_OK

        PUSH    AF
;        CALL    OF_IM2          ;включает page 6
        xor a
        ld (noplay_exit),a              ;нужно чтоб вернуть возможность играть музло фоном после выхода
        LD      (EDIT_VIEW+1),A
        call EX_PACK
        ld a,6
        call banker

        POP     AF

;       POP     BC
;       POP     IX
        LD      IX,(MUS_IX)
        LD      BC,(MUS_BC)

        LD      (CUR_EDITOR),A
        LD      (MUSIC_OK_FROM),IX
        LD      (MUSIC_OK_FREE),BC

        CALL    CLS_EDITOR

        LD      C,A
        LD      HL,EDITOR_TABLE
        CALL    MUSIC_OK0
        JP      Z,EDITOR_UNKNOWN

        LD      A,(GO_LEN)
        OR      A
        JR      Z,FDGF

        DEFB    #21
EDITOR_ITEM
        DEFW    #0000
        CALL    GET_PLAY

FDGF    call ret_bank
        ; CALL    B_PAGE

        CALL    PRINT_EDITOR
        EXX 
        LD      A,#FF
        OR      A
        RET 

MUSIC_OK0
        LD      E,(HL)
        INC     HL
        LD      D,(HL)
        INC     HL
        LD      (EDITOR_ITEM),DE

        XOR     A
        ld      de,DEC_TYPE
        LD      (DE),A

        LD      A,(HL)
        BIT     7,(HL)
        JR      Z,MKOS2

;получаем тип файла для сохранения в формате редактора
;либо три символа, либо один + два нолика

        AND     #7F
        push af,bc
        INC     HL
        ld bc,3
        ldir
        pop bc,af
        dec hl
;        JR      MKOS2

MKOS2   CP      C
        JR      NZ,MUSIC_OK2
        INC     HL
        LD      DE,EDITOR
MUSIC_OK5
        LD      A,(HL)
        CP      #FD
        JR      Z,MUSIC_OK4
        CP      #FF
        JR      Z,MUSIC_OK4
        LD      (DE),A
        INC     HL
        INC     DE
        JR      MUSIC_OK5
MUSIC_OK4
        LD      A,5
        AND     A
        RET 
MUSIC_OK2
        LD      A,#FD
        CP      (HL)
        JR      Z,mur1
        LD      A,#FF
        CP      (HL)
        inc hl
        JR      NZ,MUSIC_OK2
        XOR     A
        RET 
mur1    inc hl
        jr MUSIC_OK0

SQT_SEARCH
        ld hl,sqt_version
        ld a,#3E
        jp detector

sqt_version
        dw      sqts_2-sqts_1
        dw      sqts_1
        db 40           ;sq-tracker wopl
        dw #0000
        dw SQT_SER
        db 39
        dw  #0510
        dw SQT_SER
        db #FF


PRT_SEARCH
        ld hl,prt_version
        ld a,#21                ;LD hl,xxx первая команда в плеере по адресу +0, нужно для уверенности что это плеер, а не хуйня!
        jp detector

prt_version
        dw      prts_2-prts_1
        dw      prts_1
        db 56                   ;VT-II Turbo-Sound wopl
        dw #0000                ;ДОЛЖЕН БЫТЬ ОБЯЗАТЕЛЬНО ПЕРВЫМ В ПОИСКЕ! ИНАЧЕ НАЙДЕТ ПРОСТО ТРЕК ОТ ПТ!!!
        dw VT2TS_SER
        db 59                   ;PRT 3.72 wopl
        dw #0000
        dw PRT_SER_372
        db 19                   ;PRT 3.xx wopl
        dw #0000
        dw PRT_SER_3X
        db 18                   ;prt 3.x wpl
        dw #0E21
        dw PRT_SER_3X
        db 54
        dw #086e                ;vt2 player in grongy time
        dw PRT_SER_3X
        db 54
        dw #099c                ;vt2
        dw PRT_SER_3X
        db 47
        dw #0c00                ;prt 3.67
        dw PRT_SER_3X
        db 55
        dw #0c0c                ;vt2 uniplay
        dw PRT_SER_3X
;        db 55
 ;       dw #0c0c                ;vt2
  ;      dw PRT_SER_3X
        db 42
        dw #0c7f                ;prt 3.57
        dw PRT_SER_3X
        db 42
        dw #0c89                ;prt 3.53
        dw PRT_SER_3X
        db 42
        dw #0d86                ;prt 3.5x
        dw PRT_SER_3X
        db 46
        dw #0900                ;ptu
        dw PRT_SER_3X
        db 46
        dw #0ced                ;ptu
        dw PRT_SER_3X

;----------------------
        db 11                   ;prt 1.1
        dw #06c6
        dw PRT_SER_11
        db 12                   ;prt 1.1 wopl
        dw #0000
        dw PRT_SER_11
        db 13                           ;prt 2.0
        dw #0a1f
        dw PRT_SER_2X
        db 14                           ;prt 2.1
        dw #0a2f
        dw PRT_SER_2X
        db 15                           ;prt 2.1 wopl
        dw #0000
        dw PRT_SER_2X
        db 16                           ;prt 2.4
        dw #0A45
        dw PRT_SER_2X
        db 15                           ;prt 2.4 wopl
        dw #0A45
        dw PRT_SER_2X
        db #FF

GLB_SEARCH
        ld hl,glb_version
        ld a,#21
        jp detector

glb_version
        dw      gtrs_2-gtrs_1
        dw      gtrs_1
        db 50           ;gtr 1.1 wpl
        dw #05F5
        dw GLB_11_SER
        db 52           ;gtr 1.2 wopl
        dw #0000 
        dw GLB_11_SER
        db 37           ;gtr 1.0 wopl
        dw #0000
        dw GLB_SER
        db 36           ;gtr 1.0 wpl
        dw 1736
        dw GLB_SER
        db #FF

PSM_SEARCH
        ld hl,psm_version
        ld a,0
        jp detector

psm_version
        dw      psms_2-psms_1
        dw      psms_1
        db 30
        dw #0000
        dw PSM_SER
        db 29
        dw #0496
        dw PSM_SER

        db 58
        dw #0000
        dw PSM41_SER
        
        db 57
        dw #047a
        dw PSM41_SER
        db #FF


PSC_SEARCH
        ld hl,psc_version
        ld a,#21
        jp detector

psc_version
        dw      pscs_2-pscs_1
        dw      pscs_1
        db 32           ;psc wopl
        dw #0000
        dw PSC_SER
        db 31           ;psc 1.4
        dw #0BA2
        dw PSC_SER
        db 31           
        dw #0bab        ;psc 1.6
        dw PSC_SER
        db 53
        dw #0c95        ;psc 1.3
        dw PSC_SER
        db #FF

fst_version
        dw      fsts_2-fsts_1
        dw      fsts_1
        db 34            ;fst wopl
        dw #0000
        dw FST_SER
        db 33            ;fst wpl version
        dw #0b65
        dw FST_SER
        db 33            ;fst 1.8 wpl
        dw #0c05                
        dw FST_SER
        db 33            ;fst wpl version
        dw #0c3b                
        dw FST_SER
        db #FF

FST_SEARCH
        ld hl,fst_version
        ld a,#21
        jp detector

stp_version
        dw      stps_2-stps_1
        dw      stps_1
        db 10
        dw #0000
        dw STP_SER
        db 48
        dw #0000
        dw STP_RA_WOP
        db 9
        dw #0768
        dw STP_SER
        db 41
        dw #0788
        dw STP_SER
        db 45
        dw #074c
        dw STP_RA_WOP
        db #FF

STP_SEARCH
        ld hl,stp_version
        ld a,0          ;#21
        jp detector

;SON_SEARCH
;        LD      A,(IY+#05)
;        OR      A
;        RET     Z
;        CALL    SON_SER
;        RET     NZ
;        LD      HL,SON_00
;        CALL    SEARCH_TABLE
;        RET 

STR_SEARCH
        ld hl,str_version
        ld a,0  ;#21
        jp detector


str_version
        dw      strs_2-strs_1
        dw      strs_1
        db 4            ;stk wopl
        dw #0000
        dw STK_SER
        db 2            ;str wopl
        dw #0000
        dw STR_SER
        db 2            ;str dragonlord некий. нашел несколько треков, играются обычным плеером в итоге
        dw #0800        
        dw STR_SER
        db 6            ;stf wopl
        dw #0000
        dw STF_SER
        db 38           ;str 3.0
        dw #04a8
        dw STR_SER
        db 1            ;str 00
        dw #043c
        dw STR_SER
        db 3            ;str ksa
        dw #069a 
        dw STK_SER
        db 5            ;str fls
        dw #059d
        dw STF_SER
        db 8            ;super sonic wopl
        dw #0000
        dw SON_SER
        db 7            ;super sonic wpl
        dw #0452
        dw SON_SER
        db 7            ;super sonic track with standart str player
        dw #043c        
        dw SON_SER
        db #FF

asm_version
        dw      asms_2-asms_1
        dw      asms_1

        db 22                   ;код редактора, если будет найден трек этой процедуркой
        dw #0000                ;смещение до адреса анализа от текущего адреса поиска. это для быстрого перехода на поиск с плеером и без него
        dw ASM_012_WOP          ;адрес процедуры определения трека

        db 21
        dw #04A7
        dw ASM_012_WOP

;        dw #0478        ;ASM 0.xx нужно писать детектилку без плеера!
;        dw ASM_0XX      ;исключить надо пожалуй.
;        db 20           

        db 28
        dw #0000
        dw ASM_1XX_WOP

        db 26           ;!нужен может свой код?
        dw 1560             ;ASM 1.12+ поддержим свой плеер, хуле поделать :)
        dw ASM_1XX_WOP

        db 26
        dw #0671                ;ASM 1.12
        dw ASM_1XX_WOP

        db 25
        dw #0617                ;ASM 1.11
        dw ASM_1XX_WOP

        db 24
        dw #05F9                ;ASM 1.10
        dw ASM_1XX_WOP

        db 23
        dw #04CC                ;ASM 1.03
        dw ASM_1XX_WOP

        db 27
        dw #0A84                ;ASM 2.0
        dw ASM_1XX_WOP

        db 20                   ;ASM 0.xx хуйская версия, выпущенная раньше 0.12. Самого редактора не видал, но треки есть.
        dw #0000
        dw ASM_0XX_SER
        db #FF

;сука, сократил детектор мелодий на 370 байт, а всё потому, что переделал систему поиска трека с плеером.
;пиздец, как я раньше не додумался до этого способа. еблан. теперь придётся пушер переделывать на этот метод.

ASM_0XX_SER
        LD      HL,ASM_0XX
        jp    SEARCH_TABLE

ASM_SEARCH
        ld hl,asm_version
        ld a,0

detector
        ld (decl+1),a
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        ld a,(hl)
        inc hl
        push hl
        ld h,(hl)
        ld l,a
        ld de,SHIT
        ld a,6
        call PAGE
        ldir
        pop hl
        inc hl
        ld a,(track_page)
        call PAGE

detector_2
        ld a,(hl)
        ld c,a
        cp #FF
        ret z           ;таблица кончилась, нихуя не нашли
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)       ;длина добавляемого "типа" плеера
        ld (fufel+1),de
        inc hl
        push ix
        add ix,de
        push ix
        ld e,(hl)
        inc hl
        ld d,(hl)       ;de адрес процедуры определения модуля
        inc hl          ;C - код редактора
        push bc
        push hl
        ld hl,cnt_1
        push hl
        push de
        ret
cnt_1
        pop hl
        pop bc
        pop de
        pop ix
;        setbp
        ld a,c          ;код редактора взяли
        jr nz,fufel2
        jr detector_2

fufel2  push de
fufel   ld de,#0000     ;проверка на то, был ли текущий найденный трек с добавлением плеера
        ld a,d
        or e
        pop de
        jr z,decl2      ;если 0, то плеер не добавлялся
decl    ld a,#00        ;нужно ли проверить контрольный байт плеера?
        or a
        jr z,decl2      ;0 не надо, иначе значение, которое должно быть в начале плеера
        cp (ix+#00)     ;если трек был с плеером, то проверим по адресу начала плеера наш контрольный байт
        jr nz,detector_2        ;хуй, байта нет. нашли хуйню

decl2   inc a   ;make nz
        ld a,c
        ret

;        ret nz          ;de адрес модуля, А - код редактора, только для исключения пидарского ASM 0.xx и 0.12        
;        jr detector_2

NOT_MUSIC_FILE
        XOR     A
EXIT_M  RET 

        ENT 
MAIN_END


ISR
        disp interrupt_addr
DRIVE   DEFB    #00
        ;CURRENT DISK DRIVE
OLD_DRV DEFB    #00
ST_DRV  DEFB    #00
track_ix        dw 0    ;адрес трека до прибавления длины плеера
track_de        dw 0    ;адрес трека фактически найденный
LL8E5B  DEFB    #01     ;QUANT SECTOROV
CNT_IX  dw 0
save_stat       db 0    ;обрабатывать ли плеера при нахождении трека. нужна хуйня для работы отгрузки треков, чтоб снова плеер не копировать!
NAME    DEFB    "NO NAME .C",#A0
tsnpctext
        db      "TSNPC"
tspostext
        db      "TSPOS"
noaytext
        db      "NO AY"        
ayimtext
        db      "AY/YM"
DOWNPIX
DPIX_HL INC     H
        LD      A,H
        AND     #07
        RET     NZ
        LD      A,L
        ADD     A,#20
        LD      L,A
        RET     C
        LD      A,H
        SUB     #08
        LD      H,A
        RET 
check_len
        push hl
        ex de,hl
        xor a
        add hl,de
        ld de,#0000
        ex de,hl
        or a
        sbc hl,de
        ld de,#4000
        ex de,hl
        or a
        sbc hl,de
        pop hl
        ld (noplay_exit),a
        ret nc                  ;трек вместился в страницу
        ld a,#FF
        ld (noplay_exit),a
        ret

        display "free to #5959 ",(#5959-interrupt_addr)-($-interrupt_addr)
        ds (#5959-interrupt_addr)-($-interrupt_addr),#FF

;#5959  
        di
        ld (set_sp+1),sp
        ld sp,#5b00+#080
        PUSH    IY
        PUSH    IX
        PUSH    HL
        PUSH    DE
        PUSH    BC
        PUSH    AF
        EXX 
        EX      AF,AF'
        PUSH    HL
        PUSH    DE
        PUSH    BC
        PUSH    AF

        IFN     DEBUG
        LD      A,#01
        OUT     (#FE),A
        ENDIF 
                                ;1 INT
                                ;2 MUSIC
                                ;5 VOICEMETTER
                                ;4 MOUSE

;        setbp
;        LD      A,(B_PAGE+1)
;        PUSH    AF
        ld a,#07
        call bank_store

EDIT_VIEW
        LD      A,#00
        OR      A
        JR      Z,NO_MOUS
TIMER   LD      BC,200
        DEC     BC
        LD      (TIMER+1),BC
        LD      A,B
        OR      C
        JR      NZ,NO_MOUS
        XOR     A
        LD      (EDIT_VIEW+1),A
        LD      BC,200
        LD      (TIMER+1),BC

        CALL    HIDE1
        LD      HL,EDITOR2
        LD      DE,EDITOR
        LD      BC,LENSA
        LDIR 
        CALL    PRINT_EDITOR
        CALL    SHM1
;       CALL    PAGE_N

NO_MOUS
        LD      A,#00
        OR      A
        JP      NZ,PLAY_SOST


        IFN     DEBUG
        LD      A,#04
        OUT     (#FE),A
        ENDIF 

        CALL    MOUSE_INT
        EXX 

PLAY_SOST
        LD      A,#FF
        OR      A
        jr nz,EXIT_INT

        IFN     DEBUG
        LD      A,#02
        OUT     (#FE),A
        ENDIF 
;        LD      HL,(PLAY_SONG)
        LD      A,1
        CALL    PAGE

        DEFB    #CD
PLAY_SONG
        DEFW    huyka

EXIT_INT
        LD      A,7
        call    banker
        CALL    VOICE           ;было call z,VOICE

        LD      HL,#C0C0
        LD      B,#17
CLS_MS1 LD      (HL),#00
        INC     L
        DJNZ    CLS_MS1

        IFN     DEBUG
        XOR     A
        OUT     (#FE),A
        ENDIF 

        call bank_restore
        POP     AF
        POP     BC
        POP     DE
        POP     HL
        EXX 
        EX      AF,AF'
        POP     AF
        POP     BC
        POP     DE
        POP     HL
        POP     IX
        POP     IY
set_sp  ld sp,#0000
        ei
huyka   RET 


PRFROM  CALL    PAG_ALT
;       LD      A,1
;       LD      (AA8307),A
        JP      PRN_FR

PRINT   CALL    PAG_ALT
;       LD      A,1
;       LD      (AA8307),A
        JP      PRINTT

;PoS Turbo-Sound enjection in Vortex-II TS player!
;
;        disp #c896
;        ld bc,#fffd     ;#01fdff
;        ld a,(#c951)
;        and a
;        jp z,llc8a1      ;if 0 no switch TS
;        out (c),b       ;#ff AY1
;llc8a1  exa
;        ld hl,#c9c9
;        call llc8b1
;        exa
;        ret z
;        ld b,d
;        cpl
;        out (c),a       ;#fe AY0
;llc8ae  ld hl,#ca4e
;llc8b1  xor a           ;out to ports
;        ent


ts_pt_sw
        ld bc,#fffd     ;#01fdff
        ld a,(ptc951)
        and a
        jp z,llc8a1      ;if 0 no switch TS
;        out (c),b       ;#ff AY1
        push af
        call SW_AY1
        pop af
llc8a1  exa
        ld hl,ptc9c9
        call ptc8b1      ;xor a ld de,ffbf
        exa
        ret z
        ld b,d
;        cpl
;        out (c),a       ;#fe AY0
        call SW_AY0
        jp ptc8ae         ;ld hl,#ca4e


PSC_CH
        LD      B,0
PSC_CH2 POP     AF
        CP      #FF
        JP      NZ,#C0C2
        POP     HL
        ADD     HL,DE
        LD      SP,HL
        DJNZ    PSC_CH2
        JP      #C0C2
;-------------------------------------

INIT_M
        CALL    INT_OFF
        CALL    DAL_M
        JP      INT_ON

DAL_M   LD      A,1
        CALL    PAGE
        LD      A,(TS_ENABLE)
        OR      A
        JR      Z,NTS1          ;no ts
        ld c,a
        ld a,#c3
        ld (ptc896),a
        ld hl,ts_pt_sw
        ld (ptc897),hl

;        ld a,#01
;        ld (ptc896),a
;        ld hl,#fffd
;        ld (ptc897),hl
        ld a,c
        cp 2
        jr z,NTS1               ;ts alco

vtts
        LD      HL,(TS_1)
        LD      DE,(TS_2)
        LD      A,#10           ;ENABLE TS PLAYER
        LD      (#C00A),A
NTS1
        DEFB    #CD
INIT_SONG
        DEFW    INITIATOR_M
        LD      A,7
        jp     banker
;        JP      PAGE_N
;       ENT

SYS_T   DEFB    "SYS.TRK.  "
NOT_U   DEFB    "NOT USED  "
FL_BF   DEFS    9
        DEFS    5
FL_S    DEFB    0
FL_T    DEFB    0
TS_ENABLE
        DEFB    0
TS_MODE DEFB    #00
BUF_FX2 DEFS    16


PRT3_LEN
;       LD      HL,#CD9A            ;CE21 ;CD86
        PUSH    IX
        POP     HL

        LD      (RUBL+1),HL
        LD      (LLC06C),HL
        LD      BC,105   ;64+3
        ADD     HL,BC

        LD      (LLC079),SP
        LD      SP,HL
        LD      DE,#0000        ;LLC0A0
        LD      A,#30   
LLC06A  POP     BC
        LD      HL,#0000
LLC06C  EQU     $-#02
        ADD     HL,BC
        OR      A
        SBC     HL,DE
        JR      NC,DAS
        ADD     HL,DE
DAS2    DEC     A
        JR      NZ,LLC06A
        LD      SP,#0000
LLC079  EQU     $-#02
;        PUSH    DE
;        POP     HL
        ex de,hl
        inc hl  ;loop image
        ld e,(hl)
        inc hl
        ld d,0
        add hl,de
RUBL    LD      DE,#0000 ;CD9A       ;CE21    ;CD86
        OR      A
        SBC     HL,DE
        RET 
DAS     ADD     HL,DE
        LD      D,H
        LD      E,L
        JR      DAS2

TS_1    DEFW    0       ;���� �४
TS_2    DEFW    0       ;��ன �४
TS1_LEN DEFW    0       ;�筠� ����� ��ࢮ�� �४�
TS2_LEN DEFW    0       ;����� �ᥣ� TS �४�
noplay_exit     db 0

;DE TRACK SECTOR
;B QUANT READ SECTORS

DEC_SEC
;AEC_SEC
        inc b
        DEC     E
        LD      A,E
        CP      #FF
        RET     NZ
        LD      E,#0F
        DEC     D
        RET 
INC_SEC
        INC     E
        LD      A,E
        CP      #10
        RET     NZ
        LD      E,#00
        INC     D
        RET 


        ENT 

END_ISR

END_8000

;------------------------------------------------------
;BANK #03
;------------------------------------------------------

        ORG     #C000,3
FOR_P
        include "for_play.asm"
STF_START
        INCLUDE "stflash2stracker.asm"
STF_END

strplayer
        incbin "inc/players/STRP.C.zx0"
strplayer_e

stkplayer
        incbin "inc/players/STKP.C.zx0"
stkplayer_e

stfplayer
        incbin "inc/players/STFP.C.zx0"
stfplayer_e

stpplayer
        incbin "inc/players/STP.C.zx0"
stpplayer_e

stpraplayer
        incbin "inc/players/STPRAP.C.zx0"
stpraplayer_e



END_C3

        ORG     #C000,4
pt1player
        incbin "inc/players/PRT1P.C.zx0"
pt1player_e

pt2player
        incbin "inc/players/PRT23UNI.C.zx0"
pt2player_e

fstplayer
        incbin "inc/players/FSTP.C.zx0"
fstplayer_e

pscplayer
        incbin "inc/players/PSCP.C.zx0"
pscplayer_e

sqtplayer
        incbin "inc/players/SQTP.C.zx0"
sqtplayer_e

glb1player
        incbin "inc/players/GLB10P.C.zx0"
glb1player_e

glb11player
        incbin "inc/players/GLB11P.C.zx0"
glb11player_e

asm0xplayer
        incbin "inc/players/ASM0XP.C.zx0"
asm0xplayer_e

;asm012player
 ;       incbin "inc/players/ASM012P.C.zx0"
;asm012player_e

asm112player
;        incbin "inc/players/ASM112P.C.zx0"
        incbin "inc/players/ASM113P.C.zx0"
asm112player_e

psmplayer
        incbin "inc/players/PSMP.C.zx0"
psmplayer_e

psm41player
        incbin "inc/players/PSM41P.C.zx0"
psm41player_e

;        INCLUDE "zx/034!   STP_COMP.C"
        INCLUDE "stp_compiler.asm"
END_4C

        display "end #04 page: ",/A,$," free: ",$-#C000

;------------------------------------------------------
;BANK #06 SEARCH MODULES
;------------------------------------------------------


        ORG     #C000,6

;-----------------------------
;����� ��� �������� �����
;-----------------------------
        DEFS    2304,0


        ORG     #C000+2304,6 ;2048,6

TABLE_BUFER

        DEFB    "PUSH"
        ;TABLE CHECK

        DEFS    640,#EE ;FOR 150 FILES

;+0     EDITOR CODE 0-7F
;+0     PACKER CODE 80-FF
;+1     TRACK
;+2     SECTOR
;+3,4   ADDRESS IN PACK BLOCK

        DEFB    "END"
        ;END TABLE CHECK

S_MSTART

; INCLUDE "zx/012!   IN_FIL.C"
; INCLUDE "zx/023!   EDIT_TAB.C"

        include "in_file_info.asm"
        include "editors_table.asm"

prts_1
        include "prt_search.asm"
prts_2
asms_1
        INCLUDE "asm_search.asm"
asms_2
strs_1
        include "str_search.asm"
strs_2
stps_1
        include "stp_search.asm"
stps_2
fsts_1
        include "fst_search.asm"
fsts_2
pscs_1
        include "psc_search.asm"
pscs_2
psms_1
        include "psm_search.asm"
psms_2
gtrs_1
        include "gtr_search.asm"
gtrs_2
sqts_1
        include "sqt_search.asm"
sqts_2

S_MEND

;------------------------------------------------------
;BANK #06 DEPACKER MODULES
;------------------------------------------------------

        INCLUDE "depackser.ASM" ;#4700

END_6C
;        display "end #06 page: ",/A,$," free: ",$-#C000

FRE600  EQU #FFFF-END_6C
FRECE3  EQU buffer-END_C3
F2      EQU FNT-END_MAIN
FRPL    EQU #FFFF-END_4C

 DISPLAY "Bank #00: #8000,", END_8000-#8000
 DISPLAY "Bank #03: #C000,", END_C3-#C000," Free to ", buffer, ": ",FRECE3, ". From ",buffer," buffer for main screen data copy! "
 DISPLAY "Bank #04: #C000,", END_4C-#C000," Free: ",FRPL," last: ",END_4C
 DISPLAY "Bank #06: #C000,", END_6C-#C000," Free: ",FRE600," last: ",END_6C
 DISPLAY "Bank #07: #D800,", END_MAIN-#D800," Free to #FA00 (font): ",F2
 DISPLAY "------"
 DISPLAY "Bank #06: #C000,#900 disc catalog buffer"
 DISPLAY "Bank #06: #C900,",S_MSTART-TABLE_BUFER," table tracks buffer"
 DISPLAY "Bank #06: searchers ",S_MSTART, ",",S_MEND-S_MSTART
 DISPLAY "------"

;SFRE    EQU     #4500-(DISK_END-SYSTEM_START)-TOSYS
;DFRE    EQU     SHIT-(DISK_END-DISK_START)-#4500
DMN     EQU     #57FF-(MAIN_END-MAIN_START)-SHIT

 DISPLAY "System & disc              : ",TOSYS,",",DISK_END-SYSTEM_START, " Last: ", SHIT
; DISPLAY "Disk:   #4500,",DISK_END-DISK_START," Free: ",DFRE
 DISPLAY "Resident from to #57FF     : ",SHIT,",", #57FF-SHIT
 DISPLAY "Catalog. Tracker detectors : ",SHIT,",", MAIN_END-MAIN_START
 DISPLAY "Trackers install (for play): ",SHIT,",", LAST_FRP-SHIT
 DISPLAY "Packers detector           : ",SHIT,",", END_SEAR_PAC-START_SEAR_PAC
 DISPLAY "Packers decompressor module: ",SHIT,",", END_PACKER-START_PACKER
 DISPLAY "Main code #07 bank         :  #DB00,", END_MAIN-#DB00," free to #FA00: ",#FA00-END_MAIN
 DISPLAY "Interrupt IM2              : ",interrupt_addr,",",END_ISR-ISR," last: ",(END_ISR-ISR)+interrupt_addr, " free to #5AFF: ",#5aff-((END_ISR-ISR)+interrupt_addr)
 DISPLAY "c #DB00 Шляпа, которую можно удалить после старта: ",/A,FMPE-START

;------------------------------
;TR-DOS basic builder

; -----------------------------------------------------------------------------
; ZX0 decoder by Einar Saukas
; "Standard" version (69 bytes only) - BACKWARDS VARIANT
; -----------------------------------------------------------------------------
; Parameters:
;   HL: last source address (compressed data)
;   DE: last destination address (decompressing)
; ----------------------------------------------------------------------------- 

        ORG 23872-5    ;23755
basic
	LINE
	db	rem
;;;; machine code example begin ;;;;
        db "Written by Himiks's ZxZ/PoS-WT. "
startbas	
;переключим ебаное ПЗУ 128, на обычное 48. Хвала Wlodec Black
;----------------
        DI 
        LD      SP,(#5C3D)
        POP     HL
        LD      HL,#1303
        PUSH    HL
        LD      HL,#1B76
        PUSH    HL
        RES     4,(IY+#01)
        LD      DE,#15BE
        LD      HL,(#5CF4)
        LD      BC,#000F
        ADD     HL,BC
        EX      DE,HL
        LD      C,#04
        LDIR 

        ld sp,#61a7
	ld hl,#0D10        ;pusher screen ;(d4-d1+255)/256
        call reader
        ld hl,#c000
        ld de,#4000
        ld bc,#1b00
        ldir
	ld hl,#1D13        ;pusher 3 ;(d4-d1+255)/256
        call reader
	ld hl,#3614        ;pusher 4 ;(d4-d1+255)/256
        call reader
	ld hl,#1916        ;pusher 6 ;(d4-d1+255)/256
        call reader
        ld a,#D8
        ld (huesos+2),a
	ld hl,#1417        ;pusher 7 ;(d4-d1+255)/256
        call reader
        ld a,#80
        ld (huesos+2),a
        ld a,#C0
        ld (huesos0+2),a
	ld hl,#1110        ;pusher 0 ;(d4-d1+255)/256
        call reader
        ld a,#17
        call page
        jp #DB00

reader  ld a,l
        call page
        ld b,h
huesos0 ld hl,#8000
        push hl
        ld de,(#5CF4)
        ld c,#05
        call #3d13
        pop hl
huesos  ld de,#c000
dezx0   
	include "inc/dzx0_standard.asm"

page
        ld bc,#7ffd
	out (c),a
        ret

;;;; machine code example end ;;;;;;
	LEND

	LINE
	db border
	NUM 0
	db ":", paper
	NUM 0
	db ":", ink
	NUM 0
	db ":", cls
	db ":", clear
	NUM 24999
	LEND

	LINE
	db	rand,usr 
	NUM	startbas
	LEND
basic_length = $-basic

run15        
        LD      BC,#7FFD
        LD      A,#17
        OUT     (C),A
        JP      START


			; build
			if (_ERRORS == 0 && _WARNINGS == 0)
			; filenames are defined in compile script
				;специально для работы TR-DOS в SNAPSHOTe
				;загрузим переменные TR-DOS
				org 23734       ;#5cb6
;				incbin "inc/tr-dos_sys.code"
				incbin "inc/trsys.c"

			labelslist LABELSLIST_FILENAME

			savesna SNA_FILENAME, run15

;			savebin BIN_FILENAME, #61a8,#FFFF-#61a8
                        page 0
                        savebin "build/pusher0.C", #8000,END_8000-#8000 ;резидентный код
                        page 3
                        savebin "build/pusher3.C", #C000,END_C3-#c000   ;плеера пакованные
                        page 4
                        savebin "build/pusher4.C", #c000,END_4C-#C000   ;плеера пакованные
                        page 6
                        savebin "build/pusher6.C", #c000,END_6C-#c000   ;таблицы + алгоритмы поиска
                        page 7
                        savebin "build/pusher7.C", #D800,#FFFF-#D800   ;сам пушер

   ; EMPTYTRD "work.trd" ;create empty TRD image
    PAGE 0 ;set 7 page to current slot
    SAVETRD "work.trd",|"PUSH_00.C",#8000,END_8000-#8000 ;- save 4000h begin from C000h of RAM to file to TRD image
    page 3
    SAVETRD "work.trd",|"PUSH_03.C",#C000,END_C3-#c000 ;- save 4000h begin from C000h of RAM to file to TRD image
    page 4
    SAVETRD "work.trd",|"PUSH_04.C",#c000,END_4C-#C000 ;- save 4000h begin from C000h of RAM to file to TRD image
    page 6
    SAVETRD "work.trd",|"PUSH_06.C",#c000,END_6C-#c000 ;- save 4000h begin from C000h of RAM to file to TRD image
    page 7
    SAVETRD "work.trd",|"PUSH_07.C",#D800,#FFFF-#D800 ;- save 4000h begin from C000h of RAM to file to TRD image
    page 0
    SAVETRD "work.trd",|"PUSHER65.B",basic,basic_length,10 ;- save 4000h begin from C000h of RAM to file to TRD image

    ;SAVETRD "test.trd","myfile2.C",$8000,$3000 ;- save 3000h begin from 8000h of RAM to file to TRD image
    ;SAVETRD "test.trd",|"myfile1.C",$B000,$400 ;- replace "myfile1.C" with new file
    ;SAVETRD "test.trd",&"myfile1.C",$9000,$734 ;- sector-append new data to "myfile1.C"

        endif
