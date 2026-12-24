ImageEditorInPageStores
	DISP PlaceForExchangePagesCodes
		display "Image Editor, Bank #14 = ",ImageEditorInPageStores;IMGEDBEG
		display "Image Editor Lenght = ",IMGEDEND-ImageEditorInPageStores;IMGEDBEG


			;JP IMSCRSTOR
IMSCRSTOR	call Beep
			XOR A
			LD (PrintImagesImageListWindow+1), A
			LD (CurSamImgLists+1), A

				CALL Bank17	
				call ScrFrom4000toDB00bank17
				CALL ScrStoreToC000bank17
				;;;;	CALL Bank14		; проверить дубль?
				LD A, 8				;%00001000
				LD (BankMask+1), A
IMWII			CALL Bank14

		CALL DrawWindow ;draw main image window
		DW #40E0
		DW #58E0
		DW #F1E
		DW SampleImageColors




			LD HL, #700; 30
			LD (PositionXY+1), HL
			CALL PrintString
			DB "    IMAGE:      NAME:       LEN: -----   ",0
			CALL PrintImagesImageListWindow
				CALL RECLS
			XOR A
			LD (BankMask+1), A
			EI 
			HALT 
IMV1		CALL Bank14
			CALL CursorPosAndKeyScanerSampleImageLists
			LD HL, keys_ImageList
			CALL BankX
			JR C, IMV3
						LD A, C; фиксим нулевой имадж (которого нет)
						CP  #31;
						CALL SampsImgsColumEdtrFix
			JR C, IMV1
			DEC A
			LD C, 0
			CP  #10
			JR C, IMV2
			LD C, #10
			SUB C
IMV2		LD (CurSamImgLists+1), A
			LD A, C
			LD (PrintImagesImageListWindow+1), A
			JP  SelectImageByEnterImageList

IMV3	PUSH DE
		LD HL,  CurSamImgLists+1
		LD BC, IMV1
		RET


RenameImageImageList						;IMAGE RENAMER
		PUSH BC
		call Beep
		LD A, (HL)
		ADD A, 8
		LD (PositionXY+2), A
		LD A, #21
		LD (PositionXY+1), A
		LD A, (PrintImagesImageListWindow+1)
		ADD A, (HL)
		LD L, A
		LD H, 0
			call HLx16
			; ADD HL, HL
			; ADD HL, HL
			; ADD HL, HL
			; ADD HL, HL
		LD BC, ImageNamesTable			;IMAGE NAMES HERE
		ADD HL, BC
		CALL Bank14
		LD C, #10
		JP  Input

CursorUpImageList
		PUSH BC
		call Beep
		LD A, (HL)
		OR  A
		JR Z, IMV7
		DEC (HL)
		RET
IMV7	LD HL,  PrintImagesImageListWindow+1
		LD A, (HL)
		OR  A
		RET Z
		PUSH HL
		CALL StoreLinesFromScrToBank14_C900_up2down
		POP HL
		PUSH HL
		LD A, (HL)
		DEC A
		CALL ImageInfoToBuffer
		CALL Bank17
		LD DE, #F803
		CALL PrintInfoOfSamplesImagesCatalogue
		CALL RestoreLineFromF900upstring
		;call DrawVerticalLinesLists 	; рисуем линии имаджей и самплов в каталоге листе
		CALL RePrintRemainig15StringsOfPattern_up2down
		POP HL
		DEC (HL)
		RET

CursorDownImageList
		PUSH BC
		call Beep
		LD A, (HL)
		CP  #F
		JR Z, IMV9
		INC (HL)
		RET
IMV9	LD HL,  PrintImagesImageListWindow+1
		LD A, (HL)
		CP  #10
		RET Z
		PUSH HL
		CALL StoreLinesFromScrToBank14_C900_down2up
		POP HL
		PUSH HL
		LD A, (HL)
		ADD A, #10
		CALL ImageInfoToBuffer
		CALL Bank17
		LD DE, #F803
		CALL PrintInfoOfSamplesImagesCatalogue
		CALL RestoreLineFromF900downstring
		CALL RePrintRemainig15StringsOfPattern_down2up;SCXUP
		POP HL
		INC (HL)
		RET

; CursorRightImageList	;проверить чота тут вроде косяк - но это не точно.... может вообще удалить этот кусок? (и в самплах тоже)
		; PUSH BC
	; call Beep
		; LD A, (HL)
		; CP  #F
		; JR Z, IMV12
