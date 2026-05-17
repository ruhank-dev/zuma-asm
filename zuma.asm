include Irvine32.inc
include macros.inc

.data

;;;Menus;;;;;;;;
pnametxt BYTE "Enter name: ", 0
pname BYTE 30 DUP(0)  , 0        ; Space for player's name
                   ; Player's score
menuChoice DWORD ?               ; Menu choice from user
mmText BYTE "Main Menu: (1. New Game 2. Exit) Enter choice: ", 0
levelText BYTE "Choose a Level (1 to 3): ", 0
pmText BYTE "Pause Menu: (1. Resume 2. Exit )Enter choice: ", 0
LevelLabel db "Level: ",0
ScoreLabel db "Score: ",0
bytesWritten DWORD ?
newline db 0Ah, 0          ; Carriage return and line feed
filename db "playerscores.txt", 0
buffer db 10, 0                       ; Buffer for storing integer as string
readfile1 db 255 dup(?)               ; Buffer to read the existing file contents
dataread db 255 dup(?)                ; Buffer for user input
datareadbytes db ?                  ; Buffer for data conversion
fileHandle DWORD ?  
bytesread db ?
;;;lvl 1;;;;;

lvl1pathX BYTE 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60
lvl1pathY BYTE 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6
ballColors BYTE 2,2, 2, 2, 2, 2  ; Colors of balls (adjust these if necessary)
ballCount db 5               ; Number of balls
currentposx byte 40, 41, 42, 43, 44
currentposy byte 6, 6, 6, 6, 6
prevposx byte 40
prevposy byte 6
pathindex byte 4
endposx byte 60
endposy byte 6   
;;;;lvl 2;;;;;;
lvl2pathX BYTE 40, 40, 40, 40, 40, 40, 40, 40, 40, 40, 40, 40, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49
lvl2pathY BYTE 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18, 18 
ballColors2 BYTE 3, 3, 3, 2, 2
ballCount2 db 5              ; Number of balls
currentposx2 BYTE 40, 40, 40, 40, 40  ; Starting positions for balls
currentposy2 BYTE 6, 7, 8, 9, 10
prevposx2 BYTE 40
prevposy2 BYTE 6
pathindex2 BYTE 4
endposx2 BYTE 49
endposy2 BYTE 18
; Define a status array
status byte 1,1,2,1,1  ; 100 balls, initially no balls
;;;lvl 3
lvl3pathX BYTE 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42
lvl3pathY BYTE 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 18, 17, 16, 15, 14, 13, 12
ballColors3 BYTE 3, 3, 3, 2, 2
ballCount3 db 5              ; Number of balls
currentposx3 byte 40, 41, 42, 43, 44
currentposy3 byte 6, 6, 6, 6, 6
prevposx3 byte 40
prevposy3 byte 6
pathindex3 byte 4
endposx3 byte 42
endposy3 byte 12
; Define a status array
status3 byte 1,1,2,1,1  ; 100 balls, initially no balls














;***************************************************************************************************************************************************
    ; Level layout

    walls BYTE " _____________________________________________________________________________ ", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                    ---                                      |", 0
          BYTE "|                                   |   |                                     |", 0
          BYTE "|                                   |   |                                     |", 0
          BYTE "|                                   |   |                                     |", 0
          BYTE "|                                    ---                                      |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|                                                                             |", 0
          BYTE "|_____________________________________________________________________________|", 0


    ; Player sprite
    player_right BYTE "   ", 0
                 BYTE " O-", 0
                 BYTE "   ", 0

    player_left BYTE "   ", 0
                BYTE "-O ", 0
                BYTE "   ", 0

    player_up BYTE " | ", 0
              BYTE " O ", 0
              BYTE "   ", 0

    player_down BYTE "   ", 0
                BYTE " O ", 0
                BYTE " | ", 0

    player_upright BYTE "  /", 0
                   BYTE " O ", 0
                   BYTE "   ", 0

    player_upleft BYTE "\  ", 0
                  BYTE " O ", 0
                  BYTE "   ", 0

    player_downright BYTE "   ", 0
                     BYTE " O ", 0
                     BYTE "  \", 0

    player_downleft BYTE "   ", 0
                    BYTE " O ", 0
                    BYTE "/  ", 0

    ; Player's starting position (center)
    xPos db 56      ; Column (X)
    yPos db 15      ; Row (Y)

    xDir db 0
    yDir db 0

    ; Default character (initial direction)
    inputChar db 0
    direction db "d"

    ; Colors for the emitter and player
    color_red db 4       ; Red
    color_green db 2     ; Green
    color_yellow db 14   ; Yellow (for fire symbol)

    current_color db 4   ; Default player color (red)

    emitter_color1 db 2  ; Green
    emitter_color2 db 4  ; Red

    fire_color db 14     ; Fire symbol color (Yellow)

    ; Emitter properties
    emitter_symbol db "#"
    emitter_row db 0    ; Two rows above player (fixed row for emitter)
    emitter_col db 1    ; Starting column of the emitter

    ; Fire symbol properties (fired from player)
    fire_symbol db "*", 0
    fire_row db 0        ; Fire will be fired from the player's position
    fire_col db 0        ; Initial fire column will be set in the update logic

    ; Interface variables
    score db 0          ; Player's score
    lives db 3          ; Player's lives
    levelInfo db 1
    
    ; Counter variables for loops
    counter1 db 0
    counter2 db 0
;**********************************************************************************************************************************************
.code




















;***********************************************************************************************************************************************
FireBall PROC
    ; Fire a projectile from the player's current face direction
    
    mov dl, xPos      ; Fire column starts at the player's X position
    mov dh, yPos      ; Fire row starts at the player's Y position

    mov fire_col, dl  ; Save the fire column position
    mov fire_row, dh  ; Save the fire row position

    mov al, direction
    cmp al, "w"
    je fire_up

    cmp al, "x"
    je fire_down

    cmp al, "a"
    je fire_left

    cmp al, "d"
    je fire_right

    cmp al, "q"
    je fire_upleft

    cmp al, "e"
    je fire_upright

    cmp al, "z"
    je fire_downleft

    cmp al, "c"
    je fire_downright

    jmp end_fire

fire_up:
    mov fire_row, 14         ; Move fire position upwards
    mov fire_col, 57         ; Center fire position
    mov xDir, 0
    mov yDir, -1
    jmp fire_loop

fire_down:
    mov fire_row, 18         ; Move fire position downwards
    mov fire_col, 57         ; Center fire position
    mov xDir, 0
    mov yDir, 1
    jmp fire_loop

fire_left:
    mov fire_col, 55         ; Move fire position leftwards
    mov fire_row, 16         ; Center fire position
    mov xDir, -1
    mov yDir, 0
    jmp fire_loop

fire_right:
    mov fire_col, 59         ; Move fire position rightwards
    mov fire_row, 16         ; Center fire position
    mov xDir, 1
    mov yDir, 0
    jmp fire_loop

fire_upleft:
    mov fire_row, 14         ; Move fire position upwards
    mov fire_col, 55         ; Move fire position leftwards
    mov xDir, -1
    mov yDir, -1
    jmp fire_loop

fire_upright:
    mov fire_row, 14         ; Move fire position upwards
    mov fire_col, 59         ; Move fire position rightwards
    mov xDir, 1
    mov yDir, -1
    jmp fire_loop

fire_downleft:
    mov fire_row, 18         ; Move fire position downwards
    mov fire_col, 55         ; Move fire position leftwards
    mov xDir, -1
    mov yDir, 1
    jmp fire_loop

