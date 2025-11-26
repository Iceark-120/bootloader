# Week 1 Makefile – Simple build for basic bootloader

AS      = nasm
QEMU    = qemu-system-i386

all: bootsect.bin

bootsect.bin: boot.asm
	$(AS) $< -f bin -o $@

run: bootsect.bin
	$(QEMU) -fda bootsect.bin

clean:
	rm -f bootsect.bin

.PHONY: all run clean
