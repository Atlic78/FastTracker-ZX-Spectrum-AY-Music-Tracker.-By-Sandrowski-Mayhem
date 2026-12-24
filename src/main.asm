;			DEVICE ZXSPECTRUM1024
	        DEVICE  ZXSPECTRUM128
			INCLUDE	"inc/BasicLib.asm"
			BPLIST  "unreal/bpx.ini"		;нужен для создания точек остановки

begin_file:

; КОСЯК в ОРНАМЕНТАХ???? НЕТ !!!!   редактор раасчитан на 9 октав..... в позициях с 60 по 71 = нули!))) .... проверим на других тракерах, нотах и плеере!!! 
; ТУТ ВООБЩЕ ПИЗДЕЦ - ST STP PT2 ПИЗДЯТ В РЕДАКТОРАХ ОЧЕНЬ СИЛЬНО... ПТ3 ЕЩЕ КУДА НИ ШЛО
; В ВОРТАХЕ ТАК -ЖЕ - НЕ ПАРИМСЯ, БУЛЬБЕ МОЖНО ВЕРИТЬ)))))

;СВОБОДНО БАНК14 Е600-Ф0ФФ (F100) = Б00 (B00)=2816 - ЗАКИНУТЬ СЮДА ВЕСЬ ТРДОС ДРАЙВЕР?? НЕ ПОЛУЧИТСЯ ВРОДЕ КАК... НО ЭТО НЕ ТОЧНО) ДА И СМЫСЛ?:
; ТЫРДОС ОДИН ХЕР РАБОТАЕТ ИЗ ОСНОВНОЙ ПАМЯТИ, ИБО ГРУЗИТ В СТРАНИЦЫ....

; ЗАДАЧА ВЫСВОБОДИТЬ БУФЕРЫ ДЛИНОЙ #190 B #A0 = 230 (560 БАЙТ) ДЛЯ БУФЕРОВ КОПИПАСТЫ КУСКОВ СЭМПЛОВ - сделано, сдвинул в область 5E00

; ВАРИАНТ УБРАТЬ ОБРАБОТЧИК ОШИБОК ТРДОСА... ОДИН ХРЕН ОН РАБОТАЕТ ИЛИ НЕ РАБОТАЕТ НЕИЗВЕСТНО КАК...

; ДАЛЕЕ СОКРАТИТЬ таблицы ТОНАЛЬНОСТЕЙ ПО ПРИМЕРУ ПЛЕЙЕРА - НЕМНОГО НО СОКРАТИМ

; ВАРИАНТ ИСПОЛЬЗОВАТЬ ДЕСЯТЫЙ БАНК И ОБЛАСТЬ КОТОРАЯ НЕ ЗАНЯТА ПАТТЕРНАМИ - НЕ РАССМАТРИВАЕМ

; УБРАТЬ ВСЕ БИПЕРЫ, ТОЖЕ МОЖНО - ОНИ ГЛОБАЛЬНО НЕ НУЖНЫ

; ЗАМЕТИТЬ СКОЛЬКО БАЙТ ЗАНИМАЕТ СТЭК....около 64 байта

;-----------------------------------------------------------------------------
;ПОКА НЕ ОЧЕНЬ ВАЖНО
;увеличить скорость 001-FFF (пока отложил, чо бы играть хотя бы на второй скорости надо либо урезать окно и синхру, либо вешать на прерывания)										максимум вторая, но пока тоже неважно
;добавить tone depend env  - это полная хуйня по факту не нужна! схуябы не нужна ????  идея говно, если добавить слайды енв
;в каталогах Имеджей и Сэмплов есть параметр LEN - он врет на единицу! - если поправить - вводит в заблуждение единицей, прдется делать проверку на ЕМПТИ - не принципиально					пока не надо
;поправить. также параметр ----- вообще непонятно для чего (возможно планировалась длинна в байтах?) не приницпиально																			пока не надо
;есть один баг - если зхаписать пустую композицию она будет около 800байт, но если сделать клеар всех делов, то композиция при записи будет 1200байт... странная херня) - это не баг				пока не надо
;есть один баг - если зхаписать пустую композицию она будет около 800байт, но если сделать клеар всех делов, то композиция при записи будет 1200байт... странная херня) (связано с позициями????)	пока не надо
; -ADD PT3 DECOMP														(ну не нужны эти конверторы) 
; -PATTERN BEGIN JUMP 													(пэйджапа достаточно в  принципе)
;листы сэплов и имеджей сделать так вместо ----- писать длину в байтах?, EMPTY - заменить на free или none, или квадратиками пометьить что используется			
;-SAVE/LOAD PATTERNS (НЕ НУЖНО)
; А ВОТО ЧТО НУЖНО ТАК ЭТО ДЕЛАТЬ СНАПШОТ (!)
; А ТАКЖЕ ВЫГРУЗКУ ЗАГРУЗКУ СЭМПЛОВ И ИМЕДЖЕЙ ПРЯМО ИЗ ЛИСТА ВЫБОРА (!!!)
;проигрывание в имадже и самле едиторах подвесить на пианино (удобно)
; поискать слово нетуда - исправить выход из окон эбаут и клеар!!!!!!!!!!!!!!!!!!!! (вроде исправил, но не помню)
;шифт Л удалять из любой позиции так же как и бэкспейс делает

;пересчет автоэнвелопы в позиции пилы (а,ц,е,8) PianoCalcOctaveInTable (НАДО УЧИТЫВАТЬ параметр ФОРМЫ ПИЛЫ)
;установка октавы в позицию октавы (как в минимал тракере)
;искать вот эту фразу в исходнике 	расссчет тона исходя из ноты и октавы PianoCalcOctaveInTable
;добавить позицию для установки октавы - это не должно быть сложно  LD HL,  CurPattEdtr+1 ;позиция по иксу в паттерн едиторе искать тут
; вернуть ГРАФМОДЕ=удаление в пос едитор, имадж едитор и сампл едитор (потому что он внедрен в паттерн едитор изначально)!!!!!! (не помню - надо проверить)

;поискать - по слову проверить и исправить косяки								важно
;из редактора паттернов СС+Л и СС+ С = выгрузка загрузка сонгов					нужно
;из редактора сэмплов тоже самое но с сэмплами
;из редактора имеджей тоже самое но с имеджами
;сделать слайды енвелопы как команду														важно
; при включеном соло-моде подглючивает переключение каналов из редактора паттернов			не критично но не приятно (СОЛО вообще глючное)))
; хорошо бы сделать проигрывание паттерна, а не только сонга с уже установленым Height!!!	нужно?

;УЖЕ СДЕЛАНО
; NOTE9 избавиться от этого ГОТОВО
; +ИСПРАВЛЕН БАГ НУЛЕВОЙ ОКТАВЫ (ЕСЛИ НА ОКТАВЕ 8 ЗАЖАТЬ ШИФТ И НАЖАТЬ НОТУ, ТО СРАБАТЫВАЛ ЭТОТ БАГ, он был еще с самой первой демоверсии)
; добавлена новая таблица тональностей (не сдвинутая в отличии от классик и рассчитаная на 1,75мгц (с версии 1.07)
; +ПЕРЕРАСПРЕДЕЛЕНЫ ВСЕ ХОТКЕИ - ЭТО ВАЖНО, ЧИТАЙ НОВЫЙ ХЕЛП (которого пока нет - сделать исходя из кода хоткеев!!!!)
; +BUG IN 4xx COMMAND IN COMPILER!!
; +FIXED 4xx (now compilin only (уже не only!!!) 400-41F aka #EF,#00-#EF,#1F)
; +косяк с компилятором команды 4хх (раньше игнорировалось, теперь работает от 400 до 41f) (переделать на 420=400, 421=401 и т.д.!!!!!!)
; ! окончательно пофиксил команду 4хх - теперь все по маске 1F без всяких обнулений
; !!!! ОКОНОЧАТЕЛЬНО РАЗОБРАЛСЯ С БАГОМ! +ZAPLATKA NAMES SAMPLES & IMAGES (sometimes buggy) (Zzzz помог с пакером)
; ! СМОТРИ ВЫШЕ ПРО БАГ и ЗАПЛАТКУ! чистится мусор от старого компилятора в именах (а может это просто сонг такой был???) 
; +FULL RETRIGGER (comand 500 aka #EF,#FE)
; +PATTERN EDITOR STEP 8 (в версиях с 1.07 было по 16 - что не очень удобно)
; +PLAY SAMPLE & IMAGE IN CHANNEL "B" (MIDDLE)
; +DISKMENU CLEAN
; +был какойто баг с курсорром в трдос - уже нет
; +ZEROS EXCHNGED TO DOTS
; +TRANSPOSE CHANEL UP/DOWN
; +KOPY-PAST SEPARETLY CHAN-PrintAutoEnvelopeStatus
; -KOPY-PAST WHOLE PATTERN (NOT ENOGH MEMORY &) phuck (жалко 2кб на это пока) да и хоткеев нет, можно просто сделать выгрузку (не нужно!)
; +INSERT-CUT MODE IN PATTERN (CHANNEL) EDITOR
; +KOPY-PASTE PRO (separete buffers for env & chan)
; +KOPY-PASTE SAMPLES-IMAGES
; +IMAGE-SAMPLE HEAD CORRECTION
; +CLEAR MENU SEPARETLY
; +BUG WITH BAN SONG BEFORE FORMAT ACCEPTION! (даже если формат загружаемого трэка некорректный - то текущий сонг убивался, теперь - нет!)
; +SOLO MODE (главное не переключать каналы вручную когда этот режим работает - чота подглючивает, не фатально)
; +ДОБАВЛЕНЫ НОВЫЕ СООТНОШЕНИЯ ENVELOP КАК PSC (теперь энвелопы считаются как надо, но без коррекции округления - не критично)
; +BUG AUTOENVELOPE  (считало только один к одному или типа того) (теперь добавлено множество соотношений как в псц и ворртахе)
; +REMOVE PT2 DECOMP (free mem. for some features) (кстати, теперь памяти достаточно что бы вставить декомпил из pt3 или psc) (ЭТО НАДО ХИМИКА ПРИЗЫВАТЬ)))
; +PLAY SMPLES AT OTHERS NotesOctavesPrintableTable
; +PLAY SAMPLE ONLY IN TONE
; +SOME REDESIGNED
; +FIXED OVERFLOW BUG IN SONG SAVER!
; +SONG LENGHT PRINT (AFTER SAVE ONLY)
; +POSITION EDITOR COSMETIQUE FIX
; +SOME SPEEDUP IN PATTERN EDITOR + NEW COLORED AND SHIFTS (аттрибутный скроллер убрал - ибо иногда на медленных тачках вызывало подтормаживания) (КОРОЧЕ ТЕПЕРЬ НЕ ПОДТОРМАЖИВАЮТ НЕКОТОРЫЕ ТРАКИ)
; +УДАЛЕНИЕ РАМОК ОКОШЕК И ТЕНЕЙ, ДА И ВООБЩЕ ПОЧТИ ВСЕХ ЛИНИЙ КОТОРЫЕ ВЫЗЫВАЛИ МЕШАНИНУ
; +ПРОЦЕДУРА ВЫВОДА ЦИФР ИЗМЕНЕНА НА 5ти ЗНАЧНУЮ (применяется в выводе длины скомпиленого сонга) (ВСТАВЛЕНЫЙ ХЕКС В ВЕРСИИ 1.07 УБРАЛ ВООБЩЕ)
; +FACEUP SAMPLE EDITOR - ТЕПЕРЬ РЕДАКТИРОВАТЬ СЭМПЛЫ СТАЛО ПРИЯТНЕЕ И ВИЗУАЛЬНО И ТАКТИЛЬНО (ИСПРАВЛЕНЫ МАСКИ! - а то была муть)
; +В ДАННОЙ ВЕРСИИ (КОТОРУЮ СЕЙЧАС РЕДАКТИРУЮ) НАКОНЕЦ-ТО РАССОРТИРОВАЛ ВЕСЬ КОД В ЛОГИЧНЫЕ МЕСТА, ДО ЭТОГО БЫЛА СБОРНАЯ САЛЯНКА (ПИЗДЕЦ БЫЛ КАКОЙ-ТО)
; +ПОДСВЕТКА КУРСОРЧИКА НЕ ТОЛЬКО В САМПЛАХ НО И В ИМАДЖАХ
; +очистка мусора с экрана после загрузки-выгрузки 
; !!!фикс всего бипера (вроде бы теперь бикает где надо)...теперь можно и удалять его или менять на АУкер)))
; +пофикшен косяк с инитом сэмпла при редактировании (SMPW26 с нулевой версии) (вроде теперь все инитится как надо)
; по возможности добавить сэмпс нойзом в редактор орнаментов СДЕЛАНО
; копипаста кусков самплов и имаджей - сделано

;БАГИ
;что-то с обработчиком ошибок тырдоса (но это не точно) TRD1A
;Solo Mode косячный вцелом)))
;ENTER GoTo Positon Under Cursor (хз что имел ввиду))) - это не баг, а так везде - типа не реинитица паттерн-позиция на который установлена.... короче - это нормально



;!!! В СЛЕДУЮЩЕЙ ВЕРСИИ ХОТЕЛОСЬ БЫ ДОБАВИТЬ ВВОД ОКТАВЫ ОТДЕЛЬНО (как в минимале - это на самом деле удобно)
;!!  ДОБАВИТЬ ТРЕТЬЮ ТАБЛИЧКУ ОКОЛО SQ-Trackerную и-или из АСМА или ПЗУ128 (Плэйерс Премиерс)				
;!   SAVE-LOAD ИМЕДЖЕЙ И СЭМПЛОВ ИЗ ЛИСТОВ ИЛИ РЕДАКТОРОВ (НУ РЕАЛЬНО ТАК И ПРОСИТСЯ ГРУЗИТЬ ВЫГРУЖАТЬ ИМЕННО ТАК, в тч и из редактора)
;    ЗАПИСЬ-ЗАГРУЗКА СНАПШОТОВ (или по отдельности или все вместе...типа снапшот сэмплов или только снапшот позиций или только снапшот паттернов)



;версия трэкера
vMain				equ "1"						;всегда 1 (версия 2 - это уже кардинально другой подход)
vDot				equ "."						;
vNol				equ "1"						;version (подверсия очень важных изменений)
vRel				equ "5"						;of FTR  (подверсия важных изменений)
vLet				equ "F"						;A,B...Z (корректировка багов)
vDatD1				equ "3"
vDatD2				equ "1"
vDatM1				equ "D"
vDatM2				equ "E"
vDatM3				equ "C"
vDatY1				equ "2"
vDatY2				equ "4"


;основная
begin_bank10		equ #5e00

;разное
SYS5C00				EQU #5C00					;system vars 48k basic starts here
stack				equ #5e00					;#5fe6-#200		;stack
;start				equ #6400					;run ftr
_BF00				EQU #BF00					;used by compiler (#17,#BF00)

;
DecompileModAddr				equ #c000		;адрес расположения модуля декомпиляции
CompiledModuleSaveLoadAddres	equ #c000		;адрес расположения скомпилированного модуля

;банк #13										;(паттерны 00-11)	(12 паттернов)
;банк #11										;(паттерны 12-23)	(12 паттернов)
;банк #10										;(паттерны 24-31) можно сделать больше паттернов в этом банке 	
ModulePerBank		equ #c000					;начальные адреса банков паттернов (модуль занимает три банка!)

;банк #16
SamplesNamePlace	EQU #C000					;имена сэмплов и 
SamplesTable		EQU SamplesNamePlace+#0200	;сэмплы занимают область от начала банка до #f3ff (c F400 - код сэмплера)
SamplerAddr			equ #F400					;редактор сэмплов

;банк #14
ImageNamesTable		EQU #C000					;имена имеджей и 
ImagesTable			EQU ImageNamesTable+#0200	;имеджи занимают область с начала банка и до 

;банк #14
ScrollSpriteStore	EQU #d600					;хранит спрайт длиной #1000 (4096) в #d600
SPRCL				EQU #e600					;стирает спрайт от #e600 до #d600 (в обратную сторону)

;банк #14
TrDosCatalogue		EQU #d600					;вместо спрайта кидаем каталог трдос диска
TrDosSysTrkInfo		EQU TrDosCatalogue+#8e1

;банк #14
keys_all			EQU #F100					;раскладка клавиатуры тут (с небольшим запасом)

;банк #14
ImagerAddr			equ #F400					;редактор имеджей

DefineDefaulDelay	EQU #03			;дефолтная скорость сонга
;_D200				EQU #D200		;лдирит #800 из экрана #4800 при ошибке тырдоса среднюю часть экрана и также обратно - не хочу проверять) (закоментил, т.к. один хрен все очищается кажется)

					ORG begin_bank10	;#5e00
TBL		equ $
				;	INCBIN "inc/TBL"
FONT	equ $+1024
				;	INCBIN "inc/FONT"

				org #6400
run15
				ld hl,fonter
				ld de,begin_bank10
				ld bc,fonter_e-fonter
				ldir
STARTHERE			di
					ld sp,stack
						CALL SetSysVarsAndMakeSomeTable
						CALL ClearAllPatternsPositions	;			надо бы вообще все очищать проверить? нет, тут оставляем что бы остался демо сампл и демо имадж
						LD (BackToMainMenu_ReInit+1),SP

BackToMainMenu_ReInit_cls		call ClearScreenAndAttrs

BackToMainMenu_ReInit			LD SP,stack		;SYS5C00+#3E6
								CALL LetsGo
								JP BackToMainMenu

LetsGo				CALL ScrStoreToC000bank17
					LD A, 8
					LD (BankMask+1), A
					CALL RECLS
		CALL DrawWindow
		DW #4000
		DW #5800
		DW #161E		;razmer+2 (#0202=4X4)
		DW MainMenuColors
	;	DB 0
		
			LD HL, 0
			LD (PositionXY+1), HL
			CALL PrintString
			DB "OCTAVE:",0
				LD A,(SelectedOctave)
				ADD A,#31
				RST #10
				CALL PrintString
				DB "  TABLE:",0
				CALL PrintToneTables
						CALL PrintString
						DB "   SOLO ",0
						CALL SOLOMODEPRT
				CALL PrintString
				DB "   A  B  C ",0
				CALL PrintStatusChannelA
				CALL PrintStatusChannelB
				CALL PrintStatusChannelC
			LD HL, #100
			LD (PositionXY+1), HL
			CALL PrintString
			DB "PoSITION:",0
			CALL PrintCurrentPosition
					CALL PrintString
					DB "  PLAy MODuLE "
					DB "  CLEAR PATTERNS";#D
					DB "PATTERN :",0
					CALL PrintPatternInposition
			CALL PrintString
			DB "  PLAY pATTERN"
			DB "  CLEAR SAMPLES",#D
			DB "HEIGHT  :",0
			CALL PrintHeigthOfCurrentPosition
					CALL PrintString
					DB "  EDIT SaMPLE "
					DB "  CLEAR IMAGES",#D
					DB "DELAY   :",0
					CALL PrintGlobalDelayValue
						CALL PrintString
						DB "  EDIT iMAGE  "
						DB "  AUTOSCrOLL",0
						CALL PrintAutoScrollStatus
			CALL PrintString
			DB "EDIT.PAT:",0
			CALL PrintCurrentPattern
		CALL PrintString
		DB "  COMPOSER NFO"
		DB "  eNVELOPE ",0
		CALL PrintAutoEnvelopeStatus
					CALL PrintString
					DB "PAT.SIZE:",0
					CALL PrintSizeOfPattern
			CALL PrintString
			db "  SAVE / LOAD "
			DB "  ABOUT TRACKER",0; #0D,0
							LD HL, #700
							LD (PositionXY+1),HL
							LD (ComposerXY+1),HL
							CALL PrintString

txt_ComposerInfo			DB 	"FAST TRACKER RESOURCED ",vMain, vDot, vNol, vRel, vLet, " / ", vDatD1, vDatD2,".",vDatM1, vDatM2, vDatM3, ".", "20", vDatY1, vDatY2, 0

							
							
																		;CALL PrintToneTables	;?? лишннее?		проверить
						LD HL,#47E0
						CALL LineHorizontal												;для имени композиции и автора
				LD HL,#58E0			;закрашиваем имя автора и трака атрибутиком
				LD A,(ComposerInfoColor)
			CALL FillAttrLine
					CALL RedrawPatternNoBeep;щелкаем пагой
				XOR A
				LD (BankMask+1), A
				EI
				HALT
			JP Bank10



;Печатаем название активной таблицы :01-STR/02-175/other-STR
PrintToneTables
			LD A,(WhichToneTable)
			CP 2						;str?													проверить
			JR Z,PrintToneTable175		;go not str
				LD HL,#000E+34			;print st table
				LD (PositionXY+1), HL
					LD HL, ToneTableName_Classic	;странно печатаем))


;------------------------------------------------------------------------------------------------------------------------------исправить весь кусок   проверить
PRTACY				LD D,7
PRTABL					PUSH HL
						PUSH DE
							LD A, (HL)
							RST #10
						POP DE
						POP HL
					INC HL
					DEC D
					JR NZ,PRTABL
					RET

PrintToneTable175		LD HL,#000E+34;print 1.75 table	
						LD (PositionXY+1),HL
							LD HL,ToneTableName_175s		;странно печатаем, проверить
							JR PRTACY
;------------------------------------------------------------------------------------------------------------------------------исправить весь кусок

ToneTableSwapKey					CALL CallToneTableSwaperPrintToneTables	;call from menu;exchange tables calling from keyboard
									JP BackToMainMenu
	
ToneTableSwapPatternEditor			PUSH BC	 ;call from editor
CallToneTableSwaperPrintToneTables	call Beep
									CALL ToneTableSwaper
									LD A,(WhichToneTable)
									XOR 3
									LD (WhichToneTable),A
									jr PrintToneTables

ToneTableSwaper						LD HL,DefaultToneTable		;1750000+ (sand'variant)
									LD DE,ClassicToneTable		;st original (whittaker)
									LD BC,24					;свапаем только первые октавы таблиц (так как таблицы строятся у нас делением)192;216
									call swapbytes

MakeToneTable
		LD HL,DefaultToneTable	;тут будут свапиться таблички DefaultToneTable и ClassicToneTable
		LD DE,ToneTable_Place
make_ft LD B,12					;берем 12 тонов x2
mftr1   PUSH BC
		LD C,(HL)
		INC HL
		PUSH HL
		LD B,(HL)
		PUSH DE
		EX DE,HL
		LD DE,23
		LD A,8
mftr2   SRL B
		RR C
		LD (HL),C
		INC HL
		LD (HL),B
		ADD HL,DE
		DEC A
		JR NZ,mftr2
		POP DE					;tonetable place in DE
		INC DE
		INC DE
		POP HL
		INC HL					;next byte of packed table in HL
		POP BC
		DJNZ mftr1
		ret

SetToneTable2_175					LD A,(WhichToneTable)
									CP 2
									RET Z
									LD A,2					;set 175s
									LD (WhichToneTable),A
									jr ToneTableSwaper

PrintGlobalDelayValue	LD HL, #0424
						LD (PositionXY+1), HL
						LD A, (GlobalDelayInEditor)
						LD DE, #4086	;coords
						JP PrintIncDecValue
PrintCurrentPosition		LD HL, #0124
							LD (PositionXY+1), HL
							LD A, (CurrentPositionInEditor)
							LD DE, #4026
							JP PrintIncDecValue
PrintPatternInposition			LD HL, #0224
								LD (PositionXY+1), HL
								CALL PrintEditedPatternNumber
								LD A, (HL)
								LD DE, #4046
								JP PrintIncDecValue
PrintCurrentPattern			LD HL, #0524
							LD (PositionXY+1), HL
							LD A, (PatternInEditor)
							LD DE, #40A6
							JP PrintIncDecValue
PrintHeigthOfCurrentPosition	LD HL, #0324
								LD (PositionXY+1), HL
								CALL PrintEditedPatternNumber
								INC HL
								LD A,(HL)
								LD DE,#4066
								JP PrintIncDecValue
PrintSizeOfPattern	LD HL,#0624
					LD (PositionXY+1),HL
					LD A,(PatternInEditor)
					CALL GetPatternSize
					LD DE,#40C6
					JP PrintIncDecValue
PrintOctaveValue		LD A,(SelectedOctave)
						ADD A,#31
						LD DE,#4005
						LD HL,BufferAsciiDigs_2bytes
						LD (HL),A
						JP PrintValue3
PrintAutoScrollStatus		LD HL, #0472
							LD (PositionXY+1),HL
							LD HL,AutoscrollStatus
							BIT 7,(HL)
							LD A,#28
							JR Z,auscx
							LD A,#20
auscx						PUSH HL
							RST #10
							POP HL
							PUSH HL
							LD A,(HL)
							AND #7F
							CALL regAtoAsciiCBA
							PUSH BC
							LD A,C
							RST #10
							POP AF
							RST #10
							POP HL
							BIT 7,(HL)
							LD A,#29
							JR Z,auscz
							LD A,#20
auscz						RST #10
							RET
PrintAutoEnvelopeStatus	LD HL,#056F
						LD (PositionXY+1),HL
						LD HL,AutoEnvelopeStatus
						BIT 7,(HL)
						LD A,"("
						JR Z,auenv
						LD A, " "
auenv					PUSH HL
						RST #10
						POP HL
						PUSH HL
						LD A,(HL)
						AND #7F
						LD C,A
						ADD A,A
						ADD A,C
						LD HL,txt_EnvelopeRatio
						CALL AaddHL
						PUSH HL
						LD A,(HL)
						RST #10
						POP HL
						INC HL
						PUSH HL
						LD A,(HL)
						RST #10
						POP HL
						INC HL
						LD A, (HL)
						RST #10
						POP HL
						BIT 7,(HL)
						LD A,")"
						JR Z,auenva
						LD A,#20
auenva					RST #10
						RET
PrintEditedPatternNumber		LD A,(CurrentPositionInEditor)
PATTCUR0						LD L,A
								LD H,0
								ADD HL,HL
								LD DE,PaternsHeigthTable
								ADD HL,DE
								RET





PrintStatusChannelA	LD A,(ChanA_OnOff)
		CALL ABCONOFF
		LD DE,#4018
		CALL PrintValue1
		INC E
		JP PrintValue3
PrintStatusChannelB	LD A,(ChanB_OnOff)
		CALL ABCONOFF
		LD DE,#401B
		CALL PrintValue4
		INC E
		JP PrintValue2
PrintStatusChannelC	LD A,(ChanC_OnOff)
		CALL ABCONOFF
		LD DE,#401D
		CALL PrintValue3
		JP PrintValue1
ABCONOFF	OR A
		LD HL,txt_ABCon
		JR Z, ABCONOF1
		LD HL,txt_ABCoff
ABCONOF1 RET


; SoloModeSwap	CALL SOLOCHANGE		;проверить
				; JP BackToMainMenu
SOLOCHANGE
	call Beep
		LD A,(SoloModeStatus)
		XOR 1
		LD (SoloModeStatus),A
SOLOMODEPRT
SOLP	LD HL, #005A
		LD (PositionXY+1), HL
SOLOPPP LD A,(SoloModeStatus)
		CP 0
		JR Z,SOLP1
		LD A,"+"	;print solo on
		RST #10
		;CALL SOLNF
		;RET
		JR SOLNF
		
SOLP1	LD A,"-"	;print solo off
		RST #10
SOLNF	CALL SoloInEnvSection
		CALL PrintStatusChannelA
		CALL PrintStatusChannelB
		;CALL PrintStatusChannelC								;проверить исправить call ret
		;RET
		JR PrintStatusChannelC

BackToMenuFromPatternEditor
		CALL Beep
	ei
	halt
		LD A,(SoloModeStatus)
		CP 0
		JP Z,BackToMainMenu
		CALL SOLNF
		JP BackToMainMenu



txt_ABCon				DB "  "
txt_ABCoff				DB "()"


;---------------------------------------------------------------------------------------------------НАСТРОЙКИ
MainMenuColors				DB	#07									;MAIN OPTION DrawWindow
							DB	#38									;MAIN OPTION HEADER
WindowColors				DB	#0f									;WINDOWS BACKGND
							DB	#78									;WINDOWS HEADER
SampleImageColors			DB	#07									;SAMPLE & IMAGE EDITOR BACKGND
							DB	#78									;SAMPLE & IMAGE HEADER
ComposerInfoColor			DB	#78									;COMPOSER INFO
DiskMenuColors				DB	#07									;DISK MENU BACKGND
							DB	#78									;DISK MENU HEADER
BorderColor					DB	#00									;BorderColor
							;DB	#78,#17,#04,#06,#06,#43,#44,#00		;проверить есть косяк в цветах тырдоса
PatternKolors				DB	#05,#05								;numbers of strings
							DB	#03,#03,#03							;envelope values
							DB	#07,#07,#07,#06,#06,#06,#04,#04,#04	;channel A 
							DB	#07,#07,#07,#06,#06,#06,#04,#04,#04	;channel B
							DB	#07,#07,#07,#06,#06,#06,#04,#04,#04	;channel C
;PatternKolorEdt				DS	#20,#4f								;edited string

	

;---------------------------------------------------------------------------------------------------БУФЕРЫ ПЛЕЙЕРА и редактора
WhichAdressPatternPlays			DW	#C000
WhichBankPatternPlays			DB	#13

WhichToneTable					DB	2	;1-STRw 2-175s
SoloModeStatus					DB	0	;SOLOMODE O-OFF 1-ON

ImageNumberForEditing			DB	0
SampleNumberForEditing			DB	0

PatternInEditor					DB	0
PatternSizesInEditorTable		DS	32,#40
CurrentPositionInEditor			DB	0

GlobalDelayInEditor				DB	DefineDefaulDelay
PaternsHeigthTable				DS	512,0	;POS=PrintPatternInposition,HEIGHT
CurrentPosition					DB	0		;current pos
PositionsLoop					DB	#FF

SelectedOctave					DB	3		;0=1....3=4....7=8

ChanA_OnOff		DB	0
ChanB_OnOff		DB	0
ChanC_OnOff		DB	0

CurrentHeigth					DB	0	;current height
AutoscrollStatus				DB	1	;81 82... ETC - ON
AutoEnvelopeStatus				DB	0	;0 - OFF 80,81... ON




;---------------------------------------------------------------------------------------------------------------БУФЕРЫ ДЛЯ КОПИПАСТЫ проверить и переместить в банку 14 если получится да и вообще разобраться бы
;PATTBUF							DS	#500,#00	;не целесообразно отдавать столько места под копипаст паттерна
BufferForChannels					DS	#180,#00	;384 байта на канал
BufferForEnvelopeColumn				DS	#80,#00		;128 байт на столбец енвелоп
BufferForImage						DS	#A0,#00		;160 байт длина имеджа без лупа и имени
BufferForImageLoopsAndLength		DB	0,0,0		;3 байта на лупы имеджа и длина					;проверить
BufferForImageName					DS	#10,#20		;16 байт на имя имеджа
BufferForSample						DS	#190,#00	;400 байт на сэмпл без лупа и имени				;проверить
BufferForSampleLoopAndLength		DB	0,0,0		;3 байта лупы и длина сэмпла
BufferForSampleName					DS	#10,#20		;16 байт имени сэмпла
BufferForImagePart					DS	#A0,#00		;160 байт под копипаст куска имаджа
BufferForSamplePart					DS	#190,0		;400 байт по копипаст куска сампла



;----------------------------------------------------------------------------------------------------------------
; ПРОВЕРИТЬ ЭТИ ДВЕ ТАБЛИЧКИ и ПЕРЕДАЛТЬ НА БОЛЕЕ БЕЗОШИБОЧНЫЙ КОД (ВДРУГ Я ТУТ В ПЛЮСИКАХ ОПЕЧАТАЛСЯ??))) (мог, но можно отдельно как было и как стало скомпилить и сравнить)

ImagesAdressesTable		DW	ImagesTable+#0000,ImagesTable+#00a0,ImagesTable+#0140,ImagesTable+#01e0,ImagesTable+#0280,ImagesTable+#0320,ImagesTable+#03c0,ImagesTable+#0460			;#EC00,#ECA0,#ED40,#EDE0,#EE80,#EF20,#EFC0,#F060
						DW	ImagesTable+#0500,ImagesTable+#05a0,ImagesTable+#0640,ImagesTable+#06e0,ImagesTable+#0780,ImagesTable+#0820,ImagesTable+#08c0,ImagesTable+#0960			;#F100,#F1A0,#F240,#F2E0,#F380,#F420,#F4C0,#F560
						DW	ImagesTable+#0a00,ImagesTable+#0aa0,ImagesTable+#0b40,ImagesTable+#0be0,ImagesTable+#0c80,ImagesTable+#0d20,ImagesTable+#0dc0,ImagesTable+#0e60			;#F600,#F6A0,#F740,#F7E0,#F880,#F920,#F9C0,#FA60
						DW	ImagesTable+#0f00,ImagesTable+#0fa0,ImagesTable+#1040,ImagesTable+#10e0,ImagesTable+#1180,ImagesTable+#1220,ImagesTable+#12c0,ImagesTable+#1360			;#FB00,#FBA0,#FC40,#FCE0,#FD80,#FE20,#FEC0,#FF60

SamplesAdressesTable	DW	SamplesTable+#0000,SamplesTable+#0190,SamplesTable+#0320,SamplesTable+#04b0,SamplesTable+#0640,SamplesTable+#07d0,SamplesTable+#0960,SamplesTable+#0af0	;#C200,#C390,#C520,#C6B0,#C840,#C9D0,#CB60,#CCF0
						DW	SamplesTable+#0c80,SamplesTable+#0e10,SamplesTable+#0fa0,SamplesTable+#1130,SamplesTable+#12c0,SamplesTable+#1450,SamplesTable+#15e0,SamplesTable+#1770	;#CE80,#D010,#D1A0,#D330,#D4C0,#D650,#D7E0,#D970
						DW	SamplesTable+#1900,SamplesTable+#1a90,SamplesTable+#1c20,SamplesTable+#1db0,SamplesTable+#1f40,SamplesTable+#20d0,SamplesTable+#2260,SamplesTable+#23f0	;#DB00,#DC90,#DE20,#DFB0,#E140,#E2D0,#E460,#E5F0
						DW	SamplesTable+#2580,SamplesTable+#2710,SamplesTable+#28a0,SamplesTable+#2a30,SamplesTable+#2bc0,SamplesTable+#2d50,SamplesTable+#2ee0,SamplesTable+#3070	;#E780,#E910,#EAA0,#EC30,#EDC0,#EF50,#F0E0,#F270

ImagesLoopTable			;DB	02,00,02,00
						;DS	92,0
						ds	96,0

SamplesLoopTable		DS	96,0







;----------------------------------------------------------------------------------------------------------------
txt_Image						DB	"Image: "
txt_Sample						DB	"Sample: "
txt_Module						DB	"Module: "
txt_VersionFtr					DB	"Fast Tracker v", vMain, vDot, vNol, vRel
NumberImageSampleToSaveLoad		DB	0












;----------------------------------------------------------------------------------------------ИНПУТЕР ТУТ ВВОД СИМВОЛОВ ПЕЧАТАЛКА
;	ld c,length
;	ld hl, addrtarget
;	call Input
Input	LD B, 0
inpnb	CALL INP
IN1		CP #D
		RET Z
		CP  7
		RET Z
		CP  #1F
		RET Z
		CP  8
		JR Z, InputCursorLeft
		CP  9
		JR Z, InputCursorRight
		CP  #C
		JR Z, InputCursorDelete
IN2		CP  #60
		JR NC, inpnb
		CP  #20
		JR C, inpnb
		LD (HL), A
InputCursorRight
		PUSH HL
		PUSH BC
		LD A, (HL)
		LD HL, (PositionXY+1)
		LD (IN4+1), HL
		RST #10
		POP BC
		POP HL
		LD A, B
		INC A
		CP  C
		JR Z, IN3
		LD B, A
		INC HL
		JR inpnb
IN3		PUSH HL
IN4		LD HL, 0
		LD (PositionXY+1), HL
		POP HL
		JR inpnb
InputCursorLeft
		LD A, B
		DEC A
		JP  M, inpnb
		LD B, A
		DEC HL
		CALL IN8
		JR inpnb
InputCursorDelete
		LD A, B
		DEC A
		JP  M, inpnb
		LD B, A
		DEC HL
		LD (HL), #20
		CALL IN8
		PUSH HL
		PUSH BC
		LD A, (HL)
		RST #10
		POP BC
		POP HL
		CALL IN8
		JR inpnb
IN8		LD A, (PositionXY+1)
		SUB 3
		LD (PositionXY+1), A
		RET
