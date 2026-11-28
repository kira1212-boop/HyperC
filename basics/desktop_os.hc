
U0 Main {
    vga;
    // 1. Classic Teal Desktop Wallpaper
    box(0, 0, 320, 184, cyan);

    // 2. Desktop Shortcut Icons (Left Side)
    box(14, 16, 22, 22, yellow);
    text(5, 1, "FILES");
    box(14, 56, 22, 22, ltred);
    text(10, 1, "SYNTH");

    // 3. Main Application Window (Border + Title Bar + Body)
    box(68, 24, 224, 134, white);
    box(70, 26, 220, 130, gray);
    box(70, 26, 220, 14, blue);
    box(276, 28, 12, 10, red);
    text(3, 9, "HyperC Desktop OS");
    text(3, 35, "X");

    // 4. Inside Window Content
    box(82, 50, 196, 94, black);
    text(7, 11, "Welcome to HyperC GUI!");
    text(9, 11, "Arrows: Move Cursor");
    text(11, 11, "Space : Click Sound");
    box(136, 116, 84, 18, green);
    text(15, 18, "[ OK ]");

    // 5. Bottom Taskbar & Start Button
    box(0, 184, 320, 16, gray);
    box(2, 186, 48, 12, green);
    text(23, 1, "START");

    tone(660, 60);
    mousedesign(45, 45, black);
    mousecursor;
}
