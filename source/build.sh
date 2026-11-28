#!/bin/bash
set -e

echo "[1/4] Compiling HyperC compiler..."
gcc -Wall -O2 main/hyperc.c -o bootstrapped/hyperc

echo "[2/4] Building Bootloader & Kernel (.hcd)..."
./bootstrapped/hyperc systemsource/boot.hc bootstrapped/boot.hcd
./bootstrapped/hyperc systemsource/kernel.hc bootstrapped/kernel.hcd

echo "[3/4] Building Fullscreen HXASM Main App..."
./bootstrapped/hyperc source/main_app.hc bootstrapped/raw_app.hcd
python3 -c '
data = open("bootstrapped/raw_app.hcd", "rb").read()[16:]
with open("bootstrapped/main_app.bin", "wb") as f:
    f.write(b"HXASM\x02" + data)
'

echo "[4/4] Creating Bootable Disk Image..."
cat bootstrapped/boot.hcd bootstrapped/kernel.hcd > bootstrapped/hyperos.img
truncate -s 1440K bootstrapped/hyperos.img
dd if=bootstrapped/main_app.bin of=bootstrapped/hyperos.img bs=512 seek=5 conv=notrunc status=none

echo "Done! Run: qemu-system-x86_64 -drive format=raw,file=bootstrapped/hyperos.img"
