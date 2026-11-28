#bootloader

U0 Main {
    cls;
    vga;
    box(0, 0, 320, 200, 9);
    window(40, 30, 240, 140, "VISIOS 1.00", 12);
    wait(2000);
    hexboot(0x6b65726e656c2e6863);
}
