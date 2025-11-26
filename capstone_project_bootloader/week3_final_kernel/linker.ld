ENTRY(_start)

SECTIONS
{
    . = 0x90000;    /* FIX: Set kernel base address to 0x90000 to avoid collision with Stage 2 at 0x7E00 */

    .text : { *(.text) }
    .rodata : { *(.rodata*) }
    .data : { *(.data) }
    .bss : { *(COMMON) *(.bss) }
}