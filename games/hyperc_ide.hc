#softwareHYC

U0 Main {
    window("HyperC v26 Studio IDE — Native X11 (Kristoff Kurt Realda Lubigan)");
    I64 cursor_y = 68;
    while (1) {
        if (key_up)   cursor_y -= 16;
        if (key_down) cursor_y += 16;
        if (key_quit) break;
        clear;
        // Top Toolbar & Sidebar
        rect(0, 0, 640, 32);
        rect(0, 32, 130, 448);
        // Editor Cursor Line
        rect(144, cursor_y, 480, 14);
        sleep(16);
    }
}
