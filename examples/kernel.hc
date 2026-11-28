#kernel

U0 Main {
    cls;
    memtest;
    sysinfo;
    rtc;
    wait(4000);
    cls;
    "Type help for help items";
    shell(1, 0, ">", "cmdline", "gray");
    cmd("help") {
        "Help: clear, reboot, memcheck";
    }
    cmd("reboot") {
        reboot;
    }
    cmd("clear") {
        cls;
    }
    cmd("memcheck") {
        memtest;
    }
}
