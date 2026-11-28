#!/usr/bin/env bash
set -e
echo "[HyperC] Installing hypc + hxman + manual from GitHub..."
TMP=$(mktemp -d)
git clone --depth 1 https://github.com "$TMP/HyperC"
mkdir -p ~/.local/bin ~/HyperC
cp "$TMP/HyperC/bin/hypc" "$TMP/HyperC/bin/hxman" ~/.local/bin/
chmod +x ~/.local/bin/hypc ~/.local/bin/hxman
cp -r "$TMP/HyperC/manual" ~/HyperC/
rm -rf "$TMP"
grep -q '.local/bin' ~/.bashrc 2>/dev/null || echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
echo "[OK] Installed! Run: hypc --help  or  hxman --man 1"
