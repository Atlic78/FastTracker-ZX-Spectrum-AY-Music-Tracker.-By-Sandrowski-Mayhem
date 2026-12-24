;zxz
;sample editor

SampleEditorInPageStores
					DISP PlaceForExchangePagesCodes
					display "Sample Editor In Bank, Bank #16=",SampleEditorInPageStores
		
SampleImageEditorWorkPlace
					display "Sample & Image Editors WorkPlace=", SampleImageEditorWorkPlace
					display "Sample Editor Length=",SMPEDEND-SampleEditorInPageStores


						call Beep
						XOR A
						LD (WINDSMPL+1), A
						LD (CurSamImgLists+1), A
SAVSC1					CALL Bank17
						call ScrFrom4000toDB00bank17
						CALL ScrStoreToC000bank17
						;;;;call Bank16													;проверить и самплах и имеджах
						LD A, 8
						LD (BankMask+1), A
SMPW1 					CALL Bank16
		CALL DrawWindow
		DW #40E0
		DW #58E0
		DW #F1E
		DW SampleImageColors;WindowColors
		LD HL, #0700
		LD (PositionXY+1), HL
		CALL PrintString
		DB "   SAMPLE:      NAME:       LEN: -----   ",0
		CALL SMPW5
			CALL RECLS
		XOR A
		LD (BankMask+1), A
			EI 
			HALT
WINCUR0
SMPW2
		CALL Bank16
		CALL CursorPosAndKeyScanerSampleImageLists
WINCURDU	LD HL, keys_SampleList
		CALL BankX
WINCUR4	JR C, SMPW4
		LD A, C;фиксим нулевой сампл которого нет 
		CP  #31;
		CALL SampsImgsColumEdtrFix
		JR C, SMPW2
		DEC A
		LD C, 0
		CP  #10
		JR C, SMPW3
		LD C, #10
		SUB C
WINCUR5
SMPW3
		LD (CurSamImgLists+1), A
		LD A, C
		LD (WINDSMPL+1), A
		JP  SelectSampleByEnterSampleList
WINCUR2
SMPW4
		PUSH DE
		LD HL,  CurSamImgLists+1
		LD BC, WINCUR0
		RET

RenameSampleSampleList
		PUSH BC
		call Beep
		LD A, (HL)
		ADD A, 8
		LD (PositionXY+2), A
		LD A, #21
		LD (PositionXY+1), A
WSCU1	LD A, (SMPW5+1)
		ADD A, (HL)
		LD L, A
WSCU2	LD H, 0
			call HLx16
			; ADD HL, HL
			; ADD HL, HL
			; ADD HL, HL
			; ADD HL, HL
		LD BC, SamplesNamePlace						;#C000									;ИСПРАВИТЬ !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
		ADD HL, BC
		CALL Bank16
		LD C, #10
		JP  Input

CursorUpSampleList
		PUSH BC
	call Beep
		LD A, (HL)
		OR  A
WSCU4	JR Z, SMPW11
		DEC (HL)
WSCU5	RET


WSCU6
SMPW11  LD HL,  SMPW5+1
		LD A, (HL)
		OR  A
		RET Z
		PUSH HL
		CALL StoreLinesFromScrToBank14_C900_up2down
		POP HL
		PUSH HL
		LD A, (HL)
WSCU7	DEC A
		CALL SMPW8
		CALL Bank17
		LD DE, #F803
WSCU8	CALL PrintInfoOfSamplesImagesCatalogue
		CALL RestoreLineFromF900upstring
	;call DrawVerticalLinesLists 	; рисуем линии имаджей и самплов в каталоге листе
		CALL RePrintRemainig15StringsOfPattern_up2down
		POP HL
		DEC (HL)
		RET


CursorDownSampleList
		PUSH BC
	call Beep
		LD A, (HL)
WSCU10	CP  #F
		JR Z, SMPW12
		INC (HL)
		RET
SMPW12	LD HL,  SMPW5+1
		LD A, (HL)
		CP  #10
		RET Z

SMPLSCROLDN
		PUSH HL
		CALL StoreLinesFromScrToBank14_C900_down2up;SCRUPX
		POP HL
		PUSH HL
		LD A, (HL)
		ADD A, #10
		CALL SMPW8
WSCU12	CALL Bank17
WSCU13	LD DE, #F803													; проверить
		CALL PrintInfoOfSamplesImagesCatalogue
		CALL RestoreLineFromF900downstring
		CALL RePrintRemainig15StringsOfPattern_down2up;SCSMUP
		POP HL
		INC (HL)
		RET
		
CursorPageDownSampleList
		PUSH BC
	call Beep
		LD A, (SMPW5+1)
		CP  #10
		RET NC
		LD A, #10
		LD (SMPW5+1), A
		JP  SMPW5

CursorPageUpSampleList
		PUSH BC
	call Beep
		LD A, (SMPW5+1)
		OR  A
		RET Z
		SUB #10
		JR NC, SMPW17
		XOR A
