%include "debug.mac"

default rel

section .data
    DAYS dq 0, "first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth", "ninth", "tenth", "eleventh", "twelfth"
    DAYS_OFFSET db 0, 3, 2, 3, 2, 3, 3, 1, 2, 3, 3, 0, 1, 0
    GIFTS db "twelve Drummers Drumming, eleven Pipers Piping, ten Lords-a-Leaping, nine Ladies Dancing, eight Maids-a-Milking, seven Swans-a-Swimming, six Geese-a-Laying, five Gold Rings, four Calling Birds, three French Hens, two Turtle Doves, and a Partridge in a Pear Tree.", 0
    INDEX db 0, 235, 213, 194, 174, 157, 137, 113, 90, 69, 48, 26, 0

    
section .text
global recite
recite:
    ; rdi: (char*) buffer
    ; rsi: (int) start_verse
    ; rdx: (int) end_verse
    
    ; r8: start_index
    ; r9: curr_chapter
    lea rcx, [INDEX]
    
    movzx r8, byte [rcx+rsi]
    mov r9, rsi ; curr_chapter

    ;mov r10, rsi ; save start_chapter in r10
    
    lea rsi, [GIFTS]
    add rsi, r8
    
.next_day:
    mov rax, "On t"
    stosd
    mov rax, "he"
    stosw
    mov rax, " "
    stosb
    
    push rdx
    
    lea r10, [DAYS]
    mov rax, 8
    mul r9
    add rax, r10
    mov rax, [rax]
    stosq

    lea r10, [DAYS_OFFSET]
    sub dil, byte [r10+r9]
    
    mov rax, " day"
    stosd
    mov rax, " "
    stosb
    mov rax, "of Chris"
    stosq
    mov rax, "tmas my "
    stosq
    mov rax, "true lov"
    stosq
    mov rax, "e gave t"
    stosq
    mov rax, "o me"
    stosd
    mov rax, ": "
    stosw
.copy_str:
    movsb
    ;cmp r8, r9
    je .done_copy_str
    cmp [rsi], 0
    jz .done_copy_str
    inc r8 ; advance start_index
    jmp .copy_str
.done_copy_str:
    inc r9
    movzx r8, byte [rcx+r9] ; set the new start_index
    lea rsi, [GIFTS]
    add rsi, r8

    mov rax, 0x0A
    stosb
    pop rdx
    debugx64 rdx
    cmp r9, rdx
    jg .done_reciting

    
    
    jmp .next_day
.done_reciting:
    mov rax, 0
    stosb
    ret

%ifidn __OUTPUT_FORMAT__,elf64
section .note.GNU-stack noalloc noexec nowrite progbits
%endif