fire_downright:
    mov fire_row, 18         ; Move fire position downwards
    mov fire_col, 59         ; Move fire position rightwards
    mov xDir, 1
    mov yDir, 1
    jmp fire_loop

fire_loop:
    ; Initialise fire position
    mov dl, fire_col
    mov dh, fire_row
    call GoToXY

    ; Loop to move the fireball in the current direction
    L1:
       
        ; Ensure fire stays within the bounds of the emitter wall
        cmp dl, 20            ; Left wall boundary
        jle end_fire

        cmp dl, 96            ; Right wall boundary
        jge end_fire

        cmp dh, 5             ; Upper wall boundary
        jle end_fire

        cmp dh, 27            ; Lower wall boundary
        jge end_fire

        ; Print the fire symbol at the current position

        movzx eax, fire_color    ; Set fire color
        call SetTextColor

        add dl, xDir
        add dh, yDir
        call LvlCheck
        call Gotoxy

        mWrite "*"

        ; Continue moving fire in the current direction (recursive)
        mov eax, 50
        call Delay

        ; erase the fire before redrawing it
        call GoToXY
        mWrite " "
        
        jmp L1

    end_fire:
        mov dx, 0
        call GoToXY

    ret
FireBall ENDP

DrawWall PROC
	call clrscr

    mov dl,19
	mov dh,2
	call Gotoxy
	mWrite <"Score: ">
	mov eax, Blue + (black * 16)
	call SetTextColor
	movzx eax, score
	call WriteDec

    mov eax, White + (black * 16)
	call SetTextColor

	mov dl,90
	mov dh,2
	call Gotoxy
	mWrite <"Lives: ">
	mov eax, Red + (black * 16)
	call SetTextColor
	mov al, lives
	call WriteDec

	mov eax, white + (black * 16)
	call SetTextColor

	mov dl,55
	mov dh,2
	call Gotoxy

	mWrite "LEVEL " 
	mov al, levelInfo
	call WriteDec

	mov eax, gray + (black*16)
	call SetTextColor

	mov dl, 19
	mov dh, 4
	call Gotoxy

	mov esi, offset walls

	mov counter1, 50
	mov counter2, 80
	movzx ecx, counter1
	printcolumn:
		mov counter1, cl
		movzx ecx, counter2
		printrow:
			mov eax, [esi]
			call WriteChar
            
			inc esi
		loop printrow
		
        dec counter1
		movzx ecx, counter1

		mov dl, 19
		inc dh
		call Gotoxy
	loop printcolumn

	ret
DrawWall ENDP

PrintPlayer PROC
    ;mov eax, brown + (black * 16)
    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
   ;call ChangeEmitterColor1
   call LvlCheck3
    movzx eax,current_color
    call SetTextColor

    mov al, direction
    cmp al, "w"
    je print_up

    cmp al, "x"
    je print_down

    cmp al, "a"
    je print_left

    cmp al, "d"
    je print_right

    cmp al, "q"
    je print_upleft

    cmp al, "e"
    je print_upright

    cmp al, "z"
    je print_downleft

    cmp al, "c"
    je print_downright

    ret

    print_up:
        mov esi, offset player_up
        jmp print

    print_down:
        mov esi, offset player_down
        jmp print

    print_left:
        mov esi, offset player_left
        jmp print

    print_right:
        mov esi, offset player_right
        jmp print

    print_upleft:
        mov esi, offset player_upleft
        jmp print

    print_upright:
        mov esi, offset player_upright
        jmp print

    print_downleft:
        mov esi, offset player_downleft
        jmp print

    print_downright:
        mov esi, offset player_downright
        jmp print

    print:
    mov dl, xPos
    mov dh, yPos
    call GoToXY

    mov counter1, 3
	mov counter2, 4
	movzx ecx, counter1
	printcolumn:
		mov counter1, cl
		movzx ecx, counter2
		printrow:
			mov eax, [esi]
			call WriteChar
            
			inc esi
		loop printrow

		movzx ecx, counter1

		mov dl, xPos
		inc dh
		call Gotoxy
	loop printcolumn
    
ret
PrintPlayer ENDP
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
checklvl PROC
    pusha
    xor eax,eax
    mov al, levelInfo       ; Check current level info
    cmp al, 2                 ; If level 1
    jne lvl1check              ; If not level 1, check for level 2
    call lvl2                  ; Call lvl1 procedure if level 1
    jmp end_checklvl

lvl1check:

    cmp al, 1
    jne end_checklvl
    call lvl1                  ; Call lvl2 procedure if not level 1

end_checklvl:
    popa
    ret
checklvl ENDP

;;;;;;;;;;;;;;;;;;;;;;
MovePlayer PROC
    mov dx, 0
    call GoToXY
    checkInput:
    call LvlCheck2
    ; Check for key press
    kk:
    mov eax, 0
    call ReadKey
    mov inputChar, al

    cmp inputChar, VK_SPACE
    je shoot

    cmp inputChar, VK_ESCAPE
    je paused

    cmp inputChar, "w"
    je move

    cmp inputChar, "a"
    je move

    cmp inputChar, "x"
    je move

    cmp inputChar, "d"
    je move

    cmp inputChar, "q"
    je move

    cmp inputChar, "e"
    je move

    cmp inputChar, "z"
    je move

    cmp inputChar, "c"
    je move

    cmp inputChar, "p"
    je paused

    ; if character is invalid, check for a new keypress
    jmp checkInput

    move:
        mov al, inputChar
        mov direction, al
        jmp chosen

    paused:
     call pm
        
    shoot:
        call FireBall

    chosen:
        call PrintPlayer
        call MovePlayer

    ret
MovePlayer ENDP

;@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
CheckEnd PROC
    pusha
    movzx ecx, ballCount
    lea esi, currentposx
    lea edi, currentposy

check_end_loop:
    cmp ecx, 0
    je all_balls_checked

    mov al, [esi]
    cmp al, endposx
    jne next_ball

    mov al, [edi]
    cmp al, endposy
    jne next_ball

    call ResetLevel
    popa
    ret

next_ball:
    inc esi
    inc edi
    loop check_end_loop

all_balls_checked:
    popa
    ret
CheckEnd ENDP

showend PROC
    pusha
    mov eax,yellow
    call SetTextColor
    mov dl,endposx
    mov dh,endposy
    call Gotoxy
    mov al,"F"
    call WriteChar
    popa
    ret
showend ENDP

ChangeEmitterColor1 PROC
    mov current_color, 2    ; Green
    mov fire_color,2
    ret
ChangeEmitterColor1 ENDP

CheckEmitterBallColor PROC
    push esi
    push ebx
    ; Compares emitter color with each ball's color
    movzx eax, emitter_color1  ; Load emitter color
    mov esi, offset ballColors ; Start of ball colors
    movzx ebx, byte ptr [esi + ecx]  ; Load current ball color
    cmp eax, ebx               ; Compare emitter and ball colors
    je settrue
    pop ebx
    pop esi
    mov eax,0;
    ret                   
  settrue:
    pop ebx
    pop esi
    mov eax,1
    ret
CheckEmitterBallColor ENDP
comment @
Checkcollision PROC
    pusha                          ; Save all registers
    mov esi, offset currentposx    ; Load the start of the current X-coordinates of the balls
    mov edi, offset currentposy    ; Load the start of the current Y-coordinates of the balls
    movzx ecx, ballCount           ; Get the number of balls
    mov al, fire_col               ; Current fireball's X position
    mov bl, fire_row               ; Current fireball's Y position

