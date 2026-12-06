#softwareHYC

U0 Main {
    window("HyperC v26 — Arcade Pong (Self-Hosted X11)");
    I64 p1_y = 180;
    while (1) {
        if (key_up)   p1_y -= 7;
        if (key_down) p1_y += 7;
        if (key_quit) break;
        clear;
        rect(20, p1_y, 14, 80);
        rect(606, 180, 14, 80);
        rect(310, 230, 14, 14);
        sleep(16);
    }
}
