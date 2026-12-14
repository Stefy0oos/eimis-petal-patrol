STACK SEGMENT PARA STACK
	DB 64 DUP (' ')                ;reserve 64 bytes for the stack
STACK ENDS

DATA SEGMENT PARA 'DATA'

	WINDOW_WIDTH DW 140h           ;the width of the window (320 pixels)
	WINDOW_BOUNDS DW 08h           ;the ship can not get closer than 8 pixels to the side borders

	BACKGROUND_COLOR DB 00h        ;black (0) for the sky
	BRIGHT_PALETTE DB 10h          ;bit 4 of BL turns on the bright version of the palette
	PALETTE_NUMBER DB 01h          ;CGA palette 1: cyan, magenta, white

	TIME_AUX DB 0                  ;variable used when checking if the time has changed

	SHIP_START_X DW 92h            ;each new game starts with the ship at column 146 (like BALL_ORIGINAL_X)
	SHIP_X DW 92h                  ;X position (column) of Eimi's ship (146)
	SHIP_START_Y DW 0B1h           ;the menus draw Eimi higher, so each new game puts her back on line 177
	SHIP_Y DW 0B1h                 ;Y position (line) of Eimi's ship (177), so she ends just above the grass (177 + 19 = 196)
	SHIP_WIDTH DW 1Ch              ;the ship is 28 pixels wide
	SHIP_HEIGHT DW 13h             ;the ship is 19 pixels high
	SHIP_VELOCITY DW 04h           ;each key press moves the ship 4 pixels

	BULLET_X DW 0                  ;X position (column) of Eimi's water drop
	BULLET_Y DW 0                  ;Y position (line) of Eimi's water drop
	BULLET_WIDTH DW 04h            ;the drop is 4 pixels wide
	BULLET_HEIGHT DW 0Eh           ;the drop is 14 pixels high
	BULLET_VELOCITY_Y DW -7        ;Y (vertical) velocity of the drop, negative because it goes up
	BULLET_ACTIVE DB 0             ;1 = the drop is in the air, 0 = there is no drop
	BULLET_TOP_LIMIT DW 08h        ;the drop disappears above this line (lines 0-7 are for the score)

	;unique mechanic: the watering ship fills up while Eimi plays, a full shot is worth double
	CHARGE_FRAMES DB 0             ;frames of charge, it goes up by 1 each frame and stops at CHARGE_FULL
	CHARGE_FULL EQU 18h            ;24 frames: from here the antennas are cyan and the shot is charged
	SHOT_CHARGED DB 0              ;1 = the drop in the air left with the full charge, 0 = normal drop

	SPIKE_X DW 0                   ;X position (column) of the BURRS' spike
	SPIKE_Y DW 0                   ;Y position (line) of the BURRS' spike
	SPIKE_SIZE DW 06h              ;the spike is a square of 6x6 pixels
	SPIKE_VELOCITY_Y DW 04h        ;Y (vertical) velocity of the spike, positive because it goes down
	SPIKE_ACTIVE DB 0              ;1 = the spike is falling, 0 = there is no spike
	SPIKE_BOTTOM_LIMIT DW 0BEh     ;the spike disappears below this line (190 = GRASS_Y - SPIKE_SIZE)
	SPIKE_TIMER DW 0               ;frames waited since the last spike
	SPIKE_DELAY DW 20h             ;the BURRS can fire once every 32 frames

	;used by ENEMIES_ATTACK to choose the BURR that fires
	SHIP_CENTER_X DW 0             ;column of the center of Eimi
	BEST_DISTANCE DW 0             ;smallest distance in X found so far
	SHOOTER_X DW 0                 ;X position of the BURR closest to Eimi
	SHOOTER_Y DW 0                 ;Y position of the BURR closest to Eimi

	GAME_ACTIVE DB 1               ;is the game active? (1 -> Yes, 0 -> No (game over))
	CURRENT_SCENE DB 0             ;the index of the current scene (0 -> main menu, 1 -> game)

	;the BURRS move together: only the formation has a position, each enemy is placed from it
	FORMATION_X DW 34h             ;X position (column) of the top left corner of the formation (52)
	FORMATION_Y DW 18h             ;Y position (line) of the top left corner of the formation (24)
	FORMATION_WIDTH DW 0D8h        ;the formation is 216 pixels wide (4 gaps of 48 + one BURR of 24)
	FORMATION_VELOCITY_X DW 02h    ;X (horizontal) velocity of the formation, positive = to the right
	FORMATION_DROP DW 06h          ;the formation goes down 6 lines each time it bounces
	FORMATION_START_X DW 34h       ;each new wave starts again at column 52 (like BALL_ORIGINAL_X in ep10)
	FORMATION_START_Y DW 18h       ;each new wave starts again at line 24
	FORMATION_START_SPEED DW 02h   ;speed of the first wave, a new game goes back to it
	FORMATION_SPEED DW 02h         ;speed of the current wave (2 in the first wave), without the direction
	FORMATION_MAX_SPEED DW 04h     ;the waves stop getting faster at 4 pixels per frame

	ENEMY_COLUMNS DW 05h           ;5 BURRS in each row
	ENEMY_ROWS DW 02h              ;2 rows of BURRS
	ENEMY_COLUMN_GAP DW 30h        ;48 pixels between the left sides of two neighbour columns
	ENEMY_ROW_GAP DW 20h           ;32 pixels between the tops of the two rows
	ENEMY_WIDTH DW 18h             ;each BURR is 24 pixels wide
	ENEMY_HEIGHT DW 0Eh            ;each BURR is 14 pixels high
	ENEMY_COUNT DW 0Ah             ;10 BURRS in total (5 columns x 2 rows)
	ENEMIES_LEFT DW 0Ah            ;how many BURRS are still alive in this wave

	;one byte per BURR, row by row: 1 = alive, 0 = destroyed
	ENEMY_ALIVE DB 01h,01h,01h,01h,01h  ;row 0 (enemies 0 to 4)
	            DB 01h,01h,01h,01h,01h  ;row 1 (enemies 5 to 9)

	;used by the procedures that walk through ENEMY_ALIVE (draw, collision, attack) and by DRAW_ENEMY
	ENEMY_X DW 0                   ;X position (column) of the current BURR
	ENEMY_Y DW 0                   ;Y position (line) of the current BURR
	ENEMY_COLUMN DW 0              ;column of the current BURR (0 to 4)
	ENEMY_ROW DW 0                 ;row of the current BURR (0 to 1)
	ENEMIES_ERASE_MODE DB 0        ;1 = DRAW_ENEMIES paints each live BURR black instead of drawing it

	;each broken BURR leaves a flower that falls from its place and is planted on the grass
	;like ENEMY_ALIVE, one entry per flower, but each entry has two DW (X and Y), so 2 bytes per entry
	MAX_FLOWERS DW 14h             ;the table has room for 20 flowers
	FLOWER_COUNT DW 0              ;how many entries are used (falling and planted flowers)
	FLOWER_X DW 20 DUP (0)         ;X position (column) of each flower
	FLOWER_Y DW 20 DUP (0)         ;Y position (line) of each flower
	FLOWER_SIZE DW 0Ah             ;a flower is a square of 10x10 pixels
	FLOWER_VELOCITY_Y DW 04h       ;a falling flower goes down 4 lines per frame
	FLOWER_PLANTED_Y DW 0BBh       ;Y = 187 means planted: the bottom petal touches the first line of the grass
	FLOWERS_ERASE_MODE DB 0        ;1 = DRAW_FLOWERS paints each falling flower black instead of drawing it

	;used by DRAW_FLOWER, the position of the flower being drawn
	FLOWER_DRAW_X DW 0
	FLOWER_DRAW_Y DW 0

	SCORE DW 0                     ;points of the game (a DW, so it can go up to 65535)
	POINTS_PER_BURR DW 0Ah         ;a BURR broken with a normal drop is worth 10 points
	POINTS_CHARGED_BURR DW 14h     ;a BURR broken with a charged drop is worth 20 points
	SCORE_CHANGED DB 01h           ;1 = the score text must be printed again (1 at the start, so it is printed once)

	;the two texts are next to each other in memory and only the second one ends with '$'
	;so printing TEXT_SCORE prints 'FLOWERS 00000', and UPDATE_SCORE_TEXT only changes the digits
	TEXT_SCORE DB 'FLOWERS '       ;label of the score (row 0, column 1)
	TEXT_SCORE_DIGITS DB '00000','$' ;the five digits of the score, with zeros on the left

	;the PC speaker makes a square wave of 1193180 / divisor Hz, so each divisor is 1193180 / frequency
	DROP_DIVISOR EQU 1085          ;1100 Hz, a drop comes out
	BURR_DIVISOR EQU 2712          ;440 Hz, a BURR breaks
	LOSS_DIVISOR EQU 5424          ;220 Hz, Eimi loses the game
	NOTE_G5_DIVISOR EQU 1522       ;784 Hz, note 1 of the wave melody (G5)
	NOTE_A5_DIVISOR EQU 1356       ;880 Hz, note 2 of the wave melody (A5)
	NOTE_E5_DIVISOR EQU 1811       ;659 Hz, note 3 of the wave melody (E5)
	NOTE_C6_DIVISOR EQU 1140       ;1047 Hz, note 4 of the wave melody (C6)

	;how many frames each sound lasts
	DROP_FRAMES EQU 1
	BURR_FRAMES EQU 3
	LOSS_FRAMES EQU 5
	SHORT_NOTE_FRAMES EQU 2        ;the first three notes of the melody
	LONG_NOTE_FRAMES EQU 4         ;the last note of the melody

	SOUND_DIVISOR DW 0             ;divisor of the sound that SOUND_ON plays
	SOUND_TIMER DB 0               ;frames left until the speaker is turned off (0 = silence)

	;texts of the title screen and the game over screen (each one is printed at its own row and column)
	TEXT_MAIN_MENU_TITLE DB "EIMI'S PETAL PATROL",'$'           ;row 2, column 10
	TEXT_MAIN_MENU_STORY DB 'HELP EIMI SAVE THE MEADOW','$'     ;row 5, column 7
	TEXT_MAIN_MENU_START DB 'PRESS SPACE','$'                   ;row 15, column 14 (it blinks)
	TEXT_MAIN_MENU_CONTROLS DB 'A/D MOVE  SPACE FIRE  ESC EXIT','$' ;row 18, column 5
	TEXT_GAME_OVER_TITLE DB 'GAME OVER, EIMI','$'               ;row 4, column 12
	TEXT_GAME_OVER_SCORE DB 'FINAL SCORE ','$'                  ;row 7, column 11 (the digits go at column 23)
	TEXT_GAME_OVER_OPTIONS DB 'R RETRY  E MENU  ESC EXIT','$'   ;row 13, column 7

	;the title scene: 6 flowers on the grass, 3 BURRS (the middle one higher) and Eimi floating
	TITLE_FLOWERS_X DW 24h,3Ah,5Eh,0D8h,0FCh,112h ;columns 36, 58, 94, 216, 252 and 274 (all on line 187)
	TITLE_FLOWER_COUNT DW 06h
	TITLE_BURRS_X DW 48h,94h,0E0h  ;columns 72, 148 and 224
	TITLE_BURRS_Y DW 4Dh,42h,4Dh   ;lines 77, 66 and 77
	TITLE_BURR_COUNT DW 03h
	TITLE_SHIP_Y DW 0A5h           ;Eimi floats from line 165 down to line 172
	TITLE_COUNTER DW 0             ;frames of the title, it goes from 0 to 31 and back to 0
	TITLE_LOOP_FRAMES DW 20h       ;32 frames: one float down and up and one blink of PRESS SPACE
	START_TEXT_FRAMES DW 18h       ;PRESS SPACE is seen during the first 24 frames of the counter

	;the game over scene: Eimi rests near the grass and her flowers are put in a row
	GAME_OVER_SHIP_Y DW 0A2h       ;Eimi is drawn at line 162
	SAVED_FLOWERS_START_X DW 14h   ;the row of flowers starts at column 20
	SAVED_FLOWERS_GAP DW 0Eh       ;14 pixels between the left sides of two flowers of the row
	SHIP_EYES_CLOSED DB 0          ;1 = DRAW_SHIP draws Eimi with her eyes closed

	;parameters for PRINT_TEXT, filled before each call
	TEXT_ROW DB 0                  ;row of the text (0 to 24)
	TEXT_COLUMN DB 0               ;column of the text (0 to 39 in mode 04h)
	TEXT_POINTER DW 0              ;address of the first character of the text (it must end with '$')

	GRASS_Y DW 0C4h              ;Y position (line) of the pink grass strip (196)
	GRASS_WIDTH DW 140h            ;the grass covers the whole width of the window (320)
	GRASS_HEIGHT DW 04h            ;the grass is 4 lines high

	;parameters for DRAW_RECT, filled before each call
	RECT_X DW 0                    ;X position (column) of the rectangle
	RECT_Y DW 0                    ;Y position (line) of the rectangle
	RECT_WIDTH DW 0                ;how many pixels the rectangle has in width
	RECT_HEIGHT DW 0               ;how many pixels the rectangle has in height
	RECT_COLOR DB 0                ;color of the rectangle (0 to 3 in mode 04h)

