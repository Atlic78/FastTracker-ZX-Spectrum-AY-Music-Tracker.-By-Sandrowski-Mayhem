;-----------------------------------------------------------------------------

keys_MainMenu
				display "Hot Keys, bank #14=",keys_MainMenu
				DB 7								;CS+1 Editor or Menu
				DW PatternEditorMainMenu_
				DB #1F								;CS+SPACE Editor or Menu
				DW PatternEditorMainMenu_

				DB #20								;SPACE Editor or Menu
				DW PatternEditorMainMenu_


				DB 8
				DW CursorLeftMainMenu				;CS+5 Cursor Left
				DB 9
				DW CursorRightMainMenu				;CS+8 Cursor Right
				DB #A
				DW CursorDownMainMenu				;CS+6 Cursor Down
				DB #B
				DW CursorUpMainMenu					;CS+7 Cursor Up

				DB #D
				DW CallWindowByEnterMainMenu		;Enter Select

				DB "w"								;W Increas Value
				DW IncreaseValue
				DB "s"								;S Decreas Value
				DW DecreaseValue

				DB #E2	;							;SS+A Samples Editor
				DW SampleListWindow;Bep
				DB #AC								;SS+I Images Editor
				DW ImageListWindow;Bep
				DB #3B								;SS+O Positions Editor
				DW PositionsEditorWindowBep

				DB #3d								;SS+L Save/Load Menu
				DW LoadModuleDiskMenu;SaveLoadWindow
				DB #c3								;SS+S Save/Load Menu
				DW SaveModuleDiskMenu;SaveLoadWindow

				DB ">"								;SS+T Tone Tables Togle
				DW ToneTableSwapKey

				DB #C8								;SS+E AutoEnvelope On (Off)
				DW AutoEnvelopeSwap
				DB #CD								;SS+D AutoEnvelope Decrease
				DW AutoEnvelopeDecreaseMainMenu
				DB #CC								;SS+F AutoEnvelope Increase
				DW AutoEnvelopeIncreaseMainMenu

				DB #3C								;SS+R AutoScroller On (Off)
				DW SetAutoScrollOnOff
				DB #26								;SS+6 AutoScroller Step Decrease
				DW AutoScrollDecreaseMainMenu
				DB #27								;SS+7 Autocroller Step Increase
				DW AutoScrollIncreaseMainMenu

				DB "!"								;SS+1 Channel A On (Off)
				DW ChanelAOnOffPatternEditor
				DB #40								;SS+2 Channel B On (Off)
				DW ChanelBOnOffPatternEditor
				DB #23								;SS+3 Channel C On (Off)
				DW ChanelCOnOffPatternEditor
				DB #24								;SS+4 Solo Channel Mode on/off
				DW SoloModeSwap

				DB "-"								;SS+J Decrease Pattern Size
				DW PatternLengthDecreaseMainMenu
				DB "+"								;SS+K Increase Pattern Size
				DW PatternLengthIncreaseMainMenu
				DB ","								;SS+N Previous Pattern
				DW PreviousPatternToEditMainMenu
				DB "."								;SS+M Next Pattern 
				DW NextPatternToEditMainMenu

				DB #28								;SS+8 Global Delay Decrease
				DW DelayDecreaseMainMenu
				DB #29								;SS+9 Global Delay Increase
				DW DelayIncreaseMainMenu

				DB #C6								;SS+Y Play Module From Current Position
				DW PlaySongFromCurrentPosition
				DB #C5								;SS+U Play Module From Begin
				DW PlaySongFromStartPosition
				DB #22								;SS+P Play Current Pattern
				DW PlayPattern

				;DB #CB	;SS+G Night Mode On/Off
				;DW NightModeOnOff
				;DB #25	;SS+5 Beep Keys on/off
				;DW BeeperSwaper


				DB 0

