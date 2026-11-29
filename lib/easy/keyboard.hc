#kernel
#easyHYC

U0 Main {
    cls;
    vga;
    keyboard;
    shell(0, 0, "HYC>", "cmdline", "gray");
    cmd("help") {
        "Commands: help, cls, reboot";
    }
    cmd("cls") {
        cls;
    }
    cmd("reboot") {
        reboot;
    }
}
