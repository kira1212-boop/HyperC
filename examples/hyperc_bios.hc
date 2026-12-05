#NightlyHYC
#easyHYC
#bootloader/kernel

// Stage 1 (0x7C00): BIOS Header & Memory/System Checks
#bootloader
U0 Boot {
    cls;
    "=== HyperC v26 BIOS & Hardware Maintenance Utility ===";
    "Built by Kristoff Kurt Realda Lubigan (age 12)";
    "[HARDWARE DIAGNOSTICS]";
    memtest;
    sysinfo;
}

// Stage 2 (0x8000): CPU, RTC, Interactive Prompt & VGA Display Test
#kernel
U0 Kernel {
    cpuinfo;
    rtc;
    "[BOOT & MAINTENANCE MENU]";
    "Press any key to run PC Speaker & VGA Display Test...";
    keyboard;

    tone(30, 150);
    tone(20, 150);
    vga;
    templecross;
    wait(1500);

    cls;
    "[BIOS OK] All hardware checks passed. System ready!";
    halt;
}
