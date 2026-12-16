section .data
;Part A:Объявление переменных и констант
    byte_value      db 0x2A
    word_value      dw 0x1234
    dword_value     dd 0x12345678
    qword_value     dq 0x1122334455667788
    first_number    dq 125
    second_number   dq 8
    signed_number   dq -37
    MULTIPLIER      equ 3

section .bss
;Part B (Task 2):Память для сохранённых значений
    stored_byte     resq 1
    stored_word     resq 1
    stored_dword    resq 1
    stored_qword    resq 1
    stored_first    resq 1
    stored_second   resq 1
;Part C:Память для результатов вычислений
    res_add         resq 1
    res_sub         resq 1
    res_mul         resq 1
    res_div_quot    resq 1
    res_div_rem     resq 1
    res_signed_add  resq 1

section .text
    global main

main:
    mov rbp, rsp; for correct debugging

;Part B, Task 1:Загрузка значений в volatile-регистры
    movzx rax, byte [rel byte_value]
    movzx r8, word [rel word_value]
    mov ecx, dword [rel dword_value]        ; Запись в 32-битный ECX автоматически обнуляет старшие 32 бита RCX
    mov rdx, qword [rel qword_value]
    mov r9, qword [rel first_number]
    mov r10, qword [rel second_number]
;Part B, Task 2:Сохранение значений из регистров в .bss
    mov [rel stored_byte], rax
    mov [rel stored_word], r8
    mov [rel stored_dword], rcx
    mov [rel stored_qword], rdx
    mov [rel stored_first], r9
    mov [rel stored_second], r10
;Part C:вычесление
;(125 + 8 = 133)
    mov rax, [rel first_number]
    add rax, [rel second_number]
    mov [rel res_add], rax
;Вычитание (125 - 8 = 117)
    mov rax, [rel first_number]
    sub rax, [rel second_number]
    mov [rel res_sub], rax
;Умножение (125 * 8 = 1000)
    mov rax, [rel first_number]
    imul rax, [rel second_number]
    mov [rel res_mul], rax

    ; Беззнаковое деление
    xor rdx, rdx  
    mov rax, [rel first_number]
    mov rcx, [rel second_number]
    div rcx    ; Частное записывается в RAX, остаток - в RDX
    mov [rel res_div_quot], rax
    mov [rel res_div_rem], rdx

    ; Знаковое сложение(-37 + 8 = -29)
    mov rax, [rel signed_number]
    add rax, [rel second_number] ;Отрицательные числа хранятся в дополнительном коде
    mov [rel res_signed_add], rax

    xor eax, eax
    ret