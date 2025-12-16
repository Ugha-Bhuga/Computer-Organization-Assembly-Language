INCLUDE Irvine32.inc
INCLUDELIB Irvine32.lib

.data
snakeHeadX DWORD 40
snakeHeadY DWORD 12
direction  BYTE 'R'        ; R, L, U, D
gameOver   BYTE 0
charSnake  BYTE '@'
charSpace  BYTE ' '
maxX       DWORD 79
maxY       DWORD 24

msgGameOver BYTE " GAME OVER! Press any key to exit... ", 0

.code
main PROC
    call Clrscr
    call DrawBorders

mainLoop:
    call GetAsyncKeyInput
    call MoveSnake
    call mydelay
    cmp gameOver, 1
    je endGame
    jmp mainLoop

endGame:
    mov dl, 30
    mov dh, 13
    call Gotoxy
    mov edx, OFFSET msgGameOver
    call WriteString
    call WaitMsg
    exit
main ENDP

; === Draw Border ===
DrawBorders PROC
    ; Top border
    mov ecx, maxX
    xor dl, dl
    xor dh, dh
topLoop:
    call Gotoxy
    mov al, '-'
    call WriteChar
    inc dl
    loop topLoop

    ; Side borders
    mov ecx, maxY
    xor dh, dh
sideLoop:
    mov dl, 0
    call Gotoxy
    mov al, '|'
    call WriteChar

    mov dl, 79
    call Gotoxy
    mov al, '|'
    call WriteChar

    inc dh
    loop sideLoop

    ret
DrawBorders ENDP

; === Get WASD Key ===
GetAsyncKeyInput PROC
    call ReadKey
    cmp al, 'w'        ; W = up
    je setUp
    cmp al, 'W'
    je setUp

    cmp al, 's'        ; S = down
    je setDown
    cmp al, 'S'
    je setDown

    cmp al, 'a'        ; A = left
    je setLeft
    cmp al, 'A'
    je setLeft

    cmp al, 'd'        ; D = right
    je setRight
    cmp al, 'D'
    je setRight

    ret

setUp:     mov direction, 'U'  ; Up
           ret
setDown:   mov direction, 'D'  ; Down
           ret
setLeft:   mov direction, 'L'  ; Left
           ret
setRight:  mov direction, 'R'  ; Right
           ret
GetAsyncKeyInput ENDP

; === Move Snake ===
MoveSnake PROC
    ; Erase previous
    mov eax, snakeHeadX
    mov dl, al
    mov eax, snakeHeadY
    mov dh, al
    call Gotoxy
    mov al, charSpace
    call WriteChar

    ; Update position
    cmp direction, 'U'
    jne checkDown
    dec snakeHeadY
    jmp checkBounds

checkDown:
    cmp direction, 'D'
    jne checkLeft
    inc snakeHeadY
    jmp checkBounds

checkLeft:
    cmp direction, 'L'
    jne checkRight
    dec snakeHeadX
    jmp checkBounds

checkRight:
    cmp direction, 'R'
    jne checkBounds
    inc snakeHeadX

checkBounds:
    mov eax, snakeHeadX
    cmp eax, 1
    jbe gameOverSet
    cmp eax, maxX
    jae gameOverSet

    mov eax, snakeHeadY
    cmp eax, 1
    jbe gameOverSet
    cmp eax, maxY
    jae gameOverSet

    ; Draw new position
    mov eax, snakeHeadX
    mov dl, al
    mov eax, snakeHeadY
    mov dh, al
    call Gotoxy
    mov al, charSnake
    call WriteChar
    ret

gameOverSet:
    mov gameOver, 1
    ret
MoveSnake ENDP

; === mydelay ===
mydelay PROC
    mov ecx, 60000000
mydelayLoop:
    loop mydelayLoop
    ret
mydelay ENDP

END main
