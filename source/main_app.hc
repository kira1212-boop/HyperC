#include "library/vga.hc"

U0 Main {
    asm {
        // Fill entire 320x200 fullscreen VGA buffer (64,000 pixels)
        mov ax, 0xA000
        mov es, ax
        xor di, di
        mov cx, 64000
        mov al, 0x01          ; Deep retro blue background
        rep stosb

        // Draw centered fullscreen border box
        mov di, 16040
        mov cx, 240
        mov al, 0x0B          ; Bright cyan frame
        rep stosb

    .app_loop:
        // Check ESC key (scancode 0x01) or Ctrl+Shift+Alt+C to exit fullscreen
        mov ah, 0x01
        int 0x16
        jz .app_loop

        // Check Ctrl+Shift+Alt flags
        mov ah, 0x02
        int 0x16
        and al, 0x0D
        cmp al, 0x0D
        je .exit_app

        // Check ESC key
        xor ah, ah
        int 0x16
        cmp al, 27
        je .exit_app
        jmp .app_loop

    .exit_app:
    }
}
