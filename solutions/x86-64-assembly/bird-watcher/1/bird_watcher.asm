
default rel

section .data
    last_week    dq 0x0004080703050200
    current_week dq 0
    current_day  db 0

section .text

global last_week_counts
last_week_counts:
    mov rax, [rel last_week]
    ret


global current_week_counts
current_week_counts:
    mov rax, [rel current_week]
    movzx rdx, byte [rel current_day]
    ret


global save_count
save_count:
    ; RDI = new count

    movzx r8, byte [rel current_day]
    cmp r8, 7
    jl .save

    ; Current week becomes last week
    mov rax, [rel current_week]
    mov [rel last_week], rax

    ; Reset current week
    mov qword [rel current_week], 0
    mov byte [rel current_day], 0
    xor r8, r8

.save:
    lea rsi, [rel current_week]
    mov byte [rsi + r8], dil

    inc byte [rel current_day]
    ret


global today_count
today_count:
    movzx rax, byte [rel current_day]
    test rax, rax
    jz .empty

    dec rax
    lea rdx, [rel current_week]
    movzx rax, byte [rdx + rax]
    ret

.empty:
    xor eax, eax
    ret


global update_today_count
update_today_count:
    ; RDI = count to add

    movzx rax, byte [rel current_day]
    test rax, rax
    jz .done

    dec rax
    lea rdx, [rel current_week]
    add byte [rdx + rax], dil

.done:
    ret


global update_week_counts
update_week_counts:
    ; RDI = new 8-byte week

    mov rax, [rel current_week]
    mov [rel last_week], rax

    mov [rel current_week], rdi
    mov byte [rel current_week + 7], 0

    mov byte [rel current_day], 7
    ret


%ifidn __OUTPUT_FORMAT__,elf64
section .note.GNU-stack noalloc noexec nowrite progbits
%endif
