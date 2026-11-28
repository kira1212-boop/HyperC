#bootloader

 U0 Main {
     cls;
     vga;
     box(0, 0, 320, 200, yellow);
     beep;
     box(10, 20, 210, 150, green);
     tone(534, 90); wait(30);
     tone(345, 78); wait(30);
     tone(42, 45); wait(30);
     tone(1046, 220);
     halt;
}
