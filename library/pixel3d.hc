#bootloader
U0 Main {
    vga;
    box(0, 0, 320, 200, black);
    pixel(40, 40, 0, 2, 2, "red", "48", "48");
    pixel(40, 40, 32, 2, 2, "yellow", "48", "48");
    pixel(40, 40, 64, 2, 2, "ltcyan", "48", "48");
    halt;
}
