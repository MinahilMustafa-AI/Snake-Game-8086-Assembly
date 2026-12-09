[org 0x0100]
jmp start

snake: times 200 dw 0
length: dw 3
headx: dw 40
heady: dw 12
foodx: dw 0
foody: dw 0
foodpos: dw 0
newpos: dw 0
direction: dw 1
score: dw 0
highscore: dw 0
delaytime: dw 250
foodtype: db 0
growthamount: db 0
growthpending: dw 0
eatflag: db 0
gameoverflag: db 0
seed: dw 1234
highscorefile: db 'highscore.dat', 0
highscorebuf: dw 0

msg1: db 'SNAKE GAME   Score: $'
msg2: db '   Best: $'
msg3: db 'GAME OVER!$'
msg4: db 'Final Score: $'
msg5: db 'High Score: $'
clrscr:
    mov ax, 0x0003
    int 0x10
    ret

loadhighscore:
    push ax
    push bx
    push cx
    push dx
    mov dx, highscorefile
    mov ax, 0x3d00
    int 0x21
    jc no_highscore

    mov bx, ax
    mov ah, 0x3f
    mov cx, 2
    mov dx, highscorebuf
    int 0x21
    cmp ax, 2
    je loaded_highscore

    mov word [highscore], 0
    jmp close_highscore

loaded_highscore:
    mov ax, [highscorebuf]
    mov [highscore], ax

close_highscore:
    mov ah, 0x3e
    int 0x21
    jmp load_done

no_highscore:
    mov word [highscore], 0

load_done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

savehighscore:
    push ax
    push bx
    push cx
    push dx

    mov ax, [highscore]
    mov [highscorebuf], ax

    mov ah, 0x3c
    mov cx, 0
    mov dx, highscorefile
    int 0x21

    jc save_done

    mov bx, ax
    mov ah, 0x40
    mov cx, 2
    mov dx, highscorebuf
    int 0x21

    mov ah, 0x3e
    int 0x21

save_done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret

drawborder:
    push ax
    push cx
    push di
    push es

    cld
    mov ax, 0xb800
    mov es, ax

    mov di, 160
    mov ax, 0x0e23
    mov cx, 80
    rep stosw

    mov di, 3840
    mov cx, 80
    rep stosw

    mov di, 320
    mov cx, 22

borderloop:
    mov [es:di], ax
    mov [es:di+158], ax
    add di, 160
    loop borderloop

    pop es
    pop di
    pop cx
    pop ax
    ret

clearpos:
    push ax
    push bx
    push di
    push es

    mov bx, 0xb800
    mov es, bx

    mov di, ax
    shl di, 1

    mov word [es:di], 0x0720

    pop es
    pop di
    pop bx
    pop ax
    ret

drawsnake:
    push ax
    push cx
    push si
    push di
    push es

    mov ax, 0xb800
    mov es, ax

    mov si, 0
    mov cx, [length]

snake_loop:
    mov di, [snake+si]
    shl di, 1

    cmp si, 0
    jne bodypart

    mov ax, 0x0a4f
    jmp drawpart

bodypart:
    mov ax, 0x0a6f

drawpart:
    mov [es:di], ax

    add si, 2
    loop snake_loop

    pop es
    pop di
    pop si
    pop cx
    pop ax
    ret

; DRAW FOOD

drawfood:
    push ax
    push di
    push es

    mov ax, 0xb800
    mov es, ax

    mov di, [foodpos]
    shl di, 1

    cmp byte [foodtype], 0
    je normalfood

    cmp byte [foodtype], 1
    je specialfood

    cmp byte [foodtype], 2
    je bonusfood

    mov word [es:di], 0x0d26
    jmp food_done

normalfood:
    mov word [es:di], 0x0c2a
    jmp food_done

specialfood:
    mov word [es:di], 0x0e24
    jmp food_done

bonusfood:
    mov word [es:di], 0x0b40

food_done:
    pop es
    pop di
    pop ax
    ret

; RANDOM FOOD

randomfood:
    push ax
    push bx
    push cx
    push dx
    push si

