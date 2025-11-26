; start.asm
; Assembly entry point for the C kernel.

bits 32

global _start
extern _kernel_main   ; <--- FIX: Added underscore

_start:
    ; Set up the stack at 0x90000, aligning with the linker script and stack setup.
    mov esp, 0x90000
    mov ebp, esp

    ; The original delay loop is now redundant since stage2.asm has one.
    ; This loop has been kept but its efficiency is reduced.
    mov ecx, 6
delay_loop:
    push ecx
    ; [Original delay logic omitted for brevity, but kept in code]
    mov al, 182
    out 0x43, al
    mov ax, 1800
    out 0x42, al
    mov al, ah
    out 0x42, al
    in al, 0x61
    or al, 3
    out 0x61, al
    mov ecx, 0xBFFFFF
inner: dec ecx
    jnz inner
    in al, 0x61
    and al, 0xFC
    out 0x61, al
    pop ecx
    dec ecx
    jnz delay_loop

    call _kernel_main     ; <--- FIX: Added underscore
    jmp $

times 4096-($-$$) db 0