;-----------------------------------------------------------------------------
keys_PatternEditor

					DB 7
					DW BackToMenuFromPatternEditor			;CS+1 Exit To Main
					DB #1F
					DW BackToMenuFromPatternEditor			;CS+SPACE Exit To Menu

					DB #20
					DW BackToMenuFromPatternEditor			;SPACE Swap To Menu

					DB 8
					DW CursorGotoLeftlPatternEditor			;CS+5 Cursor Left
					DB 9
					DW CursorGotoRightlPatternEditor		;CS+8 Cursor Right
					DB #A
					DW CursorGotoDownlPatternEditor			;CS+6 Cursor Down
					DB #B
					DW CursorGotoUplPatternEditor			;CS+7 Cursor Up


					DB #06
					DW PatternBeginDecreasePatEd			;CS+2 To Begin
					DB #04
					DW PageDecreasePatternEditor			;CS+3 Page Down
					DB #05
					DW PageIncreasePatternEditor			;CS+4 Page Up

					DB #D
					DW PlayStringFromPatternEditor			;ENTER Play Strings

					DB #E
					DW CursorGotoNextChanelPatternEditor	;CS+SS Next Channel

					DB "?"									;SS+C Copy Column Of Pattern in Buffer
					DW CopyChannelInBufferPatternEditor
					DB "/"									;SS+V Paste Column Of Pattern from Beffer
					DW PasteChannelFromBufferPatternEditor
					DB #C7									;SS+Q Cut String 
					DW CutStringPatternEditor
					DB #C9									;SS+W Insert String
					DW InsertStringPatternEditor
		DB #0C									;CS+0 Cut String
		DW CutStringPatternEditor

					DB "!"									;SS+1 Channel A On (Off)
					DW ChanelAOnOffPatternEditor
					DB #40									;SS+2 Channel B On (Off)
					DW ChanelBOnOffPatternEditor
					DB #23									;SS+3 Channel C On (Off)
					DW ChanelCOnOffPatternEditor
					DB #24									;SS+4 Solo Channel Mode on/off
					DW SoloOnOffPatternEditor

					DB ">"									;SS+T Tone Tables Togle
					DW ToneTableSwapPatternEditor

					DB #60									;SS+X Transpose Channel Up 
					DW TransposeUpPatternEditor
					DB #3A									;SS+Z Transpose Channel Down 
					DW TransposeDownPatternEditor

					DB "<"									;SS+R AutoScroller On (Off)
					DW AutoScrollOnOffPatternEditor
					DB #26									;SS+6 AutoScroller Step Decrease
					DW AutoScrollDecreaseMainMenu
					DB #27									;SS+7 Autocroller Step Increase
					DW AutoScrollIncreaseMainMenu
					DB #C8									;SS+E AutoEnvelope On (Off)
					DW AutoEnvelopeOnOffPatternEditor
					DB #CD									;SS+D AutoEnvelope Decrease
					DW AutoEnvelopeDecreaseMainMenu
					DB #CC									;SS+F AutoEnvelope Increase
					DW AutoEnvelopeIncreaseMainMenu

					DB "-"									;SS+J Decrease Pattern Size
					DW PatternLengthDecreaseMainMenu
					DB "+"									;SS+K Increase Pattern Size
					DW PatternLengthIncreaseMainMenu
					DB "."									;SS+M Next Pattern 
					DW PatternNumberIncreasePatEd
					DB ","									;SS+N Previous Pattern
					DW PatternNumberDecreasePatEd

					DB #28									;SS+8 Global Delay Decrease
					DW DelayDecreaseMainMenu
					DB #29									;SS+9 Global Delay Increase
					DW DelayIncreaseMainMenu

					;DB #25	;SS+5 Beep Keys on/off
					;DW BeeperOnOffPatternEditor

		DB #E2	;							;SS+A Samples Editor
		DW SampleListWindow
		DB #AC								;SS+I Images Editor
		DW ImageListWindow;Bep
		DB #3B								;SS+O Positions Editor
		DW PositionsEditorWindowBep


		DB #C6								;SS+Y Play Module From Current Position
		DW PlaySongFromCurrentPositionEd
		DB #C5								;SS+U Play Module From Begin
		DW PlaySongFromStartPositionEd
		DB #22								;SS+P Play Current Pattern
		DW PlayPatternEd




					DB 0

;-----------------------------------------------------------------------------
keys_PositionMenu			DB 7									;CS+1 Exit
							DW ExitFromPositionEditor
							DB #1F									;CS+SPACE Exit
							DW ExitFromPositionEditor

							DB 8									;CS+5 Cursor Left
							DW CursorLeftRightPositionEditor	
							DB 9									;CS+8 Cursor Right
							DW CursorLeftRightPositionEditor
							DB #A									;CS+6 Cursor Down
							DW CursorDownPositionEditor	
							DB #B									;CS+7 Cursor Up
							DW CursorUpPositionEditor

							DB 4									;CS+3 Page Up
							DW PageUpPositionEditor	
							DB 5									;CS+3 Page Down
							DW PageDownPositionEditor
	
							DB #D									;ENTER GoTo Positon Under Cursor          -
							DW GoToPositionUnderCursorPositionEditor;

							DB "w"									;W Increase Value
							DW IncreaseValuePositionEditor
							DB "s"									;S Decrease Value
							DW DecreaseValuePositionEditor

							DB #31									;1 Set Begin Loop
							DW SetBeginOfPositionList
							DB #32									;2 Set End Loop
							DW SetEndOfPositionList

							DB "0"									;0 Null Value
							DW ClearValuePositionEditor

							DB 0



