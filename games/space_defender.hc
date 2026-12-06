#softwareHYC

U0 Main {
    window("HyperC v26 — Space Defender (Self-Hosted X11)");
    I64 ship_y = 200;
    I64 laser_x = 65;
    I64 enemy_x = 560;
    while (1) {
        if (key_up)   ship_y -= 8;
        if (key_down) ship_y += 8;
        if (key_quit) break;
        clear;
        rect(25, ship_y, 32, 56);
        rect(laser_x, ship_y + 24, 18, 6);
        rect(enemy_x, 150, 36, 50);
        sleep(16);
    }
}