check_loop:
    cmp ecx, 0                     ; Check if all balls have been processed
    je no_collision                ; If no balls left, exit

    ; Compare fireball's position with the ball's position
    cmp al, [esi]                  ; Compare fireball's X position with the ball's X position
    jne next_ball                  ; If no match, check next ball
    cmp bl, [edi]                  ; Compare fireball's Y position with the ball's Y position
    jne next_ball                  ; If no match, check next ball

    ; If positions match, check if colors match
    push ecx                       ; Save the loop counter
    push esi                       ; Save current X position
    call CheckEmitterBallColor     ; Compare the emitter color with the ball's color
    cmp eax, 1                     ; If the colors match
    jne collision_handled                  ; If they don't match, check the next ball

    ; If colors match, handle the collision
   ; mov byte ptr [esi], 0          ; "Remove" the ball by setting its X coordinate to 0
   ; mov byte ptr [edi], 0          ; "Remove" the ball by setting its Y coordinate to 0
    call clrscr                    ; Clear screen (you can add additional screen-clearing code here)
    
    ; Transition to Level 2 after collision
    mov levelInfo, 2               ; Set level to 2 immediately after collision
   ; call checklvl; Call lvlcheck to initialize Level 2

    ; Exit after handling the collision
    jmp collision_handled

next_ball:
    add esi, 1                     ; Move to the next ball's X coordinate
    add edi, 1                     ; Move to the next ball's Y coordinate
    loop check_loop                ; Repeat for remaining balls
    jmp collision_handled

no_collision:
    ; No collision detected, restore registers and return
    popa
    ret

collision_handled:
    popa                           ; Restore registers
    ret
Checkcollision ENDP
@
Checkcollision PROC 
    pusha                           ; Save all registers
    mov esi, offset currentposx     ; Start of ball X-coordinates
    mov edi, offset currentposy     ; Start of ball Y-coordinates
    movzx ecx, ballCount            ; Number of balls to check
  

check_loop:
    cmp ecx, 0                      ; Are there no more balls left to check?
    je no_collision                 ; If no, exit the loop

    ; Check if fireball matches the current ball's position
    cmp dl, [esi]                   ; Compare fireball X with ball X
    jne next_ball                   ; If no match, check the next ball
    cmp dh, [edi]                   ; Compare fireball Y with ball Y
    jne next_ball                   ; If no match, check the next ball

    ; Collision detected: Show the winning screen
    ; call filestuff
    call EndingScreenwin            ; Transition to the win screen
    jmp collision_handled           ; Skip remaining logic

next_ball:
    add esi, 1                      ; Move to the next ball's X-coordinate
    add edi, 1                      ; Move to the next ball's Y-coordinate
    loop check_loop                 ; Decrement ecx and repeat

no_collision:
    ; No collision detected, return to caller
    mov eax, 0                      ; Return value 0 indicates no collision

collision_handled:
   call UpdateScore
    popa                            ; Restore all registers
    ret                             ; Return to caller
Checkcollision ENDP

ResetLevel PROC
    dec lives                    ; Decrement player lives
    cmp lives, 0
    jne restart_level

    ; If lives reach 0, show the ending screen
     ;call filestuff
    call EndingScreen
    ret

restart_level:
    call ResetCurrentPositions 
    call clrscr
    call InitialiseScreen
    mov levelInfo, 1
   
    ret
ResetLevel ENDP

; Procedure to display the ending screen
EndingScreen PROC
    call clrscr
    mov eax, red + (black * 16)
    call SetTextColor

    mov dl, 35
    mov dh, 12
    call GoToXY
    mWrite "YOU LOST!"

    ; Wait for keypress
    call EndingScreen
    mov eax, 0
    call ReadKey
    ret
EndingScreen ENDP

EndingScreenwin PROC
    call clrscr
    mov eax, green + (black * 16)
    call SetTextColor

    mov dl, 35
    mov dh, 12
    call GoToXY
    mWrite "YOU WON!"

    ; Wait for keypress
    call EndingScreenwin
    mov eax, 0
    call ReadKey
    ret
EndingScreenwin ENDP

ResetCurrentPositions PROC
    pusha                       ; Save registers
    
    ; Reset the current ball positions to their initial values
    mov ecx, 5                  ; We need to copy 5 values
    lea esi, lvl1pathX          ; Source: Start of lvl1pathX
    lea edi, currentposx        ; Destination: currentposx

copy_x_loop:
    mov al, [esi]               ; Load byte from lvl1pathX
    mov [edi], al               ; Store into currentposx
    inc esi                     ; Move to the next source byte
    inc edi                     ; Move to the next destination byte
    loop copy_x_loop            ; Repeat until ecx = 0

    mov ecx, 5                  ; Reset loop counter
    lea esi, lvl1pathY          ; Source: Start of lvl1pathY
    lea edi, currentposy        ; Destination: currentposy

copy_y_loop:
    mov al, [esi]               ; Load byte from lvl1pathY
    mov [edi], al               ; Store into currentposy
    inc esi                     ; Move to the next source byte
    inc edi                     ; Move to the next destination byte
    loop copy_y_loop            ; Repeat until ecx = 0

    ; Reset the previous positions and path index to the starting values
    mov prevposx, 40            ; Set prevposx to 40 (initial value)
    mov prevposy, 6             ; Set prevposy to 6 (initial value)
    mov pathindex, 4            ; Set pathindex to 4 (initial value)

    popa                        ; Restore registers
    ret
ResetCurrentPositions ENDP




ChangeEmitterColor PROC
    ; Generates a random color for the emitter
    mov eax, 3         ; Number of colors (Red, Green, Yellow)
    call RandomRange   ; Generates a random number between 0 and eax-1
    inc eax            ; Adjust to 1-based index (1: Green, 2: Red, 3: Yellow)
    cmp eax, 1
    je set_green
    cmp eax, 2
    je set_red
    cmp eax, 3
    je set_yellow

set_green:
    mov emitter_color1, 2    ; Green
    jmp end_color_change

set_red:
    mov emitter_color1, 4    ; Red
    jmp end_color_change

set_yellow:
    mov emitter_color1, 14   ; Yellow

end_color_change:
    ret
ChangeEmitterColor ENDP


lvl1 PROC
            ; If already in level 2, skip to transition

    ;call Checkcollision            ; Check for collisions
    call checkend
    
    mov eax,500
    call Delay
    call showend
    movzx ecx, ballCount        ; Number of balls
    mov esi, offset currentposx  ; Start of X-coordinates for the path
    mov edi, offset currentposy  ; Start of Y-coordinates for the path
    mov eax, 4                  ; Ball index (starting with the first ball)
    call checkend
    cmp eax,1
    je EndUpdate
    mov eax,4
     push eax
     xor eax,eax
    clearloop:
    mov dl, [esi + eax]         ; X-position of the ball
    mov dh, [edi + eax]         ; Y-position of the ball
    call GoToXY
    mWrite " "             
    inc eax
    loop clearloop
    xor eax,eax
    pop eax
    
