# --- Configuration Variables ---
# Toolchain (assuming MinGW/GCC and NASM)
CC       = gcc
LD       = $(CC)
ASM      = nasm
OBJCOPY  = objcopy

# Flags
ASFLAGS_16 = -f bin
ASFLAGS_32 = -f elf32
CFLAGS     = -m32 -ffreestanding -nostdlib -c
LDFLAGS    = -m32 -ffreestanding -nostdlib -nostartfiles
LDSCRIPT   = linker.ld

# Output files
BOOT       = bootsector.bin
STAGE2     = stage2.bin
KERNEL_ELF = kernel.bin
KERNEL_BIN = kernel.bin_final
IMAGE      = bootdisk.img

# Object files (FIX: Using start.o for the assembly entry point)
OBJS       = start.o kernel.o

# Disk Layout
STAGE2_SECTORS = 10
KERNEL_LBA     = 11 # 1 (boot) + 10 (stage2) = 11

# --- Main Targets ---

.PHONY: all clean run image

# The 'all' target builds the final raw kernel binary and the disk image
all: $(IMAGE)

# --- Kernel Build ---

# Rule to link the final kernel ELF and then strip it to a raw binary
$(KERNEL_BIN): $(KERNEL_ELF)
	$(OBJCOPY) -O binary $< $@

$(KERNEL_ELF): $(OBJS) $(LDSCRIPT)
	$(LD) $(LDFLAGS) -T $(LDSCRIPT) $(OBJS) -o $@

# Rule to compile the C kernel (no change needed here)
kernel.o: kernel.c
	$(CC) $(CFLAGS) $< -o $@

# Rule to compile the assembly entry point (FIX: target is start.o)
start.o: start.asm
	$(ASM) $(ASFLAGS_32) $< -o $@

# --- Bootloader Build 
# Rule to compile the 16-bit boot sector
$(BOOT): boot.asm
	$(ASM) $(ASFLAGS_16) $< -o $@

# Rule to compile the 16/32-bit protected mode loader
$(STAGE2): stage2.asm
	$(ASM) $(ASFLAGS_16) $< -o $@

# --- Disk Image Creation ---

# Rule to create the final bootable disk image
$(IMAGE): $(BOOT) $(STAGE2) $(KERNEL_BIN)
	# 1. Create a blank disk image (1.44MB floppy)
	dd if=/dev/zero of=$(IMAGE) bs=512 count=2880
	# 2. Write Stage 1 (boot sector) to LBA 0
	dd if=$(BOOT) of=$(IMAGE) bs=512 count=1 conv=notrunc
	# 3. Write Stage 2 (loader) to LBA 1
	dd if=$(STAGE2) of=$(IMAGE) bs=512 seek=1 conv=notrunc
	# 4. Write Kernel to LBA 11
	dd if=$(KERNEL_BIN) of=$(IMAGE) bs=512 seek=$(KERNEL_LBA) conv=notrunc

# --- Utility Targets ---

# Runs the disk image in QEMU
run: all
	qemu-system-x86_64 -fda $(IMAGE) -no-reboot -no-shutdown

# Cleans up all generated files
clean:
	rm -f $(BOOT) $(STAGE2) $(KERNEL_ELF) $(KERNEL_BIN) $(IMAGE) $(OBJS)