; IMV11	LD (HL), #F
		; LD A, #10
		; LD (PrintImagesImageListWindow+1), A
		; JP  PrintImagesImageListWindow
; IMV12	LD A, (PrintImagesImageListWindow+1)
		; CP  #10
		; RET Z
		; JR IMV11

; CursorLeftImageList
		; PUSH BC
	; call Beep
		; LD A, (HL)
		; OR  A
		; JR Z, IMV15
; IMV14	XOR A
		; LD (HL), A
		; LD (PrintImagesImageListWindow+1), A
		; JP  PrintImagesImageListWindow
; IMV15	LD A, (PrintImagesImageListWindow+1)
		; OR  A
		; RET Z
		; JR IMV14

PageDownImageList
		PUSH BC
	call Beep
		LD A, (PrintImagesImageListWindow+1)
		CP  #10
		RET NC
		LD A, #10
		LD (PrintImagesImageListWindow+1), A
		JP  PrintImagesImageListWindow

PageUpImageList
		PUSH BC
	call Beep
		LD A, (PrintImagesImageListWindow+1)
		OR  A
		RET Z
		SUB #10
		JR NC, IMV18
		XOR A
IMV18	LD (PrintImagesImageListWindow+1), A
		JP  PrintImagesImageListWindow







PrintImagesImageListWindow
		LD BC, #1000
		LD DE, #4803;+2	;ЛИСТ
IMV20		PUSH BC
			PUSH DE
			LD A, C
			CALL ImageInfoToBuffer
			CALL PrintInfoOfSamplesImagesCatalogue
			POP DE
			CALL DeScr
			POP BC
			INC C
			DJNZ	IMV20
			RET

IMV21	CALL GetImagesLoopsFromRegA
		LD A, (HL)
		INC A
		LD (IMV24+1), A

IMV22		LD BC, #1000
			LD DE, #4800;+2 ;ЛИСТ
IMV23		PUSH BC
			PUSH DE
			LD A, C
IMV24		CP  0
			JR NC, IMV27
			CALL IMV29
IMV25		CALL PrintSectionOfImage
				POP DE
				CALL DeScr
				POP BC
				INC C
				DJNZ	IMV23
				RET

IMV27	LD HL, BufferAsciiDigs_2bytes
		LD A, #10
IMV28	LD (HL), #20
		INC HL
		DEC A
		JR NZ, IMV28
		JR IMV25

IMV29	LD HL, BufferAsciiDigs_2bytes
		PUSH DE
		LD E, A
		CALL CurrentStringNumberToAscii
		CALL Bank14
		LD A, E
		PUSH HL
		PUSH AF
		ADD A, A

IMV30	LD HL, 0
		CALL AaddHL
		EX  DE, HL
		LD A, (DE)
		INC DE
		LD C, A
		CALL GetImagesLoopsFromRegA
		INC HL
		POP AF
		CP  (HL)
		JR Z, IMV31
		INC HL
		CP  (HL)
		JR NZ, IMV32
		LD A, #5C		; "\"
		JR IMV33
IMV31	INC HL
		CP  (HL)
		LD A, #3C		; "<"
		JR Z, IMV33
		LD A, #2F		; "/"
		JR IMV33
IMV32	LD A, #20		; " "
IMV33	POP HL
		LD (HL), A
		INC HL
		BIT 6, C
		LD A, #20		;#5E
		JR Z, IMV34
		LD A, #5d		;#60
IMV34	LD (txt_PatternStringNoteOct+2), A
		BIT 7, C
		LD A, #20		;#5E
		JR Z, IMV35
		LD A, #5d		;#60
IMV35	LD (usedbyimged),A	;(usedbyimged+3), A;проверить ;вроде все окей
		LD A, (DE)		;de=EC00 = тут данные имаджа
		PUSH BC
		CALL DecimalSignedInABCregs
		INC HL
		POP BC
		LD A, C
		CALL PosNeg
		CALL SignPositiveNegativeInAreg
		LD (HL), C
		INC HL
		CALL regAtoAsciiCBA
		LD (HL), C
		INC HL
		LD (HL), B
		CALL Bank10
		POP DE
		RET
; txt_EMPTYimage				DB "EMPTY"					;точно дубли можно в основную память эти текста закинуть
; txt_procherkiimage			DB "-----"





