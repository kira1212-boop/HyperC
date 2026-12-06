#NightlyHYC
#easyHYC
#bootloader/kernel/kernel1

#bootloader
U0 Boot {
    cls;
    "[STAGE 1] 0x7C00 Bootloader -> Loading Kernel...";
    memtest;
}

#kernel
U0 Kernel {
    "[STAGE 2] 0x8000 Kernel -> Loading Kernel1...";
    sysinfo;
}

#kernel1
U0 Kernel1 {
    "[STAGE 3] 0xA000 Secondary Kernel Active!";
    rtc;
    halt;
}
