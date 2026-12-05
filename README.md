# HyperC v26 — Self-Hosted Systems, UEFI, BIOS, X11 & Web Programming Language

**Created and owned by Kristoff Kurt Realda Lubigan at age 12** alongside **Hyper X OS**, **VISIOS**, and **HXOS**.

HyperC v26 is a zero-dependency, self-hosted compiler toolchain written in HyperC/x86-64 that compiles directly to bare-metal 16-bit/32-bit x86 boot sectors (`.hcp`), dual-stage OS disk images (`.img`), 64-bit PE32+ UEFI executables (`BOOTX64.EFI`), native Linux x86-64 X11 ELF64 binaries (`.hlrt`), and hostable HTML5 web apps (`.hcw`).

## Subsystems (`HYCVER`)
* **`#easyHYC` (`easyHYC`):** High-level bare-metal OS & VGA Mode 13h (`0xA000`) graphics language (`cls`, `vga`, `templecross`, `box`, `pixel`, `tone`, `keyboard`, `memtest`, `sysinfo`, `cpuinfo`, `rtc`).
* **`#NightlyHYC` (`#bootloader/kernel`):** Single-file dual-stage OS compiler (`0x7C00` Stage 1 loader -> `0x8000` Stage 2 kernel).
* **`#sourceHYC`:** Inline x86/x86-64 assembly & raw hardware register control.
* **`#softwareHYC` (`sfthyc`):** Pure x86-64 Linux ELF64 & native X11 window/game compiler (`window`, `cube`, `rect`, `while`, `key_up`, `key_down`).
* **`#efiHYC` & `#makerBOOT` (`efihyc`):** Native x86-64 PE32+ UEFI firmware & shell compiler (`BOOTX64.EFI`).
* **`#biosHYC` & `#utilHYC` (`utilhyc`):** Custom BIOS & hardware maintenance utility builder.
* **`#WebHYC` (`webhyc`):** Compiles `.hcw` files into standalone HTML5 pages and hosts them directly via pure x86-64 Linux syscalls.

## Quick Online Installation
* **Linux / macOS / Android Termux:**
  ```bash
  curl -fsSL https://pages.dev | bash
  ```
* **Windows (PowerShell):**
  ```powershell
  irm https://pages.dev -OutFile install.bat; .\install.bat
  ```

## Live Web IDE & 100-Page Manual
Launch the browser IDE with a real WebAssembly x86 CPU (`v86` + SeaBIOS), live `#softwareHYC` 60 FPS runner, and the 100-page reference manual at **[hyperc-lang.pages.dev](https://pages.dev)**.