SelectImageByEnterImageList
		call Beep
		CALL ScrStoreToC000bank17
		LD A, 8
		LD (BankMask+1), A
		EI 
		HALT 
		CALL Bank14

				LD HL,  PrintImagesImageListWindow+1 ;get image from lst position
				LD A, (CurSamImgLists+1)
				ADD A, (HL)
				LD (ImageNumberForEditing), A

		CALL DrawWindow ;draw main image window
		DW #40E0
		DW #58E0
		DW #F1E
		DW SampleImageColors

		LD HL, #0700 ;print mainwindow text
		LD (PositionXY+1), HL
		CALL PrintString
		DB "    TONE  NOISE ",0;                        1",0


								CALL RECLS
		LD HL, 0
IMZ1	LD (CurPositionImageEditor+1), HL
		XOR A

IMZ2	LD (IMV22+1), A
		LD HL,#0700;			#0714			;0730

IMZ3	LD (PositionXY+1), HL
		LD A, (ImageNumberForEditing)
		PUSH AF ;
		LD A,#28		;"("
		RST #10
		POP AF
		CP  9
		JR C, IMMPRT2
		ADD A, 7
IMMPRT2 ADD A, #31
		RST #10
		LD A,#29		;")"
		RST #10

		CALL IMY1
		CALL IMV21
		CALL GetImagesLoopsFromRegA

		XOR A
IMZ5	LD (BankMask+1), A
		CALL Bank14
		CALL IMMENKS

IMEXIT2LST
							CALL ScrStoreToC000bank17
							LD A, 8
							LD (BankMask+1), A
							CALL Bank17
								; LD HL, #DB00
								; LD DE, #4000
								; LD BC, #1B00
								; LDIR
							call ScrFromDB00to4000bank17
SMPLSTDN					JP  IMWII



;курсор клавиши
CursorPosAndKeyScanerImageEditor	
		CALL CurPositionImageEditor
		CALL KeyScaner
		PUSH AF
		CALL CurPositionImageEditor
		;CALL Beep
		POP AF
		RET

IMY1	LD A, (ImageNumberForEditing)
		ADD A, A
		LD HL, ImagesAdressesTable
		call _A_num_toHL
		;CALL AaddHL	;оптимизируй
		;CALL _HL_toHL
		LD (IMV30+1), HL
		RET

IMMENKS CALL CursorPosAndKeyScanerImageEditor
		LD HL, keys_ImageEditor
		CALL BankX
		JR NC, IMMENKS
		LD HL,  CurPositionImageEditor+1
		PUSH DE
		LD DE, IMMENKS
		LD BC, IME11
		CALL Bank14									;call ret
		RET


ToneTableSwapImageEditor
		PUSH DE
		call CallToneTableSwaperPrintToneTables		;call ret
		ret


LoopToImageEditor
		PUSH DE
		call Beep
		CALL GetImagesLoopsFromRegA
		INC HL
		INC HL
		LD A, (CurPositionImageEditor+2)
		LD C, A
		LD A, (IMV22+1)
		ADD A, C
		CP  (HL)
		RET Z
		DEC HL
		CP  (HL)
		RET C
		INC HL
		LD (HL), A
		JP  IMV21

LoopFromImageEditor
		PUSH DE
		call Beep
		CALL GetImagesLoopsFromRegA
		INC HL
		LD A, (CurPositionImageEditor+2)
		LD C, A
		LD A, (IMV22+1)
		ADD A, C
		CP  (HL)
		RET Z
		INC HL
		CP  (HL)
		JR Z, IMLP3
		RET NC
IMLP3	DEC HL
		LD (HL), A
		JP  IMV21


	;display "CopyImagePartInBuffer..............................",CopyImagePartInBuffer
CopyImagePartInBuffer
		PUSH DE
		push bc
		CALL IME10
				ld (CopImgFrom+1),hl
				call CpPaImg
				ld (CopImgLen+1),hl
				XOR A								;очистим буфер
				ld	hl,BufferForImagePart
				ld	de,BufferForImagePart+1
				ld	bc,#9F
				ld	(hl),a
				ldir
CopImgFrom		ld hl,#0000					;отправляем в буфер 
				LD DE,BufferForImagePart	;куда копировать
CopImgLen		ld bc,#0000
Jidirjp			LDIR 
				JP  IMV21	


		
PasteImagePartFromBuffer
				PUSH DE
				push bc
				CALL IME10
				ld (PasImgTo+1),hl		
				call CpPaImg
				ld (PasImgLen+1),hl
				ld hl,BufferForImagePart			;из буфера
