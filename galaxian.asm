STACK SEGMENT PARA STACK
	DB 64 DUP (' ')                ;reserve 64 bytes for the stack
STACK ENDS

DATA SEGMENT PARA 'DATA'

DATA ENDS

CODE SEGMENT PARA 'CODE'

	MAIN PROC FAR

		;print the letter A on the screen
		MOV DL,'A'                 ;character to print
		MOV AH,06h                 ;DOS function 06h = direct console output
		INT 21h                    ;call DOS

		RET                        ;return to DOS
	MAIN ENDP
CODE ENDS
END