SMPW17
WSCU24
		LD (SMPW5+1), A
		JP  SMPW5

WINDSMPL
SMPW5
		LD BC, #1000		;
		LD DE, #4803;+2		;ЛИСТ
SMPW6
WSL1
		PUSH BC
		PUSH DE
		LD A, C
		CALL SMPW8
WSL2
SMPW7
		CALL PrintInfoOfSamplesImagesCatalogue			; проверить в каталоге вместо ----- сделать Т-N-Е например или Длину в байтах .... да! именно длину в байтах! (хотя нахуя оно?)
		POP DE
		CALL DeScr
		POP BC
		INC C
		DJNZ	SMPW6
		RET
WINSMPL
SMPW8
		LD HL, BufferAsciiDigs_2bytes
		PUSH DE
		PUSH AF
WS1		LD E, A
		INC A
WS2		CALL regAtoAsciiCBA
		LD (HL), C
		INC HL
		LD (HL), B
		INC HL
		LD (HL), #20
		INC HL
		LD (HL), #28	;(
		INC HL
		LD A, E
		CP  9
		JR C, SMPW9
		ADD A, 7
SMPW9
WS3
		ADD A, #31		;1
		LD (HL), A
		INC HL
		LD (HL), #29	;)
		INC HL
		LD (HL), #20
		INC HL
		EX  DE, HL
		LD H, 0
			call HLx16
			; ADD HL, HL
			; ADD HL, HL
			; ADD HL, HL
			; ADD HL, HL
		LD BC, SamplesNamePlace
		ADD HL, BC
		CALL Bank16
		LD BC, #10
		LDIR 
		POP AF
		PUSH AF
		CALL GetSamplesLoops
		LD A, (HL)
		EX  DE, HL
		CALL regAtoAsciiCBA
		LD (HL), #20		;space
		INC HL
		LD (HL), #28		;(
		INC HL
		LD (HL), C
		INC HL
		LD (HL), B
		INC HL
		LD (HL), #29		;)
		INC HL
		LD (HL), #20
		INC HL
		POP AF
		PUSH HL
		LD C, A
		CALL GetSamplesLoops
		LD DE, txt_procherkisample
		LD A, (HL)
		OR  A
		JR NZ, SMPW10
		LD A, C
		ADD A, A
		LD HL, SamplesAdressesTable
			call _A_num_toHL
			;CALL AaddHL	;оптимизируй
			;CALL _HL_toHL
		XOR A
WS4		LD DE, txt_procherkisample
		OR  (HL)
		JR NZ, SMPW10
		INC HL
		OR  (HL)
		JR NZ, SMPW10
		INC HL
WS5		OR  (HL)
		JR NZ, SMPW10
		INC HL
		OR  (HL)
		JR NZ, SMPW10
		INC HL
		OR  (HL)
		JR NZ, SMPW10
		LD DE, txt_EMPTYsample
WS6
SMPW10  EX  DE, HL
		POP DE
		LD BC, 5
		LDIR 
		POP DE
		RET


; txt_EMPTYsample			DB "EMPTY"							;проверить и переместить
; txt_procherkisample		DB "-----"


SelectSampleByEnterSampleList
	call Beep
		CALL ScrStoreToC000bank17
		LD A, 8
		LD (BankMask+1), A
		EI 
		HALT 
		CALL Bank16
		LD HL,  SMPW5+1
		LD A, (CurSamImgLists+1)
		ADD A, (HL)
		LD (SampleNumberForEditing), A
		CALL DrawWindow
		DW #40E0
		DW #58E0
		DW #0F1E
		DW SampleImageColors
		LD HL, #0700
		LD (PositionXY+1), HL
SMPW18	CALL PrintString
		DB "     VOLUME       NOISE       TONE   ENV",0
													CALL RECLS
		LD HL, 0
		LD (SampleEditorCursorsAndBright+1), HL
		XOR A
		LD (SMPW79+1), A
		LD HL, #0700;0716
		LD (PositionXY+1), HL
		LD A, (SampleNumberForEditing)
		PUSH AF
		LD A,"("
		RST #10
		POP AF
		CP 9
		JR C,SMMPRT2
		ADD A,7
SMMPRT2 ADD A,#31
		RST #10
		LD A,")"
		RST #10
				CALL GetSampleAddrForEditing
SMPLWC1			CALL SampleSectionDraw___
				CALL GetSamplesLoopsFromRegA
				XOR A
				LD (BankMask+1), A
TESTEI			EI
				HALT 
SMC7			CALL Bank16
				CALL	EDITSMPL
BACKSMPLED		CALL ScrStoreToC000bank17
				LD A, 8
				LD (BankMask+1), A
				CALL Bank17
				call ScrFromDB00to4000bank17
				JP  SMPW1 