PasImgTo		LD DE,#0000							;куда копировать
PasImgLen		ld bc,#0000
				jr Jidirjp

CpPaImg			sbc hl,bc
				ld de,#A0
				exd
				sbc hl,de
				ret	




CutStringImageEditor
		PUSH DE
		CALL GetImagesLoopsFromRegA
		LD A, (HL)
		OR  A
		RET Z
		PUSH HL
		CALL IMCU5
		OR  A
		JR Z, IMCU2
		LD B, C
		PUSH BC
		LD L, A
SMLISTSEL	LD H, 0
		ADD HL, HL
		LD C, L
		LD B, H
		LD HL, (IMV30+1)
		POP AF
		ADD A, A
			CALL AaddHL
			LD D, H
			LD E, L
		INC HL
		INC HL
		LDIR 
IMCU2	POP HL					
		LD A, (HL)
		LD C, A
		DEC A
		INC HL
		CP  (HL)
		JR NC, IMCU3
		DEC (HL)
IMCU3	INC HL
		CP  (HL)
		JR NC, IMCU4
		DEC (HL)
IMCU4	DEC HL
		DEC HL
		LD (HL), A
		LD HL,  CurPositionImageEditor+2
		LD A, (IMV22+1)
		ADD A, (HL)
		CP  C
		JP  C, IMV21
		DEC (HL)
		JP  P, IMV21
		INC (HL)
		LD A, (IMV22+1)
		DEC A
		LD (IMV22+1), A
		JP  IMV21

InsertStringImageEditor
		PUSH DE
		PUSH HL
		CALL GetImagesLoopsFromRegA
		LD A, (HL)
		CP  #4F
		POP HL
		RET Z
		CALL Bank14
		CALL IMCU5
		LD L, A
		LD H, 0
		ADD HL, HL
		LD C, L
		LD B, H
		LD HL, (IMV30+1)
		LD A, #9F
			CALL AaddHL
			LD E, L
			LD D, H
		DEC HL
		DEC HL
		LDDR
		CALL GetImagesLoopsFromRegA
		INC (HL)
		JP  IMV21




ClearValueImageEditor
		PUSH DE
		PUSH BC
		CALL IME10
		JR C, IMCURL1
		RES 6, (HL)
		INC HL
		LD (HL), 0
		RET
IMCURL1	LD A, (HL)
		AND #40
		LD (HL), A
		RET


SlideOnOffImageEditor
		PUSH DE
		PUSH BC
		CALL IME10
		LD A, #40
		JR NC, IMCB1
		RLCA 
IMCB1	XOR (HL)
		LD (HL), A
		RET


SignValueImageEditor
		PUSH DE
		PUSH BC
		CALL IME10
		JR C, IMCM1
		INC HL
		LD A, (HL)
		NEG
		LD (HL), A
		RET
IMCM1	LD A, (HL)
		AND #C0
		LD C, A
		LD A, (HL)
		AND #1F
		CALL PosNeg
		NEG
		AND #1F
		OR  C
		LD (HL), A
		RET

DecreaseFastImageEditor
		PUSH DE
		PUSH BC
		CALL IME10
		JR C, IMCS1
		INC HL
		LD A, (HL)
		SUB 4			;8				;#C
		LD (HL), A
		RET
IMCS1	LD A, (HL)
		AND #C0
		LD C, A
		LD A, (HL)
		AND #1F
		SUB 2							;8
		AND #1F
		OR  C
		LD (HL), A
		RET

IncreaseFastImageEditor
		PUSH DE
		PUSH BC
		CALL IME10
		JR C, IMCW1
		INC HL
		LD A, (HL)
		ADD A, 4		;8			;#C
		LD (HL), A
		RET
IMCW1	LD A, (HL)
		AND #C0
		LD C, A
		LD A, (HL)
		AND #1F
		ADD A, 2					;8
		AND #1F
		OR  C
		LD (HL), A
		RET

IncreaseImageEditor
		PUSH DE
		PUSH BC
		CALL IME10
		JR C, IMCE1
		INC HL
		INC (HL)
		RET
IMCE1	LD A, (HL)
		AND #C0
		LD C, A
		LD A, (HL)
		AND #1F
		INC A
		AND #1F
		OR  C
		LD (HL), A
		RET