INP		PUSH HL
		PUSH BC
		CALL IN6
			SET 3, (IY+#30)
				CALL KeyScaner
			RES 3, (IY+#30)
		PUSH AF
		CALL IN6
		CALL Beep
		POP AF
		POP BC
		POP HL
		RET
IN6		LD BC, (PositionXY+1)
		CALL PM4
			LD HL, ING
			call _A_num_toHL
			;CALL AaddHL	;оптимизируй
			;CALL _HL_toHL
		DEC D
		LD B, 7
IN7		LD A, (DE)
		XOR L
		LD (DE), A
		INC E
		LD A, (DE)
		XOR H
		LD (DE), A
		DEC E
		INC D
		DJNZ	IN7
		RET
ING		DW #7F
		DW #C01F
		DW #F007
		DW #FC01

; CursorLeftRightImageEditor
		; PUSH DE
	; call Beep
		; LD A, (HL)
		; XOR 1
		; LD (HL), A
		; RET


;курсор клавиши
CursorPosAndKeyScanerSampleImageLists	
		CALL CurSamImgLists			;sample list image list
		CALL KeyScaner
		PUSH AF
		CALL CurSamImgLists
		;CALL Beep
		POP AF
		RET






;---------------------------------------------------------------------------------
;курсор клавиши
CursorPosAndKeyScanerMainMenu
		CALL CurMainM				;main menu
		CALL KeyScaner
		PUSH AF
		CALL CurMainM
		;CALL Beep
		POP AF
		RET



BackToMainMenu	CALL CursorPosAndKeyScanerMainMenu
				LD HL, keys_MainMenu
				CALL BankX
				JR NC, BackToMainMenu
				PUSH DE
				LD HL, CurMainM+1
				LD BC, BackToMainMenu
				RET

CallWindowByEnterMainMenu	CALL GetFunction
							LD HL, MainMenuFunctions
							CALL AaddHL
							JP  _HL_toHL_jp_HL_

GetFunction		LD HL,CurMainM+1
				LD A, (HL)
				ADD A, A
				LD C, A
				ADD A, A
				ADD A, C
				INC HL
				ADD A, (HL)
				ADD A, A
				RET

MainMenuFunctions						DW		PositionsEditorWindowBep
										DW		BackToMainMenu
										DW		BackToMainMenu
										DW		BackToMainMenu
										DW		PatternEditorMainMenu_
										DW		BackToMainMenu
											DW		PlaySongFromCurrentPosition
											DW		PlayPattern
											DW		SampleListWindow
											DW		ImageListWindow
											DW		ComposerInfoEditor
											DW		SaveLoadWindow
												DW		ClearPatternsMenu
												DW		ClearSamplesMenu
												DW		ClearImagesMenu
												DW		SetAutoScrollOnOff
												DW		SetEnvelopeOnOf
												DW		AboutAuthorsWindow

;----------------------------------------------------------------------------

SampleListWindow	CALL Bank16
					LD HL,SampleEditorInPageStores
					LD DE,SampleImageEditorWorkPlace
					PUSH DE
					LD BC,SMPEDEND-SampleEditorInPageStores
					JP #33C3
;----------------------------------------------------------------------------
ImageListWindow		CALL Bank14
					LD HL,ImageEditorInPageStores;IMGEDBEG
					LD DE,SampleImageEditorWorkPlace
					PUSH DE
					LD BC,IMGEDEND-ImageEditorInPageStores;MGEDBEG
					JP #33C3




;----------------------------------------------------------------------------
SetEnvelopeOnOf		LD BC, BackToMainMenu
AutoEnvelopeOnOffPatternEditor
					PUSH BC
					call Beep
					LD A,(AutoEnvelopeStatus)
					XOR #80
					LD (AutoEnvelopeStatus), A
					JP PrintAutoEnvelopeStatus

;----------------------------------------------------------------------------
	;display "ComposerInfoEditor =============================", ComposerInfoEditor
ComposerInfoEditor	call Beep
					call anykeypushed
					LD C, #2A
ComposerXY			LD HL, #700
					LD (PositionXY+1), HL
					LD HL, txt_ComposerInfo
					CALL Input
					JP BackToMainMenu

;----------------------------------------------------------------------------
SaveLoadWindow		call Beep
							call WindowFastIndoor
				;CALL ScrStoreToC000bank17
				;CALL Bank1fShadowScreen
			CALL DrawWindow
			DW #4069
			DW #5869
			DW #0B0A ;#0E0A
			DW WindowColors
DSKOPS			LD HL, #0327	;#032A
				LD (PositionXY+1), HL
					CALL PrintString
						DB "SAVE/LOAD MENU",#D,#D
						DW #2680
						DB "LOAD MODULE",#D
						DW #2680
						DB "SAVE MODULE",#D,#D
						DW #2680
tLDSM					DB "LOAD SAMPLE",#D
						DW #2680
tSVSAMP					DB "SAVE SAMPLE",#D,#D
						DW #2680
						DB "LOAD IMAGE",#D
						DW #2680
						DB "SAVE IMAGE",#D,#D
						DW #2680
						DB "DISK DRIVE: ",0
						CALL DRIVEPRT
						EI 
						HALT 
						CALL Bank10
							call anykeypushed	
DISKMENUKEYS		CALL CursorPosAndKeyScanerDiskMenu
					LD HL, keys_SaveLoadMenu
DSKMENU				CALL BankX
					JR NC, DISKMENUKEYS
					PUSH DE
					LD BC, DISKMENUKEYS
					LD HL,  DMCUR+1
					RET


;курсор клавиши
CursorPosAndKeyScanerDiskMenu				
					CALL DMCUR
					CALL KeyScaner
					PUSH AF
					CALL DMCUR
					POP AF
					RET

DRIVEPRT	LD HL,#0E4A
			LD (PositionXY+1), HL
			LD A, (SYS5C00+#119)
			AND 3
			ADD A, #41
			RST #10
			RET

SelectOptionDiskMenu	LD A, (HL)
						ADD A, A
						LD HL, DMOPT
						CALL AaddHL
						JP  _HL_toHL_jp_HL_

ExitSaveLoadMenu		call Beep
						jp WindowFastOutdoor

CursorUpDiskMenu		PUSH BC
					call Beep
						DEC (HL)
						RET P
						INC (HL)
						RET

CursorDownDiskMenu		PUSH BC
					call Beep
						LD A,#6
						CP  (HL)
						RET Z
						INC (HL)
						RET

DiskLetterDiskMenu		PUSH BC
					call Beep
						LD A, (SYS5C00+#119)
						AND 3
						INC A
						AND 3
						LD (SYS5C00+#119), A
						LD (SYS5C00+#F6), A
						LD C, A
						LD A, (SYS5C00+#116)
						AND #FC
						OR  C
						LD (SYS5C00+#116), A
						JP  DRIVEPRT


DMCUR					LD A, 0
						LD HL, DMCURP
						CALL AaddHL
						LD D, (HL)
						LD E, #48
						LD BC, #50FE
						JP Cursoradrcal61xx

DMOPT					DW LoadModuleDiskMenu
						DW SaveModuleDiskMenu
						DW LoadSampleDiskMenu
						DW SaveSampleDiskMenu
						DW LoadImageDiskMenu
						DW SaveImageDiskMenu
						DW DiskLetterDiskMenu
DMCURP					DB 5,6,8,9,#B,#C,#E


;----------------------------------------------------------------------------

ClAlPatLdir	LD HL, ModulePerBank	;#C000
			LD DE, ModulePerBank+1	;#C001
			LD BC, #3BFF							; место с FC00 - не удаляется! этим можно воспользоваться...??
			LD (HL), L
			LDIR
			RET
						
ClearAllPatternsPositions
						LD A, #13					;clr patt 00-11		;12	проверить можно сократить это вот все и ускорить
						CALL SwitchBank_SetToBanker
						call ClAlPatLdir
			; LD HL, ModulePerBank	;#C000
			; LD DE, ModulePerBank+1	;#C001
			; LD BC, #3BFF
			; LD (HL), L
			; LDIR 
						LD A, #10					;clr patt 24-31		; 8 ;можно и 12 паттернов сюда, но вроде проверял что-то не понравилось (размер сонга вроде не понравился)
						CALL SwitchBank_SetToBanker
						call ClAlPatLdir
			; LD HL, ModulePerBank	;#C000
			; LD DE, ModulePerBank+1	;#C001
			; LD BC, #3BFF
			; LD (HL), L
			; LDIR 
						LD A, #11					;clr patt 12-23		;12
						CALL SwitchBank_SetToBanker
						call ClAlPatLdir
; ClAlPatLdir	LD HL, ModulePerBank	;#C000
			; LD DE, ModulePerBank+1	;#C001
			; LD BC, #3BFF
			; LD (HL), L
			; LDIR




												LD HL, PatternSizesInEditorTable ;clr pattsize tbl
												LD B, #20
cleall											LD (HL), #40
												INC HL
												DJNZ	cleall
												
										LD HL, PaternsHeigthTable	;clr pos tbl
										LD DE, PaternsHeigthTable+1
										LD BC, #1FF
										LD (HL), 0
										LDIR
;inits after CLEAR
					LD A, DefineDefaulDelay			;reset tempo
					LD (GlobalDelayInEditor), A
					XOR A							;some resets
					LD (NumberOfString+1),A
					LD (CurrentPositionInEditor),A
					LD (CurrentPosition),A
					LD (PatternInEditor),A
					OR  #FF
					LD (PositionsLoop),A
					RET

ClearAllSamples		CALL Bank16 ;clr samples names
						LD HL, SamplesNamePlace				;#C000									;ИСПРАВИТЬ !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
						LD DE, SamplesNamePlace+1			;#C001
						LD BC, #0200	;-1 ?
						LD (HL),#20
						LDIR 
							LD BC, #31FF	;clr samples
							LD (HL), 0
							LDIR 
								LD HL, SamplesLoopTable   ;clr samples loops
								LD B, #60
CS1								LD (HL), 0
								INC HL
								DJNZ	CS1
								RET

ClearAllImages		CALL Bank14 ;clr images names
						LD HL,ImageNamesTable
						LD DE,ImageNamesTable+1
						LD BC, #0200			;-1 ?			проверить
						LD (HL),#20
						LDIR 
							LD BC, #13FF	;clr images
							LD (HL), 0
							LDIR 
								LD HL, ImagesLoopTable		;clr images loops
								LD B, #60					; проверить
CS2								LD (HL), 0
								INC HL
								DJNZ	CS2
								RET



ClearPatternsMenu	CALL AreYouSureMenu
					CALL ClearAllPatternsPositions
					JP  BackToMainMenu_ReInit

ClearSamplesMenu	CALL AreYouSureMenu
					CALL ClearAllSamples
					JP  BackToMainMenu_ReInit

ClearImagesMenu		CALL AreYouSureMenu
					CALL ClearAllImages
					JP  BackToMainMenu_ReInit

ClearWholeSongData	CALL ClearAllPatternsPositions	;clr PATTS&POS; очищает все сразу после загрузки и детекта модуля
					CALL ClearAllImages				;clr IMAGES
					JP   ClearAllSamples			;clr SAMPLES



;----------------------------------------------------------------------------

CursorLeftMainMenu
		LD A, (HL)
		PUSH BC
			OR  A
			JR NZ, MCUR1
			XOR 2
			JR MCUR2
MCUR1	DEC A
MCUR2	LD (HL), A
		jp Beep;RET

CursorRightMainMenu
		LD A, (HL)
		PUSH BC
			INC A
			CP  3
			JR C, MCUR3
		XOR A
MCUR3	LD (HL), A
		jp Beep;RET

CursorUpMainMenu
		INC HL
		PUSH BC
		LD A, (HL)
			OR  A
			JR NZ, MCUR4
			XOR 5
			JR MCUR5
MCUR4	DEC A
MCUR5	LD (HL), A
		jp Beep;RET

CursorDownMainMenu
		INC HL
		PUSH BC
		LD A, (HL)
			INC A
			CP  6
			JR C, MCUR6
		XOR A
MCUR6	LD (HL), A
		jp Beep;RET

;----------------------------------------------------------------------------
IncreaseValue	CALL GetFunction
				LD HL, incmenutable

incdecback		CALL AaddHL
				CALL _HL_toHL_jp_HL_
				JP  BackToMainMenu

DecreaseValue	CALL GetFunction
				LD HL, decmenutable
				JR incdecback

decmenutable
			DW PositionDecMainMenu
			DW PatternDecMainMenu
			DW HeigthDecMainMenu
			DW DelayDecMainMenu
			DW EditedPatternDecMainMenu
			DW PatternSizeDecMainMenu
			DW #52
			DW #52
			DW #52
			DW #52
			DW #52
			DW #52
			DW #52
			DW #52
			DW #52
			DW AutoscrollStepDecMainMenu
			DW AutoenvValueDecMainMenu
			DW #52

incmenutable
			DW PositionIncMainMenu
			DW PatternIncMainMenu
			DW HeigthIncMainMenu
			DW DelayIncMainMenu
			DW EditedPatternIncMainMenu
			DW PatternSizeIncMainMenu
			DW #52
			DW #52
			DW #52
			DW #52
			DW #52
			DW #52
			DW #52
			DW #52
			DW #52
			DW AutoscrollStepIncMainMenu
			DW AutoenvValueIncMainMenu
			DW #52
;----------------------------------------------------------------------------

AutoEnvelopeSwap
	call Beep
		LD A, (AutoEnvelopeStatus)
		XOR #80
		LD (AutoEnvelopeStatus), A
		CALL PrintAutoEnvelopeStatus
		JP  BackToMainMenu

AutoEnvelopeIncreaseMainMenu
		PUSH BC
		;JP AutoenvValueIncMainMenu
AutoenvValueIncMainMenu
		LD E, 1
auenvz		call Beep
			LD A, (AutoEnvelopeStatus)
			call ascenpm	
			;LD C, A
			;AND #80
			;LD B, A
			;LD A, C
			;AND #7F
		ADD A, E
		AND 7				;3   ;автоенвелопа 3=4, 7=8? 
		OR  B
		LD (AutoEnvelopeStatus), A
		JP  PrintAutoEnvelopeStatus

AutoEnvelopeDecreaseMainMenu
		PUSH BC
		;JP AutoenvValueDecMainMenu
AutoenvValueDecMainMenu
		LD E, #FF
		JR auenvz




;--------------------------------------------
AutoScrollOnOffPatternEditor
				PUSH BC
					call asofpm
					; call Beep
					; LD A,(AutoscrollStatus)
					; XOR #80
					; LD (AutoscrollStatus), A
				JP PrintAutoScrollStatus

SetAutoScrollOnOff
				call asofpm
						; call Beep
						; LD A, (AutoscrollStatus)		;from menu
						; XOR #80
						; LD (AutoscrollStatus), A
				CALL PrintAutoScrollStatus
				JP  BackToMainMenu
asofpm
						call Beep
						LD A, (AutoscrollStatus)		;from menu
						XOR #80
						LD (AutoscrollStatus), A
						ret

AutoScrollIncreaseMainMenu
		PUSH BC
AutoscrollStepIncMainMenu
	call asdipm
			; call Beep
			; LD A, (AutoscrollStatus)
			; LD C, A
			; AND #80
			; LD B, A
			; LD A, C
			; AND #7F
		INC A
		CP  #11
		RET Z
ASCR1	OR B
		LD (AutoscrollStatus), A
		JP PrintAutoScrollStatus

AutoScrollDecreaseMainMenu
		PUSH BC
AutoscrollStepDecMainMenu
			call asdipm
		; call Beep
		; LD A, (AutoscrollStatus)
		; LD C, A
		; AND #80
		; LD B, A
		; LD A, C
		; AND #7F
			DEC A
			RET Z
			JR ASCR1

asdipm		call Beep
			LD A, (AutoscrollStatus)
ascenpm			LD C, A
				AND #80
				LD B, A
				LD A, C
				AND #7F
					ret



;--------------------------------------------
DelayIncreaseMainMenu
		PUSH BC
DelayIncMainMenu
		LD A, (GlobalDelayInEditor)
		INC A
		RET Z
DELAYX	LD (GlobalDelayInEditor), A
	call Beep
		JP  PrintGlobalDelayValue

DelayDecreaseMainMenu
		PUSH BC
DelayDecMainMenu
		LD A, (GlobalDelayInEditor)
		DEC A
			CP  2
			RET Z
			JR DELAYX


NextPatternToEditMainMenu
		CALL EditedPatternIncMainMenu
		JP  BackToMainMenu

PatternNumberIncreasePatEd
			PUSH BC
EditedPatternIncMainMenu
			LD A, (PatternInEditor)
			INC A
		
patttx		AND #1F
			LD (PatternInEditor), A

paatbe		XOR A
			LD (NumberOfString+1),A
			CALL PrintCurrentPattern
			CALL PrintSizeOfPattern
			JP  RedrawPattern;NoBeep

PreviousPatternToEditMainMenu
		CALL EditedPatternDecMainMenu
		JP  BackToMainMenu
		
PatternNumberDecreasePatEd		   ;prev patt
		PUSH BC
EditedPatternDecMainMenu
		LD A, (PatternInEditor)
		DEC A
		JR patttx

PatternBeginDecreasePatEd
		push bc
		jr paatbe
;--------------------------------------------
PatternLengthIncreaseMainMenu
		PUSH BC
PatternSizeIncMainMenu
		LD A, (PatternInEditor)
		CALL GetPatternSize
		INC A
		CP  #41
		JR C, PATSIZX
		LD A, 1
PATSIZX LD (HL), A
		XOR A
		LD (NumberOfString+1),A
		CALL PrintSizeOfPattern
		JP  RedrawPattern;NoBeep

PatternLengthDecreaseMainMenu
		PUSH BC
PatternSizeDecMainMenu
		LD A, (PatternInEditor)
		CALL GetPatternSize
		DEC A
		OR  A
		JR NZ, PATSIZX
		LD A, #40
		JR PATSIZX
;--------------------------------------------
PositionDecMainMenu
	call Beep
		LD HL, CurrentPositionInEditor
		DEC (HL)
POSX	CALL PrintCurrentPosition
		CALL PrintHeigthOfCurrentPosition
		JP  PrintPatternInposition

PositionIncMainMenu
	call Beep
		LD HL, CurrentPositionInEditor
		INC (HL)
		JR POSX
;--------------------------------------------
PatternDecMainMenu
	call Beep
		CALL PrintEditedPatternNumber
		LD A, (HL)
		DEC A
PATDX	AND #1F
		LD (HL), A
		JP  PrintPatternInposition

PatternIncMainMenu
	call Beep
		CALL PrintEditedPatternNumber
		LD A, (HL)
		INC A
		JR PATDX

;--------------------------------------------

HeigthDecMainMenu
	call Beep
		CALL PrintEditedPatternNumber
		INC HL
		DEC (HL)
HIEGX	JP PrintHeigthOfCurrentPosition

HeigthIncMainMenu
	call Beep
		CALL PrintEditedPatternNumber
		INC HL
		INC (HL)
		JR HIEGX
;--------------------------------------------
SoloModeSwap	CALL SOLOCHANGE		;проверить
				JP BackToMainMenu
SoloOnOffPatternEditor
		PUSH BC
		JP SOLOCHANGE

SoloModeManager		LD A,(SoloModeStatus)
					CP 0
					RET Z
					LD HL,CurPattEdtr+1
					LD A, (HL)
					LD E,0
					CP 4
					JR C,SoloInEnvSection
						LD E, 2
						CP #C
						JR C, SoloChanA
						LD E, 8
						CP #14
						JR C, SoloChanB
						LD E, #E
SoloChanC			XOR A
					LD (ChanC_OnOff),A
					CPL
					LD (ChanA_OnOff),A
					LD (ChanB_OnOff),A
					RET
SoloChanB			XOR A
					LD (ChanB_OnOff),A
					CPL
					LD (ChanA_OnOff),A
					LD (ChanC_OnOff),A
					RET
SoloChanA			XOR A
					LD (ChanA_OnOff),A
					CPL
					LD (ChanB_OnOff),A
					LD (ChanC_OnOff),A
					RET
SoloInEnvSection	XOR A
					LD (ChanA_OnOff),A
					LD (ChanB_OnOff),A
					LD (ChanC_OnOff),A
					RET
;--------------------------------------------

ChanelAOnOffPatternEditor	PUSH BC
	call Beep
ChanelAOnOffWhenPlay	LD A, (ChanA_OnOff)
						CPL
						LD (ChanA_OnOff), A
						JP  PrintStatusChannelA

ChanelBOnOffPatternEditor	PUSH BC
	call Beep
ChanelBOnOffWhenPlay	LD A, (ChanB_OnOff)
						CPL
						LD (ChanB_OnOff), A
						JP  PrintStatusChannelB

ChanelCOnOffPatternEditor	PUSH BC
	call Beep
ChanelCOnOffWhenPlay	LD A, (ChanC_OnOff)
						CPL
						LD (ChanC_OnOff), A
						JP  PrintStatusChannelC
;--------------------------------------------



Cursoradrcal61xx
		LD H, #5f;#61			;high ;таблица сгенерированная с адресов 6000-63ff или типа того
		LD L, D
		SLA L
		LD A, (HL)
		INC L
		LD D, (HL)
		DEC D
		INC H
		LD L, E
		ADD A, (HL)
		LD E, A
		EX  DE, HL
		LD A, E
		AND 6
		RRCA
		PUSH HL
		EXX 
		LD B, 7
		POP HL
		LD DE, MCNUML
		ADD A, E
		LD E, A
		JR NC, INFAC4
		INC D
INFAC4	LD A, (DE)
		XOR (HL)
		LD (HL), A
		INC H
		DJNZ	INFAC4
		EXX 
		INC L
		LD A, B
		CP  #FF
		JR NZ, INF6
		DEC L
		LD B, 0
INF6	SRL B
		SRL B
		SRL B
		LD A, B
		OR  A
		JR Z, INF7
		LD E, H
INF8	LD D, 7
INF9	LD A, (HL)
		CPL
		LD (HL), A
		INC H
		DEC D
		JR NZ, INF9
		LD H, E
		INC L
		DJNZ	INF8
INF7	LD B, 7
INF10	LD A, (HL)
		XOR C
		LD (HL), A
		INC H
		DJNZ	INF10
		RET
MCNUML	DW #1F7F
		DW #0107
;--------------------------------------------
CurMainM				LD HL, #0501
						LD D, H
						LD A, L
						ADD A, A
						ADD A, L
						INC D
						LD HL, MainMenuCursorPositions

Cursoradrcal61xxAaddhl	CALL AaddHL
						LD E, (HL)
						INC HL
						CALL _HL_toBC
						JP  Cursoradrcal61xx

MainMenuCursorPositions	DW #C000
						DW #5440
						DW #40FC
						DW #FEA8
						DB #48
;--------------------------------------------
CurSamImgLists		LD A, 0					;КУРСОР в Листах самплов и имеджей
					ADD A, 8
					LD D, A
					LD E, #18
					LD BC, #C0FC			;параметры курсора
					JP  Cursoradrcal61xx
;--------------------------------------------

;курсор в паттерн едиторе
CurPattEdtr			LD A, 4						;начальная позиция курсора редактирования
					LD D, #F
					LD L, A
					ADD A, A
					ADD A, L
					LD HL, PattEditCursorPositions
					JR Cursoradrcal61xxAaddhl
PattEditCursorPositions;----------------ENV
;для паттернов
;env
		db #0e,#fc,#00
		db #14,#f0,00
		db #1a,#c0,00
		db #20,#00,0
;chanA
		db #2a,#FC,#0F	;C-X

;	db #36,#fc,0			;позиция октавы количество

		db #40-2,#fc,0	;DATA
		db #46-2,#F0,00
		db #4C-2,#c0,00
		db #52-2,#0,00
		db #5C-4,#00,00	;COM
		db #62-4,#fC,00
		db #68-4,#f0,0



;chanB
		db #72,#Fc;------------------B cursors note
		db #0f

;		db #72+#c	;			;позиция октавы количество
;		db #fc		;
;		db 0		;

		db #86,#FC,00
		db #8c,#F0
		db 00,#92
		db #C0,00
		db #98,00
		db 00
		db #A0
		db #00,#00
		db #A6,#fc
		db 00
		db #ac
		db #f0
		db 00


;chanC
		db #ba,#fc;------------------C cursors note
		db #10-4

;		db #ba+#0c			;позиция октавы количество
;		db #fc
;		db #0+4

		db #CC+2,#fc,00
		db #d2+2,#f0
		db 00,#D8+2
		db %11000000,0
		db #de+2,#00
		db 00,#E8
		db 0,0
		DW #FCEE
		DW #F400
		DW #F0
		DW #FA
		DW #F600
		DW #FC





;---------------------------------------------------------------------------------------------------------
;курсор клавиши
CursorPosAndKeyScanerPositionEditor	
		CALL POSLST
		CALL KeyScaner
		PUSH AF
		CALL POSLST
		;CALL Beep
		POP AF
		RET




PositionsEditorWindowBep	call Beep
PositionsEditorWindow		call WindowFastIndoor
								CALL DrawWindow
								DW #40Ea-#40
								DW #58ea-#40		;			#58E7
								DW #1109			;	размер высота и ширина
								DW WindowColors
		;						DB 0
						LD HL, #052c;#072a	;#724
						LD (PositionXY+1), HL
						CALL PrintString
						DB "POS PAT:HGT",0
						CALL PrintPositionsPattHgtsInfo
						CALL Bank10
							call anykeypushed		
POSITIONMENU			CALL CursorPosAndKeyScanerPositionEditor
						LD HL, keys_PositionMenu
						CALL BankX
						JR NC, POSITIONMENU
						PUSH DE
						LD HL,  POSLST+1
						LD BC, POSITIONMENU
						LD DE, POSM1
						RET




 ;display "GoToPositionUnderCursorPositionEditor==========",GoToPositionUnderCursorPositionEditor
GoToPositionUnderCursorPositionEditor
		CALL POSMV
		LD (CurrentPositionInEditor), A
ExitFromPositionEditor
		call Beep
		CALL ScrRestoreFromC000bank1F
		CALL PrintCurrentPosition
		CALL PrintPatternInposition
		CALL PrintHeigthOfCurrentPosition
		jp WindowFastOutdoor_norest

ClearValuePositionEditor
		PUSH BC
		PUSH DE
		CALL POSMV
		JR NC, POV0
		INC HL
POV0	LD (HL), 0
		RET

IncreaseValuePositionEditor
		PUSH BC
		PUSH DE
		CALL POSMV
		JR C, POV1
		LD A, (HL)
		INC A
		AND #1F
		LD (HL), A
		RET
POV1	INC HL
		INC (HL)
		RET
		
DecreaseValuePositionEditor
		PUSH BC
		PUSH DE
		CALL POSMV
		JR C, POV2
		LD A, (HL)
		DEC A
		AND #1F
		LD (HL), A
		RET
POV2	INC HL
		DEC (HL)
		RET

SetBeginOfPositionList
		PUSH BC
		call Beep
		LD A, (POSP1+1)
		INC HL
		ADD A, (HL)
		LD C, A
		LD A, (PositionsLoop)
		CP  C
		RET C
		LD A, C
		LD (CurrentPosition), A
		JP  PrintPositionsPattHgtsInfo

SetEndOfPositionList
		PUSH BC
		call Beep
		LD A, (POSP1+1)
		INC HL
		ADD A, (HL)
		LD HL, CurrentPosition
		CP  (HL)
		RET C
		LD (PositionsLoop), A
		JP  PrintPositionsPattHgtsInfo

CursorDownPositionEditor
		PUSH BC
		call Beep
		INC HL
		LD A, (HL)
		CP  #F
		JR Z, POD
		INC (HL)
		RET

POD		LD HL,  POSP1+1
		LD A, (HL)
		CP  #F0
		RET Z
		INC (HL)
		JP  PrintPositionsPattHgtsInfo

CursorUpPositionEditor
		PUSH BC
		call Beep
		INC HL
		LD A, (HL)
		OR  A
		JR Z, POU
		DEC (HL)
		RET

POU		LD HL,  POSP1+1
		LD A, (HL)
		OR  A
		RET Z
		DEC (HL)
		JP  PrintPositionsPattHgtsInfo

PageUpPositionEditor
		PUSH BC
		LD A, (POSP1+1)
		OR  A
		RET Z
		SUB #10
		JR NC, POPU
		XOR A
POPU	LD (POSP1+1), A
		JP  PrintPositionsPattHgtsInfo_bep

PageDownPositionEditor
		PUSH BC
		LD A, (POSP1+1)
		CP  #F0
		RET NC
		ADD A, #20
		JR NC, POPD
		XOR A
POPD	SUB #10
		LD (POSP1+1), A
		JP  PrintPositionsPattHgtsInfo_bep

CursorLeftRightPositionEditor
		PUSH BC
		call Beep
		LD A, (HL)
		XOR 1
		LD (HL), A
		RET

POSMV	LD HL,  POSLST+1
		LD A, (HL)
		RRCA
		PUSH AF
		INC HL
		LD A, (POSP1+1)
		ADD A, (HL)
		LD E, A
		LD L, A
		LD H, 0
		ADD HL, HL
		LD BC, PaternsHeigthTable
		ADD HL, BC
		POP AF
		LD A, E
		RET


; ;курсор клавиши
; CursorPosAndKeyScanerPositionEditor	
		; CALL POSLST
		; CALL KeyScaner
		; PUSH AF
		; CALL POSLST
		; ;CALL Beep
		; POP AF
		; RET

POSLST	LD HL, 0			; проверить - сюда брайт
		LD A, H
		ADD A, 7		;8 ;делаем позицию курсора выше на знкомест
		LD D, A
		LD A, L
		ADD A, A
		ADD A, L
		LD HL, POSM0
		JP  Cursoradrcal61xxAaddhl

		;  pos  xx len pos xx len
POSM0	db #72,#fc,#08,#8a,#fc,#08
;POSM1	DB #7B
POSM1		call Beep
			ld a,e		;db #7b
POS1		PUSH AF
			LD A, (POSLST+2)
			ADD A, 7						;8			; координаты новых значений 
			LD B, A
			LD C, #b						; 9			; pos text coords когда меняем
			CALL CoordToScr
			EX  DE, HL
			POP AF
			CALL PrintPositionsPattHgtsLoops
			JP  PrintPositionsPattHgtsValues

PrintPositionsPattHgtsInfo_bep
			call Beep
PrintPositionsPattHgtsInfo
			LD DE, #40eb			;40cb;#480b	; позиция текста в редакторе позиций
POSP1		LD BC, 		#1000		;в Б количество строк
POSP2		PUSH BC
			PUSH DE
			LD A, C
			CALL PrintPositionsPattHgtsLoops
			CALL PrintPositionsPattHgtsValues
			POP DE
			CALL DeScr
			POP BC
			INC C
			DJNZ	POSP2
			RET

;----------------------------------POSITION MENU VALUES PRINT---
PrintPositionsPattHgtsValues	
		LD HL, BufferAsciiDigs_2bytes
		CALL	PrintValue4		;print
		CALL	PrintValue1		;position
		CALL	PrintValue2		;number
		CALL	PrintValue2		;" "
		CALL	PrintValue3		;print
		CALL	PrintValue4		;pattern
		CALL	PrintValue1		;number
		CALL	PrintValue2		;":"
		CALL	PrintValue3		;print
		CALL	PrintValue4 	;height
		jp		PrintValue1		;CALL PrintValue1		;value
								;RET

PrintPositionsPattHgtsLoops
		LD HL, BufferAsciiDigs_2bytes
		PUSH DE
		PUSH AF
		CALL CurrentStringNumberToAscii
		POP AF
		PUSH HL
		LD L, A
		LD H, 0
		ADD HL, HL
		LD DE, PaternsHeigthTable
		ADD HL, DE
		EX  DE, HL
		LD HL, CurrentPosition
		CP  (HL)
		LD C, #20				;" "
		JR NZ, POSLP1
		LD C, #2F				;"/"
		INC HL
		CP  (HL)
		JR NZ, POSLP2
		LD C, #3C				;"<"
		JR POSLP2
POSLP1	INC HL
		CP  (HL)
		JR NZ, POSLP2
		LD C, #5C				;"\"
POSLP2	POP HL
		LD (HL), C
		INC HL
		LD A, (DE)
		INC DE
		CALL CurrentStringNumberToAscii
		LD (HL), #3A			;":"
		INC HL
		LD A, (DE)
		CALL CurrentStringNumberToAscii
		POP DE
		RET



PrintString			EX  (SP), HL
					CALL PrintStringrProcRst
					EX  (SP), HL
					RET

PrintStringrProcRst	LD A, (HL)
					OR  A
					RET Z
					CP  #80
					JR NC, MENPR1
					PUSH HL
					RST #10
					POP HL
MENPR0				INC HL
					JR PrintStringrProcRst
MENPR1				LD DE, MENPR0
					PUSH DE
					SUB #80
					JR Z, MENPR2
					RET
MENPR2				INC HL
					LD A, (HL)
					PUSH HL
					LD HL,  PositionXY+1
					ADD A, (HL)
					LD (HL), A
					POP HL
					RET

MENUPRT		PUSH HL
			LD HL, MPRT2
			LD (SYS5C00+#51), HL	;CURCHL - Address of information used for input and output
			POP HL
			RET
MPRT2		DW MPPRRT   ;!
MPPRRT		CP  #20
			JR C, PM0D
			CALL PrintLetterChars
				jp MENPRX
				;CALL MENPRX
				;RET

			
PM0D		LD HL,  PositionXY+1
			CP  #D
			RET NZ
			LD (HL), 0
			INC HL
			INC (HL)
			RET


MENPRX		LD HL,  PositionXY+1
			LD A, 3
			ADD A, (HL)
			CP  #7C
			JR C, menpri
			INC HL
			INC (HL)
			DEC HL
			XOR A
menpri		LD (HL), A
			RET




AboutAuthorsWindow
						call Beep
							call WindowFastIndoor
			CALL DrawWindow
			DW #40A3
			DW #58A3
			DW #0918;#0A18
			DW WindowColors
	;		DB #FF
		LD HL,#051A-8
		LD (PositionXY+1),HL
		CALL PrintString

		DB "FAST TRACKER RESOURCED ",vMain, vDot, vNol, vRel, vLet, #D,#D
		DW #1080
		DB "ENGINE BY ORION/DR & SAND/MhM",#D,#d
		DW #1080
		DB "CODE BY SAND/MhM & ORION/DR",#D,#D,#d
		DW #1080
		DB "(C) 1998 DIGITAL REALITY",#D
		DW #1080
		DB "(C) 2018, 2024 MAYhEM",#0

						call Bank10
							call anykeypushed
							call KeyScaner;WaitAnyKey
						call Beep
						jp WindowFastOutdoor

AreYouSureMenu
			call Beep
												call WindowFastIndoor

			CALL DrawWindow
			DW #40C7
			DW #58C7
			DW #040F
			DW WindowColors
		;	DB #FF
			LD HL,#0632
			LD (PositionXY+1),HL
			CALL PrintString
			DB "WARNING!",#0
			LD HL,#0928
			LD (PositionXY+1),HL
			CALL PrintString
			DB "yES, YOU SURE?",#0
												CALL Bank10						;выводим на экран что хотим быстро
AUSKEYW				;CALL anykey
					;JR NZ, AUSKEYW
				call anykeypushed
AUSKEY				XOR A
					IN A,(#FE)
					CPL
					AND #1F
					JR Z,AUSKEY
					LD A,#DF
					IN A,(#FE)
					AND #10
					JP Z,Beep
						call Beep
												jp WindowFastOutdoor

;----

PrintLetterChars
		CP  #61
		PUSH AF
		JR C, PM1
		SUB #20
PM1		LD L, A
		LD H, 0
		ADD HL,HL
		ADD HL,HL
		ADD HL,HL
		LD DE,FONT-256
		ADD HL,DE
		EXX

PositionXY
		LD BC, #800
		CALL PM4
		LD H, #5e;#60	;high byte table
		EXX 
		LD B, 5
		LD C, A
PM3		LD A, (HL)
		INC L
		OR  C
		EXX 
		LD L, A
		LD A, (DE)
		AND C
		OR  (HL)
		LD (DE), A
		INC L
		INC E
		LD A, (DE)
		AND B
		OR  (HL)
		LD (DE), A
		INC D
		DEC E
		EXX 
		DJNZ	PM3
		POP AF
		RET C
		LD A, #F8
		OR  C
		EXX 
		INC D
		LD L, A
		LD A, (DE)
		AND C
		OR  (HL)
		LD (DE), A
		INC L
		INC E
		LD A, (DE)
		AND B
		OR  (HL)
		LD (DE), A
		EXX 
		RET
PM4		LD H, #5f;#61		;high byte table
		LD A, B
		ADD A, A
		LD L, A
		LD A, (HL)
		INC L
		LD D, (HL)
		INC H
		SLA C
		LD L, C
		ADD A, (HL)
		LD E, A
		LD A, C
		AND 7
		INC L
		LD C, (HL)
		INC H
		LD B, (HL)
		RET


PrintPatternStringToScreenText
;1=467
;2=659
;3=659
;4=424
		LD HL, BufferAsciiDigs_2bytes
	;	LD C, %10000000
	;	CALL DrawVerticalLine
		CALL PrintValue4;3		;number of string
		CALL PrintValue1;4		;

		CALL PrintValue1;4;1;		;envelope values;2
		CALL PrintValue2;1;2;		;				;3
		CALL PrintValue3;2;3;		;				;4
		CALL PrintValue4;3;4;		;				;1
	inc e

		CALL PrintValue3;2;1;3		;note with octave
		CALL PrintValue4;3;2;4		;
		CALL PrintValue1;4;3;1		;
		CALL PrintValue1		;sample number
		CALL PrintValue2		;envelope shape
		CALL PrintValue3		;image number
		CALL PrintValue4		;volume
	inc e
		CALL PrintValue4;2;3		;command
		CALL PrintValue1;3;4		;value
		CALL PrintValue2;4;1		;of comand
	inc e
		CALL PrintValue3;2;1;3		;note with octave
		CALL PrintValue4;3;2;4		;
		CALL PrintValue1;4;3;1		;
		CALL PrintValue1		;sample number
		CALL PrintValue2		;envelope shape
		CALL PrintValue3		;image number
		CALL PrintValue4		;volume
	inc e
		CALL PrintValue4;2;3		;command
		CALL PrintValue1;3;4		;value
		CALL PrintValue2;4;1		;of comand
	inc e
		CALL PrintValue3;2;1;3		;note with octave
		CALL PrintValue4;3;2;4		;
		CALL PrintValue1;4;3;1		;
		CALL PrintValue1		;sample number
		CALL PrintValue2		;envelope shape
		CALL PrintValue3		;image number
		CALL PrintValue4		;volume
	inc e
		CALL PrintValue4;2;3		;command
		CALL PrintValue1;3;4		;value
		jr PrintValue2;4;1		;of comand
		;LD C, %00000001
		;jr  DrawVerticalLine

; DrawVerticalLine
		; LD B, D
		; EX  DE, HL
		; LD A, C
		; OR  (HL)
		; LD (HL), A
		; INC H
		; LD A, C
		; OR  (HL)
		; LD (HL), A
		; INC H
		; LD A, C
		; OR  (HL)
		; LD (HL), A
		; INC H
		; LD A, C
		; OR  (HL)
		; LD (HL), A
		; INC H
		; LD A, C
		; OR  (HL)
		; LD (HL), A
		; INC H
		; LD A, C
		; OR  (HL)
		; LD (HL), A
		; INC H
		; LD A, C
		; OR  (HL)
		; LD (HL), A
		; INC H
		; LD A, C
		; OR  (HL)
		; LD (HL), A
		; EX  DE, HL
		; LD D, B
		; RET
;DrawVerticalLinesLists
	;ld de,#4900					;fix рисование линий в окнах листинга сэмплов
	;ld c,%10000000
	;call DrawVerticalLine
	;ld de,#491f					;fix рисование линий в окнах листинга сэмплов
	;ld c,%00000001
	;jr DrawVerticalLine


PrintIncDecValue
				CALL CHNGA
				LD HL, BufferAsciiDigs_2bytes
				LD (HL), A
				INC HL
				LD (HL), C
				INC HL
				LD (HL), B
				LD HL, BufferAsciiDigs_2bytes
				CALL PrintValue1
				CALL PrintValue2
				JP  PrintValue3

PrintValue1
		LD A, (HL)
		INC HL
		PUSH HL
		PUSH DE
		CALL GetCharFromFont
		INC D
		INC E
		LD A, (BC)
		INC C
		OR  7
		LD L, A
		LD A, (DE)
		AND 3
		OR  (HL)
		LD (DE), A
		INC D
		LD A, (BC)
		INC C
		OR  7
		LD L, A
		LD A, (DE)
		AND 3
		OR  (HL)
		LD (DE), A
		INC D
		LD A, (BC)
		INC C
		OR  7
		LD L, A
		LD A, (DE)
		AND 3
		OR  (HL)
		LD (DE), A
		INC D
		LD A, (BC)
		INC C
		OR  7
		LD L, A
		LD A, (DE)
		AND 3
		OR  (HL)
		LD (DE), A
		INC D
		LD A, (BC)
		INC C
		OR  7
		LD L, A
		LD A, (DE)
		AND 3
		OR  (HL)
		LD (DE), A
		POP DE
		POP HL
		INC E
		RET
PrintValue2
		LD A, (HL)
		INC HL
		PUSH HL
		PUSH DE
		CALL GetCharFromFont
		INC D
		LD A, (BC)
		INC C
		OR  4
		LD L, A
		LD A, (DE)
		AND #FC
		OR  (HL)
		LD (DE), A
		INC E
		INC L
		LD A, (DE)
		AND #F
		OR  (HL)
		LD (DE), A
		DEC E
		INC D
		LD A, (BC)
		INC C
		OR  4
		LD L, A
		LD A, (DE)
		AND #FC
		OR  (HL)
		LD (DE), A
		INC E
		INC L
		LD A, (DE)
		AND #F
		OR  (HL)
		LD (DE), A
		INC D
		DEC E
		LD A, (BC)
		INC C
		OR  4
		LD L, A
		LD A, (DE)
		AND #FC
		OR  (HL)
		LD (DE), A
		INC E
		INC L
		LD A, (DE)
		AND #F
		OR  (HL)
		LD (DE), A
		DEC E
		INC D
		LD A, (BC)
		INC C
		OR  4
		LD L, A
		LD A, (DE)
		AND #FC
		OR  (HL)
		LD (DE), A
		INC E
		INC L
		LD A, (DE)
		AND #F
		OR  (HL)
		LD (DE), A
		DEC E
		INC D
		LD A, (BC)
		INC C
		OR  4
		LD L, A
		LD A, (DE)
		AND #FC
		OR  (HL)
		LD (DE), A
		INC E
		INC L
		LD A, (DE)
		AND #F
		OR  (HL)
		LD (DE), A
		POP DE
		POP HL
		INC E
		RET
PrintValue3
		LD A, (HL)
		INC HL
		PUSH HL
		PUSH DE
		CALL GetCharFromFont
		INC D
		LD A, (BC)
		INC C
		OR  2
		LD L, A
		LD A, (DE)
		AND #F0
		OR  (HL)
		LD (DE), A
		INC E
		INC L
		LD A, (DE)
		AND #3F
		OR  (HL)
		LD (DE), A
		DEC E
		INC D
		LD A, (BC)
		INC C
		OR  2
		LD L, A
		LD A, (DE)
		AND #F0
		OR  (HL)
		LD (DE), A
		INC E
		INC L
		LD A, (DE)
		AND #3F
		OR  (HL)
		LD (DE), A
		INC D
		DEC E
		LD A, (BC)
		INC C
		OR  2
		LD L, A
		LD A, (DE)
		AND #F0
		OR  (HL)
		LD (DE), A
		INC E
		INC L
		LD A, (DE)
		AND #3F
		OR  (HL)
		LD (DE), A
		DEC E
		INC D
		LD A, (BC)
		INC C
		OR  2
		LD L, A
		LD A, (DE)
		AND #F0
		OR  (HL)
		LD (DE), A
		INC E
		INC L
		LD A, (DE)
		AND #3F
		OR  (HL)
		LD (DE), A
		DEC E
		INC D
		LD A, (BC)
		INC C
		OR  2
		LD L, A
		LD A, (DE)
		AND #F0
		OR  (HL)
		LD (DE), A
		INC E
		INC L
		LD A, (DE)
		AND #3F
		OR  (HL)
		LD (DE), A
		POP DE
		POP HL
		INC E
		RET
PrintValue4
		LD A, (HL)
		INC HL
		PUSH HL
		PUSH DE
		CALL GetCharFromFont
		INC D
		LD A, (BC)
		INC C
		LD L, A
		LD A, (DE)
		AND #C0
		OR  (HL)
		LD (DE), A
		INC D
		LD A, (BC)
		INC C
		LD L, A
		LD A, (DE)
		AND #C0
		OR  (HL)
		LD (DE), A
		INC D
		LD A, (BC)
		INC C
		LD L, A
		LD A, (DE)
		AND #C0
		OR  (HL)
		LD (DE), A
		INC D
		LD A, (BC)
		INC C
		LD L, A
		LD A, (DE)
		AND #C0
		OR  (HL)
		LD (DE), A
		INC D
		LD A, (BC)
		INC C
		LD L, A
		LD A, (DE)
		AND #C0
		OR  (HL)
		LD (DE), A
		POP DE
		POP HL
		RET


GetCharFromFont	LD L, A
				LD H, 0
				ADD HL, HL
				ADD HL, HL
				ADD HL, HL
				LD BC, FONT-256
				ADD HL, BC
				LD C, L
				LD B, H
				LD H, #5e;60	;high byte table
				RET


DrawWindow
		EX  (SP), HL
		LD DE,  WI1+1
		LDI
		LDI
		LD DE,  WINKOLOR+1
		LDI
		LDI
		LD A, (HL)
		INC HL
		LD (WK2+1), A
		LD (WI2+2), A
		LD (WI8+1), A
		LD (WI10+2), A
	;	LD (WI12+2), A
		LD (WK7+1), A
		LD A, (HL)
		INC HL
		LD (WI5+1), A
		LD (WK5+1), A
		LD E, (HL)
		INC HL
		LD D, (HL)
		INC HL
		LD A, (DE)			
		
		INC DE
		LD (WK4+1), A		; цвет 1
		LD A, (DE)
		LD (WK1+1), A		; цвет 2
		
		LD A, (HL)
		;INC HL			;убираем лишний маркео ФФ или 00
		;LD LX, A
		EX  (SP), HL
WI1		LD	HL, #4000
		PUSH HL
		LD E, L
		LD A, 7
WI2		LD BC, #1E00
		LD (HL), C
		INC L
WI3		LD (HL), C
		INC L
		DJNZ	WI3
		LD (HL), C
		LD L, E
		INC H
		DEC A
		JP  NZ, WI2	;готовим бэк для заголовка (очищаем)
		LD A, (WI2+2)
		LD B, A
		LD C, #FF
		LD (HL), #ff;#7F
		INC L
WI4		LD (HL), C
		INC L
		DJNZ	WI4		;отчерчиваем линю под заголовком
		LD (HL), #ff;#FE
		POP HL
		CALL HlScrWin

WI5		LD B, #16		;22;верхняя линия окна? очищаем прямоугольник
WI6		PUSH BC
		PUSH HL
		LD DE, #800
		LD C, L
WI7		LD (HL), 0	;#80
		INC L
WI8		LD B, #1E		;30
WI9		LD (HL), E
		INC L
		DJNZ	WI9

		LD (HL), 0	;1
		LD L, C
		INC H
		DEC D
		JP  NZ, WI7
		POP HL			;отрисовали два сегмента линий слева и справа
		POP BC
		CALL HlScrWin
		DJNZ	WI6		;размножили линии

		LD E, L
		LD A, 7
WI10		LD BC, #1E00
			LD (HL), 0;		#80
			INC L
WI11		LD (HL), C
			INC L
			DJNZ	WI11
			LD (HL), 0;1
			LD L, E
			INC H
			DEC A
			JP  NZ, WI10	;дорисовали боковые линии в нижнем сегменте окна

;WI12	LD BC, #1EFF
;		LD (HL), C
;		INC L
;WI13	LD (HL), C
;		INC L
;		DJNZ	WI13	;отрисовали нижнюю горизонтальную линию окна

		LD (HL), C
WINKOLOR	LD HL, #5800
WK1		LD A, #45		;цвет 1
		LD DE, #20
		LD C, L
WK2		LD B, #1E
		LD (HL), A
		INC L
WK3		LD (HL), A
		INC L
		DJNZ	WK3		;расскрасили заголовок (шапку) окна
		LD (HL), A		;докрасили последний байт
		LD L, C
		ADD HL, DE
WK4		LD A, #68		;цвет 2
WK5		LD B, #16
		INC B
WK6		PUSH BC
		LD C, L
		LD (HL), A
		INC L
WK7		LD B, #1E
WK8		LD (HL), A
		INC L
		DJNZ	WK8		;закрасили сегмент окна
		LD (HL), A
		EX  AF, AF'
		;LD A, LX;		убираем лишний маркео ФФ или 00
		;OR  A			;убираем лишний маркео ФФ или 00
				;JR Z, WK9
				;INC L
				;LD A, 1;(WKV1)	;это для тени
				;LD (HL), A
WK9		LD L, C
		EX  AF, AF'
		ADD HL, DE
		POP BC
		DJNZ	WK6		;закрасили все окно
		;LD A, LX		;убираем лишний маркео ФФ или 00
		;OR  A		;убираем лишний маркео ФФ или 00
		ret		;RET Z			;если надо то дорисовываем тень снизу
				;LD A, (WK7+1)	;вот это тень снизу
				;ADD A, 2
				;LD B, A
				;LD A, 1;(WKV1)	;attr тени
;WK10			;INC L
				;LD (HL), A
				;DJNZ	WK10
				;RET
HlScrWin LD A, L
		ADD A, #20
		LD L, A
		RET NC
		LD A, H
		ADD A, 8
		LD H, A
		RET



PrintInfoOfSamplesImagesCatalogue
							LD HL, BufferAsciiDigs_2bytes
							CALL SILP1			;print number (letter)	;6 символов
							CALL SILP1			;print part of name		;6 символов
							CALL SILP1			;print part of name		;6 символов
							CALL SILP1			;print (len) EMPty		;6 символов
							CALL PrintValue4	;print empTy			;6 символов
							JP  PrintValue1		;print emptY			;6 символов
SILP1					CALL SILP2
SILP2					CALL PrintValue4
						CALL PrintValue1
						CALL PrintValue2
						JP  PrintValue3

PrintSectionOfImage
		LD HL, BufferAsciiDigs_2bytes	;проверить
	;	LD C, #80
	;	CALL DrawVerticalLine
		CALL PrintValue4
		CALL PrintValue1
		CALL PrintValue2
		;LD C, 8
		;CALL DrawVerticalLine
		CALL PrintValue2
		;LD C, 8
		;CALL DrawVerticalLine
		CALL PrintValue2
		CALL PrintValue3
		CALL PrintValue4
IMED1	CALL PrintValue1
		;LD C, 2
		;CALL DrawVerticalLine
		CALL PrintValue1
		;LD C, 2
		;CALL DrawVerticalLine
		CALL PrintValue1
		CALL PrintValue2
		CALL PrintValue3
		;LD C, #20
		;CALL DrawVerticalLine
		CALL PrintValue3
		;LD C, #20
		;CALL DrawVerticalLine
		LD A, E
		OR  #1F
		LD E, A
		;LD C, 1
		ret;JP  DrawVerticalLine

PrintSectionOfSample
		LD HL, BufferAsciiDigs_2bytes;											проверить
			LD C, #80
		;	CALL DrawVerticalLine
		CALL PrintValue4
		CALL PrintValue1
		CALL PrintValue2
			;;inc hl						; номера сэмплов 00 а не 000 ! исправлять примерно так
			;;call PrintValue4
			;;call PrintValue1

			;LD C, 8
			;CALL DrawVerticalLine
		CALL PrintValue2
			;LD C, 8;#A
			;CALL DrawVerticalLine
		LD A, (HL)							;тут (громкость)
		INC HL
		PUSH HL
		CALL gradsamp
		POP HL
		LD C, #FA
		CALL gralsampz
		LD A, D
		AND #7F
		CP  #50
		JR NZ, SMED1
				LD A, #E7			;проверить
				CP  E
				JR NZ, SMED1
			; PUSH DE	; тут был баг с рисованием последней линии секции сэмпла
			; LD A, D
			; OR  7
			; LD D, A
			; OR  #FF
			; LD (DE), A
			; POP DE
SMED1	CALL PrintValue1
		CALL PrintValue2
			;LD C, 8;#A
			;CALL DrawVerticalLine
		LD A, (HL)
		INC HL
		CP  #10
		JR NC, SMED2
		PUSH HL
		CALL gradsamp
		INC E
		LD HL, SGF1
		LD B, 4
		CALL gralsampx
		POP HL
		JR SMED3

SMED2	PUSH HL				;вторая часть индикатора нойза
		SUB #10
		PUSH AF
		LD HL, SGF3
		LD B, 5;6
			LD C, D
			;LD A, (DE)		;выводит индикатор
			;OR  3
			;LD (DE), A
			INC D
SMED4		LD A, (DE)
			AND #FE
			OR  (HL)
			LD (DE), A
			INC D
			DJNZ	SMED4
			;LD A, (DE)
			;OR  3
			;LD (DE), A
		LD D, C
		INC HL
		INC E
		LD HL, SGF2
		LD B, 4
		CALL gralsampx
		POP AF
		CALL gradsamp
		POP HL

SMED3	LD C, #F8
		CALL gralsampz

		LD A, D
		AND #7F
		CP  #50
		JR NZ, SMED5
				LD A, #F1		;проверить
				CP  E
				JR NZ, SMED5
			;PUSH DE			;тут был баг с рисованием нижней секции сэмпла
			;LD A, D
			;OR  7
			;LD D, A
			;OR  #FF
			;LD (DE), A
			;POP DE
SMED5	CALL PrintValue2		;print from noise valeu 	o+12o
		CALL PrintValue3
		CALL PrintValue4
		CALL PrintValue1
		CALL PrintValue2
			;LD C, 8
			;CALL DrawVerticalLine
		CALL PrintValue2		;print tone value 	o+1234o					проверить маски!!!! путаница с ними....вроде исправил
		CALL PrintValue3
		CALL PrintValue4
		CALL PrintValue1
		CALL PrintValue2
		CALL PrintValue3
		CALL PrintValue4
		INC E						;пробел
			;LD C, #80
SMED6		;CALL DrawVerticalLine
		CALL PrintValue4		;print env value	o+123o
		CALL PrintValue1
		CALL PrintValue2
		CALL PrintValue3
		CALL PrintValue4
		CALL PrintValue1
			;LD C, 1
			ret;JP  DrawVerticalLine
gradsamp
		LD B, A
		ADD A, A
		ADD A, A
		ADD A, B
		LD HL, SGF0
		CALL AaddHL
		LD B, 5;6
		LD C, D
				;LD A, (DE)
				;OR  3
				;LD (DE), A
		INC D
SMP1	LD A, (DE)
		AND #FE
		OR  (HL)
		LD (DE), A
		INC D
		DJNZ	SMP1
				;LD A, (DE)
				;OR  3
				;LD (DE), A
		LD D, C
		INC HL
		INC E
		LD B, 4
		JP  gralsampx

SGF2	DW #FFFF			;
		DW #FFFF

SGF0	DB	2				;спрайтики громкости в сэмплере
SGF1	db %00000000,%00000000,%00000000,%00000000	;1
		DB	3
		db %11000000,%00000000,%00000000,%00000000	;1
		DB	3
		db %11110000,%00000000,%00000000,%00000000	;2
		DB	3
		db %11111100,%00000000,%00000000,%00000000	;3
		DB	3
		db %11111111,%00000000,%00000000,%00000000	;4
		DB	3
		db %11111111,%11000000,%00000000,%00000000	;5
		DB	3
		db %11111111,%11110000,%00000000,%00000000	;6
		DB	3
		db %11111111,%11111100,%00000000,%00000000	;7
		DB	3
		db %11111111,%11111111,%00000000,%00000000	;8
		DB	3
		db %11111111,%11111111,%11000000,%00000000	;9
		DB	3
		db %11111111,%11111111,%11110000,%00000000	;a
		DB	3
		db %11111111,%11111111,%11111100,%00000000	;b
		DB	3
		db %11111111,%11111111,%11111111,%00000000	;c
		DB	3
		db %11111111,%11111111,%11111111,%11000000	;d
		DB	3
		db %11111111,%11111111,%11111111,%11110000	;e
SGF3	DB	3
		db %11111111,%11111111,%11111111,%11111100	;f

gralsampx
		OR  #FF
glsx	LD C, D
		;LD (DE), A
		INC D
		LD A, (HL)
		INC HL
		LD (DE), A
		INC D
		LD (DE), A
		INC D
		LD (DE), A
		INC D
		LD (DE), A
		INC D
		LD (DE), A
		INC D
		;LD (DE), A
		;INC D
		;OR  #FF
		;LD (DE), A
		LD D, C
		INC E
		DJNZ	glsx
		DEC E
		RET
gralsampz
		LD B, D
		EX  DE, HL
		LD A, C
		AND (HL)
		LD (HL), A
		INC H
		LD A, C
		AND (HL)
		LD (HL), A
		INC H
		LD A, C
		AND (HL)
		LD (HL), A
		INC H
		LD A, C
		AND (HL)
		LD (HL), A
		INC H
		LD A, C
		AND (HL)
		LD (HL), A
		INC H
		LD A, C
		AND (HL)
		LD (HL), A
		INC H
		LD A, C
		AND (HL)
		LD (HL), A
		INC H
		LD A, C
		AND (HL)
		LD (HL), A
		EX  DE, HL
		LD D, B
		RET




; SMCA								;проверить удалить - это не используется вроде
										; LD B, #10	;
; WINPRT4									PUSH BC	;
										; PUSH HL	;
										; LD A, (HL)		;
										; RST #10		;
										; POP HL		;
										; INC HL		;
										; POP BC		;
										; DJNZ	WINPRT4;
										; RET				;
; WINPRT1								PUSH AF
										; INC A
										; CALL regAtoAsciiCBA
										; LD A, C
										; PUSH BC
										; RST #10
										; POP AF
										; RST #10
										; LD A,#20 ;" "
										; RST #10
; WINNPRL 								LD A,#28		;"("
										; RST #10
										; POP AF
										; CP  9
										; JR C, WINPRT2
										; ADD A, 7
; WINPRT2									ADD A, #31
										; RST #10
										; LD A,#29		;")"
										; RST #10
										; RET

;-------------------------------------------------------------											переместить к буферам	проверить
;это буффер для разных текстов
BufferAsciiDigs_2bytes			DB 0,0				;"  "			;NU
txt_PatternStringEnvelope		DB 0,0,0,0			;"    "		;ENVE
txt_PatternStringNoteOct		DB 0,0,0			;"   "		;C-4	;на метку с октавой зачемто ссылается имедж редактор, возможно отголоски демоверсии - проверить
								DB 0,0,0			;"   "		;123
usedbyimged						DB 0,0,0,0			;"    "		;4-image, COM	;зачемто ссылается имедж редактор, возможно отголоски демоверсии - проверить
								DB 0,0,0			;"   "		;c-4
								DB 0,0,0,0,0,0,0	;"       "	;123 4567
								DB 0,0,0			;"   "		;c-4
								DB 0,0,0,0,0,0,0	;"       "	;123 4567
						DB 0,0,0					;нули для чего? проверить ;пусть остануться  хотя вроде не используются никем
;--------------------------------------------------------------




	display "redraw pattern = ", RedrawPattern
RedrawPattern				CALL Beep
RedrawPatternNoBeep			LD A, (PatternInEditor)
							CALL GetPatternSizeBankAddr
							CALL SwitchBank_SetToBanker



;проверить сюда вставлем расскраска ))))				(отсюда лучше убрать!) (да не, пох... все нормально и не критично вообще)
PatternColors
			push hl
			push af
			ld hl, PatternKolors
			LD DE, #5900
			LD B,#12	;8
PAKOB		PUSH HL
			CALL Ldi32
			POP HL
			DJNZ PAKOB
			; ld de,#59e0	
			; ld hl,PatternKolorEdt
			; call Ldi32
			LD HL,#59E0			;закрашиваем имя автора и трака атрибутиком
			LD A,#4f
			CALL FillAttrLine
			POP AF
			POP HL


				LD DE, #4800
				LD HX, 0
NumberOfString	LD BC, #1000
PLI1			PUSH BC
				PUSH HL
				PUSH DE
				LD B, C
				LD C, HX
				CALL SNUM0
				LD LX, A
				POP DE
				CALL PrintPatternStringToBuff
				CALL PrintPatternStringToScreen
				LD A, HX					;????
	;			CP  8						;
	;			JR NZ, PLI3					; косяк ? не помню что закоменчено ниже
;					LD B, #10
;					LD HL, #59E0			;позиция курсора паттерн едитора
;PLI2				LD A, (HL)
;					OR  #40
;					LD (HL), A
;					INC L
;					LD A, (HL)
;					OR  #40
;					LD (HL), A
;					INC L
;					DJNZ	PLI2
PLI3			CALL DeScr
				POP HL
				POP BC
				INC HX
				DJNZ	PLI1
				RET



PrintPatternStringToBuff	PUSH DE
							LD A, LX
							CALL regAtoAsciiCBA
							LD (BufferAsciiDigs_2bytes), BC
							LD A, LX
							CALL CalculateStringOfPattern
							LD A, (HL)
							CALL HexDigitToAsciiCode_X0
							LD C, A
							LD A, (HL)
							INC HL
							CALL HexDigitToAsciiCode_0X
							LD B, A
							LD (txt_PatternStringEnvelope), BC
							LD A, (HL)
							CALL HexDigitToAsciiCode_X0
							LD C, A
							LD A, (HL)
							INC HL
							CALL HexDigitToAsciiCode_0X
							LD B, A
							LD (txt_PatternStringEnvelope+2), BC
							PUSH IX
							PUSH HL
							POP IX
							LD DE, txt_PatternStringNoteOct
							CALL EDRE2
							LD BC, 6
							ADD IX, BC
							CALL EDRE2
							LD BC, 6
							ADD IX, BC
							CALL EDRE2
							POP IX
							POP DE
							RET

PrintPatternStringToScreen		PUSH DE
								CALL PrintPatternStringToScreenText
								;CALL PrintPatternStringToScreenAttrs
								POP DE
								RET



	display "SNUM0 = ",SNUM0		

SNUM0	LD E, #40
		LD A, C
		CP  7
		JR C, SNUM1
		SUB 7
		ADD A, B
SNUM2	CP  E
		RET C
		SUB E
		JR SNUM2
SNUM1	LD A, 7
		SUB C
		DEC E
		LD C, B
		LD B, A
SNUM3	DEC C
		JP  P, SNUM4
		LD C, E
SNUM4	DJNZ	SNUM3
		LD A, C
		RET
; PatternColoring		LD A, LX					;проверить и удалить
					; AND 3
					; LD A, (MusicEditorColor)
					; LD E, A
					; RET NZ
					; LD A, LX
					; AND #F
					; LD A, (MusicEditorStep16Color)
					; LD E, A
					; RET Z
					; LD A, (MusicEditorStep4Color)
					; LD E, A
					; RET

; PrintPatternStringToScreenAttrs	CALL PatternColoring					;проверить и удалить
								; LD D, E
								; DI 
								; LD (SCATX+1), SP
								; LD A, HX
								; ADD A, A
								; LD HL, PatternAttributesAdresesTable
								; CALL AaddHL
								; LD A, (HL)
								; INC HL
								; LD H, (HL)
								; LD L, A
								; LD SP, HL
								; PUSH DE
								; PUSH DE
								; PUSH DE
								; PUSH DE
								; PUSH DE
								; PUSH DE
								; PUSH DE
								; PUSH DE
								; PUSH DE
								; PUSH DE
								; PUSH DE
								; PUSH DE
								; PUSH DE
								; PUSH DE
								; PUSH DE
								; PUSH DE
; SCATX							LD SP, #5FD8
								; RET
	display "print line = ",EDRE2
EDRE2					   ;PRINT LINE
		LD A, (IX+0)
		LD L, A
		LD H, 0
		ADD HL, HL
		CALL AaddHL
		LD BC, NotesOctavesPrintableTable
		ADD HL, BC
		LDI
		LDI
		LDI
		LD A, (IX+1)
		CALL DotsAsZeros
			LD (DE), A
			INC DE
			LD A, (IX+2)
			LD C, A
			RRCA
			RRCA
			RRCA
			RRCA
			AND #F
			CALL DotsAsZeros
		LD (DE), A
		INC DE
		LD A, (IX+3)
		CALL DotsAsZeros
			LD (DE), A
			INC DE
			LD A, C
			AND #F
			CALL DotsAsZeros
		LD (DE), A
		INC DE
		LD A, (IX+4)
		CALL DotsAsZeros
			LD (DE), A
			INC DE
			LD A, (IX+5)
			LD C, A
			CALL HexDigitToAsciiCode_X0
			LD (DE), A
			INC DE
			LD A, C
			CALL HexDigitToAsciiCode_0X
			LD (DE), A
			INC DE
			RET
;точки вместо незаданных значений (были нули до этого)
DotsAsZeros		or a					;	CP 0					;notes
				JR NZ,NODOTS			;   etc
				LD A,"."				;	точки вместо нулей
				RET						;
NODOTS		ADD A,#30
			CP  #3A
			RET C
			ADD A,7
			RET

					DW	txt_NotesOctaves1
					DW	txt_NotesOctaves2
					DW	txt_NotesOctaves3
					DW	txt_NotesOctaves4
					DW	txt_NotesOctaves5
					DW	txt_NotesOctaves6
					DW	txt_NotesOctaves7
NotesOctavesTable	DW	txt_NotesOctaves8
tLOKEY				DB	"zsxdcvgbhnjm"						;пианино
tHIKEY				DB	"ZSXDCVGBHNJM"
					;db	"q2w3er5t6y7u"
					;db "Q W ER T Y U"
						

NotesOctavesPrintableTable		DB	"---"									;#00
txt_NotesOctaves1				DB	"C-1C#1D-1D#1E-1F-1F#1G-1G#1A-1A#1B-1"	;#01-#0c
txt_NotesOctaves2				DB	"C-2C#2D-2D#2E-2F-2F#2G-2G#2A-2A#2B-2"	;#0d-#18
txt_NotesOctaves3				DB	"C-3C#3D-3D#3E-3F-3F#3G-3G#3A-3A#3B-3"	;#19-#24
txt_NotesOctaves4				DB	"C-4C#4D-4D#4E-4F-4F#4G-4G#4A-4A#4B-4"	;#25-#30
txt_NotesOctaves5				DB	"C-5C#5D-5D#5E-5F-5F#5G-5G#5A-5A#5B-5"	;#31-#3c
txt_NotesOctaves6				DB	"C-6C#6D-6D#6E-6F-6F#6G-6G#6A-6A#6B-6"	;#3d-#48
txt_NotesOctaves7				DB	"C-7C#7D-7D#7E-7F-7F#7G-7G#7A-7A#7B-7"	;#49-#54
txt_NotesOctaves8				DB	"C-8C#8D-8D#8E-8F-8F#8G-8G#8A-8A#8B-8"	;#55-#60
NOTE9							DB	"                                    "	;#61-#6c				;Не Трогать! - возникают проблемы с R-- (оставить для резерва)
RRR								DB	"R--","SND"								;#6d, #6e				;не трогать тоже

txt_EnvelopeRatio		DB	"1:13:41:21:43:15:22:13:2"	;расположение сделал как надо

ToneTableName_Classic	DB	"CLASSIC"
ToneTableName_175s		DB	"1.75MHZ"


								;  0     1     2     3     4     5     6    7     8      9     10   11
								; 12    13    14    15    16    17    18    19    20     21    22   23
								; 24    25    26    27    29    30    31
PatternsAdresMap			DW	#C000,#C500,#CA00,#CF00,#D400,#D900,#DE00,#E300,#E800,#ED00,#F200,#F700			;F700+0500			;адресация паттернов в памяти таблица
PatternsPages_13_11_10		DB	#13,#11,#10																		; банки паттернов 
							DB	0

PatternStrings_0_63_table	DW #00					;first pattern string = 00
							DW #14
							DW #28
							DW #3C
							DW #50
							DW #64
							DW #78
							DW #8C
							DW #A0
							DW #B4
							DW #C8
							DW #DC
							DW #F0
							DW #104
							DW #118
							DW #12C
							DW #140
							DW #154
							DW #168
							DW #17C
							DW #190
							DW #1A4
							DW #1B8
							DW #1CC
							DW #1E0
							DW #1F4
							DW #208
							DW #21C
							DW #230
							DW #244
							DW #258
							DW #26C
							DW #280
							DW #294
							DW #2A8
							DW #2BC
							DW #2D0
							DW #2E4
							DW #2F8
							DW #30C
							DW #320
							DW #334
							DW #348
							DW #35C
							DW #370
							DW #384
							DW #398
							DW #3AC
							DW #3C0
							DW #3D4
							DW #3E8
							DW #3FC
							DW #410
							DW #424
							DW #438
							DW #44C
							DW #460
							DW #474
							DW #488
							DW #49C
							DW #4B0
							DW #4C4
							DW #4D8
							DW #4EC					;last pattern string = 63



 display "RECLS==========================", RECLS
RECLS	
		;display "RECLS",RECLS
		DI					;переместить использует имедж и сэмпл листы для зануления при скроллах 	Удалить?.... не надо... ну или переделать
		LD (RCLS4+1), SP
		LD (RCLS2+1), SP
		CALL Bank14			;1C
		LD SP, SPRCL
		LD HL, 0
		LD B, L
RCLS1	PUSH HL			;8 пушей	очищаем с E600 по д600 (снизу вверх) bank 1C.... ЗАЧЕМ? для очистки буфера с D600-E600 там хранится скопипащеный спрайт (используется ТОЛЬКО! при переключении окон... )
		PUSH HL
		PUSH HL
		PUSH HL
		PUSH HL
		PUSH HL
		PUSH HL
		PUSH HL
		DJNZ	RCLS1	; ГДЕ ЗАДАЕТСЯ БЦ??? в Л

RCLS2	LD SP, stack-4		;#5FE2
		CALL			Bank17
		LD SP, HL
		LD B, L
RCLS3	PUSH HL					;пустой заход? банк 1F
		PUSH HL
		PUSH HL
		PUSH HL
		DJNZ	RCLS3

RCLS4	LD SP, stack-4		;#5FE2
		JP	Bank10




	display "second ++++++++++++++++++++++++++++++++++++++++++++++++++++",RestoreLineFromF900downstring
RestoreLineFromF900downstring	;проверить все эти скроллеры и лишнее убрать
		CALL Bank17
		LD HL, #F900
		LD DE, #51E0
		CALL Ldi32
		LD HL, #FA00
		LD DE, #52E0
		CALL Ldi32
		LD HL, #FB00
		LD DE, #53E0
		CALL Ldi32
		LD HL, #FC00
		LD DE, #54E0
		CALL Ldi32
		LD HL, #FD00
		LD DE, #55E0
		JP  Ldi32

RestoreLineFromF900upstring
		CALL Bank17
		LD HL, #F900		;отрисовывем наш "спрайт"-строку  по линиям (5 пиксельных линий и 32 символа)
		LD DE, #4900
		CALL Ldi32
		LD HL, #FA00
		LD DE, #4A00
		CALL Ldi32
		LD HL, #FB00
		LD DE, #4B00
		CALL Ldi32
		LD HL, #FC00
		LD DE, #4C00
		CALL Ldi32
		LD HL, #FD00
		LD DE, #4D00
		JP  Ldi32

;RestoreFiveLinesOfSprite_and_rollAttrsDown
			;jp RestoreLineFromF900downstring	;проверить исправить (это теперь лишний переход)

;RestoreFiveLinesOfSprite_and_rollAttrsUp
			;jp RestoreLineFromF900upstring		;проверить исправить (это теперь лишний переход)

; PrintPatternStringToScreenTextF800bank17		
			; CALL Bank17							;проверить и удалить (двигает аттрибутикиснизу вверх)
			; LD DE, #F800
			; CALL PrintPatternStringToScreenText
			; CALL Bank10										; проверить
			; RET

; PrintPatternStringToScreenTextF800bank17
PrintPatternStringToScreenTextF800bank17
			CALL Bank17
			LD DE, #F800
			CALL PrintPatternStringToScreenText
			jp Bank10	;CALL Bank10												; проверить
			;RET


StoreLinesFromScrToBank14_C900_up2down
		DI 						;скроллер листинга сэмплов и имаджей - скроллятся 5 строк иp редактора сэмплов - это точно оставляем
		LD A, #14
		CALL SwitchBank

		LD (SCLDIS+1), SP
		LD SP, SSP1
		JR SCRLDI

 display "FIRST++++++++++++++++++++++++++++++++++++++++",StoreLinesFromScrToBank14_C900_down2up
StoreLinesFromScrToBank14_C900_down2up
		DI				  		;scroll INC pattern pos
		LD A,#14
		CALL SwitchBank

		LD (SCLDIS+1),SP
		LD SP,SSP2
SCRLDI	LD A,#4B				;scroll INC/DEC pattern pos
SCLDI1	LD DE,ScrollSpriteStore
SCLDI2	POP HL
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI

		DEC A
		JP NZ,SCLDI2
SCLDIS  LD SP,0
		CALL Banker
		RET


;SCSMDN
RePrintRemainig15StringsOfPattern_up2down
		DI
		LD A, #14
		CALL SwitchBank
		LD (SCXSP+1), SP
		LD SP, SSP2
		JR SCXS1
RePrintRemainig15StringsOfPattern_down2up
;SCSMUP
;SCXUP	
		DI 
		LD A, #14
		CALL SwitchBank
		LD (SCXSP+1), SP
		LD SP, SSP1
SCXS1	LD A, #4B			;75 линий "спрайта" - это 15 строк фонтом высотой 5 пикселей
SCXS2	LD HL,ScrollSpriteStore
SCLDI3	POP DE
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		DEC A
		JP  NZ, SCLDI3
SCXSP	LD SP, 0
		CALL Banker
		RET

CalculateNumberOfDownString
		LD HL, (WhichAdressPatternPlays)
		LD A, (WhichBankPatternPlays)
		CALL SwitchBank_SetToBanker
		LD A, (NumberOfString+1)
		LD B, A
		LD C, #F
		CALL SNUM0
		LD LX, A
		JP  PrintPatternStringToBuff
CalculateNumberOfUppestString
		LD HL, (WhichAdressPatternPlays)
		LD A, (WhichBankPatternPlays)
		CALL SwitchBank_SetToBanker
		LD A, (NumberOfString+1)
		LD B, A
		LD C, 0
		CALL SNUM0
		LD LX, A
		JP  PrintPatternStringToBuff

SSP1	DW #4900									;80 линий;					 используем это
		DW #4A00
		DW #4B00
		DW #4C00
		DW #4D00
SSP2	DW #4920									;75 линий
		DW #4A20
		DW #4B20
		DW #4C20
		DW #4D20
		DW #4940
		DW #4A40
		DW #4B40
		DW #4C40
		DW #4D40
		DW #4960
		DW #4A60
		DW #4B60
		DW #4C60
		DW #4D60
		DW #4980
		DW #4A80
		DW #4B80
		DW #4C80
		DW #4D80
		DW #49A0
		DW #4AA0
		DW #4BA0
		DW #4CA0
		DW #4DA0
		DW #49C0
		DW #4AC0
		DW #4BC0
		DW #4CC0
		DW #4DC0
		DW #49E0
		DW #4AE0
		DW #4BE0
		DW #4CE0
		DW #4DE0
		DW #5100
		DW #5200
		DW #5300
		DW #5400
		DW #5500
		DW #5120
		DW #5220
		DW #5320
		DW #5420
		DW #5520
		DW #5140
		DW #5240
		DW #5340
		DW #5440
		DW #5540
		DW #5160
		DW #5260
		DW #5360
		DW #5460
		DW #5560
		DW #5180
		DW #5280
		DW #5380
		DW #5480
		DW #5580
		DW #51A0
		DW #52A0
		DW #53A0
		DW #54A0
		DW #55A0
		DW #51C0
		DW #52C0
		DW #53C0
		DW #54C0
		DW #55C0
		DW #51E0
		DW #52E0
		DW #53E0
		DW #54E0
		DW #55E0




;БИБЛИОТЕКА БУДЕТ ЗДЕСЬ
;------------------------------------------------------------------------------ПАМЯТЬ БАНКИ И ТД
BANK00					LD A, 0											;ТАК
						JR SwitchBank_SetToBanker						;И
BANK00LD				LD A, 0											;ДОЛЖНО
						JR SwitchBank_SetToBanker						;БЫТЬ
Bank1fShadowScreen		LD A, #1F
						JR SwitchBank_SetToBanker
Bank14					LD A, #14
						JR SwitchBank_SetToBanker
Bank16					LD A, #16
						JR SwitchBank_SetToBanker
Bank17					LD A, #17
						JR SwitchBank_SetToBanker
Bank10					LD A, #10
						JR SwitchBank_SetToBanker




	display "BANKER = ",Banker
Banker						LD A, #10
SwitchBank_SetToBanker		LD (Banker+1), A

SwitchBank					PUSH BC
							LD BC, #7FFD
BankMask					OR 0				;бывает либо 8 либо 0 (00001000 или 00000000)
							OUT (C), A
							POP BC
							RET

BankX							PUSH AF
								LD A, #14
								CALL SwitchBank
								POP AF
								LD C,A
BANKA							LD A,(HL)
								OR A
								JR Z,BANKB
								INC HL
								CP C
								SCF
								JR Z,BANKC
								INC HL
								INC HL
								JR BANKA

BANKB								PUSH AF
									CALL Banker
									POP AF
									RET

BANKC									PUSH AF
										CALL _HL_toDE
										CALL Banker
										POP AF
										RET

WindowFastIndoor								CALL ScrStoreToC000bank17		;быстрыйвход
												CALL Bank1fShadowScreen			;в окно
												EI 								;
												HALT	
												ret

WindowFastOutdoor								CALL ScrRestoreFromC000bank1F	;;быстрый выход
WindowFastOutdoor_norest						EI 								;
												HALT 							;
												CALL Bank10						;из 
												JP  BackToMainMenu				;окна


ScrStoreToC000bank17			CALL Bank17
								LD HL, #4000;+#800
								LD DE, #C000;+#800
								LD BC, #1B00;-#800
								JP	#33C3

ScrRestoreFromC000bank1F		CALL Bank1fShadowScreen
								LD HL, #C000;+#800
								LD DE, #4000;+#800
								LD BC, #1B00;-#800
								LDIR
								RET

ScrFromDB00to4000bank17				LD HL, #DB00+#800
									LD DE, #4000+#800
									LD BC, #1B00-#800
									LDIR
									ret

ScrFrom4000toDB00bank17				LD HL, #4000+#800
									LD DE, #DB00+#800
									LD BC, #1B00-#800
									LDIR
									ret

											

;-------------------------------------------------------------------------
swapbytes				LD A,(DE)
						LDI
						DEC HL
						LD (HL),A
						INC HL
						JP PE,swapbytes
						RET

SignatureChecker			LD A, (DE)
							CP  (HL)
							INC HL
							INC DE
							RET NZ
							DJNZ	SignatureChecker
							RET


_HL_toBC	LD C, (HL)
			INC HL
			LD B, (HL)
			RET

_HL_toDE	LD E, (HL)
			INC HL
			LD D, (HL)
			RET

_HL_toHL_jp_HL_
			CALL _HL_toHL
			JP (HL)


_A_num_toHL	call AaddHL
_HL_toHL	LD A, (HL)
			INC HL
			LD H, (HL)
			LD L, A
			RET

AaddHL		ADD A, L
			LD L, A
			RET NC
			INC H
			RET

HLx32		add hl,hl
HLx16		add hl,hl
			add hl,hl
			add hl,hl
			add hl,hl
			ret

regAtoAsciiCBA		LD BC, #0A2F
atocba				INC C
					SUB B
					JR NC, atocba
					ADD A, #3A
					LD B, A
					RET

CHNGA				LD BC, #2F64
CHG1				INC B
					SUB C
					JR NC, CHG1
					ADD A, C
					PUSH BC
					CALL regAtoAsciiCBA
					POP AF
					RET

PosNeg				RLCA
					RLCA
					RLCA
					SRA A
					SRA A
					SRA A
					RET

SignPositiveNegativeInAreg
			OR  A
			LD C, "+"
			RET P
			NEG
			LD C, "-"
			RET

;выводит енвелопу в самплеедиторе
DecimalSignedInABCregs
			CALL SignPositiveNegativeInAreg
			LD (HL), C
			INC HL
CurrentStringNumberToAscii
			CALL CHNGA
			LD (HL), A
			INC HL
			LD (HL), C
			INC HL
			LD (HL), B
			INC HL
			RET

;данная печаталка вызывается всего несколько раз...(при выводе длины модуля, или оверфлове)
Decimal65535max	ex de,hl
				push hl
				ld l,c
				ld h,b
				ld bc,#2710		;10000
				call decdigg
				jr hd4096
;эта тоже (в редакторе самплов и в распечатке free: в трдос меню)
Decimal4096max	EX  DE, HL
				PUSH HL
				LD L, C
				LD H, B
hd4096			LD BC, #3E8		;1000
				CALL decdigg
				LD BC, #64		;100
				CALL decdigg
				LD BC, #A		;10
				CALL decdigg
				LD A, L
				ADD A, #30
				LD (DE), A
				INC DE
				POP HL
				EX  DE, HL
				RET
decdigg			LD A, #2F
				OR  A
decdigj			INC A
				SBC HL, BC
				JR NC, decdigj
				ADD HL, BC
				LD (DE), A
				INC DE
				RET

;выводит енвелопу и команды
HexDigitToAsciiCode_X0	RRCA
						RRCA
						RRCA
						RRCA
HexDigitToAsciiCode_0X	AND #F
						ADD A,#90			;hex to ascii
						DAA 
						ADC A,#40
						DAA 
						CP #30		;если ascii код это Ноль	проверить
						RET NZ		;то
						LD A,"."	;печатаем точки
						RET

;------------------------------------------------------------------тут будет ГРАФИКА
ClearScreenAndAttrs
		ld hl,#5800
		ld de,#5801
		ld bc,#2ff
		ld (hl),l
		ldir
		ld hl,#4000
		ld de,#4001
		ld bc,#17ff
		ld (hl),l
		ldir
		ret

Ldi32	LDI
		LDI
		LDI
		LDI
		LDI
		LDI
Ldi26	LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		LDI
		RET

					
SetBrightCursor
		LD L, H			;подсветка линии брайтом в зависимости от положения курсора
		LD H, 0
		call HLx32
		LD A, H
		ADD A, #59		;рисуем тут
		LD H, A						
		LD A, (HL)		;запомнили ПОД курсором hl=attraddr; a=attr
		XOR #48			;заксорили
FillAttrLine	
fial	LD B,#20					
coatr	LD (HL),A
		INC L
		DJNZ coatr
		RET					
LineHorizontal
		ld a,#ff
		jr fial


		; LD BC,#20FF	;HL=coords	;b-lenght in bytes, c-FF; hl-addr in scr
; linho	LD (HL),C
		; INC L
		; DJNZ linho
		; RET
					

;BorderFlash
	; LD A,(BorderColor)
	; PUSH AF
	; XOR 1
	; ei
	; halt
	; OUT (#FE),A
	; halt
	; halt
	; POP AF
	; OUT (#FE), A
	; di
	; RET



CoordToScr
		LD A,B
		AND #18
		OR #40
		LD H,A
		LD A,B
		AND 7
		RRCA
		RRCA
		RRCA
		OR C
		LD L,A
		RET

DeScr	LD A, E
		ADD A, #20
		LD E, A
		RET NC
		LD A, D
		ADD A, 8
		LD D, A
		RET


;------------------------------------------------------------------------------------БИПЕР
	display "BEEP = ", Beep
Beep	LD BC, #0418	;1018			; проверить громкость бипера
		LD A, (BorderColor)
		XOR C
		OUT (#FE), A
bee1	DJNZ	bee1
		XOR C
		OUT (#FE), A
		RET
;-----------------------------------------------------ОПРОСНИК КЛАВИШЬ КЛАВИАТУРА КЕЙБОРДА
KeyScaner	XOR A
			LD HL,  SYS5C00+8	;последняя нажатая
			LD (HL), A
KS1			EI
			HALT
			OR  (HL)
			JR Z, KS1
			CP  #20
			JR NZ, ksz
			LD A, #FE
			IN  A, (#FE)
			RRA
			LD A, #20
			JR C, ksz
			LD A, #1F
ksz			LD (HL), 0
			RET

anykey		XOR A
			IN  A, (#FE)
			CPL
			AND #1F
			RET

anykeypushed
			call anykey
			jr nz,anykeypushed
			ret

key_Break	LD A, #FE		;BREAK (CS+SPACE) and EDIT MODE (CS+1)
			IN  A, (#FE)
			RRA		 ;1
			RET C
			LD A, #7F
			IN  A, (#FE)
			RRA		 ;SPC
			RET NC
			LD A, #F7
			IN  A, (#FE)
			RRA		 ;CS
			RET
;БИБЛИОТЕКА ЗАКОНЧИЛАСЬ






















;курсор клавиши
CursorPosAndKeyScanerInEditor
		CALL CurPattEdtr
		CALL KeyScaner
		PUSH AF
		CALL CurPattEdtr
		POP AF
		RET





PatternEditorMainMenu_
		call Beep
	ei
	halt
	call anykeypushed
	
PatternEditorMainMenu
		CALL SoloModeManager
		CALL CursorPosAndKeyScanerInEditor
		LD HL, keys_PatternEditor
		CALL BankX
			LD HL,  CurPattEdtr+1				;позиция по иксу в паттерн едиторе
			JR NC, ED1
			XOR A
			LD BC, PatternEditorMainMenu
			PUSH DE
			RET
ED1		LD A, (WhichBankPatternPlays)
		CALL SwitchBank_SetToBanker
							LD DE, PatternEditorMainMenu
							PUSH DE
							LD A, (HL)										;в HL позиция курсора в редакторе паттернов
							SUB 4											;если это не энвелопа, то это нота-едитор
							JP  NC, NoteColumnEditor						;ага! нота!
					CALL EnvColumnEditor
					RET C
		LD D, A
		LD E, (HL)
		CALL GetMomentMusicUnderCursor
		LD A, D
		LD B, #F0
		SRL E
		JR C, ED2
		RLCA 
		RLCA 
		RLCA 
		RLCA 
		LD B, #F
ED2		LD C, A
		LD D, 0
		ADD HL, DE
		LD A, (HL)
		AND B
		OR  C
		LD (HL), A
		JP  RePlayStringWhenEdit

; env    note data             note data            note data

; 0 1  (2) 3 4   567      (8) 9 a   bcd      (E) #F#10 #11#12#13  позиция в паттерне?
;0000  C-2 3344  567      C-8 99AA  BCD      C-e 0f10   command
;0123  #4  5678  9ab      #c  def10 111213   #14 15161718 192021  позиция курсора

NoteColumnEditor
					OR  A
					LD E, A
					LD B, 2										;2	мы в зоне ноты первого канала?
					JR Z, GetKeysNotesOctavesEtc				;идем в GetKeysNotesOctavesEtc
							LD B, 8										;
							CP  8;+1										;мы в зоне ноты второго канала?
							JR Z, GetKeysNotesOctavesEtc				;идем в GetKeysNotesOctavesEtc
									LD B, #E									;
									CP  #10;+2										;
									JP  NZ, DataAndCommsCollumnsKeysEditor		;если мы уже не в зоне ноты третьего канала то уходим на редактор даты, иначе идем в GetKeysNotesOctavesEtc
																				;октаву будем править здесь ^^^^^^^^^^^^^^^^

GetKeysNotesOctavesEtc
					LD A, C
					LD D,0		 ;set "---"									;00=нет ноты
					CP "l"		 ;"l"
					JR Z,SetR__alloff_KeysRLeditor
					CP #0F		;CS+9
					JR Z,SetR__alloff_KeysRLeditor
					LD D,#6D				;6D = set  R-- code
					CP "R"					;"R"
					JR Z,SetR__alloff_KeysRLeditor
					CP "r"					;"r" 
					JR Z,SetR__alloff_KeysRLeditor
					CP "A"				;"A"
					JR Z,SetR__alloff_KeysRLeditor
					CP "a"				;"a" 
					JR Z,SetR__alloff_KeysRLeditor
					CP  "L"				;CS+"l" CLEAR NOTE & INFO				; проверить!!!	работает и хуй с ней но вообще не на своем месте переместить?
					JR Z, ClearNoteWithParameters


;													проверить - выполнить в виде CALL для того что бы можно было юзать и редакторов самплов и имаджей
			CP  #38		 ;8
			JR  Z, SetOctave8
			CP  #37		 ;7
			JR  Z, SetOctave7
			CP  #36		 ;6
			JR  Z, SetOctave6
			CP  #35		 ;5
			JR  Z, SetOctave5
			CP  #34		 ;4
			JR  Z, SetOctave4
			CP  #33		 ;3
			JR  Z, SetOctave3
			CP  #32		 ;2
			JR  Z, SetOctave2
			CP  #31		 ;1
			JR  Z, SetOctave1
			JR GetKeysNotePiano
SetOctave8	LD A,7
			JR SetOctaveValue
SetOctave7	LD A,6
			JR SetOctaveValue
SetOctave6	LD A,5
			JR SetOctaveValue
SetOctave5	LD A,4
			JR SetOctaveValue
SetOctave4	LD A,3
			JR SetOctaveValue
SetOctave3	LD A,2
			JR SetOctaveValue
SetOctave2	LD A,1
			JR SetOctaveValue
SetOctave1	XOR A
SetOctaveValue	LD (SelectedOctave),A
				CALL Beep
				JP PrintOctaveValue




SetR__alloff_KeysRLeditor
						CALL GetMomentMusicUnderCursor
						LD A, E
						LD BC, 2				;R--A	2	;почему не Б а БЦ проверить
						OR  A
						JR Z, EDKRL1
							LD C, 8				;R--B	8
							CP  8
							JR Z, EDKRL1
								LD C, #E		;R--C	E
EDKRL1							ADD HL, BC		; вот сюда мы и ставим R-- (#6D)
								LD (HL), D		;6D = R--
								JP  RePlayStringWhenEdit

ClearNoteWithParameters
			CALL GetMomentMusicUnderCursor
			LD A, E
				LD BC, 2				;L-- A			2
				OR  A
				JR Z, EDKL1
					LD C, 8					;L-- B			8
					CP  8
					JR Z, EDKL1
						LD C, #E				;L-- C			E
EDKL1					ADD HL, BC
CSLerase				LD B, 6			;зануляем L 
EDKLL					LD (HL), 0		;
						INC HL			;
						DJNZ	EDKLL	;
						JP  RePlayStringWhenEdit

; SetR__alloff_KeysRLeditor
								; CALL GetMomentMusicUnderCursor
								; LD A, E
								; LD BC, 2				;R--A	2	;почему не Б а БЦ проверить
								; OR  A
								; JR Z, EDKRL1
									; LD C, 8				;R--B	8
									; CP  8
									; JR Z, EDKRL1
										; LD C, #E		;R--C	E
; EDKRL1									ADD HL, BC		; вот сюда мы и ставим R-- (#6D)
										; LD (HL), D		;6D = R--
										; JP  RePlayStringWhenEdit



GetKeysNotePiano
			LD HL,  NotesOctavesTable+1
			LD E, B
			LD BC, #18FF				; #18=24 клавиши пианино (zsxcv....ZSXC...)
EDKE2		INC C
			INC HL
			CP  (HL)
			JR Z, KeysNotePianoPressed
			DJNZ	EDKE2
			RET				;нажатая клавиша НЕ пианино
KeysNotePianoPressed
;в ХЛ уже адрес текстовки НОТиОКТАВ
			LD D, 0
			LD A, C
			CP  #C
			JR C, EDKE4
			LD D, 1
			SUB #C
EDKE4		LD C, A
			LD A, (SelectedOctave)
			ADD A, D
			CP  8			;9	фикс "нулевой" октавы
			JR C, PianoCalcOctaveInTable
			XOR A

PianoCalcOctaveInTable
;из позиции октавы подставляем сюда октаву в А (нота остается какая и была) - пробуем это?
						;расссчет тона исходя из ноты и октавы			;вынести в качестве отдельной процки?
						;в А номер октавы минус 1
						;в С номер ноты минус 1
						ADD A,A
						ADD A,A
						LD D,A
						ADD A,A
						ADD A,D
						ADD A,C
						LD D,A	; на выходе в D уже имеем значение из таблицы с номером тона? C-1=0, C#1=1, C-4=#24 (36ое значение)
						CALL GetMomentMusicUnderCursor	;здесь в HL адрес стринга в паттерне (и страница)
						LD A,D
						LD D,0
						LD C,L
						LD B,H
						ADD HL,DE				;вычесление канала в котором ставим ноту (2=А, 8=Б, #E=С)
						;ret 





;где то здесь делаем автоэнвелопу и для позиции пилы, а не только для позиции ноты (а то заебывает)
AuEnvTest	INC A
			LD (HL),A
			LD A,(AutoEnvelopeStatus)
			BIT 7,A
			JP Z,RePlayStringWhenEdit
			LD A,(HL)
			OR A
			JP Z,RePlayStringWhenEdit
				CP #61					;рассчет енвелопы для 96 нот
				JP NC,RePlayStringWhenEdit
		LD E,A
		INC HL
		INC HL
		LD A,(HL)
		AND #F0
			JP Z,RePlayStringWhenEdit
			CP #F0					;F не считать если пила F
			JP Z,RePlayStringWhenEdit
			CP #A0					;А
			JR Z,AutoenvAEcalc
			CP #E0					;E
			JR Z,AutoenvAEcalc
			CP #C0					;C
			JR Z,AutoenvC8calc
			CP #80					;8
			JR Z,AutoenvC8calc
			JP RePlayStringWhenEdit; все остальные тоже не считаем

AutoenvC8calc
			LD A,E						;auto envelope
			DEC A
			ADD A,A
				LD HL, ToneTable_Place	;DefaultToneTable
					call _A_num_toHL
					;CALL AaddHL	;оптимизируй
					;CALL _HL_toHL					;
			PUSH HL
			LD A,(AutoEnvelopeStatus)
			CP #81							;3:4
			JR Z, ENVC34
			CP #82							;1:2
			JR Z, EnvDiv32
			cp #83							;1:4
			jr z, EnvDiv64
			cp #84							;3:1
			jr z, ENVC31
			cp #85							;5:2
			jr z, ENVC52
			cp #86							;2:1
			jr z, EnvDiv8
			cp #87							;3:2
			jr z, ENVC32
			JR EnvDiv16						;1:1
ENVC34		call mulhl3
			jr EnvDiv64
ENVC31		call mulhl3
			JR EnvDiv16
ENVC52		CALL mulhl5
			JR EnvDiv32
ENVC32		CALL mulhl3
			JR EnvDiv32
ENVA34		call mulhl3
			jr EnvDiv128
ENVA31		call mulhl3
			JR EnvDiv32
ENVA52		CALL mulhl5
			JR EnvDiv64
ENVA32		CALL mulhl3
			JR EnvDiv64
AutoenvAEcalc
			LD A, E
			DEC A
			ADD A, A
			LD HL, ToneTable_Place	;DefaultToneTable
				call _A_num_toHL
				;CALL AaddHL	;оптимизируй
				;CALL _HL_toHL
			PUSH HL
			LD A, (AutoEnvelopeStatus)
			CP #81							;3:4	ok
			JR Z, ENVA34
			CP #82							;1:2	ok
			JR Z, EnvDiv64
			cp #83							;1:4	ok
			jr z, EnvDiv128
			cp #84							;3:1	ok
			jr z, ENVA31
			cp #85							;5:2	ok
			jr z, ENVA52
			cp #86							;2:1	ok
			jr z, EnvDiv16
			cp #87							;3:2	ok
			jr z, ENVA32
			JR EnvDiv32						;1:1	ok;#80
EnvDiv128	SRL	H				;div128
			RR L
EnvDiv64	SRL H				;div 64
			RR  L
EnvDiv32	SRL H				;div 32
			RR  L
EnvDiv16	SRL H				;
			RR  L
EnvDiv8		SRL H				;
			RR  L
EnvDiv4		SRL H				;
			RR  L
EnvDiv2		SRL H				;
			RR  L
			POP DE
			PUSH HL
			LD A, E
			AND #F8
			LD L, A
			LD H, D
			EX  DE, HL
			OR  A
			SBC HL, DE
			LD A, L
			POP HL
			BIT 2, A
			JR Z, EDKEX
			INC HL
EDKEX		EX  DE, HL
			LD L, C
			LD H, B
			LD (HL), D
			INC HL
			LD (HL), E
			JP  RePlayStringWhenEdit
mulhl3		LD D,H	;hl*3
			LD E,L
mulhk		ADD HL,HL
			ADD HL,DE
			RET
mulhl5 		LD D,H
			LD E,L
			ADD HL,HL
			JR mulhk











DataAndCommsCollumnsKeysEditor
; env    note data             note data            note data

; 0 1  (2) 3 4   567      (8) 9 a   bcd      (E) #F#10 #11#12#13  позиция в паттерне? регистр Е не трогать!

;0011 223 4 5    678      99A 1112  131415   161617  1819 202122

; 0 1  (2) 3 4   567      (8) 9 a   bcd      (E) #F#10 #11#12#13  позиция в паттерне? регистр Е не трогать!
;0000  C-2 3344  567      C-8 99AA  BCD      C-e 0f10   command
;0123  #4  5678  9ab      #c  def10 111213   #14 15161718 192a2b  позиция курсора

;ПОЗИЦИЯ ПЕЧАТИ ПОД КУРСОРОМ по иксу  (для первого канала дата и команды позиции от #01-#07 ; для второго канала #09-#0f; для третьего канала #11-#17)
;			dataA		comA 			DataB			comB 			DataC			ComC
;          #1#2#3#4   #5#6#7          #09#0a#0b#0c    #0d0#e#0f       #11#12#13#14   #15#16#17

		DEC A					;смещение..... 0=sample ;ПОЗИЦИЯ ПЕЧАТИ ПОД КУРСОРОМ по иксу  (для первого канала дата и команды позиции от 1-7 9-#0f
		LD E, 3					;s/e
		JR Z, EDKA
			CP  2
			LD E, 5				;com
			JR Z, EDKA
				CP  4			;com params
				LD E, 6
				JR Z, EDKA
									CP  8
									LD E, 9					;s/e
									JR Z, EDKA
										CP  #A
										LD E, #B			;com
										JR Z, EDKA
											CP  #C
											LD E, #C		;com params
											JR Z, EDKA
																	CP  #10
																	LD E, #F				;s/e
																	JR Z, EDKA
																		CP  #12
																		LD E, #11			;com
																		JR Z, EDKA
																			CP  #14
																			LD E, #12		;com params
																			JP  NZ, ShapeAndVolumeCollumnsKeysEditor

EDKA																				LD A, C
																						CP   #0F		  ;GRAF MODE (del PC)
																						CALL Z, GRAFMO1
																					CALL SampsImgsColumEdtr
																					RET C
																					LD D, A
																					CALL GetMomentMusicUnderCursor
																					LD A, D
																					LD D, 0
																					ADD HL, DE
																					LD (HL), A
																					JP  RePlayStringWhenEdit
GRAFMO1																					LD C,#30		;set ZERO on GRAF
																						LD A,C
																						RET


ShapeAndVolumeCollumnsKeysEditor
			DEC A
			LD E,4
			JR Z,ShapeCollumnsKeysEditor
				CP 4
				LD E,7
				JR Z,ShapeCollumnsKeysEditor
					CP 8
					LD E,#A
					JR Z,ShapeCollumnsKeysEditor
						CP #C
						LD E,#D
						JR Z,ShapeCollumnsKeysEditor
							CP #10
							LD E,#10
							JR Z,ShapeCollumnsKeysEditor
								CP #14
								LD E,#13
								JP NZ,VolumeCollumnsKeysEditor
ShapeCollumnsKeysEditor				CALL EnvColumnEditor
									RET C						;выходим если не попали в 0-F 
									LD D, A
									CALL GetMomentMusicUnderCursor
									LD A, D
									RLCA 
									RLCA 
									RLCA 
									RLCA 
									LD C, A
									LD D, 0
									ADD HL, DE
									LD A, (HL)
									AND #F
									OR  C
									LD (HL), A
									JP  RePlayStringWhenEdit

VolumeCollumnsKeysEditor
					DEC A
					DEC A
					LD E, 4
					JR Z, EDKC		;chan A volume data
						CP  3
						LD E, 7
						JR Z, EDKC
							CP  8
							LD E, #A
							JR Z, EDKC		;chan B volume data
								CP  #B
								LD E, #D
								JR Z, EDKC
									CP  #10
									LD E, #10
									JR Z, EDKC		;chan C volume data
										CP  #13
										LD E, #13
										RET NZ
EDKC										CALL EnvColumnEditor
											RET C
											LD D,A
											CALL GetMomentMusicUnderCursor
											LD C,D
											LD D,0
											ADD HL,DE
											LD A,(HL)
											AND #F0
											OR C
											LD (HL), A
											JP RePlayStringWhenEdit

RePrintStringWhenEdit
				LD A,(PatternInEditor)
				CALL GetPatternSize
				CP 9					;?					что это ? проверить бы
				JP C,RedrawPattern
					LD DE,#48E0								;печатаем номер стринга 00-63
					LD A,(NumberOfString+1)
					LD LX,A
					LD HL, (WhichAdressPatternPlays)
					CALL PrintPatternStringToBuff
					JP PrintPatternStringToScreenText


; SetOctave8		LD A,7
				; JR SetOctaveValue
; SetOctave7		LD A,6
				; JR SetOctaveValue
; SetOctave6		LD A,5
				; JR SetOctaveValue
; SetOctave5		LD A,4
				; JR SetOctaveValue
; SetOctave4		LD A,3
				; JR SetOctaveValue
; SetOctave3		LD A,2
				; JR SetOctaveValue
; SetOctave2		LD A,1
				; JR SetOctaveValue
; SetOctave1		XOR A
; SetOctaveValue	LD (SelectedOctave),A
				; CALL Beep
				; JP PrintOctaveValue





;envelope, volume
EnvColumnEditor	LD A, C
				CP   #0F
				CALL Z, GRAFMO1
				CP  #30	;"0"	from 0
				RET C
				CP  #3A	;":"	to 9
				JR NC, VolumeColmnEdt
				SUB #30 ;"0"
				RET
VolumeColmnEdt	CP  #61;"A" from A
				RET C
				CP  #67;"G" to F
				CCF
				RET C
				SUB #57;"W" 
				RET

;samples,images
SampsImgsColumEdtr		LD A, C
						CP  #30;from 0
SampsImgsColumEdtrFix	RET C			;для самплов и имаджей от 1 до 9 !!! иначе врубается нулевой имадж-сампл и все ломается к ебеням
						CP  #3A;to 9
						JR NC,WINCURB
						SUB #30
						RET
WINCURB					CP  #61;from  A (#61)
						RET C
						CP  #78;to W (#77)
						CCF
						RET C
						SUB #57
						RET



;-------------------------------------------------------------------этот кусок для копипасты имаджей и самплов,
IMASMPLLST
	display "IMASMPLLST",IMASMPLLST
	LD A,(CurSamImgLists+1)
	ADD A,(HL)
	LD (NAMEVARI),A
	RET
NAMECALI	LD BC,ImageNamesTable
NAMECALS	LD A,(NAMEVARI)
			LD L,A
			LD H,0
			call HLx16
			; ADD HL,HL
			; ADD HL,HL
			; ADD HL,HL
			; ADD HL,HL
			ADD HL,BC
			RET
NAMEVARI	DB 00


;-------------------CUT LINE-
CUTBACK		POP AF
			JP RedrawPattern
CutStringPatternEditor PUSH BC
		LD A,(HL)
		LD E,0
		CP 4
		JR C,CutEnvelopeString
		LD E,2 ;chan A?
		CP #C  ;04-0B
		JR C,CUH1  ;
		LD E,8 ;chan B?
		CP #14 ;0C-
		JR C, CUH1 ;
		LD E,#E	;chan C!
CUH1	CALL KPBUFP
		PUSH AF
		DEC B
		LD A,B
		CP 0
		JR Z,CUTBACK
		POP AF
CUH2	PUSH BC
		PUSH HL
		PUSH AF
			CALL AaddHL 
			LD D,H
			LD E,L
		POP AF
		LD BC,6
		PUSH BC
		LD BC,#14
		ADD HL, BC
		POP BC
		LDIR 
		POP HL
		LD BC,#14
		ADD HL,BC
		POP BC
		DJNZ CUH2
		PUSH BC
		PUSH HL
			CALL AaddHL 
			LD D,H
			LD E,L
		LD BC,5
		PUSH BC
		LD BC,#14
		ADD HL,BC
		POP BC
		LD H,D
		LD L,E
		INC DE
		XOR A
		LD (HL),A
		LDIR 
		POP HL
		POP BC ; fixed sp (was bug)
CUTENBK JP RedrawPattern

CutEnvelopeString  
		CALL KPBUFE
		DEC B
		LD A,B
		CP 0
		JR Z,CUTENBK
CUTEN   PUSH BC
		LD D,H
		LD E,L
		LD BC,#14
		ADD HL,BC
		PUSH HL
		LDI
		LDI
		POP HL
		POP BC
		DJNZ CUTEN
		LD D,H
		LD E,L
		INC HL
		XOR A
		LD (HL),A
		LDI
INSENBK JP RedrawPattern

InsertEnvelopeString
		CALL KPBUFEI
		DEC B
		LD A,B
		CP 0
		JR Z,INSENBK
INSEN   PUSH BC
		LD D,H
		LD E,L
		LD BC,-#14
		ADD HL,BC
		PUSH HL
		LDI
		LDI
		POP HL
		POP BC
		DJNZ INSEN
		XOR A
		LD (HL),A
		LD D,H
		LD E,L
		INC DE
		LDI
		JP RedrawPattern

;---INSERT LINE-
INSBACK		POP AF
			JP RedrawPattern

InsertStringPatternEditor
		PUSH BC
		LD A,(HL)
		LD E,0
		CP 4
		JR C,InsertEnvelopeString
		LD E,2
		CP #C
		JR C,INH1
		LD E,8
		CP #14
		JR C, INH1
		LD E,#E
INH1	CALL KPBUFPI
		PUSH AF
		DEC B
		LD A,B
		CP 0
		JR Z,INSBACK
		POP AF
INH2	PUSH BC
		PUSH HL
		PUSH AF
			CALL AaddHL	
			LD D,H
			LD E,L
		POP AF
		LD BC,6
		PUSH BC
		LD BC,-#14
		ADD HL, BC
		POP BC
		LDIR 
		POP HL
		LD BC,-#14
		ADD HL,BC
		POP BC
		DJNZ INH2
			CALL AaddHL		
			LD D,H
			LD E,L
		INC DE
		LD BC,5
		XOR A
		LD (HL),A
		LDIR 
		JP RedrawPattern


;--PUT CHANNEL--
PasteChannelFromBufferPatternEditor
		PUSH BC
		LD A, (HL)
		LD E,0
		CP 4
		JR C,PasteEnvelope
		LD E, 2	 ;chan A?
		CP  #C  ;04-0B
		JR C, PCH1 ;
		LD E, 8	 ;chan B?
		CP  #14 ;0C-
		JR C, PCH1 ;
		LD E, #E		;chan C!
PCH1	CALL KPBUFP
PCH2	PUSH BC	 ;push counter-lines
		PUSH HL	 ;push pattern begin
		PUSH AF	 ;
		CALL AaddHL	;
		POP AF	  ;
		LD BC, 6		;lenght of chanel-line
		EX  DE, HL  ;HL to DE
		LDIR			;put into bufer 6-bytes of line
		EX  DE, HL  ;next line in HL???
		POP HL	  ;back HL to prev line
		LD BC, #14  ;chanel line * #14 = #40
		ADD HL, BC  ;
		POP BC	  ;
		DJNZ	PCH2	;
		;CALL BorderFlash
		JP RedrawPattern

PasteEnvelope
		CALL KPBUFE
PUTEL	PUSH BC
		PUSH HL
		EX DE,HL
		LDI
		LDI
		EX DE,HL
		POP HL
		LD BC,#14
		ADD HL,BC
		POP BC
		DJNZ PUTEL
		;CALL BorderFlash
		JP RedrawPattern

CopyChannelInBufferPatternEditor
		PUSH BC
		LD A,(HL)
		LD E,0
		CP 4
		JR C,EnvelopeToBufer
		LD E,2;
		CP #C
		JR C,CPC1
		LD E,8
		CP #14
		JR C,CPC1
		LD E,#E
CPC1	CALL KPBUFP
CPC2	PUSH BC
		PUSH HL
		PUSH AF
		CALL AaddHL
		POP AF
		LD BC,6
		LDIR 
		POP HL
		LD BC,#14
		ADD HL,BC
		POP BC
		DJNZ CPC2
		jp Beep;CALL Beep
		;ret;jp BorderFlash

;----------------COPY ENV--
EnvelopeToBufer
		CALL KPBUFE
COPEL	PUSH BC
		PUSH HL
		LDI
		LDI
		POP HL
		LD BC,#14
		ADD HL,BC
		POP BC
		DJNZ COPEL
		jp Beep;CALL Beep
		;jp BorderFlash

KPBUFP	LD A,(PatternInEditor)
		CALL GetAddrOfPattern
		LD A,(WhichBankPatternPlays)
		CALL SwitchBank_SetToBanker
		CALL KPLP
		LD B,A
		LD A,E
		LD DE,BufferForChannels
		RET
KPBUFPI	LD A,(PatternInEditor)
		CALL GetAddrOfPattern
		LD A,(WhichBankPatternPlays)
		CALL SwitchBank_SetToBanker
		CALL KPLPI
		LD B,A
		LD A,E
		RET
KPBUFE	LD A, (PatternInEditor)
		CALL GetAddrOfPattern
		LD A, (WhichBankPatternPlays)
		CALL SwitchBank_SetToBanker
		CALL KPLP
		LD B,A
		LD A,E
		LD DE,BufferForEnvelopeColumn
		RET
KPBUFEI	LD A, (PatternInEditor)
		CALL GetAddrOfPattern
		LD A, (WhichBankPatternPlays)
		CALL SwitchBank_SetToBanker
		CALL KPLPI
		LD B,A
		LD A,E
		RET
KPLP	CALL GetMomentMusicUnderCursor
			LD A,(NumberOfString+1)
			SUB #40
			NEG
			RET
KPLPI	LD A,#3F
		CALL CalculateStrPatNoa
			LD A,(NumberOfString+1)
			SUB #40
			NEG
			RET

TransposeUpPatternEditor
		PUSH BC
		LD A,(HL)
		LD E,0
		CP 4
		RET C
		LD E,2;
		CP #C
		JR C,TRU1
		LD E,8
		CP #14
		JR C,TRU1
		LD E,#E
TRU1	CALL KPBUFP
TRU2	PUSH BC
		PUSH HL
		PUSH AF
		CALL AaddHL
		LD A,(HL)
		SUB #01
		CP #5F-#01+1   ;#6B if 9 oktaves
		JR NC,TRZERU
		INC (HL)
TRZERU	POP AF
		POP HL
		LD BC,#14
		ADD HL,BC
		POP BC
		DJNZ TRU2
		JP RedrawPattern

TransposeDownPatternEditor
		PUSH BC
		LD A, (HL)
		LD E,0
		CP 4
		RET C
				LD E, 2;
				CP #C
				JR C,TRAD1
				LD E,8
				CP #14
				JR C,TRAD1
				LD E,#E
TRAD1	CALL KPBUFP
TRAD2	PUSH BC
		PUSH HL
		PUSH AF
		CALL AaddHL
		LD A,(HL)
		SUB #02
		CP #5F-#01+1 ;#6B ;to fix or not to fix... FIXED!
		JR NC,TRZERD
		DEC (HL)
TRZERD  POP AF
		POP HL
		LD BC,#14
		ADD HL,BC
		POP BC
		DJNZ TRAD2
		JP RedrawPattern

CursorGotoNextChanelPatternEditor
		PUSH BC
		CALL Beep
		LD A,(HL)
CAP0	CP 4
		JR NC,CAP1
		LD (HL),4
		RET
CAP1	CP #C;+1
		JR NC,CAP2
		LD (HL),#C;+1
		RET
CAP2	CP #14;+2
		JR NC,CAP3
		LD (HL),#14;+2
		RET
CAP3	LD (HL),0
		RET

CursorGotoUplPatternEditor
		PUSH BC
		CALL Beep
ASCROD	LD A, (PatternInEditor)
		CALL GetPatternSize
		LD C, A
		LD A, (NumberOfString+1)
		OR  A
		JR NZ, cgupe
		LD A, C
cgupe	DEC A
		LD (NumberOfString+1),A
		CALL StoreLinesFromScrToBank14_C900_up2down
		CALL CalculateNumberOfUppestString
		CALL PrintPatternStringToScreenTextF800bank17
		CALL RestoreLineFromF900upstring;RestoreFiveLinesOfSprite_and_rollAttrsUp
		JP RePrintRemainig15StringsOfPattern_up2down

CursorGotoDownlPatternEditor
		PUSH BC
		CALL Beep
DownWhenPlay
		LD A, (PatternInEditor)
		CALL GetPatternSize
		LD A, (NumberOfString+1)
		INC A
		CP (HL)
		JR NZ,cgdpe
		XOR A
cgdpe	LD (NumberOfString+1),A
		CALL StoreLinesFromScrToBank14_C900_down2up
		CALL CalculateNumberOfDownString
		CALL PrintPatternStringToScreenTextF800bank17
		CALL RestoreLineFromF900downstring;RestoreFiveLinesOfSprite_and_rollAttrsDown
		JP RePrintRemainig15StringsOfPattern_down2up;SCXUP

CursorGotoLeftlPatternEditor
		LD A, (HL)
		PUSH BC
		OR  A
		JR NZ, EDL0
		LD (HL), #1B;+3				;количество позиций курсора в паттерн редакторе
		JP Beep
EDL0	DEC (HL)
		JP Beep

CursorGotoRightlPatternEditor
		LD A, (HL)
		PUSH BC
		CP  #1B;+3						;количество позиций курсора в паттерн редакторе
		JR NZ, EDR0
		LD (HL), 0
		JP Beep
EDR0	INC (HL)
		JP Beep


PageIncreasePatternEditor
		PUSH BC
		LD A, (PatternInEditor)
		CALL GetPatternSize
		LD A, (NumberOfString+1)
		ADD A,8;#10
		CP (HL)
		JR C,FFSTIN
		XOR A
FFSTIN  LD (NumberOfString+1),A
		JP RedrawPattern
PageDecreasePatternEditor PUSH BC
		LD A, (PatternInEditor)
		CALL GetPatternSize
		LD A, (NumberOfString+1)
		SUB 8	;#10
		JR NC,FFSTDE
		LD A,(HL)
		XOR A
FFSTDE  LD (NumberOfString+1),A
		JP RedrawPattern


;---------------------------------------------------------
PlaySongFromStartPositionEd
		push bc
		jr psfsped

;---------------------------------------------------------		
PlaySongFromStartPosition
		LD HL,BackToMainMenu
		PUSH HL
psfsped	XOR A
		LD (CurrentPositionInEditor),A
		JR PLAYSOZ

;---------------------------------------------------------
PlaySongFromCurrentPositionEd
		push bc
		jr PLAYSOZ

;---------------------------------------------------------
PlaySongFromCurrentPosition
		LD HL, BackToMainMenu
		PUSH HL
PLAYSOZ CALL ReInitPattern
		LD B, 7
		LD DE, #4800
		LD HX, 0
PLC1	PUSH BC
		LD BC, #2420
		LD HL, BufferAsciiDigs_2bytes
PLC2	LD (HL), C
		INC HL
		DJNZ	PLC2
		LD LX, 1
		CALL PrintPatternStringToScreen
PLC3	INC HX
		POP BC
		CALL DeScr
		DJNZ	PLC1
		LD A, (CurrentPositionInEditor)
		PUSH AF
		PUSH DE
		CALL PrintEditedPatternNumber
		LD A, (HL)
		LD (PatternInEditor), A
		CALL GetPatternSizeBankAddr
		CALL SwitchBank_SetToBanker
		POP DE
		LD B,9
		LD IX,#700
PLC4	PUSH BC
		PUSH DE
		LD A, (CurrentPositionInEditor)
		LD (EDSC1), A
		LD A, (WhichBankPatternPlays)
		LD (EDSC4), A
		LD HL, (WhichAdressPatternPlays)
		LD (EDSC3), HL
		LD A, LX
		LD (EDSC2), A
		LD HL, (WhichAdressPatternPlays)
		CALL PrintPatternStringToBuff
		CALL PrintPatternStringToScreen
		INC HX
		CALL PATTF
		POP DE
		POP BC
		CALL DeScr
		DJNZ	PLC4
		POP AF
		LD (CurrentPositionInEditor), A
		CALL PrintEditedPatternNumber
		LD A, (HL)
		LD (PatternInEditor), A
		CALL GetPatternSizeBankAddr
		CALL SwitchBank_SetToBanker
		CALL InitPlayer
		CALL PLPSDEBA
				; EI 
				; HALT 
				; LD A, (WhichBankPatternPlays)
				; CALL SwitchBank_SetToBanker
				; CALL DelayCounter
				; LD B, 0		



;---------------------------------------------------------
PLAYCIKL	EI				;проверить
			HALT
			PUSH BC
			CALL keys_ABCchanelsOnOffWhenPlays
			POP BC
			LD A, (WhichBankPatternPlays)
			CALL SwitchBank_SetToBanker
			PUSH BC
			CALL DelayCounter
			POP BC
			CALL SCROLSONG
			CALL key_Break
			JR C, PLAYCIKL
			BIT 0, B
			JR Z, PLAYCIKL
			CALL PlayerShutUper
			XOR A
			LD (CurrentHeigth),A					;reset height
			;LD (NumberOfString+1),A				;непонятно зачем обнулять позицию сейчас? делать этого не будем
			JP	RedrawPattern;NoBeep

SCROLSONG	LD A, (DelayValX+1)
			LD C, A
			LD A, (DelayCounter+1)
			CP  C
			JR NZ, SCRSO1
			jp PLPCA1
			; CALL RestoreLineFromF900downstring				;RestoreFiveLinesOfSprite_and_rollAttrsDown
			; CALL RePrintRemainig15StringsOfPattern_down2up	;SCXUP
			; LD B, #FF
			; RET

SCRSO1  CP  2								;синхра?
		LD B, 0
		;JR NZ, PLP7	;SCS3
		JP NZ, PLP7	;SCS3
		PUSH BC
		LD A, (PatternInEditor)
		CALL GetPatternSize
		LD A, (NumberOfString+1)
		INC A
		CP  (HL)
		JR NZ, SCS2
		LD HL, CurrentPositionInEditor
		LD A, (PositionsLoop)
		CP  (HL)
		JR NZ, SCS1			;pattern end?
		LD A, (CurrentPosition)
		LD (HL), A
		DEC (HL)
SCS1	INC (HL)
		CALL ReInitPattern
		XOR A
		
SCS2	LD (NumberOfString+1),  A
		CALL StoreLinesFromScrToBank14_C900_down2up
		CALL EDSCRO
		POP BC
		RET


;идентично PLP7
; SCS3	CP  1								;синхра?
		; RET NZ
		; PUSH BC
		; CALL PrintPatternStringToScreenTextF800bank17
		; POP BC
		; RET

;-----------------------------------------------------------------------------------
PlayPatternEd
		push bc
		jr ppfed

;---------------------------------------------------------
PlayPattern
		LD HL, BackToMainMenu
		PUSH HL
ppfed	LD HL,  NumberOfString+1
		LD A, (HL)
		OR  A
		JR Z, PLP1
		LD (HL), 0
		CALL RedrawPatternNoBeep
PLP1	CALL InitPlayer
		CALL PLPSDEBA
			; EI 
			; HALT 
			; LD A, (WhichBankPatternPlays)
			; CALL SwitchBank_SetToBanker
			; CALL DelayCounter
			; LD B, 0												;синхра

PLP2		EI 
			HALT 
			PUSH BC
			CALL keys_ABCchanelsOnOffWhenPlays
			POP BC
			LD A, (WhichBankPatternPlays)
			CALL SwitchBank_SetToBanker
			PUSH BC
			CALL DelayCounter
			POP BC
			CALL PLP4
			CALL key_Break
			JR C, PLP2
			BIT 0, B												;синхра
			JR Z, PLP2
			JP  PlayerShutUper

PLPSDEBA	EI 
			HALT 
			LD A, (WhichBankPatternPlays)
			CALL SwitchBank_SetToBanker
			CALL DelayCounter
			LD B, 0																	;синхра
			ret
;----------------------------------------------------------------
PlayStringFromPatternEditor
			PUSH BC
			CALL InitPlayer
			CALL PLPSDEBA
				; EI 
				; HALT 
				; LD A, (WhichBankPatternPlays)
				; CALL SwitchBank_SetToBanker
				; CALL DelayCounter
				; LD B, 0																	;синхра

PLP3		EI 
			HALT 
			LD A, (WhichBankPatternPlays)
			CALL SwitchBank_SetToBanker
			PUSH BC
			CALL DelayCounter
			POP BC
			CALL PLP4
			CALL anykey
			JR NZ, PLP3
			BIT 0, B																;синхра
			JR Z, PLP3
			JP  PlayerShutUper

PLP4		LD A, (DelayValX+1)
			LD C, A
			LD A, (DelayCounter+1)
			CP  C
			JR NZ, PLP5
		
PLPCA1		CALL RestoreLineFromF900downstring;RestoreFiveLinesOfSprite_and_rollAttrsDown
			CALL RePrintRemainig15StringsOfPattern_down2up;SCXUP
			LD B, #FF
			RET

PLP5	CP  2					;скорость
		LD B, 0							;синхра
		JR NZ, PLP7
		PUSH BC
		LD A, (PatternInEditor)
		CALL GetPatternSize
		LD A, (NumberOfString+1)
		INC A
		CP  (HL)
		JR NZ, PLP6
		XOR A
		
PLP6	LD (NumberOfString+1),  A
		CALL StoreLinesFromScrToBank14_C900_down2up
		CALL CalculateNumberOfDownString
		POP BC
		RET


;идентично SCS3
PLP7	CP  1					;синхра скорость
		RET NZ
		PUSH BC
		CALL PrintPatternStringToScreenTextF800bank17
		POP BC
		RET



DelayCounter
			LD A, 0
			DEC A
			JR NZ, PDEL3
			LD A, (NumberOfString+1)
			CALL GetMomentMusicUnderCursor
			CALL GetAllDataToPlay
DelayValue	LD A, 0
			LD (DelayValX+1), A
DelayValX	LD A, 0
PDEL3		LD (DelayCounter+1), A
			JP  Player





; ;курсор клавиши
; CursorPosAndKeyScanerInEditor
		; CALL CurPattEdtr
		; CALL KeyScaner
		; PUSH AF
		; CALL CurPattEdtr
		; POP AF
		; RET



;--------------------------------------------------------------------------------------------------------------------

RePlayStringWhenEdit		CALL RePrintStringWhenEdit

							CALL InitPlayer
							CALL GetAllDataToPlay
RePlayStringCycle		EI 
						HALT 
					CALL Player
													LD A, 1
													IN  A, (#FE)
													CPL
													AND #1F
												JR NZ, RePlayStringCycle
													LD A, #FE
													IN  A, (#FE)
													CPL
													AND #1E
												JR NZ, RePlayStringCycle
				CALL PlayerShutUper
		LD A, (AutoscrollStatus)
		BIT 7, A
		RET Z
		AND #7F
		LD B, A
SNGED2		PUSH BC
			CALL DownWhenPlay
			POP BC
			DJNZ	SNGED2
			RET

EDSC1	DB 0
EDSC2	DB 9
EDSC3	DB 0
		DB 0
EDSC4	DB 0

EDSCRO	LD A, (EDSC1)
		CALL PATTCUR0
		LD A, (HL)
		CALL GetPatternSize
		LD A, (EDSC2)
		INC A
		LD (EDSC2), A
		CP  (HL)
		JR NZ, EDSCRO1
		XOR A
		LD (EDSC2), A
		LD HL, EDSC1
		LD A, (PositionsLoop)
		CP  (HL)
		JR NZ, EDSCRO2
		LD A, (CurrentPosition)
		LD (HL), A
		DEC (HL)
EDSCRO2	INC (HL)
		LD A, (HL)
		CALL PATTCUR0
		LD A, (HL)
		CALL GetAddrOfPattern
		LD (EDSC3), HL
		LD A, C
		LD (EDSC4), A
EDSCRO1	LD HL, (EDSC3)
		LD A, (EDSC4)
		CALL SwitchBank_SetToBanker
		LD A, (EDSC2)
		LD LX, A
		JP  PrintPatternStringToBuff

ReInitPattern
		XOR A
		LD (NumberOfString+1),  A
		CALL PrintEditedPatternNumber
		LD A, (HL)
		LD (PatternInEditor), A
		PUSH HL
		CALL GetPatternSizeBankAddr
		POP HL
		INC HL
		LD A, (HL)
		LD (CurrentHeigth), A
		;JP  ReinitPrintSongParametersWhenPlaysFromStart
ReinitPrintSongParametersWhenPlaysFromStart			;проверить и переместить
				CALL PrintCurrentPosition
				CALL PrintPatternInposition
				CALL PrintHeigthOfCurrentPosition
				CALL PrintGlobalDelayValue
				CALL PrintCurrentPattern
				JP   PrintSizeOfPattern


; IMASMPLLST
	; LD A,(CurSamImgLists+1)
	; ADD A,(HL)
	; LD (NAMEVARI),A
	; RET

; NAMECALI	LD BC,ImageNamesTable
; NAMECALS	LD A,(NAMEVARI)
			; LD L,A
			; LD H,0
			; ADD HL,HL
			; ADD HL,HL
			; ADD HL,HL
			; ADD HL,HL
			; ADD HL,BC
			; RET
; NAMEVARI	DB 00

PATTF	INC LX
		LD A, (PatternInEditor)
		CALL GetPatternSize
		CP  LX
		RET NZ
		LD LX, 0
		LD HL, CurrentPositionInEditor
		INC (HL)
		LD A, (PositionsLoop)
		CP  (HL)
		JR NC, PATT1
		LD A, (CurrentPosition)
		LD (HL), A
PATT1	CALL PrintEditedPatternNumber
		LD A, (HL)
		LD (PatternInEditor), A
		CALL GetPatternSizeBankAddr
		JP  SwitchBank_SetToBanker


keys_ABCchanelsOnOffWhenPlays	
	LD HL,  SYS5C00+8	;when PLAYs song	;проверить
	LD A, (HL)			;A B C on/off
	LD (HL), 0
	;CP  #31
	;JP  Z, ChanelAOnOffWhenPlay
	CP  #21
	JP  Z, ChanelAOnOffWhenPlay
	;CP  #32
	;JP  Z, ChanelBOnOffWhenPlay
	CP  #40
	JP  Z, ChanelBOnOffWhenPlay
	;CP  #33
	;JP  Z, ChanelCOnOffWhenPlay
	CP  #23
	JP  Z, ChanelCOnOffWhenPlay
	RET




;повыше переместить

GetPatternSize				LD HL, PatternSizesInEditorTable
							CALL AaddHL
							LD A, (HL)
							RET

GetPatternSizeBankAddr		CALL GetPatternSize
							LD (SNUM0+1), A
							LD A, (PatternInEditor)
							CALL GetAddrOfPattern
							LD (WhichAdressPatternPlays), HL
							LD A, C
							LD (WhichBankPatternPlays), A
							RET

GetAddrOfPattern			LD C, #FF
gaopsc						INC C
							SUB #C
							JR NC, gaopsc
							ADD A, #C
							LD B, 0
							LD HL, PatternsPages_13_11_10
							ADD HL, BC
							LD C, (HL)
							ADD A, A
							LD HL, PatternsAdresMap
							CALL AaddHL
							LD A, (HL)
							INC HL
							LD H, (HL)
							LD L, A
							RET

GetMomentMusicUnderCursor	LD A,(NumberOfString+1)
CalculateStrPatNoa			LD HL, (WhichAdressPatternPlays)
CalculateStringOfPattern	PUSH BC
							LD C, L
							LD B, H
							LD HL, PatternStrings_0_63_table
							ADD A, A
							call _A_num_toHL
							;CALL AaddHL	;оптимизируй
							;CALL _HL_toHL
							ADD HL, BC
							POP BC
							RET



;-------------------------------------------------------------------------------------------------------------------------
InitPlayer			XOR A
					LD (NoteInChanAwasPlayedIfFF),A
					LD (NoteInChanBwasPlayedIfFF),A
					LD (NoteInChanCwasPlayedIfFF),A
					LD (AddNoisePitchA+1),A
					LD (AddNoisePitchB+1),A
					LD (AddNoisePitchC+1),A
					CALL ResetSampleParamsA
					CALL ResetSampleParamsB
					CALL ResetSampleParamsC
					CALL ResetImageParamsA
					CALL ResetImageParamsB
					CALL ResetImageParamsC
					XOR A
					LD (ToneMixerA+1),A
					LD (ToneMixerB+1),A
					LD (ToneMixerC+1),A
					CALL DisableNoiseA
					CALL DisableNoiseB
					CALL DisableNoiseC
					OR #FF
					LD (SetNoImageA+1),A
					LD (PlayNoteOrR__A+1),A
					LD (SetNoImageB+1),A
					LD (PlayNoteOrR__B+1),A
					LD (SetNoImageC+1),A
					LD (PlayNoteOrR__C+1),A
					LD HL, VolumeM
					LD (SetVolumeFromTableA+1), HL
					LD (SetVolumeFromTableB+1), HL
					LD (SetVolumeFromTableC+1), HL
					LD A, #F
					LD (SetShapesA+1), A
					LD (SetShapesB+1), A
					LD (SetShapesC+1), A
					LD A, 1
					LD (DelayCounter+1), A
					LD A, (GlobalDelayInEditor)
					LD (DelayValX+1), A
					LD (DelayValue+1), A
					JP	GetMomentMusicUnderCursor		;проверить и переместить сюда эту метку (не надо)

ResetSampleParamsA	XOR A
					LD (SamplaA+1), A
					LD (PLY14+1),A
					LD (PLY7+1), A
					LD L,A
					LD H,A
					LD (PLY10+1),HL
					LD (PLY17+1),HL
					RET
ResetSampleParamsB	XOR A
					LD (SamplaB+1),A
					LD (PLY34+1),A
					LD (CheckGlideInSampleB+1),A
					LD L,A
					LD H,A
					LD (PLY30+1),HL
					LD (PLY37+1),HL
					RET
ResetSampleParamsC	XOR A
					LD (SamplaC+1),A
					LD (PLY53+1),A
					LD (PLY46+1),A
					LD L,A
					LD H,A
					LD (PLY49+1),HL
					LD (PLY56+1),HL
					RET

ResetImageParamsA	XOR A
					LD (ImagaA+1),A
					LD (CheckBit6SlideToneImageA+1),A
					LD (CheckBit7SlideNoiseImageA+1),A
					RET
ResetImageParamsB	XOR A
					LD (ImagaB+1),A
					LD (CheckBit6SlideToneImageB+1),A
					LD (CheckBit7SlideNoiseImageB+1),A
					RET
ResetImageParamsC	XOR A
					LD (ImagaC+1),A
					LD (CheckBit6SlideToneImageC+1),A
					LD (CheckBit7SlideNoiseImageC+1),A
					RET

DisableNoiseA		LD A,%00001000	;8
					LD (NoiseMixerA+1),A
					RET
DisableNoiseB		LD A,%00010000	;#10
					LD (NoiseMixerB+1),A
					RET
DisableNoiseC		LD A,%00100000	;#20
					LD (NoiseMixerC+1),A
					RET



GetToneFromNotes
				ADD A, A
				LD HL, ToneTable_Place	;DefaultToneTable
				ADD A, L
				LD L, A
				JR NC, gtfn
				INC H
gtfn			LD A, (HL)
				INC HL
				LD H, (HL)
				LD L, A
				OR  A
				SBC HL, DE
				EX  DE, HL	;в первый заход в ДЕ имеем Частоту Тона из НОТЫ (С-1 = 0d10)
				RET

PortamentoTonesTableCalc
				ADD A,A
				ADD A,low ToneTable_Place	;DefaultToneTable	;.DefaultToneTable
				LD L, A
				ADC A,high ToneTable_Place	;DefaultToneTable	;'DefaultToneTable
				SUB L
				LD H,A
				RET


;Sand's variant of table (for pentagon aka 1.75mHz+)
DefaultToneTable		DW #0D10*2,#0C58*2,#0BA0*2,#0B00*2,#0A60*2,#09C8*2,#0940*2,#08B8*2,#0840*2,#07C0*2,#0750*2,#06F0*2

;Whittaker's table aka SoundTracker table aka Classic
ClassicToneTable  		DW #0EF8*2,#0E10*2,#0D60*2,#0C80*2,#0BD8*2,#0B28*2,#0A88*2,#09F0*2,#0960*2,#08E0*2,#0858*2,#07E0*2

;буфер под табличку тональностей
ToneTable_Place			DW #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0
						DW #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0
						DW #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0
NoteC_4					DW #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0
						DW #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0
						DW #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0
						DW #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0
						DW #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0,     #0


; эта таблица pt2,3	линейная (использовалась почти везде в тч и в фасте старом - БУДЕМ ИСПОЛЬЗОВАТЬ ЕЕ!)
VolumeTable			DB 00,00,00,00,00,00,00,00,00,00,00,00,00,00,00,00		
					DB 00,00,00,00,00,00,00,00,01,01,01,01,01,01,01,01
					DB 00,00,00,00,01,01,01,01,01,01,01,01,02,02,02,02
					DB 00,00,00,01,01,01,01,01,02,02,02,02,02,03,03,03
					DB 00,00,01,01,01,01,02,02,02,02,03,03,03,03,04,04
					DB 00,00,01,01,01,02,02,02,03,03,03,04,04,04,05,05
					DB 00,00,01,01,02,02,02,03,03,04,04,04,05,05,06,06
					DB 00,00,01,01,02,02,03,03,04,04,05,05,06,06,07,07
					DB 00,01,01,02,02,03,03,04,04,05,05,06,06,07,07,08
					DB 00,01,01,02,02,03,04,04,05,05,06,07,07,08,08,09
					DB 00,01,01,02,03,03,04,05,05,06,07,07,08,09,09,#A
					DB 00,01,01,02,03,04,04,05,06,07,07,08,09,#A,#A,#B
					DB 00,01,02,02,03,04,05,06,06,07,08,09,#A,#A,#B,#C
					DB 00,01,02,03,03,04,05,06,07,08,09,#A,#A,#B,#C,#D
					DB 00,01,02,03,04,05,06,07,07,08,09,#A,#B,#C,#D,#E
VolumeM				DB 00,01,02,03,04,05,06,07,08,09,#A,#B,#C,#D,#E,#F



SetRetriggerACommand	LD A,1
						LD (AyRetriggerMarker),A
						RET
SetRetriggerBCommand	LD A,2
						LD (AyRetriggerMarker),A
						RET
PlayRetriggerCCommand	LD A,3
						LD (AyRetriggerMarker),A
						RET
RetriggerBackout		XOR A			;reset trig-marker before exit
						LD (AyRetriggerMarker),A ;
						LD L,#0D		;retrig R13
						LD A,(AyR13_EnvelopeShape)	;env-form
						LD H,A			;and back 2 playa
RetriggerOut			LD BC,#FFFD
						OUT (C),L
						LD B,#BF
						OUT (C),H
						RET
RetriggNow			CALL RetriggerOut
					INC L			;next reg
					CALL RetriggerOut
					CALL RetriggerBackout
					JR PlayCont


PlayerShutUper	LD BC,#E00						;затык регов нулями (0d-00)
				LD HL,AyR0_ChannelAfinePitch
regszeros		LD (HL), C
				INC HL
				DJNZ regszeros
				OR #FF
				LD (SetShapeOrNo+1),A			;в пилу FF
				LD L,A
				LD H,A
				LD (PlayCont+1),HL				;в плэйконт FFFF
PlayerOuter		LD HL,AyR13_EnvelopeShape
				LD C,#FD
				LD DE,#FFBF
				LD A,(HL)
SetShapeOrNo	CP 0
				JR Z,PLAI2TR
				LD (SetShapeOrNo+1),A
				PUSH AF
				LD A, #D
				LD B, D
				OUT (C),A
				LD B, E
				POP AF
				OUT (C),A
PLAI2TR			LD A,(AyRetriggerMarker) ;check marker		;сделать маркировку в обработчике проверить
				LD HL,#0000
				DEC A					;проверить что там вообще в А было до ДЕК А (была пила)
				JR Z,RetriggNow;chan A
				INC L
				INC L
				DEC A
				JR Z,RetriggNow;chan B
				INC L
				INC L
				DEC A
				JR Z,RetriggNow;chan C
PlayCont		LD DE,0
				LD HL,(AyR11_EnvelopeFine)
				OR A
				SBC HL,DE
				LD DE,#FFBF
				JR Z,RegsWr
					LD HL,(AyR11_EnvelopeFine)
					LD (PlayCont+1),HL
					LD A,#C
					LD B,D
					OUT (C),A
					LD B,E
					OUT (C),H
					DEC A
					LD B,D
					OUT (C),A
					LD B, E
					OUT (C),L
RegsWr			LD HL,AyR10_ChannelCvolume	
				LD A,#A
rwrcont			LD B,D
				OUT (C),A
				LD B,E
				OUTD
				DEC A
				JP P,rwrcont
				RET

AyRetriggerMarker			DB 0
AyR0_ChannelAfinePitch		DB 0
AyR1_ChannelAcoursePitch	DB 0
AyR2_ChannelBfinePitch		DB 0
AyR3_ChannelBcoursePitch	DB 0
AyR4_ChannelCfinePitch		DB 0
AyR5_ChannelCcoursePitch	DB 0
AyR6_NoisePitch				DB 0
AyR7_Mixer					DB 0
AyR8_ChannelAvolume			DB 0
AyR9_ChannelBvolume			DB 0
AyR10_ChannelCvolume		DB 0
AyR11_EnvelopeFine			DB 0
AyR12_EnvelopeCourse		DB 0
AyR13_EnvelopeShape			DB 0

NoteInChanAwasPlayedIfFF	DB 0
NoteInChanBwasPlayedIfFF	DB 0
NoteInChanCwasPlayedIfFF	DB 0






;----------------------------------------------------------Обработчик А
;ix=#c000
;ix+0=ENV ABC
;ix+1=ENV ABC
;ix+2=NoteFromTable(C-1=#01 ... B-8=#60) A
;ix+3=SampleNumber (1=01....W=#20) A
;ix+4=FirstHalfByte=Shape SecondHalfByte=Volume (CF=C is Shape, F is Volume) A
;ix+5=ImageNumber (1=01....W=#20) A
;ix+6=CommandNumber A
;ix+7=CommandParams A
GetDataChannelA
			CALL GetDelayCommandAndParametrsA
			LD A, (NoteInChanAwasPlayedIfFF)
			OR  A
			JR NZ, GetNoteA			;выход если FF
			LD A, (IX+2)
			OR  A
			RET Z						;нет ноты - выходим в обработку следующего канала
PNOTEA		CP  #6D					;если стоит R--
			JR NZ, PNOTEA2			;то затыкаем
			OR  #FF					;канал
			LD (PlayNoteOrR__A+1), A	;и
			RET						;выходим в обработку следующего канала

GetNoteA	LD A, (IX+2)
			OR  A
			JR Z, GetSampleA
			JR PNOTEA
PNOTEA2		DEC A
			LD HL, CurrentHeigth
			ADD A, (HL)
			LD C, A
			LD HL,  PLO4+1
			LD A, (HL)
			LD (NoteAport1+1), A
			LD A, C
			LD (NoteAport2+1), A
			LD (HL), C
			LD A, #C3
			LD (C2highToLow_CAlow2HighA), A
			LD HL, 0
			LD (GetSlideValueA+1), HL
			LD (PortamentoDifferenceA+1), HL
			LD HL, NoteInChanAwasPlayedIfFF
			LD A, (HL)
			OR  A
			LD A, 0
			JR NZ, PLA4
			LD A, #C9					;set no portamento
PLA4		LD (PlayPortamentoACommand), A
			LD (HL), #FF
			CALL ResetSampleParamsA
			CALL ResetImageParamsA
			LD (PlayNoteOrR__A+1), A

GetSampleA	LD A, (IX+3)
			OR  A
			JR Z, GetShapeA
			LD C, A
			LD A, (IX+2)		;берем форму пилы
			OR  A				;даже если 
			JR Z, GetShapeA		;не установлена нота
			CP  #6D				;проверить
			JR NC, GetShapeA
			LD A, C
			DEC A
			PUSH AF
			CALL GetSamplesLoops
			LD A, (HL)
			LD (GetSampleLengthA+1), A
			INC HL
			LD A, (HL)
			LD (GetSampleLoopStartA+1), A
			INC HL
			LD A, (HL)
			LD (GetSampleLoopEndA+1), A
			POP AF
			ADD A, A
			LD HL, SamplesAdressesTable		;выборка сэмпла из таблицы
			call _A_num_toHL
			;CALL AaddHL		;оптимизируй
			;CALL _HL_toHL
			LD (SetSampleFromTableA+1), HL
			CALL ResetSampleParamsA
			LD (PlayNoteOrR__A+1), A

GetShapeA	LD A, (IX+4)	;выбор 'полубайта' формы пилы (отсеивание громкости)
			AND #F0
			RLCA 
			RLCA 
			RLCA 
			RLCA 
			OR A
			JR Z,GetVolumeA
PLWAVEF		PUSH AF
			LD A,#F
			LD (SetShapesA+1),A
			POP AF
			CP #F
			JR Z,GetImageA		;если пила F то уходим на имеджи????
PLWAVEC		LD (AyR13_EnvelopeShape),A
			OR #FF
			LD (SetShapeOrNo+1),A
			LD L,A
			LD H,L
			LD (PlayCont+1),HL
			LD A, #1F
			LD (SetShapesA+1),A
			LD H,(IX+0)
			LD L,(IX+1)
			LD (EnvFromEditorA+1),HL

GetImageA	LD A, (IX+5)
			OR A
			JR NZ,gimagea
			OR #FF
			LD (SetNoImageA+1), A
			JR GetVolumeA		;RETRIG A
gimagea		DEC A
			PUSH AF
			CALL GetImagesLoops
			LD A,(HL)			;длина имеджа из таблицы
			LD (GetImageLengthA+1),A		;
			INC HL
			LD A,(HL)			;начало лупа имеджа из таблицы
			LD (GetImageLoopStartA+1),A		;
			INC HL
			LD A,(HL)			;конец лупа имеджа из таблицы
			LD (GetImageLoopEndA+1),A		;
			POP AF
			ADD A,A
			LD HL,ImagesAdressesTable
			call _A_num_toHL
			;CALL AaddHL	;оптимизируй
			;CALL _HL_toHL
			LD (SetImageFromTableA+1),HL
			CALL ResetImageParamsA				;
			LD (SetNoImageA+1), A	;если ноль - играем имедж, если ФФ - не играем


GetVolumeA	LD A, (IX+4)			;выбор 'полубайта' громкости (отсеивание формы пилы)
			AND #F
			JR Z, GetCommandsA
			ADD A, A
			ADD A, A
			ADD A, A
			ADD A, A
			LD HL, VolumeTable
			CALL AaddHL
			LD (SetVolumeFromTableA+1), HL		;на выходе адрес на громкость в таблице громкости


GetCommandsA
			LD A,(IX+6)			;все команды кроме delay!
			OR A				;в поле команд А (Первый символ команды... Xxx)
			RET Z				;если А=0 - то команды нет
			DEC A						;берем А из поля команд если 1 - то слайд
			JR Z,GetSlideUpACommand
			DEC A
			JR Z,GetSlideDownACommand	;если 1 - то слайд
			DEC A
			JR Z,PlayPortamentoACommand
			DEC A
			JR Z,GetNoiseACommand
			DEC A
			JP Z,SetRetriggerACommand
			;dec a
			;JR Z,GetSlideUpEnvACommand
			RET

PlayPortamentoACommand
			NOP			;RET
NoteAport1	LD A, 0		;номер первой ноты
			CALL PortamentoTonesTableCalc
			LD E, (HL)	;tone 
			INC HL		;to
			LD D, (HL)	;dec
NoteAport2	LD A, 0		;номер второй ноты
			CALL PortamentoTonesTableCalc
			LD C, (HL)
			INC HL
			LD B, (HL)
			EX  DE, HL
			OR  A
			SBC HL, BC	
			LD (PortamentoDifferenceA+1), HL
			LD A, #C2			;JP NZ,	;от высокого к низкому
			JR C, ComAport
			LD A, #CA			;JP Z,	;от низкого к высокому
ComAport	LD (C2highToLow_CAlow2HighA), A
			LD E, (IX+7)		;параметры команды 
			LD H, 0
			LD L, E
			JR C, ComAporta
			LD L, H
			LD D, L
			OR  A
			SBC HL, DE
ComAporta	LD (GetSlideValueA+1), HL
			RET

GetDelayCommandAndParametrsA		;проверить переместить чуть выше
			LD A, (IX+6)
			OR  A
			RET Z				;выход если нет команды 
			CP  #F
			RET NZ				;выход если это команда НЕ Fxx
			LD A, (IX+7)
			OR  A
			JR Z, SetVolumeTableToBaseA	;выход если это F00
			CP  3
			RET C				;выход если дэлай ниже 3
			LD (DelayValue+1), A
			RET

SetVolumeTableToBaseA
			LD HL, VolumeTable					;				проверить
			LD (SetVolumeFromTableA+1), HL
			RET

GetSlideUpACommand
			LD E,(IX+7)
			LD HL, 0
			LD D,L
			OR A
			SBC HL,DE
			LD (GetSlideValueA+1), HL
			LD A, #C3						;включаем слайд А
			LD (C2highToLow_CAlow2HighA), A
			RET

GetSlideDownACommand
			LD L,(IX+7)
			LD H,0
			LD (GetSlideValueA+1), HL
			LD A,#C3		
			LD (C2highToLow_CAlow2HighA), A
			RET

GetNoiseACommand
			LD A,(IX+7)
			AND #1F
			LD (AddNoisePitchA+1), A
			RET

; GetSlideUpEnvACommand
			; LD E,(IX+7) 	;тут параметры команды (два значения типа xFF)
			; LD HL, 0
			; LD D,L
			; OR A
			; SBC HL,DE
			; LD (GetSlideValueA+1), HL
			; LD A, #C3						;включаем слайд А
			; LD (C2highToLow_CAlow2HighA), A
			; RET



;----------------------------------------------------------Обработчик Б
;ix+8=NoteFromTable(C-1=#01 ... B-8=#60) B
;ix+9=SampleNumber (1=01....W=#20) B
;ix+#0A=FirstHalfByte=Shape SecondHalfByte=Volume (CF=C is Shape, F is Volume) B
;ix+#0B=ImageNumber (1=01....W=#20) B
;ix+#0C=CommandNumber B
;ix+#0D=CommandParams B
GetDataChannelB
		CALL GetDelayCommandAndParametrsB
		LD A, (NoteInChanBwasPlayedIfFF)
		OR  A
		JR NZ, GetNoteB
		LD A, (IX+8)
		OR  A
		RET Z
PNOTEB	CP  #6D
		JR NZ, PNOTEB2
		OR  #FF
		LD (PlayNoteOrR__B+1), A
		RET
GetNoteB
		LD A, (IX+8)
		OR  A
		JR Z, GetSampleB
		JR PNOTEB
PNOTEB2	DEC A
		LD HL, CurrentHeigth
		ADD A, (HL)
		LD C, A
		LD HL,  PLUN1+1
		LD A, (HL)
		LD (NoteBport1+1), A
		LD A, C
		LD (NoteBport2+1), A
		LD (HL), C
		LD A, #C3
		LD (PLREG2), A
		LD HL, 0
		LD (PLR1Z+1), HL
		LD (PLR2Z+1), HL
		LD HL, NoteInChanBwasPlayedIfFF
		LD A, (HL)
		OR  A
		LD A, 0
		JR NZ, PLB4
		LD A, #C9
PLB4	LD (PlayPortamentoBCommand), A
		LD (HL), #FF
		CALL ResetImageParamsB
		CALL ResetSampleParamsB
		LD (PlayNoteOrR__B+1), A
		
GetSampleB	LD A, (IX+9)
		OR  A
		JR Z, GetShapeB
		LD C, A
		LD A, (IX+8)
		OR  A
		JR Z, GetShapeB
		CP  #6D
		JR NC, GetShapeB
		LD A, C
		DEC A
		PUSH AF
		CALL GetSamplesLoops
		LD A, (HL)
		LD (GetSampleLengthB+1), A
		INC HL
		LD A, (HL)
		LD (GetSampleLoopStartB+1), A
		INC HL
		LD A, (HL)
		LD (GetSampleLoopEndB+1), A
		POP AF
		ADD A, A
		LD HL, SamplesAdressesTable
		call _A_num_toHL
		;CALL AaddHL	;оптимизируй
		;CALL _HL_toHL
		LD (SetSampleFromTableB+1), HL
		CALL ResetSampleParamsB
		LD (PlayNoteOrR__B+1), A
GetShapeB
		LD A, (IX+#A)
		AND #F0
		RLCA 
		RLCA 
		RLCA 
		RLCA 
		OR  A
		JR Z, GetVolumeB
		PUSH AF
		LD A, #F
		LD (SetShapesB+1), A
		POP AF
		CP  #F
		JR Z, GetImageB
		LD (AyR13_EnvelopeShape), A
		OR  #FF
		LD (SetShapeOrNo+1), A
		LD L, A
		LD H, L
		LD (PlayCont+1), HL
		LD A, #1F
		LD (SetShapesB+1), A
		LD H, (IX+0)
		LD L, (IX+1)
		LD (EnvFromEditorB+1), HL
GetImageB
		LD A, (IX+#B)
		OR  A
		JR NZ, gimageb
		OR  #FF
		LD (SetNoImageB+1), A
		JR GetVolumeB
gimageb	DEC A
		PUSH AF
		CALL GetImagesLoops
		LD A, (HL)
		LD (GetImageLengthB+1), A
		INC HL
		LD A, (HL)
		LD (GetImageLoopStartB+1), A
		INC HL
		LD A, (HL)
		LD (GetImageLoopEndB+1), A
		POP AF
		ADD A, A
		LD HL, ImagesAdressesTable
		call _A_num_toHL
		;CALL AaddHL	;оптимизируй
		;CALL _HL_toHL
		LD (SetImageFromTableB+1), HL
		CALL ResetImageParamsB
		LD (SetNoImageB+1), A
GetVolumeB
		LD A,(IX+#A)
		AND #F
		JR Z, GetCommandsB
		ADD A,A						; оптимизируй
		ADD A,A
		ADD A,A
		ADD A,A
		LD HL,VolumeTable
		CALL AaddHL
		LD (SetVolumeFromTableB+1), HL
GetCommandsB
		LD A,(IX+#C)
		OR A
		RET Z
		DEC A
		JR Z,GetSlideUpBCommand
		DEC A
		JR Z,GetSlideDownBCommand
		DEC A
		JR Z,PlayPortamentoBCommand
		DEC A
		JR Z,GetNoiseBCommand
		DEC A
		JP Z,SetRetriggerBCommand
		RET
PlayPortamentoBCommand
		NOP
NoteBport1
		LD A, 0
		CALL PortamentoTonesTableCalc
		LD E, (HL)
		INC HL
		LD D, (HL)
NoteBport2
		LD A, 0
		CALL PortamentoTonesTableCalc
		LD C, (HL)
		INC HL
		LD B, (HL)
		EX  DE, HL
		OR  A
		SBC HL, BC
		LD (PLR2Z+1), HL
		LD A, #C2
		JR C, ComBport
		LD A, #CA
ComBport
		LD (PLREG2), A
		LD E,(IX+#D)
		LD H,0
		LD L,E
		JR C,ComBportb
		LD L,H
		LD D,L
		OR A
		SBC HL,DE
ComBportb
		LD (PLR1Z+1), HL
		RET

GetDelayCommandAndParametrsB
		LD A,(IX+#C)
		OR A
		RET Z
		CP #F
		RET NZ
		LD A,(IX+#D)
		OR A
		JR Z,SetVolumeTableToBaseB
		CP 3				   ;GlobalDelayInEditor B
		RET C
		LD (DelayValue+1), A
		RET
SetVolumeTableToBaseB
		LD HL, VolumeTable
		LD (SetVolumeFromTableB+1), HL
		RET

GetSlideUpBCommand
		LD E,(IX+#D)
		LD HL,0
		LD D,L
		OR  A
		SBC HL, DE
		LD (PLR1Z+1), HL
		LD A, #C3
		LD (PLREG2), A
		RET
GetSlideDownBCommand
		LD L, (IX+#D)
		LD H, 0
		LD (PLR1Z+1), HL
		LD A, #C3
		LD (PLREG2), A
		RET
GetNoiseBCommand
		LD A, (IX+#D)
		AND #1F
		LD (AddNoisePitchB+1), A
		RET


;----------------------------------------------------------Обработчик Ц
;ix+#0E=NoteFromTable(C-1=#01 ... B-8=#60) B
;ix+#0F=SampleNumber (1=01....W=#20) B
;ix+#10=FirstHalfByte=Shape SecondHalfByte=Volume (CF=C is Shape, F is Volume) B
;ix+#11=ImageNumber (1=01....W=#20) B
;ix+#12=CommandNumber B
;ix+#13=CommandParams B
GetDataChannelC
		CALL GetDelayCommandAndParametrsC
		LD A, (NoteInChanCwasPlayedIfFF)
		OR  A
		JR NZ,GetNoteC
		LD A, (IX+#E)
		OR  A
		RET Z
PLC1J	CP #6D
		JR NZ,PLC4J
		OR #FF
		LD (PlayNoteOrR__C+1), A
		RET
GetNoteC	LD A,(IX+#0E)
		OR A
		JR Z,GetSampleC
		JR PLC1J
PLC4J	DEC A
		LD HL, CurrentHeigth
		ADD A, (HL)
		LD C, A
		LD HL,  POC4+1
		LD A, (HL)
		LD (NoteCport1+1), A
		LD A, C
		LD (NoteCport2+1), A
		LD (HL), C
		LD A, #C3
		LD (PLREC), A
		LD HL, 0
		LD (PSLIDC+1), HL
		LD (PRCC+1), HL
		LD HL, NoteInChanCwasPlayedIfFF
		LD A, (HL)
		OR  A
		LD A, 0
		JR NZ,PLC5
		LD A, #C9
PLC5	LD (PlayPortamentoCCommand), A
		LD (HL), #FF
		CALL ResetImageParamsC
		CALL ResetSampleParamsC
		LD (PlayNoteOrR__C+1), A
GetSampleC
		LD A, (IX+#F)
		OR A
		JR Z,GetShapeC
		LD C, A
		LD A, (IX+#E)
		OR A
		JR Z,GetShapeC
		CP #6D
		JR NC,GetShapeC
		LD A, C
		DEC A
		PUSH AF
		CALL GetSamplesLoops
		LD A, (HL)
		LD (GetSampleLengthC+1), A
		INC HL
		LD A, (HL)
		LD (GetSampleLoopStartC+1), A
		INC HL
		LD A, (HL)
		LD (GetSampleLoopEndC+1), A
		POP AF
		ADD A, A
		LD HL, SamplesAdressesTable
		call _A_num_toHL
		;CALL AaddHL	;оптимизируй
		;CALL _HL_toHL
		LD (SetSampleFromTableC+1), HL
		CALL ResetSampleParamsC
		LD (PlayNoteOrR__C+1), A
GetShapeC
		LD A, (IX+#10)
		AND #F0
		RLCA 
		RLCA 
		RLCA 
		RLCA 
		OR  A
		JR Z, GetVolumeC
		PUSH AF
		LD A, #F
		LD (SetShapesC+1), A
		POP AF
		CP  #F
		JR Z, GetImageC
		LD (AyR13_EnvelopeShape), A
		OR  #FF
		LD (SetShapeOrNo+1), A
		LD L, A
		LD H, L
		LD (PlayCont+1), HL
		LD A, #1F
		LD (SetShapesC+1), A
		LD H, (IX+0)
		LD L, (IX+1)
		LD (EnvFromEditorC+1), HL
GetImageC
		LD A, (IX+#11)
		OR  A
		JR NZ, gimagec
		OR  #FF
		LD (SetNoImageC+1), A
		JR GetVolumeC
gimagec	DEC A
		PUSH AF
		CALL GetImagesLoops
		LD A, (HL)
		LD (GetImageLengthC+1), A
		INC HL
		LD A, (HL)
		LD (PLBANC4+1), A
		INC HL
		LD A, (HL)
		LD (GetImageLoopEndC+1), A
		POP AF
		ADD A, A
		LD HL, ImagesAdressesTable
		call _A_num_toHL
		;CALL AaddHL	;оптимизируй
		;CALL _HL_toHL
		LD (SetImageFromTableC+1), HL
		CALL ResetImageParamsC
		LD (SetNoImageC+1), A
GetVolumeC
		LD A, (IX+#10)
		AND #F
		JR Z, PLC13
		ADD A, A							; оптимизируй
		ADD A, A
		ADD A, A
		ADD A, A
		LD HL, VolumeTable
		CALL AaddHL
		LD (SetVolumeFromTableC+1), HL
PLC13	LD A, (IX+#12)
		OR  A
		RET Z
		DEC A
		JR Z, GetSlideUpCCommand
		DEC A
		JR Z, GetSlideDownCCommand
		DEC A
		JR Z, PlayPortamentoCCommand
		DEC A
		JR Z, GetNoiseCCommand
		DEC A
		JP Z,PlayRetriggerCCommand
		RET
		
PlayPortamentoCCommand	NOP 
NoteCport1	LD A, 0
		CALL PortamentoTonesTableCalc
		LD E, (HL)
		INC HL
		LD D, (HL)
NoteCport2	LD A, 0
		CALL PortamentoTonesTableCalc
		LD C, (HL)
		INC HL
		LD B, (HL)
		EX  DE, HL
		OR  A
		SBC HL, BC
		LD (PRCC+1), HL
		LD A, #C2
		JR C, ComCport
		LD A, #CA
ComCport	LD (PLREC), A
		LD E, (IX+#13)
		LD H, 0
		LD L, E
		JR C, ComCportc
		LD L, H
		LD D, L
		OR  A
		SBC HL, DE
ComCportc	LD (PSLIDC+1), HL
		RET

GetDelayCommandAndParametrsC
		LD A, (IX+#12)
		OR  A
		RET Z
		CP  #F
		RET NZ
		LD A, (IX+#13)
		OR  A
		JR Z, SetVolumeTableToBaseC
		CP  3				   ;GlobalDelayInEditor C
		RET C
		LD (DelayValue+1), A
		RET
SetVolumeTableToBaseC	LD HL, VolumeTable
		LD (SetVolumeFromTableC+1), HL
		RET

GetSlideUpCCommand
		LD E, (IX+#13)
		LD HL, 0
		LD D, L
		OR  A
		SBC HL, DE
		LD (PSLIDC+1), HL
		LD A, #C3
		LD (PLREC), A
		RET
GetSlideDownCCommand
		LD L, (IX+#13)
		LD H, 0
		LD (PSLIDC+1), HL
		LD A, #C3
		LD (PLREC), A
		RET
GetNoiseCCommand
		LD A, (IX+#13)
		AND #1F
		LD (AddNoisePitchC+1), A
		RET





	display "PLAYER MIXER = ",Player
;--------------------------------------------------------Микшер
Player			CALL PlayNoteOrR__A
				CALL PlayNoteOrR__B
				CALL PlayNoteOrR__C
NoiseMixerA		LD A, 0
ToneMixerA		OR  0
NoiseMixerB		OR  0
ToneMixerB		OR  0
NoiseMixerC		OR  0
ToneMixerC		OR  0
				LD (AyR7_Mixer),  A
getShapeA		LD A, (SetShapesA+1)
				CP  #F
				JR Z, getShapeB
PLWAVE1			LD A, (PLRA+1)
				OR  A
				JR Z, getShapeB
EnvFromSampleA	LD BC, 0		;from sample
EnvFromEditorA	LD HL, 0		;from ENV column

				OR  A
				SBC HL, BC
				
			
										;ld h,0			; отрубаем старший байт огибайки (выполним в виде команды)
										;
										;							NOP
										;							ЭТО ВЫЗЫВАЕМ ТОЛЬКО ИЗ КОМАНДЫ! ИНАЧЕ НАМ ЗАСРЕТ СТАРШАЙ БАЙТ.... НО ЭТО НЕ ТОЧНО - ПРОВЕРИТЬ))))
										;							ld A,H	ИЗНАЧАЛЬНОЕ ЗНАЧЕНИЕ ВПОСЛЕ СЛОЖЕНИЯ
										;							CP CHISLO - IZ KOMANDY
										;							JR C,PEREHOD ESLI MENSHE 
										;							LD H,CHISLO - IZ KOMANDY
										;		


										;ВРОДЕ ХОРОШИЙ ВАРИАНТ.... НО ВОТ ВОПРОС ЧТО БУДЕТ ЕСЛИ В Х (АШ) БУДЕТ НОЛЬ....????????? НАДО ТРАССИРОВАТЬ ВРОДЕ ВСЕ РАБОТАЕТ
										;							В ХЛ = РЕЗУЛЬТАТ МАТЕМАТИКИ
										;							ld A,H	- ИЗНАЧАЛЬНОЕ ЗНАЧЕНИЕ ВПОСЛЕ СЛОЖЕНИЯ ВЫИЧТАНИЯ
										;							LD E,#XX = ЧИСЛО ИЗ КОМАНДЫ
										;							CP E - IZ KOMANDY
										;							RET C ЕСЛИ А МЕНЬШЕ КОМАНДЫ, ТО ВЫХОД НЕ МЕНЯЯ РЕГИСТРА ((H) АШ ОСТАЛЬСЯ ПРЕЖНИМ)
										;							LD H,E	ИНАЧЕ ЗАПИСЫВАЕМ ПАРАМЕТР КОМАНДЫ В H (АШ)
										;							RET ПРОДОЛЖАЕМ
								


;ОТКЛЮЧЕНИЕ СТАРШЕГО БАЙТА ОГИБАЮЩЕЙ (применимо например в слайде енвелопы)
;если что - ИСПОЛЬЗУЕМ ЭТОТ - ВПОЛНЕ РАБОЧИЙ ВАРИК
;ВАЖНО! всегда при инициализации нового трака или в самом тракере когда отпустили кнопку играния - установи E=#FF !!!!!!!!!!!!!!!!!
;данная фича будет работать так же как и команда установки скорости - от команды до команды, при ините установить ФФ!!!!
;влияет на весь трак начиная от команды до следующей команды!
;независит (ессесна) от места установки (на ноте или просто, хоть в другом канале ставь - как скорость!!!)	
;				ld a,h
;				ld e,10
;				cp e
;				jr c,nochhla
;				ld h,e
;nochhla				
				LD (AyR11_EnvelopeFine), HL
getShapeB		LD A, (SetShapesB+1)
				CP  #F
				JR Z, getShapeC
				LD A, (PLRB+1)
				OR  A
				JR Z, getShapeC
EnvFromSampleB	LD BC, 0
EnvFromEditorB	LD HL, 0
				OR  A
				SBC HL, BC
				LD (AyR11_EnvelopeFine), HL
getShapeC		LD A, (SetShapesC+1)
				CP  #F
				JR Z, getVolumeA
				LD A, (PLRC+1)
				OR  A
				JR Z, getVolumeA
EnvFromSampleC	LD BC, 0
EnvFromEditorC	LD HL, 0
				OR  A
				SBC HL, BC
				LD (AyR11_EnvelopeFine), HL
getVolumeA		LD A, (ChanA_OnOff)
				OR  A
				JR Z, getVolumeB
				XOR A
				LD (AyR8_ChannelAvolume), A
getVolumeB		LD A, (ChanB_OnOff)
				OR  A
				JR Z, getVolumeC
				XOR A
				LD (AyR9_ChannelBvolume), A
getVolumeC		LD A, (ChanC_OnOff)
				OR  A
				JR Z, GoToOut
				XOR A
				LD (AyR10_ChannelCvolume), A
GoToOut			JP  PlayerOuter


;--------------------------------------------------------Нотник А
PlayNoteOrR__A	LD A, 0
				OR  A
				JP  Z, ChannelA
				XOR A
				LD (VolumeCalcA+1), A
				LD (ToneMixerA+1), A
				LD (PLRA+1), A
				CALL DisableNoiseA
				XOR A
				JR AYR8A
ChannelA		CALL SamplerA
VolumeCalcA		LD A, 0
SetVolumeFromTableA
				LD HL, VolumeM
				CALL AaddHL
				LD A, (HL)
PLRA			OR  0
SetShapesA		AND #F
AYR8A			LD (AyR8_ChannelAvolume),  A
SetNoImageA		LD A, 0
				OR  A
				JP  Z, PLORNA
				LD BC, 0
				JR PLO1
PLORNA			CALL ImagerA
PLO1			LD A, (NoiseMixerA+1)
				OR  A
				JR NZ, PLO4
PLO2			LD A, 0
				ADD A, C
AddNoisePitchA	ADD A, 0
				LD (AyR6_NoisePitch),  A
PLO4			LD A, 0
				ADD A, B
				CALL GetToneFromNotes
PortamentoDifferenceA
				LD HL, 0
GetSlideValueA	LD BC, 0
				ADD HL, BC
				LD (PortamentoDifferenceA+1), HL
				BIT 7, H
C2highToLow_CAlow2HighA
				JP  PLR0				;jp plr0 if no slides or portamento ;jp nz, plr0 if Portamento
				ADD HL, DE								;пока не понял что это
				LD (AyR0_ChannelAfinePitch),  DE		;
				LD HL, 0								;
				LD (PortamentoDifferenceA+1), HL		;
				LD (GetSlideValueA+1), HL				;
				RET										;
PLR0			ADD HL, DE								;делаем слайд тона
				LD (AyR0_ChannelAfinePitch),  HL		;
				RET										;


;--------------------------------------------------------Нотник Б
PlayNoteOrR__B	LD A, 0
				OR  A
				JP  Z, ChannelB
				XOR A
				LD (VolumeCalcB+1), A
				LD (ToneMixerB+1), A
				LD (PLRB+1), A
				CALL DisableNoiseB
				XOR A
				JR AYR8B
ChannelB		CALL SamplerB
VolumeCalcB		LD A, 0
SetVolumeFromTableB
				LD HL, VolumeM
				CALL AaddHL
				LD A, (HL)
PLRB			OR  0
SetShapesB		AND #F
AYR8B			LD (AyR9_ChannelBvolume),  A
SetNoImageB		LD A, 0
				OR  A
				JP  Z, PLUN4
				LD BC, 0
				JR PLUN3
PLUN4			CALL ImagerB
PLUN3			LD A, (NoiseMixerB+1)
				OR  A
				JR NZ, PLUN1
NoiseSampleB	LD A, 0
				ADD A, C
AddNoisePitchB	ADD A, 0
				LD (AyR6_NoisePitch),  A
PLUN1			LD A, 0
				ADD A, B
				CALL GetToneFromNotes
PLR2Z			LD HL, 0
PLR1Z			LD BC, 0
				ADD HL, BC
				LD (PLR2Z+1), HL
				BIT 7, H
PLREG2			JP  PLRE0	;C3 or CA
				ADD HL, DE
				LD (AyR2_ChannelBfinePitch),DE
				LD HL, 0
				LD (PLR2Z+1), HL
				LD (PLR1Z+1), HL
				RET
PLRE0			ADD HL, DE
				LD (AyR2_ChannelBfinePitch),HL
				RET

;--------------------------------------------------------Нотник Ц
PlayNoteOrR__C	LD A, 0
				OR  A
				JP  Z, ChannelC
				XOR A
				LD (VolumeCalcC+1), A
				LD (ToneMixerC+1), A
				LD (PLRC+1), A
				CALL DisableNoiseC
				XOR A
				JR AYR8C
ChannelC		CALL SamplerC
VolumeCalcC		LD A, 0
SetVolumeFromTableC
				LD HL, VolumeM
				CALL AaddHL
				LD A, (HL)
PLRC			OR  0
SetShapesC		AND #F
AYR8C			LD (AyR10_ChannelCvolume), A
SetNoImageC		LD A, 0
				OR  A
				JP  Z, PLORNC
				LD BC, 0
				JR POC1
PLORNC			CALL ImagerC
POC1			LD A, (NoiseMixerC+1)
				OR  A
				JR NZ, POC4
POC2			LD A, 0
				ADD A, C
AddNoisePitchC	ADD A, 0
				LD (AyR6_NoisePitch),  A
POC4			LD A, 0
				ADD A, B
				CALL GetToneFromNotes
PRCC			LD HL, 0
PSLIDC			LD BC, 0
				ADD HL, BC
				LD (PRCC+1), HL
				BIT 7, H
PLREC			JP  PLRE4
				ADD HL, DE
				LD (AyR4_ChannelCfinePitch),  DE
				LD HL, 0
				LD (PRCC+1), HL
				LD (PSLIDC+1), HL
				RET
PLRE4			ADD HL, DE
				LD (AyR4_ChannelCfinePitch),  HL
				RET


;----------------------------------------------------- Выборка Сэмплов канала А
SamplerA	CALL Bank16
SamplaA		LD A, 0
			LD C, A
GetSampleLengthA								; RLS
			CP  0
GetSampleLoopEndA
			CP  0
			JR NZ, PLY5							; RLS
GetSampleLoopStartA
			LD A, 0
			DEC A
PLY5		INC A
			LD (SamplaA+1), A
			LD L, C
			LD H, 0
			LD B, H
			ADD HL, HL
			ADD HL, HL
			ADD HL, BC
SetSampleFromTableA
			LD BC, SamplesTable			;SAMPLES A
			ADD HL, BC
PLY7		LD A, 0
			ADD A, (HL)
			BIT 7, (HL)
			JR Z, PLY8
			LD (PLY7+1), A
PLY8		LD (PLO2+1), A
			BIT 6, (HL)
			LD A,%00001000			;#8
			JR NZ, PLY9
			XOR A
PLY9		LD (NoiseMixerA+1), A
			INC HL
			LD E, (HL)
			INC HL
			LD D, (HL)
			INC HL
			LD A, D
			EX  DE, HL
PLY10		LD BC, 0
			ADD HL, BC
			BIT 7, A
			JR Z, PLY11
			LD (PLY10+1), HL
PLY11		BIT 6, A
			LD A, %00000001			;1
			JR NZ, PLY12
			XOR A
PLY12		LD (ToneMixerA+1), A
			PUSH HL
			EX  DE, HL
			LD DE,  PLY14+1
			LD A, (HL)
			LD C, A
			AND #F
			LD B, A
			LD A, (DE)
			BIT 5, C
			JR Z, PLY14
			BIT 4, C
			JR NZ, PLY13
			CP  #F
			JR Z, PLY14
			INC A
			LD (DE), A
			JP  PLY14
PLY13		CP  #F1
			JR Z, PLY14
			DEC A
			LD (DE), A
			JP  PLY14
PLY14		LD A, 0
			BIT 7, A
			JP  NZ, PLY15
			ADD A, B
			CP  #10
			JP  C, VolumeCurrentA
			LD A, #F
			JP  VolumeCurrentA
PLY15		ADD A, B
			CP  #10
			JP  C, VolumeCurrentA
			XOR A
VolumeCurrentA
			LD (VolumeCalcA+1), A
			EX  DE, HL
			INC DE
			LD A, (DE)
			LD L, A
			RLA 
			SBC A, A
			LD H, A
			LD A, C
PLY17		LD BC, 0
			ADD HL, BC
			BIT 7, A
			JR Z, PLY18
			LD (PLY17+1), HL
PLY18		LD (EnvFromSampleA+1), HL
			BIT 6, A
			LD A, %00010000				;#10
			JR NZ, PLY19
			XOR A
PLY19		LD (PLRA+1), A
			POP DE
			RET


;----------------------------------------------------- Выборка Сэмплов канала Б
SamplerB	CALL Bank16
SamplaB		LD A, 0
			LD C, A
GetSampleLengthB
			CP  0
GetSampleLoopEndB
			CP  0
			JR NZ, PLY25
GetSampleLoopStartB
			LD A, 0
			DEC A
PLY25		INC A
			LD (SamplaB+1), A
			LD L, C
			LD H, 0
			LD B, H
			ADD HL, HL
			ADD HL, HL
			ADD HL, BC
SetSampleFromTableB
			LD BC, SamplesTable						;в BC уже давно лежит Адрес Сампла
			ADD HL, BC								;?
CheckGlideInSampleB
			LD A, 0									;нойс	;байт 0 = нойс
			ADD A, (HL)								;гуляем по самплу
			BIT 7, (HL)								;
			JR Z, NoGlideNoiseInB					;нет глайда  - тогда записываем нойс
			LD (CheckGlideInSampleB+1), A			;иначе ставим шаг глайда Нойса 	;+01(dec)=81; +15(dec)=8f ;-16(dec)=#90; -01(dec)=#9f
NoGlideNoiseInB
			LD (NoiseSampleB+1), A					;записали нойс 
			BIT 6, (HL)								;проверяем битик 
			LD A, %00010000							;#10
			JR NZ, WriteNoiseMixerAndCheckToneB		;если маска Нойса стоит, то дальше
			XOR A									;иначе маску нойса сбрасываем - нойс не поем
WriteNoiseMixerAndCheckToneB
			LD (NoiseMixerB+1), A					;записали в Микшер
			INC HL									;;байт 1,2 = тон	тон тут	....идем дальше по самплу
			LD E, (HL)								;
			INC HL									;
			LD D, (HL)								;DE=Tone Frequency ;-0001=#1fff	(#5fff если нет маски, #9f00 если есть маски и есть глайд, #df00 если есть глайд но нет маски);+0001=#0001 ;-4096=#1000; +4095=#0fff ; бит 6 установлен если слайд ;
			INC HL									;байт 4=?
			LD A, D									;сохраняем в А рег Д, в котором 00=нет глайда тона, #80=есть глайд тона
			EX  DE, HL								;ХЛ=Tone Frequency
PLY30		LD BC, 0								;смещение Тона;+4=#8004,#0008,#800c,... три тика..... +4096=#0000, #9000, #2000, #b000
			ADD HL, BC								;складываем в ХЛ=тон
			BIT 7, A
			JR Z, PLY31
			LD (PLY30+1), HL						;записываем Глайд Тона (сдвинутый тон) (учитывая седьмой битик), если нет Глайда, то переходим далее
PLY31		BIT 6, A								;А=80 глайд тона в сампле, А=00 нет глайда тона
			LD A, %00000010							;2
			JR NZ, PLY32
			XOR A
PLY32		LD (ToneMixerB+1), A
			PUSH HL
			EX  DE, HL
			LD DE,  PLY34+1
			LD A, (HL)
			LD C, A
			AND #F
			LD B, A
			LD A, (DE)
			BIT 5, C
			JR Z, PLY34
			BIT 4, C
			JR NZ, PLY33
			CP  #F
			JR Z, PLY34
			INC A
			LD (DE), A
			JP  PLY34
PLY33		CP  #F1
			JR Z, PLY34
			DEC A
			LD (DE), A
			JP  PLY34
PLY34		LD A, %00000000			;0
			BIT 7, A
			JP  NZ, PLY35
			ADD A, B
			CP  #10
			JP  C, VolumeCurrentB
			LD A, #F
			JP  VolumeCurrentB
PLY35		ADD A, B
			CP  #10
			JP  C, VolumeCurrentB
			XOR A
VolumeCurrentB
			LD (VolumeCalcB+1), A
			EX  DE, HL
			INC DE
			LD A, (DE)
			LD L, A
			RLA 
			SBC A, A
			LD H, A
			LD A, C
PLY37		LD BC, 0
			ADD HL, BC
			BIT 7, A
			JR Z, PLY38
			LD (PLY37+1), HL
PLY38		LD (EnvFromSampleB+1), HL
			BIT 6, A
			LD A, %00010000				;#10
			JR NZ, PLY39
			XOR A
PLY39		LD (PLRB+1), A
			POP DE
			RET

;----------------------------------------------------- Выборка Сэмплов канала Ц
SamplerC	CALL Bank16
SamplaC		LD A, 0
			LD C, A
GetSampleLengthC
			CP  0
GetSampleLoopEndC
			CP  0
			JR NZ, PLY44
GetSampleLoopStartC
			LD A, 0
			DEC A
PLY44		INC A
			LD (SamplaC+1), A
			LD L, C
			LD H, 0
			LD B, H
			ADD HL, HL
			ADD HL, HL
			ADD HL, BC
SetSampleFromTableC
			LD BC, SamplesTable			;SAMPLES C
			ADD HL, BC
PLY46		LD A, 0
			ADD A, (HL)
			BIT 7, (HL)
			JR Z, PLY47
			LD (PLY46+1), A
PLY47		LD (POC2+1), A
			BIT 6, (HL)
			LD A, %00100000		;#20
			JR NZ, PLY48
			XOR A
PLY48		LD (NoiseMixerC+1), A
			INC HL
			LD E, (HL)
			INC HL
			LD D, (HL)
			INC HL
			LD A, D
			EX  DE, HL
PLY49		LD BC, 0
			ADD HL, BC
			BIT 7, A
			JR Z, PLY50
			LD (PLY49+1), HL
PLY50		BIT 6, A
			LD A, 4
			JR NZ, PLY51
			XOR A
PLY51		LD (ToneMixerC+1), A
			PUSH HL
			EX  DE, HL
			LD DE,  PLY53+1
			LD A, (HL)
			LD C, A
			AND #F
			LD B, A
			LD A, (DE)
			BIT 5, C
			JR Z, PLY53
			BIT 4, C
			JR NZ, PLY52
			CP  #F
			JR Z, PLY53
			INC A
			LD (DE), A
			JP  PLY53
PLY52		CP  #F1
			JR Z, PLY53
			DEC A
			LD (DE), A
			JP  PLY53
PLY53		LD A, 0
			BIT 7, A
			JP  NZ, PLY54
			ADD A, B
			CP  #10
			JP  C, VolumeCurrentC
			LD A, #F
			JP  VolumeCurrentC
PLY54		ADD A, B
			CP  #10
			JP  C, VolumeCurrentC
			XOR A
VolumeCurrentC
			LD (VolumeCalcC+1), A
			EX  DE, HL
			INC DE
			LD A, (DE)
			LD L, A
			RLA 
			SBC A, A
			LD H, A
			LD A, C
PLY56		LD BC, 0
			ADD HL, BC
			BIT 7, A
			JR Z, PLY57
			LD (PLY56+1), HL
PLY57		LD (EnvFromSampleC+1), HL
			BIT 6, A
			LD A, %00010000				;#10
			JR NZ, PLY5X
			XOR A
PLY5X		LD (PLRC+1), A
			POP DE
			RET











;------------------------------------------------------Выборка Имеджа А
ImagerA			CALL Bank14
ImagaA			LD A, 0
				LD L, A
GetImageLengthA								; RLS
				CP  0
GetImageLoopEndA			
				CP  0
				JR NZ, PORN5
GetImageLoopStartA			
				LD A, 0
				DEC A
PORN5			INC A
				LD (ImagaA+1), A
				LD H, 0
				ADD HL, HL
SetImageFromTableA
				LD BC, ImagesTable;ImageNamesTable+#200  ;ORNAMENTS A HERE
				ADD HL, BC
				LD C, (HL)
				INC HL
CheckBit6SlideToneImageA
				LD A, 0
				ADD A, (HL)
				BIT 6, C
				JR Z, PORN8
				LD (CheckBit6SlideToneImageA+1), A
PORN8			LD B, A
CheckBit7SlideNoiseImageA
				LD A, 0
				ADD A, C
				BIT 7, C
				JR Z, PORNA
				LD (CheckBit7SlideNoiseImageA+1), A
PORNA			LD C, A
				RET


;------------------------------------------------------Выборка Имеджа Б
ImagerB			CALL Bank14
ImagaB			LD A, 0
				LD L, A
GetImageLengthB
				CP  0
GetImageLoopEndB
				CP  0
				JR NZ, PLBANA5
GetImageLoopStartB
				LD A, 0
				DEC A
PLBANA5			INC A
				LD (ImagaB+1), A
				LD H, 0
				ADD HL, HL
SetImageFromTableB
				LD BC, ImagesTable;ImageNamesTable+#200  ;ORNAMENTS B
				ADD HL, BC
				LD C, (HL)
				INC HL
CheckBit6SlideToneImageB
				LD A, 0
				ADD A, (HL)
				BIT 6, C
				JR Z, PLBANA8
				LD (CheckBit6SlideToneImageB+1), A
PLBANA8			LD B, A
CheckBit7SlideNoiseImageB
				LD A, 0
				ADD A, C
				BIT 7, C
				JR Z, PLBANA10
				LD (CheckBit7SlideNoiseImageB+1), A
PLBANA10		LD C, A
				RET


;------------------------------------------------------Выборка Имеджа Ц
ImagerC			CALL Bank14
ImagaC			LD A, 0
				LD L, A
GetImageLengthC	
				CP  0
GetImageLoopEndC
				CP  0
				JR NZ, PLBANC5
PLBANC4			LD A, 0
				DEC A
PLBANC5			INC A
				LD (ImagaC+1), A
				LD H, 0
				ADD HL, HL
SetImageFromTableC
				LD BC, ImagesTable;ImageNamesTable+#200  ;ORNAMENTS C
				ADD HL, BC
				LD C, (HL)
				INC HL
CheckBit6SlideToneImageC
				LD A, 0
				ADD A, (HL)
				BIT 6, C
				JR Z, notonsldimgC
				LD (CheckBit6SlideToneImageC+1), A
notonsldimgC	LD B, A
CheckBit7SlideNoiseImageC
				LD A, 0
				ADD A, C
				BIT 7, C
				JR Z, nonoissldimgC
				LD (CheckBit7SlideNoiseImageC+1), A
nonoissldimgC	LD C, A
				RET




;-----------------------------------------------------------------------
GetAllDataToPlay	PUSH IX
					PUSH HL
					POP IX
					CALL GetDataChannelA
					CALL GetDataChannelB
					CALL GetDataChannelC
					POP IX
					RET






;--------------------------------------------------------------------


















	display "LoadImageDiskMenu = ",LoadImageDiskMenu
;-----------------------------------------------------------------------------------ОПЕАЦИИ С ФАЙЛАМИ ТУТ
LoadImageDiskMenu
	;	display "LoadImageProcedure",LoadImageDiskMenu
		LD HL, tLDSM
TRSI3	LD DE, tLDIMG
		LD BC, 4
		LDIR 
		CALL SampleImageNumberWindow
		CALL PrintString
		DB "LOAD IMAGE",0
		CALL ImageNumberSaveLoadPrint
		CALL SampleNumberSaveLoadEntering
		LD HL, TrdPrintImages
		LD (DMC0+1), HL
		CALL TRSVLD
		LD HL,#6969					;"iiii";file extension images
		CALL TrdosFilesFilterPrt
		CALL TrDosIfErrorsInSysTrack
		CALL TrdLoaderAndCheckerOver64Sectors
		LD HL, #4017
		LD A, (HL)
		OR  A
		JP  NZ, WrongSongFormat
		LD DE, txt_Image
		LD HL, #4000
		LD B, 7
		CALL SignatureChecker
		JP  NZ, WrongSongFormat
		EX  DE, HL
		call LdSvImageSampleDiskMenu
		; LD A, (NumberImageSampleToSaveLoad)
		; DEC A
		; LD L, A
		; LD H, 0
		; ADD HL, HL
		; ADD HL, HL
		; ADD HL, HL
		; ADD HL, HL
		LD BC, ImageNamesTable
		ADD HL, BC
		EX  DE, HL
TRSI4	CALL Bank14
		LD BC, #10
		LDIR 
TRSI5	INC HL
TRSI6	EX  DE, HL
		LD A, (NumberImageSampleToSaveLoad)
		DEC A
		LD C, A
		CALL GetImagesLoops
		EX  DE, HL
TRSI7	LD A, (HL)
		LD BC, 3
		LDIR 
		INC A
		ADD A, A
		LD C, A
		EX  DE, HL
		LD A, (NumberImageSampleToSaveLoad)
		DEC A
		ADD A, A
		LD HL, ImagesAdressesTable
			call _A_num_toHL
			;CALL AaddHL	;оптимизируй
			;CALL _HL_toHL
		EX  DE, HL
		LDIR 
		JP  BackToMainMenu_ReInit;_cls

SaveImageDiskMenu
	;	display "SaveImageDiskMenu",SaveImageDiskMenu
		LD HL, tSVSAMP
		LD DE, tLDIMG
		LD BC, 4
		LDIR 
		CALL SampleImageNumberWindow
TRSI8	CALL PrintString
		DB "SAVE IMAGE",0
		CALL ImageNumberSaveLoadPrint
		CALL SampleNumberSaveLoadEntering
		LD HL, TrdPrintImages
		LD (DMC0+1), HL
		CALL TRSVLD
TRSI9	LD HL,#6969					;"iiii"
		CALL TrdosFilesFilterPrt
		call ClearScreenAndAttrs
		LD DE, #4000
		LD HL, txt_Image
		LD BC, 7
		LDIR
		call LdSvImageSampleDiskMenu
		; LD A, (NumberImageSampleToSaveLoad)
		; DEC A
		; LD L, A
		; LD H, 0
		; ADD HL, HL
		; ADD HL, HL
		; ADD HL, HL
		; ADD HL, HL
		LD BC, ImageNamesTable
		ADD HL, BC
		CALL Bank14
		LD BC, #10
		LDIR 
		XOR A
		LD (DE), A
		INC DE
		LD A, (NumberImageSampleToSaveLoad)
		DEC A
		CALL GetImagesLoops
TRSI11	LD A, (HL)
		LD BC, 3
		LDIR 
		INC A
		ADD A, A
		LD C, A
		LD B, 0
TRSI12	LD A, (NumberImageSampleToSaveLoad)
		DEC A
		ADD A, A
		LD HL, ImagesAdressesTable
		
			JP SaveImSamDiskMenu

LdSvImageSampleDiskMenu	LD A, (NumberImageSampleToSaveLoad)
						DEC A
						LD L, A
						LD H, 0
						; ADD HL, HL
						; ADD HL, HL
						; ADD HL, HL
						; ADD HL, HL
							jp HLx16
							;ret

			; CALL AaddHL
			; CALL _HL_toHL
			; LDIR 
			; EX  DE, HL
			; LD DE, #4000
			; OR  A
			; SBC HL, DE
			; LD (SYS5C00+#E8), HL		;file len (ili adres tablicy sektorov pri proverke)
			; LD C, L
			; LD B, H
			; CALL Bank17
			; LD HL, #4000
			; LD DE, #C000
			; LDIR 
			; JP  TrdDosSysTrackSaver







;---------------------------------------------------------------
;tr dos trdos трдос
;trdosbeg	display "LoadSampleProcedure=",LoadSampleDiskMenu
;loaderbeg	display "Tr-Dos Loaders & Savers, Bank #14=",trdosbeg	;переместить все в основную память и удалить ексчейнджер СДЕЛАНО

LoadSampleDiskMenu
		;	display "LoadSampleDiskMenu",LoadSampleDiskMenu
			LD HL, tLDSM
			LD DE, tLDSMPL
TRSI1		LD BC, 4
			LDIR 
			CALL SampleImageNumberWindow
			CALL PrintString
tTRSILO		DB "LOAD SAMPLE",0
			CALL SampleNumberSaveLoadPrint
			CALL SampleNumberSaveLoadEntering
			LD HL, TrdPrintSamples
			LD (DMC0+1), HL
			CALL TRSVLD
			LD HL,#7373					;"ssss";file extension
			CALL TrdosFilesFilterPrt
			CALL TrDosIfErrorsInSysTrack
			CALL TrdLoaderAndCheckerOver64Sectors
			LD DE, txt_Sample
			LD HL, #4000
			LD B, 8
			CALL SignatureChecker
			JP  NZ, WrongSongFormat
			LD A, (#4018)
			OR  A
			JP  NZ, WrongSongFormat
			EX  DE, HL
			LD A, (NumberImageSampleToSaveLoad)
				call LdSvImageSampleDiskMenu
				; DEC A
				; LD L, A
				; LD H, 0
				; ADD HL, HL
				; ADD HL, HL
				; ADD HL, HL
				; ADD HL, HL
			LD BC, SamplesNamePlace
			ADD HL, BC
			EX  DE, HL
			CALL Bank16
			LD BC, #10
			LDIR 
			INC HL
			EX  DE, HL
TRSI2		LD A, (NumberImageSampleToSaveLoad)
			DEC A
			LD C, A
			CALL GetSamplesLoops
			EX  DE, HL
			LD A, (HL)
			LD BC, 3
			LDIR 
			INC A
			PUSH HL
			LD L, A
			LD H, 0
			ADD HL, HL
			ADD HL, HL
			CALL AaddHL
			LD B, H
			LD C, L
			POP HL
			EX  DE, HL
			LD A, (NumberImageSampleToSaveLoad)
			DEC A
			ADD A, A
			LD HL, SamplesAdressesTable
				call _A_num_toHL
				;CALL AaddHL	;оптимизируй
				;CALL _HL_toHL
			EX  DE, HL
			LDIR 
			JP  BackToMainMenu_ReInit;_cls

	;display "SaveSampleListerMenu___________________________", SaveSampleListerMenu

;для записи из листера
;SaveSampleListerMenu
			 ; ld hl,CurSamImgLists+1
			 ; ld (slsmx+1),hl
			 ; jr SaveSampleListerMenuXx
		
SaveSampleDiskMenu
		;display "SaveSampleDiskMenu",SaveSampleDiskMenu
			LD HL, tSVSAMP
			LD DE, tLDSMPL
			LD BC, 4
			LDIR 
			CALL SampleImageNumberWindow
			CALL PrintString
tTRSISVSM	DB "SAVE SAMPLE",0
		CALL SampleNumberSaveLoadPrint
		CALL SampleNumberSaveLoadEntering
		LD HL, TrdPrintSamples
		LD (DMC0+1), HL

SaveSampleListerMenuXx		
		CALL TRSVLD
		LD HL,#7373					;"ssss"
		CALL TrdosFilesFilterPrt
	call ClearScreenAndAttrs


SaveSampleListerMenuX
		LD DE, #4000
		LD HL, txt_Sample
		LD BC, 8
		LDIR 
slsmx	LD A, (NumberImageSampleToSaveLoad)
			call LdSvImageSampleDiskMenu
			; DEC A
			; LD L, A
			; LD H, 0
			; ADD HL, HL
			; ADD HL, HL
			; ADD HL, HL
			; ADD HL, HL
		LD BC, SamplesNamePlace;		#C000								;ИСПРАВИТЬ !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
		ADD HL, BC
		CALL Bank16
		LD BC, #10
		LDIR 
		XOR A
		LD (DE), A
		INC DE
		LD A, (NumberImageSampleToSaveLoad)
		DEC A
		CALL GetSamplesLoops
		LD A, (HL)
		LD BC, 3
		LDIR 
		INC A
		PUSH HL
		LD L, A
TRSI13	LD H, 0
		ADD HL, HL
		ADD HL, HL
		CALL AaddHL
		LD B, H
		LD C, L
		POP HL
		LD A, (NumberImageSampleToSaveLoad)
		DEC A
		ADD A, A
		LD HL, SamplesAdressesTable
		
SaveImSamDiskMenu
				call _A_num_toHL
				;CALL AaddHL	;оптимизируй
				;CALL _HL_toHL
			LDIR 
			EX  DE, HL
			LD DE, #4000
			OR  A
			SBC HL, DE
			LD (SYS5C00+#E8), HL			;file len (ili adres tablicy sektorov pri proverke)
					LD C, L
					LD B, H
					CALL Bank17
					LD HL, #4000
					LD DE, #C000				;ИСПРАВИТЬ! на метку (типа SampleSaveLoadPlace или на существующую SamplesNamePlace)
					LDIR 
			JP  TrdDosSysTrackSaver
;saverend
;		display "SampleImage Saver Len: ", saverend-saverbeg

SampleImageNumberWindow			CALL ScrRestoreFromC000bank1F												; проверить
								EI 
								HALT 
								CALL Bank10
								CALL DrawWindow
								DW #4808
								DW #5908
								DW #040E
								DW WindowColors
								LD HL, #830
								LD (PositionXY+1), HL
								RET

SampleNumberSaveLoadPrint		LD HL, #B33
								LD (PositionXY+1), HL
								CALL PrintString
								DB "SAMPLE: ",0
								RET

ImageNumberSaveLoadPrint		LD HL, #B34
								LD (PositionXY+1), HL
								CALL PrintString
								DB "IMAGE: ",0
								RET

SampleNumberSaveLoadEntering	LD A, 1
								LD (NumberImageSampleToSaveLoad), A
PRN0							LD HL, (PositionXY+1)
								PUSH HL
								LD A, (NumberImageSampleToSaveLoad)
								CP  #A
								JR C, PRN1
								ADD A, 7
PRN1							ADD A, #30
								RST #10
								POP HL
								LD (PositionXY+1), HL
PRN2							CALL KeyScaner
								EX  AF, AF'
								CALL Beep
								EX  AF, AF'
								CP  #D
								RET Z
								CP  7
								JP  Z, BackToMainMenu_ReInit
							;CP  #E
							;JP  Z, BackToMainMenu_ReInit
								CP  #1F
								JP  Z, BackToMainMenu_ReInit
								LD C, A
PRN22							CALL SampsImgsColumEdtr
								JR C, PRN2
								OR  A
								JR Z, PRN2
								LD (NumberImageSampleToSaveLoad), A
								JR PRN0








SaveModuleDiskMenu
		display "SaveModuleDiskMenu = ",SaveModuleDiskMenu
		LD HL, tSVSAMP
		LD DE, tLDMOD
		LD BC, 4
		LDIR 
			LD HL, TrdPrintModules
			LD (DMC0+1), HL
			CALL TRSVLD
			LD A, (DM02+1)
			LD (SYS5C00+#E5), A
			LD HL,#5959					;"YYYY"
				CALL TrdosFilesFilterPrt
					;;CALL Bank14
						;;LD DE,PlaceForExchangePagesCodes	;IMBROS
						;;LD HL,TRDRX1						;раньше компилятор валялся в #14 банке... сейчас он в #10
						;;LD BC,KompilatorEnd-Kompilator
						;;LDIR 
							LD HL,#C000											;ИСПРАВИТЬ !!!!!!!!!!!!!!! ModuleSaveLoadAddres 
							LD (CKX1+1), HL
									CALL Kompilator								;SampleImageEditorWorkPlace проверить ! это было фаталити!)))
	;check lenght here if more then 16384, then sorry :)
										LD (CompiledModuleLength),HL
											PUSH HL
											PUSH DE
												OR A
												LD DE,#4000
												EXD
												SBC HL,DE
												EXD
											POP DE
											POP HL
												JP C,ModuleLengthOverflow						;максимум 16384 байта может быть модуль
												JP  TrdDosSysTrackSaver


LoadModuleDiskMenu
		display "LoadModuleDiskMenu = ", LoadModuleDiskMenu
		LD HL, tLDSM
		LD DE, tLDMOD
		LD BC, 4
		LDIR 
			LD HL, TrdPrintModules
			LD (DMC0+1), HL
			CALL TRSVLD
			LD HL,#5959 ;YYYY MMMM MMYY #4D59
			CALL TrdosFilesFilterPrt
			CALL TrDosIfErrorsInSysTrack
			CALL TrdLoaderAndCheckerOver64Sectors



;now check file format aka signature like Module:
				LD HL, txt_Module
				LD DE, #4000
				LD B, 8
				CALL SignatureChecker
				JP  NZ, WrongSongFormat
				CALL ClearWholeSongData   ;CHECK FORMAT OK? THEN CLEAR OLD SONG
;now check and set tone table
				CALL CheckAndSetToneTableAfterLoading
;now start dekompile
				LD HL, #4008
				LD DE, txt_ComposerInfo
				LD B, #2A
;--------------------------------------------------------------------------------------------ДЕКОМПИЛЯТОР ТУТ

;ноты				C-1...B-8	=	#60...................................................#BF; CO-CB = резерв (в демо версии видимо 9ая октава, можно использовать под новые команды)
;сэмплы				1.....W		=	#CC,#01...........................................#CC,#1F
;сэмплы и орнаменты	1.....W		=	#CE...................................................#EC
;форма пилы			F.....0		=	#нота, #40, #3E, #LL, #HH.......#нота, #40, #31, #LL, #HH ; пила F записывается так: #нота,#3F,#сэмпл ... без учета параметров енвелопы. А не теряется ли у нас перваый стринг?
DecompileSong
		display "DecompileSong, Bank #10 = ",DecompileSong
			PUSH BC
			LD A, (HL)
			CALL TrdCharsFilter
			CP  #20 ;00-1F ?
			JR NC, DK1 ;
			LD A, #20   ;then 20
DK1			LD (HL), A
			LDI
			POP BC
			DJNZ	DecompileSong
		LD HL, #4045
		LD A, (HL)
		INC HL
		LD (GlobalDelayInEditor), A
		LD A, (HL)
		INC HL
		LD (CurrentPosition), A
		LD A, (HL)
		OR  A
		JP  NZ, WrongSongFormat
		INC HL
		LD A, (HL)
		OR  A
		JP  NZ, WrongSongFormat
		INC HL
		LD A, (HL)
		DEC A
		JP  NZ, WrongSongFormat
		INC HL
		LD A, (HL)
		OR  A
		JP  NZ, WrongSongFormat
		INC HL
		LD E, (HL)
		INC HL
		LD D, (HL)
		INC HL
		LD (DK10+1), DE
		LD E, (HL)
		INC HL
		LD D, (HL)
		INC HL
		PUSH HL
		XOR A
		OR  E
		OR  D
		JR Z, DK2

		LD HL, #4000	;SAMPLE NAMES
		ADD HL, DE
		LD DE, DecompileModAddr											;ПРОВЕРИТЬ
		CALL Bank16
		CALL LDMV3

DK2		POP HL
		LD E, (HL)
		INC HL
		LD D, (HL)
		XOR A
		OR  E
		OR  D
		JR Z, DK3

		LD HL, #4000	;ORNAMENT NAMES
		ADD HL, DE
		LD DE, ImageNamesTable
		CALL Bank14
		CALL LDMV3





DK3		LD HL, #40D4 ;positions
		LD DE, PaternsHeigthTable
		LD LX, 0
DK4		LD A, (HL)
		INC A
		JR Z, DK5
		LDI
		LDI
		INC LX
		JR DK4
DK5		LD A, LX
		DEC A
		LD (PositionsLoop), A
		LD DE, #5400
		PUSH DE
		LD BC, #20FF
DK6		LD HL, #40D4
		INC C
DK7		LD A, (HL)
		INC HL
		INC HL
		CP  #FF
		JR Z, DK8
		CP  C
		JR NZ, DK7
		LD (DE), A
		INC DE
DK8		DJNZ	DK6
		OR  #FF
		LD (DE), A
		POP HL
DK9		LD A, (HL)
		INC HL
		CP  #FF
		JP  Z, DK20
		LD (DEK0),A
		PUSH HL
DK10	LD HL,0
		LD C,A
		ADD A,A
		ADD A,C
		ADD A,A
		CALL AaddHL
		CALL Bank17

		DI 
		LD (DK11+1), SP
		LD DE, DecompileModAddr
		ADD HL, DE
		LD SP, HL
		POP HL
		ADD HL, DE
		LD (DK12+1), HL
		POP HL
		ADD HL, DE
		LD (DK13+1), HL
		POP HL
		ADD HL, DE
		LD (DK14+1), HL
DK11	LD SP,0

DK12	LD HL,0
		LD DE,#4800
		LD BC,#400
		LDIR 

DK13	LD HL,0
		LD B,4
		LDIR 
DK14	LD HL,0
		LD B,4
		LDIR 
		LD A,(DEK0)
		CALL GetAddrOfPattern
		PUSH HL
		POP IX
		LD A, C
		CALL SwitchBank_SetToBanker
		
		LD HL, #4800
		LD (DK15+1), HL
		LD HL, #4C00
		LD (DK16+1), HL
		LD HL, #5000
		LD (DK17+1), HL

		XOR A
		LD (DEK1),A
		LD (DEK2),A
		LD (DEK3),A
		LD (DK49+1),A
		LD (DK62+1),A
		LD (DK76+1),A
		LD C, A
DK15	LD DE, 0;PATTERN
		PUSH BC
		LD HL,DEK1
		DEC (HL)
		JP P,DK16
		LD (HL), 0
		LD A, (DE)
		INC A
		JR Z, DK19
		CALL DK46
		LD (DK15+1), DE
DK16	LD DE, 0
		LD HL, DEK2
		DEC (HL)
		JP  P, DK17
		LD (HL), 0
		CALL DK64
		LD (DK16+1), DE
DK17	LD DE, 0
		LD HL, DEK3
		DEC (HL)
		JP  P, DK18
		LD (HL), 0
		CALL DK78
		LD (DK17+1), DE
DK18	POP BC
		LD DE, #14
		ADD IX, DE
		INC C
		JR DK15

DK19	POP BC
		LD A, (DEK0)
		LD HL, PatternSizesInEditorTable
		CALL AaddHL
		LD (HL), C
		POP HL
		JP DK9
DK20	LD BC, #2000	;SAMPLES
DK21	PUSH BC
		CALL Bank17
		LD A, C
		ADD A, A
		LD HL,  DecompileModAddr+#52
				call _A_num_toHL
				;CALL AaddHL	;оптимизируй
				;CALL _HL_toHL
		XOR A
		OR H
		OR L
		JR Z,DK22
		PUSH BC
		LD BC, DecompileModAddr
		ADD HL, BC
		LD DE, #4800
		PUSH DE
		LD BC, #300
		LDIR 
		CALL Bank16
		POP DE
		POP BC
		LD A, C
		CALL GetSamplesLoops
		LD A, (DE)
		INC DE
		LD B, A
		LD (HL), A
		INC HL
		LD A, (DE)
		INC DE
		LD (HL), A
		INC HL
		LD A, (DE)
		INC DE
		LD (HL), A
		INC HL
		LD A, C
		ADD A, A
		LD HL, SamplesAdressesTable
		CALL AaddHL
		CALL _HL_toDE
		INC B
		LD HL, #4803
		CALL DK30
DK22	POP BC
		INC C
		DJNZ	DK21	;chek if F400

		LD BC, #2000
DK23	PUSH BC
		CALL Bank17
		LD A, C
		ADD A, A
		LD HL,  DecompileModAddr+#94
				call _A_num_toHL
				;CALL AaddHL	;оптимизируй
				;CALL _HL_toHL
		XOR A
		OR  H
		OR  L
		JR Z, DK25
		PUSH BC
		LD BC, DecompileModAddr			;
		ADD HL, BC
		LD DE, #4800
		PUSH DE
		LD BC, #200
		LDIR 
		CALL Bank14
		POP DE
		POP BC
		LD A, C
		CALL GetImagesLoops
		LD A, (DE)
		INC DE
		LD B, A
		LD (HL), A
		INC HL
		LD A, (DE)
		INC DE
		LD (HL), A
		INC HL
		LD A, (DE)
		INC DE
		LD (HL), A
		INC HL
		LD A, C
		ADD A, A
		LD HL, ImagesAdressesTable
		CALL AaddHL
		CALL _HL_toDE
		INC B
		LD HL, #4803
DK24	PUSH BC
		LDI
		LDI
		POP BC
		DJNZ	DK24
DK25	POP BC
		INC C
		DJNZ	DK23
		JP  BackToMainMenu_ReInit_cls

DK30	PUSH BC
		LDI
		LD C, (HL)
		INC HL
		LD A, (HL)
		AND #1F
		LD B, A
		LD A, (HL)
		AND #C0
		INC HL
		PUSH HL
		LD HL, 0
		OR  A
		SBC HL, BC
		LD C, A
		LD A, H
		AND #1F
		OR  C
		LD H, A
		EX  DE, HL
		LD (HL), E
		INC HL
		LD (HL), D
		INC HL
		EX  DE, HL
		POP HL
		LDI
		LDI
		POP BC
		DJNZ	DK30
		RET

DK40	SUB #40
DK41	LD (DEK1),A
		RET

DK42	INC A
		LD (IX+3),A
		JR DK46

DK43	SUB #20
		OR A
		JR Z, DK47
		LD C, A
		LD A, (IX+4)
		AND #F0
		OR C
		LD (IX+4),A
		JR DK46
DK47	LD (IX+6),#F
		LD (IX+7),0
		JR DK46
DK48	SUB #30
		OR A
		JR Z,LDE26
		RRCA
		RRCA
		RRCA
		RRCA
		AND #F0
		CP #F0
		PUSH AF
		LD C, A
		LD A, (IX+4)
		AND #F
		OR C
		LD (IX+4),A
		POP AF
		JR Z,DK46

DK49	LD A,0
		LD (IX+5),A
		LD A,(DE)
		INC DE
		LD (IX+1),A
		LD A,(DE)
		INC DE
		LD (IX+0),A
		JR DK46

LDE26   LD (IX+2),#6D
		RET

DK46	LD A, (DE)  ;CHAN A
		INC DE
		CP #20
		JR C,DK42
		CP #30
		JR C,DK43
		CP #40
		JR C,DK48
		CP #60
		JR C,DK40
		CP #CC
		JR C,DK51
		CP #ED	  ;1
		JR C,DK56
		CP #ED	  ;2
		JR Z,DK53
		CP #EE	  ;3
		JR Z,DK55
		CP #EF	  ;4,5
		JR Z,DK52
		LD A,(DE)
		INC DE
		LD (IX+6),#F
		LD (IX+7),A
		JR DK46

DK51	SUB #5F
		LD (IX+2),A
		RET

DK52	LD A,(DE)
		INC DE
		LD (IX+7),A
		CP #FE  ;#FF
		JR Z,TRIDECA
		LD (IX+6),4
		JR DK46

TRIDECA LD (IX+6),5
		XOR A
		LD (IX+7),A
		JR DK46

DK53	INC DE	  ;sld 2
		LD A,(DE)
		LD C,2
		OR A
		DEC DE
		LD A,(DE)
		INC DE
		INC DE
		JP P,DK54
		LD C,1
		NEG
DK54	LD (IX+6),C
		LD (IX+7),A
		JR DK46

DK55	LD A,(DE)   ;port 3
		INC DE
		LD (IX+6),3
		LD (IX+7),A
		JR DK46

DK56	SUB #CC	 ;sld 1
		LD (IX+5),A
		LD (DK49+1),A
		LD A,(IX+4)
		AND #F0
		JP NZ,DK46
		LD A,(IX+4)
		OR #F0
		LD (IX+4),A
		JP DK46

DK57	SUB #40
		LD (DEK2),A
		RET

DK58	INC A
		LD (IX+9),A
		JR DK64

DK59	SUB #20
		OR A
		JR Z,DK60
		LD C,A
		LD A,(IX+#A)
		AND #F0
		OR C
		LD (IX+#A),A
		JR DK64

DK60	LD (IX+#C),#F
		LD (IX+#D),0
		JR DK64

DK61	SUB #30
		OR A
		JR Z, DK63
		RRCA
		RRCA
		RRCA
		RRCA
		AND #F0
		CP #F0
		PUSH AF
		LD C,A
		LD A,(IX+#A)
		AND #F
		OR C
		LD (IX+#A),A
		POP AF
		JR Z,DK64

DK62
		LD A, 0
		LD (IX+#B),A
		LD A, (DE)
		INC DE
		LD (IX+1),A
		LD A, (DE)
		INC DE
		LD (IX+0),A
		JR DK64

DK63
		LD (IX+8),#6D
		RET

DK64	LD A,(DE)  ;CHAN B
		INC DE
		CP #20
		JR C,DK58
		CP #30
		JR C,DK59
		CP #40
		JR C,DK61
		CP #60
		JR C,DK57
		CP #CC
		JR C,DK65
		CP #ED
		JR C,DK70
		CP #ED
		JR Z,DK67
		CP #EE
		JR Z,DK69
		CP #EF
		JR Z,DK66
		LD A,(DE)
		INC DE
		LD (IX+#C),#F
		LD (IX+#D),A
		JR DK64
DK65
		SUB #5F
		LD (IX+8),A
		RET

TRIDECB LD (IX+#0C),5
		XOR A;CPL
		LD (IX+#0D),A
		JR DK64
DK66	LD A,(DE)   ;4 and 5
		INC DE
		LD (IX+#0D),A
		CP #FE; FF
		JR Z,TRIDECB
		LD (IX+#0C),4
		JR DK64


DK67	INC DE
		LD A, (DE)
		LD C, 2
		OR  A
		DEC DE
		LD A, (DE)
		INC DE
		INC DE
		JP  P, DK68
		LD C, 1
		NEG
DK68
		LD (IX+#C), C
		LD (IX+#D), A
		JR DK64
DK69
		LD A, (DE)
		INC DE
		LD (IX+#C), 3
		LD (IX+#D), A
		JP  DK64
DK70
		SUB #CC
		LD (IX+#B), A
		LD (DK62+1), A
		LD A, (IX+#A)
		AND #F0
		JP  NZ, DK64
		LD A, (IX+#A)
		OR  #F0
		LD (IX+#A), A
		JP  DK64

DK71
		SUB #40
		LD (DEK3),  A
		RET
DK72
		INC A
		LD (IX+#F), A
		JR DK78
DK73
		SUB #20
		OR  A
		JR Z, DK74
		LD C, A
		LD A, (IX+#10)
		AND #F0
		OR  C
		LD (IX+#10), A
		JR DK78
DK74
		LD (IX+#12), #F
		LD (IX+#13), 0
		JR DK78
DK75
		SUB #30
		OR  A
		JR Z, DK77
		RRCA
		RRCA
		RRCA
		RRCA

		AND #F0
		CP  #F0
		PUSH AF
		LD C, A
		LD A, (IX+#10)
		AND #F
		OR  C
		LD (IX+#10), A
		POP AF
		JR Z, DK78

DK76
		LD A, 0
		LD (IX+#11), A
		LD A, (DE)
		INC DE
		LD (IX+1),  A
		LD A, (DE)
		INC DE
		LD (IX+0),  A
		JR DK78
DK77
		LD (IX+#E), #6D
		RET
DK78	LD A,(DE)   ;CHAN C
		INC DE
		CP #20
		JR C,DK72
		CP #30
		JR C,DK73
		CP #40
		JR C,DK75
		CP #60
		JR C,DK71
		CP #CC
		JR C,DK79
		CP #ED
		JR C,DK84
		CP #ED
		JR Z,DK81
		CP #EE
		JR Z,DK83
		CP #EF
		JR Z,DK80
		LD A,(DE)
		INC DE
		LD (IX+#12), #F
		LD (IX+#13), A
		JR DK78
DK79
		SUB #5F
		LD (IX+#E), A
		RET

TRIDECC LD (IX+#12),5
		XOR A;CPL
		LD (IX+#13),A
		JR DK78
DK80	LD A,(DE)   ;4 and 5
		INC DE
		LD (IX+#13),A
		CP #FE		;FF
		JR Z,TRIDECC
		LD (IX+#12),4
		JR DK78

DK81	INC DE
		LD A,(DE)
		LD C,2
		OR A
		DEC DE
		LD A,(DE)
		INC DE
		INC DE
		JP P,DK82
		LD C,1
		NEG
DK82
		LD (IX+#12),C
		LD (IX+#13),A
		JR DK78
DK83
		LD A, (DE)
		INC DE
		LD (IX+#12),3
		LD (IX+#13),A
		JR DK78
DK84
		SUB #CC
		LD (IX+#11), A
		LD (DK76+1), A
		LD A, (IX+#10)
		AND #F0
		JP  NZ, DK78
		LD A, (IX+#10)
		OR  #F0
		LD (IX+#10), A
		JP  DK78

DEK0	DB 0
DEK1	DB 0
DEK2	DB 0
DEK3	DB 0



		display "NAMES PACKER = ",SVC1															; УБРАТЬ В КОМПИЛЛЕР !!!!
;Z-z чутка пофиксил пакер, вроде работает лучше чем костыль и уж темболее лучше чем в оригинале
SVC1	PUSH DE  
		LD DE,#4800 
		LD BC,#200
		LDIR 
		XOR A
		LD (DE),A
		POP DE
		CALL Bank17
		DEC DE
		LD HL,#4800
SVC1A	LD BC,#2080 
		INC DE
		LD A,(HL)
		INC HL
		OR  A
		ld (de),a
		RET Z     ;?
SVC1B	LD (DE),A
		CP B
		JR NZ,SVC1A
SVC1C	LD A, C
		LD (DE),A
		INC C ;C=#80
		JR Z,SVC1A
		LD A,(HL)
		or a
		jr z,SVC1A
		INC HL
		CP B
		JR Z,SVC1C
		LD C,#80
		INC DE
		JR SVC1B







	display "DEpacker NAMES = ",LDMV3
;-------------------------------------------------------------------------ДЕПАКЕР ИМЕН
;первый проход мутный... там ff ff ff ff?
;второй проход попадаем на имя имаджа?
;
LDMV3   LD BC,#200  		;depack names spaces (длина)
LDE4A   LD A,(HL)			;	взяли символ упакованого имаджа
		INC HL
		BIT 7, A			;	выше #80?
		JR NZ,depack_spaces	;	ага, тут пробелы ?		(выше #80 - пробелы ....8Е=		14 пробелов)
;иначе проверяем дальше но только БОЛЬШИЕ БУКВЫ и СИМВОЛЫ (В ином случае - глючит!)
;А ВОТ ТУТ НАДО СДЕЛАТЬ ПРОВЕРКУ на символы ВЫШЕ #5F 
;(потому что мусорят именно буквы в нижнем регистре)
		cp #20			;от пробела (или таки лучше знака восклицания?)
		jr c, LDE4A		;Setnoletter
		cp #60			;до #5f (выше идут маленьке буквы - их печатаь не надо, просто не печатаь... даже не пробелами заменять, а НЕ ПЕЧАТАТЬ)
		jr nc, LDE4A	;Setnoletter
LDE222  LD (DE),A		;если не пробелы - помещаем символ из модуля в хранилище имен	;drop symbol
		INC DE			;from HL to DE (адрес первого найденого нормального символа, а не пробела)
LDE4B   DEC BC			;уменьшаем счетчик общего количества символов в хранилище
		LD A,B
		OR C
		JR NZ,LDE4A		;
		RET		; хранилище заполнилось - уебываем отсюда	(чота до сюда не доходит вроде) ПРОВЕРИТЬ !!!

depack_spaces
		AND #7F		;$0111 1111 		;пробелы? да, ставим пробелы
		INC A
		LD LX,A
LDE4D   LD A,#20
		LD (DE),A
		INC DE
		DEC LX
		JR Z,LDE4B
		DEC BC
		LD A,B
		OR C
		JR NZ,LDE4D
		RET


GetImagesLoopsFromRegA		LD A, (ImageNumberForEditing)				;переместить проверить; ТУТ ОПТИМАЛЬНОЕ МЕСТО
GetImagesLoops				LD HL, ImagesLoopTable
SmplImgLoops				PUSH BC
							LD C, A
							ADD A, A
							ADD A, C
							POP BC
							JP  AaddHL
GetSamplesLoopsFromRegA		LD A, (SampleNumberForEditing)
GetSamplesLoops				LD HL, SamplesLoopTable
							JR SmplImgLoops

CheckAndSetToneTableAfterLoading	LD A,(#4000+#32)			;1-STRw 2-175s other-STR	;надо было не 1 и 2, а 0 и 1, ну ладно
									CP 1						;проверить переделать - dec a, dec a
									JR Z,SetToneTable2_Classic	;if 1 then 1
									CP 2
									jp Z,SetToneTable2_175		;if 2 then 2
SetToneTable2_Classic				LD A,(WhichToneTable)
									CP 1
									RET Z
									LD A,1	  				;if not1,not2 then set STRw
									LD (WhichToneTable),A
									;CALL ToneTableSwaper	;
									;RET
									jp ToneTableSwaper




;----------------------------------------------------------------------КОМПИЛЯТОР ТУТ
; компиляем все в экран а декомпилеем тоже с экрана
		
		display "Kompilator, Bank #10=", Kompilator
Kompilator	
		call ClearScreenAndAttrs
		CALL	Bank17
CKX1	LD  DE, #C000								;module save load addr	????????????
		PUSH	DE
		LD  H, D
		LD  L, E
		INC DE
		LD  BC, #4000
		LD  (HL), C
		CALL	#33C3
		POP DE
		LD  HL, txt_Module	;Подкинули сигнатуру
		LD  BC, 8
		LDIR 
		LD  HL, txt_ComposerInfo; и информацию о авторе или названии
		LD  C, #2A
		LDIR 
		LD A,(WhichToneTable)
;LD A,#3B
;DB #3E
;TONTAB1 DB #3B	  ;01-STR / 02-175 / other-STR
		LD  (DE), A			;установили маркер таблицы сонга
		INC DE
		LD  HL, txt_VersionFtr	;подкинули полную версию тракера
		LD  C, #12
		LDIR 
		LD  HL, GlobalDelayInEditor	;дэлай
		LDI
		LD  HL, CurrentPosition	;позиции
		LDI
		XOR A
		LD  (DE), A
		INC DE
		LD  (DE), A
		INC DE
		INC A
		LD  (DE), A
		INC DE
		DEC A
		LD  (DE), A
		LD  HL, (CKX1+1)
		LD  DE, #D4
		ADD HL, DE
		EX  DE, HL
		LD  A, (PositionsLoop)	;лупы
		LD  L, A
		LD  H, 0
		INC HL
		ADD HL, HL
		LD  C, L
		LD  B, H
		LD  HL, PaternsHeigthTable	;таблица высоты тональностей паттернов
		LDIR 
		OR  #FF

		LD  (DE), A
		INC DE

		LD  A, 0
		OR  A
		JR NZ, CKX2
		LD  BC, #4D
		CALL	SCOMPIL
		CALL	Bank16
		LD  HL, SamplesNamePlace
		CALL	SVC1

CKX2	LD  A, 0
		OR  A
		JR NZ, CKX3
		LD  BC, #4F
		CALL	SCOMPIL
		CALL	Bank14
		LD  HL, ImageNamesTable
		CALL	SVC1


CKX3	LD  BC, #4B
		CALL	SCOMPIL
		LD  HL, (CKX1+1)
		LD  BC, #D4
		ADD HL, BC
		LD  (CKX4+1), HL
		LD  BC, #20FF
		LD  DE, #4800
CKX4	LD  HL, 0
		INC C
CKX5	LD  A, (HL)
		INC HL
		INC HL
		CP  #FF
		JR Z, CKX6
		CP  C
		JR NZ, CKX5
		LD  (DE), A
		INC DE
CKX6	DJNZ	CKX4
		OR  #FF
		LD  (DE), A
		LD  HL, #4800
		LD  BC, #FF00
CKX7	LD  A, (HL)
		CP  B
		JR Z, CKX9
		CP  C
		JR C, CKX8
		LD  C, A
CKX8	INC HL
		JR CKX7
CKX9	INC C
		LD  A, C
		LD  L, C
		LD  H, 0
		ADD HL, HL
		CALL	AaddHL
		ADD HL, HL
		INC HL
		INC HL
		LD  E, L
		LD  D, H
		LD  BC, #4B
		CALL	SCOMP2
		ADD HL, DE
		LD  (SCOMP8+1), HL
		LD  HL, #4800
		LD  (CKX10+1), HL
		LD  BC, #4B
		CALL	SCOMP2
		LD  (SCOMP5+1), HL
		PUSH	IY

		DI 
		PUSH	HL
		POP IY
		LD  HL, #4000
		LD  DE, #4001
		LD  BC, #FF
		LD  (HL), C
		LDIR 
		XOR A
		LD  (CKX11+1), A
CKX10	LD  HL, #4800
		LD  A, (HL)
		INC HL
		CP  #FF
		JP  Z, CKX19
CKX11	CP  0
		PUSH	IY
		JR NZ, CKX18
		LD  (CKX10+1), HL
		PUSH	AF
		CALL	GetAddrOfPattern
		LD  A, C
		CALL	SwitchBank_SetToBanker
		LD  DE, #4900
		LD  BC, #500
		CALL	#33C3
		POP AF
		CALL	GetPatternSize
		LD  (CKX12+1), A
		LD  (CKX15+1), A
		LD  (CKX16+1), A
		CALL	Bank17
		CALL	SCOMP3
CKX12	LD  B, 0
		LD  IX, #4900
		LD  DE, #5000
CKX13	PUSH	BC
		CALL	CompileCommands
		CALL	CKX54
		POP BC
		DJNZ	CKX13
		LD  A, #FF
		LD  (DE), A
		INC DE
		CALL	SCOMP4
		CALL	SCOMP3
CKX15	LD  B, 0
		LD  IX, #4906
		LD  DE, #5000
CKX14	PUSH	BC
		CALL	CompileCommands
		CALL	CKX54
		POP BC
		DJNZ	CKX14
		CALL	SCOMP4
		CALL	SCOMP3
CKX16	LD  B, 0
		LD  IX, #490C
		LD  DE, #5000
CKX17	PUSH	BC
		CALL	CompileCommands
		CALL	CKX54
		POP BC
		DJNZ	CKX17
		CALL	SCOMP4
CKX18	POP IY
		LD  BC, 6
		ADD IY, BC
		LD  A, (CKX11+1)
		INC A
		LD  (CKX11+1), A
		JP  CKX10
CKX19	LD  (IY+0), #FF
		LD  (IY+1), #FF
		LD  HL, (CKX1+1)
		LD  BC, #52
		ADD HL, BC
		LD  (SCO1+1), HL
		PUSH	HL
		POP IY
		LD  BC, #2000
CKX20	LD  A, 0
		PUSH	BC
		PUSH	IY
		OR  A
		JR Z, CKX21
		LD  A, C
		LD  HL, #4000
		CALL	AaddHL
		LD  A, (HL)
		OR  A
		JR NZ, CKX22
CKX21	LD  A, C
		LD  (SCO2+1), A
		PUSH	AF
		CALL	GetSamplesLoops
		LD  B, (HL)
		INC B
		PUSH	BC
		LD  DE, #4100
		LDI
		LDI
		LDI
		POP BC
		POP AF
		LD  HL, SamplesAdressesTable
		ADD A, A
			call _A_num_toHL
			;CALL	AaddHL	;оптимизируй
			;CALL	_HL_toHL
		CALL	Bank16
		LD  DE, #4103
		CALL	DK30
		CALL	SCOMPB
CKX22	POP IY
		POP BC
		INC IY
		INC IY
		INC C
		DJNZ	CKX20
		LD  DE, (SCOMP8+1)
		LD  BC, #92
		PUSH	DE
		CALL	SCOMPIL
		POP HL
		LD  BC, #500
CKX23	LD  (HL), C
		INC HL
		DJNZ	CKX23
		LD  (SCOMP8+1), HL
		LD  HL, (CKX1+1)
		LD  BC, #94
		ADD HL, BC
		LD  (SCO1+1), HL
		PUSH	HL
		POP IY
		LD  BC, #2000
CKX24	LD  A, 0
		PUSH	BC
		PUSH	IY
		OR  A
		JR Z, CKX25
		LD  A, C
		LD  HL, #4081
		CALL	AaddHL
		LD  A, (HL)
		OR  A
		JR NZ, CKX27
CKX25	LD  A, C
		LD  (SCO2+1), A
		PUSH	AF
		CALL	GetImagesLoops
		LD  B, (HL)
		INC B
		PUSH	BC
		LD  DE, #4100
		LDI
		LDI
		LDI
		POP BC
		POP AF
		LD  HL, ImagesAdressesTable
		ADD A, A
			call _A_num_toHL
			;CALL	AaddHL	;оптимизируй
			;CALL	_HL_toHL
		CALL	Bank14
		LD  DE, #4103
CKX26	PUSH	BC
		LDI
		LDI
		POP BC
		DJNZ	CKX26
		CALL	SCOMPB
CKX27	POP IY
		POP BC
		INC IY
		INC IY
		INC C
		DJNZ	CKX24
		POP IY
		LD  HL, (SCOMP8+1)
		LD  BC, (CKX1+1)
		OR  A
		SBC HL, BC
		LD  (SYS5C00+#E8), HL			;file len (ili adres tablicy sektorov pri proverke)
		RET



;Команды в компиляторе:
;ix+6 = command
;ix+7 = command parameters
;1xx-Fxx
;1xx = slide = #ED
;2xx = slide = #ED
;3xx = porta = #EE
;4xx = noise = #EF
;500 = retri = #EF,FE
CompileCommands
		OR  A		   ;COMAND COMPILE
		EX  AF, AF'
		LD  A, (IX+6)
		OR  A		   ;NOCOM
		JP  Z, CompileNoCommand				;
		CP  #10		 ;
		JP  NC, CompileNoCommand			;
		DEC A
		JR Z, CompileComToneSlideUp			;com1
		DEC A
		JR Z, CompileComToneSlideDown		;com2
		DEC A
		JR Z, CompileComPortamento			;com3
		DEC A
		JR Z, CompileComNoise 				;com4 ;bug was here
		DEC A
		JR Z, CompileComRetrigger			;com5
		CP  #A								;#B;#C????
		JR NZ, CompileNoCommand
		LD  A, (IX+7)
		OR  A
		JR NZ, CKX29
		LD  A, (CKX35+1)
		OR  A
		JR Z, CompileNoCommand
		LD  A, (IX+4)
		AND #F
		JR NZ, CompileNoCommand
		LD  (CKX35+1), A
		ADD A, #20
		LD  (DE), A
		JR CKX33
CKX29   LD  A, #F0
		LD  (DE), A
		INC DE
		LD  A, (IX+7)
		LD  (DE), A
		JR CKX33

CompileComNoise
		LD A,#EF		;noise com4
		LD (DE),A
		INC DE
		LD A,(IX+7)										;исправить на маску!!!! - я не помню что это значит) (возможно исправить маску в семплере, так как там чота напутано) ИСПРАВЛЕНО МАСКи В САМПЛЕРЕ
		CP #20											;check parametr over "41F"
		JR NC,OVERNOIS									;if 420 & over, then it be 400! ИСПРАВЛЕНО!!!    теперь у нас по маске все что выше параметра #20 будете с маской
		LD (DE),A
		JR CKX33
OVERNOIS
			AND #1F		;XOR A							;проверить!  может лучше 1F а не Ноль? ИСПРАВИЛ на маску
		LD (DE),A
		JR CKX33
CompileComRetrigger
		LD A,#EF										;retrigger 5xx
		LD (DE),A
		INC DE
		LD A,#FE										;EF,FE = 500 FE
		LD (DE),A
		JR CKX33
CompileComPortamento
		LD  A,#EE										;portamento	com3 EE
		LD  (DE), A
		INC DE
		LD  A, (IX+7)
		LD  (DE), A
		JR CKX33
CompileComToneSlideDown
		LD  A, #ED										;slide2	 com2 ED
		LD  (DE), A
		INC DE
		LD  A, (IX+7)
		LD  (DE), A
		INC DE
		XOR A
		LD  (DE), A
		JR CKX33
CompileComToneSlideUp
		LD  A, #ED										;slide1	 com1 ED
		LD  (DE), A
		INC DE
		LD  C,(IX+7)
		LD  HL,0
		LD  B,L
		OR  A
		SBC HL,BC
		EX  DE,HL
		LD  (HL),E
		INC HL
		LD  (HL),D
		EX  DE,HL
CKX33	INC DE											;main comand
		SCF
		EX  AF, AF'
CompileNoCommand
		LD  A, (IX+4)
		AND #F
		JR Z, CKX36
CKX35	CP  0
		JR Z, CKX36
		LD  (CKX35+1), A
		ADD A, #20
		LD  (DE), A
		INC DE
		SCF
		EX  AF, AF'
CKX36   LD  A, (IX+4)
		RRCA
		RRCA
		RRCA
		RRCA
		AND #F
		JR Z, CKX41
		CP  #F
		JR NZ, CKX38
CKX37	CP  0
		JR Z, CKX41
		PUSH	AF
		LD  A, (CKX37+1)
		LD  (CKX55+1), A
		POP AF
CKX38	LD  (CKX37+1), A
		ADD A, #30
		LD  (DE), A
		INC DE
		CP  #3F
		JR Z, CKX40
CKX39	LD  HL, 0
		LD  C, (HL)
		INC HL
		LD  A, (HL)
		LD  (DE), A
		INC DE
		LD  A, C
		LD  (DE), A
		INC DE
CKX40	SCF
		EX  AF, AF'
CKX41	LD  A, (IX+4)
		RRCA
		RRCA
		RRCA
		RRCA
		AND #F
		JR Z, CKX45
		CP  #F
		JR NZ, CKX42
CKX55	CP  0
		JR NZ, CKX44
CKX42	LD  A, (IX+5)
CKX43	CP  0
		JR Z, CKX45
CKX44	LD  A, (IX+5)
		LD  (CKX43+1), A
		PUSH	AF
		LD  HL, #4080
		CALL	AaddHL
		LD  (HL), 0
		POP AF
		ADD A, #CC
		LD  (DE), A
		INC DE
		SCF
		EX  AF, AF'
CKX45	LD  A, (IX+3)
		LD  C, A
		OR  A
		JR Z, CKX47
		LD  A, (IX+2)
		OR  A
		JR Z, CKX47
		CP  #6D
		JR NC, CKX47
		LD  A, C
CKX46	CP  0
		JR Z, CKX47
		LD  (CKX46+1), A
		PUSH	AF
		LD  HL, #3FFF
		CALL	AaddHL
		LD  (HL), 0
		POP AF
		ADD A, #FF
		LD  (DE), A
		INC DE
		SCF
		EX  AF, AF'
CKX47	LD  A, (IX+2)
		OR  A
		JR Z, CKX50
		CP  #6D
		JR C, CKX48
		LD  A, #30
		JR CKX49
CKX48	ADD A, #5F
CKX49	LD  (DE), A
		INC DE
		OR  #FF
		LD  (CKX51+1), A
		RET

CKX50	EX  AF, AF'
		JR NC, CKX51
		LD  A, #40
		JR CKX49
CKX51	LD  A, 0
		INC A
		JR NZ, CKX53
		LD  (CKX51+1), A
		LD  A, #40
CKX52	LD  (DE), A
		INC DE
		RET

CKX53	DEC DE
		LD  A, (DE)
		INC A
		CP  #60
		JR NZ, CKX52
		INC DE
		LD  A, #40
		JR CKX52

CKX54	LD  BC, #14
		ADD IX, BC
		LD  HL, (CKX39+1)
		ADD HL, BC
		LD  (CKX39+1), HL
		RET
		
		;ниже часть из основной паги (раньше была в 14 банке)
SCOMPB	CALL Bank17						; проверить ... дубль?
		LD HL, _BF00	;
		ADD HL, DE
		LD (SCO4+1), HL
SCO1	LD HL, 0
		EXX
SCO2	LD B, 0
		INC B
SCO3	EXX 
		LD E, (HL)
		INC HL
		LD D, (HL)
		XOR A
		OR  E
		OR  D
		JR Z, SCOMPC
		PUSH HL
		LD HL,(CKX1+1)
		ADD HL, DE
		CALL SCOMPD
		POP HL
		JR NZ, SCOMPC
		LD D, (HL)
		DEC HL
		LD E, (HL)
		INC HL
		LD (IY+0),  E
		INC IY
		LD (IY+0),  D
		INC IY
		RET
SCOMPC	INC HL
		EXX 
		DJNZ	SCO3
		LD DE, (SCOMP8+1)
		LD L, E
		LD H, D
		LD BC, (CKX1+1)
		OR  A
		SBC HL, BC
		LD (IY+0),  L
		INC IY
		LD (IY+0),  H
		INC IY
SCO4	LD BC, 0
		LD HL, #4100
		LDIR 
		LD (SCOMP8+1), DE
		RET

SCOMPD	LD BC, (SCO4+1)
		LD DE, #4100
SCO5	LD A, (DE)
		CP  (HL)
		INC HL
		INC DE
		RET NZ
		DEC BC
		LD A, C
		OR  B
		JP  NZ, SCO5
		RET

SCOMP4	LD HL, #B000
		ADD HL, DE
		LD (SCOM91+1), HL
		LD A,(CKX11+1)
		INC A
SCOMP5	LD HL, 0
		EXX 
		LD L, A
		LD H, 0
		ADD HL, HL
		CALL AaddHL
		LD C, L
		LD B, H
SCOMP6	EXX 
		LD E, (HL)
		INC HL
		LD D, (HL)
		XOR A
		OR  E
		OR  D
		JR Z, SCOMP7
		PUSH HL
		LD HL, (CKX1+1)
		ADD HL, DE
		CALL SCOMP9
		POP HL
		JR NZ, SCOMP7
		LD D, (HL)
		DEC HL
		LD E, (HL)
		INC HL
		LD (IY+0),  E
		INC IY
		LD (IY+0),  D
		INC IY
		RET
SCOMP7	INC HL
		EXX 
		DEC BC
		LD A, B
		OR  C
		JP  NZ, SCOMP6
SCOMP8	LD DE, 0
		LD L, E
		LD H, D
		LD BC, (CKX1+1)
		OR  A
		SBC HL, BC
		LD (IY+0),  L
		INC IY
		LD (IY+0),  H
		INC IY
SCOM91	LD BC, 0
		LD HL, #5000
		LDIR 
		LD (SCOMP8+1), DE
		RET

SCOMP9	LD BC, (SCOM91+1)
		LD DE, #5000
SCOMPA	LD A, (DE)
		CP  (HL)
		INC HL
		INC DE
		RET NZ
		DEC BC
		LD A, C
		OR  B
		JP  NZ, SCOMPA
		RET

SCOMP3		OR  #FF
			LD (CKX46+1), A
			LD (CKX43+1), A
			LD (CKX37+1), A
			LD (CKX55+1), A
			LD (CKX35+1), A
			LD (CKX51+1), A
		LD HL, #4900
		LD (CKX39+1), HL
		RET

SCOMP2	LD HL,(CKX1+1)
		PUSH HL
		ADD HL, BC
		CALL _HL_toHL
		POP BC
		ADD HL, BC
		RET

SCOMPIL	LD HL,(CKX1+1)
		ADD HL, BC
		PUSH HL
		LD L, E
		LD H, D
		CALL SCOMP1
		LD C, L
		LD B, H
		POP HL
		LD (HL), C
		INC HL
		LD (HL), B
		RET

SCOMP1	PUSH DE
		LD HL,(CKX1+1)
		EX  DE, HL
		OR  A
		SBC HL, DE
		POP DE
		RET
;KompilatorEnd


;------------------------------------------------------------------ОШИБКИ В МОДУЛЕ
WrongSongFormat			CALL SaveLoadStatusWindow
						LD A, #28
						LD (PositionXY+1), A
						CALL PrintString
						DB "BAD FILE FORMAT",0
						JP WaitAnyKey

ModuleLengthOverflow	CALL SaveLoadStatusWindow
						LD HL, #0A1D;1E;1F
						LD (PositionXY+1), HL
						LD bc,(CompiledModuleLength)
						ld hl,modegg
						call Decimal65535max
						CALL PrintString
						DB "OWERFLOW! LENGHT: "
modegg					db "00000",0
						LD HL,#0C26
						LD (PositionXY+1),HL
						CALL PrintString
						DB "MODULE NOT SAVED!",0
						JP WaitAnyKey


;-------------------------------------------------------------------ОШИБКИ ТРДОСА
TrDosIfErrorsInSysTrack		CALL TrdDosSysTrackFilter 
							RET Z
					
TrDosFileNotFound	CALL SaveLoadStatusWindow
					LD A, #2A
					LD (PositionXY+1), A
					CALL PrintString
					DB "FILE NOT FOUND",0
					jr WaitAnyKey

TrdDosDirFull		CALL SaveLoadStatusWindow
					LD A, #2A
					LD (PositionXY+1), A
					CALL PrintString
					DB "DIRECTORY FULL",0
					jr WaitAnyKey

TrdDosDiskFull		CALL SaveLoadStatusWindow
					LD A, #32
					LD (PositionXY+1), A
					CALL PrintString
					DB "DISK FULL",0
					jr WaitAnyKey

TrdPrintErrorWindowNoDisk
					CALL SaveLoadStatusWindow
					LD A, #27
					LD (PositionXY+1), A
					CALL PrintString
					DB "DISK NOT PRESENT",0
					jr WaitAnyKey

TrdPrintErrorWindowBreakPressed
					CALL SaveLoadStatusWindow
					LD A, #26
					LD (PositionXY+1), A
					CALL PrintString
					DB "OPERATION BREAKED",0					

WaitAnyKey			
					ei 
					halt
					CALL KeyScaner											;проверить перенести или удалить если есть дублер
					EI 
					HALT 
					JP BackToMainMenu_ReInit_cls


TrdLoaderAndCheckerOver64Sectors
							LD E, (IX+#E)
							LD D, (IX+#F)
							LD B, (IX+#D)
							LD A,B
							CP #41	   ;if more 64 sectors (16384) - WRONGFORMAT
							JP NC,WrongSongFormat
							CALL TrdDriverLoadFile
							call ClearScreenAndAttrs
						LD HL, #C000	;кидаем в экран			ЧТО ЭТО?!!! ПРОВЕРИТЬ! загруженый модуль????
						LD DE, #4000
						LD BC, #1800
						LDIR 
						RET






;-------------------------------------------------------------------------------ДРАЙВЕР ТРДОСА

			display "Trdos Driver = ", TrdDriver
TrdDriver	PUSH HL
			PUSH DE
			PUSH BC
			PUSH HL
			PUSH AF
			LD IY,  SYS5C00+#3A		;23610 код ошибки басика
			LD (IY+0),  #FF
			LD HL, 0
			LD (SYS5C00+#10F), HL	;23823 код ошибки трдос при поиске файла, если тут ФФ - файл не найден, если иное - то это номер файла
			LD A, #C3
			LD (SYS5C00+#C2), A		;23746 (обычно тут ret?) используется при переключении пзу на бэйсик
			LD HL, TRD1A			;обработчик ошибок
			LD (SYS5C00+#C3), HL	;23747 не используется трдос? проверить !!!
			POP AF
			POP HL
			CALL TrdosErrrrr
			CALL CallTrDos3d13		;ТУТ  тотально 	заглючило тут не знаю когда..... ПРОВЕРИТЬ !!! вешает все дисковые опы		ИЛИ Я ТУПЛЮ
			CALL MENUPRT
			LD HL,  SYS5C00+#B2		;23730 рамтоп
			DEC HL
			DEC HL
			LD (HL), #13
			DEC HL
			LD (HL), 3
			LD (SYS5C00+#3D), HL	;23613	стэк еррор код
			LD A, (IY+0)
			INC A
			LD (IY+0),  #FF
			POP HL
			POP DE
			POP BC
			RET Z
			;if error BREAK or NODISK
				CP  #1B
				jp Z, TrdPrintErrorWindowNoDisk
				CP  #15
				jp Z, TrdPrintErrorWindowBreakPressed
				JP  BackToMainMenu_ReInit

TrdDriverLoadFile		LD HL, CompiledModuleSaveLoadAddres	;#C000
						LD A, #17
						LD (BANK00LD+1), A
						CALL BANK00LD
						LD C, 5				;ld c,5 = load
						JP TrdDriver

TrdDriverSaveFile		LD HL, CompiledModuleSaveLoadAddres;	#C000
						LD A, #17
						LD (BANK00LD+1), A
						CALL BANK00LD
						LD C, 6				;ld c,6 = save
						JP TrdDriver

TrdDriverSaveCatalogue	LD HL, TrDosCatalogue	;#C000
							LD A, #14
							LD (BANK00+1), A
							LD (BANK00LD+1), A
							CALL BANK00
						LD DE, 0
						LD B, 9
						LD C, 6
						JP TrdDriver

CallTrDos3d13				LD (SYS5C00+#3D), SP		;23613	стэк еррор код
								CALL #3D13	;jp #3d13	- это работает ;но так вроде надежнее))))
								RET			; call ret
;---
TRD1A			EX  (SP), HL
				PUSH HL
				PUSH AF
				PUSH DE
				CALL TrdosErrrrr
				EX  DE, HL
		OR  A
		LD HL, #0333			;addrs from rom;
		SBC HL, DE
			JR Z, TrdPrintErrorWindowRIA		;prt ERROR
		LD HL, #028E
		OR  A
		SBC HL, DE
			JR Z, TRUN2		;rE.aB.iG.
		OR  A
		LD HL, #031E			;
		SBC HL, DE
			JR Z, TRUN3		;rE.aB.iG.
		OR  A
		LD HL, #0D6B			;
		SBC HL, DE
			JR Z, TRUN4		;...
				POP DE
				POP AF
				POP HL
				EX  (SP), HL
				RET
TRUN4			POP DE
				POP AF
tRAI3			POP HL
				POP HL
				RET
TRUN2			POP DE
				POP AF
				XOR A
				JR tRAI3
TRUN3			POP DE
				POP AF
				SCF
				JR tRAI3

TrdosErrrrr			PUSH HL
					LD HL,TRDUN
					LD (#5C51), HL	;23633	информация ввода вывода
					POP HL
TRDERG				RET
TRDUN				DW TRDERG




TrdPrintErrorWindowRIA	CALL MENUPRT
						CALL SaveLoadStatusWindow
						LD A, #24
						LD (PositionXY+1), A
						CALL PrintString
						DB "rETRY,aBORT,iGNORE",0
TrdWaitAnyKeysRIA
						;CALL anykey
						;JR NZ, TrdWaitAnyKeysRIA
						call anykeypushed;				проверить 
tRAI1					LD A, #FB
						IN  A, (#FE)
						LD B, #52
						BIT 3, A
						JR Z, tRAI2
						LD A, #FD
						IN  A, (#FE)
						RRA 
						JP  NC, BackToMainMenu_ReInit
						LD A, #DF
						IN  A, (#FE)
						LD B, #49
						BIT 2, A
						JR NZ, tRAI1
tRAI2					PUSH BC
						; CALL Bank14		;так как 
						; LD DE, #4800	;сонг у нас 
						; LD HL, _D200	;d600;компилится в экран (частично)
						; LD BC, #800		;то 
						; LDIR 			;что бы его не испортить
						; LD DE, #5900	;при ошибке
						; LD BC, #100		;бэкапим часть в 14 банку
						; LDIR 			;и уже потом рисуем окно
						; 				;Хотя может быть и не так все это)))))))))))))
						CALL BANK00LD
						CALL TrdosErrrrr
						POP AF
						POP DE
						POP BC
						JR tRAI3


;-------------------------------------------------------------------		


;курсор клавиши
CursorPosAndKeyScanerCatalogueTrdos
						CALL TrdPrintCursor
						CALL KeyScaner
						PUSH AF
						CALL TrdPrintCursor
						POP AF
						RET

	
					;	display "ReReadCatalogueTrdos = ", ReReadCatalogueTrdos
ReReadCatalogueTrdos	XOR A
						LD (TrdPrintFilenamesAndAextensions+1), A
						LD (HL), A
						INC HL
						LD (HL), A
TRSVLD					CALL TrdCatalogue						;read cat				; здесь включаем 14 банк так как у нас там каталог диска!
DMC0					CALL TrdPrintModules 					;draw wind				
						CALL TrdPrintNameAndCatalogue
						CALL TrdPrintFreeSectors										
						CALL TrdPrintFilenamesAndAextensions							
DMCUL					CALL CursorPosAndKeyScanerCatalogueTrdos
						LD HL,keys_trdos
						CALL BankX
						JR NC,DMCUL
						LD HL,TrdPrintCursor+1
						LD BC,DMCUL
						PUSH DE
						RET	

TrdCatalogue		LD A, #14
					LD (BANK00+1), A
					LD (BANK00LD+1), A
					CALL BANK00
						LD HL, TrDosCatalogue
						LD DE, #0000
						LD BC, #0905
						CALL TrdDriver
;лишнее? тут было сравнение каталогов по адресам с000 и с900 типа если заменил диск уже после того как прочитался каталог.
									; LD HL, TrDosCatalogue
									; LD DE, TrDosCatalogue		;#C000
									; LD B, 9				;filename.c ?
; TRP1								LD A, (DE)
									; CP  (HL)
									; JR NZ, TRP2
									; INC E
									; INC L
									; JR NZ, TRP1
									; INC H
									; INC D
									; DJNZ	TRP1
									; RET
; TRP2								LD HL, TrDosCatalogue
									; LD DE, TrDosCatalogue		;#C000
									; LD BC, #900
									; LDIR
						XOR A						;set cursor to 0,0
						LD L, A
						LD H, A
						LD (TrdPrintFilenamesAndAextensions+1), A
						LD (TrdPrintCursor+1), HL
						RET						;back to kursor or entered file


TrdPrintModules		CALL TrdosSaveLoadWindow
					LD A, #2D
					LD (PositionXY+1), A
					LD HL,#5959		;YYYY/MMMM/#4D59		;для модулей .Y (ранее было для можулей .Y и .M)
					CALL TrdosFilesFilterPrt
						CALL PrintString
tLDMOD					DB "LOAD MODULE",0
					LD HL, #1736
					LD (PositionXY+1), HL
					LD A, (ModulesImagesSamplesOnDisk)
					LD HL,  tMDLS+8
					CALL CurrentStringNumberToAscii
					CALL PrintString
tMDLS					DB "MODULES:000",0
						RET
TrdPrintSamples		CALL TrdosSaveLoadWindow
					LD A, #2D
					LD (PositionXY+1), A
					LD HL, #7373	;		"ss"		; для сэплов .s
					CALL TrdosFilesFilterPrt
						CALL PrintString
tLDSMPL					DB "LOAD SAMPLE",0
					LD HL, #1736
					LD (PositionXY+1), HL
					LD A, (ModulesImagesSamplesOnDisk)
					LD HL,  tSMPLS+8
					CALL CurrentStringNumberToAscii
					CALL PrintString
tSMPLS					DB "SAMPLES:000",0
						RET
TrdPrintImages		CALL TrdosSaveLoadWindow
					LD A, #2D
					LD (PositionXY+1), A
					LD HL,#6969		;			"ii"	;для имаджей .i
					CALL TrdosFilesFilterPrt											;проверить почемуто отличается Имэдж от Модуль и Самплов
					LD HL,  PositionXY+1			
					INC (HL)
						CALL PrintString
tLDIMG					DB "LOAD IMAGE",0
					LD HL, #1737
					LD (PositionXY+1), HL
					LD A, (ModulesImagesSamplesOnDisk)
					LD HL,  tIMGS+7
					CALL CurrentStringNumberToAscii
						CALL PrintString
tIMGS					DB "IMAGES:000",0
					RET
TrdPrintNameAndCatalogue		LD HL, #1703
								LD (PositionXY+1), HL
								CALL PrintString
								DB "nAME: ",0
								LD HL, (PositionXY+1)
								LD (FileNamePosEntering+1), HL
								LD HL,  SYS5C00+#DD		;filename
								LD B, 8
TRN1							LD A, (HL)
								CALL TrdCharsFilter
								CALL TrdPrintCatalogue
								INC HL
								DJNZ	TRN1
								RET

TrdPrintFreeSectors				LD HL, #1760
								LD (PositionXY+1), HL
																;CALL BANK00										;здесь включаем 14 (но он и так уже включен!)
								LD BC, (TrDosSysTrkInfo+4)
								LD HL,  tFREE+5
								CALL Decimal4096max
								CALL PrintString
tFREE							DB "FREE:0000",0
								RET

TrdPrintFilenamesAndAextensions	LD A, 0
TR7								OR  A
								JR Z, TR9
								LD A, #58
TR9								LD HL, TrdFilesNumbersTable
								CALL AaddHL
								PUSH HL
								POP IX
																;CALL BANK00										;здесь включаем 14 (но он и так уже включен!)
								LD DE, #0101
									LD B, 4
TR12									PUSH BC
										PUSH DE
												LD B, #16
TR11											LD A, (IX+0)
												INC IX
												CP  #FF
												JR Z, TR10
												PUSH BC
												ADD A, A
												LD L, A
												LD H, 0
												ADD HL, HL
												ADD HL, HL
												ADD HL, HL
														;SET 7, H					;TrDosCatalogue
														;SET 6, H					;этими сетами устанавливает C0xx, но нам сейчас нужно D600
																	
																	ld a,h													;поэтому делаем  ПРОВЕРИТЬ ВНИМАТЕЛЬНО!
																	add a, #d6;#df		;or #df (не очень корректно)			;вот 	or #Df											TrDosCatalogue (старший байт)
																	ld h,a													;так

														LD (PositionXY+1), DE
															LD B, 8						;печать имен файлов
TR13														LD A, (HL)
															CALL TrdPrintCatalogue
															INC HL
															DJNZ	TR13
														LD A, (PositionXY+1)
														ADD A, 2
														LD (PositionXY+1), A
														LD A, (HL)
														CALL TrdPrintCatalogue			;печать расширения файлов
														INC D
													POP BC
												DJNZ	TR11
												POP DE
												POP BC
											LD A, E
											ADD A, #20
											LD E, A
										DJNZ	TR12
								RET

TR10									POP BC
										POP DE
										RET


; ;курсор клавиши
; CursorPosAndKeyScanerCatalogueTrdos
						; CALL TrdPrintCursor
						; CALL KeyScaner
						; PUSH AF
						; CALL TrdPrintCursor
						; POP AF
						; RET

TrdPrintCursor			LD HL, 0								; проверить сюда брайт
						LD A, (ModulesImagesSamplesOnDisk)
						OR  A
						RET Z
						LD D, H
						INC D
						LD A, L
						ADD A, A
						ADD A, L
						LD HL, TrdCursorPositions
						JP  Cursoradrcal61xxAaddhl

TrdCursorPositions		DW #FC02
						DW #4230
						DW #30FC
						DW #FC82
						DW #C230
						DW #30FC

TrdPrintCatalogue				PUSH HL
								PUSH DE
								PUSH BC
								CALL TrdCharsFilter
								CALL PrintLetterChars
								CALL MENPRX
								POP BC
								POP DE
								POP HL
								RET

TrdCharsFilter				CP #60									; проверить переместить к тырдосу
							RET C
							AND #DF
							RET




	;display "TrdDosSysTrackFilter==========", TrdDosSysTrackFilter
TrdDosSysTrackFilter
		LD IX, ModulesImagesSamplesOnDisk
		CALL BANK00
TRD2	INC IX
		LD A, (IX+0)
		CP  #FF
		JR Z, TRD4
		LD L, A
		LD H, 0
			call HLx16
			; ADD HL, HL
			; ADD HL, HL
			; ADD HL, HL
			; ADD HL, HL
		LD BC,TrDosCatalogue	;	#C000
		ADD HL, BC
		LD DE,#5CDD
		LD B, 8
		LD C, L
TRD3	EX  DE, HL
		LD A, (HL)
		CALL TrdCharsFilter
		LD (HL), A
		LD A, (DE)
		CALL TrdCharsFilter
		CP  (HL)
		EX  DE, HL
		JR NZ, TRD2
		INC L
		INC E
		DJNZ	TRD3
		LD A, (DE)
		CP  (HL)
		JR NZ, TRD2
		LD L, C
		PUSH HL
		POP IX
		XOR A
		RET
TRD4	OR  #FF
		RET

TRD5	LD A, (ModulesImagesSamplesOnDisk)
		OR  A
		RET Z
		CALL TrdDosSysTrackFilter
		RET NZ
		LD A, (IX+#10)
		OR  A
		JR Z, TRD6
		LD (IX+0),  1
		LD HL,  TrDosSysTrkInfo+#13
		INC (HL)
		RET
TRD6	LD (IX+0),  0
		LD HL,  TrDosSysTrkInfo+3
		DEC (HL)
		LD L, (IX+#E)
		LD H, (IX+#F)
		LD (TrDosSysTrkInfo), HL
		LD HL, (TrDosSysTrkInfo+4)
		LD A, (IX+#D)
		CALL AaddHL
		LD (TrDosSysTrkInfo+4), HL
		RET



TrdDosSysTrackSaver	
		CALL TRD5
		LD A, (FilesOnDisk)
		CP  #80
		JP  Z, TrdDosDirFull
		CALL BANK00
		LD HL, TrDosCatalogue;#C000
		LD DE, #10
		LD B, #80
TRD8	LD A, (HL)
		OR  A
		JR Z, TRD9
		ADD HL, DE
		DJNZ	TRD8
		JP  TrdDosDirFull
TRD9	PUSH HL
		LD HL, (SYS5C00+#E8)	;адрес таблицы секторов для проверки (два байта)
		LD A, L
		OR  A
		JR Z, TRD10
		INC H
TRD10	LD A, H
		LD (SYS5C00+#EA), A			;объем файла в секторах
		LD HL, (TrDosSysTrkInfo+4)
		LD C, A
		LD B, 0
		OR  A
		SBC HL, BC
		JP  C, TrdDosDiskFull
		LD (TrDosSysTrkInfo+4), HL
		LD HL,  TrDosSysTrkInfo+3
		INC (HL)
		LD DE, (TrDosSysTrkInfo)
		LD (SYS5C00+#EB), DE		;номер первого сектора файла
		LD A, (SYS5C00+#EA)
		LD B, A
		CALL TrdDriverSaveFile
		LD HL, (SYS5C00+#F4)			;номер текущего сектора для записи-загрузки
		POP DE
		CALL BANK00
		LD (TrDosSysTrkInfo), HL
		LD HL, TrDosCatalogue;#C000
		LD (SYS5C00+#E6), HL			;адрес загрузки сектора
		LD HL,  SYS5C00+#DD				;имя файла (или диска при ворматировании)
		LD BC, #10
		LDIR 
		CALL TrdDriverSaveCatalogue
		XOR A
		LD (TrdPrintFilenamesAndAextensions+1), A
		LD L, A
		LD H, A
		LD (TrdPrintCursor+1), HL
	
;PRINT LENGHT OF MODULE HERE
					LD HL,txt_Image
					LD DE,#4000
					LD B,5
					CALL SignatureChecker
						JP Z,BackToMainMenu_ReInit_cls
							LD HL,txt_Sample
							LD DE,#4000
							LD B,6
							CALL SignatureChecker
								JP Z,BackToMainMenu_ReInit_cls
									CALL SaveLoadStatusWindow
										LD A, #19
										LD (PositionXY+1), A
										LD bc,(CompiledModuleLength)
										ld hl, CompiledModuleLength
											call Decimal65535max
											CALL PrintString
												DB "O.K. MODULE LENGHT: "
CompiledModuleLength							DB "00000",0
													JP WaitAnyKey






SaveLoadStatusWindow		;CALL Bank14				;ПРОВЕРИТЬ возможно убрать этот колл ... ведь даже если и появится окно с ошибкой например РИА то оден хер по идее мы будем в 14 банке.... но это не точно
							;LD HL, #4800
							;LD DE, _D200
							;LD BC, #800
							;LDIR 
							;LD HL, #5900
							;LD BC, #100
							;LDIR 
							CALL DrawWindow
							DW #4806
							DW #5906
							DW #0412
							DW WindowColors
							LD HL, #828
							LD (PositionXY+1), HL
							CALL PrintString
							DB "SAVE/LOAD STATUS",0			; все окей или таки критично
							LD A, #B
							LD (PositionXY+2), A
							RET

TrdosSaveLoadWindow		CALL DrawWindow
						DW #4000
						DW #5800
						DW #161E
						DW DiskMenuColors
						LD HL,0
						LD (PositionXY+1),HL
						;LD HL,#57C0
						;JP LineHorizontal
							LD HL,#5aE0			;подкрашиваем строку с вводом имени файла
							LD A,#4f
							jp FillAttrLine




SelectFileByEnterTrdos		PUSH BC
							call Beep
							LD A, (ModulesImagesSamplesOnDisk)
							OR A
							RET Z
							POP BC
							LD B, (HL)
							INC B
							XOR A
TR1A						ADD A, #16
							DJNZ TR1A
							SUB #16
							INC HL
							ADD A,(HL)
							LD C,A
							LD A,(TrdPrintFilenamesAndAextensions+1)
							OR A
							LD A,#58
							JR NZ,TR1B
							XOR A
TR1B						ADD A,C
							LD HL, TrdFilesNumbersTable
							CALL AaddHL
							LD L, (HL)
							LD H, 0
							call HLx16
							; ADD HL,HL
							; ADD HL,HL
							; ADD HL,HL
							; ADD HL,HL
							LD BC,TrDosCatalogue;#C000
							ADD HL,BC
							CALL BANK00
							LD DE,  SYS5C00+#DD		;filename
							LD B, 8
TR1C						LD A, (HL)
							CALL TrdCharsFilter
							LD (DE), A
							INC L
							INC E
							DJNZ TR1C
							LDI
							JP TrdCatalogue

FileNameEntering			PUSH BC
							call Beep
FileNamePosEntering			LD HL, 0
							LD (PositionXY+1), HL
							LD HL,SYS5C00+#DD		;23773 имя файла
							LD C,8					;ввод имени 
							CALL Input				;файла
							CP #D
							RET NZ
							;;;CALL PAPERINK
							LD A, (DM02+1)
							LD (SYS5C00+#E5), A			;23781 расширение файла
							POP HL
							JP TrdCatalogue

CursorLeftTrdos
		PUSH BC
		call Beep
		LD A, (ModulesImagesSamplesOnDisk)
		OR  A
		RET Z
		DEC (HL)
		RET P
		LD A, (TrdPrintFilenamesAndAextensions+1)
		OR  A
		JR NZ, TR1D
		INC (HL)
		INC HL
		LD (HL), 0
		RET
TR1D	XOR A
		LD (TrdPrintFilenamesAndAextensions+1), A
		LD (HL), 3
		POP HL
		JP  DMC0

CursorRightTrdos
		PUSH BC
		call Beep
		LD A, (ModulesImagesSamplesOnDisk)
		OR  A
		RET Z
		EX  DE, HL
		CALL TR1J
		INC HL
		LD A, (HL)
		CP  #FF
		JR NZ, TR1E
		DEC HL
		INC DE
		LD A, (HL)
		DEC A
		LD (DE), A
		RET
TR1E	INC DE
		LD A, (DE)
		CP  (HL)
		JR C, TR1F
		LD A, (HL)
		DEC A
		LD (DE), A
TR1F	DEC DE
		LD A, (DE)
		INC A
		CP  4
		LD (DE), A
		RET C
		DEC A
		LD (DE), A
		LD A, (TrdPrintFilenamesAndAextensions+1)
		OR  A
		RET NZ
		INC A
		LD (TrdPrintFilenamesAndAextensions+1), A
		XOR A
		LD (DE), A
		POP HL
		JP  DMC0

CursorUpTrdos
		PUSH BC
		call Beep
		LD A, (ModulesImagesSamplesOnDisk)
		OR  A
		RET Z
		INC HL
		LD A, (HL)
		OR  A
		JR Z, TR1G
		DEC (HL)
		RET
TR1G	DEC HL
		DEC (HL)
		JP  M, TR1H
		INC HL
		LD (HL), #15
		RET
TR1H	LD A, (TrdPrintFilenamesAndAextensions+1)
		INC (HL)
		OR  A
		RET Z
		XOR A
		LD (TrdPrintFilenamesAndAextensions+1), A
		LD (HL), 3
		INC HL
		LD (HL), #15
		POP HL
		JP  DMC0

CursorDownTrdos
		PUSH BC
		call Beep
		LD A, (ModulesImagesSamplesOnDisk)
		OR  A
		RET Z
		EX  DE, HL
		INC DE
		CALL TR1J
		LD A, (DE)
		INC A
		CP  (HL)
		JR Z, TR1I
		LD (DE), A
		RET
TR1I	INC HL
		LD A, (HL)
		CP  #FF
		RET Z
		EX  DE, HL
		LD (HL), 0
		DEC HL
		INC (HL)
		LD A, (HL)
		CP  4
		RET C
		LD (HL), 0
		LD HL,  TrdPrintFilenamesAndAextensions+1
		LD (HL), 1
		POP HL
		JP  DMC0
TR1J	LD A, (TrdPrintCursor+1)
		LD C, A
		LD A, (TrdPrintFilenamesAndAextensions+1)
		OR  A
		LD A, C
		JR Z, TR1K
		ADD A, 4
TR1K	LD HL, TRDTB2
		CALL AaddHL
		LD A, (HL)
		RET
		
BackFromTrdos
		call Beep
		;call ClearScreenAndAttrs
		jp BackToMainMenu_ReInit_cls

TrdosFilesFilterPrt
		DI 
		;PUSH HL
		CALL CHECKFEXT
		;POP HL
FEXTCON		LD A, L											;HL - ext
			LD (DM02+1), A
			LD A, H
			LD (DM03+1), A
									;CALL BANK00											;здесь включаем 14 (но он и так уже включен!)
				PUSH IY
				LD LY, 0
				LD HL, TrDosCatalogue;#C000
				LD DE, #10
				LD IX, TrdFilesNumbersTable
					LD BC, #8000
DM01				LD A, (HL)
					OR  A
					JR Z, DM07
					DEC A
					JR Z, DM06
					SET 3, L		;+8 к имени - смотрим на 9ый символ (екстеншен)
					LD A, (HL)
DM02				CP  0		   ;"Y"	YYYY
					JR Z, TrdExtOkay
					LD A, (HL)
DM03				CP  0		   ;"M" MMMM			;protracker2 уже не поддерживается, возможно будет поддержка псц или пт3
					JR NZ, DM05
TrdExtOkay			LD (IX+0),  C
					INC IX
					INC LY
DM05				RES 3, L			;-8 от экстеншена
DM06				ADD HL, DE
					INC C
					DJNZ	DM01
DM07					LD A, C
						LD (FilesOnDisk), A
						LD A, LY
						LD (ModulesImagesSamplesOnDisk), A
						POP IY
						LD (IX+0),  #FF
						LD HL, TRDTB2
						LD C, A
							LD B, 8
DM08						LD A, C
							OR  A
							LD A, #FF
							JR Z, DM09
							LD A, C
							SUB #16
							LD C, A
							LD A, #16
							JR NC, DM09
							LD A, C
							ADD A, #16
							LD C, 0
DM09						LD (HL), A
							INC HL
							DJNZ	DM08
							RET
;TRDTB2				DS	8,#FF
;FEXT1				DB #00
CHECKFEXT		LD A,(FEXT1)
				CP H
				RET Z
				LD A,H
				LD (FEXT1),A
				PUSH HL
				LD HL,0
				LD (TrdPrintCursor+1),HL
				POP HL
				RET

;-----------------------------------------------------trdos tables and variables
FilesOnDisk						DB	0
ModulesImagesSamplesOnDisk		DB	0
TrdFilesNumbersTable			DS	129,#FF
TRDTB2							DS	8,#FF
FEXT1							DB #00


;-----------------------------------------------------------------------
;ТУТ БУФЕР ДЛЯ ПРОГРАММ ИЗ БАНКОВ (имадж и сампл редакторы)
;программы лежат в банках с адреса #F400
;этот кусок используется только при вызове затем можно удалить
;поэтому обмен сбанками 14 и 16 будет здесь
PlaceForExchangePagesCodes		display "BANKS EXCHANGES HERE = ",PlaceForExchangePagesCodes
SetSysVarsAndMakeSomeTable
						IM 1
						LD IY, SYS5C00+#3A		;если бит установлен, то режим курсора "C"
						RES 3, (IY+#30)			;если сброшен, то режим курсора "L"
						LD A,(BorderColor)
						OUT (#FE), A				
						;CALL MakeSomeTable6000_63FF
						CALL MENUPRT
;set basic 48 system vars
						LD a,#14			;LD A, (SYSP1);;repdel или типа того
						LD (SYS5C00+9), A	;repdel rom sysvar time that a key must be held down before it repeats
						LD A, 1				;(SYSP2)устанавливам системную переменную "повтора" нажатой клавиши
						LD (SYS5C00+#A), A	;repper rom sysvar delay between successive repeats of a key held down
						XOR A				;обнулим на всякий случай
						LD (SYS5C00+8), A	;LAST-K - last key pressed
;set trdos system vars
						LD HL, txt_filename_sysvars
						LD DE, SYS5C00+#DD	;filename
						LD BC, 8
						LDIR
						LD A,(SYS5C00+#119);	номер дисковода по умолчанию?
						AND 3
						LD HL,  SYS5C00+#FA;	время перемещения головки дисковода?
						CALL AaddHL
						LD A, (HL)
						LD HL, SYS5C00+#FA
						LD (HL), A
						INC L
						LD (HL), A
						INC L
						LD (HL), A
						INC L
						LD (HL), A
						;RET
						jp MakeToneTable
txt_filename_sysvars	DB "FILENAME"
; ;PlaceForExchangePagesCodes
; MakeSomeTable6000_63FF																;переместить вниз 			проверить , сгенерировать и удалить код, сгенереную часть подгружать
		; XOR A			;таблица адресов для печаталки и курсорчика
		; LD HL,_6000
; P61		LD E,A
		; LD D,0
		; LD B,4
; P62		SRL E
		; RR D
		; SRL E
		; RR D
		; LD (HL), E
		; INC L
		; LD (HL), D
		; INC L
		; DJNZ	P62
		; ADD A, 4
		; DEC L
		; INC L
		; JR NZ, P61
		; LD B, L
; P63		LD E, (HL)
		; INC L
		; LD D, (HL)
		; SLA D
		; RL  E
		; LD (HL), D
		; DEC L
		; LD (HL), E
		; INC L
		; INC L
		; JR NZ, P63
		; INC H
		; LD BC, #100
; P64		LD A, B
		; EX  DE, HL
		; CALL #22B1		;part of rom procedure PIXEL-ADD
		; EX  DE, HL
		; LD A, B
		; ADD A, 8
		; LD B, A
		; LD (HL), E
		; INC L
		; LD (HL), D
		; INC L
		; JR NZ, P64
		; INC H
		; SUB A
; P66		LD B, 4
; P65		LD (HL), A
		; INC L
		; INC L
		; DJNZ	P65
		; INC A
		; DEC L
		; INC L
		; JR NZ, P66
		; INC L
		; LD C, #40
; P67		LD B, 4
		; LD DE, #3FF
; P68		SCF
		; RR  D
		; RR  E
		; RR  D
		; RR  E
		; LD (HL), D
		; INC H
		; LD (HL), E
		; DEC H
		; INC L
		; INC L
		; DJNZ	P68
		; DEC C
		; JR NZ, P67
		; RET


;-------------------------------------------
;перенёс сюда чисто для удобства запуска итогового файла из бейсика
;потом отседова переносится при старте куда надо!
fonter
					INCBIN "inc/TBL"
					INCBIN "inc/FONT"
fonter_e
				display "Gfx Table = ",TBL
				display "Font = ",FONT
				display "Start = ",STARTHERE
;-------------------------------------------
;тут пиздит по сути на длину подгруженных ранее файлов, они нужны только для перекидки в памяти.
freeadddddddr
	display "FREE ADDRES STARTS HERE = ",freeadddddddr
	display "main free = ", #c000-PlaceForExchangePagesCodes;mainend
end_bank10	equ freeadddddddr


;		org #c000,4

;Тут будут Имэджи и их имена
					; ORG		ImageNamesTable,4			;ok	
					; DB		"TEST IMAGE 0,3,7"
					; ORG		ImagesTable,4				;ImageNamesTable+#200,4			;ok
; ImagesTable		DB		0,0,0,3,0,7

			ORG	ImageNamesTable,4						;#C000,6					;SAMPLE NAMES HERE	;ok			;;ИСПРАВИТЬ !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!! дать название equ на этот адрес
				DS	#200,#20
			;ORG	ImageNamesTable,4						;#C000,6
			;	DB	"  TEST SAMPLE   "	;test sample name
			ORG	ImagesTable,4							;#C200,6					;SAMPLES HERE
				DS	#1400,0
			;ORG	ImagesTable,4							;#C200,6
				;DB	#40,0,0,#7F			;test sample

		ORG keys_all,4
		include "keys.asm"
;----------------------------------------------------------------------------------------------ВЫБОР ИМЕДЖЕЙ ИЗ СПИСКА
;IMGEDBEG
		org ImagerAddr,4	;#F400
		include "image.asm"

;генерим код в 6-ю банку

			ORG	SamplesNamePlace,6						;#C000,6					;SAMPLE NAMES HERE	;ok			;;ИСПРАВИТЬ !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!! дать название equ на этот адрес
				DS	#200,#20
			;ORG	SamplesNamePlace,6						;#C000,6
			;	DB	"  TEST SAMPLE   "	;test sample name
			ORG	SamplesTable,6							;#C200,6					;SAMPLES HERE
				DS	#3200,0
			;ORG	SamplesTable,6							;#C200,6
			;	DB	#40,0,0,#7F			;test sample

sample_editor	
		ORG SamplerAddr,6	;#F400,6				;ok
		include "sample.asm"

	display ".------------------------------------------/-/---/-----/-------/"
	display ";F.        FAST TRACKER v1.15 by Sand/MhM & Orion/dR  ()   .    "
	display "| A                   ReSOURCED VERSION                       O "
	display ";  S                                                    0       "
	display ";T. T        wow-wow-wow!	don't stop da music!            O    "
	display "; R.        ___ ___ _._o_ __ __ __    _o_._ ___ ___   O  o      "
	display "|  A       .)  /   |     |  |  |  |__|   __|   /  (.    .       "
	display ";1  C     _| _  ,  '  -  ._   _'  _  .   __'  ,  _ |_   o       "
	display "' .  K   -)___/-/__|__|__| |_| |__|__|_____|__/-/___(-    o     "
	display ";  1  E                                                    .    "
	display ".   x  R          TULA - EMPIRE OF THE KRUNCH!            .     "
	display "'----------------------------------------------------/-/snd/---/"

;	ORG start

;	org #c000,#07
;	include "play115.asm"

end_file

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

		org #c000,0
f10
		incbin "pack/ftr10.zx0"
f14
		incbin "pack/ftr14.zx0"
f16
		incbin "pack/ftr16.zx0"
f16e

        ORG 23872-5    ;23755
basic
	LINE
	db	rem
;;;; machine code example begin ;;;;
        db "-= Coded by Sand/Mayhem. Released by Himik's ZxZ/PoS-WT. 31.12.2024 =-"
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
		ld hl,#8000
        ld de,(#5CF4)
		ld b,(f16e-#c000+255)/256
		ld c,5
		call #3d13
		ld a,#14
		call page
		ld hl,f14-#4000
		call huesos
		ld a,#16
		call page
		ld hl,f16-#4000
		call huesos
		ld a,#10
		call page
		ld hl,f10-#4000
		ld de,#c000
		push de
		ld bc,f14-f10
		ldir
		pop hl
		ld de,run15
		push de
        jp dezx0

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


			; build
			if (_ERRORS == 0 && _WARNINGS == 0)
			; filenames are defined in compile script
				;специально для работы TR-DOS в SNAPSHOTe
				;загрузим переменные TR-DOS
				org 23734       ;#5cb6
				incbin "inc/trsys.c"

			labelslist LABELSLIST_FILENAME

			savesna SNA_FILENAME, run15

		EMPTYTRD "work.trd"
		page 0
        SAVETRD "work.trd",|"FTrac115.B",basic,basic_length,10 ;- save 4000h begin from C000h of RAM to file to TRD image
		savetrd "work.trd",|"fastcode.C",f10,f16e-f10
		savetrd "work.trd",|"ftr10.C",run15,end_bank10-run15
		savebin "build/ftr10",run15,end_bank10-run15
		page 4
		savetrd "work.trd",|"ftr14.C",#c000,#4000
		savebin "build/ftr14",#c000,#4000
		page 6
		savetrd "work.trd",|"ftr16.C",#c000,#4000
		savebin "build/ftr16",#c000,#4000

    endif