DATA ENDS

CODE SEGMENT PARA 'CODE'

	MAIN PROC FAR
	ASSUME CS:CODE,DS:DATA,SS:STACK ;assume as code,data and stack segments the respective registers
	;start of the program as in ep02: DOS starts it with DS pointing to its own area (the PSP),
	;so DS must be changed to our DATA segment before any variable can be used
	PUSH DS                         ;keep the DS that DOS gave us on the stack
	SUB AX,AX                       ;AX = 0
	PUSH AX                         ;and a 0 next to it (the tutorial keeps these two values)
	MOV AX,DATA                     ;a segment register can not be loaded with a constant,
	MOV DS,AX                       ;so the address of DATA goes through AX into DS
	POP AX                          ;take the two values out again,
	POP AX                          ;so the stack is empty when the game starts

		;the program starts on the title screen (CURRENT_SCENE = 0), which sets the video mode
		;the screen of the game is cleared and the grass drawn by RESET_GAME, once per game

		CHECK_TIME:                ;time checking loop

			;like ep20: the scene decides what this turn of the loop does
			;SHOW_MAIN_MENU is too far for JE (A2053), so we invert the condition and use JMP
			CMP CURRENT_SCENE,00h  ;are we on the title screen?
			JNE RUN_GAME_FRAME     ;no -> run a frame of the game
			JMP SHOW_MAIN_MENU     ;yes -> show the title

			RUN_GAME_FRAME:
			MOV AH,2Ch            ;get the system time
			INT 21h                ;CH = hour CL = minute DH = second DL = 1/100 seconds

			CMP DL,TIME_AUX        ;is the current time equal to the previous one (TIME_AUX)?
			JE CHECK_TIME          ;if it is the same, check again
			;if it reaches this point, it's because the time has passed

			MOV TIME_AUX,DL        ;update time

			CALL UPDATE_SOUND      ;count one frame of the short sound and turn it off when it ends

			;improvement over the tutorial: the tutorial (ep08) sets the video mode again on every
			;frame, which turns the whole screen black for a moment and makes it flicker
			;here only the figures that move are painted black at their current position
			;everything is erased before anything is drawn, so no figure erases a part of another
			CALL ERASE_FLOWERS     ;paint the falling flowers black
			CALL ERASE_BULLET      ;paint the drop black (if there is one)
			CALL ERASE_SPIKE       ;paint the spike black (if there is one)
			CALL ERASE_SHIP        ;paint the ship black
			CALL ERASE_ENEMIES     ;paint each live BURR black

			;the drop moves before the keys are read, so a new drop starts moving on the next frame
			;the same with the spike: it moves before ENEMIES_ATTACK can fire a new one
			CALL MOVE_BULLET       ;move the drop up (if there is one)
			CALL MOVE_SPIKE        ;move the spike down (if there is one)
			CALL MOVE_FLOWERS      ;the falling flowers go down until they are planted
			CALL UPDATE_CHARGE     ;one more frame of charge (before MOVE_SHIP, which may fire)
			CALL MOVE_SHIP        ;move the ship, fire or exit (check for pressing of keys)
			CALL MOVE_ENEMIES      ;move the formation and bounce it on the borders

			;the loss is checked before the drop, so it wins if both happen in the same frame
			CALL CHECK_SPIKE_SHIP_COLLISION ;the game ends if the spike touches Eimi
			CALL ENEMIES_ATTACK    ;the game ends if a BURR reached Eimi, the closest BURR fires

			CMP GAME_ACTIVE,00h    ;did Eimi lose in this frame?
			JE SHOW_GAME_OVER

			;the collision is checked after everything moved and before anything is drawn
			;a BURR that is hit was already painted black above, and now it is not drawn again
			CALL CHECK_BULLET_ENEMY_COLLISION ;destroy the BURR touched by the drop

			;the flowers go first, so Eimi, the BURRS and the shots are drawn on top of them
			;the planted flowers are drawn on every frame because erasing Eimi can paint over them
			CALL DRAW_FLOWERS      ;draw every flower of the table
			CALL DRAW_ENEMIES      ;draw only the BURRS that are still alive
			CALL DRAW_SHIP        ;draw the ship with the updated position
			CALL DRAW_BULLET       ;draw the drop (if there is one)
			CALL DRAW_SPIKE        ;draw the spike (if there is one)

			CALL DRAW_UI           ;print the score (only when it changed)

			CMP ENEMIES_LEFT,00h   ;was the last BURR broken in this frame?
			JE SHOW_WAVE_CLEARED

			JMP CHECK_TIME         ;after everything checks time again

			;the melody plays after drawing, so the screen shows the last frame while the game waits
			SHOW_WAVE_CLEARED:
				CALL PLAY_WAVE_MELODY
				CALL ERASE_SPIKE   ;the spike of the old wave leaves the screen before START_NEW_WAVE removes it
				CALL START_NEW_WAVE
				JMP CHECK_TIME

			;the loss sound plays complete with the game stopped, then the game over screen appears
			;the menus wait for a valid key inside, so when they return the scene is already decided
			SHOW_GAME_OVER:
				MOV CHARGE_FRAMES,00h ;Eimi lost, her nozzle empties, so the menus draw white antennas
				MOV SOUND_DIVISOR,LOSS_DIVISOR
				MOV SOUND_TIMER,LOSS_FRAMES
				CALL PLAY_NOTE
				CALL DRAW_GAME_OVER_MENU
				JMP CHECK_TIME

			SHOW_MAIN_MENU:
				CALL DRAW_MAIN_MENU
				JMP CHECK_TIME

		RET
	MAIN ENDP

	;sets CGA mode 04h (this also erases the screen), the background color and the bright palette
	;called only when a screen begins (title, game over, new game), the frames erase only the figures that move
	CLEAR_SCREEN PROC NEAR
		MOV AH,00h                 ;set the configuration to video mode
		MOV AL,04h                 ;choose CGA mode 04h (320x200, 4 colors)
		INT 10h                    ;execute the configuration

		MOV AH,0Bh                 ;set the configuration
		MOV BH,00h                 ;to the background color
		MOV BL,BACKGROUND_COLOR    ;choose black as background color (bits 0-3)
		OR BL,BRIGHT_PALETTE       ;turn on bit 4 so colors 1, 2 and 3 are the bright ones
		INT 10h                    ;execute the configuration

		MOV AH,0Bh                 ;set the configuration
		MOV BH,01h                 ;to the palette
		MOV BL,PALETTE_NUMBER      ;choose palette 1 (cyan, magenta, white)
		INT 10h                    ;execute the configuration

		;every change of screen passes through here, so each new screen starts in silence
		CALL SOUND_OFF
		MOV SOUND_TIMER,00h

		RET
	CLEAR_SCREEN ENDP

	;draws a filled rectangle using RECT_X, RECT_Y, RECT_WIDTH, RECT_HEIGHT and RECT_COLOR
	;same double loop as DRAW_BALL (ep06), but with JL so it draws exactly WIDTH x HEIGHT pixels
	DRAW_RECT PROC NEAR

		MOV CX,RECT_X              ;set the initial column (X)
		MOV DX,RECT_Y              ;set the initial line (Y)

		DRAW_RECT_HORIZONTAL:
			MOV AH,0Ch             ;set the configuration to writing a pixel
			MOV AL,RECT_COLOR      ;choose the color of the rectangle
			MOV BH,00h             ;set the page number
			INT 10h                ;execute the configuration

			INC CX                 ;next column (one pixel to the right)
			MOV AX,CX              ;CX - RECT_X < RECT_WIDTH (Y -> we continue to the next column, N -> we go to the next line)
			SUB AX,RECT_X
			CMP AX,RECT_WIDTH
			JL DRAW_RECT_HORIZONTAL

			MOV CX,RECT_X          ;the CX register goes back to the initial column
			INC DX                 ;we advance one line

			MOV AX,DX              ;DX - RECT_Y < RECT_HEIGHT (Y -> we continue to the next line, N -> we exit this procedure)
			SUB AX,RECT_Y
			CMP AX,RECT_HEIGHT
			JL DRAW_RECT_HORIZONTAL

		RET
	DRAW_RECT ENDP

	;puts a new drop just above the antennas of the ship and marks it as active
	FIRE_BULLET PROC NEAR

		;the antennas are the nozzle: the 4 pixel drop covers columns 12 to 15, centered between them
		MOV AX,SHIP_X
		ADD AX,0Ch                 ;the drop starts 12 columns to the right of SHIP_X
		MOV BULLET_X,AX

		MOV AX,SHIP_Y
		SUB AX,BULLET_HEIGHT       ;the bottom of the drop touches the top of the antennas (SHIP_Y - 14)
		MOV BULLET_Y,AX

		MOV BULLET_ACTIVE,01h      ;the drop is now in the air

		;the drop remembers if it left with the full charge, because the points are decided when it hits
		MOV SHOT_CHARGED,00h       ;normal drop, unless the charge is full
		CMP CHARGE_FRAMES,CHARGE_FULL ;CHARGE_FRAMES < CHARGE_FULL (Y -> it stays a normal drop)
		JL EMPTY_CHARGE
		MOV SHOT_CHARGED,01h       ;charged drop

		EMPTY_CHARGE:
		MOV CHARGE_FRAMES,00h      ;the nozzle is empty again, so the antennas go back to white

		;a short beep that plays while the game goes on
		MOV SOUND_DIVISOR,DROP_DIVISOR
		MOV SOUND_TIMER,DROP_FRAMES
		CALL SOUND_ON

		RET
	FIRE_BULLET ENDP

	;moves the drop up like MOVE_BALL (ep08) moves the ball, and turns it off when it leaves the top
	MOVE_BULLET PROC NEAR

		CMP BULLET_ACTIVE,00h      ;is there a drop in the air?
		JE EXIT_BULLET_MOVEMENT    ;no -> there is nothing to move

		MOV AX,BULLET_VELOCITY_Y
		ADD BULLET_Y,AX            ;move the drop vertically (the velocity is negative, so it goes up)

		MOV AX,BULLET_TOP_LIMIT
		CMP BULLET_Y,AX            ;BULLET_Y < BULLET_TOP_LIMIT (Y -> the drop left the playing area)
		JL DEACTIVATE_BULLET

		RET

		;same idea as RESET_BALL_POSITION (ep10): the drop is not drawn again until it is fired
		DEACTIVATE_BULLET:
			MOV BULLET_ACTIVE,00h
			MOV SHOT_CHARGED,00h   ;there is no drop, so there is no charged drop either
			RET

		EXIT_BULLET_MOVEMENT:
			RET

	MOVE_BULLET ENDP

	;not in the tutorial: the unique mechanic, the nozzle fills by one frame of charge on each frame
	;it keeps filling while Eimi moves or a drop is in the air, and it stops at CHARGE_FULL
	UPDATE_CHARGE PROC NEAR

		CMP CHARGE_FRAMES,CHARGE_FULL ;CHARGE_FRAMES >= CHARGE_FULL (Y -> the nozzle is already full)
		JGE EXIT_UPDATE_CHARGE
		INC CHARGE_FRAMES          ;one more frame of charge

		EXIT_UPDATE_CHARGE:
			RET
	UPDATE_CHARGE ENDP

	;reads the keyboard like MOVE_PADDLES (ep12): A/D move the ship, space fires, ESC exits
	MOVE_SHIP PROC NEAR

		;check if any key is being pressed (if not, exit the procedure)
		MOV AH,01h
		INT 16h
		JZ EXIT_SHIP_MOVEMENT      ;ZF = 1, JZ -> Jump If Zero (no key in the buffer)

		;check which key is being pressed (AL = ASCII character)
		MOV AH,00h
		INT 16h

		;if it is 'a' or 'A' move left
		CMP AL,61h                 ;'a'
		JE MOVE_SHIP_LEFT
		CMP AL,41h                 ;'A'
		JE MOVE_SHIP_LEFT

		;if it is 'd' or 'D' move right
		CMP AL,64h                 ;'d'
		JE MOVE_SHIP_RIGHT
		CMP AL,44h                 ;'D'
		JE MOVE_SHIP_RIGHT

		;if it is the space bar, fire
		CMP AL,20h                 ;' '
		JE SHIP_FIRE

		;if it is ESC, go back to DOS
		CMP AL,1Bh                 ;ESC
		JE EXIT_TO_DOS
		JMP EXIT_SHIP_MOVEMENT     ;any other key is ignored

		MOVE_SHIP_LEFT:
			MOV AX,SHIP_VELOCITY
			SUB SHIP_X,AX

			MOV AX,WINDOW_BOUNDS
			CMP SHIP_X,AX          ;SHIP_X < 0 + WINDOW_BOUNDS (Y -> the ship passed the left border)
			JL FIX_SHIP_LEFT_POSITION
			JMP EXIT_SHIP_MOVEMENT

			FIX_SHIP_LEFT_POSITION:
				MOV SHIP_X,AX      ;put the ship exactly on the left limit
				JMP EXIT_SHIP_MOVEMENT

		MOVE_SHIP_RIGHT:
			MOV AX,SHIP_VELOCITY
			ADD SHIP_X,AX

			MOV AX,WINDOW_WIDTH
			SUB AX,WINDOW_BOUNDS
			SUB AX,SHIP_WIDTH
			CMP SHIP_X,AX          ;SHIP_X > WINDOW_WIDTH - WINDOW_BOUNDS - SHIP_WIDTH (Y -> the ship passed the right border)
			JG FIX_SHIP_RIGHT_POSITION
			JMP EXIT_SHIP_MOVEMENT

			FIX_SHIP_RIGHT_POSITION:
				MOV SHIP_X,AX      ;put the ship exactly on the right limit (284)
				JMP EXIT_SHIP_MOVEMENT

		;only one drop can be in the air, so space does nothing while the drop is active
		SHIP_FIRE:
			CMP BULLET_ACTIVE,00h
			JNE EXIT_SHIP_MOVEMENT
			CALL FIRE_BULLET
			JMP EXIT_SHIP_MOVEMENT

		EXIT_TO_DOS:
			CALL CONCLUDE_EXIT_GAME

		EXIT_SHIP_MOVEMENT:
			RET

	MOVE_SHIP ENDP

	;goes back to the text mode and ends the program (ep21)
	CONCLUDE_EXIT_GAME PROC NEAR

		CALL SOUND_OFF             ;a beep could be playing when ESC is pressed

		MOV AH,00h                 ;set the configuration to video mode
		MOV AL,02h                 ;choose text mode 80x25
		INT 10h                    ;execute the configuration

		MOV AH,4Ch                 ;terminate program
		INT 21h                    ;go back to DOS

	CONCLUDE_EXIT_GAME ENDP

	;draws the drop as a white rectangle, only if it is active
	DRAW_BULLET PROC NEAR

		CMP BULLET_ACTIVE,00h      ;if there is no drop, there is nothing to draw
		JE DRAW_BULLET_END

		MOV AX,BULLET_X
		MOV RECT_X,AX
		MOV AX,BULLET_Y
		MOV RECT_Y,AX
		MOV AX,BULLET_WIDTH
		MOV RECT_WIDTH,AX
		MOV AX,BULLET_HEIGHT
		MOV RECT_HEIGHT,AX
		MOV RECT_COLOR,03h         ;color 3 of palette 1 = white
		CALL DRAW_RECT

		DRAW_BULLET_END:
			RET

	DRAW_BULLET ENDP

	;paints the drop black at its current position (only if it is active), before it moves
	ERASE_BULLET PROC NEAR

		CMP BULLET_ACTIVE,00h      ;if there is no drop, there is nothing to erase
		JE ERASE_BULLET_END

		MOV AX,BULLET_X
		MOV RECT_X,AX
		MOV AX,BULLET_Y
		MOV RECT_Y,AX
		MOV AX,BULLET_WIDTH
		MOV RECT_WIDTH,AX
		MOV AX,BULLET_HEIGHT
		MOV RECT_HEIGHT,AX
		MOV RECT_COLOR,00h         ;color 0 = background color
		CALL DRAW_RECT

		ERASE_BULLET_END:
			RET

	ERASE_BULLET ENDP

	;puts a new spike just below the BURR chosen by ENEMIES_ATTACK (SHOOTER_X, SHOOTER_Y)
	FIRE_SPIKE PROC NEAR

		MOV AX,SHOOTER_X
		ADD AX,09h                 ;centered under the BURR: (24 - 6) / 2 = 9
		MOV SPIKE_X,AX

		MOV AX,SHOOTER_Y
		ADD AX,ENEMY_HEIGHT        ;the top of the spike touches the bottom of the BURR (SHOOTER_Y + 14)
		MOV SPIKE_Y,AX

		MOV SPIKE_ACTIVE,01h       ;the spike is now falling
		MOV SPIKE_TIMER,00h        ;the BURRS have to wait 32 frames again

		RET
	FIRE_SPIKE ENDP

	;moves the spike down like MOVE_BULLET moves the drop up, and turns it off above the grass
	MOVE_SPIKE PROC NEAR

		CMP SPIKE_ACTIVE,00h       ;is there a spike falling?
		JE EXIT_SPIKE_MOVEMENT     ;no -> there is nothing to move

		MOV AX,SPIKE_VELOCITY_Y
		ADD SPIKE_Y,AX             ;move the spike vertically (the velocity is positive, so it goes down)

		;the spike disappears before it touches the grass, so erasing it never paints the grass black
		MOV AX,SPIKE_BOTTOM_LIMIT
		CMP SPIKE_Y,AX             ;SPIKE_Y > SPIKE_BOTTOM_LIMIT (Y -> the spike left the playing area)
		JG DEACTIVATE_SPIKE

		RET

		DEACTIVATE_SPIKE:
			MOV SPIKE_ACTIVE,00h
			RET

		EXIT_SPIKE_MOVEMENT:
			RET

	MOVE_SPIKE ENDP

	;draws the spike as a white square, only if it is active
	DRAW_SPIKE PROC NEAR

		CMP SPIKE_ACTIVE,00h       ;if there is no spike, there is nothing to draw
		JE DRAW_SPIKE_END

		MOV AX,SPIKE_X
		MOV RECT_X,AX
		MOV AX,SPIKE_Y
		MOV RECT_Y,AX
		MOV AX,SPIKE_SIZE
		MOV RECT_WIDTH,AX
		MOV RECT_HEIGHT,AX         ;a square: the height is the same as the width
		MOV RECT_COLOR,03h         ;color 3 of palette 1 = white
		CALL DRAW_RECT

		DRAW_SPIKE_END:
			RET

	DRAW_SPIKE ENDP

	;paints the spike black at its current position (only if it is active), before it moves
	ERASE_SPIKE PROC NEAR

		CMP SPIKE_ACTIVE,00h       ;if there is no spike, there is nothing to erase
		JE ERASE_SPIKE_END

		MOV AX,SPIKE_X
		MOV RECT_X,AX
		MOV AX,SPIKE_Y
		MOV RECT_Y,AX
		MOV AX,SPIKE_SIZE
		MOV RECT_WIDTH,AX
		MOV RECT_HEIGHT,AX
		MOV RECT_COLOR,00h         ;color 0 = background color
		CALL DRAW_RECT

		ERASE_SPIKE_END:
			RET

	ERASE_SPIKE ENDP

	;checks the spike against Eimi with the rectangle test of ep14, and stops the game if they touch
	CHECK_SPIKE_SHIP_COLLISION PROC NEAR

		CMP SPIKE_ACTIVE,00h       ;is there a spike falling?
		JE EXIT_SPIKE_COLLISION    ;no -> Eimi can not be hit

		; maxx1 > minx2 && minx1 < maxx2 && maxy1 > miny2 && miny1 < maxy2
		; SPIKE_X + SPIKE_SIZE > SHIP_X && SPIKE_X < SHIP_X + SHIP_WIDTH
		; && SPIKE_Y + SPIKE_SIZE > SHIP_Y && SPIKE_Y < SHIP_Y + SHIP_HEIGHT
		;as soon as one of the four fails, there is no collision

		MOV AX,SPIKE_X
		ADD AX,SPIKE_SIZE
		CMP AX,SHIP_X
		JNG EXIT_SPIKE_COLLISION   ;the spike is all to the left of Eimi

		MOV AX,SHIP_X
		ADD AX,SHIP_WIDTH
		CMP SPIKE_X,AX
		JNL EXIT_SPIKE_COLLISION   ;the spike is all to the right of Eimi

		MOV AX,SPIKE_Y
		ADD AX,SPIKE_SIZE
		CMP AX,SHIP_Y
		JNG EXIT_SPIKE_COLLISION   ;the spike is all above Eimi

		MOV AX,SHIP_Y
		ADD AX,SHIP_HEIGHT
		CMP SPIKE_Y,AX
		JNL EXIT_SPIKE_COLLISION   ;the spike is all below Eimi

		;if it reaches this point, the spike is touching Eimi
		MOV GAME_ACTIVE,00h        ;stops the game (ep18)

		EXIT_SPIKE_COLLISION:
			RET

	CHECK_SPIKE_SHIP_COLLISION ENDP

	;moves the formation like MOVE_BALL (ep09) moves the ball in X, bouncing on the side borders
	MOVE_ENEMIES PROC NEAR

		MOV AX,FORMATION_VELOCITY_X
		ADD FORMATION_X,AX         ;move the formation horizontally

		MOV AX,WINDOW_BOUNDS
		CMP FORMATION_X,AX         ;FORMATION_X <= 0 + WINDOW_BOUNDS (Y -> touched the left border)
		JLE BOUNCE_FORMATION

		MOV AX,WINDOW_WIDTH
		SUB AX,WINDOW_BOUNDS
		SUB AX,FORMATION_WIDTH
		CMP FORMATION_X,AX         ;FORMATION_X >= WINDOW_WIDTH - WINDOW_BOUNDS - FORMATION_WIDTH (Y -> touched the right border)
		JGE BOUNCE_FORMATION

		RET

		;in both cases AX holds the border that was touched (8 on the left, 96 on the right)
		;we go down on every bounce so the BURRS get closer to the ship each time
		BOUNCE_FORMATION:
			MOV FORMATION_X,AX     ;put the formation exactly on the border
			NEG FORMATION_VELOCITY_X ;invert the direction: FORMATION_VELOCITY_X = - FORMATION_VELOCITY_X
			MOV AX,FORMATION_DROP
			ADD FORMATION_Y,AX     ;go down 6 lines
			RET

	MOVE_ENEMIES ENDP

	;checks the drop against each live BURR with the rectangle test of ep14
	;it walks through the table like DRAW_ENEMIES: SI is the index, ENEMY_X and ENEMY_Y the position
	CHECK_BULLET_ENEMY_COLLISION PROC NEAR

		;the loop below is long, so JE can not reach the end (A2053): we invert the condition and use JMP
		CMP BULLET_ACTIVE,00h      ;is there a drop in the air?
		JNE START_ENEMY_COLLISION  ;yes -> check the BURRS
		JMP EXIT_ENEMY_COLLISION   ;no -> nothing can be hit

		START_ENEMY_COLLISION:
		MOV SI,00h                 ;start with the first byte of the table (enemy 0)
		MOV AX,FORMATION_Y
		MOV ENEMY_Y,AX             ;the first row starts at the top of the formation
		MOV ENEMY_ROW,00h

		CHECK_COLLISION_ROW:
			MOV AX,FORMATION_X
			MOV ENEMY_X,AX         ;each row starts at the left side of the formation
			MOV ENEMY_COLUMN,00h

			CHECK_COLLISION_COLUMN:
				CMP ENEMY_ALIVE[SI],00h ;a destroyed BURR can not be hit
				JE NEXT_COLLISION_ENEMY

				; maxx1 > minx2 && minx1 < maxx2 && maxy1 > miny2 && miny1 < maxy2
				; BULLET_X + BULLET_WIDTH > ENEMY_X && BULLET_X < ENEMY_X + ENEMY_WIDTH
				; && BULLET_Y + BULLET_HEIGHT > ENEMY_Y && BULLET_Y < ENEMY_Y + ENEMY_HEIGHT
				;as soon as one of the four fails, there is no collision with this BURR

				MOV AX,BULLET_X
				ADD AX,BULLET_WIDTH
				CMP AX,ENEMY_X
				JNG NEXT_COLLISION_ENEMY ;the right side of the drop is not past the left side of the BURR

				MOV AX,ENEMY_X
				ADD AX,ENEMY_WIDTH
				CMP BULLET_X,AX
				JNL NEXT_COLLISION_ENEMY ;the left side of the drop is not before the right side of the BURR

				MOV AX,BULLET_Y
				ADD AX,BULLET_HEIGHT
				CMP AX,ENEMY_Y
				JNG NEXT_COLLISION_ENEMY ;the bottom of the drop is not below the top of the BURR

				MOV AX,ENEMY_Y
				ADD AX,ENEMY_HEIGHT
				CMP BULLET_Y,AX
				JNL NEXT_COLLISION_ENEMY ;the top of the drop is not above the bottom of the BURR

				;if it reaches this point, the drop is touching this BURR
				MOV ENEMY_ALIVE[SI],00h ;the BURR is destroyed, DRAW_ENEMIES will skip it
				MOV BULLET_ACTIVE,00h  ;the drop disappears, so one drop breaks only one BURR
				CALL ADD_SCORE         ;10 points for this BURR, 20 if the drop was charged
				MOV SHOT_CHARGED,00h   ;the drop is gone, the charge Eimi gained during its flight stays
				CALL ADD_FLOWER        ;a flower starts to fall from the place of this BURR

				;if it was the last one, the main loop plays the melody and starts the next wave
				DEC ENEMIES_LEFT       ;one BURR less in this wave

				;the break beep plays while the game goes on (for the last BURR the melody replaces it)
				MOV SOUND_DIVISOR,BURR_DIVISOR
				MOV SOUND_TIMER,BURR_FRAMES
				CALL SOUND_ON
				RET

				NEXT_COLLISION_ENEMY:
				INC SI                 ;go to the next byte of the table
				MOV AX,ENEMY_COLUMN_GAP
				ADD ENEMY_X,AX         ;the next BURR is 48 pixels to the right

				INC ENEMY_COLUMN
				MOV AX,ENEMY_COLUMN    ;ENEMY_COLUMN >= ENEMY_COLUMNS (Y -> next row, N -> next BURR of this row)
				CMP AX,ENEMY_COLUMNS
				JGE NEXT_COLLISION_ROW ;the start of the column loop is too far for JL (A2053), so we use JMP
				JMP CHECK_COLLISION_COLUMN

			NEXT_COLLISION_ROW:
			MOV AX,ENEMY_ROW_GAP
			ADD ENEMY_Y,AX             ;the next row is 32 lines lower

			INC ENEMY_ROW
			MOV AX,ENEMY_ROW           ;ENEMY_ROW >= ENEMY_ROWS (Y -> no BURR was hit, N -> check the next row)
			CMP AX,ENEMY_ROWS
			JGE EXIT_ENEMY_COLLISION   ;the start of the row loop is too far for JL (A2053), so we use JMP
			JMP CHECK_COLLISION_ROW

		EXIT_ENEMY_COLLISION:
			RET

	CHECK_BULLET_ENEMY_COLLISION ENDP

	;walks through the live BURRS like DRAW_ENEMIES and does two things with each one:
	;1. if its bottom reached the top line of Eimi, the game ends
	;2. it measures how far its center is from the center of Eimi in X and keeps the closest one
	;the idea comes from the AI of ep22: there the paddle compares its Y with the Y of the ball,
	;here each BURR compares its X with the X of Eimi, and the closest one fires the spike
	ENEMIES_ATTACK PROC NEAR

		;count one more frame of waiting, but stop at SPIKE_DELAY (the shot stays ready)
		MOV AX,SPIKE_TIMER
		CMP AX,SPIKE_DELAY         ;SPIKE_TIMER >= SPIKE_DELAY (Y -> the BURRS are ready to fire)
		JGE START_ENEMIES_ATTACK
		INC SPIKE_TIMER

		START_ENEMIES_ATTACK:
		MOV AX,SHIP_WIDTH
		SHR AX,1                   ;half of the width of Eimi (28 / 2 = 14)
		ADD AX,SHIP_X
		MOV SHIP_CENTER_X,AX       ;SHIP_CENTER_X = SHIP_X + 14

		;no distance on the screen can be bigger than its width, so the first live BURR always replaces it
		MOV AX,WINDOW_WIDTH
		MOV BEST_DISTANCE,AX

		MOV SI,00h                 ;start with the first byte of the table (enemy 0)
		MOV AX,FORMATION_Y
		MOV ENEMY_Y,AX             ;the first row starts at the top of the formation
		MOV ENEMY_ROW,00h

		ATTACK_ENEMIES_ROW:
			MOV AX,FORMATION_X
			MOV ENEMY_X,AX         ;each row starts at the left side of the formation
			MOV ENEMY_COLUMN,00h

			ATTACK_ENEMIES_COLUMN:
				CMP ENEMY_ALIVE[SI],00h ;a destroyed BURR can not fire nor reach Eimi
				JE NEXT_ATTACK_ENEMY

				MOV AX,ENEMY_Y
				ADD AX,ENEMY_HEIGHT
				CMP AX,SHIP_Y      ;ENEMY_Y + ENEMY_HEIGHT >= SHIP_Y (Y -> this BURR reached the line of Eimi)
				JL MEASURE_ENEMY_DISTANCE
				MOV GAME_ACTIVE,00h ;stops the game (ep18)

				MEASURE_ENEMY_DISTANCE:
				MOV AX,ENEMY_WIDTH
				SHR AX,1           ;half of the width of a BURR (24 / 2 = 12)
				ADD AX,ENEMY_X     ;AX = center of this BURR in X
				SUB AX,SHIP_CENTER_X ;AX = center of the BURR - center of Eimi (negative if the BURR is to the left)
				JNL COMPARE_ENEMY_DISTANCE ;zero or positive -> it is already the distance
				NEG AX             ;negative -> change the sign to get the distance

				;JL and not JLE: with a tie the BURR found first stays as the shooter
				COMPARE_ENEMY_DISTANCE:
				CMP AX,BEST_DISTANCE ;AX < BEST_DISTANCE (Y -> this BURR is the closest one so far)
				JNL NEXT_ATTACK_ENEMY
				MOV BEST_DISTANCE,AX
				MOV AX,ENEMY_X
				MOV SHOOTER_X,AX   ;remember where the closest BURR is
				MOV AX,ENEMY_Y
				MOV SHOOTER_Y,AX

				NEXT_ATTACK_ENEMY:
				INC SI             ;go to the next byte of the table
				MOV AX,ENEMY_COLUMN_GAP
				ADD ENEMY_X,AX     ;the next BURR is 48 pixels to the right

				INC ENEMY_COLUMN
				MOV AX,ENEMY_COLUMN ;ENEMY_COLUMN < ENEMY_COLUMNS (Y -> next BURR of this row, N -> next row)
				CMP AX,ENEMY_COLUMNS
				JL ATTACK_ENEMIES_COLUMN

			MOV AX,ENEMY_ROW_GAP
			ADD ENEMY_Y,AX         ;the next row is 32 lines lower

			INC ENEMY_ROW
			MOV AX,ENEMY_ROW       ;ENEMY_ROW < ENEMY_ROWS (Y -> check the next row, N -> all BURRS checked)
			CMP AX,ENEMY_ROWS
			JL ATTACK_ENEMIES_ROW

		;only one spike at a time, and only after the wait of 32 frames
		CMP SPIKE_ACTIVE,00h       ;is a spike still falling?
		JNE EXIT_ENEMIES_ATTACK    ;yes -> the next spike waits until it disappears

		MOV AX,SPIKE_TIMER
		CMP AX,SPIKE_DELAY         ;SPIKE_TIMER < SPIKE_DELAY (Y -> keep waiting)
		JL EXIT_ENEMIES_ATTACK

		CALL FIRE_SPIKE            ;the closest BURR fires

		EXIT_ENEMIES_ATTACK:
			RET

	ENEMIES_ATTACK ENDP

	;adds the points of one BURR, like INC PLAYER_ONE_POINTS (ep15), and updates the text (ep17)
	;a charged drop (SHOT_CHARGED = 1) gives 20 points instead of 10
	ADD_SCORE PROC NEAR

		MOV AX,POINTS_PER_BURR     ;10 points for a normal drop
		CMP SHOT_CHARGED,00h       ;was the drop charged?
		JE ADD_BURR_POINTS         ;no -> keep the 10 points
		MOV AX,POINTS_CHARGED_BURR ;yes -> 20 points

		ADD_BURR_POINTS:
		ADD SCORE,AX               ;SCORE = SCORE + 10 (or + 20)
		JNC SCORE_UPDATED          ;no carry -> the result fits in 16 bits

		;the carry flag is 1 when the sum passed 65535 and went back to a small number
		MOV SCORE,0FFFFh           ;so the score stays at its maximum (65535)

		SCORE_UPDATED:
			CALL UPDATE_SCORE_TEXT ;write the new digits into TEXT_SCORE_DIGITS
			MOV SCORE_CHANGED,01h  ;DRAW_UI will print the text on this frame

		RET
	ADD_SCORE ENDP

	;converts SCORE into five ASCII characters in TEXT_SCORE_DIGITS
	;ep17 only adds 30h because its points have one digit; here we get each digit with DIV first:
	;dividing by 10 leaves the last digit in the remainder, and the quotient keeps the other digits
	;example: 1230 / 10 = 123 remainder 0, 123 / 10 = 12 remainder 3, 12 / 10 = 1 remainder 2 ...
	;the digits come out from right to left, so we fill the text from the last position to the first
	UPDATE_SCORE_TEXT PROC NEAR

		MOV AX,SCORE               ;AX = the number to convert
		MOV BX,0Ah                 ;BX = 10, the divisor
		MOV SI,04h                 ;start with the last character of the text (position 4)

		CONVERT_SCORE_DIGIT:
			MOV DX,00h             ;DIV BX divides DX:AX by BX, so the high part DX must be 0
			DIV BX                 ;AX = quotient (the digits that are left), DX = remainder (this digit, 0 to 9)
			ADD DL,30h             ;number to ASCII: 0 + 30h = '0', 3 + 30h = '3'
			MOV TEXT_SCORE_DIGITS[SI],DL ;put the character in its place

			DEC SI                 ;go one character to the left
			CMP SI,00h             ;SI >= 0 (Y -> convert the next digit, N -> the five digits are done)
			JGE CONVERT_SCORE_DIGIT

		RET
	UPDATE_SCORE_TEXT ENDP

	;prints the score at row 0, column 1 with the cursor and string services of ep16
	;printing only when the score changed avoids rewriting the text on every frame
	DRAW_UI PROC NEAR

		CMP SCORE_CHANGED,00h      ;did the score change since the last time it was printed?
		JE EXIT_DRAW_UI            ;no -> the text on the screen is still correct

		MOV AH,02h                 ;set cursor position
		MOV BH,00h                 ;set page number
		MOV DH,00h                 ;set row (0, the lines 0-7 kept free for the score)
		MOV DL,01h                 ;set column
		INT 10h

		MOV AH,09h                 ;write string to standard output
		LEA DX,TEXT_SCORE          ;give DX a pointer to the string TEXT_SCORE
		INT 21h                    ;print the string until the '$'

		MOV SCORE_CHANGED,00h      ;the text on the screen is up to date

		EXIT_DRAW_UI:
			RET
	DRAW_UI ENDP

	;brings back the 10 BURRS at the start position, like RESET_BALL_POSITION (ep10) does with the ball
	;each wave moves 1 pixel per frame faster than the one before, up to FORMATION_MAX_SPEED
	START_NEW_WAVE PROC NEAR

		;put a 1 (alive) in every byte of ENEMY_ALIVE
		MOV SI,00h
		REVIVE_ENEMY:
			MOV ENEMY_ALIVE[SI],01h
			INC SI
			CMP SI,ENEMY_COUNT     ;SI < ENEMY_COUNT (Y -> revive the next BURR)
			JL REVIVE_ENEMY

		MOV AX,ENEMY_COUNT
		MOV ENEMIES_LEFT,AX        ;the new wave has 10 BURRS again

		;the spike of the old wave is removed and the new wave waits 32 frames before firing
		MOV SPIKE_ACTIVE,00h
		MOV SPIKE_TIMER,00h

		MOV AX,FORMATION_START_X
		MOV FORMATION_X,AX
		MOV AX,FORMATION_START_Y
		MOV FORMATION_Y,AX

		MOV AX,FORMATION_SPEED
		CMP AX,FORMATION_MAX_SPEED ;FORMATION_SPEED >= FORMATION_MAX_SPEED (Y -> keep the same speed)
		JGE SET_WAVE_VELOCITY
		INC FORMATION_SPEED        ;one pixel per frame faster

		;the velocity may be negative after the last bounce, the new wave always starts to the right
		SET_WAVE_VELOCITY:
			MOV AX,FORMATION_SPEED
			MOV FORMATION_VELOCITY_X,AX

		RET
	START_NEW_WAVE ENDP

	;paints each live BURR black at its current position, before the formation moves
	;it uses the same walk through the table as DRAW_ENEMIES, so that walk is not written twice
	ERASE_ENEMIES PROC NEAR

		MOV ENEMIES_ERASE_MODE,01h ;DRAW_ENEMIES will paint black rectangles instead of BURRS
		CALL DRAW_ENEMIES
		MOV ENEMIES_ERASE_MODE,00h ;the next call to DRAW_ENEMIES draws the BURRS again

		RET
	ERASE_ENEMIES ENDP

	;walks through ENEMY_ALIVE row by row and draws each BURR that is still alive
	;(or paints it black when ENEMIES_ERASE_MODE = 1, see ERASE_ENEMIES)
	;SI is the index of the table (0 to 9), ENEMY_COLUMN and ENEMY_ROW say where that BURR goes
	DRAW_ENEMIES PROC NEAR

		MOV SI,00h                 ;start with the first byte of the table (enemy 0)
		MOV AX,FORMATION_Y
		MOV ENEMY_Y,AX             ;the first row starts at the top of the formation
		MOV ENEMY_ROW,00h

		DRAW_ENEMIES_ROW:
			MOV AX,FORMATION_X
			MOV ENEMY_X,AX         ;each row starts at the left side of the formation
			MOV ENEMY_COLUMN,00h

			DRAW_ENEMIES_COLUMN:
				CMP ENEMY_ALIVE[SI],00h ;is this BURR destroyed?
				JE NEXT_ENEMY      ;yes -> do not draw it

				CMP ENEMIES_ERASE_MODE,01h ;are we erasing instead of drawing?
				JE ERASE_ONE_ENEMY ;yes -> paint it black
				CALL DRAW_ENEMY    ;no -> draw it at (ENEMY_X, ENEMY_Y)
				JMP NEXT_ENEMY

				;one black rectangle of the size of the BURR covers all its parts
				ERASE_ONE_ENEMY:
				MOV AX,ENEMY_X
				MOV RECT_X,AX
				MOV AX,ENEMY_Y
				MOV RECT_Y,AX
				MOV AX,ENEMY_WIDTH
				MOV RECT_WIDTH,AX
				MOV AX,ENEMY_HEIGHT
				MOV RECT_HEIGHT,AX
				MOV RECT_COLOR,00h ;color 0 = background color
				CALL DRAW_RECT

				NEXT_ENEMY:
				INC SI             ;go to the next byte of the table
				MOV AX,ENEMY_COLUMN_GAP
				ADD ENEMY_X,AX     ;the next BURR is 48 pixels to the right

				INC ENEMY_COLUMN
				MOV AX,ENEMY_COLUMN ;ENEMY_COLUMN < ENEMY_COLUMNS (Y -> next BURR of this row, N -> next row)
				CMP AX,ENEMY_COLUMNS
				JL DRAW_ENEMIES_COLUMN

			MOV AX,ENEMY_ROW_GAP
			ADD ENEMY_Y,AX         ;the next row is 32 lines lower

			INC ENEMY_ROW
			MOV AX,ENEMY_ROW       ;ENEMY_ROW < ENEMY_ROWS (Y -> draw the next row, N -> we exit this procedure)
			CMP AX,ENEMY_ROWS
			JL DRAW_ENEMIES_ROW

		RET
	DRAW_ENEMIES ENDP

	;draws one BURR (24x14) at (ENEMY_X, ENEMY_Y) with eight rectangles
	;the pink parts go first and the black eyes and mouth are drawn on top of them
	DRAW_ENEMY PROC NEAR

		;body (2, 2, 20, 10) in pink
		MOV AX,ENEMY_X
		ADD AX,02h
		MOV RECT_X,AX
		MOV AX,ENEMY_Y
		ADD AX,02h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,14h         ;20 pixels wide
		MOV RECT_HEIGHT,0Ah        ;10 pixels high
		MOV RECT_COLOR,02h         ;color 2 of bright palette 1 = light magenta (pink)
		CALL DRAW_RECT

		;top (6, 0, 12, 2) in pink
		MOV AX,ENEMY_X
		ADD AX,06h
		MOV RECT_X,AX
		MOV AX,ENEMY_Y
		MOV RECT_Y,AX              ;the top is on the first line of the BURR
		MOV RECT_WIDTH,0Ch
		MOV RECT_HEIGHT,02h
		MOV RECT_COLOR,02h
		CALL DRAW_RECT

		;cheeks (0, 5, 24, 4) in pink, the widest part of the BURR
		MOV AX,ENEMY_X
		MOV RECT_X,AX
		MOV AX,ENEMY_Y
		ADD AX,05h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,18h         ;24 pixels wide
		MOV RECT_HEIGHT,04h
		MOV RECT_COLOR,02h
		CALL DRAW_RECT

		;left spike (4, 12, 4, 2) in pink
		MOV AX,ENEMY_X
		ADD AX,04h
		MOV RECT_X,AX
		MOV AX,ENEMY_Y
		ADD AX,0Ch
		MOV RECT_Y,AX
		MOV RECT_WIDTH,04h
		MOV RECT_HEIGHT,02h
		MOV RECT_COLOR,02h
		CALL DRAW_RECT

		;right spike (16, 12, 4, 2) in pink
		MOV AX,ENEMY_X
		ADD AX,10h
		MOV RECT_X,AX
		MOV AX,ENEMY_Y
		ADD AX,0Ch
		MOV RECT_Y,AX
		MOV RECT_WIDTH,04h
		MOV RECT_HEIGHT,02h
		MOV RECT_COLOR,02h
		CALL DRAW_RECT

		;left eye (7, 4, 3, 3) in black
		MOV AX,ENEMY_X
		ADD AX,07h
		MOV RECT_X,AX
		MOV AX,ENEMY_Y
		ADD AX,04h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,03h
		MOV RECT_HEIGHT,03h
		MOV RECT_COLOR,00h         ;color 0 = background color
		CALL DRAW_RECT

		;right eye (14, 4, 3, 3) in black
		MOV AX,ENEMY_X
		ADD AX,0Eh
		MOV RECT_X,AX
		MOV AX,ENEMY_Y
		ADD AX,04h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,03h
		MOV RECT_HEIGHT,03h
		MOV RECT_COLOR,00h
		CALL DRAW_RECT

		;mouth (10, 9, 4, 1) in black
		MOV AX,ENEMY_X
		ADD AX,0Ah
		MOV RECT_X,AX
		MOV AX,ENEMY_Y
		ADD AX,09h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,04h
		MOV RECT_HEIGHT,01h
		MOV RECT_COLOR,00h
		CALL DRAW_RECT

		RET
	DRAW_ENEMY ENDP

	;draws the pink grass strip at the bottom of the screen, before the other figures
	DRAW_GRASS PROC NEAR

		MOV RECT_X,00h             ;the grass starts at the left border
		MOV AX,GRASS_Y
		MOV RECT_Y,AX
		MOV AX,GRASS_WIDTH
		MOV RECT_WIDTH,AX
		MOV AX,GRASS_HEIGHT
		MOV RECT_HEIGHT,AX
		MOV RECT_COLOR,02h         ;color 2 of bright palette 1 = light magenta (pink)
		CALL DRAW_RECT

		RET
	DRAW_GRASS ENDP

	;puts a new flower in the next free entry of the table, at the place of the BURR just broken
	;it uses ENEMY_X and ENEMY_Y, which CHECK_BULLET_ENEMY_COLLISION left at that BURR
	ADD_FLOWER PROC NEAR

		MOV AX,FLOWER_COUNT
		CMP AX,MAX_FLOWERS         ;FLOWER_COUNT >= MAX_FLOWERS (Y -> the table is full, no new flower)
		JGE EXIT_ADD_FLOWER

		;BX is used and not SI, because SI is the index of ENEMY_ALIVE in the collision loop
		MOV BX,AX
		SHL BX,1                   ;each entry is a DW (2 bytes), so entry number N starts at byte 2N

		MOV AX,ENEMY_X
		ADD AX,07h                 ;centered on the BURR: (24 - 10) / 2 = 7
		MOV FLOWER_X[BX],AX
		MOV AX,ENEMY_Y
		ADD AX,02h                 ;2 lines below the top of the BURR
		MOV FLOWER_Y[BX],AX

		INC FLOWER_COUNT           ;one more entry is used

		EXIT_ADD_FLOWER:
			RET
	ADD_FLOWER ENDP

	;moves every falling flower down, like MOVE_SPIKE moves the spike
	;SI is the byte where the entry starts (0, 2, 4 ...), so SI / 2 is the number of the flower
	MOVE_FLOWERS PROC NEAR

		MOV SI,00h                 ;start with the first entry of the table

		MOVE_FLOWERS_LOOP:
			MOV AX,SI
			SHR AX,1               ;AX = number of this flower
			CMP AX,FLOWER_COUNT    ;number >= FLOWER_COUNT (Y -> all the used entries were moved)
			JGE EXIT_MOVE_FLOWERS

			MOV AX,FLOWER_VELOCITY_Y
			ADD FLOWER_Y[SI],AX    ;the flower goes down 4 lines

			;a flower that passed line 187 is put back on it, and stays planted there
			;a planted flower also gets the 4 lines, but goes back to 187 at once, so it never moves
			MOV AX,FLOWER_PLANTED_Y
			CMP FLOWER_Y[SI],AX    ;FLOWER_Y <= FLOWER_PLANTED_Y (Y -> it is still above the grass)
			JLE NEXT_MOVE_FLOWER
			MOV FLOWER_Y[SI],AX    ;plant it exactly on line 187

			NEXT_MOVE_FLOWER:
			ADD SI,02h             ;go to the next entry (2 bytes further)
			JMP MOVE_FLOWERS_LOOP

		EXIT_MOVE_FLOWERS:
			RET
	MOVE_FLOWERS ENDP

	;paints the falling flowers black before they move, with the same walk as DRAW_FLOWERS (like ERASE_ENEMIES)
	ERASE_FLOWERS PROC NEAR

		MOV FLOWERS_ERASE_MODE,01h ;DRAW_FLOWERS will paint black squares instead of flowers
		CALL DRAW_FLOWERS
		MOV FLOWERS_ERASE_MODE,00h ;the next call to DRAW_FLOWERS draws the flowers again

		RET
	ERASE_FLOWERS ENDP

	;walks through the used entries of the table and draws each flower
	;(or paints the falling ones black when FLOWERS_ERASE_MODE = 1, see ERASE_FLOWERS)
	DRAW_FLOWERS PROC NEAR

		MOV SI,00h                 ;start with the first entry of the table

		DRAW_FLOWERS_LOOP:
			MOV AX,SI
			SHR AX,1               ;AX = number of this flower
			CMP AX,FLOWER_COUNT    ;number >= FLOWER_COUNT (Y -> all the used entries were drawn)
			JGE EXIT_DRAW_FLOWERS

			MOV AX,FLOWER_X[SI]
			MOV FLOWER_DRAW_X,AX
			MOV AX,FLOWER_Y[SI]
			MOV FLOWER_DRAW_Y,AX

			CMP FLOWERS_ERASE_MODE,01h ;are we erasing instead of drawing?
			JE ERASE_ONE_FLOWER    ;yes -> paint it black (if it is falling)
			CALL DRAW_FLOWER       ;no -> draw it at (FLOWER_DRAW_X, FLOWER_DRAW_Y)
			JMP NEXT_DRAW_FLOWER

			;a planted flower never moves, and its bottom petal is on the grass,
			;so it is not erased: a black square would paint a hole in the grass
			ERASE_ONE_FLOWER:
			MOV AX,FLOWER_PLANTED_Y
			CMP FLOWER_Y[SI],AX    ;is this flower planted?
			JE NEXT_DRAW_FLOWER    ;yes -> leave it
			MOV AX,FLOWER_DRAW_X
			MOV RECT_X,AX
			MOV AX,FLOWER_DRAW_Y
			MOV RECT_Y,AX
			MOV AX,FLOWER_SIZE
			MOV RECT_WIDTH,AX
			MOV RECT_HEIGHT,AX     ;a square: the height is the same as the width
			MOV RECT_COLOR,00h     ;color 0 = background color
			CALL DRAW_RECT

			NEXT_DRAW_FLOWER:
			ADD SI,02h             ;go to the next entry (2 bytes further)
			JMP DRAW_FLOWERS_LOOP

		EXIT_DRAW_FLOWERS:
			RET
	DRAW_FLOWERS ENDP

	;draws one flower (10x10) at (FLOWER_DRAW_X, FLOWER_DRAW_Y): four pink petals and a white center
	;the title and game over screens also use it, with their own positions
	DRAW_FLOWER PROC NEAR

		;top petal (3, 0, 4, 3) in pink
		MOV AX,FLOWER_DRAW_X
		ADD AX,03h
		MOV RECT_X,AX
		MOV AX,FLOWER_DRAW_Y
		MOV RECT_Y,AX
		MOV RECT_WIDTH,04h
		MOV RECT_HEIGHT,03h
		MOV RECT_COLOR,02h         ;color 2 of bright palette 1 = light magenta (pink)
		CALL DRAW_RECT

		;left petal (0, 3, 3, 4) in pink
		MOV AX,FLOWER_DRAW_X
		MOV RECT_X,AX
		MOV AX,FLOWER_DRAW_Y
		ADD AX,03h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,03h
		MOV RECT_HEIGHT,04h
		CALL DRAW_RECT

		;right petal (7, 3, 3, 4) in pink
		MOV AX,FLOWER_DRAW_X
		ADD AX,07h
		MOV RECT_X,AX
		MOV AX,FLOWER_DRAW_Y
		ADD AX,03h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,03h
		MOV RECT_HEIGHT,04h
		CALL DRAW_RECT

		;bottom petal (3, 7, 4, 3) in pink
		MOV AX,FLOWER_DRAW_X
		ADD AX,03h
		MOV RECT_X,AX
		MOV AX,FLOWER_DRAW_Y
		ADD AX,07h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,04h
		MOV RECT_HEIGHT,03h
		CALL DRAW_RECT

		;center (3, 3, 4, 4) in white
		MOV AX,FLOWER_DRAW_X
		ADD AX,03h
		MOV RECT_X,AX
		MOV AX,FLOWER_DRAW_Y
		ADD AX,03h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,04h
		MOV RECT_HEIGHT,04h
		MOV RECT_COLOR,03h         ;color 3 of palette 1 = white
		CALL DRAW_RECT

		RET
	DRAW_FLOWER ENDP

	;paints the whole ship black at its current position, before it moves
	ERASE_SHIP PROC NEAR

		MOV AX,SHIP_X
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		MOV RECT_Y,AX
		MOV AX,SHIP_WIDTH
		MOV RECT_WIDTH,AX
		MOV AX,SHIP_HEIGHT
		MOV RECT_HEIGHT,AX
		MOV RECT_COLOR,00h         ;color 0 = background color
		CALL DRAW_RECT

		RET
	ERASE_SHIP ENDP

	;draws Eimi the bee seen from the front (28x19) with eleven rectangles
	;each rectangle is placed relative to the top left corner (SHIP_X, SHIP_Y)
	;the white parts go first, then the black stripes and eyes and the pink cheeks on top of them
	DRAW_SHIP PROC NEAR

		;left wing (0, 2, 6, 7) in white
		MOV AX,SHIP_X
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		ADD AX,02h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,06h
		MOV RECT_HEIGHT,07h
		MOV RECT_COLOR,03h         ;color 3 of palette 1 = white
		CALL DRAW_RECT

		;right wing (22, 2, 6, 7) in white
		MOV AX,SHIP_X
		ADD AX,16h
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		ADD AX,02h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,06h
		MOV RECT_HEIGHT,07h
		MOV RECT_COLOR,03h
		CALL DRAW_RECT

		;body (7, 5, 14, 14) in white, it reaches the bottom line of the ship
		MOV AX,SHIP_X
		ADD AX,07h
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		ADD AX,05h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,0Eh         ;14 pixels wide
		MOV RECT_HEIGHT,0Eh        ;14 pixels high
		MOV RECT_COLOR,03h
		CALL DRAW_RECT

		;upper stripe (7, 12, 14, 2) in black
		MOV AX,SHIP_X
		ADD AX,07h
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		ADD AX,0Ch
		MOV RECT_Y,AX
		MOV RECT_WIDTH,0Eh
		MOV RECT_HEIGHT,02h
		MOV RECT_COLOR,00h         ;color 0 = background color
		CALL DRAW_RECT

		;lower stripe (7, 15, 14, 2) in black
		MOV AX,SHIP_X
		ADD AX,07h
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		ADD AX,0Fh
		MOV RECT_Y,AX
		MOV RECT_WIDTH,0Eh
		MOV RECT_HEIGHT,02h
		MOV RECT_COLOR,00h
		CALL DRAW_RECT

		;the game over screen draws Eimi with closed eyes: thin lines in place of the open eyes
		CMP SHIP_EYES_CLOSED,01h   ;are the eyes closed?
		JE DRAW_CLOSED_EYES

		;left eye (10, 7, 2, 3) in black
		MOV AX,SHIP_X
		ADD AX,0Ah
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		ADD AX,07h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,02h
		MOV RECT_HEIGHT,03h
		MOV RECT_COLOR,00h
		CALL DRAW_RECT

		;right eye (16, 7, 2, 3) in black
		MOV AX,SHIP_X
		ADD AX,10h
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		ADD AX,07h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,02h
		MOV RECT_HEIGHT,03h
		MOV RECT_COLOR,00h
		CALL DRAW_RECT
		JMP DRAW_SHIP_CHEEKS

		;closed left eye (10, 8, 2, 1) in black
		DRAW_CLOSED_EYES:
		MOV AX,SHIP_X
		ADD AX,0Ah
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		ADD AX,08h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,02h
		MOV RECT_HEIGHT,01h
		MOV RECT_COLOR,00h
		CALL DRAW_RECT

		;closed right eye (16, 8, 2, 1) in black
		MOV AX,SHIP_X
		ADD AX,10h
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		ADD AX,08h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,02h
		MOV RECT_HEIGHT,01h
		MOV RECT_COLOR,00h
		CALL DRAW_RECT

		;left cheek (8, 10, 2, 2) in pink
		DRAW_SHIP_CHEEKS:
		MOV AX,SHIP_X
		ADD AX,08h
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		ADD AX,0Ah
		MOV RECT_Y,AX
		MOV RECT_WIDTH,02h
		MOV RECT_HEIGHT,02h
		MOV RECT_COLOR,02h         ;color 2 of bright palette 1 = light magenta (pink)
		CALL DRAW_RECT

		;right cheek (18, 10, 2, 2) in pink
		MOV AX,SHIP_X
		ADD AX,12h
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		ADD AX,0Ah
		MOV RECT_Y,AX
		MOV RECT_WIDTH,02h
		MOV RECT_HEIGHT,02h
		MOV RECT_COLOR,02h
		CALL DRAW_RECT

		;the antennas are the nozzle of the watering ship: white while it fills, cyan when it is full
		;the ship is drawn on every frame, so the color changes on the same frame the charge is full
		MOV RECT_COLOR,03h         ;white
		CMP CHARGE_FRAMES,CHARGE_FULL ;CHARGE_FRAMES < CHARGE_FULL (Y -> keep them white)
		JL DRAW_ANTENNAS
		MOV RECT_COLOR,01h         ;color 1 of bright palette 1 = light cyan

		;left antenna (11, 0, 2, 5)
		DRAW_ANTENNAS:
		MOV AX,SHIP_X
		ADD AX,0Bh
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		MOV RECT_Y,AX              ;the antennas start on the top line of the ship
		MOV RECT_WIDTH,02h
		MOV RECT_HEIGHT,05h
		CALL DRAW_RECT

		;right antenna (15, 0, 2, 5), DRAW_RECT does not change RECT_COLOR so it has the same color
		MOV AX,SHIP_X
		ADD AX,0Fh
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		MOV RECT_Y,AX
		MOV RECT_WIDTH,02h
		MOV RECT_HEIGHT,05h
		CALL DRAW_RECT

		RET
	DRAW_SHIP ENDP

	;sets the cursor at (TEXT_ROW, TEXT_COLUMN) and prints the text at TEXT_POINTER (ep16)
	;the menus print eight texts, so the cursor and string services are written only here
	PRINT_TEXT PROC NEAR

		MOV AH,02h                 ;set cursor position
		MOV BH,00h                 ;set page number
		MOV DH,TEXT_ROW            ;set row
		MOV DL,TEXT_COLUMN         ;set column
		INT 10h

		MOV AH,09h                 ;write string to standard output
		MOV DX,TEXT_POINTER        ;give DX a pointer to the string
		INT 21h                    ;print the string until the '$'

		RET
	PRINT_TEXT ENDP

	;PRESS SPACE is seen on frames 0 to 23 of the title counter and hidden on frames 24 to 31
	;it changes only on frames 0 and 24, so the text is not printed again on every frame
	BLINK_START_TEXT PROC NEAR

		CMP TITLE_COUNTER,00h      ;is this the first frame of the counter?
		JE SHOW_START_TEXT

		MOV AX,TITLE_COUNTER
		CMP AX,START_TEXT_FRAMES   ;is this frame 24?
		JE HIDE_START_TEXT

		RET

		SHOW_START_TEXT:
			MOV TEXT_ROW,0Fh
			MOV TEXT_COLUMN,0Eh
			LEA AX,TEXT_MAIN_MENU_START
			MOV TEXT_POINTER,AX
			CALL PRINT_TEXT        ;PRESS SPACE at row 15, column 14
			RET

		;each text cell is 8x8 pixels: row 15 starts on line 120, column 14 on pixel 112,
		;and the 11 characters of PRESS SPACE are 88 pixels wide
		HIDE_START_TEXT:
			MOV RECT_X,70h         ;112
			MOV RECT_Y,78h         ;120
			MOV RECT_WIDTH,58h     ;88
			MOV RECT_HEIGHT,08h    ;8
			MOV RECT_COLOR,00h     ;color 0 = background color
			CALL DRAW_RECT
			RET

	BLINK_START_TEXT ENDP

	;Eimi floats on the title: her Y goes from 165 down to 172 and back up with the title counter
	;step = counter for frames 0 to 15, and step = 31 - counter for frames 16 to 31, so 0..15..0
	;Y = 165 + step / 2, so she moves 1 line every 2 frames
	FLOAT_TITLE_SHIP PROC NEAR

		MOV AX,TITLE_COUNTER
		CMP AX,10h                 ;TITLE_COUNTER < 16 (Y -> the step is the counter itself)
		JL SET_FLOAT_HEIGHT
		MOV AX,1Fh
		SUB AX,TITLE_COUNTER       ;step = 31 - counter

		SET_FLOAT_HEIGHT:
		SHR AX,1                   ;step / 2 (0 to 7), the remainder is lost
		ADD AX,TITLE_SHIP_Y        ;AX = the new Y of Eimi

		;she is erased and drawn again only when her Y changes (every 2 frames)
		CMP AX,SHIP_Y              ;is the new Y the same as the current one?
		JE EXIT_FLOAT_TITLE_SHIP   ;yes -> leave her as she is

		PUSH AX                    ;keep the new Y, ERASE_SHIP uses AX
		CALL ERASE_SHIP            ;paint her black at the old Y
		POP AX
		MOV SHIP_Y,AX
		CALL DRAW_SHIP             ;draw her at the new Y

		EXIT_FLOAT_TITLE_SHIP:
			RET
	FLOAT_TITLE_SHIP ENDP

	;draws in a row on the grass the flowers that were planted when Eimi lost
	;it walks through the table like DRAW_FLOWERS, but each planted flower goes to the next place
	;of the row (X = 20, 34, 48 ...) instead of the place where it fell
	DRAW_SAVED_FLOWERS PROC NEAR

		MOV AX,SAVED_FLOWERS_START_X
		MOV FLOWER_DRAW_X,AX       ;the first place of the row is column 20
		MOV AX,FLOWER_PLANTED_Y
		MOV FLOWER_DRAW_Y,AX       ;the whole row is on line 187
		MOV SI,00h                 ;start with the first entry of the table

		DRAW_SAVED_FLOWERS_LOOP:
			MOV AX,SI
			SHR AX,1               ;AX = number of this flower
			CMP AX,FLOWER_COUNT    ;number >= FLOWER_COUNT (Y -> the whole table was checked)
			JGE EXIT_DRAW_SAVED_FLOWERS

			;a flower that was still falling when Eimi lost is not in the row
			MOV AX,FLOWER_PLANTED_Y
			CMP FLOWER_Y[SI],AX    ;is this flower planted?
			JNE NEXT_SAVED_FLOWER  ;no -> skip it

			CALL DRAW_FLOWER
			MOV AX,SAVED_FLOWERS_GAP
			ADD FLOWER_DRAW_X,AX   ;the next planted flower goes 14 pixels to the right

			NEXT_SAVED_FLOWER:
			ADD SI,02h             ;go to the next entry (2 bytes further)
			JMP DRAW_SAVED_FLOWERS_LOOP

		EXIT_DRAW_SAVED_FLOWERS:
			RET
	DRAW_SAVED_FLOWERS ENDP

	;draws the title scene once and then runs its own frames until space or ESC (ep20)
	;the fixed parts (grass, flowers, BURRS, texts) are drawn only here, before the loop,
	;the loop only moves Eimi and makes PRESS SPACE blink
	DRAW_MAIN_MENU PROC NEAR

		CALL CLEAR_SCREEN          ;erase the screen by setting the video mode again

		;first the ground: the grass and the six flowers, all on line 187
		CALL DRAW_GRASS
		MOV AX,FLOWER_PLANTED_Y
		MOV FLOWER_DRAW_Y,AX
		MOV SI,00h                 ;byte of the first column in TITLE_FLOWERS_X

		DRAW_TITLE_FLOWER:
			MOV AX,TITLE_FLOWERS_X[SI]
			MOV FLOWER_DRAW_X,AX
			CALL DRAW_FLOWER

			ADD SI,02h             ;next column (each one is a DW, 2 bytes)
			MOV AX,SI
			SHR AX,1               ;AX = how many flowers are drawn
			CMP AX,TITLE_FLOWER_COUNT ;drawn < TITLE_FLOWER_COUNT (Y -> draw the next one)
			JL DRAW_TITLE_FLOWER

		;then the characters: the three BURRS with DRAW_ENEMY, which draws one BURR at (ENEMY_X, ENEMY_Y)
		MOV SI,00h

		DRAW_TITLE_BURR:
			MOV AX,TITLE_BURRS_X[SI]
			MOV ENEMY_X,AX
			MOV AX,TITLE_BURRS_Y[SI]
			MOV ENEMY_Y,AX
			CALL DRAW_ENEMY

			ADD SI,02h
			MOV AX,SI
			SHR AX,1               ;AX = how many BURRS are drawn
			CMP AX,TITLE_BURR_COUNT ;drawn < TITLE_BURR_COUNT (Y -> draw the next one)
			JL DRAW_TITLE_BURR

		;and Eimi in the center, at the top of her float (the charge is 0, so her antennas are white)
		MOV AX,SHIP_START_X
		MOV SHIP_X,AX
		MOV AX,TITLE_SHIP_Y
		MOV SHIP_Y,AX
		CALL DRAW_SHIP

		;last the texts (PRESS SPACE is printed by BLINK_START_TEXT on the first frame)
		MOV TEXT_ROW,02h
		MOV TEXT_COLUMN,0Ah
		LEA AX,TEXT_MAIN_MENU_TITLE
		MOV TEXT_POINTER,AX
		CALL PRINT_TEXT            ;EIMI'S PETAL PATROL

		MOV TEXT_ROW,05h
		MOV TEXT_COLUMN,07h
		LEA AX,TEXT_MAIN_MENU_STORY
		MOV TEXT_POINTER,AX
		CALL PRINT_TEXT            ;HELP EIMI SAVE THE MEADOW

		MOV TEXT_ROW,12h
		MOV TEXT_COLUMN,05h
		LEA AX,TEXT_MAIN_MENU_CONTROLS
		MOV TEXT_POINTER,AX
		CALL PRINT_TEXT            ;A/D MOVE  SPACE FIRE  ESC EXIT

		MOV TITLE_COUNTER,00h      ;the scene starts on frame 0

		;the frames of the title use the same time check as the main loop (ep07)
		MAIN_MENU_LOOP:
			MOV AH,2Ch             ;get the system time
			INT 21h                ;DL = 1/100 seconds
			CMP DL,TIME_AUX        ;is the current time equal to the previous one?
			JE MAIN_MENU_LOOP      ;yes -> check again
			MOV TIME_AUX,DL        ;a frame has passed

			CALL BLINK_START_TEXT  ;show or hide PRESS SPACE
			CALL FLOAT_TITLE_SHIP  ;move Eimi up or down

			;the keyboard is checked without waiting (like MOVE_SHIP, ep12), so the scene keeps moving
			MOV AH,01h             ;is there a key in the buffer?
			INT 16h
			JZ NEXT_TITLE_FRAME    ;ZF = 1 -> no key, go on with the next frame

			MOV AH,00h             ;read the key (AL = ASCII character)
			INT 16h
			CMP AL,20h             ;' '
			JE START_GAME
			CMP AL,1Bh             ;ESC
			JE EXIT_FROM_MAIN_MENU
			;any other key is ignored

			NEXT_TITLE_FRAME:
			INC TITLE_COUNTER
			MOV AX,TITLE_COUNTER
			CMP AX,TITLE_LOOP_FRAMES ;TITLE_COUNTER < 32 (Y -> next frame)
			JL MAIN_MENU_LOOP
			MOV TITLE_COUNTER,00h  ;after frame 31 the counter starts again from 0
			JMP MAIN_MENU_LOOP

		START_GAME:
			CALL RESET_GAME        ;new game, the scene changes to 1
			RET

		EXIT_FROM_MAIN_MENU:
			CALL CONCLUDE_EXIT_GAME

	DRAW_MAIN_MENU ENDP

	;draws the game over scene once with the final score and waits for a key (ep18, ep19)
	;nothing moves here, so the whole scene is drawn only once
	DRAW_GAME_OVER_MENU PROC NEAR

		CALL CLEAR_SCREEN          ;erase the screen by setting the video mode again

		;the grass and, on it, the row of flowers that Eimi planted in this game
		CALL DRAW_GRASS
		CALL DRAW_SAVED_FLOWERS

		;Eimi rests near the grass with closed eyes (the charge was set to 0, so the antennas are white)
		MOV AX,SHIP_START_X
		MOV SHIP_X,AX
		MOV AX,GAME_OVER_SHIP_Y
		MOV SHIP_Y,AX
		MOV SHIP_EYES_CLOSED,01h   ;DRAW_SHIP draws the closed eyes
		CALL DRAW_SHIP
		MOV SHIP_EYES_CLOSED,00h   ;the next game draws her with open eyes again

		MOV TEXT_ROW,04h
		MOV TEXT_COLUMN,0Ch
		LEA AX,TEXT_GAME_OVER_TITLE
		MOV TEXT_POINTER,AX
		CALL PRINT_TEXT            ;GAME OVER, EIMI

		MOV TEXT_ROW,07h
		MOV TEXT_COLUMN,0Bh
		LEA AX,TEXT_GAME_OVER_SCORE
		MOV TEXT_POINTER,AX
		CALL PRINT_TEXT            ;FINAL SCORE

		;the digits were written by UPDATE_SCORE_TEXT during the game, so they are the final score
		MOV TEXT_ROW,07h
		MOV TEXT_COLUMN,17h        ;column 23 = 11 + 12 characters of 'FINAL SCORE '
		LEA AX,TEXT_SCORE_DIGITS
		MOV TEXT_POINTER,AX
		CALL PRINT_TEXT            ;the five digits of the score

		MOV TEXT_ROW,0Dh
		MOV TEXT_COLUMN,07h
		LEA AX,TEXT_GAME_OVER_OPTIONS
		MOV TEXT_POINTER,AX
		CALL PRINT_TEXT            ;R RETRY  E MENU  ESC EXIT

		;ep19 returns with any key and draws the menu again, here we wait inside until a valid key
		GAME_OVER_WAIT_FOR_KEY:
			MOV AH,00h             ;wait for a key press (AL = ASCII character)
			INT 16h

			;if the key is either 'R' or 'r', restart the game
			CMP AL,'R'
			JE RESTART_GAME
			CMP AL,'r'
			JE RESTART_GAME

			;if the key is either 'E' or 'e', go back to the title screen
			CMP AL,'E'
			JE EXIT_TO_MAIN_MENU
			CMP AL,'e'
			JE EXIT_TO_MAIN_MENU

			CMP AL,1Bh             ;ESC
			JE EXIT_FROM_GAME_OVER
			JMP GAME_OVER_WAIT_FOR_KEY ;any other key is ignored

		RESTART_GAME:
			CALL RESET_GAME
			RET

		EXIT_TO_MAIN_MENU:
			MOV CURRENT_SCENE,00h  ;the main loop will show the title screen
			RET

		EXIT_FROM_GAME_OVER:
			CALL CONCLUDE_EXIT_GAME

	DRAW_GAME_OVER_MENU ENDP

	;puts everything as it was at the start of the first game, like RESET_BALL_POSITION (ep10)
	;and PLAYER_ONE_POINTS = 0 (ep19), then clears the screen and draws the grass once
	RESET_GAME PROC NEAR

		MOV AX,SHIP_START_X
		MOV SHIP_X,AX              ;Eimi goes back to the center
		MOV AX,SHIP_START_Y
		MOV SHIP_Y,AX              ;and back down, just above the grass

		MOV BULLET_ACTIVE,00h      ;no drop in the air
		MOV SHOT_CHARGED,00h
		MOV CHARGE_FRAMES,00h      ;the nozzle starts empty, with white antennas
		MOV FLOWER_COUNT,00h       ;the table of flowers is empty again (the waves keep it, a new game does not)

		;START_NEW_WAVE revives the BURRS, puts the formation at the start and removes the spike
		;but it also makes the wave faster, so after it we put the speed of the first wave back
		CALL START_NEW_WAVE
		MOV AX,FORMATION_START_SPEED
		MOV FORMATION_SPEED,AX
		MOV FORMATION_VELOCITY_X,AX ;positive, so the formation starts moving to the right

		MOV SCORE,00h
		CALL UPDATE_SCORE_TEXT     ;the digits go back to '00000'
		MOV SCORE_CHANGED,01h      ;DRAW_UI prints the score on the first frame

		MOV GAME_ACTIVE,01h        ;the game is running
		MOV CURRENT_SCENE,01h      ;the main loop runs the frames of the game

		CALL CLEAR_SCREEN          ;erase the menu texts
		CALL DRAW_GRASS            ;the grass never moves, so it is drawn only once per game

		RET
	RESET_GAME ENDP

	;not in the tutorial: plays SOUND_DIVISOR on the PC speaker
	;channel 2 of the PIT (the timer chip) makes a square wave of 1193180 / SOUND_DIVISOR Hz
	;and bits 0 and 1 of port 61h connect that wave to the speaker
	SOUND_ON PROC NEAR

		MOV AL,0B6h                ;10110110b: channel 2, low byte then high byte, mode 3 (square wave)
		OUT 43h,AL                 ;port 43h: the command register of the PIT

		MOV AX,SOUND_DIVISOR
		OUT 42h,AL                 ;port 42h: channel 2 of the PIT, first the low byte of the divisor
		MOV AL,AH
		OUT 42h,AL                 ;and then the high byte

		IN AL,61h                  ;read port 61h so the other bits keep their value
		OR AL,03h                  ;bit 0 = channel 2 runs, bit 1 = its wave goes to the speaker
		OUT 61h,AL

		RET
	SOUND_ON ENDP

	;turns off bits 0 and 1 of port 61h, so the speaker is silent
	SOUND_OFF PROC NEAR

		IN AL,61h
		AND AL,0FCh                ;11111100b: bits 0 and 1 to 0, the other bits stay the same
		OUT 61h,AL

		RET
	SOUND_OFF ENDP

	;called once per frame: the short beeps (drop and BURR) end without stopping the game
	UPDATE_SOUND PROC NEAR

		CMP SOUND_TIMER,00h        ;is a beep playing?
		JE EXIT_UPDATE_SOUND       ;no -> nothing to count

		DEC SOUND_TIMER            ;one frame less
		JNZ EXIT_UPDATE_SOUND      ;frames left -> the beep goes on
		CALL SOUND_OFF             ;the time of the beep is over

		EXIT_UPDATE_SOUND:
			RET
	UPDATE_SOUND ENDP

	;plays SOUND_DIVISOR during SOUND_TIMER frames with the game stopped (melody and loss)
	;it waits the frames with the same time check of the main loop (ep07)
	;the timer ends at 0, so a beep that was playing before does not go on after the note
	PLAY_NOTE PROC NEAR

		CALL SOUND_ON

		NOTE_WAIT_FRAME:
			MOV AH,2Ch             ;get the system time
			INT 21h                ;DL = 1/100 seconds
			CMP DL,TIME_AUX        ;is the current time equal to the previous one?
			JE NOTE_WAIT_FRAME     ;yes -> check again
			MOV TIME_AUX,DL        ;a frame has passed

			DEC SOUND_TIMER
			JNZ NOTE_WAIT_FRAME    ;frames left -> keep waiting

		CALL SOUND_OFF

		RET
	PLAY_NOTE ENDP

	;the four notes of the melody when a wave is cleared: G5, A5, E5 and a longer C6
	PLAY_WAVE_MELODY PROC NEAR

		MOV SOUND_DIVISOR,NOTE_G5_DIVISOR
		MOV SOUND_TIMER,SHORT_NOTE_FRAMES
		CALL PLAY_NOTE

		MOV SOUND_DIVISOR,NOTE_A5_DIVISOR
		MOV SOUND_TIMER,SHORT_NOTE_FRAMES
		CALL PLAY_NOTE

		MOV SOUND_DIVISOR,NOTE_E5_DIVISOR
		MOV SOUND_TIMER,SHORT_NOTE_FRAMES
		CALL PLAY_NOTE

		MOV SOUND_DIVISOR,NOTE_C6_DIVISOR
		MOV SOUND_TIMER,LONG_NOTE_FRAMES
		CALL PLAY_NOTE

		RET
	PLAY_WAVE_MELODY ENDP

CODE ENDS
END
