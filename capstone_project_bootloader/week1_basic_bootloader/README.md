# Week 1: Basic Bootloader

## Overview
A simple 16-bit real-mode boot sector that prints "Stage 1 OK" using BIOS interrupts and hangs. Runs on x86 emulator (QEMU).

## Tools Used
- NASM: Assembler
- QEMU: Emulator

## How to Run
1. Open MSYS2 MinGW x64 terminal.
2. `cd /c/SystemBootloader_Capstone/Week1_Basic_Bootloader`
3. `make` (builds bootsect.bin)
4. `make run` (runs in QEMU – expect "Stage 1 OK")

## Deliverable
Bootable disk image that displays "Stage 1 OK" when run in QEMU.