BallLoop:
    cmp eax,4
    je label2
    label1:
    dec eax
    movzx ecx, ballCount
    
    ; Update position (move to the next point on the path)
    push ecx
    l2:
    cmp eax, 0                  ; Exit when all balls are processed
    jl Endl2

    ; Swap currentposx with prevposx
    movzx ecx, byte ptr [esi + eax]
    xchg cl, prevposx
    mov byte ptr [esi + eax], cl

    ; Swap currentposy with prevposy
    movzx ecx, byte ptr [edi + eax]
    xchg cl, prevposy
    mov byte ptr [edi + eax], cl

    dec eax                     ; Move to the previous ball
    jmp l2

Endl2:
   pop ecx
 ;   ; Ensure positions stay within valid bounds (example bounds: 20-96 for X, 5-27 for Y)
 ;   cmp byte ptr [esi + eax], 96
 ;   jle SkipXReset
 ;   mov byte ptr [esi + eax], 20 ; Reset to start if out of bounds
;SkipXReset:
;    cmp byte ptr [edi + eax], 27
;    jle SkipYReset
;    mov byte ptr [edi + eax], 5  ; Reset to start if out of bounds
;SkipYReset:

      xor eax, eax
    ;dec ecx
    inc ecx
DrawLoop:
    mov dl, [esi + eax]         ; Updated X-position
    mov dh, [edi + eax]         ; Updated Y-position
    call GoToXY
    push ecx
    mov ecx,eax
    mov ebx, offset ballColors  ; Start of ball colors
    movzx eax, byte ptr [ebx + eax] ; Get ball color
    call SetTextColor
    mWrite "O"                  ; Draw the ball
    mov eax,ecx
    pop ecx
    inc eax
    cmp eax, ecx
    jl DrawLoop
    jmp EndUpdate
    label2:
     push esi
     push edi
     push eax
     push ebx
     xor ebx,ebx
     xor eax,eax
     mov al,pathindex
     push eax
     movzx eax,[currentposx + 4]
     mov prevposx,al
     movzx eax,[currentposy + 4]
     mov prevposy,al
     pop eax
     add eax,4
     mov bl,[lvl1pathX + eax]
     mov [currentposx + 4],bl
     mov bl,[lvl1pathY + eax]
     mov [currentposy + 4],bl
     add pathindex,1
     pop ebx
     pop eax
     pop edi
     pop esi
     
     jmp label1
EndUpdate:
    ret                    ; Start level 2
    ret
lvl1 ENDP
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;LVL2;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

CheckEnd2 PROC
    pusha
    movzx ecx, ballCount2
    lea esi, currentposx2
    lea edi, currentposy2

check_end_loop:
    cmp ecx, 0
    je all_balls_checked

    mov al, [esi]
    cmp al, endposx2
    jne next_ball

    mov al, [edi]
    cmp al, endposy2
    jne next_ball

    call ResetLevel2
    popa
    ret

next_ball:
    inc esi
    inc edi
    loop check_end_loop

all_balls_checked:
    popa
    ret
CheckEnd2 ENDP

showend2 PROC
    pusha
    mov eax,yellow
    call SetTextColor
    mov dl,endposx2
    mov dh,endposy2
    call Gotoxy
    mov al,"F"
    call WriteChar
    popa
    ret
showend2 ENDP


ChangeEmitterColor2 PROC
    mov current_color, 2    ; Green
    mov fire_color,2
    ret
ChangeEmitterColor2 ENDP

CheckEmitterBallColor2 PROC
    ; Compares emitter color with each ball's color
    movzx eax,  fire_color  ; Load emitter color
    mov esi, offset ballColors2 ; Start of ball colors
    movzx ebx, byte ptr [esi + ebx]  ; Load current ball color
    cmp eax, ebx               ; Compare emitter and ball colors
    jne settrue
    mov eax,0;
    ret                   
  settrue:
    mov eax,1
    ret
CheckEmitterBallColor2 ENDP

comment @
Checkcollision PROC
    pusha                          ; Save all registers
    mov esi, offset currentposx    ; Load the start of the current X-coordinates of the balls
    mov edi, offset currentposy    ; Load the start of the current Y-coordinates of the balls
    movzx ecx, ballCount           ; Get the number of balls
    mov al, fire_col               ; Current fireball's X position
    mov bl, fire_row               ; Current fireball's Y position

check_loop:
    cmp ecx, 0                     ; Check if all balls have been processed
    je no_collision                ; If no balls left, exit

    ; Compare fireball's position with the ball's position
    cmp al, [esi]                  ; Compare fireball's X position with the ball's X position
    jne next_ball                  ; If no match, check next ball
    cmp bl, [edi]                  ; Compare fireball's Y position with the ball's Y position
    jne next_ball                  ; If no match, check next ball

    ; If positions match, check if colors match
    push ecx                       ; Save the loop counter
    push esi                       ; Save current X position
    call CheckEmitterBallColor     ; Compare the emitter color with the ball's color
    cmp eax, 1                     ; If the colors match
    jne collision_handled                  ; If they don't match, check the next ball

    ; If colors match, handle the collision
   ; mov byte ptr [esi], 0          ; "Remove" the ball by setting its X coordinate to 0
   ; mov byte ptr [edi], 0          ; "Remove" the ball by setting its Y coordinate to 0
    call clrscr                    ; Clear screen (you can add additional screen-clearing code here)
    
    ; Transition to Level 2 after collision
    mov levelInfo, 2               ; Set level to 2 immediately after collision
   ; call checklvl; Call lvlcheck to initialize Level 2

    ; Exit after handling the collision
    jmp collision_handled

next_ball:
    add esi, 1                     ; Move to the next ball's X coordinate
    add edi, 1                     ; Move to the next ball's Y coordinate
    loop check_loop                ; Repeat for remaining balls
    jmp collision_handled

no_collision:
    ; No collision detected, restore registers and return
    popa
    ret

collision_handled:
    popa                           ; Restore registers
    ret
Checkcollision ENDP
@
Checkcollision2 PROC
    pusha                           ; Save all registers
    mov esi, offset currentposx2    ; Start of ball X-coordinates
    mov edi, offset currentposy2    ; Start of ball Y-coordinates
    movzx ecx, ballCount2           ; Number of balls to check

check_loop:
    cmp ecx, 0                      ; Are there no more balls left to check?
    je no_collision                 ; If no, exit the loop

    cmp dl, [esi]                   ; Compare fireball X with ball X
    jne next_ball                   ; If no match, check the next ball
    cmp dh, [edi]                   ; Compare fireball Y with ball Y
    jne next_ball                   ; If no match, check the next ball

    ; Collision detected
    mov ebx, ecx
    call CheckEmitterBallColor2     ; Compare the emitter color with the ball's color
    cmp eax, 1                      ; Do colors match?
    jne next_ball                   ; If not, move to the next ball

    ; Process collision
    mov ebx, ecx
    mov al, [status + bx]           ; Check ball status
    cmp al, 2                       ; Power-up status?
    je HandlePowerUp
    mov byte ptr [status + bx], 0   ; Reset ball status
    call ChainReaction              ; Handle adjacent balls
    jmp endpp

HandlePowerUp:
    call delay_power_up             ; Apply power-up delay
    mov byte ptr [status + bx], 0   ; Reset power-up status
    jmp endpp

next_ball:
    add esi, 1                      ; Move to the next ball's X-coordinate
    add edi, 1                      ; Move to the next ball's Y-coordinate
    loop check_loop                 ; Decrement ecx and repeat

no_collision:
    call UpdateScore
    popa
    ret                             ; No collision detected

endpp:
    call UpdateScore
    popa
    ret                             ; Collision processed
Checkcollision2 ENDP


