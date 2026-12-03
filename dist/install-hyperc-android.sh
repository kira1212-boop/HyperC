#!/usr/bin/env bash
set -e
OS="$(uname -s)"
ARCH="$(uname -m)"
if [ -n "$PREFIX" ] && [ -d "$PREFIX/bin" ]; then
    BIN_DIR="$PREFIX/bin"          # Android Termux system bin
    PLAT="Android (Termux)"
else
    BIN_DIR="$HOME/.local/bin"
    PLAT="$OS ($ARCH)"
fi
mkdir -p "$BIN_DIR" "$HOME/HyperC"
echo "[HyperC v26 Installer] Installing on $PLAT -> $BIN_DIR"
git clone --depth 1 https://github.com "$HOME/HyperC" 2>/dev/null || git -C "$HOME/HyperC" pull
cp -f "$HOME/HyperC/bin/"* "$BIN_DIR/" 2>/dev/null || true
chmod +x "$BIN_DIR"/{hypc,easyHYC,sfthyc,hypc-pkg,hxman,HYCVER} 2>/dev/null || true
echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc" 2>/dev/null || true
echo "[OK] HyperC v26 installed! Run: HYCVER | hypc -c app.hc -o app.hcp"