;курсор клавиши
CursorPosAndKeyScanerSampleEditor				; проверить это делается вызовом... можно без вызова? можно но зачем?
			CALL SampleEditorCursorsAndBright
			CALL KeyScaner
			PUSH AF
			CALL SampleEditorCursorsAndBright
			POP AF
			RET

EDITSMPL		CALL CursorPosAndKeyScanerSampleEditor		; djn c.lf gthtvtcnbnm
				LD HL, keys_SampleEditor
				CALL BankX
				JR NC, EDITSMPL
				LD HL,  SampleEditorCursorsAndBright+1
				PUSH DE
				LD DE, EDITSMPL
				LD BC, SI1SECB
				CALL Bank16							; call ret
				RET

GetSampleAddrForEditing
				LD A, (SampleNumberForEditing)
				ADD A, A
				LD HL, SamplesAdressesTable
					call _A_num_toHL
					;CALL AaddHL	;оптимизируй
					;CALL _HL_toHL
				LD (SampleAddr+1), HL
				RET





PlayToneC4sampleEditor		;play note w/o envbit				сюда бы пианину подключить
			PUSH DE
			XOR A			; LD A,0
			JR CalculateNoteSampleEditor

PlayToneD4sampleEditor
			PUSH DE
			LD A,4			;D-4 сдвиг
			JR CalculateNoteSampleEditor

PlayToneE4sampleEditor
			PUSH DE
			LD A,8			;E-4 сдвиг

CalculateNoteSampleEditor
			LD HL,NoteC_4
			CALL AaddHL
			LD (STRHLPL+1),HL
			LD A,#18
			LD (ENVBIT),A
			CALL SMPPL1
			LD A,#28
			LD (ENVBIT),A
			RET


; PlayMaskedSampleSampleEditorSS
		; ld a,#c				;волна С (или 8)
		; ld (SMPENVW+1),a
		;здесь надо прочекать CS при нажатом ENTER и выдавать другую огибу

PlayMaskedSampleSampleEditor
		PUSH DE
SMPPL1  XOR A
		LD (SMPW27+1), A
		LD (SMPW37+1), A
		LD (SMPW34+1), A
		LD HL, 0
		LD (SMPW41+1), HL
STRHLPL LD HL, (NoteC_4)   ; PLAY NOTE FROM TABLE
		LD (SMPW39+1), HL
				call HLx16
				; ADD HL, HL
				; ADD HL, HL
				; ADD HL, HL
				; ADD HL, HL
		LD L, H
		LD H, 0
		LD (SMPW41+1), HL
		CALL GetSamplesLoopsFromRegA		   ;loop
		INC HL
		LD A, (HL)
		INC HL
		LD (SMPW29+1), A
		LD A, (HL)
		LD (SMPW28+1), A
SMPENVW	LD A, #E		 					;#E ;envelope wave
		LD (AyR13_EnvelopeShape), A