ChainReaction PROC
    ; Input: BX = index of the collided ball
    ; Output: Sets status of adjacent balls to 0 if they match the color.

    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV AL, [ballColors2 + bx] ; Get the color of the current ball
    ; Check left neighbor
    DEC bx
    CMP BYTE PTR [status + bx], 0
    JE SkipLeft
    CMP BYTE PTR [ballColors2 + bx], AL
    JNE SkipLeft
    MOV BYTE PTR [status + bx], 0

SkipLeft:
    INC BX                ; Restore index
    ; Check right neighbor
    INC BX
    CMP BYTE PTR [status + bx], 0
    JE SkipRight
    CMP BYTE PTR [ballColors2 + bx], AL
    JNE SkipRight
    MOV BYTE PTR [status + bx], 0

SkipRight:
    DEC bx              ; Restore index
    POP DX
    POP CX
    POP BX
    POP AX
    RET
ChainReaction ENDP

delay_power_up PROC
    push eax
     mov eax,100
    call Delay
    POP eax
    RET
delay_power_up ENDP

ResetLevel2 PROC
    dec lives                    ; Decrement player lives
    cmp lives, 0
    jne restart_level

    ; If lives reach 0, show the ending screen
    ; call filestuff
    call EndingScreen2
    ret

restart_level:
    call ResetCurrentPositions2 
    call clrscr
    call InitialiseScreen
    mov levelInfo, 2
   
    ret
ResetLevel2 ENDP

; Procedure to display the ending screen
EndingScreen2 PROC
    call clrscr
    mov eax, red + (black * 16)
    call SetTextColor

    mov dl, 35
    mov dh, 12
    call GoToXY
    mWrite "YOU LOST!"

    ; Wait for keypress
    call EndingScreen2
    mov eax, 0
    call ReadKey
    ret
EndingScreen2 ENDP

EndingScreenwin2 PROC
    call clrscr
    mov eax, green + (black * 16)
    call SetTextColor

    mov dl, 35
    mov dh, 12
    call GoToXY
    mWrite "YOU WON!"

    ; Wait for keypress
    call EndingScreenwin2
    mov eax, 0
    call ReadKey
    ret
EndingScreenwin2 ENDP

checkstatus PROC
    xor eax, eax                    ; Set index to 0
    movzx ebx, ballCount2           ; Load the number of balls (ballCount2)

CheckLoop:
    cmp eax, ebx                    ; Ensure the index doesn't go out of bounds
    jae EndCheckStatus              ; If we've gone through all the balls, exit
    
    movzx ecx, byte ptr [status + eax]   ; Load the status of the current ball
    cmp ecx, 0                     ; Check if the status is 0
    jne StatusNotAllZero           ; If the status is not 0, skip to next ball
    
    inc eax                         ; Increment index to check next ball
    jmp CheckLoop                   ; Continue checking

EndCheckStatus:
    ; If all statuses are 0, call EndingScreenwin2
     ;call filestuff
    call EndingScreenwin2
    ret

StatusNotAllZero:
    ret

checkstatus ENDP


ResetCurrentPositions2 PROC
    pusha                       ; Save registers
    
    ; Reset the current ball positions to their initial values
    mov ecx, 5                  ; We need to copy 5 values
    lea esi, lvl2pathX          ; Source: Start of lvl1pathX
    lea edi, currentposx2        ; Destination: currentposx

copy_x_loop:
    mov al, [esi]               ; Load byte from lvl1pathX
    mov [edi], al               ; Store into currentposx
    inc esi                     ; Move to the next source byte
    inc edi                     ; Move to the next destination byte
    loop copy_x_loop            ; Repeat until ecx = 0

    mov ecx, 5                  ; Reset loop counter
    lea esi, lvl2pathY          ; Source: Start of lvl1pathY
    lea edi, currentposy2        ; Destination: currentposy

copy_y_loop:
    mov al, [esi]               ; Load byte from lvl1pathY
    mov [edi], al               ; Store into currentposy
    inc esi                     ; Move to the next source byte
    inc edi                     ; Move to the next destination byte
    loop copy_y_loop            ; Repeat until ecx = 0

    ; Reset the previous positions and path index to the starting values
    mov prevposx2, 40            ; Set prevposx to 40 (initial value)
    mov prevposy2, 6             ; Set prevposy to 6 (initial value)
    mov pathindex2, 4            ; Set pathindex to 4 (initial value)

    popa                        ; Restore registers
    ret
ResetCurrentPositions2 ENDP


ChangeEmitterColorlvl2 PROC
    ; Generate random color between 2 options (3 and 2)
    ; Result stored in current_color and fire_color

    mov eax, 2          ; Upper bound for random range (0 to 1)
    call RandomRange    ; Generate a random number (0 or 1)
    add al, 2           ; Offset to make it 2 or 3
    mov current_color, al
    mov fire_color, al
    ret
ChangeEmitterColorlvl2 ENDP

lvl2path1 PROC
 ;call Checkcollision            ; Check for collisions
    ;call checkstatus  ; Check if all statuses are -1
    call checkend2
    
    mov eax,500
    call Delay
    call showend2
    ;call showend21
    movzx ecx, ballCount2        ; Number of balls
    mov esi, offset currentposx2  ; Start of X-coordinates for the path
    mov edi, offset currentposy2  ; Start of Y-coordinates for the path
    mov eax, 4                  ; Ball index (starting with the first ball)
    call checkend2
    cmp eax,1
    je EndUpdate
    mov eax,4
     push eax
     xor eax,eax
    clearloop:
    mov dl, [esi + eax]         ; X-position of the ball
    mov dh, [edi + eax]         ; Y-position of the ball
    call GoToXY
    mWrite " "             
    inc eax
    loop clearloop
    xor eax,eax
    pop eax
    
BallLoop:
    cmp eax,4
    je label2
    label1:
    dec eax
    movzx ecx, ballCount2
    
    ; Update position (move to the next point on the path)
    push ecx
    l2:
    cmp eax, 0                  ; Exit when all balls are processed
    jl Endl2

    ; Swap currentposx with prevposx
    movzx ecx, byte ptr [esi + eax]
    xchg cl, prevposx2
    mov byte ptr [esi + eax], cl

    ; Swap currentposy with prevposy
    movzx ecx, byte ptr [edi + eax]
    xchg cl, prevposy2
    mov byte ptr [edi + eax], cl

    dec eax                     ; Move to the previous ball
    jmp l2

Endl2:
   pop ecx
 ;   ; Ensure positions stay within valid bounds (example bounds: 20-96 for X, 5-27 for Y)
 ;   cmp byte ptr [esi + eax], 96
 ;   jle SkipXReset
 ;   mov byte ptr [esi + eax], 20 ; Reset to start if out of bounds
;SkipXReset:
;    cmp byte ptr [edi + eax], 27
;    jle SkipYReset
;    mov byte ptr [edi + eax], 5  ; Reset to start if out of bounds
;SkipYReset:

      xor eax, eax
    ;dec ecx
    inc ecx
DrawLoop:
    mov dl, [esi + eax]         ; Updated X-position
    mov dh, [edi + eax]         ; Updated Y-position
    call GoToXY
    push ecx
    mov ecx,eax
    mov ebx, offset ballColors2  ; Start of ball colors
    movzx eax, byte ptr [ebx + eax] ; Get ball color
    call SetTextColor
    push edx
    movzx edx, byte ptr [status + eax]  ; Get status of the current ball
    cmp edx, 1                      ; If status is 1, print "O"
    je PrintO
    cmp edx, 2                      ; If status is 2, print "?"
    je PrintQ
    jmp EndDrawBall

