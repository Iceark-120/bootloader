# Week 2 Makefile

AS      = nasm
QEMU    = qemu-system-i386

all: disk.img

bootsect.bin: boot/boot.asm
	$(AS) $< -f bin -o $@

stage2.bin: stage2/stage2.asm
	$(AS) $< -f bin -o $@

disk.img: bootsect.bin stage2.bin
	cat bootsect.bin stage2.bin > disk.img
	truncate -s 1440k disk.img

run: disk.img
	$(QEMU) -fda disk.img

clean:
	rm -f *.bin disk.img

.PHONY: all run clean
