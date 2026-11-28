%include "asm_io.inc"

%define SIZE 100

segment .data
    message db "Array sum: ", 0

segment .bss
    numbers resd SIZE
    result resd 1

segment .text
    global asm_main

asm_main:
    enter 0,0
    pusha

    ; Initialize the array
    mov ecx, 0
    mov eax, 1

initialize_loop:
    mov [numbers + ecx * 4], eax
    inc eax
    inc ecx
    cmp ecx, SIZE
    jl initialize_loop

    ; Calculate the sum
    xor eax, eax
    xor ecx, ecx

sum_loop:
    add eax, [numbers + ecx * 4]
    inc ecx
    cmp ecx, SIZE
    jl sum_loop

    mov [result], eax

    ; Display the result
    mov eax, message
    call print_string

    mov eax, [result]
    call print_int
    call print_nl

    popa
    mov eax, 0
    leave
    ret