DecreaseImageEditor
		PUSH DE
		PUSH BC
		CALL IME10
		JR C, IMCD1
		INC HL
		DEC (HL)
		RET
IMCD1	LD A, (HL)
		AND #C0
		LD C, A
		LD A, (HL)
		AND #1F
		DEC A
		AND #1F
		OR  C
		LD (HL), A
		RET

IMCU5	call Beep
		LD A, (CurPositionImageEditor+2)
		LD C, A
		LD A, (IMV22+1)
		ADD A, C
		LD C, A
		LD A, #4F
		SUB C
		RET

IME10	call Beep
		INC HL
		LD A, (IMV22+1)
		ADD A, (HL)
		LD L, A
		LD H, 0
		ADD HL, HL
		LD BC, (IMV30+1)
		ADD HL, BC
		LD A, (CurPositionImageEditor+1)
		RRA 
		RET


	display "                     TEST ME!",IME11
;....репринт
IME11	LD HL,  CurPositionImageEditor+2
		LD A, (HL)
		PUSH AF
		ADD A, 8
		LD B, A
		LD C, 0
		CALL CoordToScr
		EX  DE, HL
		LD A, (IMV22+1)
		POP BC
		ADD A, B
		CALL IMV29
		JP  PrintSectionOfImage



CurPositionImageEditor		LD HL, 0										;курсор для имеджей
								push hl											; брайт 
								call SetBrightCursor
								pop hl
							LD A, H
							ADD A, 8
							LD D, A
							LD A, L
							ADD A, A
							ADD A, L
							LD HL, CurPositionImageEditorTable
							jp Cursoradrcal61xxAaddhl
CurPositionImageEditorTable	DB #1C					;00011100;первая позиция в пикселях
							DB #FC					;11111100;
							DB #16+6				;#16;00010110;длина курсорчика		;
							DB #3E					;00111110;вторая позиция в пикселях
							DB #C0					;11000000;
							DB #10+8				;00010000;длина				;

CursorLeftRightImageEditor	PUSH DE
							call Beep
							LD A, (HL)
							XOR 1
							LD (HL), A
							RET

CursorUpImageEditor			PUSH DE
							call Beep
							INC HL
							DEC (HL)
							RET P
							INC (HL)
							LD HL,IMV22+1;
							LD A, (HL)
							OR  A
							RET Z
							DEC A
							LD (HL), A
							PUSH AF
							CALL StoreLinesFromScrToBank14_C900_up2down
							POP AF
							CALL IMV29
							CALL Bank17
							LD DE, #F800										;проверить
							CALL PrintSectionOfImage
							CALL RestoreLineFromF900upstring
							JP  RePrintRemainig15StringsOfPattern_up2down

CursorDownImageEditor		PUSH DE
							call Beep
							INC HL
							LD A, (IMV22+1)
							LD B, A
							PUSH HL
							CALL GetImagesLoopsFromRegA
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
							CALL StoreLinesFromScrToBank14_C900_down2up
							POP HL
							PUSH HL
							LD A, (IMV22+1)
							ADD A, (HL)
							CALL IMV29
							CALL Bank17
							LD DE, #F800
							CALL PrintSectionOfImage
							CALL RestoreLineFromF900downstring
							CALL RePrintRemainig15StringsOfPattern_down2up		;SCXUP
							POP HL
							DEC (HL)
							LD HL, IMV22+1
							INC (HL)
							RET





















	;display "IMAGE INFO -------------_____________-----------",ImageInfoToBuffer
ImageInfoToBuffer			LD HL, BufferAsciiDigs_2bytes				;кидает в буффер строку типа 1 (А) ИМЕДЖ НЭЙМ -----
							PUSH DE
							PUSH AF
							LD E, A
							INC A
							CALL regAtoAsciiCBA			;BC=digital number of Image
							LD (HL), C				;num digit
							 INC HL
							LD (HL), B				;num digit
							 INC HL
							LD (HL), #20			;space
							 INC HL
							LD (HL), #28			;(
							 INC HL
							LD A, E					; E=letter of sample
							CP  9
							JR C, IME13
							ADD A, 7