retryfood:
    mov ax, [seed]
    mov bx, 25173
    mul bx
    add ax, 13849
    mov [seed], ax

    xor dx, dx
    mov bx, 76
    div bx

    add dx, 2
    mov [foodx], dx

    mov ax, [seed]
    mov bx, 25173
    mul bx
    add ax, 13849
    mov [seed], ax

    xor dx, dx
    mov bx, 21
    div bx

    add dx, 2
    mov [foody], dx

    mov ax, [foody]
    mov bx, 80
    mul bx

    add ax, [foodx]
    mov [foodpos], ax

    mov si, 0
    mov cx, [length]

foodcheck:
    cmp ax, [snake+si]
    je retryfood

    add si, 2
    loop foodcheck

    ; RANDOM FOOD TYPE

    mov ax, [seed]
    mov bx, 25173
    mul bx
    add ax, 13849
    mov [seed], ax

    xor dx, dx
    mov bx, 4
    div bx

    mov [foodtype], dl

random_done:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; KEYBOARD INPUT

getinput:
    push ax

    mov ah, 1
    int 0x16

    jz input_done

    mov ah, 0
    int 0x16

    cmp al, 27
    jne check_up

    mov byte [gameoverflag], 1
    jmp input_done

check_up:
    cmp ah, 0x48
    jne check_right

    cmp word [direction], 2
    je input_done

    mov word [direction], 0
    jmp input_done

check_right:
    cmp ah, 0x4d
    jne check_down

    cmp word [direction], 3
    je input_done

    mov word [direction], 1
    jmp input_done

check_down:
    cmp ah, 0x50
    jne check_left

    cmp word [direction], 0
    je input_done

    mov word [direction], 2
    jmp input_done

check_left:
    cmp ah, 0x4b
    jne input_done

    cmp word [direction], 1
    je input_done

    mov word [direction], 3

input_done:
    pop ax
    ret

movesnake:
    push ax
    push bx
    push cx
    push dx
    push si

    cmp word [direction], 0
    jne move_right

    dec word [heady]
    jmp calculate_position

move_right:
    cmp word [direction], 1
    jne move_down

    inc word [headx]
    jmp calculate_position

move_down:
    cmp word [direction], 2
    jne move_left

    inc word [heady]
    jmp calculate_position

move_left:
    dec word [headx]

calculate_position:

    cmp word [headx], 1
    jle collision

    cmp word [headx], 78
    jge collision

    cmp word [heady], 1
    jle collision

    cmp word [heady], 23
    jge collision

    mov ax, [heady]
    mov bx, 80
    mul bx

    add ax, [headx]
    mov [newpos], ax

    mov byte [eatflag], 0
    mov byte [growthamount], 0

    cmp ax, [foodpos]
    jne check_body

    mov byte [eatflag], 1

    ; NORMAL FOOD

    cmp byte [foodtype], 0
    jne check_special

    add word [score], 10
    mov byte [growthamount], 1
    jmp add_growth

check_special:
    ; SPECIAL FOOD

    cmp byte [foodtype], 1
    jne check_bonus

    add word [score], 20
    mov byte [growthamount], 1
    jmp add_growth

check_bonus:
    ; BONUS FOOD

    cmp byte [foodtype], 2
    jne check_mega

    add word [score], 30
    mov byte [growthamount], 1
    jmp add_growth

check_mega:
    add word [score], 40
    mov byte [growthamount], 2

add_growth:
    mov ax, [length]
    add ax, [growthpending]

    mov bx, 200
    sub bx, ax

    cmp bx, 0
    jle check_body

    xor ax, ax
    mov al, [growthamount]

    cmp ax, bx
    jbe growth_added

    mov ax, bx

growth_added:
    add [growthpending], ax

check_body:
    mov si, 0
    mov cx, [length]

    cmp word [growthpending], 0
    jne selfcheck

    dec cx

selfcheck:
    cmp cx, 0
    je move_body

    mov ax, [newpos]
    cmp ax, [snake+si]
    je collision

    add si, 2
    loop selfcheck

move_body:
    cmp word [growthpending], 0
    jne grow_body

    mov si, [length]
    dec si
    shl si, 1
    mov ax, [snake+si]
    call clearpos
    mov cx, [length]
    dec cx
    mov si, [length]
    dec si
    shl si, 1
    cmp cx, 0
    je store_head

