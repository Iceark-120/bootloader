; Week 2 – stage2/stage2.asm  (perfect 6-second visible delay)

org 0x7E00
bits 32

start:
    ; -------------------------------------------------
    ; 6-SECOND DELAY – perfect for demos
    ; -------------------------------------------------
    mov ecx, 6                     ; 6 seconds

delay_seconds:
    push ecx

    ; Show countdown in top-right corner (very visible)
    mov eax, ecx
    add al, '0'                    ; convert 1-6 to ASCII
    mov ah, 0x0F                   ; white on black
    mov [0xB8000 + 158], ax        ; row 0, column 79 (last character)

    ; Short beep every second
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
    ; Delay over → clear screen and show success
    ; -------------------------------------------------
    mov edi, 0xB8000
    mov ecx, 80*25
    mov eax, 0x0F200F20
    rep stosd

    mov edi, 0xB8000 + (10*80 + 8)*2
    mov esi, message
print:
    lodsb
    test al, al
    jz done
    mov ah, 0x0F
    stosw
    jmp print

done:
    jmp $

message:
    db "Stage 2 running in Protected Mode!! [OK]", 0

times 4096-($-$$) db 0