IME13						ADD A, #31
							LD (HL), A				;letter of sample
							 INC HL
							LD (HL), #29			;)
							 INC HL
							 LD (HL), #20			;space
							 INC HL
							EX  DE, HL
							LD H, 0
								call HLx16
								; ADD HL, HL
								; ADD HL, HL
								; ADD HL, HL
								; ADD HL, HL
							LD BC, ImageNamesTable
							ADD HL, BC
							CALL Bank14
								LD BC, #10
								LDIR 					;image / sample name
							POP AF
							PUSH AF
							CALL GetImagesLoops		;
							LD A, (HL)				;fix it! INC A увеличить на единицу А;	INC A			;fixer )))							оставить или нет? (нет!)
							EX  DE, HL
							CALL regAtoAsciiCBA		;
							LD (HL), #20			;space
							INC HL
							LD (HL), #28			;(
							INC HL
							LD (HL), C				;CBA digit (или здесь можно пофиксить - увеличить на единицу Б
							INC HL
							LD (HL), B
							INC HL
							LD (HL), #29			;)
							INC HL
							LD (HL), #20			;space
							INC HL
							POP AF
							PUSH HL
							LD C, A
							CALL GetImagesLoops		;?

						LD DE, txt_procherkiimage			;какой инфой заменить прочерки? лупами? нет конечно, какие нах лупы! - байтами... ну как вариант... T-N-E / --N-E / и т.д.??
						LD A, (HL)
						OR  A
						JR NZ, imgnotempty
							LD A, C
							ADD A, A
							LD HL, ImagesAdressesTable
								call _A_num_toHL
								;CALL AaddHL	;оптимизируй
								;CALL _HL_toHL
							XOR A
							LD DE, txt_procherkiimage
							OR  (HL)
							JR NZ, imgnotempty
							INC HL
							OR  (HL)
							JR NZ, imgnotempty
							LD DE, txt_EMPTYimage

imgnotempty					EX  DE, HL
							POP DE
							LD BC, 5
							LDIR 
							POP DE
							RET





; GetImagesLoopsFromRegA		LD A, (ImageNumberForEditing)				;переместить
; GetImagesLoops				LD HL, ImagesLoopTable
							; JP SmplImgLoops



PlayC4ImageEditor			;play note Zkey
		PUSH DE
		XOR A				;	LD A,0
		JR CalculateNoteImageEditor

PlayD4ImageEditor			;play note Xkey
		PUSH DE
		LD A,4
		JR CalculateNoteImageEditor

PlayE4ImageEditor			;play note Ckey
		PUSH DE
		LD A,8
		JR CalculateNoteImageEditor		;проверить убрать этот jr?

CalculateNoteImageEditor	
		LD HL, ToneTable_Place	;DefaultToneTable
		CALL AaddHL
		LD (IMGHLPL+1),HL
				ld a,%11111101					;set Mixer no noise
				ld (ImgEdMixer+1),a
				CALL IMGPL1			;call ret
				RET



	display "PlayImageEditorFu ..............................",PlayImageEditorFu




PlayImageEditorFu
			PUSH DE
			ld a,%11101101	;set Mixer to With Noise
			ld (ImgEdMixer+1),a
IMGPL1  	CALL PrepareImageData

IMCUP01		EI 
			HALT 
			call anykey
			JP Z, PlayerShutUper;IMCUP02			;пока держим кнопку - играет луп, если отпустим то уходим на затык... если делать RLS то по отпусканию кнопки надо доиграть всю длину имага (все 80 позиций)
			CALL ImgEdNum
			JR IMCUP01
;IMCUP02	JP  PlayerShutUper


																; RLS 
ImgEdNum	LD A, 0					;play image
			LD L, A
ImgLoopEnd	CP  0					;конец ЛУПА
			JR NZ, IMCUP06
ImgLoopBeg	LD A, 0					;начало ЛУПА
			JR IMCUP07

		
IMCUP06	INC A
IMCUP07	LD (ImgEdNum+1), A
		CALL Bank14

			LD H, 0				;
			ADD HL, HL			;
			LD DE, (IMV30+1)	;в ДЕ адрес имаджа
			ADD HL, DE			;на выходе адрес с параметрами что играть....
;ImgEdNoTo	LD A, 0				;36 тон


;анализируем имадж
			;INC HL				;берем ТОН
			;ADD A, (HL)			;прибавляем глайд
			;DEC HL
			;ld (ImEdCurV+1),hl	;curent value in ADDR
			;BIT 6, (HL)			;по маске 40 - глайд тона, по маске 80 (седьмой бит) - глайд нойса

ImgSeGl		ld a,#0
			add a,(hl)
		and #1f				;????
			bit 7,(hl)
			jr z,ImgNoiNosld
			ld (ImgSeGl+1),a
			
ImgNoiNosld	add a,(hl);add a,a
		and #1f				;????
			ld (ImgNoiAdd+1),a


			;inc hl
ImgEdNoTo	LD A, 0
			inc hl
			ADD A, (HL)			;прибавляем глайд
			dec hl
			BIT 6, (HL)			;по маске 40 - глайд тона, по маске 80 (седьмой бит) - глайд нойса			
			JR Z, IMCUP09		;играем если нет глайда
			LD (ImgEdNoTo+1), A

IMCUP09		ADD A,A
IMGHLPL		LD HL,ToneTable_Place	;DefaultToneTable	; Взять Тон из Таблицы				; можно (зачем?) убрать в библиотеку или поближе к плееру 
			call _A_num_toHL
			;CALL AaddHL	;оптимизируй
			;CALL _HL_toHL			;в ХЛ значение измененного тона (в ДЕ попрежнему адрес что играть из имаджа)
			ld (ImEdChTone+1),hl		;предварительно запишем (накопитель тут?)
			



; ImEdCurV	ld hl,0				;ТУТ КОСЯК???? 			Типа надо узнать откуда луп, а не тупо долбить сюда..........;curent value in ADDR - now in NOISE section
			; bit 7,(hl)
			; ld a,(hl) 					;nois in A
			; ;ld (ImgNoiAdd+1), A			;nois to REG
			; jr z,ImgEdSetRegs		;если глайда нет - задаем реги
			; add a,(hl)				;иначе делаем глайд шума
			; ld (ImgNoiAdd+1),a			;ДА ВОТ ТОЛЬКО НЕ ПОЛУЧАЕТС ЕБАНЫЙ ГЛАЙД



;задаем регистры
ImgEdSetRegs

ImEdChTone	ld hl,0
			LD (AyR2_ChannelBfinePitch),HL	;кладем тон в рег 

			LD A, #F						;set volume max
			LD (AyR9_ChannelBvolume),A		;кладем громкость в рег

ImgNoiAdd	ld a,0
			LD (AyR6_NoisePitch),A
					
ImgEdMixer	LD A, %11101101 				;%11111101 		
			LD (AyR7_Mixer),A

			CALL PlayerOuter
			JP Bank10
		
PrepareImageData	CALL GetImagesLoopsFromRegA
					INC HL
					LD A, (HL)
					LD (ImgLoopBeg+1), A
					INC HL
					LD A, (HL)
					LD (ImgLoopEnd+1), A
					XOR A
					LD (ImgEdNum+1), A
				;and #1f						;????
				ld (ImgSeGl+1),a
					OR  #24						;????		;00100100
					LD (ImgEdNoTo+1), A
					jp Bank10





;----------------------------------COPY IMAGE-------------------
CopyImageToBufferImageList
		PUSH BC
	call Beep
		LD HL,PrintImagesImageListWindow+1
		CALL IMASMPLLST
		PUSH AF
		ADD A,A
		LD HL, ImagesAdressesTable
			call _A_num_toHL
			;CALL AaddHL	;оптимизируй
			;CALL _HL_toHL
		LD DE,BufferForImage
		LD BC,#00A0
		LDIR 
		POP AF
		CALL GetImagesLoops;CALL GetSamplesLoops;FOR SAMPLES
		LDI
		LDI
		LDI
		CALL NAMECALI
		LD BC,#10
		LDIR 
		ret;JP   BorderFlash

PasteImageFromBufferImageList
		PUSH BC
	call Beep
		LD HL,PrintImagesImageListWindow+1
		CALL IMASMPLLST
		PUSH AF
		ADD A, A
		LD HL, ImagesAdressesTable
			call _A_num_toHL
			;CALL AaddHL	;оптимизируй
			;CALL _HL_toHL
		EX DE,HL
		LD HL,BufferForImage
		LD BC,#00A0
		LDIR 
		EXD 
		POP AF
		CALL GetImagesLoops
		EXD 
		LDI
		LDI
		LDI
		CALL NAMECALI
		LD DE,BufferForImageName
		EXD 
		LD BC,#10
		LDIR 
		;CALL BorderFlash
		POP BC			;bug was here
		JP   IMEXIT2LST

txt_EMPTYimage				DB "EMPTY"					;точно дубли можно в основную память эти текста закинуть
txt_procherkiimage			DB "-----"
		
	ENT 
IMGEDEND


