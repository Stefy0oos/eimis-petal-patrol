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

	SHIP_X DW 92h                  ;X position (column) of Eimi's ship (146)
	SHIP_Y DW 0B0h                 ;Y position (line) of Eimi's ship (176)
	SHIP_WIDTH DW 1Ch              ;the ship is 28 pixels wide
	SHIP_VELOCITY DW 04h           ;each key press moves the ship 4 pixels

	BULLET_X DW 0                  ;X position (column) of Eimi's water drop
	BULLET_Y DW 0                  ;Y position (line) of Eimi's water drop
	BULLET_WIDTH DW 04h            ;the drop is 4 pixels wide
	BULLET_HEIGHT DW 0Eh           ;the drop is 14 pixels high
	BULLET_VELOCITY_Y DW -7        ;Y (vertical) velocity of the drop, negative because it goes up
	BULLET_ACTIVE DB 0             ;1 = the drop is in the air, 0 = there is no drop
	BULLET_TOP_LIMIT DW 08h        ;the drop disappears above this line (lines 0-7 are for the score)

	GRASS_Y DW 0C4h                ;Y position (line) of the pink grass strip (196)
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
	PUSH DS                         ;push to the stack the DS segment
	SUB AX,AX                       ;clean the AX register
	PUSH AX                         ;push AX to the stack
	MOV AX,DATA                     ;save on the AX register the contents of the DATA segment
	MOV DS,AX                       ;save on the DS segment the contents of AX
	POP AX                          ;release the top item from the stack to the AX register
	POP AX                          ;release the top item from the stack to the AX register

		CALL CLEAR_SCREEN          ;set initial video mode configurations

		CHECK_TIME:                ;time checking loop

			MOV AH,2Ch             ;get the system time
			INT 21h                ;CH = hour CL = minute DH = second DL = 1/100 seconds

			CMP DL,TIME_AUX        ;is the current time equal to the previous one (TIME_AUX)?
			JE CHECK_TIME          ;if it is the same, check again
			;if it reaches this point, it's because the time has passed

			MOV TIME_AUX,DL        ;update time

			CALL CLEAR_SCREEN      ;erase the previous frame by setting the video mode again

			;the drop moves before the keys are read, so a new drop starts moving on the next frame
			CALL MOVE_BULLET       ;move the drop up (if there is one)
			CALL MOVE_SHIP         ;move the ship, fire or exit (check for pressing of keys)

			CALL DRAW_GRASS        ;draw the grass strip first, behind everything
			CALL DRAW_SHIP         ;draw the ship with the updated position
			CALL DRAW_BULLET       ;draw the drop (if there is one)

			JMP CHECK_TIME         ;after everything checks time again

		RET
	MAIN ENDP

	;sets CGA mode 04h (this also erases the screen), the background color and the bright palette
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

			INC CX                 ;CX = CX + 1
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

	;puts a new drop just above the nozzle of the ship and marks it as active
	FIRE_BULLET PROC NEAR

		MOV AX,SHIP_X
		ADD AX,0Ch                 ;the nozzle starts 12 columns to the right of SHIP_X
		MOV BULLET_X,AX

		MOV AX,SHIP_Y
		SUB AX,BULLET_HEIGHT       ;the bottom of the drop touches the top of the nozzle
		MOV BULLET_Y,AX

		MOV BULLET_ACTIVE,01h      ;the drop is now in the air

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
			RET

		EXIT_BULLET_MOVEMENT:
			RET

	MOVE_BULLET ENDP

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

	;draws Eimi's watering ship (28x16) with four rectangles
	;each rectangle is placed relative to the top left corner (SHIP_X, SHIP_Y)
	DRAW_SHIP PROC NEAR

		;base (0, 10, 28, 6) in white
		MOV AX,SHIP_X
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		ADD AX,0Ah                 ;the base starts 10 lines below the top
		MOV RECT_Y,AX
		MOV RECT_WIDTH,1Ch         ;28 pixels wide
		MOV RECT_HEIGHT,06h        ;6 pixels high
		MOV RECT_COLOR,03h         ;color 3 of palette 1 = white
		CALL DRAW_RECT

		;cockpit (8, 4, 12, 6) in white
		MOV AX,SHIP_X
		ADD AX,08h
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		ADD AX,04h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,0Ch
		MOV RECT_HEIGHT,06h
		MOV RECT_COLOR,03h
		CALL DRAW_RECT

		;Eimi's face mark (10, 6, 8, 2) in color 0, so the background shows through the cockpit
		MOV AX,SHIP_X
		ADD AX,0Ah
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		ADD AX,06h
		MOV RECT_Y,AX
		MOV RECT_WIDTH,08h
		MOV RECT_HEIGHT,02h
		MOV RECT_COLOR,00h         ;color 0 = background color
		CALL DRAW_RECT

		;nozzle (12, 0, 4, 4) in white (it will turn cyan when the shot is charged)
		MOV AX,SHIP_X
		ADD AX,0Ch
		MOV RECT_X,AX
		MOV AX,SHIP_Y
		MOV RECT_Y,AX              ;the nozzle is on the top line of the ship
		MOV RECT_WIDTH,04h
		MOV RECT_HEIGHT,04h
		MOV RECT_COLOR,03h
		CALL DRAW_RECT

		RET
	DRAW_SHIP ENDP

CODE ENDS
END
