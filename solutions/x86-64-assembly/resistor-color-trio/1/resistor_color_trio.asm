%include "debug.mac"

default rel

section .data
    COLORS dq "white", "grey", "violet", "blue", "green", "yellow", "orange", "red", "brown", "black"
    METRIC dw "kilo", "mega", "giga"

section .text
global label



label:
    ; rdi: buffer (char*)
    ; rsi: colors (char**)
    ; r8: first color
    ; r9: second color
    ; r10: third color
    ; r11: color index
    mov rdx, rsi 
    
    ;mov rax, [rdx] ; because colors is double pointer
    ;mov rax, [rax]
    ;stosq
    
    mov rcx, 3
    
    mov r8, 0
    mov r9, 0
    mov r10, 0
    
    xor r11, r11
    
    push rdi ; save for later

    mov rax, [rdx] ; advance to next color band
    mov rax, [rax]
    
.color_check_outer:
    lea rdi, [COLORS]

    mov rcx, 10

.color_check:
    add rdi, 8 ; next color in COLORS
    cmp eax, [rdi-8]
    
    ;debugx32 [rdi]
    ;debugx32 eax
    
    jne .not_equal
    mov r8, rcx
    dec r8
    push r8
    
    inc r11
    cmp r11, 2
    jg .done_checking

    add rdx, 8
    mov rax, [rdx] ; advance to next color band
    mov rax, [rax]
    jmp .color_check_outer
.not_equal:
    dec rcx
    jnz .color_check

.done_checking:
    pop r10
    pop r9
    pop r8
    
    pop rdi

    cmp r8, 0
    je .zero_ohms
    
    cmp r10, 0
    je .no_point
    cmp r10, 1
    je .add_zero
    cmp r10, 2
    je .add_point
    cmp r10, 3
    je .no_point
    cmp r10, 4
    je .add_zero
    cmp r10, 5
    je .add_point
    cmp r10, 6
    je .no_point
    cmp r10, 7
    je .add_zero
    cmp r10, 8
    je .add_point
    cmp r10, 9
    je .no_point

.no_point:
    mov rax, r8
    add rax, 0x30
    stosb
    mov rax, r9
    add rax, 0x30
    stosb
    jmp .get_prefix
    
.add_zero:
    mov rax, r8
    add rax, 0x30
    stosb
    mov rax, r9
    add rax, 0x30
    stosb
    mov rax, '0'
    stosb
    jmp .get_prefix
    
.add_point:
    mov rax, r8
    add rax, 0x30
    stosb
    cmp r9, 0
    je .get_prefix
    mov rax, '.'
    stosb
    mov rax, r9
    add rax, 0x30
    stosb
    jmp .get_prefix
    
.get_prefix:    
    mov rax, " "
    stosb
    cmp r10, 1
    jle .normal_prefix
    cmp r10, 4
    jle .kilo
    cmp r10, 7
    jle .mega
.giga:
    mov rax, "giga"
    stosd
    jmp .normal_prefix
.mega:
    mov rax, "mega"
    stosd
    jmp .normal_prefix
.kilo:
    mov rax, "kilo"
    stosd
.normal_prefix:
    mov rax, "ohms"
    stosd
    mov rax, 0
    stosb
    ret

.zero_ohms:
    mov rax, r9
    add rax, 0x30
    stosb
    mov rax, " ohms"
    stosq
    ret
    
%ifidn __OUTPUT_FORMAT__,elf64
section .note.GNU-stack noalloc noexec nowrite progbits
%endif