;-----------------------------------------------------------------------------
keys_ImageList
				DB 7							;CS+1 Exit
				DW BackToMainMenu_ReInit;_beep
				DB #1F							;CS+SPACE Exit
				DW BackToMainMenu_ReInit;_beep

				DB 8							;CS+5 Cursor Left
				DW PageUpImageList;CursorLeftImageList
				DB 9							;CS+8 Cursor Right
				DW PageDownImageList;CursorRightImageList
				DB #A							;CS+6 Cursor Down
				DW CursorDownImageList
				DB #B							;CS+7 Cursor UP
				DW CursorUpImageList

				DB 4							;CS+3 Page Up
				DW PageUpImageList
				DB 5							;CS+4 Page Down
				DW PageDownImageList

				DB #D							;ENTER Select
				DW SelectImageByEnterImageList

				DB "?"							;CS+C Copy Image To Buffer
				DW CopyImageToBufferImageList
				DB "/"							;CS+V Paste Image From Buffer
				DW PasteImageFromBufferImageList

				DB ","							;CS+N ReName Image
				DW RenameImageImageList
	
				;db #c3
				;dw SaveImageListerMenu

				DB 0


keys_ImageEditor																										;проверить не хватает некоторых кнопок управления
					DB 7									;CS+1 Exit To Image Selector
					DW #0052
					DB #1F									;CS+SPACE Exit To Image Selector
					DW #0052

					DB 8									;CS+5 Cursor Left
					DW CursorLeftRightImageEditor
					DB 9									;CS+8 Cursor Right
					DW CursorLeftRightImageEditor
					DB #A									;CS+6 Cursor Down
					DW CursorDownImageEditor
					DB #B									;CS+7 Cursor Up
					DW CursorUpImageEditor

			DB "0"									;0 Null Value
			DW ClearValueImageEditor

					DB #C9									;SS+W Insert String
					DW InsertStringImageEditor
					DB #C7									;SS+Q Cut String 
					DW CutStringImageEditor
					DB #0C									;CS+0 Cut String
					DW CutStringImageEditor

					DB "w"									;W Increas Value
					DW IncreaseImageEditor
					DB "s"									;S Decrease Value
					DW DecreaseImageEditor

					DB "e"									;E Fast Increas Value
					DW IncreaseFastImageEditor
					DB "d"									;D Fast Decrease Value
					DW DecreaseFastImageEditor

				DB "n"									;N Change sigN -/+ (Inverse?)
				DW SignValueImageEditor
				DB "g"									;G Set/Unset Glide
				DW SlideOnOffImageEditor
	
					DB "z"									;Z Set С-4
					DW PlayC4ImageEditor
					DB "x"									;X Set D-4
					DW PlayD4ImageEditor
					DB "c"									;C Set E-4
					DW PlayE4ImageEditor
					DB #D									;ENTER Play Image
					DW PlayImageEditorFu


					DB #31									;1 Set Begin Loop
					DW LoopFromImageEditor
					DB #32									;2 Set End Loop
					DW LoopToImageEditor

					DB ">"									;SS+T Tone Tables Togle
					DW ToneTableSwapImageEditor

	DB "?"									;SS+C Copy to bufer
	dw CopyImagePartInBuffer
	DB "/"									;SS+V Paste Column Of Pattern from Beffer
	DW PasteImagePartFromBuffer



					DB 0

;-----------------------------------------------------------------------------
keys_SampleList
			DB 7							;CS+1 Exit To Sample Selector
			DW BackToMainMenu_ReInit
			DB #1F							;CS+SS Exit To Image Selector
			DW BackToMainMenu_ReInit

			DB 8							;CS+5 Cursor Left
			DW CursorPageUpSampleList
			DB 9							;CS+8 Cursor Right
			DW CursorPageDownSampleList
			DB #A							;CS+6 Cursor Down
			DW CursorDownSampleList
			DB #B							;CS+7 Cursor UP
			DW CursorUpSampleList

			DB 4							;CS+3 Page Up
			DW CursorPageUpSampleList
			DB 5							;CS+4 Page Down
			DW CursorPageDownSampleList

			DB #D							;ENTER Select
			DW SelectSampleByEnterSampleList

			DB "?"							;CS+C Copy Sample To Buffer
			DW CopySampleToBufferSampleList
			DB "/"							;CS+V Paste Sample From Buffer
			DW PasteSampleFromBufferSampleList

			DB ","							;CS+N ReName Sample
			DW RenameSampleSampleList

				;db #c3
				;dw SaveSampleListerMenu

			DB 0