PrintO:
    mWrite "O"
    jmp EndDrawBall

PrintQ:
    mWrite "?"

EndDrawBall:
    pop edx
    mov eax,ecx
    pop ecx
    inc eax
    cmp eax, ecx
    jl DrawLoop
    jmp EndUpdate
    label2:
     push esi
     push edi
     push eax
     push ebx
     xor ebx,ebx
     xor eax,eax
     mov al,pathindex2
     push eax
     movzx eax,[currentposx2 + 4]
     mov prevposx2,al
     movzx eax,[currentposy2 + 4]
     mov prevposy2,al
     pop eax
     add eax,4
     mov bl,[lvl2pathX + eax]
     mov [currentposx2 + 4],bl
     mov bl,[lvl2pathY + eax]
     mov [currentposy2 + 4],bl
     add pathindex2,1
     pop ebx
     pop eax
     pop edi
     pop esi
     
     jmp label1
EndUpdate:
    ret                    ; Start level 2
    ret

lvl2path1 ENDP

lvl2 PROC
   call checkstatus
   call lvl2path1

   ret
lvl2 ENDP
;;;;;;;;;;;;;;;;;;lvl 3;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CheckEnd3 PROC
    pusha
    movzx ecx, ballCount3
    lea esi, currentposx3
    lea edi, currentposy3

check_end_loop:
    cmp ecx, 0
    je all_balls_checked

    mov al, [esi]
    cmp al, endposx3
    jne next_ball

    mov al, [edi]
    cmp al, endposy3
    jne next_ball

    call ResetLevel3
    popa
    ret

next_ball:
    inc esi
    inc edi
    loop check_end_loop

all_balls_checked:
    popa
    ret
CheckEnd3 ENDP

showend3 PROC
    pusha
    mov eax,yellow
    call SetTextColor
    mov dl,endposx3
    mov dh,endposy3
    call Gotoxy
    mov al,"F"
    call WriteChar
    popa
    ret
showend3 ENDP


ChangeEmitterColor3 PROC
    mov current_color, 2    ; Green
    mov fire_color,2
    ret
ChangeEmitterColor3 ENDP

CheckEmitterBallColor3 PROC
    ; Compares emitter color with each ball's color
    movzx eax,  fire_color  ; Load emitter color
    mov esi, offset ballColors3 ; Start of ball colors
    movzx ebx, byte ptr [esi + ebx]  ; Load current ball color
    cmp eax, ebx               ; Compare emitter and ball colors
    jne settrue
    mov eax,0;
    ret                   
  settrue:
    mov eax,1
    ret
CheckEmitterBallColor3 ENDP

comment @
Checkcollision PROC
    pusha                          ; Save all registers
    mov esi, offset currentposx    ; Load the start of the current X-coordinates of the balls
    mov edi, offset currentposy    ; Load the start of the current Y-coordinates of the balls
    movzx ecx, ballCount           ; Get the number of balls
    mov al, fire_col               ; Current fireball's X position
    mov bl, fire_row               ; Current fireball's Y position

check_loop:
    cmp ecx, 0                     ; Check if all balls have been processed
    je no_collision                ; If no balls left, exit

    ; Compare fireball's position with the ball's position
    cmp al, [esi]                  ; Compare fireball's X position with the ball's X position
    jne next_ball                  ; If no match, check next ball
    cmp bl, [edi]                  ; Compare fireball's Y position with the ball's Y position
    jne next_ball                  ; If no match, check next ball

    ; If positions match, check if colors match
    push ecx                       ; Save the loop counter
    push esi                       ; Save current X position
    call CheckEmitterBallColor     ; Compare the emitter color with the ball's color
    cmp eax, 1                     ; If the colors match
    jne collision_handled                  ; If they don't match, check the next ball

    ; If colors match, handle the collision
   ; mov byte ptr [esi], 0          ; "Remove" the ball by setting its X coordinate to 0
   ; mov byte ptr [edi], 0          ; "Remove" the ball by setting its Y coordinate to 0
    call clrscr                    ; Clear screen (you can add additional screen-clearing code here)
    
    ; Transition to Level 2 after collision
    mov levelInfo, 2               ; Set level to 2 immediately after collision
   ; call checklvl; Call lvlcheck to initialize Level 2

    ; Exit after handling the collision
    jmp collision_handled

next_ball:
    add esi, 1                     ; Move to the next ball's X coordinate
    add edi, 1                     ; Move to the next ball's Y coordinate
    loop check_loop                ; Repeat for remaining balls
    jmp collision_handled

no_collision:
    ; No collision detected, restore registers and return
    popa
    ret

collision_handled:
    popa                           ; Restore registers
    ret
Checkcollision ENDP
@
Checkcollision3 PROC
    pusha                           ; Save all registers
    mov esi, offset currentposx3    ; Start of ball X-coordinates
    mov edi, offset currentposy3    ; Start of ball Y-coordinates
    movzx ecx, ballCount3           ; Number of balls to check

check_loop:
    cmp ecx, 0                      ; Are there no more balls left to check?
    je no_collision                 ; If no, exit the loop

    cmp dl, [esi]                   ; Compare fireball X with ball X
    jne next_ball                   ; If no match, check the next ball
    cmp dh, [edi]                   ; Compare fireball Y with ball Y
    jne next_ball                   ; If no match, check the next ball

    ; Collision detected
    mov ebx, ecx
    call CheckEmitterBallColor3     ; Compare the emitter color with the ball's color
    cmp eax, 1                      ; Do colors match?
    jne next_ball                   ; If not, move to the next ball

    ; Process collision
    mov ebx, ecx
    mov al, [status + bx]           ; Check ball status
    cmp al, 2                       ; Power-up status?
    je HandlePowerUp
    mov byte ptr [status + bx], 0   ; Reset ball status
    call ChainReaction3              ; Handle adjacent balls
    jmp endpp

HandlePowerUp:
    ; call filestuff
    call EndingScreenwin3              ; Apply power-up delay
    mov byte ptr [status + bx], 0   ; Reset power-up status
    jmp endpp

next_ball:
    add esi, 1                      ; Move to the next ball's X-coordinate
    add edi, 1                      ; Move to the next ball's Y-coordinate
    loop check_loop                 ; Decrement ecx and repeat

no_collision:
    call UpdateScore
    popa
    ret                             ; No collision detected

endpp:
    call UpdateScore
    popa
    ret                             ; Collision processed
Checkcollision3 ENDP


ChainReaction3 PROC
    ; Input: BX = index of the collided ball
    ; Output: Sets status of adjacent balls to 0 if they match the color.

    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV AL, [ballColors3 + bx] ; Get the color of the current ball
    ; Check left neighbor
    DEC bx
    CMP BYTE PTR [status3 + bx], 0
    JE SkipLeft
    CMP BYTE PTR [ballColors3 + bx], AL
    JNE SkipLeft
    MOV BYTE PTR [status3 + bx], 0

SkipLeft:
    INC BX                ; Restore index
    ; Check right neighbor
    INC BX
    CMP BYTE PTR [status3 + bx], 0
    JE SkipRight
    CMP BYTE PTR [ballColors3 + bx], AL
    JNE SkipRight
    MOV BYTE PTR [status3 + bx], 0

