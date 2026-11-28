#bootloader

U0 Main {
    vga;
    box(0, 0, 320, 200, 3);
    title("{ltred}HXAM OS {yellow}Linked OS ", black, white, 1);
    pixel(0, 0, 0, 319, 0, "yellow", "320", "1");
    halt;
}

