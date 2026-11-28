%include "asm_io.inc"
extern scanf

segment .data
    name_prompt db "Enter your name: ", 0
    count_prompt db "Enter repetition count: ", 0
    welcome_msg db "Welcome, ", 0
    punctuation db "!", 0
    error_msg db "Error: Invalid repetition count or input.", 0
    name_format db "%63[^", 10, "]", 0
    count_format db "%d", 0

segment .bss
    username resb 64
    repeat_count resd 1

segment .text
    global asm_main

asm_main:
    enter 0,0
    pusha

    ; Read the user's name
    mov eax, name_prompt
    call print_string

    push dword username
    push dword name_format
    call scanf
    add esp, 8

    cmp eax, 1
    jne invalid

    ; Read repetition count
    mov eax, count_prompt
    call print_string

    push dword repeat_count
    push dword count_format
    call scanf
    add esp, 8

    cmp eax, 1
    jne invalid

    ; Validate boundaries
    mov eax, [repeat_count]

    cmp eax, 50
    jle invalid

    cmp eax, 100
    jge invalid

    ; Set loop counter
    mov ecx, [repeat_count]

welcome_loop:
    mov eax, welcome_msg
    call print_string

    mov eax, username
    call print_string

    mov eax, punctuation
    call print_string
    call print_nl

    dec ecx
    jnz welcome_loop

    jmp finish

invalid:
    mov eax, error_msg
    call print_string
    call print_nl

finish:
    popa
    mov eax, 0
    leave
    ret