SkipRight:
    DEC bx              ; Restore index
    POP DX
    POP CX
    POP BX
    POP AX
    RET
ChainReaction3 ENDP

ResetLevel3 PROC
    dec lives                    ; Decrement player lives
    cmp lives, 0
    jne restart_level

    ; If lives reach 0, show the ending screen
    ; call filestuff
    call EndingScreen3
    ret

restart_level:
    call ResetCurrentPositions3 
    call clrscr
    call InitialiseScreen
    mov levelInfo, 3
   
    ret
ResetLevel3 ENDP

; Procedure to display the ending screen
EndingScreen3 PROC
    call clrscr
    mov eax, red + (black * 16)
    call SetTextColor

    mov dl, 35
    mov dh, 12
    call GoToXY
    mWrite "YOU LOST!"

    ; Wait for keypress
    call EndingScreen3
    mov eax, 0
    call ReadKey
    ret
EndingScreen3 ENDP

EndingScreenwin3 PROC
    call clrscr
    mov eax, green + (black * 16)
    call SetTextColor

    mov dl, 35
    mov dh, 12
    call GoToXY
    mWrite "YOU WON!"

    ; Wait for keypress
    call EndingScreenwin3
    mov eax, 0
    call ReadKey
    ret
EndingScreenwin3 ENDP

checkstatus3 PROC
    xor eax, eax                    ; Set index to 0
    movzx ebx, ballCount3           ; Load the number of balls (ballCount2)

CheckLoop:
    cmp eax, ebx                    ; Ensure the index doesn't go out of bounds
    jae EndCheckStatus              ; If we've gone through all the balls, exit
    
    movzx ecx, byte ptr [status3 + eax]   ; Load the status of the current ball
    cmp ecx, 0                     ; Check if the status is 0
    jne StatusNotAllZero           ; If the status is not 0, skip to next ball
    
    inc eax                         ; Increment index to check next ball
    jmp CheckLoop                   ; Continue checking

EndCheckStatus:
    ; If all statuses are 0, call EndingScreenwin2
    ; call filestuff
    call EndingScreenwin3
    ret

StatusNotAllZero:
    ret

checkstatus3 ENDP


ResetCurrentPositions3 PROC
    pusha                       ; Save registers
    
    ; Reset the current ball positions to their initial values
    mov ecx, 5                  ; We need to copy 5 values
    lea esi, lvl3pathX          ; Source: Start of lvl1pathX
    lea edi, currentposx3        ; Destination: currentposx

copy_x_loop:
    mov al, [esi]               ; Load byte from lvl1pathX
    mov [edi], al               ; Store into currentposx
    inc esi                     ; Move to the next source byte
    inc edi                     ; Move to the next destination byte
    loop copy_x_loop            ; Repeat until ecx = 0

    mov ecx, 5                  ; Reset loop counter
    lea esi, lvl3pathY          ; Source: Start of lvl1pathY
    lea edi, currentposy3        ; Destination: currentposy

copy_y_loop:
    mov al, [esi]               ; Load byte from lvl1pathY
    mov [edi], al               ; Store into currentposy
    inc esi                     ; Move to the next source byte
    inc edi                     ; Move to the next destination byte
    loop copy_y_loop            ; Repeat until ecx = 0

    ; Reset the previous positions and path index to the starting values
    mov prevposx3, 40            ; Set prevposx to 40 (initial value)
    mov prevposy3, 6             ; Set prevposy to 6 (initial value)
    mov pathindex3, 4            ; Set pathindex to 4 (initial value)

    popa                        ; Restore registers
    ret
ResetCurrentPositions3 ENDP


ChangeEmitterColorlvl3 PROC
    ; Generate random color between 2 options (3 and 2)
    ; Result stored in current_color and fire_color

    mov eax, 2          ; Upper bound for random range (0 to 1)
    call RandomRange    ; Generate a random number (0 or 1)
    add al, 2           ; Offset to make it 2 or 3
    mov current_color, al
    mov fire_color, al
    ret
ChangeEmitterColorlvl3 ENDP

lvl3path1 PROC
 ;call Checkcollision            ; Check for collisions
    ;call checkstatus  ; Check if all statuses are -1
    call checkend3
    
    mov eax,500
    call Delay
    call showend3
    ;call showend21
    movzx ecx, ballCount3        ; Number of balls
    mov esi, offset currentposx3  ; Start of X-coordinates for the path
    mov edi, offset currentposy3  ; Start of Y-coordinates for the path
    mov eax, 4                  ; Ball index (starting with the first ball)
    call checkend3
    cmp eax,1
    je EndUpdate
    mov eax,4
     push eax
     xor eax,eax
    clearloop:
    mov dl, [esi + eax]         ; X-position of the ball
    mov dh, [edi + eax]         ; Y-position of the ball
    call GoToXY
    mWrite " "             
    inc eax
    loop clearloop
    xor eax,eax
    pop eax
    
BallLoop:
    cmp eax,4
    je label2
    label1:
    dec eax
    movzx ecx, ballCount3
    
    ; Update position (move to the next point on the path)
    push ecx
    l2:
    cmp eax, 0                  ; Exit when all balls are processed
    jl Endl2

    ; Swap currentposx with prevposx
    movzx ecx, byte ptr [esi + eax]
    xchg cl, prevposx3
    mov byte ptr [esi + eax], cl

    ; Swap currentposy with prevposy
    movzx ecx, byte ptr [edi + eax]
    xchg cl, prevposy3
    mov byte ptr [edi + eax], cl

    dec eax                     ; Move to the previous ball
    jmp l2

Endl2:
   pop ecx
 ;   ; Ensure positions stay within valid bounds (example bounds: 20-96 for X, 5-27 for Y)
 ;   cmp byte ptr [esi + eax], 96
 ;   jle SkipXReset
 ;   mov byte ptr [esi + eax], 20 ; Reset to start if out of bounds
;SkipXReset:
;    cmp byte ptr [edi + eax], 27
;    jle SkipYReset
;    mov byte ptr [edi + eax], 5  ; Reset to start if out of bounds
;SkipYReset:

      xor eax, eax
    ;dec ecx
    inc ecx
DrawLoop:
    mov dl, [esi + eax]         ; Updated X-position
    mov dh, [edi + eax]         ; Updated Y-position
    call GoToXY
    push ecx
    mov ecx,eax
    mov ebx, offset ballColors3  ; Start of ball colors
    movzx eax, byte ptr [ebx + eax] ; Get ball color
    call SetTextColor
    push edx
    movzx edx, byte ptr [status3 + eax]  ; Get status of the current ball
    cmp edx, 1                      ; If status is 1, print "O"
    je PrintO
    cmp edx, 2                      ; If status is 2, print "?"
    je PrintQ
    jmp EndDrawBall

PrintO:
    mWrite "O"
    jmp EndDrawBall

PrintQ:
    mWrite "?"

EndDrawBall:
    pop edx
    mov eax,ecx
    pop ecx
    inc eax
    cmp eax, ecx
    jl DrawLoop
    jmp EndUpdate
    label2:
     push esi
     push edi
     push eax
     push ebx
     xor ebx,ebx
     xor eax,eax
     mov al,pathindex3
     push eax
     movzx eax,[currentposx3 + 4]
     mov prevposx3,al
     movzx eax,[currentposy3 + 4]
     mov prevposy3,al
     pop eax
     add eax,4
     mov bl,[lvl3pathX + eax]
     mov [currentposx3 + 4],bl
     mov bl,[lvl3pathY + eax]
     mov [currentposy3 + 4],bl
     add pathindex3,1
     pop ebx
     pop eax
     pop edi
     pop esi
     
     jmp label1
