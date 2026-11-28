#bootloader

U0 Main {
    "Welcome to hxamos 00.1";
    vga;
    shell(2, 0, "HXAMOS>", "cmdline", "white");
    cmd("help") {
        bigtext(48, 128, "DEMO only", red, 2);
    }
    cmd("cls;") {
        cls;
    }
    cmd("reboot") {
        reboot;
    }
    keyboard;
}