keys_SampleEditor
				DB 7				;caps+1 edit mode				;проверить и если не нужно - удалить
				DW #0052		;ret to sample menu
				DB #1F				;break
				DW #0052



				DB 8							;CS+5 Cursor LEFT
				DW CursorLeftSampleEditor
				DB 9							;CS+8 Cursor RIGHT
				DW CursorRightSampleEditor
				DB #A							;CS+6 Cursor DOWN
				DW CursorDownSampleEditor
				DB #B							;CS+7 Cursor UP
				DW CursorUpSampleEditor

				DB "0"								; Null Value
				DW ClearValuesSampleEditor

				DB #C9									;SS+W Insert String
				DW AddSegmentOfSampleSampleEditor
				DB #C7									;SS+Q Cut String 
				DW CutSegmentOfSampleSampleEditor
				DB #0C								;CS+0 Cut String
				DW CutSegmentOfSampleSampleEditor

				DB "w"									;W Increas Value
				DW IncreaseValueSampleEditor
				DB "s"									;S Decrease Value
				DW DecreaseValueSampleEditor
				DB "e"									;E Fast Increas Value
				DW FastIncreaseValueSampleEditor
				DB "d"									;D Fast Decrease Value
				DW FastDecreaseValueSampleEditor

			DB "m"									;M Set/Unset Mask of Noise/Tone/Envelope
			DW SetMaskSampleEditor
			DB "n"									;N Change sigN -/+ (Inverse?)
			DW SetSignOfValueSampleEditor
			DB "g"									;G Set/Unset Glide
			DW SetSliderSampleEditor

				DB "z"									;Z Set С-4
				DW PlayToneC4sampleEditor
				DB "x"									;X Set D-4
				DW PlayToneD4sampleEditor
				DB "c"									;C Set E-4
				DW PlayToneE4sampleEditor
				DB #D									;ENTER Play Sample
				DW PlayMaskedSampleSampleEditor

				DB #31									;1 Set Begin Loop
				DW SetLoopBeginSampleEditor
				DB #32									;2 Set End Loop
				DW SetLoopEndSampleEditor

				DB ">"									;SS+T Tone Tables Togle
				DW ToneTableSwapSampleEditor
		
	DB "?"									;SS+C Copy to bufer
	dw CopySamplePartInBuffer
	DB "/"									;SS+V Paste Column Of Pattern from Beffer
	DW PasteSamplePartFromBuffer

		
				DB 0


;-----------------------------------------------------------------------------
keys_SaveLoadMenu
				DB 7								;CS+1 Exit
				DW ExitSaveLoadMenu
				DB #1F								;CS+SPACE Exit
				DW ExitSaveLoadMenu

				DB #A								;CS+6 Cursor Down
				DW CursorDownDiskMenu
				DB #B								;CS+7 Cursor Up
				DW CursorUpDiskMenu

				DB #D								;ENTER Select 
				DW SelectOptionDiskMenu

				DB 0

;-----------------------------------------------------------------------------
keys_trdos
				DB 7								;CS+1 Exit
				DW BackFromTrdos;BackToMainMenu_ReInit
				DB #1F								;CS+SPACE Exit
				DW BackFromTrdos;BackToMainMenu_ReInit

				DB 8								;CS+5 Cursor Left
				DW CursorLeftTrdos
				DB 9								;CS+8 Cursor Right
				DW CursorRightTrdos
				DB #A								;CS+6 Cursor Down
				DW CursorDownTrdos
				DB #B								;CS+7 Cursor Up
				DW CursorUpTrdos

				DB #D								;ENTER Select File From Catalogue for Save/Load
				DW SelectFileByEnterTrdos

				DB "<"								;SS+R ReRead Catalogue
				DW ReReadCatalogueTrdos

				DB ","								;CS+N Enter FileNmae for Save/Load
				DW FileNameEntering

				DB 0
keys_MainMenu_end
	display "Keys Len: ",keys_MainMenu_end-keys_MainMenu