EndUpdate:
    ret                    ; Start level 2
    ret

lvl3path1 ENDP

lvl3 PROC
   call checkstatus3
   call lvl3path1

   ret
lvl3 ENDP


;;;;;;;;;;;;;;;;;menu and filecreation;;;;;;;;;;;;;;;;;;;;;;;

mm PROC
    ; Display menu
    mmPrompt:
        mov edx, OFFSET mmText
        CALL WriteString

        ; Read user's choice
        CALL ReadDec
        mov menuChoice, eax

        ; Validate choice (1 or 2)
        cmp eax, 1
        je ChooseLevel
        cmp eax, 2
        je egg
        jmp mmPrompt        ; Reprompt if invalid

ChooseLevel:
    ; Prompt for level choice
    lp:
        mov edx, OFFSET levelText
        CALL WriteString

        ; Read user's choice
        CALL ReadDec
        mov levelInfo, al

        ; Validate choice (1-3)
        cmp eax, 1
        je vcc
        cmp eax, 2
        je vcc
        cmp eax, 3
        je vcc
        jmp lp           ; Reprompt if invalid

vcc:
    ret

egg:
    exit

mm ENDP

Getpname PROC
    ; Prompt for name
     mov edx, OFFSET pnametxt
        CALL WriteString

    mov edx, OFFSET pname
    mov ecx, SIZEOF pname
    CALL WriteString
    CALL ReadString
    ret
Getpname ENDP

UpdateScore PROC
    add score, 10
    ret
UpdateScore ENDP

LvlCheck PROC
    cmp levelInfo, 1
    je Level1
    cmp levelInfo, 2
    je Level2
    cmp levelInfo, 3
    je Level3
    ret

Level1:
    ; Call Level 1 collision function
    CALL checkcollision
    ret

Level2:
    ; Call Level 2 collision function
    CALL checkcollision2
    ret

Level3:
    ; Call Level 3 collision function
    CALL checkcollision3
    ret

LvlCheck ENDP
LvlCheck2 PROC
    cmp levelInfo, 1
    je Level1
    cmp levelInfo, 2
    je Level2
    cmp levelInfo, 3
    je Level3
    ret

Level1:
    ; Call Level 1 collision function
    CALL lvl1
    ret

Level2:
    ; Call Level 2 collision function
    CALL lvl2
    ret

Level3:
    ; Call Level 3 collision function
    call lvl3
    ret

LvlCheck2 ENDP


LvlCheck3 PROC
    cmp levelInfo, 1
    je Level1
    cmp levelInfo, 2
    je Level2
    cmp levelInfo, 3
    je Level3
    ret

Level1:
    call ChangeEmitterColor1
  ; call ChangeEmitterColorlvl2
    ret

Level2:
   ;call ChangeEmitterColor1
   call ChangeEmitterColorlvl2
    ret

Level3:
    ; Call Level 3 collision function
    call ChangeEmitterColorlvl3
    ret

LvlCheck3 ENDP
pm PROC
    ; Display menu
    pmPrompt:
        mov edx, OFFSET pmText
        CALL WriteString
        CALL ReadDec
        mov menuChoice, eax
        cmp eax, 1
        je resume
        cmp eax, 2
        je egg
        jmp pmPrompt       ; Reprompt if invalid

resume:
    ret

egg:
    exit

pm ENDP

WriteNewline PROC
    mov edx, offset newline
    mov ecx, 1
    call WriteToFile
    ret
WriteNewline ENDP
filestuff PROC
    mov edx, offset filename           ; Load the filename address
    call CreateOutputFile              ; Call CreateOutputFile to create or open the file
    mov filehandle, eax                ; Store the file handle
    jc showerror                       ; Jump to error if file creation failed

    ; Write pname (Player's name)
    mov edx, offset pname
    mov ecx, lengthof pname
    call WriteToFile
    call WriteNewline

    ; Write levelInfo (Level info as string)
    mov edx, offset levelInfo
    mov ecx, lengthof levelInfo
    call WriteToFile
    call WriteNewline

    ; Step 3: Close the file after writing
    mov eax, filehandle
    call CloseFile
    ret
    showerror:
    mwrite "Error Creating or Opening file"
    ret
filestuff ENDP

IntToStr PROC
    ; Converts the integer in EAX to an ASCII string in 'buffer'
    ; Input: EAX = integer to convert
    ; Output: buffer contains the ASCII string representation

    mov ebx, 10                 ; Divisor for decimal conversion
    mov ecx, offset buffer      ; Pointer to the buffer
    add ecx, 10                 ; Move to the end of the buffer
    mov byte ptr [ecx], 0       ; Null-terminate the string
intLoop:
    dec ecx
    xor edx, edx                ; Clear EDX
    div ebx                     ; EAX / 10 -> quotient in EAX, remainder in EDX
    add dl, '0'                 ; Convert remainder to ASCII
    mov [ecx], dl               ; Store character in buffer
    test eax, eax               ; Check if quotient is zero
    jnz intLoop                 ; If not zero, continue the loop

    ret
IntToStr ENDP
filestuff2 PROC
 ; Open the file for reading (open it for appending)
    mov edx, offset filename            ; Load the filename address
    call OpenInputFile                  ; Call OpenInputFile to open the file for reading
    mov eax, filehandle                 ; Store the file handle
    jc showerrorappend                  ; Jump to error if file opening failed

    ; Read the existing contents of the file into buffer (read up to 255 bytes)
    mov edx, offset readfile1
    mov ecx, 255
    call ReadFromFile
    jc showreaderror

    ; Store the number of bytes read
    mov bytesread, al
    mwrite "File read successfully"

    ; Close the file after reading
    mov eax, filehandle
    call CloseFile

    ; Now, let's write the new data (score) after the old contents.
    ; Append the new score to the file
    
    ; Write newline before appending the score
    call WriteNewline

    ; Convert score to string and append
    movzx eax, score
    call IntToStr                       ; Convert integer score to string
    mov edx, offset buffer
    mov ecx, 10                          ; Maximum length of the score string
    call WriteToFile

    ; Write newline after the score
    call WriteNewline

    ; Reopen the file for writing (to overwrite the contents)
    mov edx, offset filename
    call CreateOutputFile                ; Open file for writing
    mov filehandle, eax

    ; Write the original content back to the file
    mov edx, offset readfile1
    movzx ecx, bytesread                   ; Write the previously read bytes back
    call WriteToFile

    ; Write the score data back again (appended content)
    mov edx, offset buffer
    mov ecx, lengthof buffer
    call WriteToFile

    ; Close the file after writing
    mov eax, filehandle
    call CloseFile

    ret

showerrorappend:
    mwrite "Error Opening file for appending"
    ret

showreaderror:
    mwrite "Error reading the file"
    ret
filestuff2 ENDP

InitialiseScreen PROC
    ; Draw the level layout at the start
    call DrawWall
    
    ; Set the initial player cannon position
    call PrintPlayer

    ret
InitialiseScreen ENDP
;**********************************************************************************************************************************************
main PROC
    ; Initialize screen and emitter
    call Getpname
    call mm
    call filestuff
    call InitialiseScreen

    ; Call Player Cannon movement function(this function is recursive, and will repeat until the game is either won or lost)
    call MovePlayer

    exit
main ENDP
END main