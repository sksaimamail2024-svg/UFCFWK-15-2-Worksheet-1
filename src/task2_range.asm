%include "asm_io.inc"
extern scanf

%define SIZE 100

segment .data
    start_prompt db "Enter starting value (1-100): ", 0
    end_prompt db "Enter ending value (1-100): ", 0
    message db "Range sum: ", 0
    error_msg db "Error: Invalid range or input.", 0
    input_format db "%d", 0

segment .bss
    numbers resd SIZE
    start_value resd 1
    end_value resd 1
    result resd 1

segment .text
    global asm_main

asm_main:
    enter 0,0
    pusha

    ; Initialize the array from 1 to 100
    xor ecx, ecx
    mov eax, 1

initialize_loop:
    mov [numbers + ecx * 4], eax
    inc eax
    inc ecx
    cmp ecx, SIZE
    jl initialize_loop

    ; Read starting value
    mov eax, start_prompt
    call print_string

    push dword start_value
    push dword input_format
    call scanf
    add esp, 8

    cmp eax, 1
    jne invalid

    ; Read ending value
    mov eax, end_prompt
    call print_string

    push dword end_value
    push dword input_format
    call scanf
    add esp, 8

    cmp eax, 1
    jne invalid

    ; Validate lower boundary
    mov ecx, [start_value]
    cmp ecx, 1
    jl invalid

    ; Validate upper boundary
    mov edx, [end_value]
    cmp edx, SIZE
    jg invalid

    ; Reject reversed ranges
    cmp ecx, edx
    jg invalid

    ; Convert starting value to array index
    dec ecx

    ; Initialize running sum
    xor eax, eax

range_loop:
    add eax, [numbers + ecx * 4]
    inc ecx
    cmp ecx, edx
    jl range_loop

    mov [result], eax

    ; Display calculated sum
    mov eax, message
    call print_string

    mov eax, [result]
    call print_int
    call print_nl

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
