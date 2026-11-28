#include <tty.h>

U0 Main {
    RetroInit;
    mov si, msg;
    PrintStr;
    loop {}

msg: db 'Hello, World!', 13, 10, 0
}
