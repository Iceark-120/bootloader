; Week 1 – Simple Boot Sector (Stage 1)
; Prints "Stage 1 OK" and hangs

org 0x7c00              ; BIOS loads us at 0x7C00
bits 16                 ; We start in 16-bit Real Mode

start:
    mov ah, 0x0e        ; BIOS function: teletype output
    mov bh, 0           ; page number
    mov bl, 0x0f        ; white text on black background

    mov si, message
print_loop:
    lodsb               ; load next character from SI into AL
    cmp al, 0           ; is it the null terminator?
    je done             ; if yes → stop printing
    int 0x10            ; BIOS video interrupt
    jmp print_loop

done:
    jmp $               ; infinite loop (hang)

message db 'Stage 1 OK', 13, 10, 0

times 510-($-$$) db 0   ; pad to 510 bytes
dw 0xAA55               ; boot signature
