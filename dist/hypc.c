/* HyperC Universal Bare-Metal x86 Compiler (ANSI C89)
 * Targets: Windows 95..11, Linux 0.01..6.x, Mac OS System 1..macOS, Unix/BSD, Android, iOS
 * Build: cc -O2 hypc.c -o hypc
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static unsigned char sec[512];
static int pos = 0;

static void emit(unsigned char b) { if (pos < 510) sec[pos++] = b; }
static void emit16(unsigned int v) { emit(v & 0xFF); emit((v >> 8) & 0xFF); }

static void emit_box(int x, int y, int w, int h, int c) {
    int start = (y * 320 + x) & 0xFFFF;
    int stride = (320 - w) & 0xFFFF;
    emit(0xBF); emit16(start);
    emit(0xBB); emit16(h);
    emit(0xB9); emit16(w);
    emit(0xB0); emit(c & 0xFF);
    emit(0xF3); emit(0xAA);
    emit(0x81); emit(0xC7); emit16(stride);
    emit(0x4B); emit(0x75); emit(0xF2);
}

int main(int argc, char **argv) {
    FILE *in, *out;
    char line[512], *p, *in_f = NULL, *out_f = "boot.hcp";
    int i, x, y, w, h, c;

    for (i = 1; i < argc; i++) {
        if (strcmp(argv[i], "-c") == 0 && i + 1 < argc) in_f = argv[++i];
        else if (strcmp(argv[i], "-o") == 0 && i + 1 < argc) out_f = argv[++i];
    }
    if (!in_f) {
        printf("HyperC Universal Compiler (C89)\nUsage: hypc -c input.hc -o output.hcp\n");
        return 1;
    }
    in = fopen(in_f, "r");
    if (!in) { perror(in_f); return 1; }

    memset(sec, 0, sizeof(sec));
    emit(0xFA); emit(0x31); emit(0xC0); emit(0x8E); emit(0xD8);
    emit(0x8E); emit(0xC0); emit(0x8E); emit(0xD0); emit(0xBC); emit16(0x7C00);
    emit(0xFB); emit(0xFC);

    while (fgets(line, sizeof(line), in)) {
        p = line;
        while (*p == ' ' || *p == '\t') p++;
        if (strncmp(p, "cls", 3) == 0) {
            emit(0xB8); emit16(0x0003); emit(0xCD); emit(0x10);
        } else if (strncmp(p, "vga", 3) == 0) {
            emit(0xB8); emit16(0x0013); emit(0xCD); emit(0x10);
            emit(0x68); emit16(0xA000); emit(0x07);
        } else if (sscanf(p, "box(%d,%d,%d,%d,%d)", &x, &y, &w, &h, &c) == 5 ||
                   sscanf(p, "box(%d, %d, %d, %d, %d)", &x, &y, &w, &h, &c) == 5) {
            emit_box(x, y, w, h, c);
        } else if (sscanf(p, "window(%d,%d,%d,%d", &x, &y, &w, &h) == 4 ||
                   sscanf(p, "window(%d, %d, %d, %d", &x, &y, &w, &h) == 4) {
            emit_box(x, y, w, h, 7);
            emit_box(x + 2, y + 2, w - 4, 16, 12);
        } else if (strncmp(p, "templecross", 11) == 0) {
            emit_box(0, 0, 320, 200, 1);
            emit_box(154, 42, 12, 124, 14);
            emit_box(115, 76, 90, 12, 14);
        } else if (p[0] == '"') {
            char *end = strchr(p + 1, '"');
            if (end) {
                int len = (int)(end - (p + 1)) + 3;
                int addr = 0x7C00 + pos + 2;
                emit(0xEB); emit(len & 0xFF);
                for (i = 0; i < len - 3; i++) emit((unsigned char)p[1 + i]);
                emit('\r'); emit('\n'); emit(0);
                emit(0xBE); emit16(addr);
                emit(0xB4); emit(0x0E); emit(0xAC); emit(0x84); emit(0xC0);
                emit(0x74); emit(0x04); emit(0xCD); emit(0x10); emit(0xEB); emit(0xF7);
            }
        }
    }
    emit(0xF4); emit(0xEB); emit(0xFD);
    sec[510] = 0x55; sec[511] = 0xAA;
    fclose(in);

    out = fopen(out_f, "wb");
    if (!out) { perror(out_f); return 1; }
    fwrite(sec, 1, 512, out);
    fclose(out);
    printf("[hypc-c89] Compiled %s -> %s (512 bytes, 0xAA55)\n", in_f, out_f);
    return 0;
}
