void kernel_main(void)
{
    char* vga = (char*)0xB8000;

    for (int i = 0; i < 80*25; i++) {
        vga[i*2] = ' ';
        vga[i*2+1] = 0x07;
    }

    const char* msg = "Hello World!";
    int pos = (10*80 + 20) * 2;

    for (int i = 0; msg[i]; i++) {
        vga[pos + i*2] = msg[i];
        vga[pos + i*2 + 1] = 0x0F;
    }

    for(;;) __asm__ ("hlt");
}