normal_shiftloop:
    mov ax, [snake+si-2]
    mov [snake+si], ax

    sub si, 2
    loop normal_shiftloop

    jmp store_head

grow_body:
    cmp word [length], 200
    jae clear_growth

    mov cx, [length]

    mov si, [length]
    shl si, 1

grow_shiftloop:
    mov ax, [snake+si-2]
    mov [snake+si], ax

    sub si, 2
    loop grow_shiftloop

    inc word [length]
    dec word [growthpending]
    jmp store_head

clear_growth:
    mov word [growthpending], 0
    jmp move_body

store_head:
    mov ax, [newpos]
    mov [snake], ax
    cmp byte [eatflag], 1
    jne update_speed

    call randomfood

update_speed:
    mov ax, [score]
    cmp ax, 170
    jae minimum_speed
    mov bx, 250
    sub bx, ax

    mov [delaytime], bx
    jmp update_record

minimum_speed:
    mov word [delaytime], 80

update_record:
    mov ax, [score]
    cmp ax, [highscore]
    jbe movement_done
    mov [highscore], ax

movement_done:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

collision:
    mov byte [gameoverflag], 1
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
printnum:
    push ax
    push bx
    push cx
    push dx
    mov bx, 10
    xor cx, cx
    cmp ax, 0
    jne convert_num
    push ax
    inc cx
    jmp print_digits

convert_num:
    xor dx, dx
    div bx
    push dx
    inc cx
    cmp ax, 0
    jne convert_num

print_digits:
    pop dx
    add dl, '0'
    mov ah, 2
    int 0x21
    loop print_digits
    pop dx
    pop cx
    pop bx
    pop ax
    ret
drawhud:
    push ax
    push dx
    mov ah, 2
    mov bh, 0
    mov dh, 0
    mov dl, 0
    int 0x10
    mov dx, msg1
    mov ah, 9
    int 0x21
    mov ax, [score]
    call printnum
    mov dx, msg2
    mov ah, 9
    int 0x21
    mov ax, [highscore]
    call printnum
    pop dx
    pop ax
    ret
delay:
    push ax
    push bx
    push cx
    push dx
    mov ax, [delaytime]
    mov bx, 1000
    mul bx
    mov cx, dx
    mov dx, ax
    mov ah, 0x86
    int 0x15
    jnc delay_done
    mov bx, 20

fallback_outer:
    mov cx, 0xffff

fallback_inner:
    loop fallback_inner

    dec bx
    jnz fallback_outer

delay_done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret
gameover:
    call clrscr
    mov ah, 2
    mov bh, 0
    mov dh, 10
    mov dl, 30
    int 0x10
    mov dx, msg3
    mov ah, 9
    int 0x21
    mov ah, 2
    mov bh, 0
    mov dh, 12
    mov dl, 30
    int 0x10
    mov dx, msg4
    mov ah, 9
    int 0x21
    mov ax, [score]
    call printnum

    mov ah, 2
    mov bh, 0
    mov dh, 14
    mov dl, 30
    int 0x10
    mov dx, msg5
    mov ah, 9
    int 0x21
    mov ax, [highscore]
    call printnum
    ret

start:
    call clrscr
    call loadhighscore
    mov word [snake], 1000
    mov word [snake+2], 999
    mov word [snake+4], 998
    mov word [length], 3
    mov word [headx], 40
    mov word [heady], 12
    mov word [direction], 1
    mov word [score], 0
    mov word [delaytime], 250
    mov word [growthpending], 0
    mov byte [foodtype], 0
    mov byte [growthamount], 0
    mov byte [eatflag], 0
    mov byte [gameoverflag], 0
    mov word [seed], 1234
    call drawborder
    call randomfood
    call drawsnake
    call drawfood
    call drawhud

game_loop:
    cmp byte [gameoverflag], 1
    je finish_game
    call getinput
    cmp byte [gameoverflag], 1
    je finish_game
    call movesnake
    cmp byte [gameoverflag], 1
    je finish_game

    call drawsnake
    call drawfood
    call drawhud
    call delay
    jmp game_loop

finish_game:
    call savehighscore
    call gameover
    mov ax, 0x4c00
    int 0x21
