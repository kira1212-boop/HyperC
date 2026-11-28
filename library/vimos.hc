#kernel

U0 Main {
    cls;
    vga;
    beep(100, 200);
    box(0, 0, 320, 200, 12);
    text(1, 0, "VIM OS 1.00");
    shell(2, 2, "VIMOS1>", "cmdline", "ltblue");
    cmd("help") {
        text(2, 0, "Demo OS");
    }
    cmd("reboot") {
        reboot;
    }
    cmd("cls") {
        cls;
    }
    key("0x1B", "cls", "CLeared ScReEn");
    keyboard;
}
