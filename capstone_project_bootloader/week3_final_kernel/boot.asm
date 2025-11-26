; Week 2 – boot/boot.asm
; Loads stage2 from disk and switches to 32-bit Protected Mode

org 0x7C00
bits 16

jmp start

; ==================== GDT ====================
gdt_start:
    dd 0x00000000, 0x00000000        ; Null descriptor

    ; Code segment: base=0, limit=4GB, 32-bit, ring 0
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 10011010b                       ; present, ring0, code, readable
    db 11001111b                       ; 4KB granularity, 32-bit
    db 0x00

    ; Data segment: same limits
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 10010010b                       ; present, ring0, data, writable
    db 11001111b
    db 0x00
gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

CODE_SEG equ 0x08
DATA_SEG equ 0x10

; ==================== Start ====================
start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    mov si, msg_stage1
    call print16

    ; Load 10 sectors (5 KB) of stage2 right after boot sector
    mov bx, 0x7E00
    mov dh, 10
    call read_disk

    mov si, msg_loading
    call print16

    lgdt [gdt_descriptor]

    mov eax, cr0
    or al, 1
    mov cr0, eax

    jmp CODE_SEG:pm_entry

; ==================== 16-bit Helpers ====================
print16:
    mov ah, 0x0E
.next:
    lodsb
    test al, al
    jz .done
    int 0x10
    jmp .next
.done:
    ret

read_disk:
    mov ah, 0x02      ; BIOS read sectors
    mov al, dh        ; number of sectors
    mov ch, 0         ; cylinder
    mov cl, 2         ; sector (2 = first after MBR)
    mov dh, 0         ; head
    mov dl, 0         ; drive 0 (floppy)
    int 0x13
    jc disk_error
    ret

disk_error:
    mov si, msg_error
    call print16
    jmp $

; ==================== 32-bit Entry ====================
bits 32
pm_entry:
    mov ax, DATA_SEG
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    jmp 0x7E00        ; Jump to stage2 (loaded at 0x7E00)

; ==================== Messages (16-bit) ====================
bits 16
msg_stage1 db "Stage 1 OK", 13, 10, 0
msg_loading db "Loading stage 2...", 13, 10, 0
msg_error db "Disk read error!", 13, 10, 0

times 510-($-$$) db 0
dw 0xAA55
