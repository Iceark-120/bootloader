; stage2.asm (Final Integration Version - Direct Jump with Two Messages)

org 0x7E00
bits 32

start:
    ; -------------------------------------------------
    ; 10-SECOND DELAY – (Increased from 6 to 10 seconds)
    ; -------------------------------------------------
    mov ecx, 10                    ; <--- CHANGED FROM 6 TO 10
delay_seconds:
    push ecx
    
    ; Show countdown in top-right corner (very visible)
    mov eax, ecx
    mov ah, 0x0F                   ; white on black attribute

    cmp al, 10                     ; Check if counter is 10
    jne .single_digit

    ; Handle '10' display (uses two characters)
    mov byte [0xB8000 + 158 - 2], '1' ; Row 0, Col 78
    mov byte [0xB8000 + 158 - 1], ah
    mov byte [0xB8000 + 158], '0'    ; Row 0, Col 79
    mov byte [0xB8000 + 158 + 1], ah
    jmp .timer_setup

.single_digit:
    add al, '0'                    ; convert 1-9 to ASCII
    mov [0xB8000 + 158], ax        ; row 0, column 79 (last character)
    ; Clear the previous '1' position when count drops to single digits
    mov word [0xB8000 + 158 - 2], 0x0720 

.timer_setup:
    ; Timer setup for busy-wait (keeps the clock ticking)
    mov al, 182
    out 0x43, al
    mov ax, 1500
    out 0x42, al
    mov al, ah
    out 0x42, al
    in al, 0x61
    or al, 3
    out 0x61, al                   ; speaker on

    ; ~1 second busy-wait (calibrated for QEMU)
    mov ecx, 0xAFFFFF
inner:
    dec ecx
    jnz inner

    ; speaker off
    in al, 0x61
    and al, 0xFC
    out 0x61, al

    pop ecx
    dec ecx
    jnz delay_seconds

    ; -------------------------------------------------
    ; Delay over → clear screen and show messages
    ; -------------------------------------------------
    mov edi, 0xB8000
    mov ecx, 80*25
    mov eax, 0x07200720
    rep stosd

    ; --- Print Message 1: Success ---
    mov edi, 0xB8000
    mov esi, msg_success
.print_msg1:
    lodsb
    test al, al
    jz .done_msg1
    mov ah, 0x0F
    stosw
    jmp .print_msg1
.done_msg1:

    ; --- Force Newline ---
    add edi, 92 

    ; --- Print Message 2: Hello World ---
    mov esi, msg_hello_world
.print_msg2:
    lodsb
    test al, al
    jz .done_msg2
    mov ah, 0x0F
    stosw
    jmp .print_msg2
.done_msg2:
    
    ; --- KERNEL JUMP ---
    KERNEL_ADDR    equ 0x90000
    jmp 0x08:KERNEL_ADDR ; Far jump to C Kernel

; --- Data ---
msg_success:
    db "Jumping to C Kernel...            ", 0
msg_hello_world:
    db "Hello World!", 0

times 5120-($-$$) db 0