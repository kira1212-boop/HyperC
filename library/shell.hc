#kernel
U0 Main {
    shell(5, 2, "HXAMOS>", "cmdline", "yellow");
    cmd("help") {
        bigtext(48, 128, "CONNECTED OS!", ltgreen, 2);
    }
    cmd("reboot") {
        reboot;
    }
    keyboard;
}
