#include "library/man.hc"
#include "library/tty.hc"
#include "library/fs.hc"
#include "engine/jit.hc"
#include "engine/editor.hc"
#include "engine/loader.hc"

U0 ShellExec {
    mov si, 0x8E00;
    mov di, 0x9000;

    cmp byte [si], 0;
    je .ok;
    cmp dword [si], 0x706C6568; // "help"
    je .do_help;
    cmp dword [si], 0x6572542F; // "/Tree"
    je .do_tree;
    cmp dword [si], 0x69646B6D; // "mkdir"
    je .do_mkdir;
    cmp dword [si], 0x6F746E69; // "into"
    je .do_into;
    cmp dword [si], 0x64656368; // "hcedit"
    je .do_edit;
    cmp dword [si], 0x64616F6C; // "load"
    je .do_load;
    cmp word [si], 0x6576;      // "ver"
    je .do_ver;
    cmp word [si], 0x6C63;      // "cls"
    je .do_cls;
    cmp word [si], 0x6572;      // "reboot"
    je .do_reb;
    cmp byte [si], '"';
    je .jit_direct;

    mov si, err_msg;
    call PrintStr;
.ok:
    ret;

.do_help:
    mov si, help_msg;
    call PrintStr;
    ret;
.do_ver:
    mov si, banner;
    call PrintStr;
    ret;
.do_tree:
    call ShowTree;
    ret;
.do_mkdir:
    call MakeDir;
    ret;
.do_into:
    call IntoDir;
    ret;
.do_edit:
    call HcEditCompile;
    ret;
.do_load:
    call LoadAsmApp;
    ret;
.do_cls:
    call RetroInit;
    ret;
.do_reb:
    int 0x19;

.jit_direct:
    call EmitHyperC;
    mov byte [di], 0xC3;
    call 0x9000;
    mov si, ok_msg;
    call PrintStr;
    ret;
}

U0 Main {
    call RetroInit;
    mov si, banner;
    call PrintStr;
.repl:
    call CheckHotkey;
    mov si, prompt_pre;
    call PrintStr;
    mov si, cur_dir;
    call PrintStr;
    mov si, prompt_end;
    call PrintStr;
    call ReadLine;
    call ShellExec;
    jmp .repl;

dir_cnt: dw 0
file_cnt: dw 0
cur_dir: times 16 db 0
banner: db '========================================', 13, 10
        db '   Hyper X OS SHELL 0.10 [HyperC JIT]   ', 13, 10
        db '========================================', 13, 10
        db 'Hotkey: Ctrl+Shift+Alt+C -> HyperC Trap', 13, 10, 0
prompt_pre: db 'HyperX 0.10', 0
prompt_end: db '> ', 0
nl: db 13, 10, 0
sl_nl: db '/', 13, 10, 0
ok_msg: db ' [OK]', 13, 10, 0
err_msg: db 'Unknown cmd. Type help.', 13, 10, 0
help_msg: db 'help | ver | cls | /Tree | mkdir | into | hcedit -c | load | reboot', 13, 10, 0
dir_ok: db 'Dir created.', 13, 10, 0
comp_ok: db '[HCD Built & Running]', 13, 10, 0
load_ok: db '[HXASM Signature Verified -> Launching...]', 13, 10, 0
sig_err: db '[ERR: Missing HXASM\x02 Signature at Sector 6]', 13, 10, 0
hk_msg: db '[TRAP: Ctrl+Shift+Alt+C -> HyperC Console]', 13, 10, 0
ed_hdr: db '=== HCEdit | Hyper X OS SHELL 0.10 (Type "run" to build) ===', 13, 10, 0
ed_ln: db '  | ', 0
tree_hdr: db 'HyperX:/', 13, 10, ' |-- library/tty.hc', 13, 10, ' |-- library/fs.hc', 13, 10, ' |-- engine/jit.hc', 13, 10, ' |-- engine/editor.hc', 13, 10, ' |-- engine/loader.hc', 13, 10, 0
tree_br: db ' |-- ', 0
}
