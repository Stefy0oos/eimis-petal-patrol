STACK SEGMENT PARA STACK
	DB 64 DUP (' ')                ;reserve 64 bytes for the stack
STACK ENDS

DATA SEGMENT PARA 'DATA'

	BACKGROUND_COLOR DB 00h        ;black (0) for the sky
	BRIGHT_PALETTE DB 10h          ;bit 4 of BL turns on the bright version of the palette
	PALETTE_NUMBER DB 01h          ;CGA palette 1: cyan, magenta, white

	TIME_AUX DB 0                  ;variable used when checking if the time has changed

	SHIP_X DW 92h                  ;X position (column) of Eimi's ship (146)
	SHIP_Y DW 0B0h                 ;Y position (line) of Eimi's ship (176)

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

		CALL CLEAR_SCREEN

		CHECK_TIME:

			MOV AH,2Ch             ;get the system time
			INT 21h                ;CH = hour CL = minute DH = second DL = 1/100 seconds

			CMP DL,TIME_AUX        ;is the current time equal to the previous one (TIME_AUX)?
			JE CHECK_TIME          ;if it is the same, check again
			;if it's different, then move and draw a new frame

			MOV TIME_AUX,DL        ;update time

			CALL CLEAR_SCREEN      ;erase the previous frame by setting the video mode again

			CALL MOVE_BULLET

			CALL DRAW_GRASS
			CALL DRAW_SHIP
			CALL DRAW_BULLET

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
	;for now, when there is no drop the ship fires a new one by itself (the space key comes in stage 3)
	MOVE_BULLET PROC NEAR

		CMP BULLET_ACTIVE,00h      ;is there a drop in the air?
		JE AUTO_FIRE               ;no -> fire a new one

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

		;the new drop starts moving on the next frame
		AUTO_FIRE:
			CALL FIRE_BULLET
			RET

	MOVE_BULLET ENDP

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