SMPW26	EI
		HALT 
		;;;CALL SMPW27
		; XOR A		   ;LONG SAMPLE PLAY
		; IN  A, (#FE)
		; CPL
		; AND #1F
		call anykey
		JP Z, PlayerShutUper				;пофикшен косяк с инитом сэмпла при редактировании (с нулевой версии)
		call SMPW27
		JR SMPW26

SMPW27	LD A, 0		;SAMPLE InitPlayer					RLS
		LD L, A
SMPW28	CP  0
		JR NZ, SMPW30
SMPW29	LD A, 0
		JR SMPW31

SMPW30	INC A
SMPW31	LD (SMPW27+1), A
		CALL Bank16
			LD A, L			; внимание!
			LD H, 0
			ADD HL, HL
			ADD HL, HL
			CALL AaddHL
		LD DE, (SampleAddr+1)
		ADD HL, DE
		PUSH HL
		POP IX
		LD HL,  SMPW34+1
		BIT 5, (IX+3)
		JR Z, SMPW33
		BIT 4, (IX+3)
		LD A, (HL)
		JR NZ, SMPW32
		CP  #F
		JR Z, SMPW33
		INC (HL)
		JR SMPW33
SMPW32
SEP9
		CP  #F1
		JR Z, SMPW33
		DEC (HL)
SEP10
SMPW33
		LD A, (IX+3)
		AND #F
SEP11
SMPW34
		ADD A, 0
		CP  #10
		JR C, SMPW35
		BIT 7, (HL)
		LD A, #F
		JR Z, SMPW35
		XOR A
SEP12
SMPW35
		BIT 6, (IX+3)
ENVBIT  JR Z, SMPW36   ;env bit
		OR  #10
SEP13
SMPW36
		LD (AyR9_ChannelBvolume),A

SEP14
SMPW37
		LD A, 0
SEP15
		ADD A, (IX+0)
SEP16
		BIT 7, (IX+0)
		JR Z, SMPW38
SEP17
		LD (SMPW37+1), A		;noisesld
SEP18
SMPW38
		LD (AyR6_NoisePitch),  A
SEP19
SMPW39
		LD HL, 0
		LD E, (IX+1)
		LD D, (IX+2)
		OR  A
		SBC HL, DE
		BIT 7, (IX+2)
		JR Z, SMPW40

		LD (SMPW39+1), HL   ;TONE SLD
SMPW40
SEP20
		LD (AyR2_ChannelBfinePitch),  HL

SEP21
SMPW41
		LD HL, 0
SEP22
		LD A, (IX+4)
		BIT 7, A
		LD D, 0
		JR Z, SMPW42
		LD D, #FF		   ;ENV SIGN
SEP23
SMPW42
		LD E, A
		AND A
		SBC HL, DE
		BIT 7, (IX+3)
		JR Z, SMPW43

		LD (SMPW41+1), HL   ;ENV SLD
SEP24
SMPW43
		LD (AyR11_EnvelopeFine), HL
		LD A,%00101101
		BIT 6, (IX+0)
		JR Z, SMPW44
		;OR #08	;%00001000
		OR #10	;%00010000
SEP25
SMPW44
		BIT 6, (IX+2)
		JR Z, SMPW45
;OR 1
		OR 2

SEP26
SMPW45
		LD (AyR7_Mixer),  A
		CALL PlayerOuter
		JP  Bank10
		
		



ToneTableSwapSampleEditor
		PUSH DE
		call CallToneTableSwaperPrintToneTables
		ret												;call ret


SetLoopEndSampleEditor
		PUSH DE
	call Beep
		CALL GetSamplesLoopsFromRegA
		INC HL
		INC HL
		LD A, (SampleEditorCursorsAndBright+2)
		LD C, A
		LD A, (SMPW79+1)
		ADD A, C
		CP  (HL)
		RET Z
		DEC HL
		CP  (HL)
		RET C
		INC HL
		LD (HL), A
		JP  SampleSectionDraw___

SetLoopBeginSampleEditor
		PUSH DE
	call Beep
		CALL GetSamplesLoopsFromRegA
		INC HL
		LD A, (SampleEditorCursorsAndBright+2)
		LD C, A
		LD A, (SMPW79+1)
		ADD A, C
		CP  (HL)
		RET Z
		INC HL
		CP  (HL)
		JR Z, SMPW49
		RET NC
SMPW49
		DEC HL
		LD (HL), A
		JP  SampleSectionDraw___

CursorLeftSampleEditor
		PUSH DE
		LD A, (HL)
		DEC A
SMPW73	AND 3
		LD (HL), A
		call Beep
		RET

CursorRightSampleEditor
		PUSH DE
		LD A, (HL)
		INC A
		JR SMPW73

CursorUpSampleEditor
		PUSH DE
		call Beep
		INC HL
		DEC (HL)
		RET P
		INC (HL)
		LD HL,  SMPW79+1
		LD A, (HL)
		OR  A
		RET Z
		DEC A
		LD (HL), A
		PUSH AF
		CALL StoreLinesFromScrToBank14_C900_up2down;SCRDNX
		POP AF
		CALL PutDataAndMasksOfSampleToBuffer
		CALL Bank17
		LD DE, #F800
		CALL PrintSectionOfSample
		CALL RestoreLineFromF900upstring
		JP  RePrintRemainig15StringsOfPattern_up2down;SCSMDN

CursorDownSampleEditor
		PUSH DE
		call Beep
		INC HL
		LD A, (SMPW79+1)
		LD B, A
		PUSH HL
		CALL GetSamplesLoopsFromRegA
		LD A, (HL)
		POP HL
		SUB B
		CP  (HL)
		RET Z
		INC (HL)
		LD A, (HL)
		CP  #10
		RET NZ
		PUSH HL
		CALL StoreLinesFromScrToBank14_C900_down2up;SCRUPX
		POP HL
		PUSH HL
		LD A, (SMPW79+1)
		ADD A, (HL)
		CALL PutDataAndMasksOfSampleToBuffer
		CALL Bank17
		LD DE, #F800
		CALL PrintSectionOfSample
		CALL RestoreLineFromF900downstring
		CALL RePrintRemainig15StringsOfPattern_down2up;SCSMUP
		POP HL
		DEC (HL)
		LD HL,  SMPW79+1
		INC (HL)
		RET


	;display "CopySamplePartInBuffer....................................",CopySamplePartInBuffer
CopySamplePartInBuffer
				PUSH DE
				push bc
				call Beep
				call SampEdGetPosOfCursor
				ld (CopSamFrom+1),hl
				call CpPaSam
				ld (CopSamLen+1),hl
				XOR A								;очистим буфер
				ld	hl,BufferForSamplePart
				ld	de,BufferForSamplePart+1
				ld	bc,#18F
				ld	(hl),a
				ldir
CopSamFrom		ld hl,#0000					;отправляем в буфер 
				LD DE,BufferForSamplePart	;куда копировать
CopSamLen		ld bc,#0000
Jldirjp			LDIR 
				JP SampleSectionDraw___		

PasteSamplePartFromBuffer
				PUSH DE
				push bc
				call Beep
				call SampEdGetPosOfCursor
				ld (PasSamTo+1),hl		
				call CpPaSam
				ld (PasSamLen+1),hl
				ld hl,BufferForSamplePart			;из буфера
PasSamTo		LD DE,#0000							;куда копировать
PasSamLen		ld bc,#0000
				jr Jldirjp

CpPaSam			sbc hl,bc
				ld de,#190
				exd
				sbc hl,de
				ret

	display "AddSegmentOfSampleSampleEditor =========== ", AddSegmentOfSampleSampleEditor
AddSegmentOfSampleSampleEditor
		PUSH DE
		PUSH HL
			call Beep
		CALL GetSamplesLoopsFromRegA
		LD A, (HL)
		CP  #4F
		POP HL
		RET Z
		CALL Bank16
		CALL SMW110						;в Ц позиция курсора в сампле
			LD C, A
			LD B, 0
			LD L, C							; оптимизируй
			LD H, B
			ADD HL, HL
			ADD HL, HL
			ADD HL, BC
			LD C, L
			LD B, H
			LD HL, (SampleAddr+1)						;адрес начала сэмпла
		LD DE, #18F									;длина
		ADD HL, DE
		LD E, L
		LD D, H
		DEC HL										;данные сэмпла
		DEC HL
		DEC HL
		DEC HL
		DEC HL
		LDDR 										;
		CALL GetSamplesLoopsFromRegA				;луп
		INC (HL)									;здесь
		JP  SampleSectionDraw___

CutSegmentOfSampleSampleEditor
		PUSH DE
		call Beep
		CALL GetSamplesLoopsFromRegA
		LD A, (HL)
		OR  A
		RET Z
		PUSH HL
		CALL SMW110
		OR  A
		JR Z, SMPW46
		LD B, C
		PUSH BC
		LD C, A
		LD B, 0
		LD L, C
		LD H, B
		ADD HL, HL
		ADD HL, HL
		ADD HL, BC
		LD C, L
		LD B, H
		LD HL, (SampleAddr+1)
		POP AF

			call h0la_hl2AaddHL
			; LD L, A	; оптимизируй
			; LD H, 0
			; ADD HL, HL
			; ADD HL, HL
			; CALL AaddHL
SMCUTL1	LD DE, (SampleAddr+1)
		ADD HL, DE
		LD D, H
		LD E, L
		INC HL
		INC HL
		INC HL
		INC HL
		INC HL
		LDIR 
SMPW46	POP HL
		LD A, (HL)
		LD C, A
		DEC A
		INC HL
		CP  (HL)
		JR NC, SMPW47
		DEC (HL)
SMPW47	INC HL
		CP  (HL)
		JR NC, SMPW48
		DEC (HL)
SMPW48	DEC HL
		DEC HL
		LD (HL), A
		LD HL,  SampleEditorCursorsAndBright+2
		LD A, (SMPW79+1)
		ADD A, (HL)
		CP  C
		JP  C, SampleSectionDraw___
		DEC (HL)
		JP  P, SampleSectionDraw___
		INC (HL)
		LD A, (SMPW79+1)
		DEC A
		LD (SMPW79+1), A
		JP  SampleSectionDraw___

FastDecreaseValueSampleEditor
		PUSH DE
		PUSH BC
		call Beep
		CALL SampEdGetPosOfCursor
		JP  Z, SMPW70
		DEC A
		JR NZ, SMPW55
		LD B, 2										;8 noise
SMPW54	PUSH BC
		CALL SMPW72
		POP BC
		DJNZ	SMPW54
		RET
SMPW55	DEC A
		JR NZ, SMPW56
		LD E, (IX+1)
		LD A, (IX+2)
		AND #C0
		LD C, A
		LD A, (IX+2)
		CALL PosNeg
		LD D, A
		LD HL, #ffe0		;;;;;;;;;;;#FF80								;tone
		ADD HL, DE
		JP  SMPW67
SMPW56	LD A, (IX+4)
		SUB 4						;#10											;env
		LD (IX+4),  A
		RET

FastIncreaseValueSampleEditor
		PUSH DE
		PUSH BC
		call Beep
		CALL SampEdGetPosOfCursor
		JP  Z, SMPW68
		DEC A
		JR NZ, SMPW58
		LD B, 2										;8 noise
SMPW57	PUSH BC
		CALL SMPW71
		POP BC
		DJNZ	SMPW57
		RET
SMPW58	DEC A
		JR NZ, SMPW59
		LD E, (IX+1)
		LD A, (IX+2)
		AND #C0
		LD C, A
		LD A, (IX+2)
		CALL PosNeg
		LD D, A
		LD HL, #20					;	#80									;tone
		ADD HL, DE
		JP  SMPW67
SMPW59	LD A, (IX+4)
		ADD A, 4							;	#10									;env
		LD (IX+4),  A
		RET



DecreaseValueSampleEditor
	;display "DecreaseValueSampleEditor",DecreaseValueSampleEditor
		PUSH DE
		PUSH BC
		call Beep
		CALL SampEdGetPosOfCursor
		JR Z, SMPW70
		DEC A
		JR Z, SMPW72
		DEC A
		JR Z, SMPW65
		DEC (IX+4)
		RET
SMPW65	LD L, (IX+1)
		LD A, (IX+2)
		AND #C0
		LD C, A
		LD A, (IX+2)
		CALL PosNeg
		LD H, A
		DEC HL
		JR SMPW67

IncreaseValueSampleEditor
		PUSH DE
		PUSH BC
		call Beep
		CALL SampEdGetPosOfCursor
		JR Z, SMPW68
		DEC A
		JR Z, SMPW71
		DEC A
		JR Z, SMPW66
		INC (IX+4)
		RET
SMPW66	LD L, (IX+1)
		LD A, (IX+2)
		AND #C0
		LD C, A
		LD A, (IX+2)
		CALL PosNeg
		LD H, A
		INC HL
SMPW67	LD A, H
		AND #1F
		OR  C
		LD H, A
		LD (IX+1),  L
		LD (IX+2),  H
		RET
SMPW68	LD A, (IX+3)
		LD C, A
		AND #F
		INC A
SMPW69	AND #F
		LD B, A
		LD A, C
		AND #F0
		OR  B
SMLINEDEC	LD (IX+3),  A
		RET
SMPW70	LD A, (IX+3)
		LD C, A
		AND #F
		DEC A
		JR SMPW69
SMPW71	LD A, (IX+0)
		LD C, A
		AND #C0
		LD B, A
		LD A, C
		AND #1F
		INC A
		AND #1F
		OR  B
		LD (IX+0),  A
		RET
SMPW72	LD A, (IX+0)
		LD C, A
		AND #C0
		LD B, A
		LD A, C
		AND #1F
		DEC A
		AND #1F
		OR  B
		LD (IX+0),  A
		RET

SetSliderSampleEditor
					PUSH DE
					PUSH BC
						call Beep
					CALL SampEdGetPosOfCursor
					RET Z
					DEC A
					LD C, #80
					JR Z, SampEdXorGlider
					INC HL
					INC HL
					DEC A
					JR Z, SampEdXorGlider
					INC HL
SampEdXorGlider		LD A, (HL)
					XOR C
					LD (HL), A
					RET

SetMaskSampleEditor
					PUSH DE
					PUSH BC
						call Beep
					CALL SampEdGetPosOfCursor
					RET Z
					DEC A
					LD C, #40
					JR Z, SampEdXorGlider
					INC HL
					INC HL
					DEC A
					JR Z, SampEdXorGlider
					INC HL
					JR SampEdXorGlider

SetSignOfValueSampleEditor
					PUSH DE
					PUSH BC
						call Beep
					CALL SampEdGetPosOfCursor
					OR  A
SMPMP2				JR Z, SMPW61
					DEC A
					JR Z, SMPW64
					DEC A
					JR Z, SMPW60
					LD A, (IX+4)
					NEG
					LD (IX+4),  A
					RET
SMPW60				LD E, (IX+1)
					LD A, (IX+2)
					AND #C0
					LD C, A
					LD A, (IX+2)
					CALL PosNeg
					LD D, A
					LD HL, 0
					OR  A
					SBC HL, DE
					jp SMPW67
SMPW61				LD A, (IX+3)
					BIT 5, A
					JR NZ, SMPW62
					SET 5, A
					RES 4, A
					LD (IX+3),  A
					RET
SMPW62				BIT 4, A
					JR NZ, SMPW63
					SET 4, A
					LD (IX+3),  A
					RET
SMPW63				AND #CF
					LD (IX+3),  A
					RET
SMPW64				LD A, (HL)
					AND #C0
					LD C, A
					LD A, (HL)
					CALL PosNeg
					NEG
					AND #1F
					OR  C
					LD (HL), A
					RET

ClearValuesSampleEditor	PUSH DE
						PUSH BC
						call Beep
						CALL SampEdGetPosOfCursor
						JR Z, SampEdClearVolume
						DEC A
						JR Z, SampEdClearNoise
						DEC A
						JR Z, SampEdClearTone
SampEdClearEnv			RES 6, (IX+3)
						RES 7, (IX+3)
						LD (IX+4), 0
						RET
SampEdClearVolume		LD A, (IX+3)
						AND #C0
						LD (IX+3), A
						RET
SampEdClearNoise		LD (IX+0), 0
						RET
SampEdClearTone			LD (IX+1), 0
						LD (IX+2), 0
						RET

;позиция курсора в редакторе сэмплов
SampleEditorCursorsAndBright
		LD HL, 0							;счетчик курсора при редактировании сэмпла left right
		PUSH HL
		call SetBrightCursor
		POP HL
		LD A, H
		ADD A, 8
		LD D, A
		LD A, L
		ADD A, A
		ADD A, L
		LD HL, SMW111
		JP  Cursoradrcal61xxAaddhl

SMW110	LD A, (SampleEditorCursorsAndBright+2)
		LD C, A
		LD A, (SMPW79+1)
		ADD A, C
		LD C, A
		LD A, #4F
		SUB C
		RET
												;позиция              длина
;SMW111	db	%00111110,%11110000,%00001000,		%10001100,%11110000,%00011000,		%10101100,%00000000,%00101000,			%11011000,%11111110,%00011000 - not fixed!
;				vol3E	volF0		8				noise 8C  noise F0		18			toneAC  	tone00	nothing28			env	D8		envFE       18
;                                                                       len
SMW111	db	%00111110,%11110000,%00001000,		#8e,#f0,#18,		%10101100,%00000000,%00101000,			%11011000,%11111110,%00011000
;				vol		vol						noise		noise							tone	tone	nothing			env			env


;--------------------------

;выход здесь
SI1SECB LD HL,  SampleEditorCursorsAndBright+2
		LD A, (HL)
		PUSH AF
		ADD A, 8
		LD B, A
		LD C, 0
		CALL CoordToScr
		EX  DE, HL
		LD A, (SMPW79+1)
		POP BC
		ADD A, B
		CALL PutDataAndMasksOfSampleToBuffer
		JP  PrintSectionOfSample

	display "SampEdGetPosOfCursor----------------------",SampEdGetPosOfCursor
SampEdGetPosOfCursor
		LD A, (HL)
		PUSH AF
		INC HL
		LD A, (SMPW79+1)
		ADD A, (HL)
	
			call h0la_hl2AaddHL	
			; LD L, A			; оптимизируй
			; LD H, 0
			; ADD HL, HL
			; ADD HL, HL
			; CALL AaddHL
		LD BC, (SampleAddr+1)
		ADD HL, BC
		PUSH HL
		POP IX
		POP AF
		OR  A
		RET

SampleSectionDraw___
		CALL GetSamplesLoopsFromRegA
		LD A, (HL)
		INC A
		LD (SMPW81+1), A
SMPW79	LD BC, #1000
		LD DE, #4800
SMPW80	PUSH BC
		PUSH DE
		LD A, C
SMPW81	CP  0
		JR NC, SMPW84
		CALL PutDataAndMasksOfSampleToBuffer
		CALL PrintSectionOfSample
SMPW82	POP DE
SMPW83	CALL DeScr
		POP BC
		INC C
		DJNZ	SMPW80
		RET



SMPW84	LD B, 7						;проверить - эта хрень рисует вертикальные линии в разметке сэмплов и удаляет стринги паттернов заодно
SMPW85		PUSH BC					;в имедже едиторе есть такой же кусок 	(вроде нет его там)				линии
				LD HL, SMPW88
					PUSH DE
						CALL Ldi32
					POP DE
				INC D
			POP BC
		DJNZ	SMPW85
		
		LD A, D
		CP  #57
		JR NZ, SMPW86
		LD A, E
		CP  #E0
		JR Z, SMPW87
SMPW86	LD HL, SMPW88
		CALL Ldi32
		JR SMPW82
SMPW87	EX  DE, HL
		;CALL SMPW89
		JR SMPW82

SMPW88  DW 0;;;;;;;#80					;это координаты линий;;; рисует нижнюю линию заодно зануляя сегменты сэмпла
		DW 0;#0808
		DW 0;0
		DW 0;#0200
		DW 0;#0800
		DW 0;0
		DW 0;0
		DW 0;0
		DW 0;0
		DW 0;0
		DW 0;#0800
		DW 0;0
		DW 0;0
		DW 0;#08000
		DW 0;0
		DW 0;;;;;;;#0100

PutDataAndMasksOfSampleToBuffer
		LD HL, BufferAsciiDigs_2bytes	;000<.0 .[+00^[+0000^[+000^0) 	= пустая секция сэмпла выглядит так
		PUSH DE
		LD E, A
		CALL CurrentStringNumberToAscii
		CALL Bank16
		LD A, E
		PUSH HL
		PUSH AF
			call h0la_hl2AaddHL
			; LD H, 0			; оптимизируй
			; LD L, A
			; ADD HL, HL
			; ADD HL, HL
			; CALL AaddHL
SampleAddr	LD DE, 0
		ADD HL, DE
		PUSH HL
		POP IX
		CALL GetSamplesLoopsFromRegA
		INC HL
		POP AF
		CP  (HL)
		JR Z, SMPW93
		INC HL
		CP  (HL)
		JR NZ, SMPW94
		LD A, #5C						;\ 
		JR SMPW95
SMPW93	INC HL
		CP  (HL)
		LD A, #3C						;<
		JR Z, SMPW95
		LD A, #2F						;/
		JR SMPW95
SMPW94	LD A, #20
SMPW95	POP HL
		LD (HL), A
		INC HL
		LD A, (IX+3)
		AND #F
		LD (HL), A
		INC HL
		CP  #A
		JR C, SMPW96
		ADD A, 7
SMPW96	ADD A, #30
		LD (HL), A
		INC HL
		BIT 5, (IX+3)
		LD C, #20						;space
		JR Z, SMPW97
		LD C, #2B						;+
		BIT 4, (IX+3)
		JR Z, SMPW97
		LD C, #2D						;-
SMPW97	LD (HL), C
		INC HL
		LD A, (IX+0)
		CALL PosNeg
		CALL SignPositiveNegativeInAreg
		LD A, (IX+0)
SMPW98	AND #1F
		BIT 4, A
		JP  Z, SMPW99
		ADD A, #20
		AND #1F
SMPW99	LD (HL), A
		INC HL
		BIT 6, (IX+0)
		LD B, #5b;#5D						;[ 			;mask	noise
		JR Z, SMW100
		LD B, #20;#5B						;]	fixed
SMW100	LD (HL), B
		INC HL
		LD (HL), C
		INC HL
		LD A, (IX+0)
		CALL PosNeg
		CALL SignPositiveNegativeInAreg
		CALL regAtoAsciiCBA
		LD (HL), C
		INC HL
		LD (HL), B
		INC HL
		BIT 7, (IX+0)
		LD B, #20;#5E					;^
		JR Z, SMW101
		LD B, #5d;#60					;'
SMW101	LD (HL), B
		INC HL
		BIT 6, (IX+2)
		LD A, #5b;#5D					;[		;mask tone
		JR Z, SMW102
		LD A, #20;#5B					;]	fixed
SMW102	LD (HL), A
		INC HL
		LD C, (IX+1)
		LD B, (IX+2)
		BIT 4, B
		LD A, #2B					;+
		JR Z, SMW103
		PUSH HL
		LD A, B
		CALL PosNeg
		LD B, A
		LD HL, 0
		OR  A
		SBC HL, BC
		LD C, L
		LD B, H
		POP HL
		LD A, #2D					;-
SMW103	LD (HL), A
		INC HL
		LD A, B
		AND #1F
		LD B, A
		CALL Decimal4096max
		BIT 7, (IX+2)
		LD C, #20;#5E					;^
		JR Z, SMW105
		LD C, #5d;#60					;'
SMW105	LD (HL), C
		INC HL
		BIT 6, (IX+3)
		LD C, #20;#5B					;[		;mask env
		JR Z, SMW106
SMW104	LD C, #5b;#5D					;]
SMW106	LD (HL), C
		INC HL
		LD A, (IX+4)
		CALL DecimalSignedInABCregs
		BIT 7, (IX+3)
		LD C, #20;#5E					;^
		JR Z, SMW107
		LD C, #5d;#60					;'
SMW107	LD (HL), C
		CALL Bank10
		POP DE
		RET

h0la_hl2AaddHL
			LD H, 0			; оптимизируй
			LD L, A
			ADD HL, HL
			ADD HL, HL
			jp AaddHL



	;display "CopySampleToBufferSampleList============================",CopySampleToBufferSampleList
CopySampleToBufferSampleList
		PUSH BC
		call Beep
		LD HL,SMPW5+1	   ;SMPW79+1; SMI9+1
		CALL IMASMPLLST
		PUSH AF
		ADD A,A
		LD HL, SamplesAdressesTable	;sample addr tbl
			call _A_num_toHL
			;CALL AaddHL	;оптимизируй
			;CALL _HL_toHL
		LD DE,BufferForSample
		LD BC,#0190
		LDIR 
		POP AF
		CALL GetSamplesLoops
		LDI
		LDI
		LDI
		LD BC, SamplesNamePlace						;#C000  ;samples names										;ИСПРАВИТЬ !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
		CALL NAMECALS
		LD BC,#10
		LDIR 
		ret;JP BorderFlash

PasteSampleFromBufferSampleList
		PUSH BC
		call Beep
		LD HL,SMPW5+1;  SMPW79+1
		CALL IMASMPLLST
		PUSH AF
		ADD A, A
		LD HL, SamplesAdressesTable
			call _A_num_toHL
			;CALL AaddHL	;оптимизируй
			;CALL _HL_toHL
		EX DE,HL
		LD HL,BufferForSample
		LD BC,#0190
		LDIR 
		EXD 
		POP AF
		CALL GetSamplesLoops
		EXD 
		LDI
		LDI
		LDI
		LD BC, SamplesNamePlace						;#C000   ;NAME SPAMLES											;;ИСПРАВИТЬ !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
		CALL NAMECALS
		LD DE,BufferForSampleName
		EXD 
		LD BC,#10
		LDIR 
		;CALL  BorderFlash
		POP BC
		JP  BACKSMPLED

txt_EMPTYsample			DB "EMPTY"							;проверить и переместить
txt_procherkisample		DB "-----"


	ENT 
SMPEDEND
